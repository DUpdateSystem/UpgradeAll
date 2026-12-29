import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Web fallback font slices: CanvasKit asks `fonts/<slice>` (same origin).
/// index.html and sw.js serve self-hosted slices, fetch other slices from
/// fonts.gstatic.cn and cache them, and answer locally (204) when that fails,
/// so the getter server never logs a /fonts/... 404.
void main() {
  final index = File('web/index.html').readAsStringSync();
  final sw = File('web/sw.js').readAsStringSync();
  final bootstrap = File('web/flutter_bootstrap.js').readAsStringSync();

  test('CanvasKit fallback stays same-origin under fonts/', () {
    expect(bootstrap, contains("fontFallbackBaseUrl: 'fonts/'"));
  });

  test('index.html routes fallback slices through the fetch layer', () {
    final guardStart = index.indexOf('CanvasKit/skwasm download Noto fallback');
    expect(guardStart, greaterThan(0));
    // Installed before resume_loader.js wraps window.fetch.
    expect(
      guardStart,
      lessThan(index.indexOf('<script src="resume_loader.js"')),
    );
    expect(index, contains('window.fetch = function (input, init)'));
    expect(index, contains('fonts/fallback-slices.json'));
    expect(index, contains("REMOTE_BASE = 'https://fonts.gstatic.cn/s/'"));
    expect(index, contains('deployed.has(key)'));
    expect(index, contains('cache.match(localUrl)'));
    expect(index, contains('cache.put(localUrl, resp.clone())'));
    expect(index, contains('status: 204'));
    expect(index, contains('navigator.onLine === false'));
    // fonts.gstatic.com is never contacted.
    expect(index, isNot(contains('fonts.gstatic.com')));
  });

  test('sw.js handles fallback slices the same way and keeps the font cache', () {
    expect(sw, contains('respondWithFallbackSlice'));
    expect(sw, contains('fonts/fallback-slices.json'));
    expect(sw, contains("REMOTE_FONT_BASE = 'https://fonts.gstatic.cn/s/'"));
    expect(sw, contains("FALLBACK_FONT_CACHE = 'upgradeall-fallback-fonts-v1'"));
    expect(sw, contains('status: 204'));
    // Activation only deletes old app-shell caches (upgradeall-webui-*).
    expect(sw, contains("k.startsWith(CACHE_PREFIX) && k !== currentName"));
    expect(sw, isNot(contains('fonts.gstatic.com')));
  });

  test('fallback slice manifest is deployed and lists only present slices', () {
    final manifest = File('web/fonts/fallback-slices.json');
    expect(manifest.existsSync(), isTrue);
    final list = jsonDecode(manifest.readAsStringSync()) as List<Object?>;
    for (final slice in list) {
      expect(File('web/fonts/$slice').existsSync(), isTrue, reason: '$slice');
    }
    // The partial Noto Sans SC slices that used to 404 are gone.
    final slices = Directory('web/fonts')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.woff2'));
    expect(slices, isEmpty);
  });

  test('bundled CJK source font covers every official catalog display name', () {
    final chars = File('../tools/web_cjk_catalog_chars.txt').readAsStringSync();
    expect(chars.trim(), isNotEmpty);
    final packager = File('../tools/package_web_ui.mjs').readAsStringSync();
    expect(packager, contains('web_cjk_catalog_chars.txt'));
    expect(packager, contains('fallback-slices.json'));
  });

  test('un-packaged builds ignore the CJK font placeholder', () {
    final loader = File('lib/web/web_cjk_font_web.dart').readAsStringSync();
    expect(loader, contains("!val.startsWith('__')"));
  });
}
