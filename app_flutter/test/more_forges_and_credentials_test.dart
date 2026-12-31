import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/credentials_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/features/autogen/autogen_url_parser.dart';
import 'package:upgradeall/features/credentials/credential_priority_page.dart';
import 'package:upgradeall/features/credentials/credentials_page.dart';
import 'package:upgradeall/features/credentials/self_hosted_instances_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/credential_scopes.dart';

class _StubRpc implements GetterRpcClient {
  Future<Map<String, Object?>> jsonRpcMap(
    String method,
    Map<String, Object?> params,
  ) async => <String, Object?>{};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCredentialsRpcClient extends CredentialsRpcClient {
  _FakeCredentialsRpcClient({
    List<CredentialEntryModel>? credentials,
    List<ProviderInstanceModel>? instances,
    Map<String, List<String>>? priorities,
  }) : _credentials = List<CredentialEntryModel>.of(credentials ?? const []),
       _instances = List<ProviderInstanceModel>.of(instances ?? const []),
       _priorities = Map<String, List<String>>.from(priorities ?? const {}),
       super(_StubRpc());

  final List<CredentialEntryModel> _credentials;
  final List<ProviderInstanceModel> _instances;
  final Map<String, List<String>> _priorities;
  final List<String> calls = <String>[];
  Map<String, Object?>? lastSetPriority;
  Map<String, Object?>? lastAddedInstance;
  Map<String, Object?>? lastUpsertedCredential;

  @override
  Future<CredentialsListResult> listCredentials({String? sourceId}) async {
    calls.add('credentials.list');
    final list = sourceId == null
        ? List<CredentialEntryModel>.of(_credentials)
        : _credentials
              .where(
                (c) =>
                    c.sourceIds.contains('all') ||
                    c.sourceIds.contains(sourceId),
              )
              .toList();
    return CredentialsListResult(
      credentials: list,
      priorities: Map<String, List<String>>.of(_priorities),
    );
  }

  @override
  Future<CredentialEntryModel> upsertCredential({
    String? id,
    required CredentialKind kind,
    required String label,
    required List<String> sourceIds,
    String? repoRegex,
    String? usernameHint,
    Map<String, String> secrets = const <String, String>{},
  }) async {
    calls.add('credentials.upsert');
    lastUpsertedCredential = <String, Object?>{
      'id': id,
      'label': label,
      'kind': kind.wire,
      'source_ids': sourceIds,
      'repo_regex': repoRegex,
      'username_hint': usernameHint,
      'has_secret': secrets.values.any((v) => v.isNotEmpty),
    };
    final record = CredentialEntryModel(
      id: id ?? 'cred-${_credentials.length + 1}',
      kind: kind,
      label: label,
      sourceIds: sourceIds,
      secretRefs: const <String, String>{'token': 'cred.ref'},
      repoRegex: repoRegex,
      usernameHint: usernameHint,
    );
    _credentials.removeWhere((c) => c.id == record.id);
    _credentials.add(record);
    return record;
  }

  @override
  Future<bool> deleteCredential(String id) async {
    calls.add('credentials.delete:$id');
    _credentials.removeWhere((c) => c.id == id);
    return true;
  }

  @override
  Future<List<String>> setPriority({
    required String sourceId,
    required List<String> credentialIds,
  }) async {
    calls.add('credentials.set_priority:$sourceId');
    lastSetPriority = <String, Object?>{
      'source_id': sourceId,
      'credential_ids': List<String>.of(credentialIds),
    };
    _priorities[sourceId] = List<String>.of(credentialIds);
    return credentialIds;
  }

  @override
  Future<CredentialTestResultModel> testCredential(
    String id, {
    String? apiBaseUrl,
  }) async {
    calls.add('credentials.test:$id');
    return CredentialTestResultModel(
      id: id,
      valid: true,
      status: 'authenticated',
      account: 'octocat',
      scopes: const <String>['read_api', 'projects'],
      starredReposAccess: true,
      message: 'Authenticated as octocat',
    );
  }

  @override
  Future<List<CredentialTestResultModel>> testAllCredentials() async {
    calls.add('credentials.test_all');
    return <CredentialTestResultModel>[
      for (final c in _credentials)
        CredentialTestResultModel(
          id: c.id,
          valid: true,
          status: 'authenticated',
          account: 'tester',
          scopes: const <String>['read_api'],
          starredReposAccess: true,
          message: 'OK',
        ),
    ];
  }

  @override
  Future<List<ProviderInstanceModel>> listInstances({
    String? providerId,
  }) async {
    calls.add('provider.instances.list');
    if (providerId == null) return List<ProviderInstanceModel>.of(_instances);
    return _instances.where((i) => i.providerId == providerId).toList();
  }

  @override
  Future<ProviderInstanceModel> addInstance({
    required String providerId,
    required String label,
    required String baseUrl,
    String? slug,
  }) async {
    calls.add('provider.instances.add');
    lastAddedInstance = <String, Object?>{
      'provider_id': providerId,
      'label': label,
      'base_url': baseUrl,
      'slug': slug,
    };
    final host = Uri.parse(baseUrl).host;
    final rec = ProviderInstanceModel(
      id: '$providerId:${slug ?? host}',
      providerId: providerId,
      label: label,
      baseUrl: baseUrl,
      builtin: false,
      category: 'code_hosting',
    );
    _instances.add(rec);
    return rec;
  }

  @override
  Future<bool> removeInstance(String id) async {
    calls.add('provider.instances.remove:$id');
    _instances.removeWhere((i) => i.id == id);
    return true;
  }
}

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  group('AutogenUrlParser for new forges & self-hosted instances', () {
    test('parses Gitee, Bitbucket, Azure DevOps Cloud & Server', () {
      final gitee = parseAutogenUrl('https://gitee.com/xz-dev/demo');
      expect(gitee?.forge, AutogenForge.gitee);
      expect(gitee?.owner, 'xz-dev');
      expect(gitee?.repository, 'demo');

      final bb = parseAutogenUrl('https://bitbucket.org/team/app/downloads');
      expect(bb?.forge, AutogenForge.bitbucket);
      expect(bb?.owner, 'team');
      expect(bb?.repository, 'app');

      final azCloud = parseAutogenUrl(
        'https://dev.azure.com/myorg/myproj/_git/myrepo',
      );
      expect(azCloud?.forge, AutogenForge.azureDevops);
      expect(azCloud?.owner, 'myorg');
      expect(azCloud?.project, 'myproj');
      expect(azCloud?.repository, 'myrepo');

      final azServer = parseAutogenUrl(
        'https://tfs.company.internal/DefaultCollection/AppProj/_git/Client',
      );
      expect(azServer?.forge, AutogenForge.azureDevops);
      expect(azServer?.host, 'tfs.company.internal');
      expect(azServer?.repository, 'Client');
    });

    test(
      'parses SourceForge, Savannah, Launchpad, Ourproject, Codeberg, Gitea, GitLab',
      () {
        final sf = parseAutogenUrl(
          'https://sourceforge.net/projects/keepass/files',
        );
        expect(sf?.forge, AutogenForge.sourceforge);
        expect(sf?.repository, 'keepass');

        final gnu = parseAutogenUrl('https://savannah.gnu.org/projects/bash');
        expect(gnu?.forge, AutogenForge.savannah);
        expect(gnu?.repository, 'bash');

        final lp = parseAutogenUrl('https://launchpad.net/inkscape');
        expect(lp?.forge, AutogenForge.launchpad);
        expect(lp?.repository, 'inkscape');

        final op = parseAutogenUrl('https://ourproject.org/projects/demo');
        expect(op?.forge, AutogenForge.ourproject);
        expect(op?.repository, 'demo');

        final cb = parseAutogenUrl('https://codeberg.org/forgejo/forgejo');
        expect(cb?.forge, AutogenForge.codeberg);
        expect(cb?.owner, 'forgejo');
        expect(cb?.repository, 'forgejo');

        final gitea = parseAutogenUrl('https://gitea.home.arpa/me/tool');
        expect(gitea?.forge, AutogenForge.gitea);
        expect(gitea?.host, 'gitea.home.arpa');

        final gl = parseAutogenUrl(
          'https://gitlab.company.internal/group/sub/repo',
        );
        expect(gl?.forge, AutogenForge.gitlab);
        expect(gl?.host, 'gitlab.company.internal');
        expect(gl?.owner, 'group/sub');
        expect(gl?.repository, 'repo');
      },
    );
  });

