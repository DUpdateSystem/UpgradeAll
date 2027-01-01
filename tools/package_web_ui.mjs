#!/usr/bin/env node
// Builds UpgradeAll Flutter Web UI for maximum runtime performance (--wasm -O4),
// subsets the primary CJK font to a compact WOFF2 UI subset (with on-demand
// self-hosted fallback slices for remaining characters), emits versioned raw
// sidecars + resume_manifest.json for IndexedDB Range/If-Range first-load resume,
// and precompresses static assets (libdeflate-12 gzip + Brotli 11).

import { execFileSync, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import crypto from 'node:crypto';
import zlib from 'node:zlib';

const argv = process.argv.slice(2);
let skipBuild = false;
let baseHref;
function fail(message) {
  console.error(message);
  console.error('Usage: node tools/package_web_ui.mjs [--skip-build] [--base-href /subpath/]');
  process.exit(1);
}
for (let i = 0; i < argv.length; i++) {
  const arg = argv[i];
  if (arg === '--skip-build') {
    skipBuild = true;
  } else if (arg === '--base-href' || arg.startsWith('--base-href=')) {
    baseHref = arg === '--base-href' ? argv[++i] : arg.slice('--base-href='.length);
    if (
      typeof baseHref !== 'string' ||
      !/^\/(?:[A-Za-z0-9._~-]+\/)*$/.test(baseHref) ||
      baseHref.split('/').some((part) => part === '.' || part === '..')
    ) {
      fail('Invalid --base-href: use / or an absolute path with a trailing slash, such as /upgradeall/');
    }
  } else {
    fail('Unknown argument: ' + arg);
  }
}

const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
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

function findExecutable(envVar, name) {
  if (process.env[envVar] && fs.existsSync(process.env[envVar])) {
    return process.env[envVar];
  }
  const which = spawnSync('which', [name], { encoding: 'utf8' });
  if (which.status === 0) {
    const p = which.stdout.trim();
    if (p && fs.existsSync(p)) return p;
  }
  return null;
}

const libdeflateBin = findExecutable('LIBDEFLATE_GZIP', 'libdeflate-gzip');
const pyftsubsetBin = findExecutable('PYFTSUBSET', 'pyftsubset');
const woff2CompressBin = findExecutable('WOFF2_COMPRESS', 'woff2_compress');

function compressGzipBest(filePath, rawBuf) {
  if (libdeflateBin) {
    try {
      return execFileSync(libdeflateBin, ['-12', '-c', filePath], {
        maxBuffer: 1 << 28,
      });
    } catch (_) {}
  }
  return zlib.gzipSync(rawBuf, { level: zlib.constants.Z_BEST_COMPRESSION });
}

function sha256Hex(buf) {
  return crypto.createHash('sha256').update(buf).digest('hex');
}

function buildCjkUiSubset() {
  const srcOtf = path.join(webBuildDir, 'fonts', 'NotoSansSC-L1.otf');
  if (!fs.existsSync(srcOtf) || !pyftsubsetBin) {
    return 'fonts/NotoSansSC-L1.otf';
  }
  // Collect all unique characters from l10n ARB files + ASCII + common CJK UI symbols
  const chars = new Set();
  for (let cp = 0x20; cp <= 0x7e; cp++) chars.add(String.fromCodePoint(cp));
  for (const extra of '，。、：；！？（）【】《》“”‘’·—…￥%°±×÷✓✔✕×→←↑↓') {
    chars.add(extra);
  }
  // Display names of the official repository catalog, so CJK/Japanese/Korean
  // app names render from this one small self-hosted font instead of
  // CanvasKit's per-slice Noto fallback downloads.
  const catalogChars = path.join(repoRoot, 'tools', 'web_cjk_catalog_chars.txt');
  if (fs.existsSync(catalogChars)) {
    for (const ch of fs.readFileSync(catalogChars, 'utf8')) {
      if (ch !== '\\n' && ch !== '\\r') chars.add(ch);
    }
  }
  const l10nDir = path.join(flutterDir, 'lib', 'l10n');
  if (fs.existsSync(l10nDir)) {
    for (const f of fs.readdirSync(l10nDir)) {
      if (!f.endsWith('.arb')) continue;
      try {
        const obj = JSON.parse(fs.readFileSync(path.join(l10nDir, f), 'utf8'));
        for (const [k, v] of Object.entries(obj)) {
          if (k.startsWith('@') || typeof v !== 'string') continue;
          for (const ch of v) chars.add(ch);
        }
      } catch (_) {}
    }
  }
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'upa-fontsub-'));
  try {
    const textFile = path.join(tmpDir, 'ui.txt');
    fs.writeFileSync(textFile, Array.from(chars).join(''), 'utf8');
    const subOtf = path.join(tmpDir, 'ui-subset.otf');
    execFileSync(
      pyftsubsetBin,
      [
        srcOtf,
        '--text-file=' + textFile,
        '--output-file=' + subOtf,
        '--layout-features=*',
        '--no-hinting',
        '--desubroutinize',
      ],
      { stdio: 'pipe' }
    );
    let outBuf;
    let ext;
    if (woff2CompressBin) {
      execFileSync(woff2CompressBin, [subOtf], { stdio: 'pipe' });
      const subWoff2 = subOtf.replace(/\.otf$/, '.woff2');
      outBuf = fs.readFileSync(subWoff2);
      ext = 'woff2';
    } else {
      outBuf = fs.readFileSync(subOtf);
      ext = 'otf';
    }
    const shortHash = sha256Hex(outBuf).slice(0, 8);
    // Remove any previous NotoSansSC-UI.* subset files
    const fontsDir = path.join(webBuildDir, 'fonts');
    for (const f of fs.readdirSync(fontsDir)) {
      if (/^NotoSansSC-UI\./.test(f)) {
        fs.unlinkSync(path.join(fontsDir, f));
      }
    }
    const relOut = 'fonts/NotoSansSC-UI.' + shortHash + '.' + ext;
    fs.writeFileSync(path.join(webBuildDir, relOut), outBuf);
    console.log(
      'Generated CJK UI subset ' + relOut + ' (' + chars.size + ' chars, ' +
      (outBuf.length / 1024).toFixed(1) + ' KiB)'
    );
    return relOut;
  } catch (err) {
    console.warn('CJK font subsetting skipped:', err.message);
    return 'fonts/NotoSansSC-L1.otf';
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
}

