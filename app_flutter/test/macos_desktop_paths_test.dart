import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/linux/linux_getter_adapter.dart';
import 'package:upgradeall/maintenance/desktop_storage.dart';

void main() {
  test('DesktopStoragePaths resolves macOS Application Support getter dir', () {
    final paths = DesktopStoragePaths.resolve(
      os: DesktopOs.macos,
      environment: const <String, String>{'HOME': '/Users/alice'},
    );
    expect(
      paths.getterDir,
      '/Users/alice/Library/Application Support/net.xzos.upgradeall/getter',
    );
    expect(
      paths.cacheDirs,
      contains('/Users/alice/Library/Caches/net.xzos.upgradeall'),
    );
    expect(
      paths.userDataEntries,
      contains('/Users/alice/Library/Application Support/net.xzos.upgradeall'),
    );
  });

  test('readMacOsBuildVersion extracts CFBundleShortVersionString from Info.plist', () async {
    final temp = await Directory.systemTemp.createTemp('upa_macos_plist_');
    addTearDown(() => temp.delete(recursive: true));
    final exe = File('${temp.path}/UpgradeAll.app/Contents/MacOS/UpgradeAll');
    await exe.parent.create(recursive: true);
    await exe.writeAsString('');
    final plist = File('${temp.path}/UpgradeAll.app/Contents/Info.plist');
    await plist.writeAsString('''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key>
  <string>net.xzos.upgradeall</string>
  <key>CFBundleShortVersionString</key>
  <string>0.90.0-alpha.1</string>
</dict>
</plist>
''');
    expect(
      await readMacOsBuildVersion(executablePath: exe.path),
      '0.90.0-alpha.1',
    );
  });

  test('readMacOsBuildVersion returns null outside an app bundle', () async {
    expect(
      await readMacOsBuildVersion(executablePath: '/usr/local/bin/UpgradeAll'),
      isNull,
    );
  });
}
