import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/linux/getter_daemon_config.dart';

void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('upa-daemon-config-');
  });

  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('daemon.auto_start defaults to true and round-trips through getter config', () {
    expect(readGetterDaemonAutoStart(temp.path), isTrue);
    writeGetterDaemonAutoStart(false, temp.path);
    expect(readGetterDaemonAutoStart(temp.path), isFalse);
    final file = File(getterDaemonConfigPath(temp.path));
    expect(file.path, endsWith('etc/getter/daemon.conf'));
    expect(file.readAsStringSync(), contains('auto_start = false'));
    writeGetterDaemonAutoStart(true, temp.path);
    expect(readGetterDaemonAutoStart(temp.path), isTrue);
  });

  test('daemon.auto_start accepts getter false spellings and keeps other keys', () {
    final file = File(getterDaemonConfigPath(temp.path));
    file.parent.createSync(recursive: true);
    for (final value in <String>['false', '0', 'no', 'off']) {
      file.writeAsStringSync('# comment\nauto_start = $value\n');
      expect(readGetterDaemonAutoStart(temp.path), isFalse, reason: value);
    }
    file.writeAsStringSync('auto_start = on\n');
    expect(readGetterDaemonAutoStart(temp.path), isTrue);
    file.writeAsStringSync('other = 1\nauto_start = true\n');
    writeGetterDaemonAutoStart(false, temp.path);
    expect(file.readAsStringSync(), contains('other = 1'));
    expect(readGetterDaemonAutoStart(temp.path), isFalse);
  });

  test('webui_port persists in etc/upgradeall/webui.conf', () {
    expect(readWebuiPort(temp.path), isNull);
    writeWebuiPort(7000, temp.path);
    final file = File(webuiConfigPath(temp.path));
    expect(file.path, endsWith('etc/upgradeall/webui.conf'));
    expect(file.readAsStringSync(), contains('webui_port = 7000'));
    expect(readWebuiPort(temp.path), 7000);
    expect(() => writeWebuiPort(0, temp.path), throwsArgumentError);
    expect(() => writeWebuiPort(70000, temp.path), throwsArgumentError);
    writeWebuiPort(null, temp.path);
    expect(readWebuiPort(temp.path), isNull);
    expect(file.existsSync(), isFalse);
  });

  test('invalid persisted webui_port falls back to the default', () {
    final file = File(webuiConfigPath(temp.path));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync('webui_port = abc\n');
    expect(readWebuiPort(temp.path), isNull);
    file.writeAsStringSync('webui_port = 0\n');
    expect(readWebuiPort(temp.path), isNull);
    expect(defaultWebuiPort, 6262);
  });
}
