import 'package:material_ui/material_ui.dart';

import '../../data/credentials_rpc.dart';
import '../../data/perforce_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/page_layout.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../credentials/self_hosted_instances_page.dart';

/// Cross-platform page for adding a Perforce-tracked package (Desktop + Android).
class PerforceAddPackagePage extends StatefulWidget {
  const PerforceAddPackagePage({
    super.key,
    required this.credentialsClient,
    required this.perforceClient,
    this.initialSourceId,
  });

  final CredentialsRpcClient credentialsClient;
  final PerforceRpcClient perforceClient;
  final String? initialSourceId;

  @override
  State<PerforceAddPackagePage> createState() => _PerforceAddPackagePageState();
}

class _PerforceAddPackagePageState extends State<PerforceAddPackagePage> {
  List<ProviderInstanceModel> _instances = const <ProviderInstanceModel>[];
  bool _loadingInstances = true;
  String? _loadError;

  String? _selectedSourceId;
  PerforceTrackMode _mode = PerforceTrackMode.file;
  PerforceTransportMode _transport = PerforceTransportMode.auto;
  bool _archiveZip = false;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _depotPathCtrl = TextEditingController();
  final TextEditingController _versionFileCtrl = TextEditingController();
  final TextEditingController _artifactPathCtrl = TextEditingController();
  final TextEditingController _labelPatternCtrl = TextEditingController(
    text: 'release-*',
  );

  bool _previewing = false;
  bool _saving = false;
  String? _actionError;
  PerforcePackagePreviewModel? _preview;

