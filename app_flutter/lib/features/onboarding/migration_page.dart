import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../getter_adapter.dart';
import '../../legacy_migration_platform.dart';

class MigrationPage extends StatefulWidget {
  const MigrationPage({
    super.key,
    required this.getter,
    required this.legacyMigrationPlatform,
  });

  final GetterAdapter getter;
  final LegacyMigrationPlatform legacyMigrationPlatform;

  @override
  State<MigrationPage> createState() => _MigrationPageState();
}

class _MigrationPageState extends State<MigrationPage> {
  List<MigrationReportSummary> _reports = const <MigrationReportSummary>[];
  LegacyMigrationImportResult? _importResult;
  String? _status;
  GetterError? _error;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _loadMigrationReports();
  }

  Future<void> _loadMigrationReports() async {
    try {
      final reports = await widget.getter.readMigrationReports();
      if (!mounted) return;
      setState(() {
        _reports = reports;
      });
    } on GetterBridgeException {
      // Reports are best-effort on page open. The explicit migration action
      // surfaces bridge errors to the user.
    }
  }

  Future<void> _startMigration() async {
    setState(() {
      _running = true;
      _status = 'Preparing legacy Room database';
      _error = null;
    });

    try {
      final candidate = await widget.legacyMigrationPlatform
          .prepareLegacyRoomImport();
      if (!mounted) return;
      if (!candidate.found || candidate.databasePath == null) {
        setState(() {
          _status = candidate.message ?? 'No legacy Room database found';
          _running = false;
        });
        return;
      }

      final importResult = await widget.getter.importLegacyRoomDatabase(
        candidate.databasePath!,
      );
      final reports = await widget.getter.readMigrationReports();
      if (!mounted) return;
      setState(() {
        _importResult = importResult;
        _reports = reports;
        _status = importResult.alreadyImported
            ? 'Legacy migration was already completed'
            : 'Legacy migration imported ${importResult.importedRecords} records';
        _running = false;
      });
    } on GetterBridgeException catch (error) {
      var reports = _reports;
      try {
        reports = await widget.getter.readMigrationReports();
      } on GetterBridgeException {
        // Keep the reports already on screen if the bridge cannot list them.
      }
      if (!mounted) return;
      setState(() {
        _error = error.error;
        _status = error.error.message;
        _reports = reports;
        _running = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = GetterError(
          code: 'platform.legacy_migration_error',
          message: 'Legacy migration platform adapter failed',
          detail: error.toString(),
        );
        _status = 'Legacy migration platform adapter failed';
        _running = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final canImportLegacyRoom = widget.getter.supportsLegacyRoomImport;
    return Scaffold(
      key: AppKeys.migrationRoute,
      appBar: AppBar(title: const Text('Legacy migration')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ElevatedButton.icon(
            key: AppKeys.startLegacyMigration,
            onPressed: _running || !canImportLegacyRoom
                ? null
                : _startMigration,
            icon: const Icon(Icons.move_down),
            label: Text(_running ? 'Migrating…' : 'Start legacy migration'),
          ),
          if (!canImportLegacyRoom)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                key: AppKeys.migrationBridgeUnavailable,
                'Getter migration bridge is not connected',
              ),
            ),
          const SizedBox(height: 16),
          if (_status == null && _reports.isEmpty)
            const Text(
              key: AppKeys.migrationReady,
              'Ready to show migration reports',
            ),
          if (_status != null) Text(key: AppKeys.migrationStatus, _status!),
          if (_importResult != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                key: AppKeys.migrationImported,
                '${_importResult!.trackedPackages.length} tracked packages after import',
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                key: AppKeys.migrationError,
                '${_error!.code}: ${_error!.message}',
              ),
            ),
          if (_reports.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text('Reports', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ListView.builder(
              key: AppKeys.migrationReportsList,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _reports.length,
              itemBuilder: (context, index) {
                final report = _reports[index];
                return ListTile(
                  title: Text(report.code),
                  subtitle: Text(
                    '${report.message} • imported ${report.importedRecords}',
                  ),
                  trailing: report.ok
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.error, color: Colors.red),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

