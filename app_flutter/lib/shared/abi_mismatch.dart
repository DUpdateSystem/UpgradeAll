import 'dart:convert';

import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';

/// Error code reported when the getter native library cannot be loaded because
/// the installed package does not match the device architecture.
const String abiMismatchCode = 'bridge.abi_mismatch';

/// Architecture details attached to an [abiMismatchCode] failure.
class AbiMismatch {
  const AbiMismatch({
    required this.platform,
    required this.architecture,
    this.supportedAbis = const <String>[],
  });

  /// `android` or `linux`.
  final String platform;

  /// Primary ABI (`arm64-v8a`) on Android, `uname -m` (`x86_64`) on Linux.
  final String architecture;
  final List<String> supportedAbis;

  String localizedMessage(AppLocalizations l10n) {
    if (platform == 'linux') {
      return l10n.abiMismatchLinux(architecture);
    }
    final abis = supportedAbis.isEmpty
        ? architecture
        : supportedAbis.join(', ');
    return l10n.abiMismatchAndroid(architecture, abis);
  }
}

AbiMismatch? _fromDetails(Object? details) {
  Object? decoded = details;
  if (decoded is String) {
    try {
      decoded = jsonDecode(decoded);
    } on FormatException {
      return null;
    }
  }
  if (decoded is! Map) return null;
  final platform = decoded['platform']?.toString() ?? 'android';
  final architecture =
      (decoded['primary_abi'] ?? decoded['arch'])?.toString() ?? 'unknown';
  final rawAbis = decoded['supported_abis'];
  return AbiMismatch(
    platform: platform,
    architecture: architecture,
    supportedAbis: rawAbis is List
        ? <String>[for (final abi in rawAbis) abi.toString()]
        : const <String>[],
  );
}

/// Returns the architecture mismatch carried by [error], or null.
///
/// Only inspects an error that already happened; it never probes the device.
AbiMismatch? abiMismatchOf(Object? error) {
  if (error is GetterBridgeException) {
    if (error.error.code != abiMismatchCode) return null;
    return _fromDetails(error.error.detail) ??
        const AbiMismatch(platform: 'android', architecture: 'unknown');
  }
  if (error is GetterError) {
    if (error.code != abiMismatchCode) return null;
    return _fromDetails(error.detail) ??
        const AbiMismatch(platform: 'android', architecture: 'unknown');
  }
  return null;
}
