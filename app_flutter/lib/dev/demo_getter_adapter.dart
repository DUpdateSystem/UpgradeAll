/// Rich fixture adapter for design reviews, screenshots and desktop dev runs.
/// Implements the proposed getter APIs so every designed section renders, and
/// simulates the runtime task lifecycle for Update all / selection demos.
library;

import 'dart:async';

import '../data/proposed_getter_api.dart';
import '../getter_adapter.dart';

class DemoGetterAdapter extends FakeGetterAdapter
    implements
        PackageInsightSource,
        ProviderCatalogSource,
        TrackedPackagePolicyWriter,
        PackageFactsSource {
  DemoGetterAdapter({this.remote = false});

  /// A remote PC's getter endpoint (fixture).
  final bool remote;

  final Map<String, String?> _pins = <String, String?>{};
  final List<_DemoTask> _tasks = <_DemoTask>[];
  final StreamController<RuntimeNotificationEnvelope> _notifications =
      StreamController<RuntimeNotificationEnvelope>.broadcast();
  int _tick = 0;
  Timer? _timer;

  static const _localApps = <AppSummary>[
    AppSummary(
      id: 'android/app/org.fdroid.fdroid',
      name: 'F-Droid',
      installedVersion: '1.20.0',
      latestVersion: '2.0.1',
      updateStatus: 'available',
      repositoryId: 'official',
      hasFreeNetworkWarning: false,
    ),
    AppSummary(
      id: 'android/app/com.termux',
      name: 'Termux',
      installedVersion: '0.118.1',
      latestVersion: '0.119.0',
      updateStatus: 'available',
      repositoryId: 'autogen',
      hasFreeNetworkWarning: false,
    ),
    AppSummary(
      id: 'android/app/org.schabi.newpipe',
      name: 'NewPipe',
      installedVersion: '0.27.6',
      latestVersion: '0.28.0',
      updateStatus: 'available',
      repositoryId: 'official',
      hasFreeNetworkWarning: true,
    ),
    AppSummary(
      id: 'android/app/com.google.android.apps.messaging',
      name: 'Messages',
      installedVersion: '20261120',
      latestVersion: '20261201',
      updateStatus: 'available',
      repositoryId: 'local',
      hasFreeNetworkWarning: false,
    ),
    AppSummary(
      id: 'android/app/org.mozilla.fennec_fdroid',
      name: 'Fennec',
      installedVersion: '133.0.3',
      latestVersion: '134.0',
      updateStatus: 'available',
      repositoryId: 'official',
      pinVersion: '133.0.3',
      hasFreeNetworkWarning: false,
    ),
    AppSummary(
      id: 'android/app/com.aurora.store',
      name: 'Aurora Store',
      installedVersion: '4.8.5',
      latestVersion: '4.8.5',
      repositoryId: 'official',
      hasFreeNetworkWarning: false,
    ),
    AppSummary(
      id: 'android/app/org.thoughtcrime.securesms',
      name: 'Signal',
      installedVersion: '7.30.2',
      latestVersion: null,
      updateStatus: 'no_candidates',
      repositoryId: 'local',
      hasFreeNetworkWarning: false,
      diagnostics: <GetterDiagnostic>[
        GetterDiagnostic(
          code: 'provider.http_404',
          message: 'signal.org returned 404 for the APK feed',
        ),
      ],
    ),
  ];

  static const _remoteApps = <AppSummary>[
    AppSummary(
      id: 'cli/nvchecker/neovim',
      name: 'Neovim',
      installedVersion: '0.11.5',
      latestVersion: '0.12.0',
      updateStatus: 'available',
      repositoryId: 'official',
      hasFreeNetworkWarning: false,
    ),
    AppSummary(
      id: 'cli/github/topgrade-rs/topgrade',
      name: 'Topgrade',
      installedVersion: '16.0.0',
      latestVersion: '16.1.0',
      updateStatus: 'available',
      repositoryId: 'official',
      hasFreeNetworkWarning: false,
    ),
    AppSummary(
      id: 'pc/github/zed-industries/zed',
      name: 'Zed',
      installedVersion: '0.215.0',
      latestVersion: '0.216.1',
      updateStatus: 'available',
      repositoryId: 'official',
      hasFreeNetworkWarning: false,
    ),
    AppSummary(
      id: 'pc/github/ghostty-org/ghostty',
      name: 'Ghostty',
      installedVersion: '1.2.0',
      latestVersion: '1.2.0',
      repositoryId: 'official',
      hasFreeNetworkWarning: false,
    ),
  ];

  List<AppSummary> get _base => remote ? _remoteApps : _localApps;

  List<AppSummary> get _currentApps => <AppSummary>[
    for (final app in _base)
      _pins.containsKey(app.id)
          ? AppSummary(
              id: app.id,
              name: app.name,
              installedVersion: app.installedVersion,
              latestVersion: app.latestVersion,
              updateStatus: app.updateStatus,
              repositoryId: app.repositoryId,
              pinVersion: _pins[app.id],
              hasFreeNetworkWarning: app.hasFreeNetworkWarning,
              diagnostics: app.diagnostics,
            )
          : app,
  ];

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    final apps = _currentApps;
    return GetterSnapshot(
      status: remote
          ? 'xz-desktop · getter RPC · checked 2 min ago'
          : 'Pixel 8 · getter 0.1 · checked 5 min ago',
      updateCount: apps
          .where((a) => a.updateStatus == 'available' && a.pinVersion == null)
          .length,
      apps: apps,
      repositories: const <RepositorySummary>[
        RepositorySummary(id: 'local', priority: 100),
        RepositorySummary(id: 'official', priority: 0),
        RepositorySummary(id: 'autogen', priority: -1),
      ],
    );
  }

  @override
  Future<Map<String, PackageFacts>> loadPackageFacts() async {
    if (remote) {
      return <String, PackageFacts>{
        for (final app in _remoteApps)
          app.id: PackageFacts(
            packageId: app.id,
            sourceId: 'github',
            requiresFreeNetwork: app.updateStatus == 'available',
          ),
      };
    }
    return const <String, PackageFacts>{
      'android/app/org.fdroid.fdroid': PackageFacts(
        packageId: 'android/app/org.fdroid.fdroid',
        sourceId: 'fdroid',
        requiresFreeNetwork: true,
      ),
      'android/app/com.termux': PackageFacts(
        packageId: 'android/app/com.termux',
        sourceId: 'github',
        requiresFreeNetwork: true,
      ),
      'android/app/org.schabi.newpipe': PackageFacts(
        packageId: 'android/app/org.schabi.newpipe',
        sourceId: 'fdroid',
        requiresFreeNetwork: true,
      ),
      'android/app/org.mozilla.fennec_fdroid': PackageFacts(
        packageId: 'android/app/org.mozilla.fennec_fdroid',
        sourceId: 'fdroid',
        requiresFreeNetwork: true,
      ),
      'android/app/com.google.android.apps.messaging': PackageFacts(
        packageId: 'android/app/com.google.android.apps.messaging',
        installPermissions: <PermissionDelta>[
          PermissionDelta(name: 'READ_CONTACTS'),
        ],
      ),
    };
  }

  // --- Runtime tasks (simulated) -----------------------------------------

  @override
  Stream<RuntimeNotificationEnvelope> runtimeNotificationEnvelopes() =>
      _notifications.stream;

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
    String? version,
    String? artifactName,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return RuntimeUpdateCheckResult.fromJson(<String, Object?>{
      'package': <String, Object?>{
        'id': packageId,
        'name': packageId.split('/').last,
        'repository': repositoryId ?? 'official',
      },
      'update': <String, Object?>{
        'package_id': packageId,
        'status': 'update_available',
        'installed_version': installedVersion,
        'effective_local_version': pinVersion ?? installedVersion,
        'selected': <String, Object?>{
          'candidate': <String, Object?>{'version': '9.9.9'},
        },
        'actions': <Object?>[
          <String, Object?>{'type': 'download'},
        ],
      },
      'action': <String, Object?>{
        'action_id': 'action-$packageId',
        'package_id': packageId,
      },
    });
  }

  @override
  Future<RuntimeTaskSnapshot> submitRuntimeAction(String actionId) async {
    final packageId = actionId.replaceFirst('action-', '');
    _tasks.removeWhere((t) => t.packageId == packageId);
    final task = _DemoTask(
      id: 'task-${_tasks.length + 1}-$packageId',
      packageId: packageId,
    );
    _tasks.add(task);
    _startTicking();
    return RuntimeTaskSnapshot.fromJson(task.toJson(++_tick));
  }

  void _startTicking() {
    _timer ??= Timer.periodic(const Duration(milliseconds: 700), (_) {
      var anyActive = false;
      for (final task in _tasks) {
        if (task.advance()) anyActive = true;
      }
      _notifications.add(
        const RuntimeNotificationEnvelope(kind: 'task_changed', task: null),
      );
      if (!anyActive) {
        _timer?.cancel();
        _timer = null;
      }
    });
  }

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async {
    return <RuntimeTaskSnapshot>[
      for (final t in _tasks) RuntimeTaskSnapshot.fromJson(t.toJson(_tick)),
    ];
  }

  // --- Insight / providers ------------------------------------------------

  @override
  Future<PackageInsight> loadPackageInsight(String packageId) async {
    final app = _base.firstWhere(
      (a) => a.id == packageId,
      orElse: () => _base.first,
    );
    final latest = app.latestVersion ?? app.installedVersion ?? '1.0';
    return PackageInsight(
      packageId: packageId,
      summary: app.name == 'F-Droid'
          ? 'The official client for the F-Droid repository.'
          : null,
      releases: <PackageRelease>[
        PackageRelease(
          version: latest,
          publishedAt: DateTime(2026, 12, 4),
          changelog:
              '• Rebuilt interface with Material 3\n• Faster repository sync\n• Fixes for Android 16 installs',
          artifactNames: const <String>['arm64-v8a', 'universal'],
        ),
        if (app.installedVersion != null && app.installedVersion != latest)
          PackageRelease(
            version: app.installedVersion!,
            publishedAt: DateTime(2026, 10, 12),
          ),
      ],
      sources: <PackageSourceBinding>[
        PackageSourceBinding(
          repositoryId: app.repositoryId ?? 'official',
          providerId: 'fdroid',
          active: true,
          detail: 'f-droid.org index-v2 · signed metadata',
        ),
      ],
      advisories: const <SecurityAdvisory>[],
    );
  }

  @override
  Future<List<ProviderSummary>> listProviders() async {
    return const <ProviderSummary>[
      ProviderSummary(
        id: 'github',
        name: 'GitHub Releases',
        kind: 'builtin',
        description: 'Releases & assets',
        hasCredentials: true,
        packageCount: 12,
      ),
      ProviderSummary(
        id: 'fdroid',
        name: 'F-Droid',
        kind: 'builtin',
        description: 'index-v2 repositories',
        packageCount: 31,
      ),
      ProviderSummary(
        id: 'lua:pypi',
        name: 'PyPI',
        kind: 'lua',
        description: 'Lua provider · nvchecker parity',
        packageCount: 3,
      ),
    ];
  }

  @override
  Future<void> setPinVersion(String packageId, String? version) async {
    _pins[packageId] = version;
  }
}

