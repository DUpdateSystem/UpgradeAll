#!/usr/bin/env node
// Builds UpgradeAll Flutter Web UI for maximum runtime performance (--wasm -O4)
// and precompresses static assets at maximum compression (.br quality 11, .gz level 9)
// for zero-overhead serving via Caddy, Nginx, or getter --web-dir.

import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import zlib from 'node:zlib';

const args = new Set(process.argv.slice(2));
const skipBuild = args.has('--skip-build');
const repoRoot = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
const flutterDir = path.join(repoRoot, 'app_flutter');
const webBuildDir = path.join(flutterDir, 'build', 'web');

const COMPRESSIBLE_EXTS = new Set([
  '.html',
  '.js',
  '.mjs',
  '.wasm',
  '.json',
  '.css',
  '.svg',
  '.ttf',
  '.otf',
  '.txt',
]);

if (!skipBuild) {
  console.log('Building Flutter Web (--release --wasm -O4 --no-web-resources-cdn --web-content-hash)...');
  execFileSync(
    'flutter',
    [
      'build',
      'web',
      '--release',
      '--wasm',
      '--optimization-level',
      '4',
      '--no-web-resources-cdn',
      '--web-content-hash',
    ],
    { cwd: flutterDir, stdio: 'inherit' }
  );
}

if (!fs.existsSync(webBuildDir)) {
  console.error(`Build directory not found: ${webBuildDir}`);
  process.exit(1);
}

function walk(dir) {
  const out = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      out.push(...walk(full));
    } else if (entry.isFile()) {
      out.push(full);
    }
  }
  return out;
}

// Remove any stale precompressed sidecars from earlier builds so outdated
// .br/.gz files can never be served alongside newly built assets.
for (const f of walk(webBuildDir)) {
  if (f.endsWith('.gz') || f.endsWith('.br')) {
    fs.unlinkSync(f);
  }
}

// Stamp a deterministic build version into build/web/sw.js from
// precache_manifest.json so every new deployment changes sw.js bytes and
// triggers automatic browser Service Worker cache rotation.
const manifestFile = path.join(webBuildDir, 'precache_manifest.json');
const swBuildFile = path.join(webBuildDir, 'sw.js');
if (fs.existsSync(manifestFile) && fs.existsSync(swBuildFile)) {
  const buildHash = crypto
    .createHash('sha256')
    .update(fs.readFileSync(manifestFile))
    .digest('hex')
    .slice(0, 16);
  const swText = fs.readFileSync(swBuildFile, 'utf8');
  fs.writeFileSync(
    swBuildFile,
    swText.replace('__UPGRADEALL_BUILD_VERSION__', buildHash),
    'utf8'
  );
}

const files = walk(webBuildDir).filter(
  (f) => !f.endsWith('.gz') && !f.endsWith('.br') && !f.endsWith('.map')
);

let rawTotal = 0;
let gzTotal = 0;
let brTotal = 0;
let compressedCount = 0;

for (const file of files) {
  const ext = path.extname(file).toLowerCase();
  const data = fs.readFileSync(file);
  rawTotal += data.length;

  if (!COMPRESSIBLE_EXTS.has(ext) || data.length < 256) {
    gzTotal += data.length;
    brTotal += data.length;
    continue;
  }

  const gz = zlib.gzipSync(data, { level: zlib.constants.Z_BEST_COMPRESSION });
  const br = zlib.brotliCompressSync(data, {
    params: {
      [zlib.constants.BROTLI_PARAM_QUALITY]: zlib.constants.BROTLI_MAX_QUALITY,
      [zlib.constants.BROTLI_PARAM_SIZE_HINT]: data.length,
    },
  });

  if (gz.length < data.length) {
    fs.writeFileSync(`${file}.gz`, gz);
    gzTotal += gz.length;
  } else {
    gzTotal += data.length;
  }

  if (br.length < data.length) {
    fs.writeFileSync(`${file}.br`, br);
    brTotal += br.length;
  } else {
    brTotal += data.length;
  }
  compressedCount++;
}

const fmt = (n) => `${(n / (1024 * 1024)).toFixed(2)} MiB`;
console.log(`Precompressed ${compressedCount} assets in ${webBuildDir}`);
console.log(`  Raw total : ${fmt(rawTotal)}`);
console.log(`  Gzip -9   : ${fmt(gzTotal)} (${((gzTotal / rawTotal) * 100).toFixed(1)}%)`);
console.log(`  Brotli -11: ${fmt(brTotal)} (${((brTotal / rawTotal) * 100).toFixed(1)}%)`);
