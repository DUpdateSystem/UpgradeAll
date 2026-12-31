import 'dart:io';

import 'package:xdg_directories/xdg_directories.dart' as xdg;

/// Desktop access to getter's per-device daemon settings.
///
/// The desktop app talks to the getter daemon through the native bridge. Two
/// small files in the getter data directory are shared with getter itself and
/// the UpgradeAll Web UI launcher, so the app reads and writes them directly:
///
/// * [getterDaemonConfigPath]: getter's `etc/getter/daemon.conf` (`auto_start`).
/// * [webuiConfigPath]: `etc/upgradeall/webui.conf` (`webui_port`).
///
/// Reading and writing works whether or not the daemon is running.
const _appId = 'net.xzos.upgradeall';

/// Default Web UI port, matching `upgradeall-webui`.
const int defaultWebuiPort = 6262;

/// Whether this build is a desktop app that uses the getter daemon.
bool get supportsGetterDaemon => Platform.isLinux || Platform.isWindows;

/// Getter data directory, resolved like the desktop getter adapter.
String getterDataDirectory() {
  if (Platform.isWindows) {
    final base =
        Platform.environment['LOCALAPPDATA'] ??
        Platform.environment['APPDATA'] ??
        Directory.current.path;
    return '$base\\$_appId\\getter';
  }
  return '${xdg.dataHome.path}/$_appId/getter';
}

String _join(String dir, List<String> parts) =>
    <String>[dir, ...parts].join(Platform.pathSeparator);

String getterDaemonConfigPath([String? dataDir]) => _join(
  dataDir ?? getterDataDirectory(),
  <String>['etc', 'getter', 'daemon.conf'],
);

String webuiConfigPath([String? dataDir]) => _join(
  dataDir ?? getterDataDirectory(),
  <String>['etc', 'upgradeall', 'webui.conf'],
);

Map<String, String> _readConf(String path) {
  final file = File(path);
  if (!file.existsSync()) return <String, String>{};
  final values = <String, String>{};
  for (final raw in file.readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final index = line.indexOf('=');
    if (index <= 0) continue;
    values[line.substring(0, index).trim()] = line.substring(index + 1).trim();
  }
  return values;
}

void _writeConf(String path, Map<String, String> values) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  final tmp = File('$path.tmp');
  tmp.writeAsStringSync(
    values.entries.map((entry) => '${entry.key} = ${entry.value}\n').join(),
    flush: true,
  );
  tmp.renameSync(path);
}

/// getter's `daemon.auto_start` (default true).
bool readGetterDaemonAutoStart([String? dataDir]) {
  final value = _readConf(getterDaemonConfigPath(dataDir))['auto_start'];
  if (value == null) return true;
  return !const <String>{'false', '0', 'no', 'off'}.contains(value);
}

/// Writes getter's `daemon.auto_start`, keeping any other keys in the file.
void writeGetterDaemonAutoStart(bool enabled, [String? dataDir]) {
  final path = getterDaemonConfigPath(dataDir);
  final values = _readConf(path)..['auto_start'] = '$enabled';
  _writeConf(path, values);
}

/// Persisted `webui_port`, or null when unset or invalid.
int? readWebuiPort([String? dataDir]) {
  final raw = _readConf(webuiConfigPath(dataDir))['webui_port'];
  final port = raw == null ? null : int.tryParse(raw);
  if (port == null || port < 1 || port > 65535) return null;
  return port;
}

/// Persists `webui_port`; null removes it so the default applies.
void writeWebuiPort(int? port, [String? dataDir]) {
  if (port != null && (port < 1 || port > 65535)) {
    throw ArgumentError.value(port, 'port', 'must be between 1 and 65535');
  }
  final path = webuiConfigPath(dataDir);
  final values = _readConf(path);
  if (port == null) {
    values.remove('webui_port');
  } else {
    values['webui_port'] = '$port';
  }
  if (values.isEmpty) {
    final file = File(path);
    if (file.existsSync()) file.deleteSync();
    return;
  }
  _writeConf(path, values);
}

final List<String> _loadedGetterBridgeLibraries = <String>[];

/// Remembers a desktop bridge library so daemon controls can find its core.
void rememberGetterBridgeLibrary(String libraryPath) {
  if (libraryPath.isEmpty) return;
  final absolute = File(libraryPath).absolute.path;
  _loadedGetterBridgeLibraries.remove(absolute);
  _loadedGetterBridgeLibraries.insert(0, absolute);
}

