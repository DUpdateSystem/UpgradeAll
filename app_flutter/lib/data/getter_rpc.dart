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

/// Minimal interface implemented by getter adapters that speak JSON-RPC 2.0.
abstract interface class GetterRpcClient {
  /// Sends a JSON-RPC 2.0 request for [method] with [params] and returns the
  /// decoded `result` value, or throws [GetterRpcException].
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]);
}

/// Only in-process adapters can expose this device's settings.
abstract interface class LocalGetterRpcClient implements GetterRpcClient {}

extension LocalSettingsRpc on LocalGetterRpcClient {
  Future<Map<String, Object?>> localSettings(
    String action, [
    Map<String, Object?> params = const {},
  ]) => jsonRpcMap('local.settings', {'action': action, ...params});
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