  @override
  void initState() {
    super.initState();
    _loadInstances();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _depotPathCtrl.dispose();
    _versionFileCtrl.dispose();
    _artifactPathCtrl.dispose();
    _labelPatternCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInstances() async {
    setState(() {
      _loadingInstances = true;
      _loadError = null;
    });
    try {
      final list = await widget.credentialsClient.listInstances(
        providerId: 'perforce',
      );
      if (!mounted) return;
      String? selected = _selectedSourceId ?? widget.initialSourceId;
      if (selected == null || !list.any((i) => i.id == selected)) {
        selected = list.isNotEmpty ? list.first.id : null;
      }
      setState(() {
        _instances = list;
        _selectedSourceId = selected;
        _loadingInstances = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = '$e';
        _loadingInstances = false;
      });
    }
  }

  Future<void> _openInstancesPage() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SelfHostedInstancesPage(
          client: widget.credentialsClient,
          perforceClient: widget.perforceClient,
        ),
      ),
    );
    if (mounted) {
      await _loadInstances();
    }
  }

  Future<void> _runPreview() async {
    final sourceId = _selectedSourceId;
    if (sourceId == null || sourceId.isEmpty) return;
    setState(() {
      _previewing = true;
      _actionError = null;
    });
    try {
      final preview = await widget.perforceClient.previewPackage(
        sourceId: sourceId,
        mode: _mode,
        depotPath: _depotPathCtrl.text.trim(),
        artifactPath: _mode == PerforceTrackMode.file
            ? null
            : _artifactPathCtrl.text.trim(),
        versionFile: _mode == PerforceTrackMode.changes
            ? _versionFileCtrl.text.trim()
            : null,
        labelPattern: _mode == PerforceTrackMode.labels
            ? _labelPatternCtrl.text.trim()
            : null,
        archiveZip: _mode != PerforceTrackMode.file && _archiveZip,
        name: _nameCtrl.text.trim(),
        transport: _transport,
      );
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _previewing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _actionError = '$e';
        _previewing = false;
      });
    }
  }

  Future<void> _runSave() async {
    final sourceId = _selectedSourceId;
    if (sourceId == null || sourceId.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _actionError = null;
    });
    try {
      final saved = await widget.perforceClient.savePackage(
        sourceId: sourceId,
        mode: _mode,
        depotPath: _depotPathCtrl.text.trim(),
        artifactPath: _mode == PerforceTrackMode.file
            ? null
            : _artifactPathCtrl.text.trim(),
        versionFile: _mode == PerforceTrackMode.changes
            ? _versionFileCtrl.text.trim()
            : null,
        labelPattern: _mode == PerforceTrackMode.labels
            ? _labelPatternCtrl.text.trim()
            : null,
        archiveZip: _mode != PerforceTrackMode.file && _archiveZip,
        name: _nameCtrl.text.trim(),
        transport: _transport,
        addToWorld: true,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.perforceSavedMessage(saved.packageId))),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _actionError = '$e';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: PageAppBar(title: Text(l10n.addFromPerforce)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: _loadingInstances
              ? const Center(child: CircularProgressIndicator())
              : _loadError != null
              ? Center(child: Text(_loadError!))
              : _instances.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    NoticeCard(
                      key: const Key('perforce_no_instances_notice'),
                      tone: StatusTone.neutral,
                      icon: Icons.dns_outlined,
                      title: l10n.perforceNoInstancesTitle,
                      body: l10n.perforceNoInstancesBody,
                      action: FilledButton(
                        key: const Key('perforce_configure_instance_button'),
                        onPressed: _openInstancesPage,
                        child: Text(l10n.perforceConfigureInstance),
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      key: const Key('perforce_instance_dropdown'),
                      initialValue: _selectedSourceId,
                      decoration: InputDecoration(
                        labelText: l10n.perforceInstanceLabel,
                      ),
                      items: _instances
                          .map(
                            (inst) => DropdownMenuItem<String>(
                              value: inst.id,
                              child: Text('${inst.label} (${inst.id})'),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() {
                        _selectedSourceId = v;
                        _preview = null;
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('perforce_pkg_name_field'),
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.perforcePackageNameLabel,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PerforceTrackMode>(
                      key: const Key('perforce_mode_dropdown'),
                      initialValue: _mode,
                      decoration: InputDecoration(
                        labelText: l10n.perforceTrackModeLabel,
                      ),
                      items: <DropdownMenuItem<PerforceTrackMode>>[
                        DropdownMenuItem<PerforceTrackMode>(
                          value: PerforceTrackMode.file,
                          child: Text(l10n.perforceModeFile),
                        ),
                        DropdownMenuItem<PerforceTrackMode>(
                          value: PerforceTrackMode.changes,
                          child: Text(l10n.perforceModeChanges),
                        ),
                        DropdownMenuItem<PerforceTrackMode>(
                          value: PerforceTrackMode.labels,
                          child: Text(l10n.perforceModeLabels),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            _mode = v;
                            _preview = null;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('perforce_depot_path_field'),
                      controller: _depotPathCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.perforceDepotPathLabel,
                        hintText: _mode == PerforceTrackMode.file
                            ? l10n.perforceDepotPathHintFile
                            : l10n.perforceDepotPathHintDir,
                      ),
                    ),
                    if (_mode == PerforceTrackMode.changes) ...<Widget>[
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('perforce_version_file_field'),
                        controller: _versionFileCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.perforceVersionFileLabel,
                          hintText: l10n.perforceVersionFileHint,
                        ),
                      ),
                    ],
                    if (_mode == PerforceTrackMode.labels) ...<Widget>[
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('perforce_label_pattern_field'),
                        controller: _labelPatternCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.perforceLabelPatternLabel,
                          hintText: l10n.perforceLabelPatternHint,
                        ),
                      ),
                    ],
                    if (_mode != PerforceTrackMode.file) ...<Widget>[
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('perforce_artifact_path_field'),
                        controller: _artifactPathCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.perforceArtifactPathLabel,
                          hintText: l10n.perforceDepotPathHintFile,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        key: const Key('perforce_archive_zip_switch'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.perforceArchiveZipLabel),
                        value: _archiveZip,
                        onChanged: (v) => setState(() => _archiveZip = v),
                      ),
                    ],
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PerforceTransportMode>(
                      key: const Key('perforce_transport_dropdown'),
                      initialValue: _transport,
                      decoration: InputDecoration(
                        labelText: l10n.perforceTransportLabel,
                      ),
                      items: <DropdownMenuItem<PerforceTransportMode>>[
                        DropdownMenuItem<PerforceTransportMode>(
                          value: PerforceTransportMode.auto,
                          child: Text(l10n.perforceTransportAuto),
                        ),
                        DropdownMenuItem<PerforceTransportMode>(
                          value: PerforceTransportMode.p4Cli,
                          child: Text(l10n.perforceTransportCli),
                        ),
                        DropdownMenuItem<PerforceTransportMode>(
                          value: PerforceTransportMode.swarm,
                          child: Text(l10n.perforceTransportSwarm),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _transport = v);
                      },
                    ),
                    if (_actionError != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(_actionError!, style: TextStyle(color: cs.error)),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: <Widget>[
                        OutlinedButton.icon(
                          key: const Key('perforce_preview_button'),
                          onPressed: _previewing || _saving
                              ? null
                              : _runPreview,
                          icon: const Icon(Icons.visibility_outlined),
                          label: Text(l10n.perforcePreviewButton),
                        ),
                        FilledButton.icon(
                          key: const Key('perforce_save_button'),
                          onPressed: _saving || _previewing ? null : _runSave,
                          icon: const Icon(Icons.save_outlined),
                          label: Text(l10n.perforceSaveButton),
                        ),
                      ],
                    ),
                    if (_preview != null) ...<Widget>[
                      const SizedBox(height: 20),
                      if (_preview!.candidates.isEmpty)
                        Text(l10n.perforceNoCandidates)
                      else
                        GroupedCard(
                          key: const Key('perforce_preview_candidates'),
                          children: _preview!.candidates
                              .take(10)
                              .map(
                                (c) => ListTile(
                                  title: Text(c.version),
                                  subtitle: Text(
                                    <String>[
                                      c.fileName,
                                      if (c.changelog != null &&
                                          c.changelog!.isNotEmpty)
                                        c.changelog!.split('\n').first,
                                    ].join(' · '),
                                  ),
                                  trailing: Text(c.revisionPin),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
