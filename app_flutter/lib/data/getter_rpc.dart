/// Generic JSON-RPC 2.0 client contract for getter operations.
///
/// Maps directly onto `getter::operations::handle_json_rpc_at` over the
/// Android MethodChannel (`NativeLib.jsonRpc`) or a remote HTTP/WS client.
library;

/// Error returned when a getter JSON-RPC call fails at the RPC or transport
/// layer.
class GetterRpcException implements Exception {
  const GetterRpcException({
    required this.code,
    required this.message,
    this.data,
  });

  final int code;
  final String message;
  final Object? data;

  @override
  String toString() => data == null
      ? 'GetterRpcException($code): $message'
      : 'GetterRpcException($code): $message ($data)';
}

/// Whether [error] is a real authentication failure from the remote getter.
///
/// The browser transport reports HTTP 401 as code `-32001` with the message
/// `Unauthorized: invalid or missing token.`. getter also uses `-32001` in
/// HTTP 200 JSON-RPC errors for unrelated failures (configuration errors,
/// missing source permissions, invalid Telegram login codes), so the code
/// alone must not sign the Web UI out.
bool isRemoteUnauthorizedError(GetterRpcException error) {
  if (error.code != -32001) return false;
  final lower = error.message.toLowerCase();
  return lower.contains('unauthorized') ||
      lower.contains('invalid or missing token');
}

/// Minimal interface implemented by getter adapters that speak JSON-RPC 2.0.
abstract interface class GetterRpcClient {
  /// Sends a JSON-RPC 2.0 request for [method] with [params] and returns the
  /// decoded `result` value, or throws [GetterRpcException].
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]);
}

extension GetterRpcClientX on GetterRpcClient {
  /// Convenience wrapper for RPC methods that return a JSON object.
  Future<Map<String, Object?>> jsonRpcMap(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    final result = await jsonRpc(method, params);
    if (result is Map<String, Object?>) return result;
    if (result is Map) return result.cast<String, Object?>();
    throw GetterRpcException(
      code: -32603,
      message: 'Getter JSON-RPC $method returned a non-object result',
      data: result,
    );
  }
}
