import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/user_facing_error.dart';
import 'autogen_platform.dart';
import 'autogen_skipped_tile.dart';
import 'autogen_url_parser.dart';
import 'installed_app_picker_dialog.dart';
import 'repository_existence_checker.dart';
import '../../shared/window_size.dart';

/// Page 2 of Autogen: dedicated form for one forge (GitHub or GitLab)
/// Android APK autogen.
class ForgeAutogenPage extends StatefulWidget {
  const ForgeAutogenPage({
    super.key,
    required this.getter,
    required this.forge,
    this.initialOwner = '',
    this.initialRepository = '',
    this.initialHost,
    this.platform = const MethodChannelAutogenPlatform(),
    this.checker,
  });

  final GetterAdapter getter;
  final AutogenForge forge;
  final String initialOwner;
  final String initialRepository;
  final String? initialHost;
  final AutogenPlatform platform;
  final RepositoryExistenceChecker? checker;

  @override
  State<ForgeAutogenPage> createState() => _ForgeAutogenPageState();
}

class _ForgeAutogenPageState extends State<ForgeAutogenPage> {
  late final TextEditingController _owner = TextEditingController(
    text: widget.initialOwner,
  );
  late final TextEditingController _repo = TextEditingController(
    text: widget.initialRepository,
  );
  late final TextEditingController _host = TextEditingController(
    text: widget.initialHost ?? '',
  );
  final TextEditingController _androidPackage = TextEditingController();
  final TextEditingController _displayName = TextEditingController();
  late final RepositoryExistenceChecker _checker =
      widget.checker ?? RepositoryExistenceChecker();

  bool _running = false;
  bool _checking = false;
  RepositoryCheckResult? _checkResult;
  InstalledAutogenPreview? _previewResult;
  InstalledAutogenApplyResult? _applyResult;
  GetterError? _error;
  GitlabAutogenInput? _gitlabInput;

  bool get _isGitlab => widget.forge == AutogenForge.gitlab;

  @override
  void initState() {
    super.initState();
    for (final controller in <TextEditingController>[
      _owner,
      _repo,
      _host,
      _androidPackage,
      _displayName,
    ]) {
      controller.addListener(_invalidatePreview);
    }
  }

