import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:xdg_directories/xdg_directories.dart' as xdg;

import '../app/app_settings.dart';
import '../native_getter_adapter.dart';

const _appId = 'net.xzos.upgradeall';
typedef _Call =
    Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>);
typedef _Free = Void Function(Pointer<Utf8>);

/// One process-local Rust runtime. Isolates run blocking getter operations off the UI thread.
class LinuxGetterAdapter extends NativeGetterAdapter {
  LinuxGetterAdapter({String? directory, String? libraryPath})
    : _directory = directory ?? '${xdg.dataHome.path}/$_appId/getter',
      _libraryPath =
          libraryPath ??
          '${File(Platform.resolvedExecutable).parent.path}/lib/libapi_proxy.so';

  final String _directory;
  final String _libraryPath;
  late final _library = DynamicLibrary.open(_libraryPath);
  late final _call = _library.lookup<NativeFunction<_Call>>('upa_call').address;
  late final _free = _library.lookup<NativeFunction<_Free>>('upa_free').address;
  final _events = StreamController<Map<String, Object?>>.broadcast();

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
    final call = _call;
    final free = _free;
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
    : _file = file ?? File('${xdg.configHome.path}/$_appId/appearance.json');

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
