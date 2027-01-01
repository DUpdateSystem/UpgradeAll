import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/getter_config_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/repository_catalog.dart';
import 'package:upgradeall/linux/linux_getter_adapter.dart';

// Real Dart FFI -> api_proxy -> getter integration test. Only the upstream
// GitHub Releases server and Git repository are local fixtures.
void main() {
  test(
    'desktop syncs a repository, tracks a package, detects and downloads an update',
    () async {
      final temp = await Directory.systemTemp.createTemp('upa-desktop-e2e-');
      addTearDown(() => temp.delete(recursive: true));

      final library =
          Platform.environment['UPA_BRIDGE'] ??
          File(
            '../core-getter/src/main/rust/api_proxy/target/debug/libapi_proxy.so',
          ).absolute.path;
      expect(
        File(library).existsSync(),
        isTrue,
        reason:
            'Build api_proxy first or run: just test-flutter-desktop-native-integration',
      );
      final root = '${temp.path}/getter';
      LinuxGetterAdapter open() =>
          LinuxGetterAdapter(directory: root, libraryPath: library);

      final artifact = utf8.encode('UpgradeAll integration test artifact');
      final requests = <String>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final base = 'http://127.0.0.1:${server.port}';
      const assetName = 'example-linux-x86_64.bin';

      Map<String, Object?> release(String tag) => <String, Object?>{
        'tag_name': tag,
        'draft': false,
        'prerelease': false,
        'body': 'Release $tag',
        'assets': [
          {
            'name': assetName,
            'browser_download_url': '$base/download/$tag/$assetName',
            'size': artifact.length,
            'content_type': 'application/octet-stream',
          },
          {
            'name': 'example-windows-x86_64.exe',
            'browser_download_url': '$base/download/$tag/windows.exe',
            'size': 1,
          },
        ],
      };
      server.listen((request) async {
        final path = request.uri.path;
        requests.add(path);
        if (path == '/repos/example/example/releases') {
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode([release('v2.0.0'), release('v1.0.0')]),
          );
        } else if (path == '/download/v2.0.0/$assetName') {
          request.response.add(artifact);
        } else {
          request.response.statusCode = HttpStatus.notFound;
        }
        await request.response.close();
      });

      final getter = open();
      final initial = await getter.loadSnapshot();
      expect(initial.apps, isEmpty);
      expect(File('$root/main.db').existsSync(), isTrue);
      expect((await getter.jsonRpc('world.list') as Map)['entries'], isEmpty);
      final identity = await getter.localSettings('node_id');
      final backup = await getter.localSettings('backup');
      expect(identity['node_id'], isA<String>());
      expect(
        (backup['node_id_file'] as Map)['content'],
        '${identity['node_id']}\n',
      );
      final portable = await getter.jsonRpcMap('backup.export');
      expect(portable['bundle'] as Map, isNot(contains('node_id_file')));
      final cli = Platform.environment['GETTER_CORE_BIN'];
      if (cli != null) {
        final result = await Process.run(cli, [
          '--data-dir',
          root,
          'config',
          'node-id',
        ]);
        expect(result.exitCode, 0, reason: result.stderr.toString());
        expect(
          jsonDecode(result.stdout as String)['data']['node_id'],
          identity['node_id'],
        );
      }

      const id = 'generic/example';
      const repo = 'integration';
      final upstream = Directory('${temp.path}/upstream')
        ..createSync(recursive: true);

      Future<String> git(List<String> args) async {
        final result = await Process.run('git', [
          '-c',
          'user.name=UpgradeAll Test',
          '-c',
          'user.email=test@example.invalid',
          '-c',
          'commit.gpgsign=false',
          '-c',
          'core.hooksPath=/dev/null',
          '-C',
          upstream.path,
          ...args,
        ]);
        expect(
          result.exitCode,
          0,
          reason: 'git ${args.join(' ')} failed: ${result.stderr}',
        );
        return (result.stdout as String).trim();
      }

      final package = Directory('${upstream.path}/$id')
        ..createSync(recursive: true);
      File('${package.path}/metadata.jsonc').writeAsStringSync(
        jsonEncode({
          'type': 'generic',
          'display_name': 'Integration Example',
          'generic': {'id': 'example'},
          'platforms': ['linux'],
          'lua': {
            '9999.lua': {
              'permission': ['allow_free_network'],
            },
          },
        }),
      );
      File('${package.path}/9999.lua').writeAsStringSync('''
#!/bin/upa-lua v1
local github_releases = require("luaclass.github_releases")
local result = github_releases.release_candidates {
  owner = "example",
  repo = "example",
  api_base_url = "$base",
  web_base_url = "$base",
  asset = { include = "[.]bin" },
}
return package_version {
  name = "Integration Example",
  source_priority = { "github" },
  updates = result.candidates,
}
''');
      await git(['init', '--initial-branch=main']);
      await git(['add', '.']);
      await git(['commit', '-m', 'Add integration test package']);
      final revision = await git(['rev-parse', 'HEAD']);

      final config = File('$root/etc/portage/repos.conf');
      config.parent.createSync(recursive: true);
      config.writeAsStringSync('''
[$repo]
location = repo/$repo
sync-type = git
sync-uri = ${upstream.uri}
sync-git-branch = main
priority = 100
''');

      for (final permission in [
        'allow_free_network',
        'source:github',
        'network:host:api.github.com',
      ]) {
        await getter.jsonRpc('permissions.grant', {'id': permission});
      }

      final synced =
          await getter.jsonRpc('repo.sync', {
                'repos': [repo],
              })
              as Map;
      expect(synced['changed_repos'], [repo], reason: jsonEncode(synced));
      expect((synced['repo_results'] as List).single['post_rev'], revision);
      expect(File('$root/repo/$repo/$id/9999.lua').existsSync(), isTrue);

      final catalog = await repositoryCatalogSourceFor(
        getter,
      )!.listRepositoryPackages();
      expect(catalog.packages.map((p) => p.packageId), contains(id));

      final rpc = GetterConfigRpcClient(getter);
      await trackPackageInWorld(rpc, id, repositoryId: repo);
      expect(await listTrackedRepositories(getter), {id: repo});

      final tracked = (await getter.loadSnapshot()).apps.single;
      expect(tracked.id, id);
      expect(tracked.repositoryId, repo);
      expect(tracked.name, 'Integration Example');
      expect(tracked.platforms, ['linux']);

      final update = await getter.checkPackageForUpdate(
        id,
        repositoryId: repo,
        installedVersion: '1.0.0',
      );
      final reason = update.diagnostics
          .map((d) => '${d.code}: ${d.message}')
          .join(' | ');
      expect(update.update.status, 'update_available', reason: reason);
      expect(update.update.selectedVersion, anyOf('v2.0.0', '2.0.0'));
      expect(requests, contains('/repos/example/example/releases'));
      expect(update.action, isNotNull, reason: reason);

      final latest = await getter.checkPackageForUpdate(
        id,
        repositoryId: repo,
        installedVersion: '2.0.0',
      );
      expect(latest.update.status, 'up_to_date');

      final download = await getter.checkPackageForUpdate(
        id,
        repositoryId: repo,
        installedVersion: '1.0.0',
      );
      final task = await getter.submitRuntimeAction(download.action!.actionId);
      expect(
        task.downloadedFile,
        isNotNull,
        reason: task.currentDiagnostic?.message,
      );
      expect(File(task.downloadedFile!.localPath).readAsBytesSync(), artifact);
      expect(requests, contains('/download/v2.0.0/$assetName'));
      expect(requests.where((p) => p.endsWith('windows.exe')), isEmpty);

      final reopened = (await open().loadSnapshot()).apps.single;
      expect(reopened.id, id);
      expect(reopened.repositoryId, repo);

      await untrackPackageFromWorld(rpc, id);
      expect((await open().loadSnapshot()).apps, isEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
