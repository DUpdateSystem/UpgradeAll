# UpgradeAll Web UI

The UpgradeAll Web UI compiles the same `app_flutter` codebase for the web and talks to a live `getter` instance over same-origin HTTP JSON-RPC (`POST /rpc`).

## Build & Package

Use the `just` target (or run `tools/package_web_ui.mjs` directly):

```bash
just package-flutter-web
# or:
node tools/package_web_ui.mjs
```

This runs:

```bash
flutter build web --release --wasm --optimization-level 4 --no-web-resources-cdn --web-content-hash --base-href /
```

and precompresses static assets into `.br` (Brotli quality 11) and `.gz` (Gzip level 9) sidecar files in `app_flutter/build/web`:

- **Wasm + JS fallback**: compiles to WebAssembly with automatic JS fallback and `-O4` optimization.
- **No external CDNs**: `--no-web-resources-cdn` bundles CanvasKit/Skwasm locally so self-hosted and China LAN deployments work without Google CDN access.
- **Content-hashed caching**: `--web-content-hash` hashes `main.dart.<hash>.wasm/js/mjs` and `assets/*` and emits `precache_manifest.json`.

## Build & Install the Server

Getter is built from source; there are no published Getter binary releases. From a checkout of `DUpdateSystem/getter` containing the Web UI server:

```bash
cargo install --locked --path crates/getter-cli
```

This installs `getter-cli` into `~/.cargo/bin` (make sure that directory is on your `PATH`). To run it without installing:

```bash
cargo build --locked --release -p getter-cli
./target/release/getter-cli --help
```

`getter-cli` enables Lua by default. The Getter workspace also has a separate root package that builds a binary named `getter`; its default build does not enable Lua. To use that binary instead, run `cargo build --locked --release -p getter --bin getter --features lua` and replace `getter-cli` in the commands below with `./target/release/getter`.

## Deploying

### Option 1: Recommended — Caddy (automatic HTTPS) or Nginx + `getter-cli serve`

1. Copy `app_flutter/build/web/` to `/srv/upgradeall-webui`.
2. Start `getter-cli` bound to loopback with a strong token (and optional IP allowlist + `--trusted-proxy 127.0.0.1`):

   ```bash
   TOKEN="$(openssl rand -hex 32)"
   echo "UpgradeAll Web UI token: $TOKEN"
   # For systemd / long-lived deployments, store GETTER_RPC_TOKEN in a chmod 600 env file.
   GETTER_RPC_TOKEN="$TOKEN" \
     getter-cli --data-dir /var/lib/getter serve \
     --bind 127.0.0.1:7420 \
     --trusted-proxy 127.0.0.1 \
     --allowlist --allow-ip 192.168.1.0/24
   ```

3. Serve `/srv/upgradeall-webui` and reverse-proxy `/rpc` to `127.0.0.1:7420` using `deploy/webui/Caddyfile` or `deploy/webui/nginx.conf`.

### Option 2: Quick LAN / Local Server (`getter-cli serve --web-dir`)

For quick local or LAN use without a separate web server, `getter-cli serve` includes a minimal static file server (ETag/304, precompressed `.br`/`.gz`, MIME types, SPA fallback):

```bash
TOKEN="$(openssl rand -hex 32)"
echo "UpgradeAll Web UI token: $TOKEN"
GETTER_RPC_TOKEN="$TOKEN" \
  getter-cli --data-dir /var/lib/getter serve \
  --expose --bind 0.0.0.0:7420 \
  --allowlist --allow-ip 192.168.1.0/24 \
  --web-dir /srv/upgradeall-webui
```

`getter-cli` refuses to start with `--web-dir` unless a non-empty auth token is configured.

## Security & Caching Notes

- **Authentication**: `POST /rpc` always requires `Authorization: Bearer <token>`. Invalid or oversized tokens are rejected in constant time before parsing the body. No CORS headers are emitted.
- **Plain HTTP on LAN**: Core functionality works over plain HTTP at a LAN IP (no secure-context-only APIs). Note that plain HTTP sends the bearer token unencrypted on the wire — use HTTPS (e.g. via Caddy) whenever exposing UpgradeAll outside a trusted LAN.
- **PWA & Service Worker**: `manifest.json` and `sw.js` are progressive enhancements. Service workers and PWA installation require HTTPS (except on `localhost`); on plain HTTP LAN, the browser relies on standard HTTP caching (`Cache-Control` + ETag).
- **Never cached**: `/rpc` responses return `Cache-Control: no-store` and are never stored in the service worker cache. The access token stays in `sessionStorage` only (per-tab) and is cleared on sign-out along with the non-secret cached package list.

