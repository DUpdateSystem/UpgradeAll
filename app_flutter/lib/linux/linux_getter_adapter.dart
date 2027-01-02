import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:xdg_directories/xdg_directories.dart' as xdg;

import '../app/app_settings.dart';
import '../data/getter_rpc.dart';
import '../maintenance/desktop_storage.dart';
import '../maintenance/macos_uninstall_backend.dart';
import '../getter_adapter.dart';
import '../native_getter_adapter.dart';
import '../shared/abi_mismatch.dart';
import '../windows/windows_self.dart';
import '../windows/windows_self_tracking.dart';
import 'appimage_self.dart';
import 'appimage_self_tracking.dart';
import 'getter_daemon_config_io.dart';
import 'peer_review_watch.dart';

const _appId = 'net.xzos.upgradeall';
typedef _Call =
    Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>);
typedef _Free = Void Function(Pointer<Utf8>);

/// One process-local Rust runtime. Isolates run blocking getter operations off the UI thread.
String _defaultDesktopGetterDirectory() =>
    DesktopStoragePaths.resolve().getterDir;

String _defaultDesktopLibraryPath() {
  final exeDir = File(Platform.resolvedExecutable).parent.path;
  if (Platform.isWindows) {
    final sibling = '$exeDir\\api_proxy.dll';
    if (File(sibling).existsSync()) return sibling;
    final libPath = '$exeDir\\lib\\api_proxy.dll';
    if (File(libPath).existsSync()) return libPath;
    return sibling;
  }
  if (Platform.isMacOS) {
    final frameworks = '$exeDir/../Frameworks/libapi_proxy.dylib';
    if (File(frameworks).existsSync()) return frameworks;
    final sibling = '$exeDir/libapi_proxy.dylib';
    if (File(sibling).existsSync()) return sibling;
    final libPath = '$exeDir/lib/libapi_proxy.dylib';
    if (File(libPath).existsSync()) return libPath;
    return frameworks;
  }
  return '$exeDir/lib/libapi_proxy.so';
}

File _defaultDesktopAppearanceFile() {
  if (Platform.isWindows) {
    final base =
        Platform.environment['APPDATA'] ??
        Platform.environment['LOCALAPPDATA'] ??
        Directory.current.path;
    return File('$base\\$_appId\\appearance.json');
  }
  if (Platform.isMacOS) {
    final home = Platform.environment['HOME'] ?? Directory.current.path;
    return File('$home/Library/Application Support/$_appId/appearance.json');
  }
  return File('${xdg.configHome.path}/$_appId/appearance.json');
}

/// Version of this build from the macOS bundle's `Contents/Info.plist`.
Future<String?> readMacOsBuildVersion({String? executablePath}) async {
  final bundle = macOsAppBundleFor(executablePath ?? Platform.resolvedExecutable);
  if (bundle == null) return null;
  final plist = File('$bundle/Contents/Info.plist');
  try {
    if (!await plist.exists()) return null;
    final text = await plist.readAsString();
    final match = RegExp(
      r'<key>\s*CFBundleShortVersionString\s*</key>\s*<string>([^<]+)</string>',
    ).firstMatch(text);
    final version = match?.group(1)?.trim();
    return (version == null || version.isEmpty) ? null : version;
  } on FileSystemException {
    return null;
  }
}

