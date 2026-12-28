import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/legacy_migration_platform.dart';
import 'package:upgradeall/native_getter_adapter.dart';

import 'fixtures/legacy_room_v17_wal.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('native bridge imports a copied legacy Room database', (
    tester,
  ) async {
    await _resetAppData();
    await _installLegacyRoomFixture();

    final candidate = await const MethodChannelLegacyMigrationPlatform()
        .prepareLegacyRoomImport();

    expect(candidate.found, isTrue);
    final copy = candidate.databasePath!;
    expect(
      copy,
      '${_packageDataDir.path}/no_backup/legacy-room/$_legacyDbName',
    );
    expect(File(copy).existsSync(), isTrue);

    const adapter = MethodChannelGetterAdapter();
    final result = await adapter.importLegacyRoomDatabase(copy);

    for (final suffix in _sqliteSuffixes) {
      expect(File('$copy$suffix').existsSync(), isFalse);
    }
    for (final entry in legacyRoomV17.entries) {
      final source = File('${_databasesDir.path}/${entry.key}');
      expect(await source.readAsBytes(), orderedEquals(entry.value));
    }

    expect(result.alreadyImported, isFalse);
    expect(result.importedRecords, 1);
    expect(result.trackedPackages, hasLength(1));
    expect(result.trackedPackages.single.id, 'android/org.fdroid.fdroid');
    expect(result.trackedPackages.single.favorite, isTrue);
    expect(result.trackedPackages.single.pinVersion, '1.10.0');
    expect(result.sourceCounts?.appRows, 1);
    expect(result.sourceCounts?.extraAppRows, 1);

    final reports = await adapter.readMigrationReports();
    expect(
      reports.map((report) => report.code),
      contains('migration.imported'),
    );
  });

  testWidgets('native bridge previews and applies installed autogen for self', (
    tester,
  ) async {
    await _resetAppData();

    const adapter = MethodChannelGetterAdapter();
    final preview = await adapter.previewInstalledAutogen(
      options: const InstalledAutogenScanOptions(includeSelf: true),
    );

    expect(preview.scanStats, isNotNull);
    expect(preview.scanStats!.totalSeen, greaterThan(0));
    expect(
      preview.candidates.map((candidate) => candidate.packageId),
      contains(_selfPackageId),
    );

    final result = await adapter.applyInstalledAutogen(
      preview,
      acceptedPackageIds: const <String>[_selfPackageId],
    );

    expect(result.appliedCount, 1);
    expect(
      result.applied.map((package) => package.packageId),
      contains(_selfPackageId),
    );
  });
}

const _debugPackageName = 'net.xzos.upgradeall.debug';
const _selfPackageId = 'android/app/$_debugPackageName';
const _legacyDbName = 'app_metadata_database.db';
const _sqliteSuffixes = ['', '-wal', '-shm', '-journal'];

Directory get _packageDataDir => Directory('/data/user/0/$_debugPackageName');
Directory get _databasesDir => Directory('${_packageDataDir.path}/databases');
Directory get _filesDir => Directory('${_packageDataDir.path}/files');
File get _legacyDatabase => File('${_databasesDir.path}/$_legacyDbName');

Future<void> _resetAppData() async {
  final getter = Directory('${_filesDir.path}/getter');
  if (await getter.exists()) {
    await getter.delete(recursive: true);
  }
  for (final suffix in _sqliteSuffixes) {
    final file = File('${_legacyDatabase.path}$suffix');
    if (await file.exists()) {
      await file.delete();
    }
  }
}

Future<void> _installLegacyRoomFixture() async {
  await _databasesDir.create(recursive: true);
  for (final entry in legacyRoomV17.entries) {
    final file = File('${_databasesDir.path}/${entry.key}');
    await file.writeAsBytes(entry.value, flush: true);
  }
}
