import 'data_host_client.dart';

DataHostClient createPlatformDataHostClient() =>
    const MethodChannelDataHostClient();
