import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/getter_config_rpc.dart';
import 'package:upgradeall/data/repository_catalog.dart';
import 'package:upgradeall/linux/linux_getter_adapter.dart';

void main() {
  test(
    'Linux loads the bundled getter and downloads from one shared package ID',
    () async {
      final temp = await Directory.systemTemp.createTemp('upa linux ');
      addTearDown(() => temp.delete(recursive: true));
      final root = '${temp.path}/getter';
      final appearance = File('${temp.path}/config/appearance.json');
      LinuxGetterAdapter open() => LinuxGetterAdapter(
        directory: root,
        // This test checks the bridge with an isolated library.
        trackWindowsSelf: false,
        libraryPath:
            Platform.environment['UPA_BRIDGE'] ??
            File(
              'build/linux/x64/release/bundle/lib/libapi_proxy.so',
            ).absolute.path,
      );
      final getter = open();
      expect((await getter.loadSnapshot()).apps, isEmpty);
      expect(File('$root/main.db').existsSync(), isTrue);
      final settings = LinuxAppSettings(file: appearance);
      await settings.restore();
      settings.setUseDynamicColor(false);
      final restored = LinuxAppSettings(file: appearance);
      await restored.restore();
      expect(restored.useDynamicColor, isFalse);

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response.write('UPA Linux');
        await request.response.close();
      });
      const id = 'generic/example';
      File(
        '$root/etc/portage/repos.conf',
      ).writeAsStringSync('[local]\npriority = 100\n');
      final dir = Directory('$root/repo/local/$id')
        ..createSync(recursive: true);
      File('${dir.path}/metadata.jsonc').writeAsStringSync('''
{"type":"generic","generic":{"id":"example"},"platforms":["android","linux"]}
''');
      final script = File('${dir.path}/9999.lua');
      final expectedPlatform = Platform.isWindows ? 'windows' : 'linux';
      final header = '''#!/bin/upa-lua v1
assert(getter.platform == "$expectedPlatform" and not getter.has_bridge("google_play"))
''';
      script.writeAsStringSync(
        '''${header}return package_version { name = "Example" }
''',
      );
      final packages = await repositoryCatalogSourceFor(
        getter,
      )!.listRepositoryPackages();
      expect(packages.packages.single.packageId, id);
      expect(packages.packages.single.platforms, ['android', 'linux']);
      await trackPackageInWorld(
        GetterConfigRpcClient(getter),
        id,
        repositoryId: 'local',
      );
      expect(await listTrackedRepositories(getter), {id: 'local'});
      final tracked = (await open().loadSnapshot()).apps.single;
      expect(tracked.id, id);
      expect(tracked.platforms, ['android', 'linux']);
      expect(tracked.name, 'Example');

      for (final permission in ['source:google_play', 'bridge:google_play']) {
        await getter.jsonRpc('permissions.grant', {'id': permission});
      }
      final play =
          '''${header}local result = getter.provider.google_play.update_candidates {package_name="com.example.app"}
assert(not result.available)
''';
      script.writeAsStringSync(
        '''${play}return package_version { name="No bridge", updates=result.candidates }
''',
      );
      final missing = await getter.checkPackageForUpdate(id);
      expect(
        missing.diagnostics.first.code,
        'provider.google_play.bridge_unavailable',
      );
      expect(missing.action, isNull);
      script.writeAsStringSync(
        '''${play}return package_version { name="Fallback" }
''',
      );
      final empty = await getter.checkPackageForUpdate(id);
      expect(empty.update.status, 'no_candidates');
      expect(empty.package.name, 'Fallback');
      script.writeAsStringSync('''${play}return package_version {
  name="Fallback", updates={{version="2",artifacts={{name="test.txt",url="http://127.0.0.1:${server.port}/test.txt"}}}}
}
''');
      final check = await getter.checkPackageForUpdate(id);
      expect(check.update.selectedVersion, '2');
      final changed = getter.runtimeNotificationEnvelopes().first;
      final task = await getter.submitRuntimeAction(check.action!.actionId);
      expect(
        task.downloadedFile,
        isNotNull,
        reason: task.currentDiagnostic?.message,
      );
      expect(
        File(task.downloadedFile!.localPath).readAsStringSync(),
        'UPA Linux',
      );
      expect(
        (await changed.timeout(const Duration(seconds: 3))).kind,
        'task_changed',
      );
      expect((await getter.listRuntimeTasks()).single.taskId, task.taskId);
      await untrackPackageFromWorld(GetterConfigRpcClient(getter), id);
      expect((await getter.loadSnapshot()).apps, isEmpty);
    },
  );
}