  group('Source categorization & PAT guidance', () {
    test(
      'separates app stores from code hosting forges including self-hosted',
      () {
        expect(classifySourceCategory('google_play'), SourceCategory.appStore);
        expect(classifySourceCategory('fdroid'), SourceCategory.appStore);
        expect(classifySourceCategory('coolapk'), SourceCategory.appStore);
        expect(classifySourceCategory('lsposed'), SourceCategory.appStore);
        expect(classifySourceCategory('magisk'), SourceCategory.appStore);

        expect(classifySourceCategory('github'), SourceCategory.codeHosting);
        expect(
          classifySourceCategory('gitlab:company'),
          SourceCategory.codeHosting,
        );
        expect(classifySourceCategory('gitee'), SourceCategory.codeHosting);
        expect(classifySourceCategory('bitbucket'), SourceCategory.codeHosting);
        expect(
          classifySourceCategory('azure_devops:tfs'),
          SourceCategory.codeHosting,
        );
        expect(
          classifySourceCategory('sourceforge'),
          SourceCategory.codeHosting,
        );
        expect(classifySourceCategory('savannah'), SourceCategory.codeHosting);
        expect(classifySourceCategory('launchpad'), SourceCategory.codeHosting);
        expect(
          classifySourceCategory('ourproject'),
          SourceCategory.codeHosting,
        );
        expect(classifySourceCategory('gitea:nas'), SourceCategory.codeHosting);
      },
    );

    test('provides real platform PAT links without fabricated query params', () {
      final glSelf = patGuidanceForProvider(
        'gitlab',
        baseUrl: 'https://git.corp.example',
      );
      expect(
        glSelf?.url,
        'https://git.corp.example/-/user_settings/personal_access_tokens?name=UpgradeAll&scopes=read_api',
      );
      final gitee = patGuidanceForProvider('gitee');
      expect(
        gitee?.url,
        'https://gitee.com/profile/personal_access_tokens/new',
      );
      expect(gitee?.url.contains('?'), isFalse);

      final bb = patGuidanceForProvider('bitbucket');
      expect(bb?.url.contains('?'), isFalse);

      final az = patGuidanceForProvider('azure_devops');
      expect(az?.url.contains('?'), isFalse);
    });
  });

