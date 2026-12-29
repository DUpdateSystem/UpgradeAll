// UpgradeAll Web UI app-shell service worker (offline-first, progressive enhancement).
//
// - Driven by Flutter's precache_manifest.json (--web-content-hash) and stamped BUILD_VERSION.
// - Never caches /rpc, non-GET requests, or requests carrying Authorization.
// - Uses cache-first with background revalidation for a completed app shell so
//   cached reloads render immediately offline or under extreme latency/loss.
// - Never deletes existing caches when activation/network fails.

const CACHE_PREFIX = 'upgradeall-webui-';
const BUILD_VERSION = '__UPGRADEALL_BUILD_VERSION__';
const ENTRYPOINTS = new Set(
  ['./', 'index.html', 'flutter_bootstrap.js', 'manifest.json', 'precache_manifest.json', 'resume_manifest.json', 'version.json']
    .map((entry) => new URL(entry, self.location.href).pathname)
);

function hasStampedVersion() {
  return Boolean(BUILD_VERSION && BUILD_VERSION !== '__UPGRADEALL_BUILD_VERSION__');
}

async function computeCacheName(manifestText) {
  if (hasStampedVersion()) {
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
    // Skip license notices, compression sidecars, source maps, and service worker itself.
    // Heavy renderer/app WASM and optional fonts are cached on first use (and/or via
    // the resumable IndexedDB loader) so each browser only fetches the variant it needs.
    if (url.includes('NOTICES')) continue;
    if (/\.(br|gz|map)$/.test(url)) continue;
    if (url.endsWith('.wasm') || /^main\.dart\./.test(url)) continue;
    if (url.startsWith('canvaskit/') || url.startsWith('fonts/') || url.startsWith('_v/')) continue;
    if (url === 'sw.js' || url === 'precache_manifest.json' || url === 'resume_manifest.json') continue;
    urls.add(url);
  }
  return Array.from(urls);
}

async function precacheFromManifest() {
  const resp = await fetch('precache_manifest.json', { cache: 'no-cache' });
  if (!resp.ok) throw new Error('precache_manifest fetch failed');
  const text = await resp.text();
  const cacheName = await computeCacheName(text);
  const urls = extractManifestUrls(JSON.parse(text));
  const cache = await caches.open(cacheName);
  // Core entrypoints must succeed for this release to be considered offline-ready.
  const core = ['./', 'index.html', 'flutter_bootstrap.js'];
  for (const url of core) {
    const r = await fetch(url, { cache: 'no-cache' });
    if (!r.ok) throw new Error('core precache failed: ' + url);
    await cache.put(new Request(url), r.clone());
  }
  await Promise.all(
    urls
      .filter((u) => !core.includes(u))
      .map((url) => cache.add(new Request(url, { cache: 'default' })).catch(() => {}))
  );
  return cacheName;
}

async function resolveActiveCacheName() {
  if (hasStampedVersion()) {
    return CACHE_PREFIX + BUILD_VERSION;
  }
  const keys = await caches.keys();
  return keys.find((k) => k.startsWith(CACHE_PREFIX)) || (CACHE_PREFIX + 'runtime');
}

async function putInActiveCache(req, resp) {
  if (!resp || !resp.ok || resp.status !== 200) return;
  if (resp.type !== 'basic' && resp.type !== 'default') return;
  const cacheName = await resolveActiveCacheName();
  const cache = await caches.open(cacheName);
  await cache.put(req, resp);
}

self.addEventListener('install', (event) => {
  event.waitUntil(
    precacheFromManifest()
      .then(() => self.skipWaiting())
      .catch(() => {
        // Keep the previous working SW active if install fails offline.
      })
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      let currentName = hasStampedVersion() ? CACHE_PREFIX + BUILD_VERSION : null;
      if (!currentName) {
        try {
          const resp = await fetch('precache_manifest.json', { cache: 'no-cache' });
          if (resp.ok) {
            currentName = await computeCacheName(await resp.text());
          }
        } catch (_) {}
      }
      // Never wipe existing caches if we could not identify a valid current cache
      // or if the current cache does not yet hold index.html.
      if (currentName) {
        const curCache = await caches.open(currentName);
        const hasIndex = Boolean(await curCache.match('index.html'));
        if (hasIndex) {
          const keys = await caches.keys();
          await Promise.all(
            keys
              .filter((k) => k.startsWith(CACHE_PREFIX) && k !== currentName)
              .map((k) => caches.delete(k))
          );
        }
      }
      await self.clients.claim();
    })()
  );
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;
  if (req.headers.has('authorization')) return;
  // Never intercept byte-range requests (used by the resumable IndexedDB loader).
  if (req.headers.has('range')) return;

  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;
  if (url.pathname === '/rpc' || url.pathname.endsWith('/rpc')) return;
  // Never cache raw compressed sidecar URLs in CacheStorage (IndexedDB manages them).
  if (url.pathname.includes('/_v/')) return;

  const isEntrypoint =
    req.mode === 'navigate' ||
    ENTRYPOINTS.has(url.pathname) ||
    url.pathname.endsWith('/index.html') ||
    url.pathname.endsWith('/flutter_bootstrap.js');

  if (isEntrypoint) {
    // Cache-first with background revalidation: renders immediately offline
    // or under 10s RTT / 90% loss once cached, while refreshing in the background.
    event.respondWith(
      (async () => {
        const cached =
          (await caches.match(req)) ||
          (req.mode === 'navigate' ? await caches.match('index.html') : null);
        const networkFetch = fetch(req)
          .then((resp) => {
            if (resp.ok && resp.status === 200) {
              const copy = resp.clone();
              event.waitUntil(putInActiveCache(req, copy).catch(() => {}));
            }
            return resp;
          })
          .catch(() => null);

        if (cached) {
          event.waitUntil(networkFetch);
          return cached;
        }
        const live = await networkFetch;
        if (live) return live;
        return new Response('Offline', {
          status: 503,
          headers: { 'Content-Type': 'text/plain; charset=utf-8' },
        });
      })()
    );
    return;
  }

  // Static app-shell assets (renderer, app WASM, fonts, JS): cache-first,
  // tracking every runtime cache write with event.waitUntil.
  event.respondWith(
    (async () => {
      const cached = await caches.match(req);
      if (cached) return cached;
      const resp = await fetch(req);
      if (resp.ok && resp.status === 200 && resp.type === 'basic') {
        const copy = resp.clone();
        event.waitUntil(putInActiveCache(req, copy).catch(() => {}));
      }
      return resp;
    })()
  );
});
