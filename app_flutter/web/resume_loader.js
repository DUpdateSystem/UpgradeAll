// UpgradeAll Web UI smart resumable first-load bootstrapper.
//
// Works on both plain LAN HTTP (no Service Worker, no crypto.subtle) and HTTPS:
// - Persists partial chunks and completed decoded assets in IndexedDB.
// - Resumes mid-transfer disconnects & tab reloads via HTTP Range + If-Range
//   over raw precompressed sidecars under _v/<version>/, decoded with native
//   DecompressionStream('gzip').
// - Pins to a manifest version so redeploys never mix old/new chunks, and
//   reuses unchanged assets by content sha256 across versions.
// - Intercepts same-origin fetch() for completed assets so Flutter boots
//   directly from IndexedDB without retransmitting already-downloaded bytes.
(function () {
  'use strict';

  var DB_NAME = 'upgradeall-resume-v1';
  var DB_VERSION = 1;
  var STORE_CHUNKS = 'chunks';
  var STORE_DONE = 'completed';
  var STORE_META = 'meta';
  var MIN_CHUNK = 16 * 1024;
  var DEFAULT_CHUNK = 64 * 1024;
  var MAX_CHUNK = 256 * 1024;
  var origFetch = window.fetch.bind(window);

  var state = {
    paused: false,
    abortCtrl: null,
    db: null,
    completedByPath: Object.create(null),
    totalBytes: 0,
    savedBytes: 0,
    resumedBytes: 0,
    currentFile: '',
    statusText: 'Preparing...',
    fallbackNotice: '',
  };

  function $(id) { return document.getElementById(id); }

  function fmtBytes(n) {
    if (!Number.isFinite(n) || n < 0) return '0 B';
    if (n >= 1024 * 1024) return (n / (1024 * 1024)).toFixed(2) + ' MiB';
    if (n >= 1024) return (n / 1024).toFixed(1) + ' KiB';
    return n + ' B';
  }

  function renderUI() {
    var root = $('upa-loader');
    if (!root) return;
    var pct = state.totalBytes > 0
      ? Math.min(100, Math.round((state.savedBytes / state.totalBytes) * 100))
      : 0;
    var bar = $('upa-loader-bar');
    if (bar) bar.style.width = pct + '%';
    var stats = $('upa-loader-stats');
    if (stats) {
      var text = fmtBytes(state.savedBytes) + ' / ' + fmtBytes(state.totalBytes) + ' (' + pct + '%)';
      if (state.resumedBytes > 0) {
        text += ' · Resumed ' + fmtBytes(state.resumedBytes);
      }
      stats.textContent = text;
    }
    var fileEl = $('upa-loader-file');
    if (fileEl) fileEl.textContent = state.currentFile || '';
    var statusEl = $('upa-loader-status');
    if (statusEl) statusEl.textContent = state.statusText || '';
    var noticeEl = $('upa-loader-notice');
    if (noticeEl) {
      noticeEl.textContent = state.fallbackNotice || '';
      noticeEl.style.display = state.fallbackNotice ? 'block' : 'none';
    }
    var pauseBtn = $('upa-loader-pause');
    if (pauseBtn) pauseBtn.textContent = state.paused ? 'Resume' : 'Pause';
  }

  function hideLoader() {
    var root = $('upa-loader');
    if (root && root.parentNode) {
      root.parentNode.removeChild(root);
    }
  }

  // Dismiss loader automatically once Flutter mounts its glass pane / view.
  function watchFlutterReady() {
    var obs = new MutationObserver(function () {
      if (document.querySelector('flutter-view, flt-glass-pane, canvas')) {
        obs.disconnect();
        hideLoader();
      }
    });
    obs.observe(document.body, { childList: true, subtree: true });
    setTimeout(function () { obs.disconnect(); }, 120000);
  }

  function openDb() {
    return new Promise(function (resolve, reject) {
      if (!('indexedDB' in window)) {
        reject(new Error('IndexedDB unavailable'));
        return;
      }
      var req = indexedDB.open(DB_NAME, DB_VERSION);
      req.onupgradeneeded = function () {
        var db = req.result;
        if (!db.objectStoreNames.contains(STORE_CHUNKS)) {
          db.createObjectStore(STORE_CHUNKS, { keyPath: 'key' });
        }
        if (!db.objectStoreNames.contains(STORE_DONE)) {
          db.createObjectStore(STORE_DONE, { keyPath: 'sha256' });
        }
        if (!db.objectStoreNames.contains(STORE_META)) {
          db.createObjectStore(STORE_META, { keyPath: 'id' });
        }
      };
      req.onsuccess = function () { resolve(req.result); };
      req.onerror = function () { reject(req.error || new Error('IDB open failed')); };
    });
  }

  function idbGet(db, storeName, key) {
    return new Promise(function (resolve, reject) {
      var tx = db.transaction(storeName, 'readonly');
      var req = tx.objectStore(storeName).get(key);
      req.onsuccess = function () { resolve(req.result || null); };
      req.onerror = function () { reject(req.error); };
    });
  }

  function idbPut(db, storeName, value) {
    return new Promise(function (resolve, reject) {
      var tx = db.transaction(storeName, 'readwrite');
      tx.objectStore(storeName).put(value);
      tx.oncomplete = function () { resolve(); };
      tx.onerror = function () { reject(tx.error); };
      tx.onabort = function () { reject(tx.error || new Error('IDB tx aborted')); };
    });
  }

  function idbGetAll(db, storeName) {
    return new Promise(function (resolve, reject) {
      var tx = db.transaction(storeName, 'readonly');
      var req = tx.objectStore(storeName).getAll();
      req.onsuccess = function () { resolve(req.result || []); };
      req.onerror = function () { reject(req.error); };
    });
  }

  function idbDelete(db, storeName, key) {
    return new Promise(function (resolve, reject) {
      var tx = db.transaction(storeName, 'readwrite');
      tx.objectStore(storeName).delete(key);
      tx.oncomplete = function () { resolve(); };
      tx.onerror = function () { reject(tx.error); };
    });
  }

  async function clearPartialChunksFor(db, prefix) {
    var all = await idbGetAll(db, STORE_CHUNKS);
    for (var i = 0; i < all.length; i++) {
      if (all[i].prefix === prefix) {
        await idbDelete(db, STORE_CHUNKS, all[i].key);
      }
    }
  }

  async function evictOldVersions(db, keepShas, activeVersion) {
    try {
      var doneAll = await idbGetAll(db, STORE_DONE);
      for (var i = 0; i < doneAll.length; i++) {
        if (!keepShas.has(doneAll[i].sha256)) {
          await idbDelete(db, STORE_DONE, doneAll[i].sha256);
        }
      }
      var chunksAll = await idbGetAll(db, STORE_CHUNKS);
      for (var j = 0; j < chunksAll.length; j++) {
        if (chunksAll[j].version !== activeVersion) {
          await idbDelete(db, STORE_CHUNKS, chunksAll[j].key);
        }
      }
    } catch (_) {}
  }

  function resolveUrl(rel) {
    return new URL(rel, document.baseURI).toString();
  }

  function pathKey(urlStr) {
    try {
      var u = new URL(urlStr, document.baseURI);
      if (u.origin !== window.location.origin) return null;
      return u.pathname;
    } catch (_) {
      return null;
    }
  }

  // Install fetch interceptor so Flutter gets locally assembled assets from IndexedDB.
  function installFetchInterceptor() {
    window.fetch = function (input, init) {
      try {
        var reqUrl = typeof input === 'string'
          ? input
          : (input && typeof input.url === 'string' ? input.url : null);
        var method = (init && init.method) || (input && input.method) || 'GET';
        if (reqUrl && method.toUpperCase() === 'GET') {
          var key = pathKey(reqUrl);
          if (key && state.completedByPath[key]) {
            var item = state.completedByPath[key];
            return Promise.resolve(
              new Response(item.bytes, {
                status: 200,
                headers: { 'Content-Type': item.mime },
              })
            );
          }
        }
      } catch (_) {}
      return origFetch(input, init);
    };
  }

  async function gunzipBytes(compressed) {
    if (typeof DecompressionStream !== 'function') {
      throw new Error('DecompressionStream unavailable');
    }
    var ds = new DecompressionStream('gzip');
    var writer = ds.writable.getWriter();
    writer.write(compressed);
    writer.close();
    var resp = new Response(ds.readable);
    var ab = await resp.arrayBuffer();
    return new Uint8Array(ab);
  }

  function parseContentRange(hdr) {
    if (!hdr) return null;
    var m = /^bytes\s+(\d+)-(\d+)\/(\d+|\*)$/i.exec(hdr.trim());
    if (!m) return null;
    return {
      start: Number(m[1]),
      end: Number(m[2]),
      total: m[3] === '*' ? null : Number(m[3]),
    };
  }

  async function waitWhilePaused() {
    while (state.paused) {
      await new Promise(function (r) { setTimeout(r, 250); });
    }
  }

  async function waitWithOnlineWake(ms) {
    await new Promise(function (resolve) {
      var done = false;
      function finish() {
        if (done) return;
        done = true;
        window.removeEventListener('online', finish);
        clearTimeout(t);
        resolve();
      }
      var t = setTimeout(finish, ms);
      window.addEventListener('online', finish);
    });
  }

  async function downloadAssetResumable(db, version, relPath, entry, baseSavedBefore) {
    var existing = await idbGet(db, STORE_DONE, entry.sha256);
    if (existing && existing.bytes && existing.bytes.byteLength === entry.rawSize) {
      state.completedByPath[pathKey(resolveUrl(relPath))] = {
        bytes: existing.bytes,
        mime: entry.mime,
      };
      var transferSize = entry.gz && typeof DecompressionStream === 'function'
        ? entry.gz.size
        : (entry.raw ? entry.raw.size : entry.rawSize);
      state.resumedBytes += transferSize;
      state.savedBytes = baseSavedBefore + transferSize;
      renderUI();
      return;
    }

    var useGz = Boolean(entry.gz && typeof DecompressionStream === 'function');
    var source = useGz ? entry.gz : (entry.raw || { url: relPath, size: entry.rawSize });
    var encoding = useGz ? 'gz' : 'raw';
    var totalTransfer = source.size;
    var prefix = version + '|' + entry.sha256 + '|' + encoding;
    var metaKey = 'etag|' + prefix;

    // Load contiguous saved chunks from IndexedDB
    var allChunks = (await idbGetAll(db, STORE_CHUNKS))
      .filter(function (c) { return c.prefix === prefix; })
      .sort(function (a, b) { return a.offset - b.offset; });

    var savedEtagObj = await idbGet(db, STORE_META, metaKey);
    var savedEtag = savedEtagObj ? savedEtagObj.value : null;

    var offset = 0;
    var orderedParts = [];
    for (var i = 0; i < allChunks.length; i++) {
      var ch = allChunks[i];
      if (ch.offset === offset && ch.bytes && ch.bytes.byteLength > 0) {
        orderedParts.push(ch.bytes);
        offset += ch.bytes.byteLength;
      } else {
        break;
      }
    }

    if (offset > 0) {
      state.resumedBytes += offset;
      state.savedBytes = baseSavedBefore + offset;
      renderUI();
    }

    var chunkSize = DEFAULT_CHUNK;
    var retryDelay = 1000;
    var fetchUrl = resolveUrl(source.url);

    while (offset < totalTransfer) {
      await waitWhilePaused();
      state.currentFile = relPath;
      state.statusText = navigator.onLine === false
        ? 'Offline — waiting to resume...'
        : (offset > 0 ? 'Resuming download...' : 'Downloading...');
      renderUI();

      var end = Math.min(totalTransfer - 1, offset + chunkSize - 1);
      var headers = { 'Range': 'bytes=' + offset + '-' + end };
      if (savedEtag && offset > 0) {
        headers['If-Range'] = savedEtag;
      }

      var t0 = Date.now();
      try {
        var ctrl = new AbortController();
        state.abortCtrl = ctrl;
        var resp = await origFetch(fetchUrl, {
          method: 'GET',
          headers: headers,
          cache: 'no-store',
          signal: ctrl.signal,
        });
        state.abortCtrl = null;

        if (resp.status === 200) {
          // Server ignored Range or If-Range mismatched: discard partial bytes and read from 0.
          await clearPartialChunksFor(db, prefix);
          orderedParts = [];
          offset = 0;
          savedEtag = resp.headers.get('etag');
          if (savedEtag) await idbPut(db, STORE_META, { id: metaKey, value: savedEtag });
          var fullBuf = new Uint8Array(await resp.arrayBuffer());
          orderedParts.push(fullBuf);
          offset = fullBuf.byteLength;
          state.savedBytes = baseSavedBefore + Math.min(offset, totalTransfer);
          renderUI();
          break;
        }

        if (resp.status !== 206) {
          throw new Error('HTTP ' + resp.status);
        }

        var cr = parseContentRange(resp.headers.get('content-range'));
        if (!cr || cr.start !== offset || (cr.total !== null && cr.total !== totalTransfer)) {
          throw new Error('Content-Range mismatch');
        }
        var respEtag = resp.headers.get('etag');
        if (savedEtag && respEtag && respEtag !== savedEtag) {
          await clearPartialChunksFor(db, prefix);
          orderedParts = [];
          offset = 0;
          savedEtag = respEtag;
          await idbPut(db, STORE_META, { id: metaKey, value: savedEtag });
          continue;
        }
        if (!savedEtag && respEtag) {
          savedEtag = respEtag;
          await idbPut(db, STORE_META, { id: metaKey, value: savedEtag });
        }

        // Stream chunk body and flush every ~16 KiB so mid-chunk disconnects preserve progress.
        if (resp.body && typeof resp.body.getReader === 'function') {
          var reader = resp.body.getReader();
          var pending = [];
          var pendingLen = 0;
          while (true) {
            var step = await reader.read();
            if (step.done) break;
            if (step.value && step.value.byteLength > 0) {
              pending.push(step.value);
              pendingLen += step.value.byteLength;
              if (pendingLen >= MIN_CHUNK) {
                var merged = concatArrays(pending, pendingLen);
                await idbPut(db, STORE_CHUNKS, {
                  key: prefix + '|' + offset,
                  prefix: prefix,
                  version: version,
                  offset: offset,
                  bytes: merged,
                });
                orderedParts.push(merged);
                offset += merged.byteLength;
                pending = [];
                pendingLen = 0;
                state.savedBytes = baseSavedBefore + offset;
                renderUI();
              }
            }
          }
          if (pendingLen > 0) {
            var tail = concatArrays(pending, pendingLen);
            await idbPut(db, STORE_CHUNKS, {
              key: prefix + '|' + offset,
              prefix: prefix,
              version: version,
              offset: offset,
              bytes: tail,
            });
            orderedParts.push(tail);
            offset += tail.byteLength;
            state.savedBytes = baseSavedBefore + offset;
            renderUI();
          }
        } else {
          var buf = new Uint8Array(await resp.arrayBuffer());
          await idbPut(db, STORE_CHUNKS, {
            key: prefix + '|' + offset,
            prefix: prefix,
            version: version,
            offset: offset,
            bytes: buf,
          });
          orderedParts.push(buf);
          offset += buf.byteLength;
          state.savedBytes = baseSavedBefore + offset;
          renderUI();
        }

        // Adapt chunk size based on observed throughput
        var elapsed = Math.max(1, Date.now() - t0);
        if (elapsed < 600 && chunkSize < MAX_CHUNK) {
          chunkSize = Math.min(MAX_CHUNK, chunkSize * 2);
        } else if (elapsed > 5000 && chunkSize > MIN_CHUNK) {
          chunkSize = Math.max(MIN_CHUNK, Math.floor(chunkSize / 2));
        }
        retryDelay = 1000;
      } catch (err) {
        state.abortCtrl = null;
        if (err && err.name === 'QuotaExceededError') {
          throw err;
        }
        if (state.paused) {
          state.statusText = 'Paused';
          renderUI();
          continue;
        }
        chunkSize = Math.max(MIN_CHUNK, Math.floor(chunkSize / 2));
        state.statusText = 'Connection interrupted — retrying in ' + (retryDelay / 1000).toFixed(0) + 's...';
        renderUI();
        await waitWithOnlineWake(retryDelay);
        retryDelay = Math.min(10000, retryDelay * 2);
      }
    }

    // Assemble and decode
    var rawTransfer = concatArrays(orderedParts, offset);
    var finalBytes = useGz ? await gunzipBytes(rawTransfer) : rawTransfer;
    if (finalBytes.byteLength !== entry.rawSize) {
      await clearPartialChunksFor(db, prefix);
      throw new Error('Decoded size mismatch for ' + relPath);
    }

    await idbPut(db, STORE_DONE, {
      sha256: entry.sha256,
      version: version,
      relPath: relPath,
      mime: entry.mime,
      bytes: finalBytes,
    });
    await clearPartialChunksFor(db, prefix);
    await idbDelete(db, STORE_META, metaKey).catch(function () {});

    state.completedByPath[pathKey(resolveUrl(relPath))] = {
      bytes: finalBytes,
      mime: entry.mime,
    };
  }

  function concatArrays(parts, totalLen) {
    if (parts.length === 1) return parts[0];
    var out = new Uint8Array(totalLen);
    var pos = 0;
    for (var i = 0; i < parts.length; i++) {
      out.set(parts[i], pos);
      pos += parts[i].byteLength;
    }
    return out;
  }

  function loadFlutterBootstrap() {
    state.statusText = 'Starting UpgradeAll...';
    renderUI();
    var script = document.createElement('script');
    script.src = 'flutter_bootstrap.js';
    script.async = true;
    document.body.appendChild(script);
  }

  function bindControls(retryFn) {
    var pauseBtn = $('upa-loader-pause');
    if (pauseBtn) {
      pauseBtn.addEventListener('click', function () {
        state.paused = !state.paused;
        if (state.paused && state.abortCtrl) {
          try { state.abortCtrl.abort(); } catch (_) {}
        }
        state.statusText = state.paused ? 'Paused' : 'Resuming...';
        renderUI();
      });
    }
    var retryBtn = $('upa-loader-retry');
    if (retryBtn) {
      retryBtn.addEventListener('click', function () {
        state.paused = false;
        retryFn();
      });
    }
  }

  async function run() {
    watchFlutterReady();
    var running = false;
    async function startFlow() {
      if (running) return;
      running = true;
      try {
        var db = await openDb();
        state.db = db;

        // Fetch manifest (or fall back to pinned manifest in IDB when offline)
        var manifest = null;
        try {
          var mResp = await origFetch(resolveUrl('resume_manifest.json'), { cache: 'no-cache' });
          if (mResp.ok) {
            manifest = await mResp.json();
            await idbPut(db, STORE_META, { id: 'manifest', value: manifest });
          }
        } catch (_) {}
        if (!manifest) {
          var pinned = await idbGet(db, STORE_META, 'manifest');
          if (pinned && pinned.value) manifest = pinned.value;
        }
        if (!manifest || !manifest.assets) {
          loadFlutterBootstrap();
          return;
        }

        // Pick only the assets this browser actually needs:
        // secure context -> skwasm.wasm; plain LAN HTTP -> skwasm_heavy.wasm.
        var needRenderer = window.isSecureContext
          ? 'canvaskit/skwasm.wasm'
          : 'canvaskit/skwasm_heavy.wasm';
        var selected = [];
        var keepShas = new Set();
        var keys = Object.keys(manifest.assets);
        for (var i = 0; i < keys.length; i++) {
          var k = keys[i];
          var e = manifest.assets[k];
          if (k.indexOf('canvaskit/') === 0 && k !== needRenderer) continue;
          selected.push([k, e]);
          keepShas.add(e.sha256);
        }

        var useGz = typeof DecompressionStream === 'function';
        state.totalBytes = selected.reduce(function (acc, pair) {
          var e = pair[1];
          return acc + (useGz && e.gz ? e.gz.size : (e.raw ? e.raw.size : e.rawSize));
        }, 0);
        state.savedBytes = 0;
        state.resumedBytes = 0;
        renderUI();

        installFetchInterceptor();

        var baseSaved = 0;
        for (var j = 0; j < selected.length; j++) {
          var rel = selected[j][0];
          var ent = selected[j][1];
          var tSize = useGz && ent.gz ? ent.gz.size : (ent.raw ? ent.raw.size : ent.rawSize);
          await downloadAssetResumable(db, manifest.version, rel, ent, baseSaved);
          baseSaved += tSize;
        }

        await evictOldVersions(db, keepShas, manifest.version);
        loadFlutterBootstrap();
      } catch (err) {
        if (err && err.name === 'QuotaExceededError' && state.db) {
          await evictOldVersions(state.db, new Set(), '');
          state.fallbackNotice = 'Storage quota reached — falling back to normal loading.';
          renderUI();
        }
        loadFlutterBootstrap();
      } finally {
        running = false;
      }
    }

    bindControls(startFlow);
    startFlow();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', run);
  } else {
    run();
  }
})();
