import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../legacy_migration_platform.dart';
import '../../shared/upgradeall_logo.dart';
import '../../shared/window_size.dart';

class MigrationPage extends StatefulWidget {
  const MigrationPage({
    super.key,
    required this.getter,
    required this.legacyMigrationPlatform,
    this.onStartupComplete,
  });

  /// At startup, run immediately and release the shell only after success.
  final Future<void> Function()? onStartupComplete;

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
    if (widget.onStartupComplete != null) {
      _startMigration();
    } else {
      _loadMigrationReports();
    }
  }

  Future<void> _loadMigrationReports() async {
    try {
      final reports = await widget.getter.readMigrationReports();
      if (!mounted) return;
      setState(() {
        _reports = reports;
      });
    } catch (error) {
      if (mounted) setState(() => _error ??= _migrationError(error));
    }
  }

  GetterError _migrationError(Object error) => error is GetterBridgeException
      ? error.error
      : GetterError(
          code: 'platform.legacy_migration_error',
          message: 'Legacy migration failed',
          detail: error.toString(),
        );

  Future<void> _startMigration() async {
    if (_running) return;
    final getter = widget.getter;
    final finishStartup = widget.onStartupComplete;
    final shell = context.getElementForInheritedWidgetOfExactType<ShellScope>();
    setState(() {
      _running = true;
      _status = 'Preparing legacy Room database';
      _importResult = null;
      _error = null;
    });

    try {
      final candidate = await widget.legacyMigrationPlatform
          .prepareLegacyRoomImport();
      // Android removes the prepared copy in import's finally, even if we left.
      final result = candidate.found
          ? await getter.importLegacyRoomDatabase(candidate.databasePath!)
          : null;
      if (result != null && shell != null && shell.mounted) {
        (shell.widget as ShellScope).notifier!.reloadSnapshot();
      }
      if (!mounted) return;
      if (finishStartup != null) {
        await finishStartup();
        if (mounted && result != null && !result.alreadyImported) {
          _showImportSummary(result);
        }
        return;
      }
      setState(() {
        _importResult = result;
        _status = result == null
            ? candidate.message ?? 'No legacy Room database found'
            : _importStatus(result);
        _running = false;
      });
      if (result != null) await _loadMigrationReports();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _migrationError(error);
        _status = null;
        _running = false;
      });
      if (finishStartup == null) await _loadMigrationReports();
    }
  }

  String _importStatus(LegacyMigrationImportResult result) =>
      result.alreadyImported
      ? 'Legacy migration was already completed'
      : 'Legacy migration imported ${result.importedRecords} records';

  Widget _recoveryNote(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(AppLocalizations.of(context).legacyRecoveryNote),
  );

  Widget _warning(MigrationWarningSummary warning) =>
      Text('${warning.code}: ${warning.message}');

  List<Widget> _importDetails(LegacyMigrationImportResult result) => [
    Text(
      key: AppKeys.migrationImported,
      '${result.trackedPackages.length} tracked packages after import',
    ),
    ...result.warnings.map(_warning),
    for (final package in result.trackedPackages)
      if (package.packageResolution == 'missing_package_definition')
        Text('Missing package definition: ${package.id}'),
  ];

  void _showImportSummary(LegacyMigrationImportResult result) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _importStatus(result),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              _recoveryNote(context),
              ..._importDetails(result),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(MaterialLocalizations.of(context).closeButtonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_running && widget.onStartupComplete != null) {
      return const Scaffold(
        body: SafeSystemInsets(
          top: true,
          child: Center(
            child: SpinningUpgradeAllLogo(spinning: true, size: 96),
          ),
        ),
      );
    }
    final canImportLegacyRoom = widget.getter.supportsLegacyRoomImport;
    return Scaffold(
      key: AppKeys.migrationRoute,
      appBar: AppBar(title: const Text('Legacy migration')),
      body: SafeSystemInsets(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            ElevatedButton.icon(
              key: AppKeys.startLegacyMigration,
              onPressed: _running || !canImportLegacyRoom
                  ? null
                  : _startMigration,
              icon: const Icon(Icons.move_down),
              label: Text(
                _running
                    ? 'Migrating…'
                    : _error != null
                    ? AppLocalizations.of(context).retry
                    : 'Start legacy migration',
              ),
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
            if (_status == null && _error == null && _reports.isEmpty)
              const Text(
                key: AppKeys.migrationReady,
                'Ready to show migration reports',
              ),
            if (_status != null) Text(key: AppKeys.migrationStatus, _status!),
            if (_importResult != null || _reports.isNotEmpty)
              _recoveryNote(context),
            if (_importResult != null) ..._importDetails(_importResult!),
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
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${report.message} • imported ${report.importedRecords}',
                        ),
                        ...report.warnings.map(_warning),
                      ],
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
      ),
    );
  }
}