  /// A preview belongs to the inputs it was generated from. Drop it as soon
  /// as any field changes so a stale candidate cannot be applied.
  void _invalidatePreview() {
    if (_previewResult == null && _applyResult == null) return;
    setState(() {
      _previewResult = null;
      _applyResult = null;
    });
  }

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      _owner,
      _repo,
      _host,
      _androidPackage,
      _displayName,
    ]) {
      controller.removeListener(_invalidatePreview);
    }
    _owner.dispose();
    _repo.dispose();
    _host.dispose();
    _androidPackage.dispose();
    _displayName.dispose();
    super.dispose();
  }

  Future<void> _pickInstalledApp() async {
    final picked = await showInstalledAppPickerDialog(
      context,
      platform: widget.platform,
    );
    if (picked == null || !mounted) return;
    setState(() => _androidPackage.text = picked);
  }

  Future<void> _checkRepository() async {
    setState(() {
      _checking = true;
      _checkResult = null;
    });
    final result = await _checker.check(
      forge: widget.forge,
      owner: _owner.text,
      repository: _repo.text,
      gitlabHost: _isGitlab ? _host.text : null,
    );
    if (!mounted) return;
    setState(() {
      _checking = false;
      _checkResult = result;
    });
  }

  Future<void> _preview() async {
    final l10n = AppLocalizations.of(context);
    final owner = _owner.text.trim();
    final repo = _repo.text.trim();
    final androidPackage = _androidPackage.text.trim();
    final displayName = _displayName.text.trim();
    if (owner.isEmpty || repo.isEmpty || androidPackage.isEmpty) {
      setState(() {
        _previewResult = null;
        _applyResult = null;
        _error = GetterError(
          code: 'bridge.autogen_input_error',
          message: l10n.autogenInputIncomplete,
        );
      });
      return;
    }
    setState(() {
      _running = true;
      _previewResult = null;
      _applyResult = null;
      _error = null;
    });
    try {
      InstalledAutogenPreview preview;
      if (_isGitlab) {
        final host = _host.text.trim();
        final input = GitlabAutogenInput(
          owner: owner,
          repo: repo,
          androidPackage: androidPackage,
          displayName: displayName.isEmpty ? null : displayName,
          host: host.isEmpty ? null : host,
        );
        _gitlabInput = input;
        preview = buildGitlabAutogenPreview(input);
      } else {
        preview = await widget.getter.previewGithubAutogen(
          GithubAutogenPreviewInput(
            owner: owner,
            repo: repo,
            androidPackage: androidPackage,
            displayName: displayName.isEmpty ? null : displayName,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _previewResult = preview;
        _running = false;
      });
    } on GetterBridgeException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.error;
        _running = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = GetterError(
          code: 'bridge.autogen_error',
          message: 'Autogen preview failed',
          detail: error.toString(),
        );
        _running = false;
      });
    }
  }

  Future<void> _confirmAndApply() async {
    final preview = _previewResult;
    if (preview == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _ApplyDialog(preview: preview),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _running = true;
      _error = null;
    });
    try {
      final accepted = preview.candidates
          .map((candidate) => candidate.packageId)
          .toList(growable: false);
      final InstalledAutogenApplyResult result;
      if (_isGitlab) {
        result = await widget.platform.writeGitlabAutogenPackage(_gitlabInput!);
      } else {
        result = await widget.getter.applyGithubAutogen(
          preview,
          acceptedPackageIds: accepted,
        );
      }
      if (!mounted) return;
      ShellScope.maybeRead(context)?.reloadSnapshot();
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        _previewResult = null;
        _applyResult = result;
        _running = false;
      });
    } on GetterBridgeException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.error;
        _running = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = GetterError(
          code: 'bridge.autogen_error',
          message: 'Autogen apply failed',
          detail: error.toString(),
        );
        _running = false;
      });
    }
  }

  Widget _checkStatus(AppLocalizations l10n) {
    if (_checking) {
      return Row(
        key: AppKeys.autogenRepoCheckStatus,
        children: <Widget>[
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 8),
          Text(l10n.autogenRepoChecking),
        ],
      );
    }
    final result = _checkResult;
    if (result == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final (IconData icon, String text, Color color) = switch (result.status) {
      RepositoryCheckStatus.exists => (
        Icons.check_circle_outline,
        l10n.autogenRepoExists,
        scheme.primary,
      ),
      RepositoryCheckStatus.notFound => (
        Icons.error_outline,
        l10n.autogenRepoNotFound,
        scheme.error,
      ),
      RepositoryCheckStatus.invalidInput => (
        Icons.info_outline,
        l10n.autogenRepoCheckNeedsInput,
        scheme.error,
      ),
      RepositoryCheckStatus.networkError => (
        Icons.cloud_off,
        result.detail == null
            ? l10n.autogenRepoCheckFailed
            : '${l10n.autogenRepoCheckFailed} (${result.detail})',
        scheme.error,
      ),
    };
    return Row(
      key: AppKeys.autogenRepoCheckStatus,
      children: <Widget>[
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final preview = _previewResult;
    final applyResult = _applyResult;
    final canUseBridge = _isGitlab || widget.getter.supportsInstalledAutogen;
    final title = _isGitlab
        ? l10n.autogenGitlabSource
        : l10n.autogenGithubSource;
    final forgeName = _isGitlab ? 'GitLab' : 'GitHub';
    return Scaffold(
      key: AppKeys.forgeAutogenRoute,
      appBar: AppBar(title: Text(title)),
      body: SafeSystemInsets(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Card(
                  key: AppKeys.forgeAutogenContextHeader,
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.auto_fix_high),
                    title: Text(title, style: theme.textTheme.titleMedium),
                    subtitle: Text(l10n.autogenForgeFormDescription(forgeName)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: AppKeys.githubAutogenAndroidPackageField,
                  controller: _androidPackage,
                  decoration: InputDecoration(
                    labelText: l10n.autogenAndroidPackage,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      key: AppKeys.autogenPickInstalledApp,
                      tooltip: l10n.autogenPickInstalledApp,
                      icon: const Icon(Icons.apps),
                      onPressed: _pickInstalledApp,
                    ),
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        key: AppKeys.githubAutogenOwnerField,
                        controller: _owner,
                        decoration: InputDecoration(
                          labelText: l10n.autogenOwnerLabel(forgeName),
                          border: const OutlineInputBorder(),
                        ),
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() => _checkResult = null),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '/',
                        key: AppKeys.autogenOwnerRepoSeparator,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        key: AppKeys.githubAutogenRepoField,
                        controller: _repo,
                        decoration: InputDecoration(
                          labelText: l10n.autogenRepositoryLabel(forgeName),
                          border: const OutlineInputBorder(),
                        ),
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() => _checkResult = null),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    OutlinedButton.icon(
                      key: AppKeys.autogenCheckRepo,
                      onPressed: _checking ? null : _checkRepository,
                      icon: const Icon(Icons.travel_explore),
                      label: Text(l10n.autogenCheckRepository),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _checkStatus(l10n)),
                  ],
                ),
                if (_isGitlab) ...<Widget>[
                  const SizedBox(height: 16),
                  TextField(
                    key: AppKeys.gitlabAutogenHostField,
                    controller: _host,
                    decoration: InputDecoration(
                      labelText: l10n.autogenGitlabHost,
                      hintText: 'gitlab.com',
                      border: const OutlineInputBorder(),
                    ),
                    autocorrect: false,
                    keyboardType: TextInputType.url,
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  key: AppKeys.githubAutogenDisplayNameField,
                  controller: _displayName,
                  decoration: InputDecoration(
                    labelText: l10n.autogenDisplayNameOptional,
                    border: const OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: AppKeys.previewGithubAutogen,
                  onPressed: _running || !canUseBridge ? null : _preview,
                  icon: const Icon(Icons.code),
                  label: Text(
                    _running ? l10n.autogenWorking : l10n.autogenPreview,
                  ),
                ),
                if (!canUseBridge)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      key: AppKeys.installedAutogenBridgeUnavailable,
                      l10n.autogenBridgeUnavailable,
                    ),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      key: AppKeys.installedAutogenError,
                      describeGetterError(
                        _error!,
                        AppLocalizations.of(context),
                      ),
                    ),
                  ),
                if (preview != null) ...<Widget>[
                  const Divider(height: 32),
                  Text(
                    key: AppKeys.installedAutogenPreview,
                    l10n.autogenPreviewSummary(
                      preview.summary.candidateCount,
                      preview.summary.skippedCount,
                    ),
                  ),
                  ...preview.candidates.map(
                    (candidate) => ListTile(
                      key: AppKeys.autogenCandidateRow(candidate.packageId),
                      contentPadding: EdgeInsets.zero,
                      title: Text(candidate.displayName),
                      subtitle: Text(candidate.packageId),
                    ),
                  ),
                  ...preview.skipped.map(
                    (skipped) => AutogenSkippedTile(
                      skipped: skipped,
                      getter: widget.getter,
                    ),
                  ),
                  ...preview.diagnostics.map(
                    (diagnostic) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(diagnostic.code),
                      subtitle: Text(diagnostic.message),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: AppKeys.applyInstalledAutogen,
                    onPressed: _running || preview.candidates.isEmpty
                        ? null
                        : _confirmAndApply,
                    icon: const Icon(Icons.check),
                    label: Text(l10n.autogenApply),
                  ),
                ],
                if (applyResult != null) ...<Widget>[
                  const Divider(height: 32),
                  Text(
                    key: AppKeys.installedAutogenApplied,
                    l10n.autogenApplied(applyResult.appliedCount),
                  ),
                  ...applyResult.applied.map(
                    (applied) => ListTile(
                      key: AppKeys.autogenAppliedRow(applied.packageId),
                      contentPadding: EdgeInsets.zero,
                      title: Text(applied.packageId),
                      subtitle: null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplyDialog extends StatelessWidget {
  const _ApplyDialog({required this.preview});

  final InstalledAutogenPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      key: AppKeys.installedAutogenConfirmDialog,
      title: Text(l10n.autogenApplyConfirmTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.autogenTargetRepository(preview.targetRepoId)),
            const SizedBox(height: 12),
            Text(l10n.autogenPackagesToWrite),
            const SizedBox(height: 8),
            ...preview.candidates.map(
              (candidate) => Padding(
                key: AppKeys.autogenConfirmCandidateRow(candidate.packageId),
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(candidate.packageId),
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: AppKeys.cancelInstalledAutogenApply,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: AppKeys.confirmInstalledAutogenApply,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.autogenApplyAction),
        ),
      ],
    );
  }
}
