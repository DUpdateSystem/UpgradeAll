import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import '../shared/self_install_policy.dart';
import '../shared/self_tracking.dart';

/// Windows application id; also the per-user data directory name.
const String windowsAppId = 'net.xzos.upgradeall';

/// getter package id of the built-in self-tracking entry (shared with the
/// Linux AppImage self-tracking entry).
const String windowsSelfPackageId = selfTrackingPackageId;

/// Inno Setup AppId; the HKCU uninstall key is `<AppId>_is1`.
const String windowsInstallerAppId = '{8E9A74B0-2D6F-4D5A-9C3E-7A4B1F2E6D8C}';

const String windowsUninstallRegistryKey =
    'HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\'
    '${windowsInstallerAppId}_is1';

/// Release asset architecture name for the running process.
String windowsArchName([Abi? abi]) {
  final current = abi ?? Abi.current();
  return switch (current) {
    Abi.windowsX64 => 'x86_64',
    Abi.windowsArm64 => 'arm64',
    _ => current.toString().replaceFirst('windows_', ''),
  };
}

/// Installer asset tracked for self-updates on [arch].
String windowsInstallerAssetName(String arch) => 'UpgradeAll-windows-$arch.exe';

/// Command-line switches for a silent per-user install or update.
///
/// `/CURRENTUSER` keeps the install per-user, `/RELAUNCH=1` asks the installer
/// to start UpgradeAll again when it finishes (see tools/upgradeall.iss).
List<String> windowsSilentInstallerArgs({
  bool relaunch = true,
  String? installDir,
}) => <String>[
  '/VERYSILENT',
  '/SUPPRESSMSGBOXES',
  '/CURRENTUSER',
  '/NORESTART',
  if (relaunch) '/RELAUNCH=1',
  // Inno Setup `/DIR=` overrides both DefaultDirName and the directory a
  // previous installation recorded, so the installer writes into the
  // directory the running executable lives in.
  if (installDir != null && installDir.trim().isNotEmpty)
    '/DIR=${installDir.trim()}',
];

/// Command-line switches for a silent per-user uninstall.
List<String> windowsSilentUninstallArgs({bool deleteUserData = false}) =>
    <String>[
      '/VERYSILENT',
      '/SUPPRESSMSGBOXES',
      '/NORESTART',
      if (deleteUserData) '/DELETEUSERDATA=1',
    ];

String _normalizeWindowsPath(String path) {
  var value = path.trim().replaceAll('/', '\\').toLowerCase();
  while (value.endsWith('\\') && value.length > 3) {
    value = value.substring(0, value.length - 1);
  }
  return value;
}

bool sameWindowsPath(String a, String b) =>
    _normalizeWindowsPath(a) == _normalizeWindowsPath(b);

String windowsDirName(String path) {
  final normalized = path.replaceAll('/', '\\');
  final index = normalized.lastIndexOf('\\');
  return index <= 0 ? normalized : normalized.substring(0, index);
}

typedef ProcessRunner =
    Future<ProcessResult> Function(String executable, List<String> arguments);

Future<ProcessResult> defaultProcessRunner(
  String executable,
  List<String> arguments,
) => Process.run(executable, arguments);

/// Reads a string value from `reg query` output.
String? parseRegQueryValue(String output, String valueName) {
  final pattern = RegExp(
    '^\\s*${RegExp.escape(valueName)}\\s+REG_(?:SZ|EXPAND_SZ)\\s+(.*?)\\s*\$',
    multiLine: true,
    caseSensitive: false,
  );
  final value = pattern.firstMatch(output)?.group(1)?.trim();
  return value == null || value.isEmpty ? null : value;
}

/// Extracts the executable from an uninstall string such as
/// `"C:\\...\\unins000.exe"` or `"C:\\...\\unins000.exe" /SILENT`.
String? executableFromUninstallString(String? uninstallString) {
  final value = uninstallString?.trim() ?? '';
  if (value.isEmpty) return null;
  if (value.startsWith('"')) {
    final end = value.indexOf('"', 1);
    return end > 1 ? value.substring(1, end) : null;
  }
  final match = RegExp(r'^(.*?\.exe)', caseSensitive: false).firstMatch(value);
  return match?.group(1) ?? value;
}

