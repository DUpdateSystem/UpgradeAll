import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/services.dart';

import 'web_storage.dart';

@JS('fetch')
external JSPromise<JSObject> _jsFetch(JSString url);

@JS('document')
external JSObject? get _document;

Future<void>? _loadFuture;

Future<void> ensureWebCjkFontLoadedImpl() {
  return _loadFuture ??= _loadWithRetry();
}

String _resolveCjkFontRelPath() {
  try {
    final doc = _document;
    if (doc != null) {
      final meta = doc.callMethod<JSAny?>(
        'querySelector'.toJS,
        'meta[name="upgradeall-cjk-font"]'.toJS,
      );
      if (meta != null && meta.isA<JSObject>()) {
        final content = (meta as JSObject).getProperty('content'.toJS);
        if (content != null && content.isA<JSString>()) {
          final val = (content as JSString).toDart.trim();
          // Un-packaged builds (plain `flutter build web`) keep the literal
          // placeholder; the SPA fallback would answer it with index.html.
          if (val.isNotEmpty && !val.startsWith('__')) return val;
        }
      }
    }
  } catch (_) {}
  return 'fonts/NotoSansSC-L1.otf';
}

Future<bool> _tryLoadFontUrl(String fontUrl) async {
  final response = await _jsFetch(fontUrl.toJS).toDart;
  final ok = (response.getProperty('ok'.toJS) as JSBoolean?)?.toDart ?? false;
  if (!ok) return false;
  final bufPromise = response.callMethod<JSPromise<JSArrayBuffer>>(
    'arrayBuffer'.toJS,
  );
  final arrayBuffer = await bufPromise.toDart;
  final bytes = ByteData.sublistView(arrayBuffer.toDart.asUint8List());
  if (bytes.lengthInBytes == 0) return false;
  final loader = FontLoader('NotoSansSC')
    ..addFont(Future<ByteData>.value(bytes));
  await loader.load();
  return true;
}

Future<void> _loadWithRetry() async {
  final primaryRel = _resolveCjkFontRelPath();
  final base = documentBaseUri();
  final candidates = <String>[
    base.resolve(primaryRel).toString(),
    if (primaryRel != 'fonts/NotoSansSC-L1.otf')
      base.resolve('fonts/NotoSansSC-L1.otf').toString(),
  ];

  const backoffs = <Duration>[
    Duration(milliseconds: 500),
    Duration(milliseconds: 1500),
    Duration(milliseconds: 3000),
  ];

  for (var attempt = 0; attempt <= backoffs.length; attempt++) {
    for (final url in candidates) {
      try {
        if (await _tryLoadFontUrl(url)) {
          return;
        }
      } catch (_) {}
    }
    if (attempt < backoffs.length) {
      await Future<void>.delayed(backoffs[attempt]);
    }
  }
  // Allow future callers to retry once connectivity recovers.
  _loadFuture = null;
}
