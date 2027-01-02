import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/data/proposed_getter_api.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/package_detail/package_detail_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/ui_labels.dart';

const _cloverCacheMiss =
    'package evaluation failed: Lua runtime error in '
    '/data/user/0/net.xzos.upgradeall/files/getter/repo/local/android/'
    'ceui.lisa.slinky/9999.lua: provider cache operation failed: '
    "provider cache-only miss for 'github:github-releases-v1:releases:99bfe97e:"
    "CeuiLiSA/Pixiv-Clover' (github)";

const _githubRateLimitBridgeError = GetterBridgeException(
  GetterError(
    code: 'runtime.error',
    message: 'Getter runtime operation failed',
    detail:
        'provider-backed package evaluation failed: Lua runtime error in '
        '/data/user/0/net.xzos.upgradeall/files/getter/repo/local/android/'
        'ceui.lisa.slinky/9999.lua: provider refresh failed: GitHub release '
        'transport returned HTTP 403: GitHub API primary rate limit exceeded; '
        'unauthenticated: configure a GitHub token (github.pat) to raise the '
        'rate limit',
  ),
);

class _CloverAdapter extends DemoGetterAdapter {
  _CloverAdapter(this.app);

  AppSummary app;
  Object? nextCheckError;

  @override
  Future<Map<String, PackageFacts>> loadPackageFacts() async =>
      const <String, PackageFacts>{};

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: <AppSummary>[app],
    repositories: const <RepositorySummary>[],
  );

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
    String? version,
    String? artifactName,
  }) async {
    final err = nextCheckError;
    if (err != null) {
      throw err;
    }
    app = AppSummary(
      id: app.id,
      name: app.name,
      repositoryId: app.repositoryId,
      installedVersion: '0.2.4',
      latestVersion: 'v0.2.4',
      updateStatus: 'up_to_date',
      hasFreeNetworkWarning: true,
      diagnostics: const <GetterDiagnostic>[],
    );
    return RuntimeUpdateCheckResult(
      package: RuntimePackageSummary(
        id: app.id,
        name: app.name,
        repositoryId: 'local',
      ),
      update: const RuntimeUpdateSummary(
        packageId: 'android/ceui.lisa.slinky',
        status: 'up_to_date',
        installedVersion: '0.2.4',
        effectiveLocalVersion: '0.2.4',
        selectedVersion: 'v0.2.4',
        actions: <Map<String, Object?>>[],
      ),
      action: null,
    );
  }
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final zh = lookupAppLocalizations(const Locale('zh'));

  test('userFacingDetail localizes common GetterBridgeException failures', () {
    expect(
      userFacingDetail(en, '$_githubRateLimitBridgeError'),
      en.errorGithubRateLimited,
    );
    expect(
      userFacingDetail(zh, '$_githubRateLimitBridgeError'),
      zh.errorGithubRateLimited,
    );
    expect(
      userFacingDetail(zh, '$_githubRateLimitBridgeError'),
      isNot(zh.errorDetailHidden),
    );

    const tlsErr =
        'GetterBridgeException: runtime.error: Getter runtime operation failed: '
        'peer closed connection without sending TLS close_notify';
    expect(userFacingDetail(en, tlsErr), en.errorTlsFailed);
    expect(userFacingDetail(zh, tlsErr), zh.errorTlsFailed);

    const timeoutErr =
        'GetterBridgeException: runtime.error: Getter runtime operation failed: '
        'provider refresh failed: timeout: global timeout';
    expect(userFacingDetail(en, timeoutErr), en.errorNetworkFailed);
    expect(userFacingDetail(zh, timeoutErr), zh.errorNetworkFailed);

    const notFoundErr =
        'GetterBridgeException: runtime.error: Getter runtime operation failed: '
        'GitHub repository or release endpoint was not found (HTTP 404)';
    expect(userFacingDetail(en, notFoundErr), en.diagSourceNotFound);
    expect(userFacingDetail(zh, notFoundErr), zh.diagSourceNotFound);

    const authErr =
        'GetterBridgeException: runtime.error: Getter runtime operation failed: '
        'GitHub API authentication is required (HTTP 401)';
    expect(userFacingDetail(en, authErr), en.errorSourceAuthRequired);
    expect(userFacingDetail(zh, authErr), zh.errorSourceAuthRequired);

    const proxyErr =
        'GetterBridgeException: runtime.error: Getter runtime operation failed: '
        'invalid proxy configuration: http_proxy/https_proxy is not a valid proxy URL';
    expect(userFacingDetail(en, proxyErr), en.errorInvalidProxy);
    expect(userFacingDetail(zh, proxyErr), zh.errorInvalidProxy);
  });

  testWidgets(
    'Clover detail hides raw cache-miss traceback and surfaces actionable check error with copyable details',
    (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final clover = AppSummary(
        id: 'android/ceui.lisa.slinky',
        name: 'Clover',
        repositoryId: 'local',
        installedVersion: '0.2.4',
        latestVersion: null,
        updateStatus: 'no_candidates',
        hasFreeNetworkWarning: true,
        diagnostics: <GetterDiagnostic>[
          GetterDiagnostic.fromJson(<String, Object?>{
            'code': 'startup.provider_cache_miss',
            'message': 'Not checked yet',
            'details': _cloverCacheMiss,
            'severity': 'info',
          }),
        ],
      );
      final adapter = _CloverAdapter(clover)
        ..nextCheckError = _githubRateLimitBridgeError;
      final settings = AppSettings()..setLocaleOverride(const Locale('zh'));

      await tester.pumpWidget(
        UpgradeAllApp(getter: adapter, settings: settings),
      );
      await tester.pumpAndSettle();

      unawaited(
        PackageDetailPage.open(
          tester.element(find.byKey(AppKeys.appsList)),
          clover,
        ),
      );
      await tester.pumpAndSettle();

      // Informational cache-miss shows "尚未检查更新" without a scary raw Lua traceback.
      expect(find.text(zh.diagNotCheckedYet), findsOneWidget);
      expect(find.text(zh.diagnosticDetails), findsNothing);
      expect(find.textContaining('Lua runtime error'), findsNothing);

      // Tapping "检查更新" when GitHub rate-limits shows a localized message + expandable details.
      await tester.tap(find.text(zh.checkUpdate));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.updateCheckError), findsOneWidget);
      expect(find.text(zh.errorGithubRateLimited), findsOneWidget);
      expect(find.text(zh.errorDetailHidden), findsNothing);
      expect(find.text(zh.diagnosticDetails), findsOneWidget);

      await tester.tap(find.text(zh.diagnosticDetails));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('GitHub API primary rate limit exceeded'),
        findsOneWidget,
      );

      await tester.tap(find.text(zh.diagnosticCopyDetails));
      await tester.pump();
      expect(copied, contains('GitHub API primary rate limit exceeded'));

      // Subsequent successful check clears error and shows up-to-date.
      adapter.nextCheckError = null;
      await tester.tap(find.text(zh.checkUpdate));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.updateCheckError), findsNothing);
      expect(find.text(zh.updateCheckUpToDate), findsOneWidget);
    },
  );
}