class LinuxGetterAdapter extends NativeGetterAdapter
    implements IncomingPairingClient {
  LinuxGetterAdapter({
    String? directory,
    String? libraryPath,
    bool? trackWindowsSelf,
    bool? trackMacOsSelf,
    RunningAppImage? Function()? runningAppImage,
    Future<String?> Function()? buildVersion,
    Future<String?> Function()? macOsBuildVersion,
  }) : _directory = directory ?? _defaultDesktopGetterDirectory(),
       _libraryPath = libraryPath ?? _defaultDesktopLibraryPath(),
       _trackWindowsSelf = trackWindowsSelf ?? Platform.isWindows,
       _trackMacOsSelf = trackMacOsSelf ?? Platform.isMacOS,
       _runningAppImage = runningAppImage ?? RunningAppImage.detect,
       _buildVersion = buildVersion ?? readBuildVersion,
       _macOsBuildVersion = macOsBuildVersion ?? readMacOsBuildVersion;

  final String _directory;
  final String _libraryPath;
  final RunningAppImage? Function() _runningAppImage;
  final Future<String?> Function() _buildVersion;
  final Future<String?> Function() _macOsBuildVersion;
  bool _selfTrackingReady = false;

  final bool _trackWindowsSelf;
  bool _windowsSelfTrackingReady = false;

  final bool _trackMacOsSelf;
  bool _macOsSelfTrackingReady = false;

  /// On Linux AppImage and Windows builds, keeps UpgradeAll itself tracked as
  /// a built-in app and reports the build version as its installed version.
  @override
  Future<GetterSnapshot> loadSnapshot() async {
    final running = _runningAppImage();
    if (running != null && !_selfTrackingReady) {
      try {
        // Make sure getter has created its data directory first.
        await super.loadSnapshot();
        await ensureSelfTrackingPackage(
          getterDirectory: _directory,
          rpc: this,
        );
        _selfTrackingReady = true;
      } catch (_) {
        // Self-tracking is best effort; the rest of the library still loads.
      }
    }
    final selfTrack = _trackWindowsSelf;
    if (selfTrack && !_windowsSelfTrackingReady) {
      try {
        // Make sure getter has created its data directory first.
        await super.loadSnapshot();
        await ensureSelfTrackingPackage(
          getterDirectory: _directory,
          rpc: this,
        );
        _windowsSelfTrackingReady = true;
      } catch (_) {
        // Self-tracking is best effort; the rest of the library still loads.
      }
    }
    final selfTrackMac = _trackMacOsSelf;
    if (selfTrackMac && !_macOsSelfTrackingReady) {
      try {
        await super.loadSnapshot();
        await ensureSelfTrackingPackage(
          getterDirectory: _directory,
          rpc: this,
        );
        _macOsSelfTrackingReady = true;
      } catch (_) {
        // Self-tracking is best effort; the rest of the library still loads.
      }
    }
    final snapshot = await super.loadSnapshot();
    if (selfTrack) {
      final version = await readWindowsBuildVersion();
      if (version == null) return snapshot;
      return applySelfTrackingToSnapshot(
        snapshot,
        getter: this,
        version: version,
      );
    }
    if (selfTrackMac) {
      final version = await _macOsBuildVersion();
      if (version == null) return snapshot;
      return applySelfTrackingToSnapshot(
        snapshot,
        getter: this,
        version: version,
      );
    }
    if (running == null) return snapshot;
    final version = await _buildVersion();
    if (version == null) return snapshot;
    return applySelfTrackingToSnapshot(
      snapshot,
      getter: this,
      version: version,
    );
  }

  late final _library = _openLibrary();

  DynamicLibrary _openLibrary() {
    final library = DynamicLibrary.open(_libraryPath);
    rememberGetterBridgeLibrary(_libraryPath);
    return library;
  }

  late final _call = _library.lookup<NativeFunction<_Call>>('upa_call').address;
  late final _free = _library.lookup<NativeFunction<_Free>>('upa_free').address;
  final _events = StreamController<Map<String, Object?>>.broadcast();
  PeerReviewWatch? _reviews;

  @override
  Stream<Map<String, Object?>> incomingPairings() {
    if (!Platform.isLinux) return const Stream.empty();
    return (_reviews ??= PeerReviewWatch(_directory)).events;
  }

  @override
  bool get supportsLegacyRoomImport => false;
  @override
  bool get supportsInstalledAutogen => false;
  @override
  bool get supportsPlatformInstallPreparation => false;

  @override
  Stream<Map<String, Object?>> runtimeNotifications() => _events.stream;

  @override
  Future<String> invokeNative(
    String method,
    Map<String, Object?> arguments,
  ) async {
    final directory = _directory;
    final int call;
    final int free;
    try {
      // Opens libapi_proxy.so lazily on first use; no architecture check runs
      // up front. Only a failed load inspects the machine architecture.
      call = _call;
      free = _free;
    } catch (error) {
      if (Platform.isLinux) {
        final mismatch = linuxLibraryArchitectureMismatch(error, _libraryPath);
        if (mismatch != null) throw mismatch;
      }
      rethrow;
    }
    final args = jsonEncode(arguments);
    final drain =
        method == 'runtimeOperation' &&
        arguments['operation'] != 'task_list' &&
        arguments['operation'] != 'task_get';
    final (response, events) = await Isolate.run(() {
      final result = _invoke(call, free, directory, method, args);
      // The runtime queues notifications during synchronous task mutations.
      final notifications = drain
          ? _invoke(call, free, directory, 'drainRuntimeNotifications', '{}')
          : null;
      return (result, notifications);
    });
    if (events != null) {
      final envelope = jsonDecode(events) as Map<String, dynamic>;
      for (final event in envelope['data']?['notifications'] ?? const []) {
        _events.add(event as Map<String, Object?>);
      }
    }
    return response;
  }
}

