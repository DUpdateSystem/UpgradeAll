import 'dart:convert';
import 'dart:io';

import 'package:upgradeall/native_getter_adapter.dart';

/// Shared, unmocked scenario for debug integration tests and release APKs.
/// This test removes the app's getter data directory; run it only on a
/// dedicated test emulator.
Future<Map<String, Object?>> runAndroidTlsScenario() async {
  if (!Platform.isAndroid) {
    throw StateError('The Android TLS test requires an Android device.');
  }
  const adapter = MethodChannelGetterAdapter();

  // Initializes rustls-platform-verifier through JNI with the application
  // Context, exactly as the app does.
  final raw = await adapter.invokeNative(
    'initializeBridge',
    const <String, Object?>{},
  );
  final init = jsonDecode(raw ?? '{}') as Map<String, Object?>;
  if (init['ok'] != true) {
    throw StateError('JNI bridge initialization failed: $raw');
  }

  final dataDir = Directory.systemTemp.parent;
  if (!dataDir.path.endsWith('/net.xzos.upgradeall') &&
      !dataDir.path.endsWith('/net.xzos.upgradeall.debug')) {
    throw StateError('Unexpected app data directory: ${dataDir.path}');
  }
  final getter = Directory('${dataDir.path}/files/getter');
  if (await getter.exists()) {
    await getter.delete(recursive: true);
  }

  // Write the package directly so that package.check_update makes the first live
  // request; no provider response is cached beforehand.
  const packageId = 'android/app/net.xzos.upgradeall';
  final packageDir = Directory('${getter.path}/repo/local/$packageId');
  await packageDir.create(recursive: true);
  await File('${packageDir.path}/metadata.jsonc').writeAsString(
    jsonEncode(<String, Object?>{
      'type': 'android:app',
      'display_name': 'Android TLS integration test',
      'android': <String, Object?>{'package_name': 'net.xzos.upgradeall'},
      'lua': <String, Object?>{
        '9999.lua': <String, Object?>{
          'permission': <String>['allow_free_network'],
        },
      },
    }),
  );
  await File('${packageDir.path}/9999.lua').writeAsString(r'''#!/bin/upa-lua v1
local github_android = require("luaclass.github_android_apk")

return github_android.package {
  name = "Android TLS integration test",
  android_package = "net.xzos.upgradeall",
  owner = "ImranR98",
  repo = "Obtainium",
}
''');
  final conf = File('${getter.path}/etc/portage/repos.conf');
  await conf.parent.create(recursive: true);
  await conf.writeAsString('[local]\nlocation = repo/local\npriority = 100\n');

  for (final permission in <String>[
    'source:github',
    'network:host:api.github.com',
    'allow_free_network',
  ]) {
    await adapter.jsonRpc('permissions.grant', <String, Object?>{
      'id': permission,
    });
  }

  final result = await adapter.jsonRpc(
    'package.check_update',
    <String, Object?>{'package_id': packageId, 'repository_id': 'local'},
  );
  if (result is! Map || result['package'] is! Map) {
    throw StateError(
      'Unexpected package.check_update response: ${jsonEncode(result)}',
    );
  }
  final package = Map<String, Object?>.from(result['package'] as Map);
  if (package['id'] != packageId) {
    throw StateError('Unexpected package: ${jsonEncode(package)}');
  }
  final updates = package['updates'];
  if (updates is! List || updates.isEmpty) {
    throw StateError(
      'Live HTTPS package.check_update returned no releases: '
      '${jsonEncode(package)}',
    );
  }
  return package;
}
