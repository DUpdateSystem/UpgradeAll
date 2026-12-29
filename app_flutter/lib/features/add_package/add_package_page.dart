import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/proposed_getter_api.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../autogen/installed_autogen_page.dart';
import '../discover/discover_page.dart';
import '../onboarding/migration_page.dart';

/// Local, getter-independent guess so the field reacts while typing.
/// The authoritative answer must come from getter (`package.resolve_input`).
PackageInputResolution? guessPackageInput(String raw) {
  final input = raw.trim();
  if (input.isEmpty) return null;
  final github = RegExp(
    r'^(?:https?://)?(?:www\.)?github\.com/([\w.-]+)/([\w.-]+)',
  ).firstMatch(input);
  if (github != null) {
    return PackageInputResolution(
      providerId: 'github',
      providerName: 'GitHub Releases',
      packageId: 'github/${github.group(1)}/${github.group(2)}',
    );
  }
  final fdroid = RegExp(
    r'f-droid\.org/(?:[a-z_]+/)?packages/([\w.]+)',
  ).firstMatch(input);
  if (fdroid != null) {
    return PackageInputResolution(
      providerId: 'fdroid',
      providerName: 'F-Droid',
      packageId: 'android/app/${fdroid.group(1)}',
    );
  }
  if (RegExp(r'^[a-z0-9_-]+(/[\w.@+-]+)+$').hasMatch(input)) {
    return PackageInputResolution(
      providerId: 'package_id',
      providerName: 'Package ID',
      packageId: input,
    );
  }
  return null;
}

/// GitHub owner/repo detected from the Add package input, if any.
(String, String)? githubOwnerRepoFromResolution(
  PackageInputResolution? resolution,
) {
  if (resolution == null || resolution.providerId != 'github') return null;
  final input = resolution.githubInput;
  if (input != null &&
      input.owner.trim().isNotEmpty &&
      input.repo.trim().isNotEmpty) {
    return (input.owner.trim(), input.repo.trim());
  }
  final parts = (resolution.packageId ?? '').split('/');
  if (parts.length < 3 || parts.first != 'github') return null;
  final owner = parts[1].trim();
  var repo = parts[2].trim();
  if (repo.endsWith('.git')) {
    repo = repo.substring(0, repo.length - 4);
  }
  if (owner.isEmpty || repo.isEmpty) return null;
  return (owner, repo);
}

class AddPackagePage extends StatefulWidget {
  const AddPackagePage({super.key});

  @override
  State<AddPackagePage> createState() => _AddPackagePageState();
}

class _AddPackagePageState extends State<AddPackagePage> {
  final _controller = TextEditingController();
  PackageInputResolution? _resolution;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openWebCatalog() {
    final text = _controller.text.trim();
    final resolution = guessPackageInput(text);
    var query = text;
    if (resolution != null) {
      if (resolution.providerId == 'github') {
        query = resolution.packageId ?? text;
      } else if (resolution.providerId == 'fdroid') {
        query = (resolution.packageId ?? text).split('/').last;
      }
    }
    openDiscoverPage(context, initialQuery: query);
  }

  void _openAutogen({String? githubOwner, String? githubRepo}) {
    final getter = AppServices.of(context).getter;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => InstalledAutogenPage(
          getter: getter,
          initialGithubOwner: githubOwner,
          initialGithubRepo: githubRepo,
        ),
      ),
    );
  }

  void _continueDetected() {
    final detected = githubOwnerRepoFromResolution(_resolution);
    _openAutogen(githubOwner: detected?.$1, githubRepo: detected?.$2);
  }

  void _openMigration() {
    final services = AppServices.of(context);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MigrationPage(
          getter: services.getter,
          legacyMigrationPlatform: services.legacyMigrationPlatform,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final resolution = _resolution;
    final narrow = narrowWindow(context);
    final next =
        resolution == null && (!kIsWeb || _controller.text.trim().isEmpty)
        ? null
        : FilledButton(
            onPressed: kIsWeb ? () => _openWebCatalog() : _continueDetected,
            child: Text(l10n.addPackageContinue),
          );
    return Scaffold(
      key: AppKeys.addPackageRoute,
      appBar: AppBar(title: Text(l10n.addPackage)),
      body: SafeSystemInsets(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: EdgeInsets.all(narrow ? 4 : 16),
              children: <Widget>[
                TextField(
                  key: AppKeys.addPackageInput,
                  controller: _controller,
                  autofocus: true,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: l10n.addPackageInputLabel,
                    hintText: l10n.addPackageInputHint,
                    prefixIcon: narrow ? null : const Icon(Icons.link),
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).deleteButtonTooltip,
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() {
                              _controller.clear();
                              _resolution = null;
                            }),
                          ),
                  ),
                  onChanged: (value) =>
                      setState(() => _resolution = guessPackageInput(value)),
                  onSubmitted: kIsWeb
                      ? (value) {
                          if (value.trim().isNotEmpty) _openWebCatalog();
                        }
                      : null,
                ),
                const SizedBox(height: 12),
                if (_controller.text.trim().isNotEmpty)
                  Card(
                    key: AppKeys.addPackageDetected,
                    color: resolution == null
                        ? scheme.surfaceContainerHighest
                        : scheme.secondaryContainer,
                    child: ListTile(
                      leading: narrow
                          ? null
                          : Icon(
                              resolution == null
                                  ? Icons.help_outline
                                  : Icons.check_circle_outline,
                            ),
                      title: Text(
                        resolution == null
                            ? l10n.addPackageUnknown
                            : l10n.addPackageDetected(
                                resolution.providerId == 'package_id'
                                    ? l10n.packageIdLabel
                                    : resolution.providerName,
                              ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resolution?.packageId ??
                                (kIsWeb
                                    ? l10n.discoverBrowseBody
                                    : l10n.apiMissingBody(
                                        'package.resolve_input',
                                      )),
                          ),
                          if (narrow) ?next,
                        ],
                      ),
                      trailing: narrow ? null : next,
                    ),
                  ),
                SectionHeader(l10n.addPackageOtherWays),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        key: AppKeys.addPackageDiscover,
                        leading: narrow
                            ? null
                            : const Icon(Icons.travel_explore),
                        title: Text(l10n.discoverBrowse),
                        subtitle: Text(l10n.discoverBrowseBody),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => openDiscoverPage(context),
                      ),
                      if (!kIsWeb) ...<Widget>[
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: narrow
                              ? null
                              : const Icon(Icons.phone_android),
                          title: Text(l10n.addScanInstalled),
                          subtitle: Text(l10n.addScanInstalledBody),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _openAutogen,
                        ),
                      ],
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: narrow ? null : const Icon(Icons.code),
                        title: Text(l10n.addFromGithub),
                        subtitle: Text(
                          kIsWeb
                              ? l10n.discoverBrowseBody
                              : l10n.addFromGithubBody,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: kIsWeb
                            ? () => openDiscoverPage(
                                context,
                                initialCategory: 'github',
                              )
                            : _openAutogen,
                      ),
                      if (!kIsWeb) ...<Widget>[
                        const Divider(height: 1, indent: 56),
                        ListTile(
                          leading: narrow ? null : const Icon(Icons.move_down),
                          title: Text(l10n.importLegacy),
                          subtitle: Text(l10n.importLegacyBody),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _openMigration,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