/// The per-user installation registered by the installer, if any.
class WindowsInstallRecord {
  const WindowsInstallRecord({required this.installLocation, this.uninstaller});

  final String installLocation;
  final String? uninstaller;

  String get uninstallerPath => uninstaller ?? '$installLocation\\unins000.exe';
}

/// Reads the HKCU uninstall entry written by the per-user installer.
Future<WindowsInstallRecord?> readWindowsInstallRecord({
  ProcessRunner runProcess = defaultProcessRunner,
}) async {
  try {
    final result = await runProcess('reg.exe', <String>[
      'query',
      windowsUninstallRegistryKey,
    ]);
    if (result.exitCode != 0) return null;
    final output = '${result.stdout}';
    var location = parseRegQueryValue(output, 'InstallLocation');
    final uninstaller = executableFromUninstallString(
      parseRegQueryValue(output, 'UninstallString'),
    );
    if (location == null && uninstaller != null) {
      location = windowsDirName(uninstaller);
    }
    if (location == null) return null;
    return WindowsInstallRecord(
      installLocation: location,
      uninstaller: uninstaller,
    );
  } on ProcessException {
    return null;
  }
}

/// Default per-user install directory: `%LOCALAPPDATA%\\Programs\\UpgradeAll`.
String? defaultWindowsInstallDir(Map<String, String> environment) {
  final local = environment['LOCALAPPDATA']?.trim() ?? '';
  if (local.isEmpty) return null;
  return '${local.replaceAll(RegExp(r'[\\/]+\$'), '')}\\Programs\\UpgradeAll';
}

/// The Windows copy of UpgradeAll this process is running from.
class RunningWindowsApp {
  const RunningWindowsApp({
    required this.executablePath,
    required this.installRecord,
    required this.defaultInstallDir,
  });

  /// Detects a Windows launch. Returns null off Windows.
  static Future<RunningWindowsApp?> detect({
    bool? isWindows,
    String? executablePath,
    Map<String, String>? environment,
    ProcessRunner runProcess = defaultProcessRunner,
  }) async {
    if (!(isWindows ?? Platform.isWindows)) return null;
    final env = environment ?? Platform.environment;
    return RunningWindowsApp(
      executablePath: executablePath ?? Platform.resolvedExecutable,
      installRecord: await readWindowsInstallRecord(runProcess: runProcess),
      defaultInstallDir: defaultWindowsInstallDir(env),
    );
  }

  final String executablePath;
  final WindowsInstallRecord? installRecord;
  final String? defaultInstallDir;

  String get executableDir => windowsDirName(executablePath);

  /// True when the installer has registered a per-user installation.
  bool get isInstalled => installRecord != null;

  /// True when this process runs from the installed location.
  bool get isInstalledCopy {
    final record = installRecord;
    if (record != null) {
      return sameWindowsPath(executableDir, record.installLocation);
    }
    final fallback = defaultInstallDir;
    return fallback != null && sameWindowsPath(executableDir, fallback);
  }

  /// The registered uninstaller, when it still exists.
  String? get uninstallerPath {
    final record = installRecord;
    if (record == null) return null;
    final path = record.uninstallerPath;
    return File(path).existsSync() ? path : null;
  }
}

/// Version of this build from the `version.json` Flutter writes into the
/// Windows bundle's assets.
Future<String?> readWindowsBuildVersion({String? executablePath}) async {
  final exeDir = windowsDirName(executablePath ?? Platform.resolvedExecutable);
  final file = File('$exeDir\\data\\flutter_assets\\version.json');
  try {
    if (!await file.exists()) return null;
    final json = jsonDecode(await file.readAsString());
    if (json is Map && json['version'] is String) {
      final version = (json['version'] as String).trim();
      return version.isEmpty ? null : version;
    }
  } on FileSystemException {
    return null;
  } on FormatException {
    return null;
  }
  return null;
}

