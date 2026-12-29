import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'getter_rpc.dart';

/// Parsed remote getter endpoint.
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

/// Sends one JSON-RPC request to a remote getter.
///
/// getter's network JSON-RPC server (`run_json_rpc_server`) speaks one JSON
/// object per line over TCP and closes the connection after the reply. For an
/// `http(s)://` URL the request is first POSTed as an HTTP JSON body; if the
/// peer does not answer with an HTTP response, the line protocol is retried on
/// the same host and port.
Future<Object?> sendRemoteJsonRpc(
  RemoteEndpoint endpoint,
  String request, {
  String? bearerToken,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final uri = endpoint.httpUri;
  if (uri != null) {
    try {
      return await _sendHttp(uri, request, bearerToken, timeout);
    } on _NotHttp {
      // Fall through to the line protocol.
    }
  }
  return _sendLine(endpoint, request, timeout);
}

class _NotHttp implements Exception {}

/// Dart does not read Android's user CA store by itself. Build a fresh context
/// for each request so that removing a user CA takes effect immediately.
SecurityContext securityContextWithUserCertificates(
  List<List<int>> certificates,
) {
  final context = SecurityContext(withTrustedRoots: true);
  for (final certificate in certificates) {
    final encoded = base64.encode(certificate);
    final lines = <String>[
      for (var i = 0; i < encoded.length; i += 64)
        encoded.substring(i, i + 64 < encoded.length ? i + 64 : encoded.length),
    ];
    final pem =
        '-----BEGIN CERTIFICATE-----\n${lines.join('\n')}\n-----END CERTIFICATE-----\n';
    try {
      context.setTrustedCertificatesBytes(utf8.encode(pem));
    } on TlsException {
      // An unsupported or already trusted certificate does not need to be
      // added. Normal certificate and hostname verification still apply.
    }
  }
  return context;
}

Future<Object?> _sendHttp(
  Uri uri,
  String request,
  String? bearerToken,
  Duration timeout,
) async {
  SecurityContext? context;
  if (Platform.isAndroid && uri.scheme == 'https') {
    try {
      const channel = MethodChannel('net.xzos.upgradeall/user_certificates');
      final certificates = await channel
          .invokeListMethod<Uint8List>('getUserCertificates')
          .timeout(timeout);
      if (certificates != null && certificates.isNotEmpty) {
        context = securityContextWithUserCertificates(certificates);
      }
    } on MissingPluginException {
      // Keep the default trusted roots when there is no Android host.
    }
  }
  final client = HttpClient(context: context)..connectionTimeout = timeout;
  try {
    final req = await client.postUrl(uri).timeout(timeout);
    req.headers.contentType = ContentType.json;
    if (bearerToken != null && bearerToken.isNotEmpty) {
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearerToken');
    }
    req.write(request);
    final HttpClientResponse response;
    try {
      response = await req.close().timeout(timeout);
    } on HttpException {
      throw _NotHttp();
    } on SocketException {
      rethrow;
    }
    final body = await utf8.decoder.bind(response).join().timeout(timeout);
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw GetterRpcException(
        code: response.statusCode,
        message:
            'Remote getter rejected the credentials (HTTP ${response.statusCode}).',
      );
    }
    final trimmed = body.trim();
    if (!trimmed.startsWith('{')) {
      if (response.statusCode >= 400) {
        throw GetterRpcException(
          code: response.statusCode,
          message: 'Remote getter returned HTTP ${response.statusCode}.',
        );
      }
      throw _NotHttp();
    }
    return trimmed;
  } finally {
    client.close(force: true);
  }
}

Future<String> _sendLine(
  RemoteEndpoint endpoint,
  String request,
  Duration timeout,
) async {
  final socket = await Socket.connect(
    endpoint.host,
    endpoint.port,
    timeout: timeout,
  );
  try {
    socket.write('$request\n');
    await socket.flush();
    final lines = await utf8.decoder
        .bind(socket)
        .transform(const LineSplitter())
        .firstWhere((line) => line.trim().isNotEmpty, orElse: () => '')
        .timeout(timeout);
    if (lines.isEmpty) {
      throw const GetterRpcException(
        code: -32603,
        message: 'Remote getter closed the connection without a response.',
      );
    }
    return lines;
  } finally {
    socket.destroy();
  }
}
