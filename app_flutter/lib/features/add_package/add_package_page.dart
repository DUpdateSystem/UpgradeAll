import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/credentials_rpc.dart';
import '../../data/perforce_rpc.dart';
import '../../data/proposed_getter_api.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/page_layout.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../autogen/installed_autogen_page.dart';
import '../discover/discover_page.dart';
import '../onboarding/migration_page.dart';
import '../perforce/perforce_add_package_page.dart';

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

  void _openPerforce() {
    final getter = AppServices.of(context).getter;
    final creds = credentialsRpcClientFor(getter);
    final p4 = perforceRpcClientFor(getter);
    if (creds == null || p4 == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PerforceAddPackagePage(
          credentialsClient: creds,
          perforceClient: p4,
        ),
      ),
    );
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
      appBar: PageAppBar(
        title: Text(l10n.addPackage),
        maxContentWidth: kFormContentWidth,
      ),
      body: SafeSystemInsets(
        child: ReadableWidth(
          maxWidth: kFormContentWidth,
          child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            children: <Widget>[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: narrow ? 4 : 16),
                child: TextField(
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
                            ).clearButtonTooltip,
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
              ),
              if (_controller.text.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: NoticeCard(
                    key: AppKeys.addPackageDetected,
                    tone: resolution == null
                        ? StatusTone.neutral
                        : StatusTone.primary,
                    icon: resolution == null
                        ? Icons.help_outline
                        : Icons.check_circle_outline,
                    title: resolution == null
                        ? l10n.addPackageUnknown
                        : l10n.addPackageDetected(
                            resolution.providerId == 'package_id'
                                ? l10n.packageIdLabel
                                : resolution.providerName,
                          ),
                    body: _detectedText(resolution, l10n),
                    action: next,
                  ),
                ),
              SectionHeader(l10n.addPackageOtherWays),
              GroupedCard(
                children: <Widget>[
                  _OtherWay(
                    key: AppKeys.addPackageDiscover,
                    icon: Icons.travel_explore,
                    title: l10n.discoverBrowse,
                    body: l10n.discoverBrowseBody,
                    onTap: () => openDiscoverPage(context),
                  ),
                  if (!kIsWeb)
                    _OtherWay(
                      icon: Icons.phone_android,
                      title: l10n.addScanInstalled,
                      body: l10n.addScanInstalledBody,
                      onTap: _openAutogen,
                    ),
                  _OtherWay(
                    icon: Icons.code,
                    title: l10n.addFromGithub,
                    body: kIsWeb
                        ? l10n.discoverBrowseBody
                        : l10n.addFromGithubBody,
                    onTap: kIsWeb
                        ? () => openDiscoverPage(
                            context,
                            initialCategory: 'github',
                          )
                        : _openAutogen,
                  ),
                  if (!kIsWeb &&
                      perforceRpcClientFor(AppServices.of(context).getter) !=
                          null)
                    _OtherWay(
                      key: const Key('add_package_perforce'),
                      icon: Icons.dns_outlined,
                      title: l10n.addFromPerforce,
                      body: l10n.addFromPerforceBody,
                      onTap: _openPerforce,
                    ),
                  if (!kIsWeb)
                    _OtherWay(
                      icon: Icons.move_down,
                      title: l10n.importLegacy,
                      body: l10n.importLegacyBody,
                      onTap: _openMigration,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _detectedText(
    PackageInputResolution? resolution,
    AppLocalizations l10n,
  ) {
    final id = resolution?.packageId;
    if (id == null) {
      return kIsWeb ? l10n.discoverBrowseBody : l10n.addPackageUnknownBody;
    }
    // The title already names the source; keep only the project or app.
    return switch (resolution!.providerId) {
      'github' => id.replaceFirst('github/', ''),
      'fdroid' => id.split('/').last,
      _ => id,
    };
  }
}

class _OtherWay extends StatelessWidget {
  const _OtherWay({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: narrowWindow(context) ? null : Icon(icon),
    title: Text(title),
    subtitle: Text(body),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
