import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/cli_getter_adapter.dart';
import 'package:upgradeall/data/backup_bundle.dart';
import 'package:upgradeall/data/getter_rpc.dart';

void main() {
  String requireGetterCli() {
    final getterCli = Platform.environment['GETTER_CLI_BIN'];
    if (getterCli == null || getterCli.isEmpty) {
      fail('GETTER_CLI_BIN must point to the built getter-cli binary');
    }
    return getterCli;
  }

  test(
    'Dart GetterBackupService exports and restores realistic state against real getter-cli',
    () async {
      final getterCli = requireGetterCli();
      final temp = Directory.systemTemp.createTempSync('upa-backup-e2e-');
      addTearDown(() => temp.deleteSync(recursive: true));

      final srcDir = Directory('${temp.path}/src')..createSync();
      final dstDir = Directory('${temp.path}/dst')..createSync();

      // Seed realistic source state including legacy absolute autogen location,
      // generated + local recipes, world/sets/package.env/env, make.conf.lua
      // with URL credentials, and etc/permissions.
      Directory('${srcDir.path}/etc/portage/sets').createSync(recursive: true);
      Directory('${srcDir.path}/etc/portage/env').createSync(recursive: true);
      Directory('${srcDir.path}/var/lib/portage').createSync(recursive: true);
      Directory(
        '${srcDir.path}/repo/autogen/android/org.example.gen',
      ).createSync(recursive: true);
      Directory(
        '${srcDir.path}/repo/local/android/org.example.local',
      ).createSync(recursive: true);

      File('${srcDir.path}/etc/portage/repos.conf').writeAsStringSync(
        '[autogen]\n'
        'location = ${srcDir.path}/repo/autogen\n'
        'priority = -100\n'
        'auto-sync = no\n\n'
        '[local]\n'
        'location = ${srcDir.path}/repo/local\n'
        'priority = 100\n'
        'auto-sync = no\n\n'
        '[official]\n'
        'sync-type = git\n'
        'sync-uri = https://alice:secret_pat@example.invalid/rules.git\n'
        'priority = 50\n',
      );
      File('${srcDir.path}/etc/portage/make.conf.lua').writeAsStringSync(
        'http_proxy = "http://bob:hunter2@proxy.local:8080"\n',
      );
      File('${srcDir.path}/etc/portage/package.env').writeAsStringSync(
        'android/org.example.gen fast\n',
      );
      File('${srcDir.path}/etc/portage/env/fast.lua').writeAsStringSync(
        'MAKEOPTS = "-j4"\n',
      );
      File('${srcDir.path}/etc/portage/sets/daily').writeAsStringSync(
        'android/org.example.local::local\n',
      );
      File('${srcDir.path}/var/lib/portage/world').writeAsStringSync(
        '# pin-version: 1.2.3\n'
        '# note: generated app\n'
        'android/org.example.gen::autogen\n',
      );
      File('${srcDir.path}/var/lib/portage/world_sets').writeAsStringSync(
        '@daily\n',
      );
      File('${srcDir.path}/etc/permissions').writeAsStringSync(
        'source:github\nallow_free_network\n',
      );
      File(
        '${srcDir.path}/repo/autogen/android/org.example.gen/metadata.jsonc',
      ).writeAsStringSync(
        '{"name": "Gen App", "permissions": ["allow_free_network"]}\n',
      );
      File(
        '${srcDir.path}/repo/autogen/android/org.example.gen/9999.lua',
      ).writeAsStringSync('#!/bin/upa-lua v1\nreturn {}\n');
      File(
        '${srcDir.path}/repo/local/android/org.example.local/metadata.jsonc',
      ).writeAsStringSync('{"name": "Local App"}\n');

      final srcAdapter = CliGetterAdapter(
        executable: getterCli,
        dataDir: srcDir.path,
      );
      final dstAdapter = CliGetterAdapter(
        executable: getterCli,
        dataDir: dstDir.path,
      );

      // 1. Export through the real Dart GetterBackupService -> real getter-cli.
      final exported = await GetterBackupService(srcAdapter).exportBundle();
      expect(
        exported.warnings.map((w) => w.code),
        contains('backup.redacted_url_credentials'),
      );

      // 2. Encode to JSON and parse back through Dart parseBackupBundle.
      final encoded = exported.encode();
      expect(encoded, isNot(contains('secret_pat')));
      expect(encoded, isNot(contains('hunter2')));
      expect(encoded, isNot(contains(srcDir.path)));

      final parsed = parseBackupBundle(encoded);
      final inspection = inspectBackupBundle(parsed);
      expect(
        inspection.permissions,
        containsAll(<String>['source:github', 'allow_free_network']),
      );
      expect(
        inspection.localRepoFiles,
        contains('repo/autogen/android/org.example.gen/metadata.jsonc'),
      );
      expect(
        inspection.hooksAndScripts,
        contains('repo/autogen/android/org.example.gen/9999.lua'),
      );

      // 3. Restore without permission opt-in (ADR-0015): etc/permissions skipped.
      final dstService = GetterBackupService(dstAdapter);
      final reportNoPerms = await dstService.restoreBundle(
        parsed,
        restorePermissions: false,
      );
      expect(reportNoPerms.ok, isTrue);
      expect(reportNoPerms.permissionsRestored, isFalse);
      expect(reportNoPerms.skipped, contains('etc/permissions'));

      // Verify restored packages resolve via real getter-cli on dstDir!
      final tracked = dstAdapter.listTrackedPackages();
      final gen = tracked.singleWhere(
        (p) => p.id == 'android/org.example.gen',
      );
      expect(gen.pinVersion, '1.2.3');
      expect(gen.packageResolution, 'official_repository_package');

      final local = tracked.singleWhere(
        (p) => p.id == 'android/org.example.local',
      );
      expect(local.packageResolution, 'official_repository_package');

      // Verify zero granted permissions before explicit opt-in.
      final permsBefore = await dstAdapter.jsonRpcMap('permissions.list');
      final grantedBefore = (permsBefore['permissions'] as List)
          .whereType<Map>()
          .where((p) => p['granted'] == true)
          .toList();
      expect(grantedBefore, isEmpty);

      // 4. Restore with explicit restorePermissions: true.
      final reportWithPerms = await dstService.restoreBundle(
        parsed,
        restorePermissions: true,
      );
      expect(reportWithPerms.ok, isTrue);
      expect(reportWithPerms.permissionsRestored, isTrue);

      final permsAfter = await dstAdapter.jsonRpcMap('permissions.list');
      final grantedAfter = (permsAfter['permissions'] as List)
          .whereType<Map>()
          .where((p) => p['granted'] == true)
          .map((p) => p['id'])
          .toList();
      expect(
        grantedAfter,
        containsAll(<String>['source:github', 'allow_free_network']),
      );
    },
  );

  test(
    'Dart GetterBackupService rejects file-vs-directory conflict atomically via real getter-cli',
    () async {
      final getterCli = requireGetterCli();
      final temp = Directory.systemTemp.createTempSync('upa-backup-atomic-');
      addTearDown(() => temp.deleteSync(recursive: true));

      final dstDir = Directory('${temp.path}/dst')..createSync();
      Directory('${dstDir.path}/var/lib/portage').createSync(recursive: true);
      File(
        '${dstDir.path}/var/lib/portage/world',
      ).writeAsStringSync('android/org.keep.me\n');
      Directory(
        '${dstDir.path}/etc/portage/repos.conf',
      ).createSync(recursive: true);
      File(
        '${dstDir.path}/etc/portage/repos.conf/10-existing.conf',
      ).writeAsStringSync('[existing]\npriority = 10\n');

      final bundle = const BackupBundle(
        files: <BackupFile>[
          BackupFile(
            path: 'var/lib/portage/world',
            content: 'android/org.should.not.write\n',
          ),
          BackupFile(
            path: 'etc/portage/repos.conf',
            content: '[official]\npriority = 100\n',
          ),
        ],
      );

      final dstAdapter = CliGetterAdapter(
        executable: getterCli,
        dataDir: dstDir.path,
      );
      final report = await GetterBackupService(dstAdapter).restoreBundle(bundle);
      expect(report.ok, isFalse);
      expect(
        File('${dstDir.path}/var/lib/portage/world').readAsStringSync(),
        'android/org.keep.me\n',
      );
    },
  );
}
