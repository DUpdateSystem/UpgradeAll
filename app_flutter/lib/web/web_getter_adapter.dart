import 'dart:async';
import 'dart:convert';

import '../data/getter_rpc.dart';
import '../data/remote_getter_rpc.dart';
import '../data/repository_catalog.dart';
import '../getter_adapter.dart';
import 'web_cjk_font.dart';
import 'web_storage.dart';

/// Builds the default same-origin `/rpc` endpoint from `Uri.base`, never
/// hardcoding `http://` or `https://` and never treating SPA sub-routes
/// (like `/updates/foo`) as the RPC base path.
RemoteEndpoint defaultSameOriginRpcEndpoint([Uri? baseUri]) {
  final rawBase = baseUri ?? documentBaseUri();
  // Ensure directory base ends with '/' so resolve('rpc') preserves subpath
  // hosting (e.g. '/upgradeall/' -> '/upgradeall/rpc') while never treating
  // a root SPA route as an extra prefix when document.baseURI is '/'.
  final base = rawBase.path.isEmpty || rawBase.path.endsWith('/')
      ? rawBase
      : rawBase.replace(path: '${rawBase.path}/');
  final rpcUri = base.resolve('rpc');
  final port = rpcUri.hasPort
      ? rpcUri.port
      : (rpcUri.scheme == 'https' ? 443 : 80);
  return RemoteEndpoint(
    host: rpcUri.host.isEmpty ? 'localhost' : rpcUri.host,
    port: port,
    httpUri: rpcUri,
  );
}

/// Web UI [GetterAdapter] backed by an authenticated same-origin getter HTTP
/// JSON-RPC server.
///
/// Implements [GetterAdapter] directly (never extends [FakeGetterAdapter]) so
/// no fake data or fake success can reach the production Web UI:
/// - `loadSnapshot()` fetches real tracked packages (`world.list`) and real
///   repositories (`repo.list`) in parallel and deduplicates concurrent calls.
/// - Packages use honest `updateStatus: 'unknown'` because a server-side
///   getter has no local OS/Android installed-app inventory.
/// - `checkPackageForUpdate()` calls real `package.check_update` JSON-RPC
///   and records the returned latest version.
/// - Non-secret snapshot data is cached in [WebSessionStorage] for immediate
///   first render; refresh errors are propagated so the UI can show a stale
///   banner rather than silently masking failures.
/// - Unsupported Android/local-only operations fail honestly with
///   [GetterBridgeException] or [UnsupportedError].
const int defaultWebHttpTimeoutSeconds = 30;

const Set<String> _idempotentReadMethods = <String>{
  'world.list',
  'repo.list',
  'repo.packages',
  'permissions.list',
  'package.check_update',
  'package.dependencies',
  'package.autoremove_plan',
};