// --- SHA-256 (FIPS 180-4), so verification needs no external tool on Windows.

const List<int> _k = <int>[
  0x428a2f98,
  0x71374491,
  0xb5c0fbcf,
  0xe9b5dba5,
  0x3956c25b,
  0x59f111f1,
  0x923f82a4,
  0xab1c5ed5,
  0xd807aa98,
  0x12835b01,
  0x243185be,
  0x550c7dc3,
  0x72be5d74,
  0x80deb1fe,
  0x9bdc06a7,
  0xc19bf174,
  0xe49b69c1,
  0xefbe4786,
  0x0fc19dc6,
  0x240ca1cc,
  0x2de92c6f,
  0x4a7484aa,
  0x5cb0a9dc,
  0x76f988da,
  0x983e5152,
  0xa831c66d,
  0xb00327c8,
  0xbf597fc7,
  0xc6e00bf3,
  0xd5a79147,
  0x06ca6351,
  0x14292967,
  0x27b70a85,
  0x2e1b2138,
  0x4d2c6dfc,
  0x53380d13,
  0x650a7354,
  0x766a0abb,
  0x81c2c92e,
  0x92722c85,
  0xa2bfe8a1,
  0xa81a664b,
  0xc24b8b70,
  0xc76c51a3,
  0xd192e819,
  0xd6990624,
  0xf40e3585,
  0x106aa070,
  0x19a4c116,
  0x1e376c08,
  0x2748774c,
  0x34b0bcb5,
  0x391c0cb3,
  0x4ed8aa4a,
  0x5b9cca4f,
  0x682e6ff3,
  0x748f82ee,
  0x78a5636f,
  0x84c87814,
  0x8cc70208,
  0x90befffa,
  0xa4506ceb,
  0xbef9a3f7,
  0xc67178f2,
];

int _rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xffffffff;

/// Lowercase hex SHA-256 of [bytes].
String sha256Hex(List<int> bytes) {
  final h = <int>[
    0x6a09e667,
    0xbb67ae85,
    0x3c6ef372,
    0xa54ff53a,
    0x510e527f,
    0x9b05688c,
    0x1f83d9ab,
    0x5be0cd19,
  ];
  final length = bytes.length;
  final padded = Uint8List(((length + 9 + 63) ~/ 64) * 64)
    ..setRange(0, length, bytes);
  padded[length] = 0x80;
  final bitLength = length * 8;
  final view = ByteData.sublistView(padded);
  view.setUint32(padded.length - 8, bitLength ~/ 0x100000000);
  view.setUint32(padded.length - 4, bitLength & 0xffffffff);
  final w = List<int>.filled(64, 0);
  for (var offset = 0; offset < padded.length; offset += 64) {
    for (var i = 0; i < 16; i++) {
      w[i] = view.getUint32(offset + i * 4);
    }
    for (var i = 16; i < 64; i++) {
      final s0 = _rotr(w[i - 15], 7) ^ _rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
      final s1 = _rotr(w[i - 2], 17) ^ _rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
    }
    var a = h[0], b = h[1], c = h[2], d = h[3];
    var e = h[4], f = h[5], g = h[6], hh = h[7];
    for (var i = 0; i < 64; i++) {
      final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
      final ch = (e & f) ^ (~e & g);
      final t1 = (hh + s1 + ch + _k[i] + w[i]) & 0xffffffff;
      final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final t2 = (s0 + maj) & 0xffffffff;
      hh = g;
      g = f;
      f = e;
      e = (d + t1) & 0xffffffff;
      d = c;
      c = b;
      b = a;
      a = (t1 + t2) & 0xffffffff;
    }
    h[0] = (h[0] + a) & 0xffffffff;
    h[1] = (h[1] + b) & 0xffffffff;
    h[2] = (h[2] + c) & 0xffffffff;
    h[3] = (h[3] + d) & 0xffffffff;
    h[4] = (h[4] + e) & 0xffffffff;
    h[5] = (h[5] + f) & 0xffffffff;
    h[6] = (h[6] + g) & 0xffffffff;
    h[7] = (h[7] + hh) & 0xffffffff;
  }
  return h.map((v) => v.toRadixString(16).padLeft(8, '0')).join();
}