class _DemoTask {
  _DemoTask({required this.id, required this.packageId});

  final String id;
  final String packageId;
  int step = 0; // 0 queued, 1..4 download, 5 install, 6 done

  /// Returns true while still active.
  bool advance() {
    if (step >= 6) return false;
    step++;
    return step < 6;
  }

  Map<String, Object?> toJson(int tick) {
    final total = 12000000;
    String status;
    String phase;
    Map<String, Object?>? progress;
    if (step == 0) {
      status = 'queued';
      phase = 'queued';
    } else if (step <= 4) {
      status = 'running';
      phase = 'download';
      // Mirror Rust getter's RuntimeFileDownloadSink: unit "bit" carries
      // real bits (bytes * 8).
      final currentBytes = (total * step / 4).round();
      progress = <String, Object?>{
        'unit': 'bit',
        'current': currentBytes * 8,
        'total': total * 8,
      };
    } else if (step == 5) {
      status = 'running';
      phase = 'install';
    } else {
      status = 'completed';
      phase = 'completed';
    }
    return <String, Object?>{
      'task_id': id,
      'package_id': packageId,
      'status': status,
      'phase': <String, Object?>{'category': phase},
      'progress': progress,
      'capabilities': <String, Object?>{
        'cancel': step < 6,
        'pause': false,
        'resume': false,
        'retry': false,
      },
      'current_diagnostic': null,
      'downloaded_file': null,
      'updated_at': tick,
    };
  }
}
