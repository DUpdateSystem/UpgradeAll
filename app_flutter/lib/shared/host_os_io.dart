import 'dart:io';

import 'package:flutter/foundation.dart';

/// Flutter has no TargetPlatform value for FreeBSD.
bool isFreeBsdHost() {
  if (kDebugMode && debugDefaultTargetPlatformOverride != null) return false;
  return Platform.operatingSystem == 'freebsd';
}