/// Outcome of checking a downloaded installer before running it.
enum InstallerVerification { verified, mismatch, noChecksum }

/// Checks [installerPath] against [expectedSha256] (recorded by getter's
/// download integrity layer). Without a recorded checksum the file is only
/// accepted as [InstallerVerification.noChecksum] when it is a non-empty
/// Windows executable (MZ header).
Future<InstallerVerification> verifyWindowsInstaller(
  String installerPath, {
  String? expectedSha256,
}) async {
  final file = File(installerPath);
  if (!await file.exists()) return InstallerVerification.mismatch;
  final bytes = await file.readAsBytes();
  if (bytes.length < 2 || bytes[0] != 0x4d || bytes[1] != 0x5a) {
    return InstallerVerification.mismatch;
  }
  final expected = expectedSha256?.trim().toLowerCase() ?? '';
  if (expected.length != 64) return InstallerVerification.noChecksum;
  return sha256Hex(bytes) == expected
      ? InstallerVerification.verified
      : InstallerVerification.mismatch;
}

/// Parses a `SHA256SUMS` file (coreutils format: `<hex>  <name>`, binary mode
/// `<hex> *<name>`) and returns the digest recorded for [fileName].
String? sha256FromSums(String sums, String fileName) {
  for (final line in const LineSplitter().convert(sums)) {
    final match = RegExp(
      r'^\\?([0-9a-fA-F]{64})\s+\*?(.+?)\s*$',
    ).firstMatch(line.trim());
    if (match == null) continue;
    var name = match.group(2)!;
    if (name.startsWith('./')) name = name.substring(2);
    if (name == fileName) return match.group(1)!.toLowerCase();
  }
  return null;
}

/// PowerShell literal quoting (single quotes, doubled inside).
String quotePowerShell(String value) => "'${value.replaceAll("'", "''")}'";

typedef DetachedStarter =
    Future<void> Function(String executable, List<String> arguments);

Future<void> _startDetached(String executable, List<String> arguments) async {
  await Process.start(
    executable,
    arguments,
    // Don't keep the installation directory open while it is replaced/removed.
    workingDirectory: Directory.systemTemp.path,
    mode: ProcessStartMode.detached,
  );
}

/// Starts [executable] with [arguments] after this process has exited, so the
/// installer or uninstaller can replace or remove the running files.
///
/// A hidden PowerShell waits for this process id, then runs the program.
Future<void> runAfterThisProcessExits(
  String executable,
  List<String> arguments, {
  int? pidToWaitFor,
  DetachedStarter? startDetached,
}) async {
  final waitPid = pidToWaitFor ?? pid;
  final argList = arguments.map(quotePowerShell).join(', ');
  final script =
      'Wait-Process -Id $waitPid -Timeout 60 -ErrorAction SilentlyContinue; '
      'Start-Process -FilePath ${quotePowerShell(executable)}'
      '${arguments.isEmpty ? '' : ' -ArgumentList $argList'}';
  await (startDetached ?? _startDetached)('powershell.exe', <String>[
    '-NoProfile',
    '-NonInteractive',
    '-WindowStyle',
    'Hidden',
    '-ExecutionPolicy',
    'Bypass',
    '-Command',
    script,
  ]);
}

/// Directory of the executable this process is running from.
String runningWindowsExecutableDir({String? executablePath}) =>
    windowsDirName(executablePath ?? Platform.resolvedExecutable);

/// Runs the downloaded installer silently for the current user once this
/// process exits, and asks it to relaunch UpgradeAll.
///
/// The installer always targets the directory of the currently running
/// executable ([executablePath], default `Platform.resolvedExecutable`), so a
/// copy started from a custom folder updates that folder instead of a
/// previous or default installation elsewhere.
Future<void> scheduleSilentInstaller(
  String installerPath, {
  String? executablePath,
  DetachedStarter? startDetached,
}) {
  final targetDir = runningWindowsExecutableDir(executablePath: executablePath);
  // The installer writes into the running executable's directory, so when
  // that directory is this process's own, the install is a self-install.
  if (selfInstallDisabledByEnvironment &&
      (isRunningSelfPath(targetDir) ||
          sameCanonicalPath(
            targetDir,
            runningWindowsExecutableDir(),
            windows: true,
          ))) {
    throw SelfInstallDisabledException(targetDir);
  }
  return runAfterThisProcessExits(
    installerPath,
    windowsSilentInstallerArgs(installDir: targetDir),
    startDetached: startDetached,
  );
}

