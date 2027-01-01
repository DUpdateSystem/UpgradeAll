import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../legacy_migration_platform.dart';
import '../../shared/abi_mismatch.dart';
import '../../shared/page_layout.dart';
import '../../shared/upgradeall_logo.dart';
import '../../shared/widgets.dart';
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
  _MigrationStatus? _status;
  String? _statusDetail;
  LegacyMigrationImportResult? _statusResult;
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
      _status = _MigrationStatus.preparing;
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
        _statusResult = result;
        _statusDetail = candidate.message;
        _status = result == null
            ? _MigrationStatus.noDatabase
            : _MigrationStatus.imported;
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

  String _statusText(AppLocalizations l10n) {
    switch (_status!) {
      case _MigrationStatus.preparing:
        return l10n.migrationPreparing;
      case _MigrationStatus.noDatabase:
        final detail = _statusDetail;
        if (detail != null &&
            Localizations.localeOf(context).languageCode == 'en') {
          return detail;
        }
        return l10n.migrationNoDatabase;
      case _MigrationStatus.imported:
        final result = _statusResult!;
        return result.alreadyImported
            ? l10n.migrationAlreadyDone
            : l10n.migrationImported(result.importedRecords);
    }
  }

  Widget _recoveryNote(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(AppLocalizations.of(context).legacyRecoveryNote),
  );

  Widget _warning(BuildContext context, MigrationWarningSummary warning) =>
      Text(AppLocalizations.of(context).migrationWarning(warning.message));

  List<Widget> _importDetails(
    BuildContext context,
    LegacyMigrationImportResult result,
  ) => [
    Text(
      key: AppKeys.migrationImported,
      AppLocalizations.of(
        context,
      ).migrationTrackedAfter(result.trackedPackages.length),
    ),
    ...result.warnings.map((w) => _warning(context, w)),
    for (final package in result.trackedPackages)
      if (package.packageResolution == 'missing_package_definition')
        Text(
          AppLocalizations.of(context).migrationMissingDefinition(package.id),
        ),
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
                result.alreadyImported
                    ? AppLocalizations.of(context).migrationAlreadyDone
                    : AppLocalizations.of(
                        context,
                      ).migrationImported(result.importedRecords),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              _recoveryNote(context),
              ..._importDetails(context, result),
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
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      key: AppKeys.migrationRoute,
      appBar: PageAppBar(title: Text(l10n.migrationTitle)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            children: <Widget>[
              GroupedCard(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (_status == null &&
                            _error == null &&
                            _reports.isEmpty)
                          Text(
                            key: AppKeys.migrationReady,
                            l10n.migrationReady,
                          ),
                        if (_status != null)
                          Text(key: AppKeys.migrationStatus, _statusText(l10n)),
                        if (_error != null)
                          Text(
                            key: AppKeys.migrationError,
                            abiMismatchOf(_error)?.localizedMessage(l10n) ??
                                (l10n.localeName.startsWith('en')
                                    ? _error!.message
                                    : l10n.migrationFailed),
                            style: TextStyle(color: scheme.error),
                          ),
                        if (_importResult != null || _reports.isNotEmpty)
                          _recoveryNote(context),
                        if (_importResult != null)
                          ..._importDetails(context, _importResult!),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          key: AppKeys.startLegacyMigration,
                          onPressed: _running || !canImportLegacyRoom
                              ? null
                              : _startMigration,
                          icon: const Icon(Icons.move_down),
                          label: Text(
                            _running
                                ? l10n.migrationRunning
                                : _error != null
                                ? l10n.retry
                                : l10n.migrationStart,
                          ),
                        ),
                        if (!canImportLegacyRoom)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              key: AppKeys.migrationBridgeUnavailable,
                              l10n.migrationBridgeUnavailable,
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_reports.isNotEmpty) ...<Widget>[
                SectionHeader(l10n.migrationReports),
                GroupedCard(
                  key: AppKeys.migrationReportsList,
                  children: <Widget>[
                    for (final report in _reports)
                      ListTile(
                        leading: report.ok
                            ? Icon(Icons.check_circle, color: scheme.primary)
                            : Icon(Icons.error, color: scheme.error),
                        title: Text(report.message),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.migrationReportImported(
                                report.message,
                                report.importedRecords,
                              ),
                            ),
                            ...report.warnings.map((w) => _warning(context, w)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _MigrationStatus { preparing, noDatabase, imported }