  group('CredentialsPage & Permissions dialog', () {
    testWidgets(
      'supports Test, Test All, and View permissions with raw scope toggle',
      (tester) async {
        final client = _FakeCredentialsRpcClient(
          credentials: const <CredentialEntryModel>[
            CredentialEntryModel(
              id: 'cred-1',
              kind: CredentialKind.pat,
              label: 'Work GitLab PAT',
              sourceIds: <String>['gitlab:company'],
              secretRefs: <String, String>{'token': 'cred.pat.cred-1'},
              repoRegex: '^corp/.*',
            ),
          ],
          instances: const <ProviderInstanceModel>[
            ProviderInstanceModel(
              id: 'gitlab:company',
              providerId: 'gitlab',
              label: 'Company GitLab',
              baseUrl: 'https://git.corp.example',
              builtin: false,
              category: 'code_hosting',
            ),
          ],
        );

        await tester.pumpWidget(_wrap(CredentialsPage(client: client)));
        await tester.pumpAndSettle();

        expect(find.text('Work GitLab PAT'), findsOneWidget);
        expect(find.text('regex: ^corp/.*'), findsOneWidget);

        // Single-item Test
        await tester.tap(find.text('Test'));
        await tester.pumpAndSettle();
        expect(client.calls, contains('credentials.test:cred-1'));
        expect(find.text('Valid'), findsOneWidget);

        // Test all
        await tester.tap(find.text('Test all'));
        await tester.pumpAndSettle();
        expect(client.calls, contains('credentials.test_all'));

        // View permissions dialog: localized description by default, raw IDs after tapping info icon
        await tester.tap(find.text('View permissions'));
        await tester.pumpAndSettle();
        expect(
          find.text('• Read-only API access (releases & stars)'),
          findsOneWidget,
        );
        expect(find.text('read_api'), findsNothing);

        await tester.tap(find.byIcon(Icons.info_outline));
        await tester.pumpAndSettle();
        expect(find.text('read_api'), findsOneWidget);
        // projects comes from single-test; testAll returns read_api
      },
    );

    testWidgets(
      'unsaved changes guard shows 3 choices and second Back closes only dialog',
      (tester) async {
        final client = _FakeCredentialsRpcClient();
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CredentialEditorPage(
                          client: client,
                          instances: const <ProviderInstanceModel>[],
                        ),
                      ),
                    );
                  },
                  child: const Text('Open Editor'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Editor'));
        await tester.pumpAndSettle();
        expect(find.text('Add credential'), findsOneWidget);

        // Type into label field so form is dirty
        await tester.enterText(find.byKey(const Key('credential_label_field')), 'My Token');
        await tester.pump();

        // Trigger Back -> 3-choice confirmation dialog appears
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Save & leave'), findsOneWidget);
        expect(find.text('Discard & leave'), findsOneWidget);
        expect(find.text('Keep editing'), findsOneWidget);
        expect(find.text('Unsaved changes'), findsOneWidget);

        // Press Esc / Back a second time while dialog is open -> closes ONLY dialog, stays on editor
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Save & leave'), findsNothing);
        expect(find.text('Add credential'), findsOneWidget);
        expect(client.lastUpsertedCredential, isNull);
      },
    );
  });

  group('CredentialPriorityPage', () {
    testWidgets('expands source tile and displays #1/#2 priority badges', (
      tester,
    ) async {
      const instances = <ProviderInstanceModel>[
        ProviderInstanceModel(
          id: 'github',
          providerId: 'github',
          label: 'GitHub',
          baseUrl: 'https://github.com',
          builtin: true,
          category: 'code_hosting',
        ),
      ];
      final client = _FakeCredentialsRpcClient(
        credentials: const <CredentialEntryModel>[
          CredentialEntryModel(
            id: 'c1',
            kind: CredentialKind.pat,
            label: 'Primary Token',
            sourceIds: <String>['github'],
            secretRefs: <String, String>{'token': 'cred.pat.c1'},
          ),
          CredentialEntryModel(
            id: 'c2',
            kind: CredentialKind.pat,
            label: 'Backup Token',
            sourceIds: <String>['github'],
            secretRefs: <String, String>{'token': 'cred.pat.c2'},
          ),
        ],
        instances: instances,
      );

      await tester.pumpWidget(
        _wrap(
          CredentialPriorityPage(
            client: client,
            instances: instances,
            initialList: CredentialsListResult(
              credentials: const <CredentialEntryModel>[
                CredentialEntryModel(
                  id: 'c1',
                  kind: CredentialKind.pat,
                  label: 'Primary Token',
                  sourceIds: <String>['github'],
                  secretRefs: <String, String>{'token': 'cred.pat.c1'},
                ),
                CredentialEntryModel(
                  id: 'c2',
                  kind: CredentialKind.pat,
                  label: 'Backup Token',
                  sourceIds: <String>['github'],
                  secretRefs: <String, String>{'token': 'cred.pat.c2'},
                ),
              ],
              priorities: const <String, List<String>>{},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Expand GitHub source
      await tester.tap(find.byKey(const Key('priority_source_github')));
      await tester.pumpAndSettle();

      expect(find.text('#1'), findsOneWidget);
      expect(find.text('#2'), findsOneWidget);
      expect(find.text('Primary Token'), findsOneWidget);
      expect(find.text('Backup Token'), findsOneWidget);
    });
  });

  group('SelfHostedInstancesPage', () {
    testWidgets(
      'shows official and custom instances and adds a new self-hosted instance',
      (tester) async {
        final client = _FakeCredentialsRpcClient(
          instances: const <ProviderInstanceModel>[
            ProviderInstanceModel(
              id: 'gitlab',
              providerId: 'gitlab',
              label: 'GitLab (Official)',
              baseUrl: 'https://gitlab.com',
              builtin: true,
              category: 'code_hosting',
            ),
          ],
        );

        await tester.pumpWidget(_wrap(SelfHostedInstancesPage(client: client)));
        await tester.pumpAndSettle();

        expect(find.text('GitLab (Official)'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();

        await tester.enterText(find.byKey(const Key('instance_label_field')), 'Homelab GitLab');
        await tester.enterText(find.byKey(const Key('instance_url_field')), 'https://gitlab.homelab.local');
        await tester.tap(find.text('Save instance'));
        await tester.pumpAndSettle();

        expect(
          client.lastAddedInstance?['base_url'],
          'https://gitlab.homelab.local',
        );
        expect(find.text('Homelab GitLab'), findsOneWidget);
      },
    );
  });
}