## Required `getter` Build Features

- `getter-cli` enables `getter-operations/lua` by default, which is required for `package.check_update` to evaluate repository Lua package scripts.
- If embedding `getter-rpc` in a custom binary, build with `getter-operations` feature `lua` enabled (otherwise `package.check_update` returns JSON-RPC `-32601`).

## Subpath Hosting

To serve the Web UI under a path such as `https://upgradeall.example.com/upgradeall/`, package it with `--base-href`:

```bash
node tools/package_web_ui.mjs --base-href /upgradeall/
# or:
just package-flutter-web --base-href /upgradeall/
```

The base path must start and end with `/`. The default is `/`. The packager writes this path to `index.html` before generating compressed files, while retaining Wasm, the JS fallback, and local web resources. Add `--skip-build` to change the base path of an existing build and regenerate its compressed files. Run `tools/fetch_web_fallback_fonts.mjs` again if you need additional fonts and have rebuilt the package.

Copy `app_flutter/build/web/` to `/srv/upgradeall-webui`, start `getter-cli`, and use `deploy/webui/Caddyfile.subpath` or `deploy/webui/nginx-subpath.conf`. Both redirect `/upgradeall` to `/upgradeall/` and forward `/upgradeall/rpc` to getter's `/rpc`. The browser derives assets, fonts, RPC requests, and the service worker scope from the document base.

Open the UI at `/upgradeall/` through the reverse proxy. Getter's built-in `--web-dir` server serves the UI at `/`; for subpath hosting, run Getter behind the reverse proxy; `--web-dir` is not needed.

## Optional Fallback Fonts

The default package includes a self-hosted Simplified Chinese fallback font. Chinese UI locales (Simplified and Traditional) load it before startup; other locales load it in the background. The packager subsets this font to the UI strings plus the display names of the official repository catalog (`tools/web_cjk_catalog_chars.txt`), so catalog names render from that one small font.

CanvasKit still asks for Noto fallback slices under `fonts/` for glyphs that no loaded font covers (rare characters, Japanese, Korean, emoji). `fontFallbackBaseUrl` stays `fonts/`, so those requests are same-origin and pass through the `window.fetch` layer in `index.html` and through `sw.js`:

1. Slices listed in `fonts/fallback-slices.json` (self-hosted slices, written by the packager and by `tools/fetch_web_fallback_fonts.mjs`) are served from the same origin.
2. Any other slice is fetched on demand from `https://fonts.gstatic.cn/s/<slice>` and cached in Cache Storage (`upgradeall-fallback-fonts-v1`), so later visits and offline reloads do not use the network for it.
3. If the remote fetch fails (offline, air-gapped LAN, timeout), the request gets an empty `204` locally. The getter server never receives a request for a missing slice, so there are no `/fonts/...` 404s, and the text falls back to the bundled font.

For air-gapped deployments, or to avoid contacting Google Fonts at all, mirror selected Flutter fallback slices after packaging: For rare characters and additional scripts, mirror selected Flutter fallback slices after packaging:

```bash
node tools/fetch_web_fallback_fonts.mjs
# Only selected font families:
node tools/fetch_web_fallback_fonts.mjs --families notosanssc,notosansarabic
```

This downloads fonts once on the packaging machine. Deployed browsers fetch individual slices from the same origin only when needed. The default selection is Chinese, Japanese, Korean, Arabic, Hebrew, Thai, Devanagari, symbols, and emoji. Traditional Chinese text uses the Simplified Chinese slices where they contain the glyph and otherwise these fallback slices. Tamil is not in the default selection; add it for Tamil users, for example `--families notosanstamil` or `--families notosanssc,notosansthai,notosanstamil`. Run the command again after rebuilding the web package.
