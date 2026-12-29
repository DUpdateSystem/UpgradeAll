import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/services.dart';

import 'web_storage.dart';

@JS('fetch')
external JSPromise<JSObject> _jsFetch(JSString url);

Future<void>? _loadFuture;

Future<void> ensureWebCjkFontLoadedImpl() {
  return _loadFuture ??= _loadOnce();
}

Future<void> _loadOnce() async {
  try {
    final fontUrl = documentBaseUri().resolve('fonts/NotoSansSC-L1.otf').toString();
    final response = await _jsFetch(fontUrl.toJS).toDart;
    final ok = (response.getProperty('ok'.toJS) as JSBoolean?)?.toDart ?? false;
    if (!ok) {
      _loadFuture = null;
      return;
    }
    final bufPromise =
        response.callMethod<JSPromise<JSArrayBuffer>>('arrayBuffer'.toJS);
    final arrayBuffer = await bufPromise.toDart;
    final bytes = ByteData.sublistView(arrayBuffer.toDart.asUint8List());
    final loader = FontLoader('NotoSansSC')
      ..addFont(Future<ByteData>.value(bytes));
    await loader.load();
  } catch (_) {
    // Allow retry if a transient network error occurred.
    _loadFuture = null;
  }
}
