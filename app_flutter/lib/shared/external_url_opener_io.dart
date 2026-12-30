import 'dart:io';

import '../data/source_remediation.dart';

/// Opens a validated `https://` URL using the desktop OS launcher when available.
Future<bool> openExternalHttpsUrl(String url) async {
  if (parseSafeHttpsHost(url) == null) return false;
  try {
    if (Platform.isLinux) {
      final result = await Process.run('xdg-open', <String>[url]);
      return result.exitCode == 0;
    }
    if (Platform.isMacOS) {
      final result = await Process.run('open', <String>[url]);
      return result.exitCode == 0;
    }
    if (Platform.isWindows) {
      final result = await Process.run('cmd', <String>['/c', 'start', '', url]);
      return result.exitCode == 0;
    }
  } catch (_) {
    // Fall back to clipboard copy in caller.
  }
  return false;
}
