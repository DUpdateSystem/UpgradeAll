import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'getter_rpc.dart';

/// Parsed remote getter endpoint (web build supports HTTP/HTTPS endpoints).
class RemoteEndpoint {
  const RemoteEndpoint({
    required this.host,
    required this.port,
    required this.httpUri,
  });

  final String host;
  final int port;

  /// Non-null when the endpoint was given as an http(s) URL.
  final Uri? httpUri;
}

@JS('fetch')
external JSPromise<JSObject> _jsFetch(JSString url, JSObject init);

@JS('AbortController')
extension type _AbortController._(JSObject _) implements JSObject {
  external factory _AbortController();
  external JSObject get signal;
  external void abort();
}

/// Sends one JSON-RPC request over browser `fetch()` (works on plain HTTP
/// and HTTPS, compatible with both dart2js and dart2wasm).
Future<Object?> sendRemoteJsonRpc(
  RemoteEndpoint endpoint,
  String request, {
  String? bearerToken,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final uri = endpoint.httpUri;
  if (uri == null) {
    throw const GetterRpcException(
      code: -32603,
      message:
          'Raw TCP endpoints are not supported in a web browser; use HTTP(S).',
    );
  }

  final headers = JSObject();
  headers.setProperty('Content-Type'.toJS, 'application/json'.toJS);
  headers.setProperty('Accept'.toJS, 'application/json'.toJS);
  if (bearerToken != null && bearerToken.isNotEmpty) {
    headers.setProperty('Authorization'.toJS, 'Bearer $bearerToken'.toJS);
  }

  final controller = _AbortController();
  final init = JSObject();
  init.setProperty('method'.toJS, 'POST'.toJS);
  init.setProperty('headers'.toJS, headers);
  init.setProperty('body'.toJS, request.toJS);
  init.setProperty('cache'.toJS, 'no-store'.toJS);
  init.setProperty('credentials'.toJS, 'omit'.toJS);
  init.setProperty('signal'.toJS, controller.signal);

  final timer = Timer(timeout, () {
    try {
      controller.abort();
    } catch (_) {}
  });

  try {
    final response = await _jsFetch(uri.toString().toJS, init).toDart;
    final statusNum = response.getProperty('status'.toJS) as JSNumber?;
    final status = statusNum?.toDartInt ?? 0;
    final textPromise = response.callMethod<JSPromise<JSString>>('text'.toJS);
    final body = (await textPromise.toDart).toDart;

    if (status == 401) {
      throw const GetterRpcException(
        code: -32001,
        message: 'Unauthorized: invalid or missing token.',
      );
    }
    if (status == 403) {
      throw const GetterRpcException(
        code: -32003,
        message: 'Access denied by server IP allowlist.',
      );
    }
    if (status == 413) {
      throw const GetterRpcException(
        code: -32600,
        message: 'Request exceeds server size limit.',
      );
    }
    if (status < 200 || status >= 300) {
      throw GetterRpcException(
        code: -32603,
        message: 'Server returned HTTP $status.',
      );
    }
    return body;
  } on GetterRpcException {
    rethrow;
  } catch (error) {
    if (!timer.isActive) {
      throw TimeoutException('Timed out connecting to ${uri.host}:${uri.port}');
    }
    throw GetterRpcException(
      code: -32603,
      message: 'Cannot reach server: $error',
    );
  } finally {
    timer.cancel();
  }
}