if (!skipBuild) {
  console.log('Building Flutter Web (--release --wasm -O4 --no-web-resources-cdn --web-content-hash)...');
  execFileSync(
    process.platform === 'win32' ? 'flutter.bat' : 'flutter',
    [
      'build',
      'web',
      '--release',
      '--wasm',
      '--optimization-level',
      '4',
      '--no-web-resources-cdn',
      '--web-content-hash',
      '--base-href',
      baseHref || '/',
    ],
    { cwd: flutterDir, stdio: 'inherit', shell: process.platform === 'win32' }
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

// Clean stale precompressed sidecars and previous _v/ sidecar directory.
const versionedRawRoot = path.join(webBuildDir, '_v');
if (fs.existsSync(versionedRawRoot)) {
  fs.rmSync(versionedRawRoot, { recursive: true, force: true });
}
for (const f of walk(webBuildDir)) {
  if (f.endsWith('.gz') || f.endsWith('.br')) {
    fs.unlinkSync(f);
  }
}

// Build compact CJK UI subset WOFF2 and stamp it into index.html.
const cjkFontRel = buildCjkUiSubset();
const indexFile = path.join(webBuildDir, 'index.html');
if (fs.existsSync(indexFile)) {
  let index = fs.readFileSync(indexFile, 'utf8');
  if (skipBuild && baseHref !== undefined) {
    const baseTag = /<base\s+href=["'][^"']*["']\s*\/?>/i;
    if (!baseTag.test(index)) fail('No <base href> found in ' + indexFile);
    index = index.replace(baseTag, '<base href="' + baseHref + '">');
  }
  index = index.replace(
    /<meta\s+name="upgradeall-cjk-font"\s+content="[^"]*"\s*\/?>/i,
    '<meta name="upgradeall-cjk-font" content="' + cjkFontRel + '">'
  );
  fs.writeFileSync(indexFile, index, 'utf8');
}

// Record which CanvasKit fallback slices are actually deployed so index.html
// only requests those and never produces /fonts/noto* 404s.
function writeFallbackSliceManifest() {
  const fontsDir = path.join(webBuildDir, 'fonts');
  const slices = [];
  if (fs.existsSync(fontsDir)) {
    for (const file of walk(fontsDir)) {
      const rel = path.relative(fontsDir, file).split(path.sep).join('/');
      if (/^(?:noto|roboto)[^/]*\/v\d+\/[^/]+\.(?:woff2?|ttf|otf)$/i.test(rel)) {
        slices.push(rel);
      }
    }
  }
  slices.sort();
  fs.mkdirSync(fontsDir, { recursive: true });
  fs.writeFileSync(
    path.join(fontsDir, 'fallback-slices.json'),
    JSON.stringify(slices) + '\n',
    'utf8'
  );
  console.log('Deployed CanvasKit fallback slices: ' + slices.length);
}
writeFallbackSliceManifest();

// Compute deterministic build version from precache_manifest.json + CJK font path.
const manifestFile = path.join(webBuildDir, 'precache_manifest.json');
const swBuildFile = path.join(webBuildDir, 'sw.js');
let buildVersion = 'dev';
if (fs.existsSync(manifestFile)) {
  const h = crypto.createHash('sha256')
    .update(fs.readFileSync(manifestFile))
    .update(cjkFontRel);
  if (baseHref !== undefined) h.update(baseHref);
  buildVersion = h.digest('hex').slice(0, 16);
  if (fs.existsSync(swBuildFile)) {
    const swText = fs.readFileSync(swBuildFile, 'utf8');
    fs.writeFileSync(
      swBuildFile,
      swText.replace(/const BUILD_VERSION = '[^']*';/, "const BUILD_VERSION = '" + buildVersion + "';"),
      'utf8'
    );
  }
}

// Precompress static assets (libdeflate-12 gzip + Brotli 11 w24).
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

  const gz = compressGzipBest(file, data);
  const br = zlib.brotliCompressSync(data, {
    params: {
      [zlib.constants.BROTLI_PARAM_QUALITY]: zlib.constants.BROTLI_MAX_QUALITY,
      [zlib.constants.BROTLI_PARAM_LGWIN]: 24,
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

// Emit immutable raw sidecars under _v/<buildVersion>/ and resume_manifest.json
// for the large first-load assets so resume_loader.js can Range-resume over
// compressed bytes on both plain LAN HTTP and HTTPS.
const resumeAssets = {};
const candidateRels = [
  'canvaskit/skwasm.wasm',
  'canvaskit/skwasm_heavy.wasm',
  cjkFontRel,
];
for (const entry of fs.readdirSync(webBuildDir)) {
  if (/^main\.dart\.[0-9a-f]+\.wasm$/.test(entry) || entry === 'main.dart.wasm') {
    candidateRels.push(entry);
  }
}

for (const rel of candidateRels) {
  const full = path.join(webBuildDir, rel);
  if (!fs.existsSync(full)) continue;
  const rawBuf = fs.readFileSync(full);
  const rawSha = sha256Hex(rawBuf);
  const ext = path.extname(rel).toLowerCase();
  const mime =
    ext === '.wasm'
      ? 'application/wasm'
      : ext === '.woff2'
        ? 'font/woff2'
        : ext === '.otf'
          ? 'font/otf'
          : 'application/octet-stream';

  const entryObj = {
    rawSize: rawBuf.length,
    sha256: rawSha,
    mime,
  };

  const gzSrc = full + '.gz';
  if (fs.existsSync(gzSrc)) {
    const gzBuf = fs.readFileSync(gzSrc);
    const gzRel = '_v/' + buildVersion + '/' + rel + '.gz';
    const gzDest = path.join(webBuildDir, gzRel);
    fs.mkdirSync(path.dirname(gzDest), { recursive: true });
    fs.writeFileSync(gzDest, gzBuf);
    entryObj.gz = {
      url: gzRel,
      size: gzBuf.length,
      sha256: sha256Hex(gzBuf),
    };
  } else {
    const rawRel = '_v/' + buildVersion + '/' + rel;
    const rawDest = path.join(webBuildDir, rawRel);
    fs.mkdirSync(path.dirname(rawDest), { recursive: true });
    fs.writeFileSync(rawDest, rawBuf);
    entryObj.raw = {
      url: rawRel,
      size: rawBuf.length,
      sha256: rawSha,
    };
  }
  resumeAssets[rel] = entryObj;
}

const resumeManifestPath = path.join(webBuildDir, 'resume_manifest.json');
const resumeManifestBuf = Buffer.from(
  JSON.stringify({ version: buildVersion, assets: resumeAssets }, null, 2) + '\n',
  'utf8'
);
fs.writeFileSync(resumeManifestPath, resumeManifestBuf);

const fmt = (n) => `${(n / (1024 * 1024)).toFixed(2)} MiB`;
console.log(`Precompressed ${compressedCount} assets in ${webBuildDir} (gzip: ${libdeflateBin ? 'libdeflate-12' : 'zlib-9'}, brotli: 11/w24)`);
console.log(`  Raw total : ${fmt(rawTotal)}`);
console.log(`  Gzip      : ${fmt(gzTotal)} (${((gzTotal / rawTotal) * 100).toFixed(1)}%)`);
console.log(`  Brotli -11: ${fmt(brTotal)} (${((brTotal / rawTotal) * 100).toFixed(1)}%)`);
console.log(`  Resume manifest: ${Object.keys(resumeAssets).length} assets (version ${buildVersion})`);
