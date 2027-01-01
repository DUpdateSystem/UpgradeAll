import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../data/provider_setup_rpc.dart';
import '../data/repository_catalog.dart';
import 'host_os_stub.dart' if (dart.library.io) 'host_os_io.dart';

/// Platform tags declared by software sources.
const List<String> kSourcePlatforms = <String>[
  'android',
  'macos',
  'windows',
  'linux',
  'freebsd',
];

/// Resolves the running platform. Returns null only for unsupported hosts.
typedef HostPlatformResolver = String? Function();

/// Optional override for tests and hosts that need to change detection.
HostPlatformResolver? debugHostPlatformResolver;

/// Detects the current platform, including the operating system reported by
/// a browser on Web.
String? resolveHostPlatform() {
  final override = debugHostPlatformResolver;
  if (override != null) return override();
  if (isFreeBsdHost()) return 'freebsd';
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.macOS => 'macos',
    TargetPlatform.windows => 'windows',
    TargetPlatform.linux => 'linux',
    TargetPlatform.iOS => 'ios',
    TargetPlatform.fuchsia => null,
  };
}

/// Default platform filter: the current host, or 'all' when unknown.
String defaultPlatformFilter([HostPlatformResolver? resolver]) =>
    (resolver != null ? resolver() : resolveHostPlatform()) ?? 'all';

String sourcePlatformLabel(String platform) => switch (platform) {
  'android' => 'Android',
  'macos' => 'macOS',
  'windows' => 'Windows',
  'linux' => 'Linux',
  'freebsd' => 'FreeBSD',
  'ios' => 'iOS',
  _ => platform,
};

const Map<String, List<String>> _knownSourcePlatforms = <String, List<String>>{
  'fdroid': <String>['android'],
  'f-droid': <String>['android'],
  'izzyondroid': <String>['android'],
  'coolapk': <String>['android'],
  'google_play': <String>['android'],
  'google-play': <String>['android'],
  'lsposed': <String>['android'],
  'magisk': <String>['android'],
  'kernelsu': <String>['android'],
  'apatch': <String>['android'],
  'apt': <String>['linux'],
  'dpkg': <String>['linux'],
  'apk': <String>['linux'],
  'rpm': <String>['linux'],
  'dnf': <String>['linux'],
  'yum': <String>['linux'],
  'zypper': <String>['linux'],
  'emerge': <String>['linux'],
  'portage': <String>['linux'],
  'pacman': <String>['linux'],
  'xbps': <String>['linux'],
  'appman': <String>['linux'],
  'am': <String>['linux'],
  'nix': <String>['linux', 'macos'],
  'freebsd_pkg': <String>['freebsd'],
  'freebsd_ports': <String>['freebsd'],
  'flathub': <String>['linux'],
  'flatpak': <String>['linux'],
  'appimage': <String>['linux'],
  'appimagehub': <String>['linux'],
  'snap': <String>['linux'],
  'aur': <String>['linux'],
  'winget': <String>['windows'],
  'scoop': <String>['windows'],
  'chocolatey': <String>['windows'],
  'microsoft_store': <String>['windows'],
  'windows_apps': <String>['windows'],
  'msys2': <String>['windows'],
  'macos_apps': <String>['macos'],
  'homebrew': <String>['linux', 'macos'],
  'brew': <String>['linux', 'macos'],
  'mac_app_store': <String>['macos'],
  'ios': <String>['ios'],
};

List<String> expandPlatformTags(Iterable<String> tags) {
  final out = <String>{};
  for (final raw in tags) {
    final tag = raw.trim().toLowerCase();
    switch (tag) {
      case '':
        break;
      case 'pc':
      case 'cli':
      case 'desktop':
        out.addAll(const <String>['macos', 'windows', 'linux']);
      case 'darwin':
      case 'osx':
        out.add('macos');
      case 'win':
        out.add('windows');
      default:
        out.add(tag);
    }
  }
  return List<String>.unmodifiable(<String>[
    for (final p in kSourcePlatforms)
      if (out.contains(p)) p,
    for (final p in out)
      if (!kSourcePlatforms.contains(p)) p,
  ]);
}

/// Platforms for a source id. Used when an older backend omits metadata.
List<String> fallbackSourcePlatforms(String providerId) {
  final id = providerId.trim().toLowerCase().split(':').first;
  return _knownSourcePlatforms[id] ?? kSourcePlatforms;
}

List<String> sourcePlatformsOf(SetupDescriptor descriptor) {
  final declared = expandPlatformTags(descriptor.platforms);
  return declared.isNotEmpty
      ? declared
      : fallbackSourcePlatforms(descriptor.providerId);
}

/// Platforms of a repository overlay or source id, preferring backend data.
List<String> platformsForSourceId(
  String id, [
  Map<String, List<String>> sources = const <String, List<String>>{},
]) {
  final normalized = id.trim().toLowerCase();
  return sources[normalized] ??
      sources[normalized.split(':').first] ??
      fallbackSourcePlatforms(normalized);
}

bool sourceSupportsPlatform(List<String> platforms, String? platform) {
  if (platform == null || platform == 'all') return true;
  return platforms.contains(platform);
}

/// Resolves the platforms of a discovered package.
///
/// Explicit package metadata wins over package type and id prefixes. The
/// source's own platform restrictions still apply to every package it serves.
List<String> catalogPlatforms(
  RepositoryPackageEntry entry, [
  Map<String, List<String>> sources = const <String, List<String>>{},
]) {
  final source = platformsForSourceId(entry.category, sources);
  List<String> package = expandPlatformTags(entry.platforms);
  if (package.isEmpty) {
    final typeHead = (entry.type ?? '').toLowerCase().split(':').first;
    final idHead = entry.packageId.toLowerCase().split('/').first;
    if (entry.isMagiskModule || typeHead == 'android') {
      package = const <String>['android'];
    } else if (kSourcePlatforms.contains(typeHead)) {
      package = <String>[typeHead];
    } else if (kSourcePlatforms.contains(idHead)) {
      package = <String>[idHead];
    } else if (typeHead == 'pc' || typeHead == 'cli') {
      package = expandPlatformTags(<String>[typeHead]);
    } else {
      package = source;
    }
  }
  return List<String>.unmodifiable(package.where((p) => source.contains(p)));
}

/// Compact platform tags displayed on a software source.
class SourcePlatformTags extends StatelessWidget {
  const SourcePlatformTags({super.key, required this.platforms});

  final List<String> platforms;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: <Widget>[
        for (final platform in platforms)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              sourcePlatformLabel(platform),
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
