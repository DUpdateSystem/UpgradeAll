// UpgradeAll Web UI app-shell service worker (progressive enhancement).
//
// - Driven by Flutter's precache_manifest.json (--web-content-hash).
// - Never caches /rpc, non-GET requests, or requests carrying Authorization.
// - Uses network-first for navigation/entrypoints so new deployments reach
//   users immediately, and cache-first for static app-shell assets.

const CACHE_PREFIX = 'upgradeall-webui-';
const BUILD_VERSION = '__UPGRADEALL_BUILD_VERSION__';
const ENTRYPOINTS = new Set(
  ['./', 'index.html', 'flutter_bootstrap.js', 'manifest.json', 'precache_manifest.json', 'version.json']
    .map((entry) => new URL(entry, self.location.href).pathname)
);

async function computeCacheName(manifestText) {
  if (BUILD_VERSION && BUILD_VERSION !== '__UPGRADEALL_BUILD_VERSION__') {
    return CACHE_PREFIX + BUILD_VERSION;
  }
  let hash = 2166136261;
  for (let i = 0; i < manifestText.length; i++) {
    hash ^= manifestText.charCodeAt(i);
    hash = Math.imul(hash, 16777619);
  }
  return CACHE_PREFIX + (hash >>> 0).toString(16);
}

function extractManifestUrls(manifest) {
  const urls = new Set(['./', 'index.html', 'flutter_bootstrap.js', 'manifest.json']);
  const list = Array.isArray(manifest)
    ? manifest
    : Array.isArray(manifest?.entries)
      ? manifest.entries
      : Array.isArray(manifest?.files)
        ? manifest.files
        : [];
  for (const entry of list) {
    const url = typeof entry === 'string' ? entry : entry?.url;
    if (typeof url !== 'string' || !url) continue;
    // Skip license notices, compression sidecars, and service workers.
    // Rendering engines, compiled app bundles, and fonts are cached on first
    // use so each browser only downloads the variant it actually needs.
    if (url.includes('NOTICES')) continue;
    if (/\.(br|gz|map)$/.test(url)) continue;
    if (url.endsWith('.wasm') || /^main\.dart\./.test(url)) continue;
    if (url.startsWith('canvaskit/') || url.startsWith('fonts/')) continue;
    if (url === 'sw.js' || url === 'precache_manifest.json') continue;
    urls.add(url);
  }
  return Array.from(urls);
}

async function precacheFromManifest() {
  const resp = await fetch('precache_manifest.json', { cache: 'no-cache' });
  if (!resp.ok) return null;
  const text = await resp.text();
  const cacheName = await computeCacheName(text);
  const urls = extractManifestUrls(JSON.parse(text));
  const cache = await caches.open(cacheName);
  await Promise.all(
    urls.map((url) =>
      cache.add(new Request(url, { cache: 'default' })).catch(() => {})
    )
  );
  return cacheName;
}

self.addEventListener('install', (event) => {
  event.waitUntil(
    precacheFromManifest()
      .catch(() => null)
      .then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      let currentName = null;
      try {
        const resp = await fetch('precache_manifest.json', { cache: 'no-cache' });
        if (resp.ok) {
          currentName = await computeCacheName(await resp.text());
        }
      } catch (_) {}
      const keys = await caches.keys();
      await Promise.all(
        keys
          .filter((k) => k.startsWith(CACHE_PREFIX) && k !== currentName)
          .map((k) => caches.delete(k))
      );
      await self.clients.claim();
    })()
  );
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;
  if (req.headers.has('authorization')) return;

  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;
  if (url.pathname === '/rpc' || url.pathname.endsWith('/rpc')) return;

  const isEntrypoint =
    req.mode === 'navigate' ||
    ENTRYPOINTS.has(url.pathname) ||
    url.pathname.endsWith('/index.html') ||
    url.pathname.endsWith('/flutter_bootstrap.js');

  if (isEntrypoint) {
    event.respondWith(
      fetch(req)
        .then((resp) => {
          if (resp.ok) {
            const copy = resp.clone();
            caches.keys().then((keys) => {
              const target = keys.find((k) => k.startsWith(CACHE_PREFIX));
              if (target) caches.open(target).then((c) => c.put(req, copy));
            });
          }
          return resp;
        })
        .catch(() => caches.match(req).then((m) => m || caches.match('index.html')))
    );
    return;
  }

  event.respondWith(
    caches.match(req).then((cached) => {
      if (cached) return cached;
      return fetch(req).then((resp) => {
        if (resp.ok && resp.type === 'basic') {
          const copy = resp.clone();
          caches.keys().then((keys) => {
            const target = keys.find((k) => k.startsWith(CACHE_PREFIX));
            if (target) caches.open(target).then((c) => c.put(req, copy));
          });
        }
        return resp;
      });
    })
  );
});
