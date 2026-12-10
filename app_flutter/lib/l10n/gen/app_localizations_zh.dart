// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => '更新';

  @override
  String get navLibrary => '软件库';

  @override
  String get navTasks => '任务';

  @override
  String get navSources => '源';

  @override
  String get settings => '设置';

  @override
  String get addPackage => '添加软件包';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个更新可用',
      zero: '所有软件包均已是最新',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => '全部更新';

  @override
  String updateSelected(int count) {
    return '更新（$count）';
  }

  @override
  String get selectPackages => '选择软件包';

  @override
  String get selectAll => '全选';

  @override
  String get cancelSelection => '取消选择';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选 $count 项',
      zero: '选择软件包',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => '需要权限';

  @override
  String get needsPermissionsBody => '“全部更新”会跳过这些项；勾选后可手动更新。';

  @override
  String permissionNew(String names) {
    return '新增权限：$names';
  }

  @override
  String get freeNetworkPermission => '联网权限（allow_free_network）';

  @override
  String get autoSelected => '由“全部更新”自动勾选';

  @override
  String get checking => '正在检查…';

  @override
  String get queued => '排队中';

  @override
  String get downloading => '下载中';

  @override
  String get installing => '安装中';

  @override
  String get waitingUser => '等待确认安装';

  @override
  String get done => '完成';

  @override
  String get failed => '失败';

  @override
  String get cancelled => '已取消';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => '检查更新';

  @override
  String get sectionAvailable => '可用更新';

  @override
  String get sectionPinned => '已固定版本';

  @override
  String get sectionAttention => '需要处理';

  @override
  String get sectionUpToDate => '已是最新';

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '显示 $count 个已是最新的软件包',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => '无法读取 getter 快照';

  @override
  String get startupDiagnostics => '启动诊断';

  @override
  String get setUpInstalledApps => '设置已安装的应用';

  @override
  String get setUpInstalledAppsBody => '选择要让 UpgradeAll 追踪的已安装应用';

  @override
  String get importLegacy => '从旧版 UpgradeAll 导入';

  @override
  String get importLegacyBody => '迁移旧版应用中追踪的应用与软件源设置';

  @override
  String get searchPackages => '搜索软件包';

  @override
  String get filterAll => '全部';

  @override
  String get filterUpdates => '有更新';

  @override
  String get filterPinned => '已固定';

  @override
  String get filterNetwork => '联网权限';

  @override
  String get filterNotInstalled => '未安装';

  @override
  String get platformFilter => '平台';

  @override
  String get platformOther => '其他';

  @override
  String get localDevice => '本机';

  @override
  String get remoteDeviceOffline => '离线';

  @override
  String get libraryEmpty => '没有匹配的软件包';

  @override
  String get libraryEmptyBody => '换个筛选条件，或添加一个软件包。';

  @override
  String installedVersionLine(String installed, String latest) {
    return '已安装 $installed • 可更新到 $latest';
  }

  @override
  String upToDateLine(String installed) {
    return '已安装 $installed • 已是最新';
  }

  @override
  String noCandidatesLine(String installed) {
    return '已安装 $installed • 无候选版本';
  }

  @override
  String get notInstalledLine => '未安装';

  @override
  String get versionUnknown => '未知';

  @override
  String get statusAvailable => '有更新';

  @override
  String get statusUpToDate => '已是最新';

  @override
  String get statusNoCandidates => '无候选版本';

  @override
  String get statusNotInstalled => '未安装';

  @override
  String pinnedTo(String version) {
    return '已固定到 $version';
  }

  @override
  String get installedLabel => '已安装';

  @override
  String get latestLabel => '最新';

  @override
  String get repositoryLabel => '仓库';

  @override
  String get packageIdLabel => '包 ID';

  @override
  String get detailChangelog => '更新内容';

  @override
  String get detailVersions => '版本';

  @override
  String get detailSources => '来源';

  @override
  String get detailDiagnostics => '诊断';

  @override
  String get detailSecurity => '安全公告';

  @override
  String get noAdvisories => '已安装版本暂无已知安全公告';

  @override
  String get networkAccessRequired => '需要网络访问权限';

  @override
  String get networkAccessRequiredBody => '该软件包的提供者请求不受限制的网络访问（free_network）。';

  @override
  String get update => '更新';

  @override
  String get checkUpdate => '检查更新';

  @override
  String get pinVersion => '固定版本';

  @override
  String get unpinVersion => '取消固定';

  @override
  String get pinDialogTitle => '固定到某个版本';

  @override
  String get pinDialogBody => 'Getter 不会提供高于固定版本的更新。';

  @override
  String noUpdateTask(String status) {
    return '没有可执行的更新任务：$status';
  }

  @override
  String submittedTask(String taskId) {
    return '已加入任务 $taskId';
  }

  @override
  String get apiMissing => 'getter 暂未提供';

  @override
  String apiMissingBody(String api) {
    return '需要 getter API：$api';
  }

  @override
  String get selectPackage => '选择一个软件包查看详情';

  @override
  String get tasksEmpty => '暂无任务';

  @override
  String get tasksEmptyBody => '从“更新”发起的下载与安装会显示在这里。';

  @override
  String get tasksUnavailable => '任务运行时不可用';

  @override
  String get tasksActive => '进行中';

  @override
  String get tasksFinished => '已结束';

  @override
  String get cancel => '取消';

  @override
  String get pause => '暂停';

  @override
  String get resume => '继续';

  @override
  String get retry => '重试';

  @override
  String get clearFinished => '清除已结束';

  @override
  String get sourcesRepositories => '仓库与覆盖层';

  @override
  String get sourcesRepositoriesBody => '包 ID 相同时，优先级更高的仓库覆盖低优先级的仓库。';

  @override
  String priority(int value) {
    return '优先级 $value';
  }

  @override
  String get sourcesProviders => '提供者';

  @override
  String get sourcesProvidersBody => '负责检查各类来源的 Lua 提供者。';

  @override
  String get sourcesGenerate => '自动生成软件包';

  @override
  String get sourcesGenerateBody => '扫描已安装应用、F-Droid 或 GitHub 来生成软件包条目';

  @override
  String get repositoryLocal => '你的本地覆盖';

  @override
  String get repositoryOfficial => '官方软件包目录';

  @override
  String get repositoryAutogen => '根据设备自动生成';

  @override
  String get repositoryOther => '仓库';

  @override
  String get loading => '加载中…';

  @override
  String get errorTitle => '出了点问题';

  @override
  String get settingsAppearance => '外观';

  @override
  String get themeMode => '主题';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get dynamicColor => '动态取色';

  @override
  String get dynamicColorBody => '在平台支持时使用壁纸配色（Material You）';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get settingsUpdates => '更新';

  @override
  String get backgroundChecks => '后台检查';

  @override
  String get backgroundChecksBody => '每 6 小时，仅在不计流量的网络下';

  @override
  String get notifyUpdates => '更新通知';

  @override
  String get settingsData => '数据与迁移';

  @override
  String get logs => '日志';

  @override
  String get logsEmpty => '暂无日志';

  @override
  String get settingsAbout => '关于';

  @override
  String get aboutBody => '由 getter 驱动的包管理式更新器';

  @override
  String get previewBadge => '预览';

  @override
  String get addPackageInputLabel => '链接或包 ID';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return '识别到的提供者：$provider';
  }

  @override
  String get addPackageUnknown => '暂时没有提供者能识别它';

  @override
  String get addPackageContinue => '继续';

  @override
  String get addPackageOtherWays => '其他添加方式';

  @override
  String get addScanInstalled => '扫描已安装应用';

  @override
  String get addScanInstalledBody => '将设备上的应用与 F-Droid 等目录进行匹配';

  @override
  String get addFromGithub => '来自 GitHub 仓库';

  @override
  String get addFromGithubBody => '追踪 owner/repo 的发布版本';

  @override
  String get devices => '设备';

  @override
  String get devicesBody =>
      '每台设备对应一个 getter 端点：本机，或通过网络暴露 JSON-RPC 的远程 getter（如 PC）。';

  @override
  String get addDevice => '添加设备';

  @override
  String get deviceName => '设备名称';

  @override
  String get deviceRpcUrl => 'Getter RPC 地址';

  @override
  String get localEndpoint => '本机（进程内）';

  @override
  String get removeDevice => '移除设备';

  @override
  String get add => '添加';

  @override
  String deviceCount(int count) {
    return '$count 台设备';
  }

  @override
  String get grantAll => '全部授予';

  @override
  String get grantAllPending => '授予全部待处理权限';

  @override
  String get authorizeAndUpdate => '授权并更新';

  @override
  String get grantConfirmTitle => '授予这些权限？';

  @override
  String get grantConfirmBody => '确认之后才会授予。内置源也不会预先授权。';

  @override
  String get permissionGranted => '已授予';

  @override
  String get permissionPending => '待授予';

  @override
  String revokePermission(String name) {
    return '撤销$name';
  }

  @override
  String get grantBuiltinSources => '授予内置源';

  @override
  String get builtinSourcesBody => 'GitHub 与 F-Droid 和其他源一样需要授权，不会预先授予。';

  @override
  String get sourceRequestedPermissions => '请求的权限';

  @override
  String get sourceKindBuiltin => '内置';

  @override
  String get sourceKindExtra => '第三方';
}