/// Runs the registered uninstaller silently once this process exits.
Future<void> scheduleSilentUninstaller(
  String uninstallerPath, {
  required bool deleteUserData,
  DetachedStarter? startDetached,
}) => runAfterThisProcessExits(
  uninstallerPath,
  windowsSilentUninstallArgs(deleteUserData: deleteUserData),
  startDetached: startDetached,
);

/// Finds the installer for [arch] in the newest GitHub release that has one,
/// downloads it, verifies it against the release `SHA256SUMS` (or the asset
/// digest GitHub reports) and returns its path.
Future<String> downloadLatestWindowsInstaller({
  required String arch,
  HttpClient? client,
  Directory? destination,
}) async {
  final http = client ?? HttpClient();
  final assetName = windowsInstallerAssetName(arch);
  try {
    final releases = await _getJson(
      http,
      Uri.https('api.github.com', '/repos/DUpdateSystem/UpgradeAll/releases', {
        'per_page': '10',
      }),
    );
    String? installerUrl;
    String? sumsUrl;
    String? digest;
    if (releases is List) {
      for (final release in releases) {
        if (release is! Map || release['draft'] == true) continue;
        final assets = release['assets'];
        if (assets is! List) continue;
        for (final asset in assets) {
          if (asset is! Map) continue;
          if (asset['name'] == assetName) {
            installerUrl = asset['browser_download_url'] as String?;
            final raw = asset['digest'];
            if (raw is String && raw.startsWith('sha256:')) {
              digest = raw.substring('sha256:'.length);
            }
          } else if (asset['name'] == 'SHA256SUMS') {
            sumsUrl = asset['browser_download_url'] as String?;
          }
        }
        if (installerUrl != null) break;
        sumsUrl = null;
        digest = null;
      }
    }
    if (installerUrl == null) {
      throw StateError('No $assetName in the latest releases');
    }
    final dir =
        destination ??
        await Directory.systemTemp.createTemp('upgradeall-install-');
    final target = File('${dir.path}\\$assetName');
    await _download(http, Uri.parse(installerUrl), target);
    String? expected = digest;
    if (sumsUrl != null) {
      final sums = File('${dir.path}\\SHA256SUMS');
      await _download(http, Uri.parse(sumsUrl), sums);
      expected =
          sha256FromSums(await sums.readAsString(), assetName) ?? expected;
    }
    final verdict = await verifyWindowsInstaller(
      target.path,
      expectedSha256: expected,
    );
    if (verdict != InstallerVerification.verified) {
      await target.delete();
      throw StateError('The downloaded installer failed verification');
    }
    return target.path;
  } finally {
    if (client == null) http.close();
  }
}

Future<Object?> _getJson(HttpClient http, Uri uri) async {
  final request = await http.getUrl(uri);
  request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
  request.headers.set(HttpHeaders.userAgentHeader, 'UpgradeAll');
  final response = await request.close();
  if (response.statusCode != 200) {
    await response.drain<void>();
    throw HttpException('HTTP ${response.statusCode}', uri: uri);
  }
  return jsonDecode(await response.transform(utf8.decoder).join());
}

Future<void> _download(HttpClient http, Uri uri, File target) async {
  final request = await http.getUrl(uri);
  request.headers.set(HttpHeaders.userAgentHeader, 'UpgradeAll');
  final response = await request.close();
  if (response.statusCode != 200) {
    await response.drain<void>();
    throw HttpException('HTTP ${response.statusCode}', uri: uri);
  }
  await target.parent.create(recursive: true);
  await response.pipe(target.openWrite());
}