/// Finds a core packaged beside a bridge library, such as an extracted AppImage.
String? findGetterCliNearLibrary(String libraryPath) {
  if (libraryPath.isEmpty) return null;
  final names = Platform.isWindows
      ? const <String>['upa.exe', 'getter-cli.exe', 'getter.exe']
      : const <String>['upa', 'getter-cli', 'getter'];
  final dir = File(libraryPath).absolute.parent;
  final parent = dir.parent;
  final dirs = <String>[
    dir.path,
    parent.path,
    _join(parent.path, <String>['bin']),
  ];
  for (final entry in dirs) {
    for (final name in names) {
      final candidate = File(_join(entry, <String>[name]));
      if (candidate.statSync().type == FileSystemEntityType.file) {
        return candidate.path;
      }
    }
  }
  return null;
}

/// Locates the bundled `getter-cli` the same way getter's client library
/// does: `GETTER_CORE_BIN`, next to the app executable (or up to three parent
/// directories), relative to the loaded bridge library, then `PATH`.
String? findGetterCli() {
  final names = Platform.isWindows
      ? const <String>['upa.exe', 'getter-cli.exe', 'getter.exe']
      : const <String>['upa', 'getter-cli', 'getter'];
  final explicit = Platform.environment['GETTER_CORE_BIN'];
  if (explicit != null && explicit.isNotEmpty && File(explicit).existsSync()) {
    return explicit;
  }
  var dir = File(Platform.resolvedExecutable).parent;
  for (var depth = 0; depth < 4; depth++) {
    for (final name in names) {
      final candidate = File(_join(dir.path, <String>[name]));
      if (candidate.existsSync()) return candidate.path;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) break;
    dir = parent;
  }
  final exeDir = File(Platform.resolvedExecutable).parent.path;
  final bridge = Platform.environment['UPA_BRIDGE'];
  final libraries = <String>{
    ..._loadedGetterBridgeLibraries,
    if (bridge != null && bridge.isNotEmpty) bridge,
    if (Platform.isWindows) ...[
      _join(exeDir, <String>['api_proxy.dll']),
      _join(exeDir, <String>['lib', 'api_proxy.dll']),
    ] else
      _join(exeDir, <String>['lib', 'libapi_proxy.so']),
  };
  for (final library in libraries) {
    final candidate = findGetterCliNearLibrary(library);
    if (candidate != null) return candidate;
  }
  final path = Platform.environment['PATH'];
  if (path != null) {
    for (final entry in path.split(Platform.isWindows ? ';' : ':')) {
      if (entry.isEmpty) continue;
      for (final name in names) {
        final candidate = File(_join(entry, <String>[name]));
        if (candidate.existsSync()) return candidate.path;
      }
    }
  }
  return null;
}

/// Starts the getter daemon once in the background, even when
/// `daemon.auto_start` is off.
///
/// `getter daemon --detach` itself stays in the foreground, so the process is
/// started detached (its own session on Unix, no console on Windows) with no
/// standard streams, like getter's own auto-start does with setsid.
Future<void> startGetterDaemonOnce([String? dataDir]) async {
  final cli = findGetterCli();
  if (cli == null) {
    throw StateError('getter-cli was not found next to the app or on PATH');
  }
  final dir = dataDir ?? getterDataDirectory();
  Directory(dir).createSync(recursive: true);
  await Process.start(cli, <String>[
    '--data-dir',
    dir,
    'daemon',
    '--detach',
    '--idle-exit',
    '--client-mode',
    'native',
  ], mode: ProcessStartMode.detached);
  // Give the daemon a moment to take the lock and start listening, so the
  // reload that follows reaches it even though auto-start is off.
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (DateTime.now().isBefore(deadline)) {
    if (await _daemonListening(dir)) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

Future<bool> _daemonListening(String dir) async {
  if (Platform.isWindows) {
    // Named pipes are not files; give the daemon a fixed moment to listen.
    await Future<void>.delayed(const Duration(seconds: 2));
    return true;
  }
  final socket = _join(dir, <String>['upgradeall.sock']);
  if (!File(socket).existsSync()) return false;
  try {
    final probe = await Socket.connect(
      InternetAddress(socket, type: InternetAddressType.unix),
      0,
      timeout: const Duration(seconds: 2),
    );
    probe.destroy();
    return true;
  } catch (_) {
    return false;
  }
}
