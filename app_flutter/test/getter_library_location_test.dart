import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/linux/getter_daemon_config_io.dart';

void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('upa-library-location-');
  });

  tearDown(() {
    temp.deleteSync(recursive: true);
  });

  String join(String first, String second) =>
      [first, second].join(Platform.pathSeparator);

  test('finds getter-cli relative to a directly loaded bridge library', () {
    final root = Directory(join(temp.path, 'App Image'))..createSync();
    final lib = Directory(join(root.path, 'lib'))..createSync();
    final bin = Directory(join(root.path, 'bin'))..createSync();
    final suffix = Platform.isWindows ? '.exe' : '';
    final library = join(
      lib.path,
      Platform.isWindows ? 'api_proxy.dll' : 'libapi_proxy.so',
    );
    expect(findGetterCliNearLibrary(library), isNull);

    // A directory is not a core executable.
    Directory(join(lib.path, 'upa$suffix')).createSync();
    for (final dir in [bin, root, lib]) {
      final core = File(join(dir.path, 'getter-cli$suffix'))
        ..writeAsStringSync('');
      expect(findGetterCliNearLibrary(library), core.absolute.path);
    }
  });
}
