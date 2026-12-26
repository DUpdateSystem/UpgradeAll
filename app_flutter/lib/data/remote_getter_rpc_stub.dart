import 'getter_rpc.dart';

/// Web fallback: raw sockets and dart:io HTTP are unavailable.
Future<Object?> sendRemoteJsonRpc(
  RemoteEndpoint endpoint,
  String request, {
  String? bearerToken,
  Duration timeout = const Duration(seconds: 8),
}) async {
  throw const GetterRpcException(
    code: -32603,
    message: 'Remote getter endpoints are not supported on this platform.',
  );
}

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