String _invoke(
  int call,
  int free,
  String directory,
  String method,
  String args,
) {
  final invoke = Pointer<NativeFunction<_Call>>.fromAddress(call)
      .asFunction<
        Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>)
      >();
  final release = Pointer<NativeFunction<_Free>>.fromAddress(
    free,
  ).asFunction<void Function(Pointer<Utf8>)>();
  return using((arena) {
    final result = invoke(
      directory.toNativeUtf8(allocator: arena),
      method.toNativeUtf8(allocator: arena),
      args.toNativeUtf8(allocator: arena),
    );
    if (result == nullptr) throw StateError('No response from getter');
    try {
      return result.toDartString();
    } finally {
      release(result);
    }
  });
}

/// Desktop appearance preferences are host state, not part of the getter world.
class LinuxAppSettings extends AppSettings {
  LinuxAppSettings({File? file})
    : _file = file ?? _defaultDesktopAppearanceFile();

  final File _file;
  final _values = <String, Object?>{};

  @override
  Future<Map<String, Object?>?> readAppearance() async {
    _values.clear();
    try {
      if (await _file.exists()) {
        final values = jsonDecode(await _file.readAsString());
        if (values is Map) {
          for (final entry in values.entries) {
            if (entry.key is String) {
              _values[entry.key as String] = entry.value;
            }
          }
        }
      }
    } on FileSystemException {
      // Fall back to defaults and keep in-memory changes usable on unreadable paths.
    } on FormatException {
      // Fall back to defaults so subsequent saves can overwrite corrupted JSON.
    }
    return Map<String, Object?>.of(_values);
  }

  @override
  Future<void> saveAppearance(String key, Object value) async {
    _values[key] = value;
    final temp = File('${_file.path}.$pid.tmp');
    try {
      _file.parent.createSync(recursive: true);
      temp.writeAsStringSync(jsonEncode(_values));
      temp.renameSync(_file.path);
    } on FileSystemException {
      // Keep the in-memory choice on read-only desktops.
      if (temp.existsSync()) {
        try {
          temp.deleteSync();
        } on FileSystemException {
          return;
        }
      }
    }
  }
}

final RegExp _architectureLoadFailure = RegExp(
  r'wrong ELF class|ELFCLASS|Exec format error|errno = 8\b|cannot execute binary file|'
  r'incompatible|unexpected e_machine|EM_[A-Z0-9_]+',
  caseSensitive: false,
);

/// Machine architecture from `uname -m`, only called after a load failure.
String linuxMachineArchitecture() {
  try {
    final result = Process.runSync('uname', <String>['-m']);
    final arch = (result.stdout as String).trim();
    if (result.exitCode == 0 && arch.isNotEmpty) return arch;
  } on ProcessException {
    // Fall through to the Dart ABI name.
  }
  return Abi.current().toString().replaceFirst('linux_', '');
}

/// Converts a failed `DynamicLibrary.open` of [libraryPath] into a structured
/// architecture-mismatch error, or returns null for unrelated failures.
GetterBridgeException? linuxLibraryArchitectureMismatch(
  Object error,
  String libraryPath,
) {
  final text = error.toString();
  if (!_architectureLoadFailure.hasMatch(text) &&
      !_libraryTargetsAnotherMachine(libraryPath)) {
    return null;
  }
  final arch = linuxMachineArchitecture();
  return GetterBridgeException(
    GetterError(
      code: abiMismatchCode,
      message: 'Getter native library $libraryPath cannot run on $arch',
      detail: jsonEncode(<String, Object?>{'platform': 'linux', 'arch': arch}),
    ),
  );
}

const Map<String, int> _elfMachineByUname = <String, int>{
  'x86_64': 62,
  'amd64': 62,
  'aarch64': 183,
  'arm64': 183,
  'riscv64': 243,
  'i686': 3,
  'i386': 3,
};

/// A library built for another CPU can fail with a plain "No such file or
/// directory" (its ELF interpreter is missing), so after a failed load only,
/// compare the library's ELF e_machine with this machine.
bool _libraryTargetsAnotherMachine(String libraryPath) {
  try {
    final file = File(libraryPath);
    if (!file.existsSync()) return false;
    final handle = file.openSync();
    final List<int> header;
    try {
      header = handle.readSync(20);
    } finally {
      handle.closeSync();
    }
    if (header.length < 20 ||
        header[0] != 0x7f ||
        header[1] != 0x45 ||
        header[2] != 0x4c ||
        header[3] != 0x46) {
      return false;
    }
    final littleEndian = header[5] != 2;
    final machine = littleEndian
        ? header[18] | (header[19] << 8)
        : (header[18] << 8) | header[19];
    final host = _elfMachineByUname[linuxMachineArchitecture()];
    return host != null && machine != host;
  } on FileSystemException {
    return false;
  }
}
