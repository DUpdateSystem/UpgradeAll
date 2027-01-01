/// Web build stub: the browser talks to the Web UI server, not a local daemon.
const int defaultWebuiPort = 6262;

bool get supportsGetterDaemon => false;

String getterDataDirectory() => '';

String getterDaemonConfigPath([String? dataDir]) => '';

String webuiConfigPath([String? dataDir]) => '';

bool readGetterDaemonAutoStart([String? dataDir]) => true;

void writeGetterDaemonAutoStart(bool enabled, [String? dataDir]) {}

int? readWebuiPort([String? dataDir]) => null;

void writeWebuiPort(int? port, [String? dataDir]) {}

String? findGetterCli() => null;

Future<void> startGetterDaemonOnce([String? dataDir]) async {}
