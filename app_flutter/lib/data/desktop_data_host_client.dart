import 'data_host_client.dart';
import 'desktop_data_host_client_stub.dart'
    if (dart.library.io) 'desktop_data_host_client_io.dart' as impl;

/// Creates the platform-appropriate [DataHostClient]: Android MethodChannel on
/// Android, native Dart WebDAV + XDG storage on Linux/macOS/Windows, and
/// MethodChannel fallback elsewhere.
DataHostClient createPlatformDataHostClient() =>
    impl.createPlatformDataHostClient();
