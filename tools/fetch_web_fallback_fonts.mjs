#!/usr/bin/env node
// Optional: mirror a selection of Flutter's self-hostable fallback font slices
// into an already packaged web build. Browsers download individual slices only
// when a rendered character needs them.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const args = process.argv.slice(2);
const option = (name) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : undefined;
};
const repo = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
const output = path.resolve(option('--out') || path.join(repo, 'app_flutter/build/web/fonts'));
const defaults = [
  'notosanssc', 'notosansjp', 'notosanskr', 'notosansarabic',
  'notosanshebrew', 'notosansthai', 'notosansdevanagari',
  'notosanssymbols2', 'notocoloremoji',
];
const families = new Set((option('--families') || defaults.join(',')).split(','));
const flutterRoot = option('--flutter-root') ||
  path.resolve(path.dirname(fs.realpathSync(
    execFileSync('which', ['flutter'], { encoding: 'utf8' }).trim(),
  )), '..');
const sdkPath = path.join(flutterRoot, 'bin/cache/flutter_web_sdk/lib/_engine/engine/font_fallback_data.dart');
const data = fs.readFileSync(sdkPath, 'utf8');
const blocks = [...data.matchAll(/NotoFont\(\s*'([^']*)',\s*'([^']+)'([\s\S]*?)\n  \)/g)];
const selected = new Set();
for (const [, , url, rest] of blocks) {
  if (!families.has(url.split('/')[0])) continue;
  // Prefer smaller slices when Flutter provides them.
  if (rest.includes('slices:')) continue;
  if (url.split('/').includes('..') || url.startsWith('/')) {
    throw new Error('Invalid font path: ' + url);
  }
  selected.add(url);
}
if (selected.size === 0) throw new Error('No matching Flutter fallback fonts found');
const pending = [...selected];
let downloaded = 0;
let total = 0;
async function worker() {
  while (pending.length) {
    const url = pending.shift();
    const dest = path.join(output, url);
    if (!fs.existsSync(dest)) {
      const response = await fetch('https://fonts.gstatic.com/s/' + url, {
        signal: AbortSignal.timeout(30000),
      });
      if (!response.ok) throw new Error('Font download failed: ' + response.status + ' ' + url);
      const bytes = Buffer.from(await response.arrayBuffer());
      const magic = bytes.subarray(0, 4).toString('latin1');
      if (!['wOF2', 'wOFF', 'OTTO', '\x00\x01\x00\x00', 'true'].includes(magic)) {
        throw new Error('Downloaded file is not a font: ' + url);
      }
      fs.mkdirSync(path.dirname(dest), { recursive: true });
      fs.writeFileSync(dest, bytes);
      downloaded++;
    }
    total += fs.statSync(dest).size;
  }
}
await Promise.all(Array.from({ length: 6 }, worker));
// Keep fonts/fallback-slices.json in sync so the web UI requests these slices.
const deployedSlices = [];
function collectSlices(dir) {
  if (!fs.existsSync(dir)) return;
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) collectSlices(full);
    else if (entry.isFile()) {
      const rel = path.relative(output, full).split(path.sep).join('/');
      if (/^(?:noto|roboto)[^/]*\/v\d+\/[^/]+\.(?:woff2?|ttf|otf)$/i.test(rel)) {
        deployedSlices.push(rel);
      }
    }
  }
}
collectSlices(output);
deployedSlices.sort();
fs.writeFileSync(
  path.join(output, 'fallback-slices.json'),
  JSON.stringify(deployedSlices) + '\n',
  'utf8'
);

const license = path.join(repo, 'app_flutter/web/fonts/OFL.txt');
fs.mkdirSync(output, { recursive: true });
fs.copyFileSync(license, path.join(output, 'OFL.txt'));
console.log('Fallback fonts: ' + selected.size + ' files (' + downloaded + ' downloaded), ' +
  (total / 1024 / 1024).toFixed(2) + ' MiB in ' + output);
