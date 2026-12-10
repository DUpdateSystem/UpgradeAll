import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../getter_adapter.dart';

class FreshInstallSetupPage extends StatefulWidget {
  const FreshInstallSetupPage({super.key, required this.getter});

  final GetterAdapter getter;

  @override
  State<FreshInstallSetupPage> createState() => _FreshInstallSetupPageState();
}

class _FreshInstallSetupPageState extends State<FreshInstallSetupPage> {
  late final Future<FreshInstallSetupPreview> _preview = widget.getter
      .previewFreshInstallSetup();
  final Set<String> _selected = <String>{};
  bool _applying = false;
  String? _applyError;

  Future<void> _apply(FreshInstallSetupPreview preview) async {
    setState(() {
      _applying = true;
      _applyError = null;
    });
    try {
      await widget.getter.applyFreshInstallSetup(
        preview,
        acceptedPackageIds: _selected.toList(growable: false),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() => _applyError = 'Setup apply failed: $error');
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up installed apps')),
      body: FutureBuilder<FreshInstallSetupPreview>(
        future: _preview,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Setup preview unavailable: ${snapshot.error}'),
            );
          }
          final preview = snapshot.data;
          if (preview == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final fdroid = preview.candidates
              .where((candidate) => candidate.category == 'fdroid')
              .toList(growable: false);
          final fallback = preview.candidates
              .where((candidate) => candidate.category == 'installed_fallback')
              .toList(growable: false);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              if (_applyError != null)
                ListTile(
                  leading: const Icon(Icons.error_outline),
                  title: Text(_applyError!),
                ),
              for (final diagnostic in preview.diagnostics)
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(diagnostic.message),
                ),
              if (fdroid.isNotEmpty) ...<Widget>[
                const Text(
                  'F-Droid',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...fdroid.map(_candidateTile),
              ],
              if (fallback.isNotEmpty) ...<Widget>[
                const Text(
                  'Installed fallback',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...fallback.map(_candidateTile),
              ],
              const SizedBox(height: 16),
              FilledButton(
                key: AppKeys.applyFreshInstallSetup,
                onPressed: _applying || _selected.isEmpty
                    ? null
                    : () => _apply(preview),
                child: Text(_applying ? 'Applying…' : 'Track selected apps'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _candidateTile(FreshInstallSetupCandidate candidate) {
    return CheckboxListTile(
      key: AppKeys.setupCandidate(candidate.packageId),
      value: _selected.contains(candidate.packageId),
      title: Text(candidate.displayName),
      subtitle: Text(candidate.packageId),
      onChanged: (selected) {
        setState(() {
          if (selected ?? false) {
            _selected.add(candidate.packageId);
          } else {
            _selected.remove(candidate.packageId);
          }
        });
      },
    );
  }
}
