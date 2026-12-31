import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import 'autogen_platform.dart';
import 'autogen_url_parser.dart';
import 'forge_autogen_page.dart';
import 'installed_autogen_scan_page.dart';
import 'repository_existence_checker.dart';
import '../../shared/page_layout.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';

typedef ClipboardTextReader = Future<String?> Function();

Future<String?> _defaultClipboardReader() async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  return data?.text;
}

/// Page 1 of Autogen: a hub listing the supported autogen sources plus the
/// "Paste URL to quick-fill" shortcut. Each source opens its own sub-page.
class InstalledAutogenPage extends StatefulWidget {
  const InstalledAutogenPage({
    super.key,
    required this.getter,
    this.platform = const MethodChannelAutogenPlatform(),
    this.clipboardReader,
    this.checker,
    this.initialGithubOwner,
    this.initialGithubRepo,
  });

  final GetterAdapter getter;
  final AutogenPlatform platform;
  final ClipboardTextReader? clipboardReader;
  final RepositoryExistenceChecker? checker;

  /// Prefills the GitHub owner field, for example after Add package detects a URL.
  final String? initialGithubOwner;

  /// Prefills the GitHub repository field.
  final String? initialGithubRepo;

  @override
  State<InstalledAutogenPage> createState() => _InstalledAutogenPageState();
}

class _InstalledAutogenPageState extends State<InstalledAutogenPage> {
  @override
  void initState() {
    super.initState();
    final owner = widget.initialGithubOwner?.trim() ?? '';
    final repo = widget.initialGithubRepo?.trim() ?? '';
    if (owner.isNotEmpty || repo.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _openForge(
          context,
          AutogenForge.github,
          initialOwner: owner,
          initialRepository: repo,
        );
      });
    }
  }

  void _openForge(
    BuildContext context,
    AutogenForge forge, {
    AutogenUrlParseResult? prefill,
    String? initialOwner,
    String? initialRepository,
  }) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ForgeAutogenPage(
          getter: widget.getter,
          forge: forge,
          initialOwner: initialOwner ?? prefill?.owner ?? '',
          initialRepository: initialRepository ?? prefill?.repository ?? '',
          initialHost: prefill?.host,
          initialGitUrl: prefill?.gitUrl,
          initialProject: prefill?.project,
          platform: widget.platform,
          checker: widget.checker,
        ),
      ),
    );
  }

  Future<void> _pasteUrl(BuildContext context) async {
    final parsed = await showDialog<AutogenUrlParseResult>(
      context: context,
      builder: (context) => PasteUrlDialog(
        clipboardReader: widget.clipboardReader ?? _defaultClipboardReader,
      ),
    );
    if (parsed == null || !context.mounted) return;
    _openForge(context, parsed.forge, prefill: parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: AppKeys.installedAutogenRoute,
      appBar: PageAppBar(
        title: Text(l10n.autogenTitle),
        maxContentWidth: kFormContentWidth,
      ),
      body: SafeSystemInsets(
        child: ReadableWidth(
          maxWidth: kFormContentWidth,
          child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            children: <Widget>[
              GroupedCard(
                children: <Widget>[
                  ListTile(
                    key: AppKeys.autogenPasteUrl,
                    leading: const Icon(Icons.content_paste_go),
                    title: Text(l10n.autogenPasteUrlQuickFill),
                    subtitle: Text(l10n.autogenPasteUrlBody),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _pasteUrl(context),
                  ),
                ],
              ),
              SectionHeader(l10n.autogenSupportedSources),
              GroupedCard(
                children: <Widget>[
                  ListTile(
                    key: AppKeys.autogenSourceInstalled,
                    leading: const Icon(Icons.manage_search),
                    title: Text(l10n.autogenInstalledSourceTitle),
                    subtitle: Text(l10n.autogenInstalledSourceBody),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            InstalledAutogenScanPage(getter: widget.getter),
                      ),
                    ),
                  ),
                  ListTile(
                    key: AppKeys.autogenSourceGithub,
                    leading: const Icon(Icons.code),
                    title: Text(l10n.autogenGithubSource),
                    subtitle: Text(l10n.autogenForgeSourceBody('GitHub')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openForge(context, AutogenForge.github),
                  ),
                  ListTile(
                    key: AppKeys.autogenSourceGitlab,
                    leading: const Icon(Icons.source_outlined),
                    title: Text(l10n.autogenGitlabSource),
                    subtitle: Text(l10n.autogenForgeSourceBody('GitLab')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openForge(context, AutogenForge.gitlab),
                  ),
                  ListTile(
                    key: AppKeys.autogenSourceCodeberg,
                    leading: const Icon(Icons.hub_outlined),
                    title: Text(l10n.autogenCodebergSource),
                    subtitle: Text(l10n.autogenForgeSourceBody('Codeberg')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openForge(context, AutogenForge.codeberg),
                  ),
                  ListTile(
                    key: AppKeys.autogenSourceGitea,
                    leading: const Icon(Icons.dns_outlined),
                    title: Text(l10n.autogenGiteaSource),
                    subtitle: Text(l10n.autogenForgeSourceBody('Gitea / Forgejo')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openForge(context, AutogenForge.gitea),
                  ),
                  ListTile(
                    key: AppKeys.autogenSourceGit,
                    leading: const Icon(Icons.archive_outlined),
                    title: Text(l10n.autogenGitSource),
                    subtitle: Text(l10n.autogenGitSourceBody),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openForge(context, AutogenForge.git),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog that reads the clipboard on open and parses the URL on Done.
class PasteUrlDialog extends StatefulWidget {
  const PasteUrlDialog({super.key, required this.clipboardReader});

  final ClipboardTextReader clipboardReader;

  @override
  State<PasteUrlDialog> createState() => _PasteUrlDialogState();
}

class _PasteUrlDialogState extends State<PasteUrlDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _readClipboard());
  }

  Future<void> _readClipboard() async {
    String? text;
    try {
      text = await widget.clipboardReader();
    } catch (_) {
      text = null; // Clipboard denied or unavailable: leave the field empty.
    }
    if (!mounted || text == null) return;
    final trimmed = text.trim();
    if (trimmed.isEmpty || _controller.text.isNotEmpty) return;
    setState(() => _controller.text = trimmed);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final parsed = parseAutogenUrl(_controller.text);
    if (parsed == null) {
      setState(
        () => _error = AppLocalizations.of(context).autogenUrlNotMatched,
      );
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      key: AppKeys.autogenPasteUrlDialog,
      title: Text(l10n.autogenPasteUrlQuickFill),
      content: TextField(
        key: AppKeys.autogenPasteUrlField,
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.url,
        autocorrect: false,
        decoration: InputDecoration(
          labelText: l10n.autogenUrlLabel,
          hintText: 'https://github.com/owner/repo',
          errorText: _error,
          errorMaxLines: 3,
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _done(),
      ),
      actions: <Widget>[
        TextButton(
          key: AppKeys.autogenPasteUrlCancel,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: AppKeys.autogenPasteUrlDone,
          onPressed: _done,
          child: Text(l10n.done),
        ),
      ],
    );
  }
}
