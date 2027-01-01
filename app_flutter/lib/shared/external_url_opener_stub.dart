import '../data/source_remediation.dart';

/// Opens a validated `https://` URL externally. Returns false so the caller
/// copies the link to the clipboard when no native launcher is available.
Future<bool> openExternalHttpsUrl(String url) async {
  if (parseSafeHttpsHost(url) == null) return false;
  return false;
}