class WebGetterAdapter
    implements
        GetterAdapter,
        GetterRpcClient,
        CachedSnapshotProvider,
        HttpTimeoutConfigurable {
  WebGetterAdapter({
    required this.client,
    required this.storage,
    required this.displayName,
    this.onUnauthorized,
    Map<String, Object?>? initialWorldResult,
    this.retryBackoff = const <Duration>[
      Duration(milliseconds: 400),
      Duration(milliseconds: 1200),
    ],
  }) : _pendingInitialWorldResult = initialWorldResult {
    final cached = readCachedSnapshot();
    if (cached != null) {
      for (final app in cached.apps) {
        if (app.latestVersion != null && app.latestVersion!.isNotEmpty) {
          _checkedLatestVersions[app.id] = app.latestVersion!;
        }
      }
      _lastRepositories = List<RepositorySummary>.unmodifiable(
        cached.repositories,
      );
    }
  }

  final GetterRpcClient client;
  final WebSessionStorage storage;
  final String displayName;
  final void Function()? onUnauthorized;

  final List<Duration> retryBackoff;
  Map<String, Object?>? _pendingInitialWorldResult;
  bool _cacheCleared = false;
  Future<GetterSnapshot>? _inFlightSnapshot;
  final Map<String, Future<Object?>> _inFlightReads =
      <String, Future<Object?>>{};
  List<RepositorySummary> _lastRepositories = const <RepositorySummary>[];
  List<TrackedPackageSummary> _lastTrackedPackages =
      const <TrackedPackageSummary>[];
  final Map<String, String> _checkedLatestVersions = <String, String>{};

  @override
  int get httpTimeoutSeconds =>
      storage.readHttpTimeoutSeconds() ?? defaultWebHttpTimeoutSeconds;

  @override
  void setHttpTimeoutSeconds(int seconds) {
    if (seconds < 1) return;
    storage.writeHttpTimeoutSeconds(seconds);
  }

  @override
  bool get supportsLegacyRoomImport => false;

  @override
  bool get supportsInstalledAutogen => false;

  @override
  bool get supportsPlatformInstallPreparation => false;

  @override
  void initialize() {}

  @override
  List<RepositorySummary> listRepositories() => _lastRepositories;

  @override
  List<TrackedPackageSummary> listTrackedPackages() => _lastTrackedPackages;

  @override
  PackageEvaluation evaluatePackage(String packageId, {String? repositoryId}) {
    throw UnsupportedError(
      'Synchronous package evaluation is not available in the Web UI; '
      'use async checkPackageForUpdate instead.',
    );
  }

  @override
  Future<PlatformInstallHandoff> prepareInstall(String packageId) {
    return Future<PlatformInstallHandoff>.error(
      UnsupportedError(
        'Platform install preparation is not available in the Web UI.',
      ),
    );
  }

  Never _unsupported(String feature) {
    throw GetterBridgeException(
      GetterError(
        code: 'web.unsupported',
        message: '$feature is not available in the Web UI.',
      ),
    );
  }

  @override
  Future<List<MigrationReportSummary>> readMigrationReports() async =>
      const <MigrationReportSummary>[];

  @override
  Future<LegacyMigrationImportResult> importLegacyRoomDatabase(
    String databasePath,
  ) async => _unsupported('Legacy Room database import');

  @override
  Future<InstalledAutogenPreview> previewInstalledAutogen({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async => _unsupported('Android installed-app autogen');

  @override
  Future<InstalledAutogenApplyResult> applyInstalledAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async => _unsupported('Android installed-app autogen');

  @override
  Future<FreshInstallSetupPreview> previewFreshInstallSetup({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async => _unsupported('Fresh-install Android setup');

  @override
  Future<FreshInstallSetupApplyResult> applyFreshInstallSetup(
    FreshInstallSetupPreview preview, {
    List<String>? acceptedPackageIds,
  }) async => _unsupported('Fresh-install Android setup');

  @override
  Future<InstalledAutogenPreview> previewInstalledFdroidAutogen({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async => _unsupported('Installed F-Droid autogen');

  @override
  Future<InstalledAutogenPreview> previewGithubAutogen(
    GithubAutogenPreviewInput input,
  ) async => _unsupported('GitHub autogen preview');

  @override
  Future<InstalledAutogenApplyResult> applyGithubAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async => _unsupported('GitHub autogen apply');

  @override
  Future<FdroidCatalogCacheRefreshResult>
  refreshDefaultFdroidCatalogCache() async =>
      _unsupported('Local F-Droid catalog cache refresh');

  @override
  Future<InstalledAutogenPreview> previewFdroidAutogen(
    Map<String, Object?> payload,
  ) async => _unsupported('F-Droid autogen preview');

  @override
  Future<InstalledAutogenApplyResult> applyFdroidAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async => _unsupported('F-Droid autogen apply');

  @override
  Future<InstalledAutogenApplyResult> applyInstalledFdroidAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async => _unsupported('Installed F-Droid autogen apply');

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
    String? version,
    String? artifactName,
  }) async {
    final params = <String, Object?>{
      'package_id': packageId,
      'repository_id': ?repositoryId,
      'installed_version': ?installedVersion,
      'pin_version': ?pinVersion,
      'version': ?version,
      'artifact_name': ?artifactName,
    };
    final result = await _rpcMap('package.check_update', params);
    final parsed = RuntimeUpdateCheckResult.fromJson(result);
    final latest = parsed.update.selectedVersion;
    if (!_cacheCleared && latest != null && latest.isNotEmpty) {
      _checkedLatestVersions[packageId] = latest;
      final cached = readCachedSnapshot();
      if (cached != null) {
        final updatedApps = <AppSummary>[
          for (final app in cached.apps)
            app.id == packageId
                ? AppSummary(
                    id: app.id,
                    name: app.name,
                    installedVersion: app.installedVersion,
                    latestVersion: latest,
                    updateStatus: app.updateStatus,
                    hasFreeNetworkWarning: app.hasFreeNetworkWarning,
                    repositoryId: app.repositoryId,
                    pinVersion: app.pinVersion,
                  )
                : app,
        ];
        _writeCachedSnapshot(updatedApps, cached.repositories);
      }
    }
    return parsed;
  }

  @override
  Future<RuntimeTaskSnapshot> submitRuntimeAction(String actionId) async =>
      _unsupported('Server-side download/install tasks');

  @override
  Stream<RuntimeNotificationEnvelope> runtimeNotificationEnvelopes() =>
      const Stream<RuntimeNotificationEnvelope>.empty();

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async => const <RuntimeTaskSnapshot>[];

  @override
  Future<RuntimeTaskSnapshot> getRuntimeTask(String taskId) async =>
      _unsupported('Runtime task inspection');

  @override
  Future<RuntimeTaskSnapshot> startRuntimeTask(String taskId) async =>
      _unsupported('Runtime task control');

  @override
  Future<RuntimeTaskSnapshot> pauseRuntimeTask(String taskId) async =>
      _unsupported('Runtime task control');

  @override
  Future<RuntimeTaskSnapshot> resumeRuntimeTask(String taskId) async =>
      _unsupported('Runtime task control');

  @override
  Future<RuntimeTaskSnapshot> cancelRuntimeTask(String taskId) async =>
      _unsupported('Runtime task control');

  @override
  Future<RuntimeTaskSnapshot> retryRuntimeTask(String taskId) async =>
      _unsupported('Runtime task control');

  @override
  Future<RuntimeTaskSnapshot> removeRuntimeTask(String taskId) async =>
      _unsupported('Runtime task control');

  @override
  Future<RuntimeTaskSnapshot> sendRuntimeUserResult(
    String taskId,
    RuntimeUserResult result, {
    String? reason,
  }) async => _unsupported('Runtime task user results');

  @override
  Future<List<RuntimeTaskSnapshot>> cleanRuntimeTasks({
    RuntimeTaskCleanMode mode = RuntimeTaskCleanMode.defaultMode,
  }) async => const <RuntimeTaskSnapshot>[];

  bool _isRetryableRpcError(Object error) {
    if (error is TimeoutException) return true;
    if (error is GetterRpcException) {
      // Never retry auth (401/403) or client/method errors (-32600..-32602).
      if (error.code == -32001 || error.code == -32003) return false;
      if (error.code == -32600 ||
          error.code == -32601 ||
          error.code == -32602) {
        return false;
      }
      return error.code == -32603;
    }
    return false;
  }

  String _canonicalReadKey(String method, Map<String, Object?> params) {
    if (params.isEmpty) return method;
    final keys = params.keys.toList()..sort();
    final ordered = <String, Object?>{for (final k in keys) k: params[k]};
    return '$method::${jsonEncode(ordered)}';
  }

  Future<Object?> _callWithOptionalRetry(
    String method,
    Map<String, Object?> params, {
    required bool isIdempotentRead,
  }) async {
    var attempt = 0;
    while (true) {
      try {
        return await client.jsonRpc(method, params);
      } on GetterRpcException catch (error) {
        if (isRemoteUnauthorizedError(error)) {
          onUnauthorized?.call();
          rethrow;
        }
        if (!isIdempotentRead ||
            !_isRetryableRpcError(error) ||
            attempt >= retryBackoff.length) {
          rethrow;
        }
      } catch (error) {
        if (!isIdempotentRead ||
            !_isRetryableRpcError(error) ||
            attempt >= retryBackoff.length) {
          rethrow;
        }
      }
      final delay = retryBackoff[attempt++];
      if (delay > Duration.zero) {
        await Future<void>.delayed(delay);
      }
    }
  }

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) {
    final isRead = _idempotentReadMethods.contains(method);
    if (!isRead) {
      // Never auto-retry mutations; invalidate in-flight read deduplication
      // so the next read reconciles true server state even if a response drops.
      return _callWithOptionalRetry(
        method,
        params,
        isIdempotentRead: false,
      ).whenComplete(_inFlightReads.clear);
    }
    final key = _canonicalReadKey(method, params);
    final existing = _inFlightReads[key];
    if (existing != null) return existing;
    final future =
        _callWithOptionalRetry(
          method,
          params,
          isIdempotentRead: true,
        ).whenComplete(() {
          _inFlightReads.remove(key);
        });
    _inFlightReads[key] = future;
    return future;
  }

  Future<Map<String, Object?>> _rpcMap(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    final result = await jsonRpc(method, params);
    if (result is Map<String, Object?>) return result;
    if (result is Map) return result.cast<String, Object?>();
    throw GetterRpcException(
      code: -32603,
      message: 'Getter JSON-RPC $method returned a non-object result',
      data: result,
    );
  }

  /// Reads the last cached non-secret snapshot (apps + repositories), or null.
  @override
  GetterSnapshot? readCachedSnapshot() {
    final raw = storage.readCachedSnapshotJson();
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final rawApps = decoded['apps'];
      if (rawApps is! List) return null;
      final apps = <AppSummary>[];
      for (final item in rawApps) {
        if (item is! Map) continue;
        final id = item['id'];
        final name = item['name'];
        if (id is! String || name is! String) continue;
        final latest = item['latestVersion'] as String?;
        final installed = item['installedVersion'] as String?;
        final cachedStatus = item['updateStatus'] as String? ?? 'unknown';
        apps.add(
          AppSummary(
            id: id,
            name: name,
            installedVersion: installed,
            latestVersion: latest,
            updateStatus: cachedStatus,
            hasFreeNetworkWarning: false,
            repositoryId: item['repositoryId'] as String?,
            pinVersion: item['pinVersion'] as String?,
          ),
        );
      }
      final repos = <RepositorySummary>[];
      final rawRepos = decoded['repositories'];
      if (rawRepos is List) {
        for (final item in rawRepos) {
          if (item is! Map) continue;
          final id = item['id'];
          final priority = item['priority'];
          if (id is! String || priority is! num) continue;
          repos.add(RepositorySummary(id: id, priority: priority.toInt()));
        }
      }
      return GetterSnapshot(
        status: displayName,
        updateCount: 0,
        apps: apps,
        repositories: repos,
      );
    } catch (_) {
      return null;
    }
  }

  void _writeCachedSnapshot(
    List<AppSummary> apps,
    List<RepositorySummary> repositories,
  ) {
    if (_cacheCleared) return;
    final payload = jsonEncode(<String, Object?>{
      'cachedAt': DateTime.now().toUtc().toIso8601String(),
      'apps': <Map<String, Object?>>[
        for (final app in apps)
          <String, Object?>{
            'id': app.id,
            'name': app.name,
            if (app.installedVersion != null)
              'installedVersion': app.installedVersion,
            if (app.latestVersion != null) 'latestVersion': app.latestVersion,
            if (app.updateStatus != 'unknown') 'updateStatus': app.updateStatus,
            if (app.repositoryId != null) 'repositoryId': app.repositoryId,
            if (app.pinVersion != null) 'pinVersion': app.pinVersion,
          },
      ],
      'repositories': <Map<String, Object?>>[
        for (final repo in repositories)
          <String, Object?>{'id': repo.id, 'priority': repo.priority},
      ],
    });
    storage.writeCachedSnapshotJson(payload);
  }

  void clearCache() {
    _cacheCleared = true;
    _checkedLatestVersions.clear();
    _lastRepositories = const <RepositorySummary>[];
    _lastTrackedPackages = const <TrackedPackageSummary>[];
    storage.clearCachedSnapshot();
  }

  @override
  Future<GetterSnapshot> loadSnapshot() {
    return _inFlightSnapshot ??= _fetchSnapshot().whenComplete(() {
      _inFlightSnapshot = null;
    });
  }

  Future<GetterSnapshot> _fetchSnapshot() async {
    final initialWorld = _pendingInitialWorldResult;
    _pendingInitialWorldResult = null;

    var repoListFailedTransiently = false;
    final results = await Future.wait<Map<String, Object?>>(<
      Future<Map<String, Object?>>
    >[
      if (initialWorld != null)
        Future<Map<String, Object?>>.value(initialWorld)
      else
        _rpcMap('world.list'),
      _rpcMap('repo.list').catchError((Object err) {
        if (err is GetterRpcException && err.code == -32001) {
          throw err;
        }
        if (err is GetterRpcException && err.code == -32601) {
          // Older server without repo.list method.
          return const <String, Object?>{'repositories': <Object?>[]};
        }
        // Transient network/timeout/5xx failure: never wipe cached repositories.
        repoListFailedTransiently = true;
        return const <String, Object?>{'repositories': <Object?>[]};
      }),
    ]);

    final worldResult = results[0];
    final repoResult = results[1];
    final inventory = await fetchRemoteInstalledInventory(
      this,
      rethrowUnauthorized: true,
    );

    final repositories = repoListFailedTransiently
        ? (_lastRepositories.isNotEmpty
              ? _lastRepositories
              : (readCachedSnapshot()?.repositories ??
                    const <RepositorySummary>[]))
        : _parseRepositories(repoResult['repositories']);
    final displayNames = <String, String>{};
    final worldEntries = worldResult['entries'];
    if (worldEntries is List &&
        worldEntries.isNotEmpty &&
        repositories.isNotEmpty) {
      try {
        final catalog = parseRepoPackages(await _rpcMap('repo.packages'));
        for (final entry in catalog.packages) {
          final name = entry.displayName.trim();
          if (entry.packageId.isEmpty || name.isEmpty) continue;
          displayNames['${entry.repositoryId}\n${entry.packageId}'] = name;
          displayNames.putIfAbsent(entry.packageId, () => name);
        }
      } catch (error) {
        if (error is GetterRpcException && error.code == -32001) rethrow;
        // Keep showing tracked packages if the catalog is temporarily unavailable.
        for (final app in readCachedSnapshot()?.apps ?? const <AppSummary>[]) {
          displayNames.putIfAbsent(app.id, () => app.name);
        }
      }
    }
    final apps = <AppSummary>[];
    final tracked = <TrackedPackageSummary>[];
    final seen = <String>{};
    final entries = worldResult['entries'];
    if (entries is List) {
      for (final entry in entries) {
        if (entry is! Map) continue;
        final packageId = entry['package_id'];
        if (packageId is! String || packageId.isEmpty) continue;
        if (!seen.add(packageId)) continue;
        final repo = entry['resolved_repository'] ?? entry['repository'];
        final repoId = repo is String ? repo : null;
        final pin = entry['pin_version'] is String
            ? entry['pin_version'] as String
            : null;
        final latest = _checkedLatestVersions[packageId];
        final installed = inventory.versionFor(packageId);
        final effectiveInstalled = pin ?? installed;
        final updateStatus =
            (effectiveInstalled != null && latest != null)
                ? (effectiveInstalled == latest ? 'up_to_date' : 'available')
                : 'unknown';
        apps.add(
          AppSummary(
            id: packageId,
            name:
                displayNames['$repoId\n$packageId'] ??
                displayNames[packageId] ??
                (packageId.contains('/')
                    ? packageId.substring(packageId.indexOf('/') + 1)
                    : packageId),
            installedVersion: installed,
            latestVersion: latest,
            updateStatus: updateStatus,
            hasFreeNetworkWarning: false,
            repositoryId: repoId,
            pinVersion: pin,
          ),
        );
        tracked.add(
          TrackedPackageSummary(
            id: packageId,
            enabled: true,
            favorite: false,
            pinVersion: pin,
            repositoryId: repoId,
            packageResolution: 'official_repository_package',
          ),
        );
      }
    }

    _lastRepositories = List<RepositorySummary>.unmodifiable(repositories);
    _lastTrackedPackages = List<TrackedPackageSummary>.unmodifiable(tracked);
    if (apps.any((a) => containsCjk(a.name) || containsCjk(a.id)) ||
        repositories.any((r) => containsCjk(r.id))) {
      ensureWebCjkFontLoaded();
    }
    _writeCachedSnapshot(apps, repositories);
    final updateCount = apps
        .where((a) => a.updateStatus == 'available')
        .length;
    return GetterSnapshot(
      status: displayName,
      updateCount: updateCount,
      apps: apps,
      repositories: repositories,
      updateStatusKnown: inventory.available,
    );
  }

  List<RepositorySummary> _parseRepositories(Object? raw) {
    if (raw is! List) return const <RepositorySummary>[];
    final out = <RepositorySummary>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final id = item['id'];
      if (id is! String || id.isEmpty) continue;
      final priority = item['priority'] is num
          ? (item['priority'] as num).toInt()
          : 0;
      out.add(RepositorySummary(id: id, priority: priority));
    }
    return out;
  }
}
