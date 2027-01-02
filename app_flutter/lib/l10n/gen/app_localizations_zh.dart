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
  String get navLibrary => '应用库';

  @override
  String get navTasks => '任务';

  @override
  String get navSources => '源';

  @override
  String get settings => '设置';

  @override
  String get addPackage => '添加应用';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个更新可用',
      zero: '所有应用均已是最新',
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
  String get selectPackages => '选择应用';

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
      zero: '选择应用',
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
  String get freeNetworkPermission => '允许应用脚本联网';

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
  String summaryNotInstalled(int count) {
    return '$count 个软件包未安装';
  }

  @override
  String get updateStatusUnknown => '状态未知';

  @override
  String summaryUnknown(int count) {
    return '$count 个软件包状态未知';
  }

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
  String get getterUnavailable => '无法加载应用列表';

  @override
  String get startupDiagnostics => '启动诊断';

  @override
  String get setUpInstalledApps => '设置已安装的应用';

  @override
  String get setUpInstalledAppsBody => '选择要让 UpgradeAll 追踪的已安装应用';

  @override
  String get importLegacy => '从旧版 UpgradeAll 导入';

  @override
  String get importLegacyBody => '恢复旧版追踪的应用并查看迁移报告';

  @override
  String get legacyRecoveryNote =>
      '旧版数据库和偏好设置仍保留在此设备上。请重新确认来源授权、重新登录并再次输入 WebDAV 密码。自动安装和自定义下载设置未迁移。';

  @override
  String get searchPackages => '搜索应用';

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
  String get libraryEmpty => '没有匹配的应用';

  @override
  String get libraryEmptyBody => '前往发现应用，从应用商店或代码托管仓库添加要跟踪的应用。';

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
    return '已安装 $installed • 暂未检测到更新';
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
  String get statusNoCandidates => '暂未检测到更新';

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
  String get packageIdLabel => '应用包名';

  @override
  String get detailChangelog => '更新内容';

  @override
  String get detailVersions => '版本';

  @override
  String get detailSources => '来源';

  @override
  String get detailDiagnostics => '需要留意的问题';

  @override
  String get detailSecurity => '安全公告';

  @override
  String get noAdvisories => '已安装版本暂无已知安全公告';

  @override
  String get networkAccessRequired => '需要网络访问权限';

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
  String get pinDialogBody => '固定后，UpgradeAll 不会再提示比该版本更新的版本。';

  @override
  String noUpdateTask(String status) {
    return '目前不需要更新。';
  }

  @override
  String get selectPackage => '选择一个应用查看详情';

  @override
  String get tasksEmpty => '暂无任务';

  @override
  String get tasksEmptyBody => '从“更新”发起的下载与安装会显示在这里。';

  @override
  String get tasksUnavailable => '暂时无法查看任务';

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
  String get sourcesRepositories => '应用来源';

  @override
  String get sourcesRepositoriesBody => '同一个应用出现在多个来源时，排在前面的来源优先。';

  @override
  String priority(int value) {
    return '优先级 $value';
  }

  @override
  String get sourcesProviders => '来源类型';

  @override
  String get sourcesProvidersBody => 'UpgradeAll 可以用来检查更新的网站和服务类型。';

  @override
  String get sourcesGenerate => '自动生成应用';

  @override
  String get sourcesGenerateBody => '扫描已安装应用、F-Droid 或 GitHub，自动添加应用';

  @override
  String get repositoryLocal => '本机添加';

  @override
  String get repositoryOfficial => '官方应用目录';

  @override
  String get repositoryAutogen => '根据设备自动生成';

  @override
  String get repositoryOther => '其他来源';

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
  String get backgroundChecks => '后台检查更新';

  @override
  String get backgroundChecksBody => '定期检查已追踪的应用是否有更新。';

  @override
  String get notifyUpdates => '更新通知';

  @override
  String get settingsData => '数据与迁移';

  @override
  String get nodeIdTitle => '本机节点 ID';

  @override
  String get nodeIdEdit => '查看或更改本机 UUID';

  @override
  String get nodeIdRandom => '随机生成新 ID';

  @override
  String get nodeIdConfirm => '确认';

  @override
  String get nodeIdInvalid => '请输入有效的 UUIDv4，或随机生成新 ID。';

  @override
  String get nodeIdUnavailable => '无法读取当前 ID。确认新 ID 后将替换原 ID。';

  @override
  String get nodeIdError => '节点 ID 操作失败，请重试。';

  @override
  String get nodeIdSaved => '已保存节点 ID。';

  @override
  String get backupNodeIdNote => '备份默认包含本机节点 ID，还原时可选择是否恢复该 ID。';

  @override
  String get restoreNodeId => '恢复节点 ID？';

  @override
  String get restoreNodeIdHelp => '何时需要恢复 ID？';

  @override
  String get restoreNodeIdUse => '仅在置换旧设备或从备份还原原设备时，才需要恢复旧 ID。';

  @override
  String get nodeIdWarning => '请勿让两台设备使用相同的 ID，否则会导致不可预测的行为。';

  @override
  String get restoreBackupTitle => '还原备份？';

  @override
  String get restoreBackupAction => '还原';

  @override
  String get restoreBackupBody => '将覆盖本机对应的 Getter 配置文件。备份中没有的文件会保留。';

  @override
  String restoreBackupFiles(int count) {
    return '$count 个文件';
  }

  @override
  String get logs => '日志';

  @override
  String get logsEmpty => '暂无日志';

  @override
  String get settingsAbout => '关于';

  @override
  String get aboutBody => '帮你的应用保持最新，就像应用商店一样。';

  @override
  String get previewBadge => '预览';

  @override
  String get addPackageInputLabel => '链接或应用包名';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return '识别到的来源：$provider';
  }

  @override
  String get addPackageUnknown => '没有来源能识别它';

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
  String get devicesBody => '仅保存地址不会连接设备。移除地址不会取消配对。';

  @override
  String get addDevice => '添加设备';

  @override
  String get deviceInventory => '已保存的清单';

  @override
  String get deviceInventoryUnknown => '本机尚未保存这台设备的清单。';

  @override
  String get deviceInventoryEmpty => '已保存的清单为空。';

  @override
  String get deviceInventoryError => '无法读取已保存的清单。';

  @override
  String get deviceInventoryStale => '这是本机保存的副本，内容可能已过期。';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return '采集时间：$time · 修订 $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return '已安装：$installed · 最新：$latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return '用于比较的已安装版本：$version';
  }

  @override
  String get deviceUnpair => '解除配对';

  @override
  String get deviceUnpairWarning => '本机会撤销对方的访问权限，并停止订阅对方的应用清单。默认删除已保存的地址。';

  @override
  String get deviceUnpairKeepAddresses => '保留地址，列为待配对设备';

  @override
  String get deviceSubscription => '清单订阅';

  @override
  String get deviceSubscriptionHint =>
      '在本机订阅对方的清单。对方仍需单独授权，本机才能读取清单。退订后保留本机已有的副本。';

  @override
  String get deviceSubscribed => '已订阅';

  @override
  String get deviceNotSubscribed => '未订阅';

  @override
  String get deviceSubscribe => '订阅';

  @override
  String get deviceUnsubscribe => '退订';

  @override
  String get deviceSubscriptionError => '无法确认订阅状态。请重新打开清单订阅，核对当前设置。';

  @override
  String get devicePermissions => '设备权限';

  @override
  String get devicePermissionsHint => '选择允许对方在本机执行的操作。取消全部勾选可撤销所有权限，仍保留配对。';

  @override
  String get devicePermissionsSaveError => '无法确认更改是否生效。请重新打开设备权限，核对当前设置。';

  @override
  String get peerReconcileTitle => '清单对账间隔';

  @override
  String get peerReconcileHint => '定时核对已连接设备的订阅清单。此设置不会主动连接设备。';

  @override
  String get peerReconcileSeconds => '间隔（秒）';

  @override
  String get peerReconcileOff => '输入 0 关闭定时对账。设备上线或收到变更提示时仍会核对清单。';

  @override
  String get peerReconcileInvalid => '请输入 0 到 4294967295 之间的整数。';

  @override
  String get peerReconcileError => '无法确认对账间隔。请重新打开此设置，核对已保存的值。';

  @override
  String get pairingDefaults => '默认配对权限';

  @override
  String get pairingSelection => '核对设备与本次权限';

  @override
  String get pairingDefaultsHint => '设置配对新设备时默认勾选的权限，不影响已配对设备。';

  @override
  String get pairingSelectionHint => '请对照另一台设备核对两个指纹，再选择允许对方在本机执行的操作。';

  @override
  String get pairingLocalFingerprint => '本机指纹 · SHA-256';

  @override
  String get pairingPeerFingerprint => '对方指纹 · SHA-256';

  @override
  String get pairingScan => '扫描二维码';

  @override
  String get pairingScanMatch => '对方指纹一致。请在另一台设备上核对本机指纹。';

  @override
  String get pairingScanMismatch => '二维码与对方指纹不符。如果指纹不同，请勿配对。';

  @override
  String get pairingScanUnavailable => '未获取扫码结果。请手动核对或重试。';

  @override
  String get pairingVerified => '已在另一台设备上核对两个指纹';

  @override
  String get pairingInventory => '读取本机软件清单';

  @override
  String get pairingCache => '缓存共享数据';

  @override
  String get pairingForward => '转发（仅为兼容保留，数据桥无需此权限）';

  @override
  String get pairingControl => '请求远程控制';

  @override
  String get pairingContinue => '确认配对';

  @override
  String get pairingLoadError => '无法读取配对权限。';

  @override
  String get pairingSaveError => '无法保存默认配对权限。';

  @override
  String get deviceName => '设备名称';

  @override
  String get deviceAddress => '地址（主机:端口）';

  @override
  String get devicePair => '配对';

  @override
  String get deviceSaveLater => '仅保存地址';

  @override
  String get editDevice => '编辑设备';

  @override
  String get devicePending => '不可用 · 等待配对';

  @override
  String get devicePaired => '已配对 · 连接状态未知';

  @override
  String get removeDeviceAddress => '移除地址，保留配对';

  @override
  String get devicePairError => '配对暂不可用，未保存设备。如需保留地址，请选择「仅保存地址」。';

  @override
  String get peerUnreachable => '无法连接设备，未保存。如需保留地址，请选择「仅保存地址」。';

  @override
  String get deviceIdentityMismatch => '设备身份不匹配。请检查设备及其密钥。';

  @override
  String get deviceBindingMismatch => '配对记录不一致。请在两台设备上重新核对双方指纹。';

  @override
  String get deviceUnconfirmed => '配对尚未确认，请核对两台设备的状态后再试。';

  @override
  String get deviceInvalid => '请检查设备名称和地址（主机:端口）。';

  @override
  String get deviceLoadError => '无法加载设备列表。';

  @override
  String get deviceSaveError => '无法保存设备更改。';

  @override
  String get deviceRpcUrl => '设备地址';

  @override
  String get localEndpoint => '在本机上';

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

  @override
  String get settingsConfiguration => '高级设置与脚本';

  @override
  String get configurationTitle => '高级设置';

  @override
  String get configurationBody => '更新通道、下载设置、应用列表和自定义脚本。';

  @override
  String get configRpcUnavailableTitle => '暂时无法打开设置';

  @override
  String get configRpcUnavailableBody =>
      '请连接到正在运行的 UpgradeAll 服务，才能修改设置、管理脚本或同步来源。';

  @override
  String get configModeSimple => '简单';

  @override
  String get configModeAdvanced => '高级';

  @override
  String get configReadonly => '只读';

  @override
  String get configAdvancedCardTitle => '高级编辑';

  @override
  String configAdvancedCardBody(String path) {
    return '$path 已被手动修改过，因此隐藏了简单控件，以免覆盖你的修改。';
  }

  @override
  String get configOpenRawFile => '在编辑器中打开';

  @override
  String get configOpenFile => '打开文件';

  @override
  String get configConflictBanner => '这个文件已在别处被修改，请先重新加载再保存。';

  @override
  String get configReload => '重新加载';

  @override
  String get configSave => '保存';

  @override
  String configSaved(String path) {
    return '已保存 $path';
  }

  @override
  String get configRawEditorSlice2bNote => '纯文本编辑器；如果文件在别处被修改，会提醒你。';

  @override
  String get configValidationErrors => '发现的问题';

  @override
  String get configMakeConfSection => '通用更新设置';

  @override
  String get configFilesSection => '设置文件';

  @override
  String get configAcceptKeywords => '更新通道';

  @override
  String get configFeatures => '附加选项';

  @override
  String get configFeatureLocked => '始终开启';

  @override
  String get configMakeOpts => '并行处理数量';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return '当前值 $raw 超过滑块上限 $max，在您主动调整前将原样保留。';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return '当前值：$raw';
  }

  @override
  String get configMirrors => '下载镜像';

  @override
  String get configAddMirror => '添加镜像地址';

  @override
  String get configProxySection => '代理';

  @override
  String get configHttpProxy => 'HTTP 代理';

  @override
  String get configHttpsProxy => 'HTTPS 代理';

  @override
  String get configSaveProxy => '保存代理';

  @override
  String get configHooksTitle => '自定义脚本';

  @override
  String get configHooksBody =>
      '在特定时刻自动运行的脚本，例如同步来源后或安装应用后。可以开关整个脚本文件或其中的单个步骤。';

  @override
  String get configHooksExposedPhases => '脚本可以运行的时机';

  @override
  String get configHooksEmpty => '还没有自定义脚本。';

  @override
  String get configHooksFileEnabled => '文件已启用';

  @override
  String get configHooksFileHidden => '已关闭';

  @override
  String get configHooksMayAbort => '可以中止操作';

  @override
  String get configEntriesEmpty => '这里还没有内容。';

  @override
  String get configAddAtom => '添加应用';

  @override
  String get configAddSet => '添加集合';

  @override
  String get configSetName => '集合名称';

  @override
  String get configAtomLabel => '应用包名（如 android/app/org.example）';

  @override
  String get configTags => '标签';

  @override
  String get configAddTag => '添加标签';

  @override
  String get configTagFavorite => '收藏';

  @override
  String get configNotes => '备注';

  @override
  String get configEditNote => '编辑备注';

  @override
  String get configNoteHint => '留空可删除备注';

  @override
  String configEntryVersion(String version) {
    return '版本：$version';
  }

  @override
  String configEntryPinned(String version) {
    return '固定版本：$version';
  }

  @override
  String get configMaskNotice => '被忽略的应用在检查更新时会被跳过。这与固定版本是两回事。';

  @override
  String get configWorld => '已追踪的应用';

  @override
  String get configWorldSets => '应用分组';

  @override
  String get configWorldSetsHint => '给已追踪的应用分组，方便一起管理。';

  @override
  String get configRepoSync => '同步来源';

  @override
  String get configRepoSyncRunning => '正在同步来源…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return '成功 $synced · 跳过 $skipped · 失败 $failed';
  }

  @override
  String get configRepoSyncPartialFailure => '部分来源同步失败';

  @override
  String get configRepoSyncSynced => '成功';

  @override
  String get configRepoSyncSkipped => '跳过';

  @override
  String get configRepoSyncFailed => '失败';

  @override
  String get configRepoSyncChanged => '有更新';

  @override
  String get configRepoSyncEmpty => '未处理任何来源。';

  @override
  String configLoadFailed(String error) {
    return '加载失败：$error';
  }

  @override
  String get configClose => '关闭';

  @override
  String get configCancel => '取消';

  @override
  String get configDelete => '删除';

  @override
  String configLine(int line) {
    return '第 $line 行';
  }

  @override
  String configSavedFormatted(String path) {
    return '已保存并格式化 $path';
  }

  @override
  String get configEditorUndo => '撤销';

  @override
  String get configEditorRedo => '重做';

  @override
  String get configEditorWrap => '换行';

  @override
  String get configEditorComplete => '补全';

  @override
  String get configEditorDocs => '文档';

  @override
  String get configEditorCheck => '检查';

  @override
  String get configEditorFormatOnSave => '格式化 (U8)';

  @override
  String get configEditorFormatOnSaveNote => '保存时会自动整理文件格式（统一缩进、引号和换行）。';

  @override
  String get configEditorNoDiagnostics => '无问题';

  @override
  String configEditorErrorCount(int count) {
    return '$count 个错误';
  }

  @override
  String configEditorWarningCount(int count) {
    return '$count 个警告';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return '第 $line 行，第 $column 列';
  }

  @override
  String get configEditorNoCompletions => '当前位置无补全建议。';

  @override
  String get configEditorNoHover => '这里没有说明。';

  @override
  String get configEditorHoverType => '类型';

  @override
  String get configEditorHoverDefault => '默认值';

  @override
  String get configEditorHoverInvariants => '规则';

  @override
  String get configEditorSyntaxLua => '脚本';

  @override
  String get configEditorSyntaxIni => '设置文件';

  @override
  String get configEditorSyntaxDiff => '修改对比';

  @override
  String get configEditorSyntaxPortage => '应用列表';

  @override
  String get configEditorSyntaxPlain => '纯文本';

  @override
  String get pending => '等待中…';

  @override
  String get preparing => '准备中…';

  @override
  String get verifying => '校验中…';

  @override
  String get paused => '已暂停';

  @override
  String etaRemaining(String eta) {
    return '剩余 $eta';
  }

  @override
  String get speedStalled => '等待数据…';

  @override
  String get setupSectionTitle => '来源设置';

  @override
  String get setupSectionBody => '设置内置和第三方来源。登录是可选的，保存的密码只存放在本机的安全存储中。';

  @override
  String get setupPrivacyNone => '免账号';

  @override
  String get setupPrivacyAnonymous => '匿名';

  @override
  String get setupPrivacyAccount => '登录';

  @override
  String get setupStateReady => '已就绪';

  @override
  String get setupStateUnconfigured => '待设置';

  @override
  String get setupStateNeedsReauth => '需重新登录';

  @override
  String get setupStateRateLimited => '已限流';

  @override
  String get setupStateNeedsRoot => '需要 Root';

  @override
  String get setupStateUnavailable => '不可用';

  @override
  String get setupStateError => '错误';

  @override
  String setupRetryAfter(int seconds) {
    return '$seconds 秒后重试';
  }

  @override
  String get setupRecommended => '推荐';

  @override
  String get setupQuickStart => '免登录直接启用';

  @override
  String get setupConfigure => '设置';

  @override
  String get setupSwitchMode => '更换登录方式';

  @override
  String get setupReset => '重置';

  @override
  String setupResetConfirmTitle(String provider) {
    return '重置 $provider？';
  }

  @override
  String get setupResetConfirmBody => '将清除已保存的登录信息，并把这个来源恢复为未设置状态。';

  @override
  String setupResetDone(String provider) {
    return '已重置 $provider';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider 已就绪';
  }

  @override
  String get setupThirdPartyBadge => '第三方';

  @override
  String get setupEmpty => '目前没有可以设置的来源。';

  @override
  String setupLoadFailed(String error) {
    return '加载来源设置失败：$error';
  }

  @override
  String setupStepRunning(String action) {
    return '正在执行 $action…';
  }

  @override
  String get setupStepRun => '执行';

  @override
  String get setupFieldRequired => '此项为必填。';

  @override
  String get setupFieldInvalidPattern => '输入格式不符合要求。';

  @override
  String get setupFieldHelpLink => '帮助链接';

  @override
  String get setupCopy => '复制';

  @override
  String get setupCopied => '已复制';

  @override
  String get setupCopyUrl => '复制链接';

  @override
  String get setupOpenWebSignIn => '打开登录';

  @override
  String get setupWebLoginCancelled => '已取消登录，可随时重试。';

  @override
  String get setupWebLoginUnavailable => '当前宿主不支持内嵌 WebView 登录，请复制链接在外部完成后继续。';

  @override
  String get setupDeviceCodeLabel => '验证码';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return '$seconds 秒后过期';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return '每 $seconds 秒检查';
  }

  @override
  String get setupHostCapabilityOptional => '可选';

  @override
  String get setupHostCapabilityCheck => '检查本机';

  @override
  String get setupHostCapabilityGranted => '本机可用';

  @override
  String get setupHostCapabilityMissing => '本机不可用';

  @override
  String get setupChoiceRequired => '请先选择一项再继续。';

  @override
  String get setupRetry => '重试';

  @override
  String setupUseFallback(String mode) {
    return '切换至 $mode';
  }

  @override
  String get setupDone => '完成';

  @override
  String get setupClose => '关闭';

  @override
  String get setupPreferences => '偏好设置';

  @override
  String get setupCapabilities => '可用能力';

  @override
  String get setupActiveMode => '当前登录方式';

  @override
  String setupErrorCode(String code) {
    return '错误码：$code';
  }

  @override
  String get setupStoredSecretsNotice => '密码和登录密钥会直接存入本机的安全存储，不会写进明文设置文件。';

  @override
  String get setupRefresh => '刷新';

  @override
  String get logsEmptyBody => '检查更新、下载和同步的活动记录会显示在这里。';

  @override
  String get logsUnavailable => '当前连接无法查看活动日志。';

  @override
  String get logsRefresh => '重新加载日志';

  @override
  String get logsTail => '加载新日志';

  @override
  String get logsCopy => '复制日志';

  @override
  String get logsClear => '清空日志';

  @override
  String get logsClearConfirmTitle => '清空运行日志？';

  @override
  String get logsClearConfirmBody => '这会删除内存中保存的所有日志。';

  @override
  String get logsCancel => '取消';

  @override
  String logsCleared(int count) {
    return '已清空 $count 条日志';
  }

  @override
  String logsCopied(int count) {
    return '已复制 $count 条日志';
  }

  @override
  String get logsLevelAll => '全部';

  @override
  String get logsLevelInfo => '信息及以上';

  @override
  String get logsLevelWarn => '警告和错误';

  @override
  String get logsLevelError => '仅错误';

  @override
  String get logsSearchHint => '按目标、消息或字段筛选';

  @override
  String logsStats(int buffered, int capacity) {
    return '已缓冲 $buffered / $capacity 条';
  }

  @override
  String logsDropped(int count) {
    return '上次拉取后丢失 $count 条';
  }

  @override
  String get logsLoadFailed => '无法加载日志';

  @override
  String get logsRetry => '重试';

  @override
  String get logsNoMatch => '没有符合当前筛选条件的日志';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => '已跟踪的 Magisk 模块';

  @override
  String get magiskInstalledHeader => '已安装但未跟踪的模块';

  @override
  String get magiskNoTracked => '没有已跟踪的 Magisk 模块。';

  @override
  String get magiskRefresh => '刷新已安装模块';

  @override
  String get magiskUnavailableTitle => '无法读取已安装模块';

  @override
  String get magiskUnavailableBody =>
      '只有在已 root 且装有模块管理器的 Android 设备上才能列出已安装的 Magisk/KernelSU/APatch 模块。上方仍会显示已跟踪的 Magisk 包。';

  @override
  String get magiskInstalledEmpty => '没有已安装的 Magisk 模块。';

  @override
  String get magiskAllInstalledTracked => '所有已安装模块都已跟踪。';

  @override
  String get magiskInstalledOnDevice => '已安装';

  @override
  String get magiskEnabled => '已启用';

  @override
  String get magiskDisabled => '已禁用';

  @override
  String get magiskPendingReboot => '等待重启';

  @override
  String get magiskRemoveMarked => '已标记移除';

  @override
  String get magiskNotTracked => '未追踪';

  @override
  String get trackingOptionsTitle => '更新偏好';

  @override
  String get trackingUnavailable => '当前连接无法修改更新偏好。';

  @override
  String get trackingLoadFailed => '无法加载更新偏好';

  @override
  String get trackingNotTracked => '这个应用没有被追踪，因此没有更新偏好。';

  @override
  String trackingSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String get trackingPinTitle => '手动指定当前版本';

  @override
  String get trackingPinBody =>
      '如果 UpgradeAll 无法正确识别这个应用已安装的版本，可以在这里填写你当前安装的版本号，之后会以它为基准查找更新。这不会阻止更新。';

  @override
  String get trackingPinLabel => '当前版本号';

  @override
  String get trackingPinSet => '保存版本号';

  @override
  String get trackingPinClear => '改用自动识别的版本';

  @override
  String get trackingPinInvalid => '请输入不含空格的版本。';

  @override
  String get trackingEntryMissing => '找不到这个应用的追踪记录。';

  @override
  String get trackingBetaTitle => '包含测试版';

  @override
  String get trackingBetaBody => '检查更新时，也把这个应用的测试版算作可更新版本。';

  @override
  String get trackingPrereleaseTitle => '包含预览版';

  @override
  String get trackingPrereleaseBody =>
      '检查更新时，也把这个应用的预览版（抢先发布版）算作可更新版本。测试版和预览版需要分别选择。';

  @override
  String get trackingMaskTitle => '忽略这个应用的更新';

  @override
  String get trackingMaskBody => '不再提示这个应用的更新，随时可以重新打开。';

  @override
  String get trackingMaskInherited => '有一条通用规则忽略了这个应用的更新，请在文本编辑器中修改。';

  @override
  String get trackingTagsLabel => '标签';

  @override
  String get trackingTagsHelp => '多个标签之间用逗号分隔。';

  @override
  String get trackingNoteLabel => '备注';

  @override
  String get trackingSaveTagsNotes => '保存标签和备注';

  @override
  String get trackingOpenInEditor => '在文本编辑器中打开';

  @override
  String trackingAdvancedFile(String path) {
    return '$path 的设置已被手动修改过';
  }

  @override
  String get trackingAdvancedBody => '手动修改过的设置不会显示简单控件，请在文本编辑器中修改。';

  @override
  String get discoverTitle => '发现应用';

  @override
  String get discoverReload => '重新加载';

  @override
  String get discoverSearchHint => '搜索来源中的应用';

  @override
  String get discoverCategoryCoolapk => '酷安';

  @override
  String get discoverTrack => '追踪';

  @override
  String get discoverUntrack => '取消追踪';

  @override
  String get discoverTrackedBadge => '已追踪';

  @override
  String discoverTracked(String name) {
    return '已开始追踪 $name';
  }

  @override
  String discoverUntracked(String name) {
    return '已取消追踪 $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible / $total 个应用';
  }

  @override
  String get discoverNoMatches => '没有匹配的应用';

  @override
  String get discoverEmptyTitle => '来源中还没有应用';

  @override
  String get discoverEmptyBody => '添加并同步官方应用来源后，即可浏览其中的应用。';

  @override
  String get discoverEmptyConfiguredBody => '官方来源已添加，但没有找到应用。请同步后重新加载。';

  @override
  String get discoverUnavailableTitle => '无法浏览来源';

  @override
  String get discoverUnavailableBody => '当前连接无法列出来源中的应用。';

  @override
  String get discoverLoadFailed => '无法加载来源应用';

  @override
  String get discoverOfficialTitle => '官方应用来源';

  @override
  String get discoverOfficialBody =>
      '添加 UpgradeAll 官方应用来源（DUpdateSystem/UpgradeAll-rules）并同步。';

  @override
  String get discoverOfficialConfigured => '已添加';

  @override
  String get discoverOfficialAdd => '添加并同步';

  @override
  String get discoverOfficialSync => '同步';

  @override
  String discoverOfficialAdded(String alias) {
    return '已添加并同步 $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return '已同步 $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return '同步 $alias 失败：$error';
  }

  @override
  String get discoverRepoSynced => '已同步';

  @override
  String get discoverRepoNotSynced => '未同步';

  @override
  String discoverRepoBranch(String branch) {
    return '分支 $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return '这个来源当前在 $actual 上，但设置为跟随 $expected。同步即可切换。';
  }

  @override
  String discoverRepoPackageCount(int count) {
    return '$count 个应用';
  }

  @override
  String discoverInvalidPackages(int count) {
    return '$count 个无效应用';
  }

  @override
  String get authorizePermission => '授权';

  @override
  String get permissionNameNetwork => '网络访问权限';

  @override
  String permissionNameNetworkHost(String host) {
    return '访问 $host 的网络权限';
  }

  @override
  String permissionNameSource(String source) {
    return '使用源 $source 的权限';
  }

  @override
  String permissionNameBridge(String bridge) {
    return '使用 $bridge 桥接的权限';
  }

  @override
  String permissionNameOther(String id) {
    return '权限 $id';
  }

  @override
  String get permissionRequiredNetwork => '需要授予网络访问权限';

  @override
  String permissionRequiredNamed(String names) {
    return '需要授予权限：$names';
  }

  @override
  String get permissionRequiredGeneric => '需要授予权限';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary，点击“授权”';
  }

  @override
  String get permissionRequiredDetailBody => '授予缺少的权限之前无法检查该软件包。确认之后才会授予。';

  @override
  String get authorizeAttention => '授权';

  @override
  String get summaryNeedsIntervention => '需要干预';

  @override
  String summaryNeedsAttentionBody(int count) {
    return '$count 个软件包需要处理';
  }

  @override
  String get autogenPasteUrlQuickFill => '粘贴 URL 快速填写';

  @override
  String get autogenSupportedSources => '添加方式';

  @override
  String get autogenGithubSource => 'GitHub 项目';

  @override
  String get autogenGitlabSource => 'GitLab 项目';

  @override
  String get autogenCodebergSource => 'Codeberg 项目';

  @override
  String get autogenGiteaSource => 'Gitea / Forgejo 项目';

  @override
  String get autogenGitSource => '任意 Git 仓库（Tag / .zip）';

  @override
  String get autogenGitSourceBody => '追踪远端 Git Tag 并打包下载 .zip 源码压缩包';

  @override
  String get autogenGiteaHost => 'Gitea / Forgejo 主机域名';

  @override
  String get autogenGitRemoteUrl => 'Git 仓库地址';

  @override
  String get autogenGitRemoteUrlHelp =>
      '支持 https://、http://、git://、ssh:// 与 git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional => '用于 SSH 密钥绑定的源 ID（可选）';

  @override
  String get autogenGitIsolatedSshKeys => '仅使用绑定到此源的隔离 SSH 密钥';

  @override
  String autogenForgeSourceBody(String forge) {
    return '追踪在 $forge 发布的 Android 应用';
  }

  @override
  String get autogenInstalledSourceTitle => '本机已安装的应用';

  @override
  String get autogenInstalledSourceBody =>
      '查找 UpgradeAll 可以持续更新的已安装应用，包括来自 F-Droid 的应用';

  @override
  String get autogenUrlLabel => '项目 URL';

  @override
  String get autogenUrlNotMatched => '该 URL 无法匹配 GitHub 或 GitLab 项目';

  @override
  String autogenForgeFormDescription(String forge) {
    return '填写 $forge 项目及其应用的 Android 包名。';
  }

  @override
  String get autogenPickInstalledApp => '选择已安装的应用';

  @override
  String get autogenSearchInstalledApps => '按应用名或包名搜索';

  @override
  String get autogenIncludeSystemApps => '包含系统应用';

  @override
  String get autogenNoInstalledApps => '没有可用的已安装应用，可手动输入包名。';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge 所有者';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge 仓库';
  }

  @override
  String get autogenCheckRepository => '检查';

  @override
  String get autogenRepoChecking => '正在检查…';

  @override
  String get autogenRepoExists => '仓库存在';

  @override
  String get autogenRepoNotFound => '仓库不存在';

  @override
  String get autogenRepoCheckNeedsInput => '请先填写所有者和仓库';

  @override
  String get autogenRepoCheckFailed => '无法检查仓库';

  @override
  String get autogenGitlabHost => 'GitLab 主机（可选，自建实例填写）';

  @override
  String get autogenDisplayNameOptional => '显示名称（可选）';

  @override
  String get autogenPreview => '预览';

  @override
  String get autogenInputIncomplete => '请填写所有者、仓库和 Android 包名。';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '可添加 $candidates 个应用',
      zero: '没有可添加的新应用',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped 个未添加',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading => '正在加载后台检查设置…';

  @override
  String get backgroundAndroidOnly => '定期后台检查和通知仅在 Android 上可用。';

  @override
  String get backgroundInterval => '检查频率';

  @override
  String backgroundEveryHours(int hours) {
    return '每 $hours 小时';
  }

  @override
  String get backgroundWifiOnly => '仅在 Wi-Fi 下检查';

  @override
  String get backgroundWifiOnlyBody => '只在不计流量的网络（如 Wi-Fi）下进行后台检查。';

  @override
  String get backgroundChargingOnly => '仅在充电时检查';

  @override
  String get backgroundNotify => '发现更新时通知我';

  @override
  String get backgroundNotifyBody => '后台检查发现更新时显示通知。';

  @override
  String get backgroundNotifications => '通知';

  @override
  String get backgroundNotificationsAllowed => '已允许';

  @override
  String get backgroundNotificationsBlocked => '已禁止';

  @override
  String get backgroundNotificationsAllowedBody => 'UpgradeAll 可以显示更新和下载通知。';

  @override
  String get backgroundNotificationsBlockedBody => '通知已被禁止。后台检查仍会运行，但不会显示通知。';

  @override
  String get backgroundAllow => '允许';

  @override
  String get backgroundWaiting => '等待中…';

  @override
  String get backgroundRunNow => '立即检查';

  @override
  String get backgroundRunNowBody => '在后台执行一次更新检查。';

  @override
  String get backgroundRunScheduled => '已安排后台检查，结果会通过通知显示。';

  @override
  String get backgroundRunUnavailable => '当前平台不支持后台检查。';

  @override
  String backgroundLastCheck(int updates, int checked) {
    return '上次检查：$checked 个应用中有 $updates 个可更新';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return '上次检查失败：$error';
  }

  @override
  String get installMethodTitle => '应用安装方式';

  @override
  String get installMethodSystem => '系统安装器';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root 权限';

  @override
  String get installMethodSystemBody => '每次安装时 Android 都会请你确认。';

  @override
  String get installMethodShizukuBody => '借助 Shizuku 应用免确认安装，无需 Root。';

  @override
  String get installMethodRootBody => '使用 Root 权限静默安装。';

  @override
  String get installShizukuNotReady => '已选择 Shizuku 安装，但 Shizuku 尚未就绪。';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return '已选择 Shizuku 安装，但 Shizuku 尚未就绪：$detail';
  }

  @override
  String get installRootNotReady =>
      '已选择 Root 安装，但当前无法获得 Root 权限。在授予 Root 权限之前，安装会失败。';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Root 权限';

  @override
  String get installShizukuUnavailable => '当前平台无法查看 Shizuku 状态。';

  @override
  String get installGrant => '授权';

  @override
  String get statusReady => '已就绪';

  @override
  String get statusPermissionRequired => '需要授权';

  @override
  String get statusPermissionDenied => '授权被拒绝';

  @override
  String get statusNotRunning => '未运行';

  @override
  String get statusAvailableLabel => '可用';

  @override
  String get statusUnavailableLabel => '不可用';

  @override
  String get shizukuReady => 'Shizuku 已就绪。';

  @override
  String get shizukuReadyRoot => 'Shizuku 已就绪（以 Root 运行）。';

  @override
  String get shizukuPermissionDenied =>
      'Shizuku 授权被拒绝，请在 Shizuku 应用中允许 UpgradeAll。';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku 正在运行，请授予 UpgradeAll 权限以使用 Shizuku 安装。';

  @override
  String get shizukuNotRunning => 'Shizuku 已安装但未运行，请启动 Shizuku 后重试。';

  @override
  String get shizukuNotInstalled => '尚未安装 Shizuku。';

  @override
  String get installAutoDelete => '安装后删除下载的文件';

  @override
  String get installAutoDeleteBody =>
      '只会删除 UpgradeAll 保存在自身下载缓存中的安装文件，并且只在安装成功后删除。';

  @override
  String get deviceEdit => '编辑设备';

  @override
  String get deviceEditAction => '编辑';

  @override
  String get deviceViewPackages => '查看应用';

  @override
  String get deviceAddressHelp =>
      '可填写 host:port、tcp://host:port 或 http(s)://host:port';

  @override
  String get deviceTokenLabel => '访问密码（可选）';

  @override
  String get deviceTokenHelp => '仅当对方设备要求密码时才需要填写。会安全地保存在本机。';

  @override
  String get deviceTestConnection => '测试连接';

  @override
  String get deviceInvalidAddress => '请输入有效的设备地址，例如 tcp://192.168.1.20:7420。';

  @override
  String get deviceNameRequired => '请输入设备名称。';

  @override
  String deviceConnectedCount(int count) {
    return '已连接：$count 个已追踪的应用。';
  }

  @override
  String get discoverBrowse => '浏览来源应用';

  @override
  String get discoverBrowseBody => '在已添加的应用来源中查找应用并追踪它们。';

  @override
  String get setupPermissionsGranted => '权限已授予';

  @override
  String setupPermissionsPending(int count) {
    return '$count 项权限待授予';
  }

  @override
  String deviceConnectedCountShort(int count) {
    return '已连接 · $count 个已追踪的应用';
  }

  @override
  String deviceUnreachable(String reason) {
    return '无法连接：$reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return '无法连接 · $reason';
  }

  @override
  String get deviceUnknownError => '未知错误';

  @override
  String get deviceInvalidEndpointStatus => '设备地址无效。';

  @override
  String get deviceNotTested => '尚未测试。';

  @override
  String get deviceNoPackages => '这台设备上没有已追踪的应用。';

  @override
  String get close => '关闭';

  @override
  String get save => '保存';

  @override
  String get backupLocalSection => '备份到文件';

  @override
  String get backupLocalBody =>
      '保存你的设置、来源、自定义脚本和已追踪的应用。密码、登录密钥等敏感信息保存在本机的安全存储中，为了安全不会包含在备份里。';

  @override
  String get backupExport => '导出备份';

  @override
  String get backupRestoreFile => '从文件恢复';

  @override
  String get backupNeedsService => '未连接到 UpgradeAll 服务，无法备份。';

  @override
  String get restoreNeedsService => '未连接到 UpgradeAll 服务，无法恢复。';

  @override
  String get backupNothingToSave => '目前还没有可以备份的内容。';

  @override
  String backupReadFailed(String error) {
    return '无法读取你的设置：$error';
  }

  @override
  String get backupExportCancelled => '已取消导出。';

  @override
  String get backupExportFailed => '导出失败。';

  @override
  String backupTextTitle(int count) {
    return '备份（$count 个文件）';
  }

  @override
  String get backupTextNote => '只有 Android 上可以选择保存文件。请复制这段备份内容并妥善保存。';

  @override
  String get backupPasteTitle => '粘贴备份';

  @override
  String get backupPasteHint => '粘贴 UpgradeAll 备份文件的内容';

  @override
  String get continueAction => '继续';

  @override
  String get restoreCancelled => '已取消恢复。';

  @override
  String get restoreOpenFailed => '无法打开备份文件。';

  @override
  String get restoreConfirmTitle => '恢复备份？';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    return '$source包含 $count 个文件$created。\n\n恢复会替换本机上对应的设置，备份中没有的设置会保留。';
  }

  @override
  String restoreCreatedAt(String date) {
    return '（创建于 $date）';
  }

  @override
  String get restoreAction => '恢复';

  @override
  String get restoreSourceFile => '该备份';

  @override
  String restoreSourceWebdav(String name) {
    return 'WebDAV 备份 $name';
  }

  @override
  String restoreDone(int count) {
    return '已恢复 $count 个文件。';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    return '已恢复 $restored 个文件，$failed 个失败：$details';
  }

  @override
  String get backupInvalidEmpty => '文件是空的。';

  @override
  String get backupInvalidTooLarge => '备份文件太大。';

  @override
  String get backupInvalidJson => '这不是有效的 UpgradeAll 备份（文件已损坏或不是备份文件）。';

  @override
  String get backupInvalidFormat => '这不是有效的 UpgradeAll 备份。';

  @override
  String get backupInvalidNotBackup => '这个文件不是 UpgradeAll 备份。';

  @override
  String backupInvalidVersion(String version) {
    return '这个备份由更新版本的 UpgradeAll 创建（版本 $version），请更新 UpgradeAll 后重试。';
  }

  @override
  String get backupInvalidNoFiles => '备份中没有文件列表。';

  @override
  String get backupInvalidBadEntry => '备份中有损坏的内容。';

  @override
  String get backupInvalidEntryFields => '备份中有缺少路径或内容的部分。';

  @override
  String backupInvalidPath(String path) {
    return '备份中包含不属于 UpgradeAll 设置的文件：$path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return '备份中 $path 出现了两次。';
  }

  @override
  String get backupInvalidEmptyFiles => '备份中没有任何文件。';

  @override
  String get webdavSection => 'WebDAV（网盘存储）';

  @override
  String get webdavUnavailable => 'WebDAV 备份仅在 Android 应用中可用。';

  @override
  String get webdavUrl => '服务器地址';

  @override
  String get webdavPath => '服务器上的文件夹（可选）';

  @override
  String get webdavFilename => '备份文件名';

  @override
  String get webdavUsername => '用户名（可选）';

  @override
  String get webdavPassword => '密码（可选）';

  @override
  String get webdavPasswordStored => '密码已安全保存在本机，留空则保持不变。';

  @override
  String get webdavPasswordNotStored => '会安全地保存在本机。';

  @override
  String get webdavRemovePassword => '删除已保存的密码';

  @override
  String get webdavUpload => '备份到 WebDAV';

  @override
  String get webdavRestore => '从 WebDAV 恢复';

  @override
  String get webdavList => '查看备份列表';

  @override
  String get webdavSaved => 'WebDAV 设置已保存。';

  @override
  String get webdavPasswordRemoved => '已删除保存的 WebDAV 密码。';

  @override
  String get webdavConnected => '已连接到 WebDAV 服务器。';

  @override
  String get webdavConnectFailed => '无法连接到 WebDAV 服务器。';

  @override
  String webdavUploaded(int count) {
    return '备份已上传（$count 个文件）。';
  }

  @override
  String get webdavUploadFailed => '上传到 WebDAV 失败。';

  @override
  String get webdavDownloadFailed => '无法从 WebDAV 下载备份。';

  @override
  String get webdavListFailed => '无法获取 WebDAV 备份列表。';

  @override
  String get webdavNoBackups => 'WebDAV 文件夹中没有找到备份。';

  @override
  String webdavFoundBackups(int count) {
    return '找到 $count 个备份，点按其中一个即可恢复。';
  }

  @override
  String get configFileMakeConf => '通用更新设置';

  @override
  String get configFileMakeConfBody => '更新通道、附加选项、镜像和代理';

  @override
  String get configFileMakeGlobals => '默认设置';

  @override
  String get configFileMakeGlobalsBody => '未修改设置时使用的内置默认值';

  @override
  String get configFileMakeDefaults => '默认设置';

  @override
  String get configFileMakeDefaultsBody => '由所选默认方案提供的设置';

  @override
  String get configFileEnv => '环境设置';

  @override
  String get configFileEnvBody => '传递给下载和脚本的额外设置';

  @override
  String get configFileBashrc => '安装脚本';

  @override
  String get configFileBashrcBody => '在准备或安装应用期间运行的脚本';

  @override
  String get configFileEnvHook => '单个应用的环境脚本';

  @override
  String get configFileEnvHookBody => '为特定应用修改设置的脚本';

  @override
  String get configFilePostsync => '同步后来源脚本';

  @override
  String get configFilePostsyncBody => '在来源同步完成后运行的脚本';

  @override
  String get configFileRepoPostsync => '单个来源的同步后脚本';

  @override
  String get configFileRepoPostsyncBody => '某个来源在同步完成后运行的脚本';

  @override
  String get configFilePatch => '补丁';

  @override
  String get configFilePatchBody => '安装前应用到应用上的自定义修改';

  @override
  String get configFilePackageMask => '忽略更新的应用';

  @override
  String get configFilePackageMaskBody => '检查更新时会跳过的应用和版本';

  @override
  String get configFilePackageUnmask => '取消忽略的应用';

  @override
  String get configFilePackageUnmaskBody => '即使被通用规则忽略，也要重新接收更新的应用';

  @override
  String get configFileAcceptKeywords => '单个应用的更新通道';

  @override
  String get configFileAcceptKeywordsBody => '每个应用接受哪些发布通道，例如测试版';

  @override
  String get configFilePackageUse => '单个应用的选项';

  @override
  String get configFilePackageUseBody => '只对特定应用生效的选项';

  @override
  String get configFilePackageEnv => '单个应用的设置';

  @override
  String get configFilePackageEnvBody => '只对特定应用使用的设置文件';

  @override
  String get configFilePackageLicense => '单个应用的许可证';

  @override
  String get configFilePackageLicenseBody => '特定应用接受哪些许可证';

  @override
  String get configFileMirrors => '下载镜像';

  @override
  String get configFileMirrorsBody => '备用下载服务器';

  @override
  String get configFileWorldBody => 'UpgradeAll 负责保持更新的应用';

  @override
  String get configFileWorldSetsBody => '已追踪应用的分组';

  @override
  String configFileSet(String name) {
    return '应用分组：$name';
  }

  @override
  String get configFileSetBody => '这个分组中的应用';

  @override
  String get configFileReposConf => '应用来源';

  @override
  String get configFileReposConfBody => '应用列表的下载来源';

  @override
  String get configFilePermissions => '来源权限';

  @override
  String get configFilePermissionsBody => '你已允许来源和脚本使用的权限';

  @override
  String get configFileOther => '其他设置文件';

  @override
  String get configKeywordStable => '正式版';

  @override
  String get configKeywordBeta => '测试版';

  @override
  String get configKeywordPrerelease => '预览版';

  @override
  String get configKeywordAll => '所有通道';

  @override
  String get configFeatureUserpriv => '以受限权限运行构建';

  @override
  String get configFeatureTest => '构建时运行应用测试';

  @override
  String get configFeatureUnknownWarn => '遇到未知选项时提醒';

  @override
  String get hookPhasePkgPretend => '安装前检查时';

  @override
  String get hookPhasePkgSetup => '准备安装前';

  @override
  String get hookPhasePkgNofetch => '缺少下载文件时';

  @override
  String get hookPhaseSrcUnpack => '解压时';

  @override
  String get hookPhaseSrcPrepare => '准备文件时';

  @override
  String get hookPhaseSrcInstall => '安装文件时';

  @override
  String get hookPhasePkgPreinst => '即将安装前';

  @override
  String get hookPhasePkgPostinst => '安装完成后';

  @override
  String get hookPhasePostsync => '同步来源后';

  @override
  String get hookPhaseRepoPostsync => '同步某个来源后';

  @override
  String hookErrors(int count) {
    return '$count 个错误';
  }

  @override
  String get diagSeverityError => '错误';

  @override
  String get diagSeverityWarning => '警告';

  @override
  String get diagSeverityInfo => '提示';

  @override
  String diagPosition(int line, int column) {
    return '第 $line 行，第 $column 列';
  }

  @override
  String get configMessageUnknown => 'UpgradeAll 报告这个文件存在问题。';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription => '接受哪些发布通道，例如正式版、测试版或预览版。';

  @override
  String get cfgMsgConfigAcceptLicenseDescription => '接受哪些许可证。';

  @override
  String get cfgMsgConfigDistdirDescription => '存放下载文件的文件夹。';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription => '安装时使用的默认选项。';

  @override
  String get cfgMsgConfigFeaturesDescription => '改变安装和构建方式的附加选项。';

  @override
  String get cfgMsgConfigFeaturesTestDescription => '构建时运行应用测试。';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      '遇到无法识别的选项时发出提醒。';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription => '为了安全，以受限权限运行构建。';

  @override
  String get cfgMsgConfigGentooMirrorsDescription => '用于下载的备用服务器。';

  @override
  String get cfgMsgConfigMakeoptsDescription => '可以同时进行的任务数量。';

  @override
  String get cfgMsgConfigNotesDescription => '附加在已追踪应用上的个人备注。';

  @override
  String get cfgMsgConfigPortageLogdirDescription => '存放构建日志的文件夹。';

  @override
  String get cfgMsgConfigPortageTmpdirDescription => '构建时存放临时文件的文件夹。';

  @override
  String get cfgMsgConfigReposConfPriorityDescription => '来源内容重复时，优先级高的来源优先。';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      '仅在来源确实有变化时才运行同步后脚本。';

  @override
  String get cfgMsgConfigTagsDescription => '给已追踪应用添加的标签。';

  @override
  String get cfgMsgConfigUseDescription => '要开启或关闭的可选功能。';

  @override
  String get cfgMsgConfigUseOrderDescription => '功能设置的生效顺序。';

  @override
  String get cfgMsgHookApiEapplyUserDescription => '把你的补丁应用到应用上。';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription => '供脚本使用的内置辅助函数。';

  @override
  String get cfgMsgHookCtxAbortDescription => '中止当前操作。';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription => '从网址下载内容。';

  @override
  String get cfgMsgHookCtxLogDescription => '向活动日志写入一条消息。';

  @override
  String get cfgMsgHookCtxWorkDirDescription => '脚本当前工作的文件夹。';

  @override
  String get cfgMsgHookDisabledMarkerDescription => '表示某个脚本步骤已关闭。';

  @override
  String get cfgMsgWorldPinVersionDescription => '你手动填写的、用于比对更新的版本号。';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      '下载失败后自动重试的次数。';

  @override
  String get cfgMsgConfigDownloadResumeDescription => '下载中断后继续下载，而不是重新开始。';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription => '下载失败后等待多久再重试。';

  @override
  String get cfgMsgConfigFetchcommandDescription => '用于下载文件的自定义命令。';

  @override
  String get cfgMsgConfigResumecommandDescription => '用于继续中断下载的自定义命令。';

  @override
  String get cfgMsgConfigHttpProxyDescription => 'HTTP 下载使用的代理服务器。';

  @override
  String get cfgMsgConfigHttpsProxyDescription => 'HTTPS 下载使用的代理服务器。';

  @override
  String get cfgMsgConfigMirrorsDescription => '备用下载服务器。';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription => '特定应用接受的发布通道。';

  @override
  String get cfgMsgConfigPackageEnvDescription => '特定应用使用的设置。';

  @override
  String get cfgMsgConfigPackageLicenseDescription => '特定应用接受的许可证。';

  @override
  String get cfgMsgConfigPackageMaskDescription => '检查更新时忽略的应用和版本。';

  @override
  String get cfgMsgConfigPackageUnmaskDescription => '重新接收更新的应用。';

  @override
  String get cfgMsgConfigPackageUseDescription => '特定应用的选项。';

  @override
  String get cfgMsgConfigPermissionsDescription => '允许来源和脚本使用的权限。';

  @override
  String get cfgMsgConfigReposConfDescription => 'UpgradeAll 下载应用列表的来源。';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      '这个来源使用了只能以文本方式编辑的额外设置。';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => '一个是/否设置。';

  @override
  String get cfgMsgConfigSetsDescription => '已追踪应用的命名分组。';

  @override
  String get cfgMsgConfigWorldDescription => 'UpgradeAll 负责保持更新的应用。';

  @override
  String get cfgMsgConfigWorldSetsDescription => '已追踪应用的分组。';

  @override
  String get cfgMsgConfigAdvanced => '这个文件已被手动修改过。';

  @override
  String get cfgMsgConfigAdvancedMember => '这个文件夹中有文件被手动修改过。';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook => '脚本始终以文本方式编辑。';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch => '补丁始终以文本方式编辑。';

  @override
  String get cfgMsgConfigConflict => '这个文件已在别处被修改，请先重新加载再保存。';

  @override
  String get cfgMsgConfigFeatureUnknown => '无法识别这个选项。';

  @override
  String get cfgMsgConfigFeatureUserprivForced => '以受限权限运行构建始终开启。';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked => '以受限权限运行构建始终开启。';

  @override
  String get cfgMsgConfigFormatVerificationFailed => '无法安全地整理文件格式，因此没有修改文件。';

  @override
  String get cfgMsgConfigInvalid => '这个设置无效。';

  @override
  String get cfgMsgConfigInvalidMakeopts => '请输入并行任务数量，例如 4。';

  @override
  String get cfgMsgConfigInvalidParams => '请求无效。';

  @override
  String get cfgMsgConfigInvalidPath => '这个文件位置无效。';

  @override
  String get cfgMsgConfigInvalidValueType => '这个值的类型不正确。';

  @override
  String get cfgMsgConfigIoError => '无法读取或写入文件。';

  @override
  String get cfgMsgConfigLuaDisabled => '脚本设置已关闭。';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate => '超过滑块上限的值会原样保留。';

  @override
  String get cfgMsgConfigMissingPackageEnv => '某个应用使用的设置文件不存在。';

  @override
  String get cfgMsgConfigPackageEnvUnreadable => '无法读取某个应用使用的设置文件。';

  @override
  String get cfgMsgConfigParseError => '文件中有无法理解的内容。';

  @override
  String get cfgMsgConfigReadonlyFile => '这个文件不能修改。';

  @override
  String get cfgMsgConfigReadonlyVariable => '这个设置不能修改。';

  @override
  String get cfgMsgConfigSymlinkRejected => '这里不允许使用指向其他文件的链接。';

  @override
  String get cfgMsgConfigSyntaxError => '文件中有书写错误。';

  @override
  String get cfgMsgConfigTextStateInvalid => '这个列表中有无法识别的内容。';

  @override
  String get cfgMsgConfigUnexpectedAssignment => '这里出现了意外的设置。';

  @override
  String get cfgMsgConfigUnexpectedExpression => '这里出现了意外的内容。';

  @override
  String get cfgMsgConfigUnexpectedFileKind => '这个文件不是预期的类型。';

  @override
  String get cfgMsgConfigUnexpectedSemicolon => '这里出现了多余的分号。';

  @override
  String get cfgMsgConfigUnexpectedStatement => '这里出现了意外的指令。';

  @override
  String get cfgMsgConfigUnexpectedTarget => '这一项指向了意料之外的内容。';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute => '无法识别这个来源设置。';

  @override
  String get cfgMsgConfigUnknownVariable => '无法识别这个设置。';

  @override
  String get cfgMsgConfigUnsupportedPath => '不支持这个文件。';

  @override
  String get diagPermissionNetwork => '这个应用需要联网才能检查更新，请为它的来源授予联网权限。';

  @override
  String get diagPermissionGeneric => '这个应用需要一项尚未授予的权限。';

  @override
  String get diagSourceNotFound => '更新来源中找不到这个应用。';

  @override
  String get diagSourceHttpError => '无法访问更新来源，或来源返回了错误。';

  @override
  String get diagGeneric => 'UpgradeAll 在检查这个应用时发现了问题。';

  @override
  String get channelStable => '正式版';

  @override
  String get channelBeta => '测试版';

  @override
  String get channelPrerelease => '预览版';

  @override
  String get severityCritical => '严重';

  @override
  String get severityHigh => '高';

  @override
  String get severityMedium => '中';

  @override
  String get severityLow => '低';

  @override
  String get logLevelTrace => '跟踪';

  @override
  String get logLevelDebug => '调试';

  @override
  String get logLevelInfo => '信息';

  @override
  String get logLevelWarn => '警告';

  @override
  String get logLevelError => '错误';

  @override
  String get autogenTitle => '自动添加应用';

  @override
  String get autogenPreviewInstalled => '查找本机应用';

  @override
  String get autogenRefreshFdroid => '刷新 F-Droid 目录';

  @override
  String get autogenPreviewFdroid => '与 F-Droid 匹配';

  @override
  String get autogenBridgeUnavailable => '当前连接无法自动生成应用。';

  @override
  String get autogenWorking => '处理中…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'F-Droid 应用列表（$source）：$apps 个应用，$releases 个版本';
  }

  @override
  String autogenCacheKey(String key) {
    return '已保存的目录：$key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return '检查了 $seen 个应用，保留 $returned 个，跳过 $system 个系统应用和 UpgradeAll 自身（$self 个）';
  }

  @override
  String get autogenCandidates => '可以添加';

  @override
  String get autogenSkipped => '已跳过';

  @override
  String get autogenDiagnostics => '问题';

  @override
  String get autogenGithubSection => '从 GitHub 仓库添加';

  @override
  String get autogenGithubOwner => 'GitHub 所有者';

  @override
  String get autogenGithubRepo => 'GitHub 仓库';

  @override
  String get autogenAndroidPackage => 'Android 包名';

  @override
  String get autogenDisplayName => '显示名称（可选）';

  @override
  String get autogenPreviewGithub => '预览 GitHub 应用';

  @override
  String get autogenGithubIncomplete => '请填写所有者、来源和 Android 包名。';

  @override
  String get autogenFailed => '无法生成应用。';

  @override
  String get autogenConfirmTitle => '添加这些应用？';

  @override
  String autogenTargetRepo(String repo) {
    return '保存到：$repo';
  }

  @override
  String get apply => '添加';

  @override
  String get setupInstalledTitle => '设置已安装的应用';

  @override
  String setupPreviewUnavailable(String error) {
    return '无法加载已安装应用列表：$error';
  }

  @override
  String setupApplyFailed(String error) {
    return '无法保存你的选择：$error';
  }

  @override
  String get setupInstalledFallback => '本机已安装';

  @override
  String get setupTrackSelected => '追踪所选应用';

  @override
  String get setupApplying => '正在保存…';

  @override
  String get migrationTitle => '从旧版导入';

  @override
  String get migrationFailed => '从旧版导入失败';

  @override
  String get migrationPreparing => '正在准备旧版应用数据库';

  @override
  String get migrationNoDatabase => '没有找到旧版数据';

  @override
  String get migrationAlreadyDone => '旧版数据已经导入过了';

  @override
  String migrationImported(int count) {
    return '已从旧版导入 $count 条记录';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '导入后共有 $count 个已追踪的应用';
  }

  @override
  String migrationMissingDefinition(String id) {
    return '找不到 $id 的应用信息';
  }

  @override
  String get migrationStart => '开始导入';

  @override
  String get migrationRunning => '正在导入…';

  @override
  String get migrationBridgeUnavailable => '当前连接无法从旧版导入。';

  @override
  String get migrationReady => '导入你在 UpgradeAll 0.x 中追踪的应用。';

  @override
  String get migrationReports => '导入结果';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • 已导入 $count 条';
  }

  @override
  String migrationWarning(String message) {
    return '提示：$message';
  }

  @override
  String get taskInstallAndroidOnly => '只能在 Android 应用中安装。';

  @override
  String get taskInstalling => '正在安装…';

  @override
  String get taskChooseSaveLocation => '选择保存位置…';

  @override
  String get taskOpening => '正在打开…';

  @override
  String get taskMoreInstallOptions => '更多安装选项';

  @override
  String get taskSaveTo => '保存到…';

  @override
  String get taskOpenWith => '用其他应用打开';

  @override
  String get taskWorking => '处理中…';

  @override
  String get taskInstall => '安装';

  @override
  String get taskSaved => '已保存到所选位置。';

  @override
  String get taskModuleInstalled => '模块已安装，重启设备后生效。';

  @override
  String get taskInstalled => '安装成功。';

  @override
  String get taskOpened => '已用其他应用打开。';

  @override
  String get taskSaveCancelled => '已取消保存。';

  @override
  String get taskInstallCancelled => '已取消安装。';

  @override
  String get taskSaveFailed => '保存失败';

  @override
  String get taskOpenFailed => '打开失败';

  @override
  String get taskInstallFailed => '安装失败';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix：$detail';
  }

  @override
  String get show => '显示';

  @override
  String get hide => '隐藏';

  @override
  String get serverUnreachable => '无法连接服务器，请检查网络连接后重试。';

  @override
  String get errorDetailHidden => '请稍后重试。';

  @override
  String get autogenSkipDuplicate => '这个应用在列表中重复出现了。';

  @override
  String get discoverInvalidReason => '无法读取这个应用的信息。';

  @override
  String get setupCapCheckUpdates => '检查更新';

  @override
  String get setupCapDownload => '下载';

  @override
  String get setupCapDownloadFree => '下载免费应用';

  @override
  String get setupCapDownloadPaid => '下载付费应用';

  @override
  String get setupCapVersionHistory => '查看历史版本';

  @override
  String get setupCapHigherRateLimit => '访问次数限制更宽松';

  @override
  String get setupCapPrivateProjects => '访问私有项目';

  @override
  String get setupCapInstalledVersion => '读取已安装的版本';

  @override
  String get setupCapInstallModule => '安装模块';

  @override
  String get setupModeAnonymous => '不登录';

  @override
  String get setupModeAccount => '已用账号登录';

  @override
  String get setupModeToken => '访问密钥';

  @override
  String get setupModeCookie => '浏览器登录信息';

  @override
  String get setupModeWebLogin => '网页登录';

  @override
  String get setupModeDispenser => '共享登录服务';

  @override
  String get setupModeRoot => '使用 root 权限';

  @override
  String get setupModeFallback => '备用登录方式';

  @override
  String get setupPrefDispenserUrl => '共享登录服务地址';

  @override
  String get autogenSourceCache => '已保存的副本';

  @override
  String get autogenSourceRefreshed => '刚刚更新';

  @override
  String get autogenSourceStale => '较早保存的副本';

  @override
  String get diagNotCheckedYet => '尚未检查更新';

  @override
  String get summaryNoTrackedApps => '还没有跟踪任何应用';

  @override
  String get diagnosticDetails => '详细信息';

  @override
  String get diagnosticCopyDetails => '复制详细信息';

  @override
  String get backupTitle => '备份与恢复';

  @override
  String get backupEntryBody => '把设置和已追踪的应用保存到文件或 WebDAV 服务器，或从备份中恢复';

  @override
  String get permissionsTitle => '权限管理';

  @override
  String permissionsSummaryPending(int count) {
    return '$count 项待授权';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return '已授权 $count 项';
  }

  @override
  String get permissionsSummaryNone => '没有需要授权的项目';

  @override
  String get permissionsIntro => '来源和应用脚本在联网或运行前会先征求你的同意，只允许你信任的项目。';

  @override
  String get permissionsScriptsSection => '应用脚本';

  @override
  String get permissionsSourcesSection => '来源';

  @override
  String get permissionAllowNetworkBody => '允许应用内的更新脚本访问互联网。未允许时，这些应用无法检查新版本。';

  @override
  String permissionConnectHost(String host) {
    return '连接 $host';
  }

  @override
  String permissionUseSource(String name) {
    return '使用 $name 来源';
  }

  @override
  String permissionInstallPackage(String package) {
    return '安装 $package';
  }

  @override
  String get permissionHookPostsync => '同步后运行脚本';

  @override
  String get permissionHookRepoPostsync => '同步后运行仓库脚本';

  @override
  String permissionBridge(String name) {
    return '使用 $name 连接';
  }

  @override
  String get permissionGrantAction => '允许';

  @override
  String get permissionsEmpty => '目前没有请求任何权限。';

  @override
  String devicesCount(int count) {
    return '$count 台设备';
  }

  @override
  String get settingsBackgroundNotifications => '后台检查与通知';

  @override
  String get settingsInstallation => '安装方式';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · 每 $hours 小时';
  }

  @override
  String get backgroundSummaryOn => '已开启';

  @override
  String get backgroundSummaryOff => '已关闭';

  @override
  String get backgroundSummaryAndroidOnly => '仅 Android 可用';

  @override
  String get installerSystemName => '系统安装器';

  @override
  String get installerShizukuName => 'Shizuku 安装器';

  @override
  String get installerRootName => 'Root 权限安装';

  @override
  String get permissionBannerGranted => '已允许联网';

  @override
  String get permissionBannerManage => '点按以管理权限';

  @override
  String get errorGeneric => '出了点问题，请重试。';

  @override
  String errorRepositoryNotSynced(String repo) {
    return '仓库 $repo 还没有同步。请先在“发现应用”中同步，然后再试。';
  }

  @override
  String get errorRepositoryNotSyncedUnknown => '有仓库还没有同步。请先在“发现应用”中同步，然后再试。';

  @override
  String get errorRepoSyncGitUnavailable => '无法下载仓库，因为此设备上没有可用的 Git。';

  @override
  String get errorNetworkFailed => '无法连接网络。请检查网络后重试。';

  @override
  String get errorGithubRateLimited =>
      '已触发 GitHub 访问频率限制。请在“来源”中配置 GitHub 令牌或稍后再试。';

  @override
  String get errorSourceAuthRequired => '更新来源需要身份验证，请在“来源”中检查账号或令牌配置。';

  @override
  String get errorInvalidProxy => '配置的 HTTP 代理地址无效，请检查代理设置。';

  @override
  String get errorTlsFailed => '安全连接（TLS/证书）失败，请检查网络、系统时间或 TLS 证书设置。';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return '同步 $alias 失败。$error';
  }

  @override
  String get discoverSyncFailedUnknown => '同步没有完成，因此没有下载到应用。请重试。';

  @override
  String get autogenApply => '添加列出的全部应用';

  @override
  String autogenApplied(int count) {
    return '已添加 $count 个应用';
  }

  @override
  String get autogenPackagesToWrite => '将添加的应用：';

  @override
  String get autogenApplyAction => '添加';

  @override
  String autogenSkipCovered(String repo) {
    return '$repo 已提供此应用，可以直接追踪它。';
  }

  @override
  String get autogenSkipCoveredUnknown => '其他来源已提供此应用，可以直接追踪它。';

  @override
  String get autogenSkipOther => '已跳过';

  @override
  String get autogenOpenExisting => '打开';

  @override
  String get autogenTrackFailed => '无法追踪此应用，请重试。';

  @override
  String get fdroidRefreshNeedsPermission =>
      '刷新 F-Droid 目录需要允许使用 F-Droid 并连接 f-droid.org。';

  @override
  String get autogenCandidatesTitle => '可添加的应用';

  @override
  String get webSignInTitle => '登录 UpgradeAll';

  @override
  String get webSignInBody => '请输入此服务器上设置的访问令牌。';

  @override
  String get webSignInTokenLabel => '访问令牌';

  @override
  String get webSignInTokenHint => '粘贴服务器令牌';

  @override
  String get webSignInTokenRequired => '请输入服务器访问令牌。';

  @override
  String get webSignInAction => '登录';

  @override
  String get webSignOutAction => '退出登录';

  @override
  String get statusUnknown => '未知';

  @override
  String get statusUnknownLine => '已安装版本未知';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return '最新 $latest · 已安装版本未知';
  }

  @override
  String get sectionStatusUnknown => '状态未知';

  @override
  String statusUnknownSummary(int count) {
    return '$count 个软件包状态未知';
  }

  @override
  String get webStaleDataTitle => '正在显示已保存的数据';

  @override
  String webStaleDataBody(String error) {
    return '无法从服务器刷新，点按重试。$error';
  }

  @override
  String get webRetryAction => '重试';

  @override
  String get webSignInUnauthorized => '令牌不正确，请核对服务器上设置的访问令牌。';

  @override
  String get webSignInForbidden => '服务器不允许从当前网络地址访问。';

  @override
  String get backupConfirmTitle => '恢复备份？';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source包含 $count 个文件$created。\n\n恢复会覆盖此设备上对应的设置文件。备份中没有的文件会保留。';
  }

  @override
  String backupConfirmCreated(String date) {
    return '（创建于 $date）';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return '本地或自动生成的软件包文件：$count 个';
  }

  @override
  String get backupConfirmScriptsWarning => '注意：此备份包含可以在 UpgradeAll 中运行的脚本：';

  @override
  String backupConfirmPermissions(int count) {
    return '备份中的权限授予（$count 项）：';
  }

  @override
  String get backupConfirmRestorePermissions => '同时恢复这些权限授予';

  @override
  String get backupCancel => '取消';

  @override
  String get backupRestoreAction => '恢复';

  @override
  String get backupSourceDefault => '备份';

  @override
  String backupWarningsTitle(int count) {
    return '提示（$count 条）：';
  }

  @override
  String backupRestored(int count) {
    return '已恢复 $count 个文件。';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return '已恢复 $count 个文件。已跳过：$skipped。';
  }

  @override
  String backupSaved(int count) {
    return '备份已保存（$count 个文件）。';
  }

  @override
  String backupTooLarge(int limit) {
    return '备份太大，无法保存或恢复（上限 $limit MB）。';
  }

  @override
  String get backupPermissionsNotRestored => '未恢复备份中的权限授予，此设备上现有的权限保持不变。';

  @override
  String get backupFilePermissions => '权限授予';

  @override
  String get backupFileSources => '来源设置';

  @override
  String get backupFileTrackedApps => '已追踪的应用';

  @override
  String backupWarningItem(String file, String message) {
    return '$file：$message';
  }

  @override
  String get backupKeptCredentials => '已保留此设备上现有的登录凭据。';

  @override
  String get backupRemovedCredentials => '备份不包含机密信息，已移除登录凭据。恢复后可能需要重新填写。';

  @override
  String get backupPossibleSecret => '此文件可能包含机密访问令牌。请勿公开此备份，并将令牌移至安全存储。';

  @override
  String get backupPortableSources => '已调整来源的保存位置，以便在其他设备上使用此备份。';

  @override
  String get backupSkippedLink => '未备份此指向其他文件或文件夹的链接。';

  @override
  String get backupSkippedBinary => '此文件不是文本文件，因此未备份。';

  @override
  String get backupWarningUnknown => '此备份的部分内容出现问题，请检查备份和恢复后的设置。';

  @override
  String get backupUnknownDate => '日期未知';

  @override
  String backupDateTime(String date, String time) {
    return '$date $time';
  }

  @override
  String get backupListSeparator => '、';

  @override
  String get backupSentenceSeparator => '';

  @override
  String get taskInstallUnverifiedTitle => '确认安装未校验的 APK';

  @override
  String get taskInstallUnverifiedBody =>
      '此 APK 没有可供验证的校验值，且未能确认通过 HTTPS 下载。仅在信任该来源时继续安装。';

  @override
  String get taskInstallUnverifiedConfirm => '仍要安装';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      '此 APK 没有校验值且未确认通过 HTTPS 下载，需要你确认后才能安装。';

  @override
  String get taskInstallErrorPlanMissing => '此下载无法直接安装，请使用“用其他应用打开”或“保存到…”。';

  @override
  String get taskInstallErrorSha256Mismatch => '已下载文件校验失败，请重新下载。';

  @override
  String get taskInstallErrorArtifactMissing => '已下载的文件已不存在，请重新下载。';

  @override
  String get taskInstallErrorArtifactChanged => '文件在下载后发生了变化，请重新下载。';

  @override
  String get taskInstallErrorTaskNotReady => '此下载已不再等待安装。';

  @override
  String get taskInstallErrorPermissionRequired =>
      '请在系统设置中允许 UpgradeAll 安装未知应用，然后重试。';

  @override
  String get taskInstallErrorPackageMismatch => '此 APK 的包名与追踪的应用不匹配，已阻止安装。';

  @override
  String get taskInstallErrorInvalidArtifact => '已下载的文件不是有效的 APK 安装包。';

  @override
  String get taskInstallErrorNoHandler => '设备上没有可以打开此文件的应用。';

  @override
  String get taskInstallErrorRootUnavailable => '无法获取 Root 权限，请在设置中选择其他安装方式。';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku 不可用或未授权，请打开 Shizuku 或在设置中选择其他安装方式。';

  @override
  String get taskOpenWithoutPlanTitle => '用其他应用打开？';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll 无法直接安装此文件。你可以尝试用其他应用打开它。仅在信任该来源时继续。';

  @override
  String get taskOpenWithoutPlanConfirm => '用其他应用打开';

  @override
  String get taskOpenCancelled => '已取消打开。';

  @override
  String get taskInstallPermissionTitle => '允许 UpgradeAll 安装应用';

  @override
  String get taskInstallPermissionBody =>
      'UpgradeAll 需要获得 Android 的允许才能安装应用。请打开设置并开启“允许来自此来源的应用”。返回后会继续安装。';

  @override
  String get taskInstallOpenPermissionSettings => '打开设置';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll 仍未被允许安装应用。你可以再次打开设置，或保存此文件。';

  @override
  String get taskInstallPermissionSettingsFailed =>
      '无法打开 Android 设置。请在系统设置中允许 UpgradeAll 安装未知应用，然后重试。';

  @override
  String get setupReviewPermissions => '查看权限';

  @override
  String get downloadAction => '下载';

  @override
  String updateCheckReadyToDownload(String version) {
    return '已检测到最新版本 $version，可点击下载';
  }

  @override
  String get updateCheckDownloadReady => '已准备好下载更新';

  @override
  String get updateCheckUpToDate => '已是最新版本';

  @override
  String get updateCheckNoCandidates => '暂未找到可下载的版本';

  @override
  String permissionsRequiredCount(int count) {
    return '需要授予 $count 项权限';
  }

  @override
  String get submittedTask => '已加入任务列表。';

  @override
  String get permissionsGranted => '权限已允许';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return '有 $failed/$total 个应用检查失败。$detail';
  }

  @override
  String get installAvailability => '其他安装方式';

  @override
  String get httpTimeoutTitle => '请求超时';

  @override
  String get httpTimeoutBody => '等待来源响应的最长时间。网络较慢时可以调到 60 秒。';

  @override
  String get httpTimeoutUnit => '秒';

  @override
  String get httpTimeoutInvalid => '至少为 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get sourcesAccess => '权限与设备';

  @override
  String get webdavSaveFailed => '无法保存 WebDAV 设置。';

  @override
  String get webSignInUnreachable => '无法连接服务器，请确认它正在运行后重试。';

  @override
  String get autogenPasteUrlBody => '用 GitHub 或 GitLab 链接自动填写表单';

  @override
  String get addPackageUnknownBody => '请检查链接，或用下面的其他方式添加。';

  @override
  String get settingsNetworkTls => '服务、网络与 TLS';

  @override
  String get settingsNetworkTlsBody => '证书信任顺序、自定义 CA 证书与本地 RPC 服务';

  @override
  String get networkTlsTitle => '服务、网络与 TLS';

  @override
  String get tlsSectionTitle => 'TLS 与证书';

  @override
  String get tlsPriorityTitle => '证书信任顺序';

  @override
  String get tlsPriorityBody => '选择优先信任系统证书库（含用户/企业自签 CA），还是优先信任内置根证书。';

  @override
  String get tlsPrioritySystem => '系统证书优先';

  @override
  String get tlsPriorityBuiltin => '内置根证书优先';

  @override
  String get tlsExtraCaTitle => '自定义 CA 证书';

  @override
  String get tlsExtraCaBody => '添加用于 HTTPS 验证的 PEM 或 DER 证书文件路径。';

  @override
  String get tlsExtraCaEmpty => '尚未配置自定义 CA 证书。';

  @override
  String get tlsExtraCaAdd => '添加证书路径';

  @override
  String get tlsExtraCaAddTitle => '添加自定义 CA 证书';

  @override
  String get tlsExtraCaPathLabel => '证书文件路径';

  @override
  String get tlsExtraCaPathHint => '例如 /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid => '请输入有效的证书文件路径。';

  @override
  String get tlsSaveAction => '保存 TLS 设置';

  @override
  String get tlsSaved => 'TLS 设置已保存。';

  @override
  String get serverSectionTitle => '本地 RPC 服务';

  @override
  String get serverUnavailableNote => '仅在连接本地 getter 实例时可配置本地 RPC 服务。';

  @override
  String serverStatusRunning(String address) {
    return '正在运行：$address';
  }

  @override
  String get serverStatusStopped => '未运行';

  @override
  String get serverStartAction => '启动';

  @override
  String get serverStopAction => '停止';

  @override
  String get serverExposeTitle => '向局域网暴露服务';

  @override
  String get serverExposeBody => '监听所有网络接口（0.0.0.0），而不仅限于本机访问。';

  @override
  String get serverAdvancedToggle => '高级地址与访问令牌';

  @override
  String get serverBindLabel => '监听地址（可选）';

  @override
  String get serverBindHint => '127.0.0.1:7420 或 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      '请输入有效的 host:port 地址（例如 127.0.0.1:7420 或 [::1]:7420）。';

  @override
  String get serverTokenLabel => '共享访问令牌（可选）';

  @override
  String get serverTokenHint => '留空以保留当前令牌';

  @override
  String get serverTokenConfigured => '已配置共享访问令牌。';

  @override
  String get serverTokenClear => '清除令牌';

  @override
  String get serverAllowlistTitle => '启用 IP 白名单';

  @override
  String get serverAllowlistBody => '仅允许列表中的 IP 地址或 CIDR 网段连接 RPC 服务。';

  @override
  String get serverAllowlistEmpty => '尚未添加允许的 IP。';

  @override
  String get serverAllowlistAdd => '添加 IP 或网段';

  @override
  String get serverAllowlistAddTitle => '添加允许的 IP 或 CIDR';

  @override
  String get serverAllowlistInputLabel => 'IP 地址或 CIDR 网段';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 或 10.0.0.5';

  @override
  String get serverAllowlistInvalid => '请输入有效的 IPv4/IPv6 地址或 CIDR 网段。';

  @override
  String get serverSaveAction => '保存服务设置';

  @override
  String get serverSaved => '服务设置已保存。';

  @override
  String get serverSavedRestartNote => '服务设置已保存，重启服务后生效。';

  @override
  String get backupConfirmPreferences => '包含应用偏好设置（主题、语言、请求超时），不包含任何密码或令牌。';

  @override
  String get backupReplaceModeTitle => '覆盖现有配置';

  @override
  String get backupReplaceModeBody => '会删除本地多余且不在备份中的配置文件。默认关闭以安全合并。';

  @override
  String get backupReplaceConfirmTitle => '确认覆盖现有配置？';

  @override
  String get backupReplaceConfirmBody =>
      '开启覆盖模式将删除备份中不存在的本地配置文件，密码和令牌不受影响。确定继续吗？';

  @override
  String get backupReplaceConfirmAction => '覆盖并恢复';

  @override
  String backupRemovedCount(int count) {
    return '已移除 $count 个多余配置文件。';
  }

  @override
  String get backupPreferencesRestored => '应用偏好设置已恢复。';

  @override
  String get webdavDesktopPasswordNote =>
      '桌面端 WebDAV 密码仅在本次运行期间保存在内存中，绝不会写入备份文件。';

  @override
  String get backupConfirmOtherPermission => '其他权限';

  @override
  String get readyToInstall => '待安装';

  @override
  String get abiMismatchTitle => '安装包架构不匹配';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return '当前安装的 UpgradeAll 不包含适用于此设备架构的 getter 库。设备架构：$abi（支持的架构：$abis）。请下载适用于 $abi 的 UpgradeAll APK，或下载 universal 通用包。';
  }

  @override
  String abiMismatchLinux(String arch) {
    return '当前安装的 UpgradeAll 与此设备的架构不一致，getter 无法启动。设备架构：$arch。请下载 UpgradeAll-$arch.AppImage。';
  }

  @override
  String get discoverAppsAction => '发现应用';

  @override
  String get sourcesManagementTooltip => '管理源';

  @override
  String get libraryLastCheckedJustNow => '上次检查：刚刚';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return '上次检查：$minutes 分钟前';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return '上次检查：$hours 小时前';
  }

  @override
  String get libraryLastCheckedNotYet => '尚未检查更新';

  @override
  String libraryInProgressHeader(int count) {
    return '进行中 - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    return '$count 个可用更新';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return '已是最新 - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return '应用 - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return '最近任务 - $count';
  }

  @override
  String get librarySortName => '排序：名称';

  @override
  String get librarySortStatus => '排序：状态';

  @override
  String get librarySortSource => '排序：源';

  @override
  String get discoverSearchOrPasteHint =>
      '搜索应用，或粘贴 GitHub / GitLab / F-Droid 链接';

  @override
  String get discoverDirectAddTitle => '从粘贴的链接或坐标直接添加';

  @override
  String get discoverDirectAddAction => '立即添加';

  @override
  String get discoverScanInstalledApps => '扫描已安装应用';

  @override
  String get discoverStarredTitle => '星标仓库';

  @override
  String get discoverStarredEmpty => '暂无星标仓库。';

  @override
  String get discoverStarredLoadMore => '加载更多';

  @override
  String get discoverStarredAdded => '已添加';

  @override
  String get discoverStarredAdd => '添加';

  @override
  String discoverBindPatTitle(String provider) {
    return '绑定 $provider 账号（PAT）';
  }

  @override
  String get discoverBindPatBody => '绑定只读个人访问令牌（PAT）即可浏览你的星标仓库，并大幅提升 API 频率配额。';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return '已保存的令牌被 $provider 拒绝，请重新绑定有效的只读 PAT。';
  }

  @override
  String get discoverBindPatButton => '绑定 PAT';

  @override
  String get discoverChangePatButton => '更换 PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return '前往 $provider 创建只读令牌';
  }

  @override
  String get discoverPatFieldLabel => '个人访问令牌（PAT）';

  @override
  String get discoverGitlabHostLabel => 'GitLab 地址（可选）';

  @override
  String get discoverGitlabHostHint => '例如 https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return '$provider 令牌已保存';
  }

  @override
  String get tokenScopesCheckButton => '查看权限';

  @override
  String tokenScopesDialogTitle(String provider) {
    return '$provider 令牌权限';
  }

  @override
  String get tokenScopesInfoTooltip => '查看原始权限 ID';

  @override
  String get tokenScopesRawIdsHeader => '原始权限 ID';

  @override
  String get tokenScopesAccountLabel => '账号';

  @override
  String get tokenScopesTokenNameLabel => '令牌名称';

  @override
  String get tokenScopesTokenKindLabel => '令牌类型';

  @override
  String get tokenScopesKindFineGrained => '细粒度 PAT';

  @override
  String get tokenScopesKindClassic => '经典 PAT';

  @override
  String get tokenScopesKindGitlab => 'GitLab 个人访问令牌';

  @override
  String get tokenScopesRateLimitLabel => 'API 配额';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '剩余 $remaining / $limit';
  }

  @override
  String get tokenScopesExpiresLabel => '过期时间';

  @override
  String get tokenScopesStatusLabel => '状态';

  @override
  String get tokenScopesStatusActive => '有效';

  @override
  String get tokenScopesStatusRevoked => '已吊销';

  @override
  String get tokenScopesStatusInactive => '未激活';

  @override
  String get tokenScopesPermissionsHeader => '已授予权限';

  @override
  String get tokenScopesStarredAccessGranted => '读取星标仓库（已验证）';

  @override
  String get tokenScopesStarredAccessDenied => '未授予读取星标仓库权限';

  @override
  String get tokenScopesNoRawIds => '无 OAuth Scope 响应头（细粒度令牌）';

  @override
  String get scopeDescReadApi => '只读 API 访问';

  @override
  String get scopeDescApi => '完整 API 读写访问';

  @override
  String get scopeDescReadUser => '读取账号资料';

  @override
  String get scopeDescReadRepository => '读取仓库内容';

  @override
  String get scopeDescReadRegistry => '读取镜像仓库';

  @override
  String get scopeDescRepo => '公开与私有仓库读写';

  @override
  String get scopeDescPublicRepo => '公开仓库读写';

  @override
  String get scopeDescReadOrg => '读取组织信息';

  @override
  String get scopeDescReadPackages => '读取软件包';

  @override
  String get scopeDescStarringRead => '读取星标仓库';

  @override
  String get scopeDescPublicReadOnly => '公开仓库只读';

  @override
  String get scopeDescOther => '其他权限';

  @override
  String get sourceGroupAppStores => '应用商店';

  @override
  String get sourceGroupCodeHosting => '代码托管仓库';

  @override
  String get copiedToClipboard => '已复制到剪贴板';

  @override
  String get checkUpdates => '检查更新';

  @override
  String get taskInstallOpenSettings => '打开设置';

  @override
  String get libraryEmptyTitle => '暂无已跟踪的应用';

  @override
  String get unsavedChangesTitle => '有未保存的更改';

  @override
  String get unsavedChangesBody => '是否在离开前保存更改？';

  @override
  String get unsavedChangesSaveAndLeave => '保存并退出';

  @override
  String get unsavedChangesDiscardAndLeave => '不保存退出';

  @override
  String get unsavedChangesKeepEditing => '继续编辑';

  @override
  String get sectionUnusedDependencies => '闲置依赖';

  @override
  String unusedDependenciesCount(int count) {
    return '闲置依赖 ($count)';
  }

  @override
  String get unusedDependencySubtitle => '已无其他应用依赖';

  @override
  String get uninstallAll => '一键卸载';

  @override
  String get uninstallAction => '卸载';

  @override
  String get keepDependencyAction => '保留';

  @override
  String get uninstallAllConfirmTitle => '确认一键卸载闲置依赖？';

  @override
  String uninstallAllConfirmBody(int count) {
    return '将卸载 $count 个已无其他应用依赖的闲置依赖。';
  }

  @override
  String uninstallDependencyDone(String name) {
    return '已卸载 $name';
  }

  @override
  String uninstallAllDone(int count) {
    return '已卸载 $count 个闲置依赖';
  }

  @override
  String keepDependencyDone(String name) {
    return '已保留 $name 为手动安装';
  }

  @override
  String get detailDependencies => '依赖项';

  @override
  String get detailRequiredBy => '被以下应用依赖';

  @override
  String get autoInstalledDependencyBadge => '作为依赖自动安装';

  @override
  String get keepAsManualAction => '保留为手动安装';

  @override
  String get dependencyMissing => '未安装';

  @override
  String get dependencyConflictTitle => '版本依赖冲突';

  @override
  String get telegramSourceTitle => 'Telegram 频道软件源';

  @override
  String get telegramSourceSubtitle => '将公开或已加入的私有 Telegram 频道订阅为软件源。';

  @override
  String get telegramModeMtprotoRecommended => 'MTProto 模式（推荐）';

  @override
  String get telegramModeAnonymousPublic => '免登录公开模式';

  @override
  String get telegramAnonymousModeDescription =>
      '无需登录即可抓取公开频道 https://t.me/s/<channel>，支持更新追踪、一键跳转原消息及提取正文外链直下。频道附件直下与私有频道请使用 MTProto 模式（推荐）。';

  @override
  String get telegramApiGuideTitle => '如何自行申请个人 api_id 和 api_hash';

  @override
  String get telegramApiGuideSteps =>
      'UpgradeAll 绝不内置共享 API 凭证，避免连带封号风险。\n1. 打开 https://my.telegram.org/apps 并使用你的 Telegram 手机号登录。\n2. 点击「API development tools」创建一个应用（标题与简称任意，平台选 Other/Desktop）。\n3. 复制 App api_id 和 App api_hash 并粘贴到下方（仅保存在本地加密凭证库，不会共享）。';

  @override
  String get telegramApiGuideOpenPortal => '前往 my.telegram.org/apps 申请';

  @override
  String get telegramApiIdLabel => '应用 api_id（纯数字）';

  @override
  String get telegramApiHashLabel => '应用 api_hash';

  @override
  String get telegramPhoneLabel => 'Telegram 手机号（含国际区号）';

  @override
  String get telegramSendCodeButton => '发送登录验证码';

  @override
  String get telegramLoginCodeLabel => 'Telegram 登录验证码';

  @override
  String get telegramVerifyCodeButton => '验证登录码';

  @override
  String get telegramTwoFactorPasswordLabel => '两步验证云密码（2FA）';

  @override
  String get telegramVerifyPasswordButton => '验证两步密码';

  @override
  String get telegramSignOutButton => '退出登录';

  @override
  String get telegramMtprotoAuthorizedStatus => 'MTProto 已登录（支持大文件直下与断点续传）';

  @override
  String get telegramLoginCodeSent => '验证码已发送至你的 Telegram 客户端，请在下方输入。';

  @override
  String get telegramTwoFactorRequired => '账号已开启两步验证，请输入云密码。';

  @override
  String get telegramMtprotoSignedIn => 'Telegram MTProto 登录成功。';

  @override
  String get telegramMtprotoSignedOut => '已退出 Telegram MTProto 登录。';

  @override
  String get telegramValidationApiIdRequired =>
      '请填写从 https://my.telegram.org/apps 申请的正整数 App api_id。';

  @override
  String get telegramValidationApiHashRequired =>
      '请填写从 https://my.telegram.org/apps 申请的 App api_hash。';

  @override
  String get telegramValidationPhoneRequired =>
      '请填写带国际区号的 Telegram 手机号（如 +8613800138000）。';

  @override
  String get telegramValidationCodeRequired => '请输入 Telegram 收到的登录验证码。';

  @override
  String get telegramValidationPasswordRequired => '请输入 Telegram 两步验证云密码。';

  @override
  String get telegramChannelInputLabel =>
      'Telegram 频道（@channel、t.me/<channel>、t.me/c/<id>）';

  @override
  String get telegramFileRegexLabel => '文件名正则（可选）';

  @override
  String get telegramVersionRegexLabel => '版本号提取正则（可选）';

  @override
  String telegramDetectedPublicChannel(String channel) {
    return '已识别公开频道：$channel';
  }

  @override
  String telegramDetectedPrivateChannel(String channel) {
    return '已识别私有频道（$channel）——需要 MTProto 模式（推荐）';
  }

  @override
  String get telegramUnsavedChangesTitle => 'Telegram 配置尚未保存';

  @override
  String get telegramUnsavedChangesBody => '表单中还有未保存的输入内容，确定不保存直接退出吗？';

  @override
  String get telegramUnsavedKeepEditing => '继续编辑';

  @override
  String get telegramUnsavedDiscardAndExit => '不保存退出';

  @override
  String sourcesPlatformGroup(String platform, int count) {
    return '$platform 软件源（$count）';
  }

  @override
  String get sourcesAllPlatforms => '软件源';

  @override
  String get sourcesOtherPlatformRepositories => '其他平台的仓库';

  @override
  String get discoverPlatformFilter => '按平台筛选';

  @override
  String get discoverAllPlatforms => '所有平台';

  @override
  String get syspkgTitle => '系统包管理器';

  @override
  String get syspkgDescription => '直接从本地软件包数据库读取已安装的软件，无需管理员权限即可检查更新。';

  @override
  String get syspkgAllPlatforms => '所有平台';

  @override
  String get syspkgDetected => '已检测到';

  @override
  String get syspkgNotDetected => '未检测到';

  @override
  String get syspkgCheckUpdates => '检查更新';

  @override
  String get syspkgSearch => '搜索已安装的软件包';

  @override
  String get syspkgUpdatesOnly => '仅显示更新';

  @override
  String get syspkgNoManagers => '此设备上未检测到包管理器。';

  @override
  String get syspkgEmpty => '没有匹配的软件包。';

  @override
  String get syspkgInstall => '安装';

  @override
  String get syspkgUpgrade => '升级';

  @override
  String get syspkgPackageName => '软件包名称';

  @override
  String get syspkgScopeUser => '当前用户';

  @override
  String get syspkgScopeSystem => '系统范围';

  @override
  String get syspkgPermissionNotice => '操作将先以普通权限执行。如果权限不足，系统会请求授权。';

  @override
  String syspkgInstallPackage(String package) {
    return '安装 $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return '升级 $package';
  }

  @override
  String syspkgSuccess(String package) {
    return '已完成 $package 的操作。';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return '已通过 $method 授权完成 $package 的操作。';
  }

  @override
  String syspkgFailed(String package) {
    return '$package 操作失败。';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return '已安装：$current';
  }

  @override
  String get syspkgFreeBsdPorts => 'FreeBSD Ports';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => '远程主机';

  @override
  String get remoteHostsSubtitle => '通过 SSH 在其他机器上检查更新、查看依赖、下载和安装';

  @override
  String get remoteHostAdd => '添加远程主机';

  @override
  String get remoteHostEdit => '编辑远程主机';

  @override
  String get remoteHostDelete => '删除远程主机';

  @override
  String get remoteHostsEmpty => '还没有远程主机';

  @override
  String get remoteHostLabel => '名称';

  @override
  String get remoteHostAddress => '主机';

  @override
  String get remoteHostPort => '端口';

  @override
  String get remoteHostUser => '用户名';

  @override
  String get remoteHostCredential => 'SSH 密钥';

  @override
  String get remoteHostCredentialDefault => '默认 SSH 密钥和代理';

  @override
  String get remoteShellCommand => '自定义远程 shell 命令';

  @override
  String get remoteShellCommandHint =>
      '可选。任何能在远程主机上执行命令的程序，例如：tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => '远程缓存目录';

  @override
  String get remoteHostCacheDirHint => '可选。留空则使用远程系统的缓存目录';

  @override
  String get remoteHostDataDir => '远程 getter 数据目录';

  @override
  String get remoteOperation => '操作';

  @override
  String get remoteOpCheck => '检查更新';

  @override
  String get remoteOpDeps => '查看依赖';

  @override
  String get remoteOpDepclean => '清理无用依赖';

  @override
  String get remoteOpDownload => '下载';

  @override
  String get remoteOpInstall => '安装或升级';

  @override
  String get remotePackageId => '软件包 ID';

  @override
  String get remoteCustomArgs => '自定义 getter 参数';

  @override
  String get remoteCustomArgsHint =>
      '可选。填写后会替代上面的操作，例如：app check category/package';

  @override
  String get remoteEphemeral => '完成后删除远程主机上的临时 getter';

  @override
  String get remoteRun => '在远程主机上运行';

  @override
  String get remoteResult => '结果';

  @override
  String get remoteSave => '保存';

  @override
  String get remoteCancel => '取消';

  @override
  String get diagDownloadIntegrityFailed => '下载的文件未通过完整性校验，已自动清理。请重新下载。';

  @override
  String get appimageTitle => 'AppImage 应用';

  @override
  String get appimageDescription =>
      '追踪这台电脑上的 AppImage 文件，查看它们的版本，并通过替换文件来更新。更新不需要管理员权限。';

  @override
  String get appimageAdd => '添加 AppImage…';

  @override
  String get appimageFileTypeLabel => 'AppImage 文件';

  @override
  String get appimageScan => '重新扫描';

  @override
  String get appimageFound => '在这台电脑上找到的';

  @override
  String appimageScannedFolders(String dirs) {
    return '已扫描的文件夹：$dirs';
  }

  @override
  String get appimageNoFound =>
      '这些文件夹里没有找到新的 AppImage 文件。可以用“添加 AppImage…”从任意位置选择。';

  @override
  String get appimageAddFound => '添加';

  @override
  String get appimageTracked => '已追踪的 AppImage';

  @override
  String get appimageEmpty => '还没有追踪任何 AppImage。';

  @override
  String appimageVersion(String version) {
    return '版本：$version';
  }

  @override
  String get appimageUnknownVersion => '未知';

  @override
  String appimageAdded(String name) {
    return '已添加 $name。';
  }

  @override
  String get appimageBindSource => '选择来源';

  @override
  String appimageBoundTo(String source) {
    return '来源：$source';
  }

  @override
  String get appimageUnbound => '尚未选择来源';

  @override
  String get appimageSuggested => '已根据这个 AppImage 内置的更新信息自动填写。';

  @override
  String get appimageSourceKind => '来源类型';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo 代码托管';

  @override
  String get appimageKindPackage => '已添加来源中的软件包';

  @override
  String get appimageKindUrl => '直接下载链接';

  @override
  String get appimageOwner => '所有者';

  @override
  String get appimageRepo => '仓库';

  @override
  String get appimageApiBaseUrl => 'API 基础地址（可选）';

  @override
  String get appimagePackageId => '软件包 ID';

  @override
  String get appimageRepositoryId => '来源 ID（可选）';

  @override
  String get appimageUrl => '.AppImage 的下载链接';

  @override
  String get appimageInclude => '文件名过滤（正则表达式，可选）';

  @override
  String get appimageSave => '保存';

  @override
  String get appimageCancel => '取消';

  @override
  String get appimageUnbind => '移除来源';

  @override
  String get appimageCheck => '检查更新';

  @override
  String get appimageCheckAll => '检查全部更新';

  @override
  String get appimageUpdate => '更新';

  @override
  String get appimageRemove => '停止追踪';

  @override
  String appimageUpdateAvailable(String version) {
    return '有可用更新：$version';
  }

  @override
  String get appimageUpToDate => '已是最新';

  @override
  String appimageUpdated(String version) {
    return '已更新到 $version。';
  }

  @override
  String get appimageNoMatchingAsset => '来源中没有适用于此架构的 .AppImage。';

  @override
  String get appimageNotWritable => '该文件所在的文件夹不可写，因此没有替换。';

  @override
  String get appImageInstallTitle => '要安装 UpgradeAll 吗？';

  @override
  String get appImageInstallBody =>
      '你正在直接运行下载的 UpgradeAll 文件。要为当前用户安装它吗？它会被复制到你的个人应用目录并加入应用菜单，之后还可以自行更新。原来的文件会留在原处。';

  @override
  String get appImageInstallAction => '安装';

  @override
  String get appImageInstallNotNow => '暂不安装';

  @override
  String get appImageInstallDontAskAgain => '不再询问';

  @override
  String get appImageInstalledTitle => 'UpgradeAll 已安装';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll 已复制到你的个人应用目录，并加入了应用菜单。现在打开安装好的那一份吗？';

  @override
  String get appImageInstalledLaunch => '打开已安装的副本';

  @override
  String get appImageInstalledLater => '暂不';

  @override
  String appImageInstallFailed(String error) {
    return '无法安装 UpgradeAll：$error';
  }

  @override
  String get appImageUninstall => '移除已安装的副本';

  @override
  String get appImageUninstallSubtitle => '删除已安装的 AppImage、应用菜单项和图标';

  @override
  String get appImageUninstallBody =>
      '这会删除已安装的 AppImage、它的应用菜单项和图标。你最初下载的文件不会被删除。';

  @override
  String get appImageUninstallAction => '移除';

  @override
  String get appImageUninstalled => '已移除安装的 UpgradeAll 副本';

  @override
  String get appImageUpdatedRestart => 'UpgradeAll 已更新，重新启动后即可使用新版本。';

  @override
  String get appImageUpdateNotWritable => 'UpgradeAll 有新版本，但所在文件夹不可写，因此没有替换。';

  @override
  String get appImageUpdateVerificationFailed => '下载的 UpgradeAll 更新未通过校验，没有安装。';

  @override
  String get syspkgRefreshMetadata => '刷新源';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return '刷新 $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return '已刷新 $manager 的软件源。';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return '已通过 $method 授权刷新 $manager 的软件源。';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return '刷新 $manager 的软件源失败。';
  }

  @override
  String get syspkgScopeInstalled => '已安装';

  @override
  String get syspkgScopeAll => '全部可用';

  @override
  String get syspkgSearchAll => '搜索所有可用软件包';

  @override
  String get syspkgSearchAllPrompt => '输入关键词以搜索所有可用软件包。';

  @override
  String get syspkgInstalledBadge => '已安装';

  @override
  String get settingsGetterDaemon => 'getter 后台服务';

  @override
  String get getterDaemonAutoStart => '自动启动 getter';

  @override
  String get getterDaemonAutoStartBody =>
      'getter 后台服务未运行时自动启动它。此开关就是 getter 自己的 daemon.auto_start 设置。';

  @override
  String get webuiPort => 'Web UI 端口';

  @override
  String get webuiPortBody => 'UpgradeAll Web UI 启动器使用的端口，默认 6262。';

  @override
  String get webuiPortInvalid => '请输入 1 到 65535 之间的端口。';

  @override
  String get webuiPortUseDefault => '使用默认值';

  @override
  String get getterDaemonNotRunning => 'getter 后台服务未运行';

  @override
  String get getterDaemonNotRunningBody => '已关闭自动启动，并且当前没有 getter daemon 在运行。';

  @override
  String get getterDaemonStartOnce => '启动一次';

  @override
  String get getterDaemonStartHint =>
      '你也可以自行运行 getter daemon，或交给 systemd、launchd 等服务管理器托管。';

  @override
  String getterDaemonStartFailed(String error) {
    return '无法启动 getter 后台服务：$error';
  }

  @override
  String get uninstallSelf => '卸载 UpgradeAll';

  @override
  String get uninstallSelfSubtitle => '从这台设备上移除 UpgradeAll';

  @override
  String get uninstallSelfTitle => '要卸载 UpgradeAll 吗？';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll 及其开始菜单和桌面快捷方式将被移除。除非你选择删除，否则你的数据会保留。';

  @override
  String get uninstallSelfDeleteData => '同时删除我的数据';

  @override
  String get uninstallSelfKeepDataHint => '包括设置、跟踪的应用和已下载的文件';

  @override
  String get uninstallSelfAction => '卸载';

  @override
  String uninstallSelfFailed(String error) {
    return '无法卸载 UpgradeAll：$error';
  }

  @override
  String get windowsInstallTitle => '要安装 UpgradeAll 吗？';

  @override
  String get windowsInstallBody =>
      '你正在从安装位置以外的地方运行 UpgradeAll。要为当前用户安装它吗？它会安装到你的个人程序文件夹并加入开始菜单，之后还可以自行更新。不需要管理员权限。';

  @override
  String get windowsInstallAction => '安装';

  @override
  String get windowsInstallNotNow => '暂不安装';

  @override
  String get windowsInstallDontAskAgain => '不再询问';

  @override
  String get windowsInstalling => '正在下载 UpgradeAll 安装程序…';

  @override
  String windowsInstallFailed(String error) {
    return '无法安装 UpgradeAll：$error';
  }

  @override
  String get windowsUpdatingRestart => 'UpgradeAll 即将关闭并安装更新，更新完成后会重新打开。';

  @override
  String get windowsUpdateVerificationFailed => '下载的 UpgradeAll 更新未通过校验，没有安装。';

  @override
  String get discoverStoreEmpty => '这个商店里还没有应用。';

  @override
  String discoverPatSet(String provider) {
    return '已设置 $provider PAT';
  }

  @override
  String get discoverRemovePatButton => '移除 PAT';

  @override
  String get discoverCategoryWindowsApps => 'Windows 应用';

  @override
  String get discoverCategoryMacosApps => 'macOS 应用';

  @override
  String platformPackageEscalatedNotice(String method) {
    return '已通过系统管理员授权（$method）完成操作。';
  }

  @override
  String get selfInstallManagedExternally => '由外部包管理器管理；已禁用自我安装';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll 及其菜单项和图标将被移除。除非你选择删除，否则你的数据会保留。';

  @override
  String get uninstallSelfMacBody => 'UpgradeAll 将被移到废纸篓。除非你选择删除，否则你的数据会保留。';

  @override
  String get uninstallSelfAndroidBody => 'Android 会请你确认后再卸载 UpgradeAll。';

  @override
  String get uninstallSelfAndroidDataNote =>
      '在下一个界面中，你可以选择是否保留 UpgradeAll 的数据。';

  @override
  String get clearCache => '清除缓存';

  @override
  String clearCacheSubtitle(String size) {
    return '缓存大小：$size';
  }

  @override
  String get clearCacheSubtitleUnknown => '释放临时文件占用的空间';

  @override
  String clearCacheDone(String size) {
    return '缓存已清除。缓存大小：$size';
  }

  @override
  String clearCacheFailed(String error) {
    return '无法清除缓存：$error';
  }

  @override
  String get settingsTelemetry => '遥测与崩溃报告';

  @override
  String get settingsTelemetryBody => '发送使用情况、性能数据和崩溃报告，帮助改进 UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed => '无法更新遥测与崩溃报告设置';

  @override
  String get addFromPerforce => '从 Perforce 添加';

  @override
  String get addFromPerforceBody => '通过 p4 CLI 或 Swarm 追踪仓库文件、变更列表或标签';

  @override
  String get perforceP4PortLabel => '服务器地址 (P4PORT)';

  @override
  String get perforceP4PortHint => '例如：ssl:perforce.company.com:1666';

  @override
  String get perforceUsernameLabel => 'Perforce 用户名（可选）';

  @override
  String get perforceUnicodeServerLabel => 'Unicode 服务器 (UTF-8)';

  @override
  String get perforceUnicodeServerSubtitle =>
      '连接启用 Unicode 的服务器时设置 P4CHARSET=utf8';

  @override
  String get perforceClientLabel => '工作区 / Client 名称（可选）';

  @override
  String get perforceSslFingerprintLabel => 'SSL 指纹（可选）';

  @override
  String get perforceSwarmUrlLabel => 'P4 Code Review (Swarm) 地址（可选）';

  @override
  String get perforceSwarmUrlHint => '例如：https://swarm.company.com';

  @override
  String get perforceP4PathLabel => '自定义 p4 CLI 路径（可选）';

  @override
  String get perforceAuthNote =>
      '桌面端会自动复用本机已有的 p4 login 票据。如需保存密码或票据（或在 Android 上使用 Swarm），请在凭据管理中为该节点绑定凭据。';

  @override
  String get perforceTestConnection => '测试连接';

  @override
  String get perforceTestingConnection => '测试中…';

  @override
  String get perforceManageCredentials => '管理凭据';

  @override
  String get perforceNeedPortOrSwarm => '请至少填写 P4PORT 服务器地址或 Swarm 地址。';

  @override
  String get perforceInstanceLabel => 'Perforce 节点';

  @override
  String get perforceNoInstancesTitle => '尚未配置 Perforce 节点';

  @override
  String get perforceNoInstancesBody =>
      '请先添加 Perforce 服务器或 Swarm 地址，再回来追踪仓库文件、变更列表或标签。';

  @override
  String get perforceConfigureInstance => '配置节点';

  @override
  String get perforcePackageNameLabel => '软件包显示名称（可选）';

  @override
  String get perforceTrackModeLabel => '追踪方式';

  @override
  String get perforceModeFile => '单文件（按修订版本）';

  @override
  String get perforceModeChanges => '目录 / Stream（按变更列表）';

  @override
  String get perforceModeLabels => '标签（按 Label 发布）';

  @override
  String get perforceDepotPathLabel => '仓库路径 (Depot path)';

  @override
  String get perforceDepotPathHintFile => '例如：//depot/main/tools/app.exe';

  @override
  String get perforceDepotPathHintDir => '例如：//depot/main/...';

  @override
  String get perforceVersionFileLabel => '版本号文件路径（可选）';

  @override
  String get perforceVersionFileHint => '例如：//depot/main/VERSION';

  @override
  String get perforceArtifactPathLabel => '要下载的产物路径（可选）';

  @override
  String get perforceLabelPatternLabel => '标签匹配模式';

  @override
  String get perforceLabelPatternHint => '例如：release-*';

  @override
  String get perforceArchiveZipLabel => '将目录打包为 ZIP 下载';

  @override
  String get perforceTransportLabel => '传输方式';

  @override
  String get perforceTransportAuto => '自动（优先 p4 CLI，回退到 Swarm）';

  @override
  String get perforceTransportCli => 'p4 命令行';

  @override
  String get perforceTransportSwarm => 'Swarm 接口 (HTTP)';

  @override
  String get perforcePreviewButton => '预览版本';

  @override
  String get perforceSaveButton => '保存并追踪';

  @override
  String get perforceNoCandidates => '未找到匹配的版本。';

  @override
  String perforceSavedMessage(String packageId) {
    return '已保存 Perforce 软件包 $packageId';
  }

  @override
  String get releaseFilesTitle => '版本文件';

  @override
  String get releaseFileManualOnly => '仅供手动选择';

  @override
  String get releaseFileSelected => '已选择';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => '更新';

  @override
  String get navLibrary => '應用程式庫';

  @override
  String get navTasks => '任務';

  @override
  String get navSources => '源';

  @override
  String get settings => '設定';

  @override
  String get addPackage => '新增應用程式';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個更新可用',
      one: '1 個更新可用',
      zero: '所有應用程式均已是最新',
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
  String get selectPackages => '選擇應用程式';

  @override
  String get selectAll => '全選';

  @override
  String get cancelSelection => '取消選擇';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已選 $count 項',
      zero: '選擇應用程式',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => '需要權限';

  @override
  String get needsPermissionsBody => '“全部更新”會跳過這些項；勾選後可手動更新。';

  @override
  String permissionNew(String names) {
    return '新增權限：$names';
  }

  @override
  String get freeNetworkPermission => '允許應用程式指令碼聯網';

  @override
  String get autoSelected => '由“全部更新”自動勾選';

  @override
  String get checking => '正在檢查…';

  @override
  String get queued => '排隊中';

  @override
  String get downloading => '下載中';

  @override
  String get installing => '安裝中';

  @override
  String get waitingUser => '等待確認安裝';

  @override
  String get done => '完成';

  @override
  String get failed => '失敗';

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
  String get checkForUpdates => '檢查更新';

  @override
  String get sectionAvailable => '可用更新';

  @override
  String get sectionPinned => '已固定版本';

  @override
  String get sectionAttention => '需要處理';

  @override
  String get sectionUpToDate => '已是最新';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個套件未安裝',
      one: '1 個套件未安裝',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => '狀態未知';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個套件狀態未知',
      one: '1 個套件狀態未知',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '顯示 $count 個已是最新的套件',
      one: '顯示 1 個已是最新的套件',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => '無法載入應用程式列表';

  @override
  String get startupDiagnostics => '啟動診斷';

  @override
  String get setUpInstalledApps => '設定已安裝的應用程式';

  @override
  String get setUpInstalledAppsBody => '選擇要讓 UpgradeAll 追蹤的已安裝應用程式';

  @override
  String get importLegacy => '從舊版 UpgradeAll 匯入';

  @override
  String get importLegacyBody => '還原舊版追蹤的應用程式並檢視遷移報告';

  @override
  String get legacyRecoveryNote =>
      '舊版資料庫和偏好設定仍保留在此裝置上。請重新確認來源授權、重新登入並再次輸入 WebDAV 密碼。自動安裝和自訂下載設定未遷移。';

  @override
  String get searchPackages => '搜尋應用程式';

  @override
  String get filterAll => '全部';

  @override
  String get filterUpdates => '有更新';

  @override
  String get filterPinned => '已固定';

  @override
  String get filterNetwork => '聯網權限';

  @override
  String get filterNotInstalled => '未安裝';

  @override
  String get platformFilter => '平臺';

  @override
  String get platformOther => '其他';

  @override
  String get localDevice => '本機';

  @override
  String get remoteDeviceOffline => '離線';

  @override
  String get libraryEmpty => '沒有匹配的應用程式';

  @override
  String get libraryEmptyBody => '換個篩選條件，或新增一個應用程式。';

  @override
  String installedVersionLine(String installed, String latest) {
    return '已安裝 $installed • 可更新到 $latest';
  }

  @override
  String upToDateLine(String installed) {
    return '已安裝 $installed • 已是最新';
  }

  @override
  String noCandidatesLine(String installed) {
    return '已安裝 $installed • 暫未偵測到更新';
  }

  @override
  String get notInstalledLine => '未安裝';

  @override
  String get versionUnknown => '未知';

  @override
  String get statusAvailable => '有更新';

  @override
  String get statusUpToDate => '已是最新';

  @override
  String get statusNoCandidates => '暫未偵測到更新';

  @override
  String get statusNotInstalled => '未安裝';

  @override
  String pinnedTo(String version) {
    return '已固定到 $version';
  }

  @override
  String get installedLabel => '已安裝';

  @override
  String get latestLabel => '最新';

  @override
  String get packageIdLabel => '應用程式套件名稱';

  @override
  String get detailChangelog => '更新內容';

  @override
  String get detailVersions => '版本';

  @override
  String get detailSources => '來源';

  @override
  String get detailDiagnostics => '需要留意的問題';

  @override
  String get detailSecurity => '安全公告';

  @override
  String get noAdvisories => '已安裝版本暫無已知安全公告';

  @override
  String get networkAccessRequired => '需要網路存取權限';

  @override
  String get update => '更新';

  @override
  String get checkUpdate => '檢查更新';

  @override
  String get pinVersion => '固定版本';

  @override
  String get unpinVersion => '取消固定';

  @override
  String get pinDialogTitle => '固定到某個版本';

  @override
  String get pinDialogBody => '固定後，UpgradeAll 不會再提示比該版本更新的版本。';

  @override
  String noUpdateTask(String status) {
    return '目前不需要更新。';
  }

  @override
  String get selectPackage => '選擇一個應用程式檢視詳情';

  @override
  String get tasksEmpty => '暫無任務';

  @override
  String get tasksEmptyBody => '從“更新”發起的下載與安裝會顯示在這裡。';

  @override
  String get tasksUnavailable => '暫時無法檢視任務';

  @override
  String get tasksActive => '進行中';

  @override
  String get tasksFinished => '已結束';

  @override
  String get cancel => '取消';

  @override
  String get pause => '暫停';

  @override
  String get resume => '繼續';

  @override
  String get retry => '重試';

  @override
  String get clearFinished => '清除已結束';

  @override
  String get sourcesRepositories => '應用程式來源';

  @override
  String get sourcesRepositoriesBody => '同一個應用程式出現在多個來源時，排在前面的來源優先。';

  @override
  String priority(int value) {
    return '優先順序 $value';
  }

  @override
  String get sourcesProviders => '來源類型';

  @override
  String get sourcesProvidersBody => 'UpgradeAll 可以用來檢查更新的網站和服務類型。';

  @override
  String get sourcesGenerate => '自動生成應用程式';

  @override
  String get sourcesGenerateBody => '掃描已安裝應用程式、F-Droid 或 GitHub，自動新增應用程式';

  @override
  String get repositoryLocal => '本機新增';

  @override
  String get repositoryOfficial => '官方應用程式目錄';

  @override
  String get repositoryAutogen => '根據裝置自動生成';

  @override
  String get repositoryOther => '其他來源';

  @override
  String get loading => '載入中…';

  @override
  String get errorTitle => '出了點問題';

  @override
  String get settingsAppearance => '外觀';

  @override
  String get themeMode => '主題';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get dynamicColor => '動態取色';

  @override
  String get dynamicColorBody => '在平臺支援時使用桌布配色（Material You）';

  @override
  String get language => '語言';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get settingsUpdates => '更新';

  @override
  String get backgroundChecks => '後臺檢查更新';

  @override
  String get backgroundChecksBody => '定期檢查已追蹤的應用程式是否有更新。';

  @override
  String get notifyUpdates => '更新通知';

  @override
  String get settingsData => '資料與遷移';

  @override
  String get nodeIdTitle => '本機節點 ID';

  @override
  String get nodeIdEdit => '查看或變更本機的 UUID';

  @override
  String get nodeIdRandom => '隨機產生 ID';

  @override
  String get nodeIdConfirm => '確認';

  @override
  String get nodeIdInvalid => '請輸入有效的 UUIDv4，或隨機產生 ID。';

  @override
  String get nodeIdUnavailable => '無法讀取目前的 ID。確認新 ID 後，將取代原本的 ID。';

  @override
  String get nodeIdError => '節點 ID 操作失敗，請再試一次。';

  @override
  String get nodeIdSaved => '已儲存節點 ID。';

  @override
  String get backupNodeIdNote => '備份包含本機的節點 ID。還原時可選擇是否還原此 ID。';

  @override
  String get restoreNodeId => '要還原節點 ID 嗎？';

  @override
  String get restoreNodeIdHelp => '何時需要還原 ID？';

  @override
  String get restoreNodeIdUse => '只有在汰換舊裝置或從備份還原原裝置時，才需要還原 ID。';

  @override
  String get nodeIdWarning => '請勿在兩台裝置上使用相同的 ID，否則可能發生無法預期的狀況。';

  @override
  String get restoreBackupTitle => '要還原備份嗎？';

  @override
  String get restoreBackupAction => '還原';

  @override
  String get restoreBackupBody => '將覆寫本機對應的 Getter 設定檔。備份中沒有的檔案會保留。';

  @override
  String restoreBackupFiles(int count) {
    return '$count 個檔案';
  }

  @override
  String get logs => '日誌';

  @override
  String get logsEmpty => '暫無日誌';

  @override
  String get settingsAbout => '關於';

  @override
  String get aboutBody => '幫你的應用程式保持最新，就像應用程式商店一樣。';

  @override
  String get previewBadge => '預覽';

  @override
  String get addPackageInputLabel => '連結或應用程式套件名稱';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return '識別到的來源：$provider';
  }

  @override
  String get addPackageUnknown => '沒有來源能識別它';

  @override
  String get addPackageContinue => '繼續';

  @override
  String get addPackageOtherWays => '其他新增方式';

  @override
  String get addScanInstalled => '掃描已安裝應用程式';

  @override
  String get addScanInstalledBody => '將裝置上的應用程式與 F-Droid 等目錄進行匹配';

  @override
  String get addFromGithub => '來自 GitHub 倉庫';

  @override
  String get addFromGithubBody => '追蹤 owner/repo 的釋出版本';

  @override
  String get devices => '裝置';

  @override
  String get devicesBody => '儲存位址不會連線到裝置。移除位址也不會取消配對。';

  @override
  String get addDevice => '新增裝置';

  @override
  String get deviceInventory => '已儲存的清單';

  @override
  String get deviceInventoryUnknown => '本機尚未儲存這台裝置的清單。';

  @override
  String get deviceInventoryEmpty => '已儲存的清單是空的。';

  @override
  String get deviceInventoryError => '無法讀取已儲存的清單。';

  @override
  String get deviceInventoryStale => '本機的清單副本可能已過時。';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return '擷取時間：$time · 修訂版次：$revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return '已安裝：$installed · 最新：$latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return '用於比對的已安裝版本：$version';
  }

  @override
  String get deviceUnpair => '解除配對';

  @override
  String get deviceUnpairWarning => '本機會撤銷對方的存取權限，並停止訂閱對方的應用程式清單。預設會刪除已儲存的位址。';

  @override
  String get deviceUnpairKeepAddresses => '保留位址，列為待配對裝置';

  @override
  String get deviceSubscription => '清單訂閱';

  @override
  String get deviceSubscriptionHint =>
      '在本機訂閱已配對裝置的清單。對方仍須另行授權，本機才能讀取清單。取消訂閱後，本機已有的副本會保留。';

  @override
  String get deviceSubscribed => '已訂閱';

  @override
  String get deviceNotSubscribed => '未訂閱';

  @override
  String get deviceSubscribe => '訂閱';

  @override
  String get deviceUnsubscribe => '取消訂閱';

  @override
  String get deviceSubscriptionError => '無法確認訂閱狀態。請重新開啟「清單訂閱」查看目前的設定。';

  @override
  String get devicePermissions => '裝置權限';

  @override
  String get devicePermissionsHint => '選擇允許對方在本機執行的操作。取消勾選所有項目即可撤銷所有權限，並保留配對。';

  @override
  String get devicePermissionsSaveError => '無法確認變更是否生效。請重新開啟「裝置權限」查看目前的設定。';

  @override
  String get peerReconcileTitle => '清單核對間隔';

  @override
  String get peerReconcileHint => '定期核對已連線裝置上訂閱的清單。這項設定不會主動連線到裝置。';

  @override
  String get peerReconcileSeconds => '間隔（秒）';

  @override
  String get peerReconcileOff => '輸入 0 可關閉定期核對。裝置連線或收到變更通知時，仍會核對清單。';

  @override
  String get peerReconcileInvalid => '請輸入 0 到 4294967295 之間的整數。';

  @override
  String get peerReconcileError => '無法確認核對間隔。請重新開啟這項設定，查看已儲存的值。';

  @override
  String get pairingDefaults => '預設配對權限';

  @override
  String get pairingSelection => '核對裝置與權限';

  @override
  String get pairingDefaultsHint => '選擇配對新裝置時預設勾選的權限。現有權限不會變更。';

  @override
  String get pairingSelectionHint => '請比對另一台裝置上顯示的兩組指紋，再選擇允許對方在本機執行的操作。';

  @override
  String get pairingLocalFingerprint => '本機指紋 · SHA-256';

  @override
  String get pairingPeerFingerprint => '對方指紋 · SHA-256';

  @override
  String get pairingScan => '掃描 QR 碼';

  @override
  String get pairingScanMatch => '對方指紋相符。請在另一台裝置上核對本機指紋。';

  @override
  String get pairingScanMismatch => '此碼與對方指紋不符。如果指紋不同，請勿配對。';

  @override
  String get pairingScanUnavailable => '未取得掃描結果。請手動核對或重試。';

  @override
  String get pairingVerified => '我已在另一台裝置上核對兩組指紋。';

  @override
  String get pairingInventory => '讀取本機的應用程式清單';

  @override
  String get pairingCache => '快取共用資料';

  @override
  String get pairingForward => '轉送（僅為相容性保留，路由不需此權限）';

  @override
  String get pairingControl => '要求執行遠端操作';

  @override
  String get pairingContinue => '確認配對';

  @override
  String get pairingLoadError => '無法載入配對權限。';

  @override
  String get pairingSaveError => '無法儲存預設配對權限。';

  @override
  String get deviceName => '裝置名稱';

  @override
  String get deviceAddress => '位址（host:port）';

  @override
  String get devicePair => '配對';

  @override
  String get deviceSaveLater => '僅儲存位址';

  @override
  String get editDevice => '編輯裝置';

  @override
  String get devicePending => '無法使用 · 等待配對';

  @override
  String get devicePaired => '已配對 · 連線狀態不明';

  @override
  String get removeDeviceAddress => '移除位址並保留配對';

  @override
  String get devicePairError => '目前無法配對，未儲存任何資料。如要保留位址，請選擇「僅儲存位址」。';

  @override
  String get peerUnreachable => '無法連線到裝置，未儲存任何資料。如要保留位址，請選擇「僅儲存位址」。';

  @override
  String get deviceIdentityMismatch => '裝置身分不符。請檢查裝置及其金鑰。';

  @override
  String get deviceBindingMismatch => '配對紀錄不一致。請在兩台裝置上重新核對雙方指紋。';

  @override
  String get deviceUnconfirmed => '尚未確認配對。請檢查兩台裝置後再試一次。';

  @override
  String get deviceInvalid => '請檢查裝置名稱和位址（host:port）。';

  @override
  String get deviceLoadError => '無法載入裝置列表。';

  @override
  String get deviceSaveError => '無法儲存裝置設定的變更。';

  @override
  String get deviceRpcUrl => '裝置位址';

  @override
  String get localEndpoint => '在本機上';

  @override
  String get removeDevice => '移除裝置';

  @override
  String get add => '新增';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 臺裝置',
      one: '1 臺裝置',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => '全部授予';

  @override
  String get grantAllPending => '授予全部待處理權限';

  @override
  String get authorizeAndUpdate => '授權並更新';

  @override
  String get grantConfirmTitle => '授予這些權限？';

  @override
  String get grantConfirmBody => '確認之後才會授予。內建源也不會預先授權。';

  @override
  String get permissionGranted => '已授予';

  @override
  String get permissionPending => '待授予';

  @override
  String revokePermission(String name) {
    return '撤銷$name';
  }

  @override
  String get grantBuiltinSources => '授予內建源';

  @override
  String get builtinSourcesBody => 'GitHub 與 F-Droid 和其他源一樣需要授權，不會預先授予。';

  @override
  String get sourceRequestedPermissions => '請求的權限';

  @override
  String get sourceKindBuiltin => '內建';

  @override
  String get sourceKindExtra => '第三方';

  @override
  String get settingsConfiguration => '進階設定與指令碼';

  @override
  String get configurationTitle => '進階設定';

  @override
  String get configurationBody => '更新通道、下載設定、應用程式列表和自訂指令碼。';

  @override
  String get configRpcUnavailableTitle => '暫時無法開啟設定';

  @override
  String get configRpcUnavailableBody =>
      '請連線到正在執行的 UpgradeAll 服務，才能修改設定、管理指令碼或同步來源。';

  @override
  String get configModeSimple => '簡單';

  @override
  String get configModeAdvanced => '進階';

  @override
  String get configReadonly => '只讀';

  @override
  String get configAdvancedCardTitle => '進階編輯';

  @override
  String configAdvancedCardBody(String path) {
    return '$path 已被手動修改過，因此隱藏了簡單控制元件，以免覆蓋你的修改。';
  }

  @override
  String get configOpenRawFile => '在編輯器中開啟';

  @override
  String get configOpenFile => '開啟檔案';

  @override
  String get configConflictBanner => '這個檔案已在別處被修改，請先重新載入再儲存。';

  @override
  String get configReload => '重新載入';

  @override
  String get configSave => '儲存';

  @override
  String configSaved(String path) {
    return '已儲存 $path';
  }

  @override
  String get configRawEditorSlice2bNote => '純文字編輯器；如果檔案在別處被修改，會提醒你。';

  @override
  String get configValidationErrors => '發現的問題';

  @override
  String get configMakeConfSection => '通用更新設定';

  @override
  String get configFilesSection => '設定檔案';

  @override
  String get configAcceptKeywords => '更新通道';

  @override
  String get configFeatures => '附加選項';

  @override
  String get configFeatureLocked => '始終開啟';

  @override
  String get configMakeOpts => '並行處理數量';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return '目前值 $raw 超過滑塊上限 $max，在您主動調整前將原樣保留。';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return '目前值：$raw';
  }

  @override
  String get configMirrors => '下載鏡像';

  @override
  String get configAddMirror => '新增鏡像位址';

  @override
  String get configProxySection => '代理';

  @override
  String get configHttpProxy => 'HTTP 代理';

  @override
  String get configHttpsProxy => 'HTTPS 代理';

  @override
  String get configSaveProxy => '儲存代理';

  @override
  String get configHooksTitle => '自訂指令碼';

  @override
  String get configHooksBody =>
      '在特定時刻自動執行的指令碼，例如同步來源後或安裝應用程式後。可以開關整個指令碼檔案或其中的單個步驟。';

  @override
  String get configHooksExposedPhases => '指令碼可以執行的時機';

  @override
  String get configHooksEmpty => '還沒有自訂指令碼。';

  @override
  String get configHooksFileEnabled => '檔案已啟用';

  @override
  String get configHooksFileHidden => '已關閉';

  @override
  String get configHooksMayAbort => '可以中止操作';

  @override
  String get configEntriesEmpty => '這裡還沒有內容。';

  @override
  String get configAddAtom => '新增應用程式';

  @override
  String get configAddSet => '新增集合';

  @override
  String get configSetName => '集合名稱';

  @override
  String get configAtomLabel => '應用程式套件名稱（如 android/app/org.example）';

  @override
  String get configTags => '標籤';

  @override
  String get configAddTag => '新增標籤';

  @override
  String get configTagFavorite => '收藏';

  @override
  String get configNotes => '備註';

  @override
  String get configEditNote => '編輯備註';

  @override
  String get configNoteHint => '留空可刪除備註';

  @override
  String configEntryVersion(String version) {
    return '版本：$version';
  }

  @override
  String configEntryPinned(String version) {
    return '固定版本：$version';
  }

  @override
  String get configMaskNotice => '被忽略的應用程式在檢查更新時會被跳過。這與固定版本是兩回事。';

  @override
  String get configWorld => '已追蹤的應用程式';

  @override
  String get configWorldSets => '應用程式分組';

  @override
  String get configWorldSetsHint => '給已追蹤的應用程式分組，方便一起管理。';

  @override
  String get configRepoSync => '同步來源';

  @override
  String get configRepoSyncRunning => '正在同步來源…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return '成功 $synced · 跳過 $skipped · 失敗 $failed';
  }

  @override
  String get configRepoSyncPartialFailure => '部分來源同步失敗';

  @override
  String get configRepoSyncSynced => '成功';

  @override
  String get configRepoSyncSkipped => '跳過';

  @override
  String get configRepoSyncFailed => '失敗';

  @override
  String get configRepoSyncChanged => '有更新';

  @override
  String get configRepoSyncEmpty => '未處理任何來源。';

  @override
  String configLoadFailed(String error) {
    return '載入失敗：$error';
  }

  @override
  String get configClose => '關閉';

  @override
  String get configCancel => '取消';

  @override
  String get configDelete => '刪除';

  @override
  String configLine(int line) {
    return '第 $line 行';
  }

  @override
  String configSavedFormatted(String path) {
    return '已儲存並格式化 $path';
  }

  @override
  String get configEditorUndo => '撤銷';

  @override
  String get configEditorRedo => '重做';

  @override
  String get configEditorWrap => '換行';

  @override
  String get configEditorComplete => '補全';

  @override
  String get configEditorDocs => '文件';

  @override
  String get configEditorCheck => '檢查';

  @override
  String get configEditorFormatOnSave => '格式化 (U8)';

  @override
  String get configEditorFormatOnSaveNote => '儲存時會自動整理檔案格式（統一縮排、引號和換行）。';

  @override
  String get configEditorNoDiagnostics => '無問題';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個錯誤',
      one: '1 個錯誤',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個警告',
      one: '1 個警告',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return '第 $line 行，第 $column 列';
  }

  @override
  String get configEditorNoCompletions => '目前位置無補全建議。';

  @override
  String get configEditorNoHover => '這裡沒有說明。';

  @override
  String get configEditorHoverType => '型別';

  @override
  String get configEditorHoverDefault => '預設值';

  @override
  String get configEditorHoverInvariants => '規則';

  @override
  String get configEditorSyntaxLua => '指令碼';

  @override
  String get configEditorSyntaxIni => '設定檔案';

  @override
  String get configEditorSyntaxDiff => '修改對比';

  @override
  String get configEditorSyntaxPortage => '應用程式列表';

  @override
  String get configEditorSyntaxPlain => '純文字';

  @override
  String get pending => '等待中…';

  @override
  String get preparing => '準備中…';

  @override
  String get verifying => '校驗中…';

  @override
  String get paused => '已暫停';

  @override
  String etaRemaining(String eta) {
    return '剩餘 $eta';
  }

  @override
  String get speedStalled => '等待資料…';

  @override
  String get setupSectionTitle => '來源設定';

  @override
  String get setupSectionBody => '設定內建和第三方來源。登入是可選的，儲存的密碼只存放在本機的安全儲存中。';

  @override
  String get setupPrivacyNone => '免帳號';

  @override
  String get setupPrivacyAnonymous => '匿名';

  @override
  String get setupPrivacyAccount => '登入';

  @override
  String get setupStateReady => '已就緒';

  @override
  String get setupStateUnconfigured => '待設定';

  @override
  String get setupStateNeedsReauth => '需重新登入';

  @override
  String get setupStateRateLimited => '已限流';

  @override
  String get setupStateNeedsRoot => '需要 Root';

  @override
  String get setupStateUnavailable => '不可用';

  @override
  String get setupStateError => '錯誤';

  @override
  String setupRetryAfter(int seconds) {
    return '$seconds 秒後重試';
  }

  @override
  String get setupRecommended => '推薦';

  @override
  String get setupQuickStart => '免登入直接啟用';

  @override
  String get setupConfigure => '設定';

  @override
  String get setupSwitchMode => '更換登入方式';

  @override
  String get setupReset => '重置';

  @override
  String setupResetConfirmTitle(String provider) {
    return '重置 $provider？';
  }

  @override
  String get setupResetConfirmBody => '將清除已儲存的登入資訊，並把這個來源還原為未設定狀態。';

  @override
  String setupResetDone(String provider) {
    return '已重置 $provider';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider 已就緒';
  }

  @override
  String get setupThirdPartyBadge => '第三方';

  @override
  String get setupEmpty => '目前沒有可以設定的來源。';

  @override
  String setupLoadFailed(String error) {
    return '載入來源設定失敗：$error';
  }

  @override
  String setupStepRunning(String action) {
    return '正在執行 $action…';
  }

  @override
  String get setupStepRun => '執行';

  @override
  String get setupFieldRequired => '此項為必填。';

  @override
  String get setupFieldInvalidPattern => '輸入格式不符合要求。';

  @override
  String get setupFieldHelpLink => '幫助連結';

  @override
  String get setupCopy => '複製';

  @override
  String get setupCopied => '已複製';

  @override
  String get setupCopyUrl => '複製連結';

  @override
  String get setupOpenWebSignIn => '開啟登入';

  @override
  String get setupWebLoginCancelled => '已取消登入，可隨時重試。';

  @override
  String get setupWebLoginUnavailable => '目前宿主不支援內嵌 WebView 登入，請複製連結在外部完成後繼續。';

  @override
  String get setupDeviceCodeLabel => '驗證碼';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return '$seconds 秒後過期';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return '每 $seconds 秒檢查';
  }

  @override
  String get setupHostCapabilityOptional => '可選';

  @override
  String get setupHostCapabilityCheck => '檢查本機';

  @override
  String get setupHostCapabilityGranted => '本機可用';

  @override
  String get setupHostCapabilityMissing => '本機不可用';

  @override
  String get setupChoiceRequired => '請先選擇一項再繼續。';

  @override
  String get setupRetry => '重試';

  @override
  String setupUseFallback(String mode) {
    return '切換至 $mode';
  }

  @override
  String get setupDone => '完成';

  @override
  String get setupClose => '關閉';

  @override
  String get setupPreferences => '偏好設定';

  @override
  String get setupCapabilities => '可用能力';

  @override
  String get setupActiveMode => '目前登入方式';

  @override
  String setupErrorCode(String code) {
    return '錯誤碼：$code';
  }

  @override
  String get setupStoredSecretsNotice => '密碼和登入金鑰會直接存入本機的安全儲存，不會寫進明文設定檔案。';

  @override
  String get setupRefresh => '重新整理';

  @override
  String get logsEmptyBody => '檢查更新、下載和同步的活動記錄會顯示在這裡。';

  @override
  String get logsUnavailable => '目前連線無法檢視活動日誌。';

  @override
  String get logsRefresh => '重新載入日誌';

  @override
  String get logsTail => '載入新日誌';

  @override
  String get logsCopy => '複製日誌';

  @override
  String get logsClear => '清空日誌';

  @override
  String get logsClearConfirmTitle => '清空執行日誌？';

  @override
  String get logsClearConfirmBody => '這會刪除記憶體中儲存的所有日誌。';

  @override
  String get logsCancel => '取消';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 條日誌',
      one: '1 條日誌',
    );
    return '已清空 $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 條日誌',
      one: '1 條日誌',
    );
    return '已複製 $_temp0';
  }

  @override
  String get logsLevelAll => '全部';

  @override
  String get logsLevelInfo => '資訊及以上';

  @override
  String get logsLevelWarn => '警告和錯誤';

  @override
  String get logsLevelError => '僅錯誤';

  @override
  String get logsSearchHint => '按目標、訊息或欄位篩選';

  @override
  String logsStats(int buffered, int capacity) {
    return '已緩衝 $buffered / $capacity 條';
  }

  @override
  String logsDropped(int count) {
    return '上次拉取後丟失 $count 條';
  }

  @override
  String get logsLoadFailed => '無法載入日誌';

  @override
  String get logsRetry => '重試';

  @override
  String get logsNoMatch => '沒有符合目前篩選條件的日誌';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => '已追蹤的 Magisk 模組';

  @override
  String get magiskInstalledHeader => '已安裝但未追蹤的模組';

  @override
  String get magiskNoTracked => '沒有已追蹤的 Magisk 模組。';

  @override
  String get magiskRefresh => '重新整理已安裝模組';

  @override
  String get magiskUnavailableTitle => '無法讀取已安裝模組';

  @override
  String get magiskUnavailableBody =>
      '只有在已 root 且裝有模組管理器的 Android 裝置上才能列出已安裝的 Magisk/KernelSU/APatch 模組。上方仍會顯示已追蹤的 Magisk 包。';

  @override
  String get magiskInstalledEmpty => '沒有已安裝的 Magisk 模組。';

  @override
  String get magiskAllInstalledTracked => '所有已安裝模組都已追蹤。';

  @override
  String get magiskInstalledOnDevice => '已安裝';

  @override
  String get magiskEnabled => '已啟用';

  @override
  String get magiskDisabled => '已禁用';

  @override
  String get magiskPendingReboot => '等待重啟';

  @override
  String get magiskRemoveMarked => '已標記移除';

  @override
  String get magiskNotTracked => '未追蹤';

  @override
  String get trackingOptionsTitle => '更新偏好';

  @override
  String get trackingUnavailable => '目前連線無法修改更新偏好。';

  @override
  String get trackingLoadFailed => '無法載入更新偏好';

  @override
  String get trackingNotTracked => '這個應用程式沒有被追蹤，因此沒有更新偏好。';

  @override
  String trackingSaveFailed(String error) {
    return '儲存失敗：$error';
  }

  @override
  String get trackingPinTitle => '手動指定目前版本';

  @override
  String get trackingPinBody =>
      '如果 UpgradeAll 無法正確識別這個應用程式已安裝的版本，可以在這裡填寫你目前安裝的版本號，之後會以它為基準查詢更新。這不會阻止更新。';

  @override
  String get trackingPinLabel => '目前版本號';

  @override
  String get trackingPinSet => '儲存版本號';

  @override
  String get trackingPinClear => '改用自動識別的版本';

  @override
  String get trackingPinInvalid => '請輸入不含空格的版本。';

  @override
  String get trackingEntryMissing => '找不到這個應用程式的追蹤記錄。';

  @override
  String get trackingBetaTitle => '包含測試版';

  @override
  String get trackingBetaBody => '檢查更新時，也把這個應用程式的測試版算作可更新版本。';

  @override
  String get trackingPrereleaseTitle => '包含預覽版';

  @override
  String get trackingPrereleaseBody =>
      '檢查更新時，也把這個應用程式的預覽版（搶先發布版）算作可更新版本。測試版和預覽版需要分別選擇。';

  @override
  String get trackingMaskTitle => '忽略這個應用程式的更新';

  @override
  String get trackingMaskBody => '不再提示這個應用程式的更新，隨時可以重新開啟。';

  @override
  String get trackingMaskInherited => '有一條通用規則忽略了這個應用程式的更新，請在文字編輯器中修改。';

  @override
  String get trackingTagsLabel => '標籤';

  @override
  String get trackingTagsHelp => '多個標籤之間用逗號分隔。';

  @override
  String get trackingNoteLabel => '備註';

  @override
  String get trackingSaveTagsNotes => '儲存標籤和備註';

  @override
  String get trackingOpenInEditor => '在文字編輯器中開啟';

  @override
  String trackingAdvancedFile(String path) {
    return '$path 的設定已被手動修改過';
  }

  @override
  String get trackingAdvancedBody => '手動修改過的設定不會顯示簡單控制元件，請在文字編輯器中修改。';

  @override
  String get discoverTitle => '發現應用程式';

  @override
  String get discoverReload => '重新載入';

  @override
  String get discoverSearchHint => '搜尋來源中的應用程式';

  @override
  String get discoverCategoryCoolapk => '酷安';

  @override
  String get discoverTrack => '追蹤';

  @override
  String get discoverUntrack => '取消追蹤';

  @override
  String get discoverTrackedBadge => '已追蹤';

  @override
  String discoverTracked(String name) {
    return '已開始追蹤 $name';
  }

  @override
  String discoverUntracked(String name) {
    return '已取消追蹤 $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible / $total 個應用程式';
  }

  @override
  String get discoverNoMatches => '沒有匹配的應用程式';

  @override
  String get discoverEmptyTitle => '來源中還沒有應用程式';

  @override
  String get discoverEmptyBody => '新增並同步官方應用程式來源後，即可瀏覽其中的應用程式。';

  @override
  String get discoverEmptyConfiguredBody => '官方來源已新增，但沒有找到應用程式。請同步後重新載入。';

  @override
  String get discoverUnavailableTitle => '無法瀏覽來源';

  @override
  String get discoverUnavailableBody => '目前連線無法列出來源中的應用程式。';

  @override
  String get discoverLoadFailed => '無法載入來源應用程式';

  @override
  String get discoverOfficialTitle => '官方應用程式來源';

  @override
  String get discoverOfficialBody =>
      '新增 UpgradeAll 官方應用程式來源（DUpdateSystem/UpgradeAll-rules）並同步。';

  @override
  String get discoverOfficialConfigured => '已新增';

  @override
  String get discoverOfficialAdd => '新增並同步';

  @override
  String get discoverOfficialSync => '同步';

  @override
  String discoverOfficialAdded(String alias) {
    return '已新增並同步 $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return '已同步 $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return '同步 $alias 失敗：$error';
  }

  @override
  String get discoverRepoSynced => '已同步';

  @override
  String get discoverRepoNotSynced => '未同步';

  @override
  String discoverRepoBranch(String branch) {
    return '分支 $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return '這個來源目前在 $actual 上，但設定為跟隨 $expected。同步即可切換。';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個應用程式',
      one: '1 個應用程式',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個應用程式無法讀取',
      one: '1 個應用程式無法讀取',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => '授權';

  @override
  String get permissionNameNetwork => '網路存取權限';

  @override
  String permissionNameNetworkHost(String host) {
    return '存取 $host 的網路權限';
  }

  @override
  String permissionNameSource(String source) {
    return '使用源 $source 的權限';
  }

  @override
  String permissionNameBridge(String bridge) {
    return '使用 $bridge 橋接的權限';
  }

  @override
  String permissionNameOther(String id) {
    return '權限 $id';
  }

  @override
  String get permissionRequiredNetwork => '需要授予網路存取權限';

  @override
  String permissionRequiredNamed(String names) {
    return '需要授予權限：$names';
  }

  @override
  String get permissionRequiredGeneric => '需要授予權限';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary，點選“授權”';
  }

  @override
  String get permissionRequiredDetailBody => '授予缺少的權限之前無法檢查該套件。確認之後才會授予。';

  @override
  String get authorizeAttention => '授權';

  @override
  String get summaryNeedsIntervention => '需要干預';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個套件需要處理',
      one: '1 個套件需要處理',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => '貼上 URL 快速填寫';

  @override
  String get autogenSupportedSources => '新增方式';

  @override
  String get autogenGithubSource => 'GitHub 專案';

  @override
  String get autogenGitlabSource => 'GitLab 專案';

  @override
  String get autogenCodebergSource => 'Codeberg 專案';

  @override
  String get autogenGiteaSource => 'Gitea / Forgejo 專案';

  @override
  String get autogenGitSource => '任意 Git 倉庫（Tag / .zip）';

  @override
  String get autogenGitSourceBody => '追蹤遠端 Git Tag 並下載 .zip 原始碼壓縮檔';

  @override
  String get autogenGiteaHost => 'Gitea / Forgejo 主機網域';

  @override
  String get autogenGitRemoteUrl => 'Git 倉庫位址';

  @override
  String get autogenGitRemoteUrlHelp =>
      '支援 https://、http://、git://、ssh:// 與 git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional => '用於綁定 SSH 金鑰的來源 ID（可選）';

  @override
  String get autogenGitIsolatedSshKeys => '此來源僅使用綁定的隔離 SSH 金鑰';

  @override
  String autogenForgeSourceBody(String forge) {
    return '追蹤在 $forge 釋出的 Android 應用程式';
  }

  @override
  String get autogenInstalledSourceTitle => '本機已安裝的應用程式';

  @override
  String get autogenInstalledSourceBody =>
      '查詢 UpgradeAll 可以持續更新的已安裝應用程式，包括來自 F-Droid 的應用程式';

  @override
  String get autogenUrlLabel => '專案 URL';

  @override
  String get autogenUrlNotMatched => '該 URL 無法匹配 GitHub 或 GitLab 專案';

  @override
  String autogenForgeFormDescription(String forge) {
    return '填寫 $forge 專案及其應用程式的 Android 套件名稱。';
  }

  @override
  String get autogenPickInstalledApp => '選擇已安裝的應用程式';

  @override
  String get autogenSearchInstalledApps => '按應用程式名或套件名稱搜尋';

  @override
  String get autogenIncludeSystemApps => '包含系統應用程式';

  @override
  String get autogenNoInstalledApps => '沒有可用的已安裝應用程式，可手動輸入套件名稱。';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge 所有者';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge 倉庫';
  }

  @override
  String get autogenCheckRepository => '檢查';

  @override
  String get autogenRepoChecking => '正在檢查…';

  @override
  String get autogenRepoExists => '倉庫存在';

  @override
  String get autogenRepoNotFound => '倉庫不存在';

  @override
  String get autogenRepoCheckNeedsInput => '請先填寫所有者和倉庫';

  @override
  String get autogenRepoCheckFailed => '無法檢查倉庫';

  @override
  String get autogenGitlabHost => 'GitLab 主機（可選，自建執行個體填寫）';

  @override
  String get autogenDisplayNameOptional => '顯示名稱（可選）';

  @override
  String get autogenPreview => '預覽';

  @override
  String get autogenInputIncomplete => '請填寫所有者、倉庫和 Android 套件名稱。';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '可新增 $candidates 個應用程式',
      one: '可新增 1 個應用程式',
      zero: '沒有可新增的應用程式',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped 個未新增',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading => '正在載入後臺檢查設定…';

  @override
  String get backgroundAndroidOnly => '定期後臺檢查和通知僅在 Android 上可用。';

  @override
  String get backgroundInterval => '檢查頻率';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '每 $hours 小時',
      one: '每小時',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => '僅在 Wi-Fi 下檢查';

  @override
  String get backgroundWifiOnlyBody => '只在不計流量的網路（如 Wi-Fi）下進行後臺檢查。';

  @override
  String get backgroundChargingOnly => '僅在充電時檢查';

  @override
  String get backgroundNotify => '發現更新時通知我';

  @override
  String get backgroundNotifyBody => '後臺檢查發現更新時顯示通知。';

  @override
  String get backgroundNotifications => '通知';

  @override
  String get backgroundNotificationsAllowed => '已允許';

  @override
  String get backgroundNotificationsBlocked => '已禁止';

  @override
  String get backgroundNotificationsAllowedBody => 'UpgradeAll 可以顯示更新和下載通知。';

  @override
  String get backgroundNotificationsBlockedBody => '通知已被禁止。後臺檢查仍會執行，但不會顯示通知。';

  @override
  String get backgroundAllow => '允許';

  @override
  String get backgroundWaiting => '等待中…';

  @override
  String get backgroundRunNow => '立即檢查';

  @override
  String get backgroundRunNowBody => '在後臺執行一次更新檢查。';

  @override
  String get backgroundRunScheduled => '已安排後臺檢查，結果會透過通知顯示。';

  @override
  String get backgroundRunUnavailable => '目前平臺不支援後臺檢查。';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked 個應用程式',
      one: '1 個應用程式',
    );
    String _temp1 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: '有 $updates 個可更新',
      one: '有 1 個可更新',
      zero: '沒有可更新的項目',
    );
    return '上次檢查：$_temp0中$_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return '上次檢查失敗：$error';
  }

  @override
  String get installMethodTitle => '應用程式安裝方式';

  @override
  String get installMethodSystem => '系統安裝器';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root 權限';

  @override
  String get installMethodSystemBody => '每次安裝時 Android 都會請你確認。';

  @override
  String get installMethodShizukuBody => '藉助 Shizuku 應用程式免確認安裝，無需 Root。';

  @override
  String get installMethodRootBody => '使用 Root 權限靜默安裝。';

  @override
  String get installShizukuNotReady => '已選擇 Shizuku 安裝，但 Shizuku 尚未就緒。';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return '已選擇 Shizuku 安裝，但 Shizuku 尚未就緒：$detail';
  }

  @override
  String get installRootNotReady =>
      '已選擇 Root 安裝，但目前無法獲得 Root 權限。在授予 Root 權限之前，安裝會失敗。';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Root 權限';

  @override
  String get installShizukuUnavailable => '目前平臺無法檢視 Shizuku 狀態。';

  @override
  String get installGrant => '授權';

  @override
  String get statusReady => '已就緒';

  @override
  String get statusPermissionRequired => '需要授權';

  @override
  String get statusPermissionDenied => '授權被拒絕';

  @override
  String get statusNotRunning => '未執行';

  @override
  String get statusAvailableLabel => '可用';

  @override
  String get statusUnavailableLabel => '不可用';

  @override
  String get shizukuReady => 'Shizuku 已就緒。';

  @override
  String get shizukuReadyRoot => 'Shizuku 已就緒（以 Root 執行）。';

  @override
  String get shizukuPermissionDenied =>
      'Shizuku 授權被拒絕，請在 Shizuku 應用程式中允許 UpgradeAll。';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku 正在執行，請授予 UpgradeAll 權限以使用 Shizuku 安裝。';

  @override
  String get shizukuNotRunning => 'Shizuku 已安裝但未執行，請啟動 Shizuku 後重試。';

  @override
  String get shizukuNotInstalled => '尚未安裝 Shizuku。';

  @override
  String get installAutoDelete => '安裝後刪除下載的檔案';

  @override
  String get installAutoDeleteBody =>
      '只會刪除 UpgradeAll 儲存在自身下載快取中的安裝檔案，並且只在安裝成功後刪除。';

  @override
  String get deviceEdit => '編輯裝置';

  @override
  String get deviceEditAction => '編輯';

  @override
  String get deviceViewPackages => '檢視應用程式';

  @override
  String get deviceAddressHelp =>
      '可填寫 host:port、tcp://host:port 或 http(s)://host:port';

  @override
  String get deviceTokenLabel => '存取密碼（可選）';

  @override
  String get deviceTokenHelp => '僅當對方裝置要求密碼時才需要填寫。會安全地儲存在本機。';

  @override
  String get deviceTestConnection => '測試連線';

  @override
  String get deviceInvalidAddress => '請輸入有效的裝置位址，例如 tcp://192.168.1.20:7420。';

  @override
  String get deviceNameRequired => '請輸入裝置名稱。';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個已追蹤的應用程式',
      one: '1 個已追蹤的應用程式',
      zero: '沒有已追蹤的應用程式',
    );
    return '已連線：$_temp0。';
  }

  @override
  String get discoverBrowse => '瀏覽來源應用程式';

  @override
  String get discoverBrowseBody => '在已新增的應用程式來源中查詢應用程式並追蹤它們。';

  @override
  String get setupPermissionsGranted => '權限已授予';

  @override
  String setupPermissionsPending(int count) {
    return '$count 項權限待授予';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個已追蹤的應用程式',
      one: '1 個已追蹤的應用程式',
      zero: '沒有已追蹤的應用程式',
    );
    return '已連線 · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return '無法連線：$reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return '無法連線 · $reason';
  }

  @override
  String get deviceUnknownError => '未知錯誤';

  @override
  String get deviceInvalidEndpointStatus => '裝置位址無效。';

  @override
  String get deviceNotTested => '尚未測試。';

  @override
  String get deviceNoPackages => '這臺裝置上沒有已追蹤的應用程式。';

  @override
  String get close => '關閉';

  @override
  String get save => '儲存';

  @override
  String get backupLocalSection => '備份到檔案';

  @override
  String get backupLocalBody =>
      '儲存你的設定、來源、自訂指令碼和已追蹤的應用程式。密碼、登入金鑰等敏感資訊儲存在本機的安全儲存中，為了安全不會包含在備份裡。';

  @override
  String get backupExport => '匯出備份';

  @override
  String get backupRestoreFile => '從檔案還原';

  @override
  String get backupNeedsService => '未連線到 UpgradeAll 服務，無法備份。';

  @override
  String get restoreNeedsService => '未連線到 UpgradeAll 服務，無法還原。';

  @override
  String get backupNothingToSave => '目前還沒有可以備份的內容。';

  @override
  String backupReadFailed(String error) {
    return '無法讀取你的設定：$error';
  }

  @override
  String get backupExportCancelled => '已取消匯出。';

  @override
  String get backupExportFailed => '匯出失敗。';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
      one: '1 個檔案',
    );
    return '備份（$_temp0）';
  }

  @override
  String get backupTextNote => '只有 Android 上可以選擇儲存檔案。請複製這段備份內容並妥善儲存。';

  @override
  String get backupPasteTitle => '貼上備份';

  @override
  String get backupPasteHint => '貼上 UpgradeAll 備份檔案的內容';

  @override
  String get continueAction => '繼續';

  @override
  String get restoreCancelled => '已取消還原。';

  @override
  String get restoreOpenFailed => '無法開啟備份檔案。';

  @override
  String get restoreConfirmTitle => '還原備份？';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
      one: '1 個檔案',
    );
    return '$source包含 $_temp0$created。\n\n還原會取代本機上對應的設定，備份中沒有的設定會保留。';
  }

  @override
  String restoreCreatedAt(String date) {
    return '（建立於 $date）';
  }

  @override
  String get restoreAction => '還原';

  @override
  String get restoreSourceFile => '該備份';

  @override
  String restoreSourceWebdav(String name) {
    return 'WebDAV 備份 $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
      one: '1 個檔案',
    );
    return '已還原 $_temp0。';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored 個檔案',
      one: '1 個檔案',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed 個失敗',
      one: '1 個失敗',
    );
    return '已還原 $_temp0，$_temp1：$details';
  }

  @override
  String get backupInvalidEmpty => '檔案是空的。';

  @override
  String get backupInvalidTooLarge => '備份檔案太大。';

  @override
  String get backupInvalidJson => '這不是有效的 UpgradeAll 備份（檔案已損壞或不是備份檔案）。';

  @override
  String get backupInvalidFormat => '這不是有效的 UpgradeAll 備份。';

  @override
  String get backupInvalidNotBackup => '這個檔案不是 UpgradeAll 備份。';

  @override
  String backupInvalidVersion(String version) {
    return '這個備份由更新版本的 UpgradeAll 建立（版本 $version），請更新 UpgradeAll 後重試。';
  }

  @override
  String get backupInvalidNoFiles => '備份中沒有檔案列表。';

  @override
  String get backupInvalidBadEntry => '備份中有損壞的內容。';

  @override
  String get backupInvalidEntryFields => '備份中有缺少路徑或內容的部分。';

  @override
  String backupInvalidPath(String path) {
    return '備份中包含不屬於 UpgradeAll 設定的檔案：$path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return '備份中 $path 出現了兩次。';
  }

  @override
  String get backupInvalidEmptyFiles => '備份中沒有任何檔案。';

  @override
  String get webdavSection => 'WebDAV（網盤儲存）';

  @override
  String get webdavUnavailable => 'WebDAV 備份僅在 Android 應用程式中可用。';

  @override
  String get webdavUrl => '伺服器位址';

  @override
  String get webdavPath => '伺服器上的資料夾（可選）';

  @override
  String get webdavFilename => '備份檔名';

  @override
  String get webdavUsername => '使用者名稱（可選）';

  @override
  String get webdavPassword => '密碼（可選）';

  @override
  String get webdavPasswordStored => '密碼已安全儲存在本機，留空則保持不變。';

  @override
  String get webdavPasswordNotStored => '會安全地儲存在本機。';

  @override
  String get webdavRemovePassword => '刪除已儲存的密碼';

  @override
  String get webdavUpload => '備份到 WebDAV';

  @override
  String get webdavRestore => '從 WebDAV 還原';

  @override
  String get webdavList => '檢視備份列表';

  @override
  String get webdavSaved => 'WebDAV 設定已儲存。';

  @override
  String get webdavPasswordRemoved => '已刪除儲存的 WebDAV 密碼。';

  @override
  String get webdavConnected => '已連線到 WebDAV 伺服器。';

  @override
  String get webdavConnectFailed => '無法連線到 WebDAV 伺服器。';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
      one: '1 個檔案',
    );
    return '備份已上傳（$_temp0）。';
  }

  @override
  String get webdavUploadFailed => '上傳到 WebDAV 失敗。';

  @override
  String get webdavDownloadFailed => '無法從 WebDAV 下載備份。';

  @override
  String get webdavListFailed => '無法獲取 WebDAV 備份列表。';

  @override
  String get webdavNoBackups => 'WebDAV 資料夾中沒有找到備份。';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到 $count 個備份，點按其中一個即可還原。',
      one: '找到 1 個備份，點按即可還原。',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => '通用更新設定';

  @override
  String get configFileMakeConfBody => '更新通道、附加選項、鏡像和代理';

  @override
  String get configFileMakeGlobals => '預設設定';

  @override
  String get configFileMakeGlobalsBody => '未修改設定時使用的內建預設值';

  @override
  String get configFileMakeDefaults => '預設設定';

  @override
  String get configFileMakeDefaultsBody => '由所選預設方案提供的設定';

  @override
  String get configFileEnv => '環境設定';

  @override
  String get configFileEnvBody => '傳遞給下載和指令碼的額外設定';

  @override
  String get configFileBashrc => '安裝指令碼';

  @override
  String get configFileBashrcBody => '在準備或安裝應用程式期間執行的指令碼';

  @override
  String get configFileEnvHook => '單個應用程式的環境指令碼';

  @override
  String get configFileEnvHookBody => '為特定應用程式修改設定的指令碼';

  @override
  String get configFilePostsync => '同步後來源指令碼';

  @override
  String get configFilePostsyncBody => '在來源同步完成後執行的指令碼';

  @override
  String get configFileRepoPostsync => '單個來源的同步後指令碼';

  @override
  String get configFileRepoPostsyncBody => '某個來源在同步完成後執行的指令碼';

  @override
  String get configFilePatch => '補丁';

  @override
  String get configFilePatchBody => '安裝前套用到應用程式上的自訂修改';

  @override
  String get configFilePackageMask => '忽略更新的應用程式';

  @override
  String get configFilePackageMaskBody => '檢查更新時會跳過的應用程式和版本';

  @override
  String get configFilePackageUnmask => '取消忽略的應用程式';

  @override
  String get configFilePackageUnmaskBody => '即使被通用規則忽略，也要重新接收更新的應用程式';

  @override
  String get configFileAcceptKeywords => '單個應用程式的更新通道';

  @override
  String get configFileAcceptKeywordsBody => '每個應用程式接受哪些釋出通道，例如測試版';

  @override
  String get configFilePackageUse => '單個應用程式的選項';

  @override
  String get configFilePackageUseBody => '只對特定應用程式生效的選項';

  @override
  String get configFilePackageEnv => '單個應用程式的設定';

  @override
  String get configFilePackageEnvBody => '只對特定應用程式使用的設定檔案';

  @override
  String get configFilePackageLicense => '單個應用程式的許可證';

  @override
  String get configFilePackageLicenseBody => '特定應用程式接受哪些許可證';

  @override
  String get configFileMirrors => '下載鏡像';

  @override
  String get configFileMirrorsBody => '備用下載伺服器';

  @override
  String get configFileWorldBody => 'UpgradeAll 負責保持更新的應用程式';

  @override
  String get configFileWorldSetsBody => '已追蹤應用程式的分組';

  @override
  String configFileSet(String name) {
    return '應用程式分組：$name';
  }

  @override
  String get configFileSetBody => '這個分組中的應用程式';

  @override
  String get configFileReposConf => '應用程式來源';

  @override
  String get configFileReposConfBody => '應用程式列表的下載來源';

  @override
  String get configFilePermissions => '來源權限';

  @override
  String get configFilePermissionsBody => '你已允許來源和指令碼使用的權限';

  @override
  String get configFileOther => '其他設定檔案';

  @override
  String get configKeywordStable => '正式版';

  @override
  String get configKeywordBeta => '測試版';

  @override
  String get configKeywordPrerelease => '預覽版';

  @override
  String get configKeywordAll => '所有通道';

  @override
  String get configFeatureUserpriv => '以受限權限執行構建';

  @override
  String get configFeatureTest => '構建時執行應用程式測試';

  @override
  String get configFeatureUnknownWarn => '遇到未知選項時提醒';

  @override
  String get hookPhasePkgPretend => '安裝前檢查時';

  @override
  String get hookPhasePkgSetup => '準備安裝前';

  @override
  String get hookPhasePkgNofetch => '缺少下載檔案時';

  @override
  String get hookPhaseSrcUnpack => '解壓時';

  @override
  String get hookPhaseSrcPrepare => '準備檔案時';

  @override
  String get hookPhaseSrcInstall => '安裝檔案時';

  @override
  String get hookPhasePkgPreinst => '即將安裝前';

  @override
  String get hookPhasePkgPostinst => '安裝完成後';

  @override
  String get hookPhasePostsync => '同步來源後';

  @override
  String get hookPhaseRepoPostsync => '同步某個來源後';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個錯誤',
      one: '1 個錯誤',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => '錯誤';

  @override
  String get diagSeverityWarning => '警告';

  @override
  String get diagSeverityInfo => '提示';

  @override
  String diagPosition(int line, int column) {
    return '第 $line 行，第 $column 列';
  }

  @override
  String get configMessageUnknown => 'UpgradeAll 報告這個檔案存在問題。';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription => '接受哪些釋出通道，例如正式版、測試版或預覽版。';

  @override
  String get cfgMsgConfigAcceptLicenseDescription => '接受哪些許可證。';

  @override
  String get cfgMsgConfigDistdirDescription => '存放下載檔案的資料夾。';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription => '安裝時使用的預設選項。';

  @override
  String get cfgMsgConfigFeaturesDescription => '改變安裝和構建方式的附加選項。';

  @override
  String get cfgMsgConfigFeaturesTestDescription => '構建時執行應用程式測試。';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      '遇到無法識別的選項時發出提醒。';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription => '為了安全，以受限權限執行構建。';

  @override
  String get cfgMsgConfigGentooMirrorsDescription => '用於下載的備用伺服器。';

  @override
  String get cfgMsgConfigMakeoptsDescription => '可以同時進行的任務數量。';

  @override
  String get cfgMsgConfigNotesDescription => '附加在已追蹤應用程式上的個人備註。';

  @override
  String get cfgMsgConfigPortageLogdirDescription => '存放構建日誌的資料夾。';

  @override
  String get cfgMsgConfigPortageTmpdirDescription => '構建時存放臨時檔案的資料夾。';

  @override
  String get cfgMsgConfigReposConfPriorityDescription => '來源內容重複時，優先順序高的來源優先。';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      '僅在來源確實有變化時才執行同步後指令碼。';

  @override
  String get cfgMsgConfigTagsDescription => '給已追蹤應用程式新增的標籤。';

  @override
  String get cfgMsgConfigUseDescription => '要開啟或關閉的可選功能。';

  @override
  String get cfgMsgConfigUseOrderDescription => '功能設定的生效順序。';

  @override
  String get cfgMsgHookApiEapplyUserDescription => '把你的補丁應用程式到應用程式上。';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription => '供指令碼使用的內建輔助函式。';

  @override
  String get cfgMsgHookCtxAbortDescription => '中止目前操作。';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription => '從網址下載內容。';

  @override
  String get cfgMsgHookCtxLogDescription => '向活動日誌寫入一條訊息。';

  @override
  String get cfgMsgHookCtxWorkDirDescription => '指令碼目前工作的資料夾。';

  @override
  String get cfgMsgHookDisabledMarkerDescription => '表示某個指令碼步驟已關閉。';

  @override
  String get cfgMsgWorldPinVersionDescription => '你手動填寫的、用於比對更新的版本號。';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      '下載失敗後自動重試的次數。';

  @override
  String get cfgMsgConfigDownloadResumeDescription => '下載中斷後繼續下載，而不是重新開始。';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription => '下載失敗後等待多久再重試。';

  @override
  String get cfgMsgConfigFetchcommandDescription => '用於下載檔案的自訂命令。';

  @override
  String get cfgMsgConfigResumecommandDescription => '用於繼續中斷下載的自訂命令。';

  @override
  String get cfgMsgConfigHttpProxyDescription => 'HTTP 下載使用的代理伺服器。';

  @override
  String get cfgMsgConfigHttpsProxyDescription => 'HTTPS 下載使用的代理伺服器。';

  @override
  String get cfgMsgConfigMirrorsDescription => '備用下載伺服器。';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription => '特定應用程式接受的釋出通道。';

  @override
  String get cfgMsgConfigPackageEnvDescription => '特定應用程式使用的設定。';

  @override
  String get cfgMsgConfigPackageLicenseDescription => '特定應用程式接受的許可證。';

  @override
  String get cfgMsgConfigPackageMaskDescription => '檢查更新時忽略的應用程式和版本。';

  @override
  String get cfgMsgConfigPackageUnmaskDescription => '重新接收更新的應用程式。';

  @override
  String get cfgMsgConfigPackageUseDescription => '特定應用程式的選項。';

  @override
  String get cfgMsgConfigPermissionsDescription => '允許來源和指令碼使用的權限。';

  @override
  String get cfgMsgConfigReposConfDescription => 'UpgradeAll 下載應用程式列表的來源。';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      '這個來源使用了只能以文字方式編輯的額外設定。';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => '一個是/否設定。';

  @override
  String get cfgMsgConfigSetsDescription => '已追蹤應用程式的命名分組。';

  @override
  String get cfgMsgConfigWorldDescription => 'UpgradeAll 負責保持更新的應用程式。';

  @override
  String get cfgMsgConfigWorldSetsDescription => '已追蹤應用程式的分組。';

  @override
  String get cfgMsgConfigAdvanced => '這個檔案已被手動修改過。';

  @override
  String get cfgMsgConfigAdvancedMember => '這個資料夾中有檔案被手動修改過。';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook => '指令碼始終以文字方式編輯。';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch => '補丁始終以文字方式編輯。';

  @override
  String get cfgMsgConfigConflict => '這個檔案已在別處被修改，請先重新載入再儲存。';

  @override
  String get cfgMsgConfigFeatureUnknown => '無法識別這個選項。';

  @override
  String get cfgMsgConfigFeatureUserprivForced => '以受限權限執行構建始終開啟。';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked => '以受限權限執行構建始終開啟。';

  @override
  String get cfgMsgConfigFormatVerificationFailed => '無法安全地整理檔案格式，因此沒有修改檔案。';

  @override
  String get cfgMsgConfigInvalid => '這個設定無效。';

  @override
  String get cfgMsgConfigInvalidMakeopts => '請輸入並行任務數量，例如 4。';

  @override
  String get cfgMsgConfigInvalidParams => '請求無效。';

  @override
  String get cfgMsgConfigInvalidPath => '這個檔案位置無效。';

  @override
  String get cfgMsgConfigInvalidValueType => '這個值的型別不正確。';

  @override
  String get cfgMsgConfigIoError => '無法讀取或寫入檔案。';

  @override
  String get cfgMsgConfigLuaDisabled => '指令碼設定已關閉。';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate => '超過滑塊上限的值會原樣保留。';

  @override
  String get cfgMsgConfigMissingPackageEnv => '某個應用程式使用的設定檔案不存在。';

  @override
  String get cfgMsgConfigPackageEnvUnreadable => '無法讀取某個應用程式使用的設定檔案。';

  @override
  String get cfgMsgConfigParseError => '檔案中有無法理解的內容。';

  @override
  String get cfgMsgConfigReadonlyFile => '這個檔案不能修改。';

  @override
  String get cfgMsgConfigReadonlyVariable => '這個設定不能修改。';

  @override
  String get cfgMsgConfigSymlinkRejected => '這裡不允許使用指向其他檔案的連結。';

  @override
  String get cfgMsgConfigSyntaxError => '檔案中有書寫錯誤。';

  @override
  String get cfgMsgConfigTextStateInvalid => '這個列表中有無法識別的內容。';

  @override
  String get cfgMsgConfigUnexpectedAssignment => '這裡出現了意外的設定。';

  @override
  String get cfgMsgConfigUnexpectedExpression => '這裡出現了意外的內容。';

  @override
  String get cfgMsgConfigUnexpectedFileKind => '這個檔案不是預期的型別。';

  @override
  String get cfgMsgConfigUnexpectedSemicolon => '這裡出現了多餘的分號。';

  @override
  String get cfgMsgConfigUnexpectedStatement => '這裡出現了意外的指令。';

  @override
  String get cfgMsgConfigUnexpectedTarget => '這一項指向了意料之外的內容。';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute => '無法識別這個來源設定。';

  @override
  String get cfgMsgConfigUnknownVariable => '無法識別這個設定。';

  @override
  String get cfgMsgConfigUnsupportedPath => '不支援這個檔案。';

  @override
  String get diagPermissionNetwork => '這個應用程式需要聯網才能檢查更新，請為它的來源授予聯網權限。';

  @override
  String get diagPermissionGeneric => '這個應用程式需要一項尚未授予的權限。';

  @override
  String get diagSourceNotFound => '更新來源中找不到這個應用程式。';

  @override
  String get diagSourceHttpError => '無法存取更新來源，或來源返回了錯誤。';

  @override
  String get diagGeneric => 'UpgradeAll 在檢查這個應用程式時發現了問題。';

  @override
  String get channelStable => '正式版';

  @override
  String get channelBeta => '測試版';

  @override
  String get channelPrerelease => '預覽版';

  @override
  String get severityCritical => '嚴重';

  @override
  String get severityHigh => '高';

  @override
  String get severityMedium => '中';

  @override
  String get severityLow => '低';

  @override
  String get logLevelTrace => '追蹤';

  @override
  String get logLevelDebug => '除錯';

  @override
  String get logLevelInfo => '資訊';

  @override
  String get logLevelWarn => '警告';

  @override
  String get logLevelError => '錯誤';

  @override
  String get autogenTitle => '自動新增應用程式';

  @override
  String get autogenPreviewInstalled => '查詢本機應用程式';

  @override
  String get autogenRefreshFdroid => '重新整理 F-Droid 目錄';

  @override
  String get autogenPreviewFdroid => '與 F-Droid 匹配';

  @override
  String get autogenBridgeUnavailable => '目前連線無法自動生成應用程式。';

  @override
  String get autogenWorking => '處理中…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'F-Droid 應用程式列表（$source）：$apps 個應用程式，$releases 個版本';
  }

  @override
  String autogenCacheKey(String key) {
    return '已儲存的目錄：$key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return '檢查了 $seen 個應用程式，保留 $returned 個，跳過 $system 個系統應用程式和 UpgradeAll 自身（$self 個）';
  }

  @override
  String get autogenCandidates => '可以新增';

  @override
  String get autogenSkipped => '已跳過';

  @override
  String get autogenDiagnostics => '問題';

  @override
  String get autogenGithubSection => '從 GitHub 倉庫新增';

  @override
  String get autogenGithubOwner => 'GitHub 所有者';

  @override
  String get autogenGithubRepo => 'GitHub 倉庫';

  @override
  String get autogenAndroidPackage => 'Android 套件名稱';

  @override
  String get autogenDisplayName => '顯示名稱（可選）';

  @override
  String get autogenPreviewGithub => '預覽 GitHub 應用程式';

  @override
  String get autogenGithubIncomplete => '請填寫所有者、來源和 Android 套件名稱。';

  @override
  String get autogenFailed => '無法生成應用程式。';

  @override
  String get autogenConfirmTitle => '新增這些應用程式？';

  @override
  String autogenTargetRepo(String repo) {
    return '儲存到：$repo';
  }

  @override
  String get apply => '新增';

  @override
  String get setupInstalledTitle => '設定已安裝的應用程式';

  @override
  String setupPreviewUnavailable(String error) {
    return '無法載入已安裝應用程式列表：$error';
  }

  @override
  String setupApplyFailed(String error) {
    return '無法儲存你的選擇：$error';
  }

  @override
  String get setupInstalledFallback => '本機已安裝';

  @override
  String get setupTrackSelected => '追蹤所選應用程式';

  @override
  String get setupApplying => '正在儲存…';

  @override
  String get migrationTitle => '從舊版匯入';

  @override
  String get migrationFailed => '從舊版匯入失敗';

  @override
  String get migrationPreparing => '正在準備舊版應用程式資料庫';

  @override
  String get migrationNoDatabase => '沒有找到舊版資料';

  @override
  String get migrationAlreadyDone => '舊版資料已經匯入過了';

  @override
  String migrationImported(int count) {
    return '已從舊版匯入 $count 條記錄';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '匯入後共有 $count 個已追蹤的應用程式';
  }

  @override
  String migrationMissingDefinition(String id) {
    return '找不到 $id 的應用程式資訊';
  }

  @override
  String get migrationStart => '開始匯入';

  @override
  String get migrationRunning => '正在匯入…';

  @override
  String get migrationBridgeUnavailable => '目前連線無法從舊版匯入。';

  @override
  String get migrationReady => '匯入你在 UpgradeAll 0.x 中追蹤的應用程式。';

  @override
  String get migrationReports => '匯入結果';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • 已匯入 $count 條';
  }

  @override
  String migrationWarning(String message) {
    return '提示：$message';
  }

  @override
  String get taskInstallAndroidOnly => '只能在 Android 應用程式中安裝。';

  @override
  String get taskInstalling => '正在安裝…';

  @override
  String get taskChooseSaveLocation => '選擇儲存位置…';

  @override
  String get taskOpening => '正在開啟…';

  @override
  String get taskMoreInstallOptions => '更多安裝選項';

  @override
  String get taskSaveTo => '儲存到…';

  @override
  String get taskOpenWith => '用其他應用程式開啟';

  @override
  String get taskWorking => '處理中…';

  @override
  String get taskInstall => '安裝';

  @override
  String get taskSaved => '已儲存到所選位置。';

  @override
  String get taskModuleInstalled => '模組已安裝，重啟裝置後生效。';

  @override
  String get taskInstalled => '安裝成功。';

  @override
  String get taskOpened => '已用其他應用程式開啟。';

  @override
  String get taskSaveCancelled => '已取消儲存。';

  @override
  String get taskInstallCancelled => '已取消安裝。';

  @override
  String get taskSaveFailed => '儲存失敗';

  @override
  String get taskOpenFailed => '開啟失敗';

  @override
  String get taskInstallFailed => '安裝失敗';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix：$detail';
  }

  @override
  String get show => '顯示';

  @override
  String get hide => '隱藏';

  @override
  String get serverUnreachable => '無法連線伺服器，請檢查網路連線後重試。';

  @override
  String get errorDetailHidden => '請稍後重試。';

  @override
  String get autogenSkipDuplicate => '這個應用程式在列表中重複出現了。';

  @override
  String get discoverInvalidReason => '無法讀取這個應用程式的資訊。';

  @override
  String get setupCapCheckUpdates => '檢查更新';

  @override
  String get setupCapDownload => '下載';

  @override
  String get setupCapDownloadFree => '下載免費應用程式';

  @override
  String get setupCapDownloadPaid => '下載付費應用程式';

  @override
  String get setupCapVersionHistory => '檢視歷史版本';

  @override
  String get setupCapHigherRateLimit => '存取次數限制更寬鬆';

  @override
  String get setupCapPrivateProjects => '存取私有專案';

  @override
  String get setupCapInstalledVersion => '讀取已安裝的版本';

  @override
  String get setupCapInstallModule => '安裝模組';

  @override
  String get setupModeAnonymous => '不登入';

  @override
  String get setupModeAccount => '已用帳號登入';

  @override
  String get setupModeToken => '存取金鑰';

  @override
  String get setupModeCookie => '瀏覽器登入資訊';

  @override
  String get setupModeWebLogin => '網頁登入';

  @override
  String get setupModeDispenser => '共享登入服務';

  @override
  String get setupModeRoot => '使用 root 權限';

  @override
  String get setupModeFallback => '備用登入方式';

  @override
  String get setupPrefDispenserUrl => '共享登入服務位址';

  @override
  String get autogenSourceCache => '已儲存的副本';

  @override
  String get autogenSourceRefreshed => '剛剛更新';

  @override
  String get autogenSourceStale => '較早儲存的副本';

  @override
  String get diagNotCheckedYet => '尚未檢查更新';

  @override
  String get summaryNoTrackedApps => '還沒有追蹤任何應用程式';

  @override
  String get diagnosticDetails => '詳細資訊';

  @override
  String get diagnosticCopyDetails => '複製詳細資訊';

  @override
  String get backupTitle => '備份與還原';

  @override
  String get backupEntryBody => '把設定和已追蹤的應用程式儲存到檔案或 WebDAV 伺服器，或從備份中還原';

  @override
  String get permissionsTitle => '權限管理';

  @override
  String permissionsSummaryPending(int count) {
    return '$count 項待授權';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return '已授權 $count 項';
  }

  @override
  String get permissionsSummaryNone => '沒有需要授權的專案';

  @override
  String get permissionsIntro => '來源和應用程式指令碼在聯網或執行前會先徵求你的同意，只允許你信任的專案。';

  @override
  String get permissionsScriptsSection => '應用程式指令碼';

  @override
  String get permissionsSourcesSection => '來源';

  @override
  String get permissionAllowNetworkBody =>
      '允許應用程式內的更新指令碼存取網際網路。未允許時，這些應用程式無法檢查新版本。';

  @override
  String permissionConnectHost(String host) {
    return '連線 $host';
  }

  @override
  String permissionUseSource(String name) {
    return '使用 $name 來源';
  }

  @override
  String permissionInstallPackage(String package) {
    return '安裝 $package';
  }

  @override
  String get permissionHookPostsync => '同步後執行指令碼';

  @override
  String get permissionHookRepoPostsync => '同步後執行倉庫指令碼';

  @override
  String permissionBridge(String name) {
    return '使用 $name 連線';
  }

  @override
  String get permissionGrantAction => '允許';

  @override
  String get permissionsEmpty => '目前沒有請求任何權限。';

  @override
  String devicesCount(int count) {
    return '$count 臺裝置';
  }

  @override
  String get settingsBackgroundNotifications => '後臺檢查與通知';

  @override
  String get settingsInstallation => '安裝方式';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · 每 $hours 小時';
  }

  @override
  String get backgroundSummaryOn => '已開啟';

  @override
  String get backgroundSummaryOff => '已關閉';

  @override
  String get backgroundSummaryAndroidOnly => '僅 Android 可用';

  @override
  String get installerSystemName => '系統安裝器';

  @override
  String get installerShizukuName => 'Shizuku 安裝器';

  @override
  String get installerRootName => 'Root 權限安裝';

  @override
  String get permissionBannerGranted => '已允許聯網';

  @override
  String get permissionBannerManage => '點按以管理權限';

  @override
  String get errorGeneric => '出了點問題，請重試。';

  @override
  String errorRepositoryNotSynced(String repo) {
    return '倉庫 $repo 還沒有同步。請先在“發現應用程式”中同步，然後再試。';
  }

  @override
  String get errorRepositoryNotSyncedUnknown => '有倉庫還沒有同步。請先在“發現應用程式”中同步，然後再試。';

  @override
  String get errorRepoSyncGitUnavailable => '無法下載倉庫，因為此裝置上沒有可用的 Git。';

  @override
  String get errorNetworkFailed => '無法連線網路。請檢查網路後重試。';

  @override
  String get errorGithubRateLimited =>
      '已觸發 GitHub 存取頻率限制。請在“來源”中設定 GitHub 令牌或稍後再試。';

  @override
  String get errorSourceAuthRequired => '更新來源需要身份驗證，請在“來源”中檢查帳號或令牌設定。';

  @override
  String get errorInvalidProxy => '設定的 HTTP 代理位址無效，請檢查代理設定。';

  @override
  String get errorTlsFailed => '安全連線（TLS/證書）失敗，請檢查網路、系統時間或 TLS 證書設定。';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return '同步 $alias 失敗。$error';
  }

  @override
  String get discoverSyncFailedUnknown => '同步沒有完成，因此沒有下載到應用程式。請重試。';

  @override
  String get autogenApply => '新增列出的全部應用程式';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已新增 $count 個應用程式',
      one: '已新增 1 個應用程式',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => '將新增的應用程式：';

  @override
  String get autogenApplyAction => '新增';

  @override
  String autogenSkipCovered(String repo) {
    return '$repo 已提供此應用程式，可以直接追蹤它。';
  }

  @override
  String get autogenSkipCoveredUnknown => '其他來源已提供此應用程式，可以直接追蹤它。';

  @override
  String get autogenSkipOther => '已跳過';

  @override
  String get autogenOpenExisting => '開啟';

  @override
  String get autogenTrackFailed => '無法追蹤此應用程式，請重試。';

  @override
  String get fdroidRefreshNeedsPermission =>
      '重新整理 F-Droid 目錄需要允許使用 F-Droid 並連線 f-droid.org。';

  @override
  String get autogenCandidatesTitle => '可新增的應用程式';

  @override
  String get webSignInTitle => '登入 UpgradeAll';

  @override
  String get webSignInBody => '請輸入此伺服器上設定的存取令牌。';

  @override
  String get webSignInTokenLabel => '存取令牌';

  @override
  String get webSignInTokenHint => '貼上伺服器令牌';

  @override
  String get webSignInTokenRequired => '請輸入伺服器存取令牌。';

  @override
  String get webSignInAction => '登入';

  @override
  String get webSignOutAction => '退出登入';

  @override
  String get statusUnknown => '未知';

  @override
  String get statusUnknownLine => '已安裝版本未知';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return '最新 $latest · 已安裝版本未知';
  }

  @override
  String get sectionStatusUnknown => '狀態未知';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個套件狀態未知',
      one: '1 個套件狀態未知',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => '正在顯示已儲存的資料';

  @override
  String webStaleDataBody(String error) {
    return '無法從伺服器重新整理，點按重試。$error';
  }

  @override
  String get webRetryAction => '重試';

  @override
  String get webSignInUnauthorized => '令牌不正確，請核對伺服器上設定的存取令牌。';

  @override
  String get webSignInForbidden => '伺服器不允許從目前網路位址存取。';

  @override
  String get backupConfirmTitle => '還原備份？';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source包含 $count 個檔案$created。\n\n還原會覆蓋此裝置上對應的設定檔案。備份中沒有的檔案會保留。';
  }

  @override
  String backupConfirmCreated(String date) {
    return '（建立於 $date）';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return '本機或自動生成的套件檔案：$count 個';
  }

  @override
  String get backupConfirmScriptsWarning => '注意：此備份包含可以在 UpgradeAll 中執行的指令碼：';

  @override
  String backupConfirmPermissions(int count) {
    return '備份中的權限授予（$count 項）：';
  }

  @override
  String get backupConfirmRestorePermissions => '同時還原這些權限授予';

  @override
  String get backupCancel => '取消';

  @override
  String get backupRestoreAction => '還原';

  @override
  String get backupSourceDefault => '備份';

  @override
  String backupWarningsTitle(int count) {
    return '提示（$count 條）：';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
      one: '1 個檔案',
    );
    return '已還原 $_temp0。';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return '已還原 $count 個檔案。已跳過：$skipped。';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個檔案',
      one: '1 個檔案',
    );
    return '備份已儲存（$_temp0）。';
  }

  @override
  String backupTooLarge(int limit) {
    return '備份太大，無法儲存或還原（上限 $limit MB）。';
  }

  @override
  String get backupPermissionsNotRestored => '未還原備份中的權限授予，此裝置上現有的權限保持不變。';

  @override
  String get backupFilePermissions => '權限授予';

  @override
  String get backupFileSources => '來源設定';

  @override
  String get backupFileTrackedApps => '已追蹤的應用程式';

  @override
  String backupWarningItem(String file, String message) {
    return '$file：$message';
  }

  @override
  String get backupKeptCredentials => '已保留此裝置上現有的登入憑據。';

  @override
  String get backupRemovedCredentials => '備份不包含機密資訊，已移除登入憑據。還原後可能需要重新填寫。';

  @override
  String get backupPossibleSecret => '此檔案可能包含機密存取令牌。請勿公開此備份，並將令牌移至安全儲存。';

  @override
  String get backupPortableSources => '已調整來源的儲存位置，以便在其他裝置上使用此備份。';

  @override
  String get backupSkippedLink => '未備份此指向其他檔案或資料夾的連結。';

  @override
  String get backupSkippedBinary => '此檔案不是文字檔案，因此未備份。';

  @override
  String get backupWarningUnknown => '此備份的部分內容出現問題，請檢查備份和還原後的設定。';

  @override
  String get backupUnknownDate => '日期未知';

  @override
  String backupDateTime(String date, String time) {
    return '$date $time';
  }

  @override
  String get backupListSeparator => '、';

  @override
  String get backupSentenceSeparator => '';

  @override
  String get taskInstallUnverifiedTitle => '確認安裝未校驗的 APK';

  @override
  String get taskInstallUnverifiedBody =>
      '此 APK 沒有可供驗證的校驗值，且未能確認透過 HTTPS 下載。僅在信任該來源時繼續安裝。';

  @override
  String get taskInstallUnverifiedConfirm => '仍要安裝';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      '此 APK 沒有校驗值且未確認透過 HTTPS 下載，需要你確認後才能安裝。';

  @override
  String get taskInstallErrorPlanMissing => '此下載無法直接安裝，請使用“用其他應用程式開啟”或“儲存到…”。';

  @override
  String get taskInstallErrorSha256Mismatch => '已下載檔案校驗失敗，請重新下載。';

  @override
  String get taskInstallErrorArtifactMissing => '已下載的檔案已不存在，請重新下載。';

  @override
  String get taskInstallErrorArtifactChanged => '檔案在下載後發生了變化，請重新下載。';

  @override
  String get taskInstallErrorTaskNotReady => '此下載已不再等待安裝。';

  @override
  String get taskInstallErrorPermissionRequired =>
      '請在系統設定中允許 UpgradeAll 安裝未知應用程式，然後重試。';

  @override
  String get taskInstallErrorPackageMismatch => '此 APK 的套件名稱與追蹤的應用程式不匹配，已阻止安裝。';

  @override
  String get taskInstallErrorInvalidArtifact => '已下載的檔案不是有效的 APK 安裝包。';

  @override
  String get taskInstallErrorNoHandler => '裝置上沒有可以開啟此檔案的應用程式。';

  @override
  String get taskInstallErrorRootUnavailable => '無法獲取 Root 權限，請在設定中選擇其他安裝方式。';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku 不可用或未授權，請開啟 Shizuku 或在設定中選擇其他安裝方式。';

  @override
  String get taskOpenWithoutPlanTitle => '用其他應用程式開啟？';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll 無法直接安裝此檔案。你可以嘗試用其他應用程式開啟它。僅在信任該來源時繼續。';

  @override
  String get taskOpenWithoutPlanConfirm => '用其他應用程式開啟';

  @override
  String get taskOpenCancelled => '已取消開啟。';

  @override
  String get taskInstallPermissionTitle => '允許 UpgradeAll 安裝應用程式';

  @override
  String get taskInstallPermissionBody =>
      'UpgradeAll 需要獲得 Android 的允許才能安裝應用程式。請開啟設定並開啟“允許來自此來源的應用程式”。返回後會繼續安裝。';

  @override
  String get taskInstallOpenPermissionSettings => '開啟設定';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll 仍未被允許安裝應用程式。你可以再次開啟設定，或儲存此檔案。';

  @override
  String get taskInstallPermissionSettingsFailed =>
      '無法開啟 Android 設定。請在系統設定中允許 UpgradeAll 安裝未知應用程式，然後重試。';

  @override
  String get setupReviewPermissions => '檢視權限';

  @override
  String get downloadAction => '下載';

  @override
  String updateCheckReadyToDownload(String version) {
    return '已偵測到最新版本 $version，可點選下載';
  }

  @override
  String get updateCheckDownloadReady => '已準備好下載更新';

  @override
  String get updateCheckUpToDate => '已是最新版本';

  @override
  String get updateCheckNoCandidates => '暫未找到可下載的版本';

  @override
  String permissionsRequiredCount(int count) {
    return '需要授予 $count 項權限';
  }

  @override
  String get submittedTask => '已加入任務列表。';

  @override
  String get permissionsGranted => '權限已允許';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return '有 $failed/$total 個應用程式檢查失敗。$detail';
  }

  @override
  String get installAvailability => '其他安裝方式';

  @override
  String get httpTimeoutTitle => '請求逾時';

  @override
  String get httpTimeoutBody => '等待來源回應的最長時間。網路較慢時可以調到 60 秒。';

  @override
  String get httpTimeoutUnit => '秒';

  @override
  String get httpTimeoutInvalid => '至少為 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get sourcesAccess => '權限與裝置';

  @override
  String get webdavSaveFailed => '無法儲存 WebDAV 設定。';

  @override
  String get webSignInUnreachable => '無法連線伺服器，請確認它正在執行後重試。';

  @override
  String get autogenPasteUrlBody => '用 GitHub 或 GitLab 連結自動填寫表單';

  @override
  String get addPackageUnknownBody => '請檢查連結，或用下面的其他方式新增。';

  @override
  String get settingsNetworkTls => '服務、網路與 TLS';

  @override
  String get settingsNetworkTlsBody => '證書信任順序、自訂 CA 證書與本機 RPC 服務';

  @override
  String get networkTlsTitle => '服務、網路與 TLS';

  @override
  String get tlsSectionTitle => 'TLS 與證書';

  @override
  String get tlsPriorityTitle => '證書信任順序';

  @override
  String get tlsPriorityBody => '選擇優先信任系統證書庫（含使用者/企業自籤 CA），還是優先信任內建根證書。';

  @override
  String get tlsPrioritySystem => '系統證書優先';

  @override
  String get tlsPriorityBuiltin => '內建根證書優先';

  @override
  String get tlsExtraCaTitle => '自訂 CA 證書';

  @override
  String get tlsExtraCaBody => '新增用於 HTTPS 驗證的 PEM 或 DER 證書檔案路徑。';

  @override
  String get tlsExtraCaEmpty => '尚未設定自訂 CA 證書。';

  @override
  String get tlsExtraCaAdd => '新增證書路徑';

  @override
  String get tlsExtraCaAddTitle => '新增自訂 CA 證書';

  @override
  String get tlsExtraCaPathLabel => '證書檔案路徑';

  @override
  String get tlsExtraCaPathHint => '例如 /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid => '請輸入有效的證書檔案路徑。';

  @override
  String get tlsSaveAction => '儲存 TLS 設定';

  @override
  String get tlsSaved => 'TLS 設定已儲存。';

  @override
  String get serverSectionTitle => '本機 RPC 服務';

  @override
  String get serverUnavailableNote => '僅在連線本機 getter 執行個體時可設定本機 RPC 服務。';

  @override
  String serverStatusRunning(String address) {
    return '正在執行：$address';
  }

  @override
  String get serverStatusStopped => '未執行';

  @override
  String get serverStartAction => '啟動';

  @override
  String get serverStopAction => '停止';

  @override
  String get serverExposeTitle => '向區域網暴露服務';

  @override
  String get serverExposeBody => '監聽所有網路介面（0.0.0.0），而不僅限於本機存取。';

  @override
  String get serverAdvancedToggle => '進階位址與存取令牌';

  @override
  String get serverBindLabel => '監聽位址（可選）';

  @override
  String get serverBindHint => '127.0.0.1:7420 或 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      '請輸入有效的 host:port 位址（例如 127.0.0.1:7420 或 [::1]:7420）。';

  @override
  String get serverTokenLabel => '共享存取令牌（可選）';

  @override
  String get serverTokenHint => '留空以保留目前令牌';

  @override
  String get serverTokenConfigured => '已設定共享存取令牌。';

  @override
  String get serverTokenClear => '清除令牌';

  @override
  String get serverAllowlistTitle => '啟用 IP 白名單';

  @override
  String get serverAllowlistBody => '僅允許列表中的 IP 位址或 CIDR 網段連線 RPC 服務。';

  @override
  String get serverAllowlistEmpty => '尚未新增允許的 IP。';

  @override
  String get serverAllowlistAdd => '新增 IP 或網段';

  @override
  String get serverAllowlistAddTitle => '新增允許的 IP 或 CIDR';

  @override
  String get serverAllowlistInputLabel => 'IP 位址或 CIDR 網段';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 或 10.0.0.5';

  @override
  String get serverAllowlistInvalid => '請輸入有效的 IPv4/IPv6 位址或 CIDR 網段。';

  @override
  String get serverSaveAction => '儲存服務設定';

  @override
  String get serverSaved => '服務設定已儲存。';

  @override
  String get serverSavedRestartNote => '服務設定已儲存，重啟服務後生效。';

  @override
  String get backupConfirmPreferences => '包含應用程式偏好設定（主題、語言、請求逾時），不包含任何密碼或令牌。';

  @override
  String get backupReplaceModeTitle => '覆蓋現有設定';

  @override
  String get backupReplaceModeBody => '會刪除本機多餘且不在備份中的設定檔案。預設關閉以安全合併。';

  @override
  String get backupReplaceConfirmTitle => '確認覆蓋現有設定？';

  @override
  String get backupReplaceConfirmBody =>
      '開啟覆蓋模式將刪除備份中不存在的本機設定檔案，密碼和令牌不受影響。確定繼續嗎？';

  @override
  String get backupReplaceConfirmAction => '覆蓋並還原';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已移除 $count 個多餘的檔案。',
      one: '已移除 1 個多餘的檔案。',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored => '應用程式偏好設定已還原。';

  @override
  String get webdavDesktopPasswordNote =>
      '桌面端 WebDAV 密碼僅在本次執行期間儲存在記憶體中，絕不會寫入備份檔案。';

  @override
  String get backupConfirmOtherPermission => '其他權限';

  @override
  String get readyToInstall => '待安裝';

  @override
  String get abiMismatchTitle => '安裝包架構不匹配';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return '目前安裝的 UpgradeAll 不包含適用於此裝置架構的 getter 庫。裝置架構：$abi（支援的架構：$abis）。請下載適用於 $abi 的 UpgradeAll APK，或下載 universal 通用包。';
  }

  @override
  String abiMismatchLinux(String arch) {
    return '目前安裝的 UpgradeAll 與此裝置的架構不一致，getter 無法啟動。裝置架構：$arch。請下載 UpgradeAll-$arch.AppImage。';
  }

  @override
  String get discoverAppsAction => '探索應用程式';

  @override
  String get sourcesManagementTooltip => '管理來源';

  @override
  String get libraryLastCheckedJustNow => '上次檢查：剛剛';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return '上次檢查：$minutes 分鐘前';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return '上次檢查：$hours 小時前';
  }

  @override
  String get libraryLastCheckedNotYet => '尚未檢查更新';

  @override
  String libraryInProgressHeader(int count) {
    return '進行中 - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個可用更新',
      one: '1 個可用更新',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return '已是最新 - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return '應用程式 - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return '最近任務 - $count';
  }

  @override
  String get librarySortName => '排序：名稱';

  @override
  String get librarySortStatus => '排序：狀態';

  @override
  String get librarySortSource => '排序：來源';

  @override
  String get discoverSearchOrPasteHint =>
      '搜尋應用程式，或貼上 GitHub / GitLab / F-Droid 連結';

  @override
  String get discoverDirectAddTitle => '從貼上的連結或座標直接新增';

  @override
  String get discoverDirectAddAction => '立即新增';

  @override
  String get discoverScanInstalledApps => '掃描已安裝應用程式';

  @override
  String get discoverStarredTitle => '星標儲存庫';

  @override
  String get discoverStarredEmpty => '尚無星標儲存庫。';

  @override
  String get discoverStarredLoadMore => '載入更多';

  @override
  String get discoverStarredAdded => '已新增';

  @override
  String get discoverStarredAdd => '新增';

  @override
  String discoverBindPatTitle(String provider) {
    return '綁定 $provider 帳號（PAT）';
  }

  @override
  String get discoverBindPatBody => '綁定唯讀個人存取權杖（PAT）即可瀏覽你的星標儲存庫，並提升 API 速率配額。';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return '已儲存的權杖遭 $provider 拒絕，請重新綁定有效的唯讀 PAT。';
  }

  @override
  String get discoverBindPatButton => '綁定 PAT';

  @override
  String get discoverChangePatButton => '更換 PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return '前往 $provider 建立唯讀權杖';
  }

  @override
  String get discoverPatFieldLabel => '個人存取權杖（PAT）';

  @override
  String get discoverGitlabHostLabel => 'GitLab 網址（選填）';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return '已儲存 $provider 權杖';
  }

  @override
  String get tokenScopesCheckButton => '檢視權限';

  @override
  String tokenScopesDialogTitle(String provider) {
    return '$provider 權杖權限';
  }

  @override
  String get tokenScopesInfoTooltip => '顯示原始權限 ID';

  @override
  String get tokenScopesRawIdsHeader => '原始權限 ID';

  @override
  String get tokenScopesAccountLabel => '帳號';

  @override
  String get tokenScopesTokenNameLabel => '權杖名稱';

  @override
  String get tokenScopesTokenKindLabel => '權杖類型';

  @override
  String get tokenScopesKindFineGrained => '細粒度 PAT';

  @override
  String get tokenScopesKindClassic => '經典 PAT';

  @override
  String get tokenScopesKindGitlab => 'GitLab 個人存取權杖';

  @override
  String get tokenScopesRateLimitLabel => 'API 配額';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '剩餘 $remaining / $limit';
  }

  @override
  String get tokenScopesExpiresLabel => '到期時間';

  @override
  String get tokenScopesStatusLabel => '狀態';

  @override
  String get tokenScopesStatusActive => '有效';

  @override
  String get tokenScopesStatusRevoked => '已撤銷';

  @override
  String get tokenScopesStatusInactive => '未啟用';

  @override
  String get tokenScopesPermissionsHeader => '已授予權限';

  @override
  String get tokenScopesStarredAccessGranted => '讀取星標儲存庫（已驗證）';

  @override
  String get tokenScopesStarredAccessDenied => '未授予讀取星標儲存庫權限';

  @override
  String get tokenScopesNoRawIds => '無明確 OAuth Scope 標頭（細粒度權杖）';

  @override
  String get scopeDescReadApi => '唯讀 API 存取';

  @override
  String get scopeDescApi => '完整 API 讀寫存取';

  @override
  String get scopeDescReadUser => '讀取使用者資料';

  @override
  String get scopeDescReadRepository => '讀取儲存庫內容';

  @override
  String get scopeDescReadRegistry => '讀取容器登錄檔';

  @override
  String get scopeDescRepo => '公開與私人儲存庫完整讀寫';

  @override
  String get scopeDescPublicRepo => '存取公開儲存庫';

  @override
  String get scopeDescReadOrg => '讀取組織資訊';

  @override
  String get scopeDescReadPackages => '讀取套件';

  @override
  String get scopeDescStarringRead => '讀取星標儲存庫';

  @override
  String get scopeDescPublicReadOnly => '公開儲存庫唯讀存取';

  @override
  String get scopeDescOther => '其他權限';

  @override
  String get sourceGroupAppStores => '應用程式商店';

  @override
  String get sourceGroupCodeHosting => '程式碼託管倉庫';

  @override
  String get copiedToClipboard => '已複製到剪貼簿';

  @override
  String get checkUpdates => '檢查更新';

  @override
  String get taskInstallOpenSettings => '開啟設定';

  @override
  String get libraryEmptyTitle => '尚無已追蹤的應用程式';

  @override
  String get unsavedChangesTitle => '有未儲存的變更';

  @override
  String get unsavedChangesBody => '要在離開前儲存你的變更嗎？';

  @override
  String get unsavedChangesSaveAndLeave => '儲存並離開';

  @override
  String get unsavedChangesDiscardAndLeave => '不儲存離開';

  @override
  String get unsavedChangesKeepEditing => '繼續編輯';

  @override
  String get sectionUnusedDependencies => '閒置相依套件';

  @override
  String unusedDependenciesCount(int count) {
    return '閒置相依套件 ($count)';
  }

  @override
  String get unusedDependencySubtitle => '已無其他應用程式相依';

  @override
  String get uninstallAll => '一鍵解除安裝';

  @override
  String get uninstallAction => '解除安裝';

  @override
  String get keepDependencyAction => '保留';

  @override
  String get uninstallAllConfirmTitle => '確認一鍵解除安裝閒置相依套件？';

  @override
  String uninstallAllConfirmBody(int count) {
    return '將解除安裝 $count 個已無其他應用程式相依的閒置相依套件。';
  }

  @override
  String uninstallDependencyDone(String name) {
    return '已解除安裝 $name';
  }

  @override
  String uninstallAllDone(int count) {
    return '已解除安裝 $count 個閒置相依套件';
  }

  @override
  String keepDependencyDone(String name) {
    return '已保留 $name 為手動安裝';
  }

  @override
  String get detailDependencies => '相依項目';

  @override
  String get detailRequiredBy => '被以下應用程式相依';

  @override
  String get autoInstalledDependencyBadge => '作為相依項目自動安裝';

  @override
  String get keepAsManualAction => '保留為手動安裝';

  @override
  String get dependencyMissing => '未安裝';

  @override
  String get dependencyConflictTitle => '版本相依衝突';

  @override
  String get telegramSourceTitle => 'Telegram 頻道軟體源';

  @override
  String get telegramSourceSubtitle => '將公開或已加入的私有 Telegram 頻道訂閱為軟體源。';

  @override
  String get telegramModeMtprotoRecommended => 'MTProto 模式（推薦）';

  @override
  String get telegramModeAnonymousPublic => '免登入公開模式';

  @override
  String get telegramAnonymousModeDescription =>
      '免登入即可抓取公開頻道 https://t.me/s/<channel>，支援更新追蹤、一鍵開啟原訊息及提取外鏈直下。頻道附件直下與私有頻道請使用 MTProto 模式（推薦）。';

  @override
  String get telegramApiGuideTitle => '如何自行申請個人 api_id 與 api_hash';

  @override
  String get telegramApiGuideSteps =>
      'UpgradeAll 絕不內建共用 API 憑證。\n1. 開啟 https://my.telegram.org/apps 並使用你的 Telegram 手機號碼登入。\n2. 點擊「API development tools」建立應用程式（名稱任意，平台選 Other/Desktop）。\n3. 複製 App api_id 與 App api_hash 並貼到下方（僅儲存於本機加密憑證庫，絕不共用）。';

  @override
  String get telegramApiGuideOpenPortal => '前往 my.telegram.org/apps 申請';

  @override
  String get telegramApiIdLabel => '應用程式 api_id（純數字）';

  @override
  String get telegramApiHashLabel => '應用程式 api_hash';

  @override
  String get telegramPhoneLabel => 'Telegram 手機號碼（含國碼）';

  @override
  String get telegramSendCodeButton => '傳送登入驗證碼';

  @override
  String get telegramLoginCodeLabel => 'Telegram 登入驗證碼';

  @override
  String get telegramVerifyCodeButton => '驗證登入碼';

  @override
  String get telegramTwoFactorPasswordLabel => '兩步驟驗證密碼（2FA）';

  @override
  String get telegramVerifyPasswordButton => '驗證兩步驟密碼';

  @override
  String get telegramSignOutButton => '登出';

  @override
  String get telegramMtprotoAuthorizedStatus => 'MTProto 已登入（支援大檔直下與斷點續傳）';

  @override
  String get telegramLoginCodeSent => '驗證碼已傳送至你的 Telegram 應用程式，請於下方輸入。';

  @override
  String get telegramTwoFactorRequired => '帳號已啟用兩步驟驗證，請輸入雲端密碼。';

  @override
  String get telegramMtprotoSignedIn => 'Telegram MTProto 登入成功。';

  @override
  String get telegramMtprotoSignedOut => '已登出 Telegram MTProto。';

  @override
  String get telegramValidationApiIdRequired =>
      '請填寫於 https://my.telegram.org/apps 申請的正整數 App api_id。';

  @override
  String get telegramValidationApiHashRequired =>
      '請填寫於 https://my.telegram.org/apps 申請的 App api_hash。';

  @override
  String get telegramValidationPhoneRequired =>
      '請填寫含國碼的 Telegram 手機號碼（如 +886912345678）。';

  @override
  String get telegramValidationCodeRequired => '請輸入 Telegram 收到的登入驗證碼。';

  @override
  String get telegramValidationPasswordRequired => '請輸入 Telegram 兩步驟驗證密碼。';

  @override
  String get telegramChannelInputLabel =>
      'Telegram 頻道（@channel、t.me/<channel>、t.me/c/<id>）';

  @override
  String get telegramFileRegexLabel => '檔名正規表達式（選填）';

  @override
  String get telegramVersionRegexLabel => '版本號擷取正規表達式（選填）';

  @override
  String telegramDetectedPublicChannel(String channel) {
    return '已識別公開頻道：$channel';
  }

  @override
  String telegramDetectedPrivateChannel(String channel) {
    return '已識別私有頻道（$channel）——需要 MTProto 模式（推薦）';
  }

  @override
  String get telegramUnsavedChangesTitle => 'Telegram 設定尚未儲存';

  @override
  String get telegramUnsavedChangesBody => '表單中仍有未儲存的內容，確定要放棄並離開嗎？';

  @override
  String get telegramUnsavedKeepEditing => '繼續編輯';

  @override
  String get telegramUnsavedDiscardAndExit => '放棄並離開';

  @override
  String sourcesPlatformGroup(String platform, int count) {
    return '$platform 軟體來源（$count）';
  }

  @override
  String get sourcesAllPlatforms => '軟體來源';

  @override
  String get sourcesOtherPlatformRepositories => '其他平台的儲存庫';

  @override
  String get discoverPlatformFilter => '依平台篩選';

  @override
  String get discoverAllPlatforms => '所有平台';

  @override
  String get syspkgTitle => '系統套件管理程式';

  @override
  String get syspkgDescription => '直接從本機套件資料庫讀取已安裝的軟體，無須管理員權限即可檢查更新。';

  @override
  String get syspkgAllPlatforms => '所有平台';

  @override
  String get syspkgDetected => '已偵測到';

  @override
  String get syspkgNotDetected => '未偵測到';

  @override
  String get syspkgCheckUpdates => '檢查更新';

  @override
  String get syspkgSearch => '搜尋已安裝的套件';

  @override
  String get syspkgUpdatesOnly => '僅顯示更新';

  @override
  String get syspkgNoManagers => '此裝置上未偵測到套件管理程式。';

  @override
  String get syspkgEmpty => '沒有相符的套件。';

  @override
  String get syspkgInstall => '安裝';

  @override
  String get syspkgUpgrade => '升級';

  @override
  String get syspkgPackageName => '套件名稱';

  @override
  String get syspkgScopeUser => '目前使用者';

  @override
  String get syspkgScopeSystem => '系統範圍';

  @override
  String get syspkgPermissionNotice => '操作會先以一般權限執行。如果權限不足，系統會要求授權。';

  @override
  String syspkgInstallPackage(String package) {
    return '安裝 $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return '升級 $package';
  }

  @override
  String syspkgSuccess(String package) {
    return '已完成 $package 的操作。';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return '已透過 $method 授權完成 $package 的操作。';
  }

  @override
  String syspkgFailed(String package) {
    return '$package 操作失敗。';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return '已安裝：$current';
  }

  @override
  String get syspkgFreeBsdPorts => 'FreeBSD Ports';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => '遠端主機';

  @override
  String get remoteHostsSubtitle => '透過 SSH 在其他機器上檢查更新、查看依賴、下載和安裝';

  @override
  String get remoteHostAdd => '新增遠端主機';

  @override
  String get remoteHostEdit => '編輯遠端主機';

  @override
  String get remoteHostDelete => '刪除遠端主機';

  @override
  String get remoteHostsEmpty => '還沒有遠端主機';

  @override
  String get remoteHostLabel => '名稱';

  @override
  String get remoteHostAddress => '主機';

  @override
  String get remoteHostPort => '連接埠';

  @override
  String get remoteHostUser => '使用者名稱';

  @override
  String get remoteHostCredential => 'SSH 金鑰';

  @override
  String get remoteHostCredentialDefault => '預設 SSH 金鑰和代理程式';

  @override
  String get remoteShellCommand => '自訂遠端 shell 命令';

  @override
  String get remoteShellCommandHint =>
      '選填。任何能在遠端主機上執行命令的程式，例如：tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => '遠端快取目錄';

  @override
  String get remoteHostCacheDirHint => '選填。留空則使用遠端系統的快取目錄';

  @override
  String get remoteHostDataDir => '遠端 getter 資料目錄';

  @override
  String get remoteOperation => '操作';

  @override
  String get remoteOpCheck => '檢查更新';

  @override
  String get remoteOpDeps => '查看依賴';

  @override
  String get remoteOpDepclean => '清理未使用的依賴';

  @override
  String get remoteOpDownload => '下載';

  @override
  String get remoteOpInstall => '安裝或升級';

  @override
  String get remotePackageId => '軟體包 ID';

  @override
  String get remoteCustomArgs => '自訂 getter 參數';

  @override
  String get remoteCustomArgsHint =>
      '選填。填寫後會取代上面的操作，例如：app check category/package';

  @override
  String get remoteEphemeral => '完成後刪除遠端主機上的暫存 getter';

  @override
  String get remoteRun => '在遠端主機上執行';

  @override
  String get remoteResult => '結果';

  @override
  String get remoteSave => '儲存';

  @override
  String get remoteCancel => '取消';

  @override
  String get diagDownloadIntegrityFailed => '下載的檔案未通過完整性校驗，已自動清理。請重新下載。';

  @override
  String get appimageTitle => 'AppImage 應用';

  @override
  String get appimageDescription =>
      '追蹤這台電腦上的 AppImage 檔案，查看它們的版本，並透過取代檔案來更新。更新不需要管理員權限。';

  @override
  String get appimageAdd => '新增 AppImage…';

  @override
  String get appimageFileTypeLabel => 'AppImage 檔案';

  @override
  String get appimageScan => '重新掃描';

  @override
  String get appimageFound => '在這台電腦上找到的';

  @override
  String appimageScannedFolders(String dirs) {
    return '已掃描的資料夾：$dirs';
  }

  @override
  String get appimageNoFound =>
      '這些資料夾裡沒有找到新的 AppImage 檔案。可以用「新增 AppImage…」從任意位置選擇。';

  @override
  String get appimageAddFound => '新增';

  @override
  String get appimageTracked => '已追蹤的 AppImage';

  @override
  String get appimageEmpty => '尚未追蹤任何 AppImage。';

  @override
  String appimageVersion(String version) {
    return '版本：$version';
  }

  @override
  String get appimageUnknownVersion => '未知';

  @override
  String appimageAdded(String name) {
    return '已新增 $name。';
  }

  @override
  String get appimageBindSource => '選擇來源';

  @override
  String appimageBoundTo(String source) {
    return '來源：$source';
  }

  @override
  String get appimageUnbound => '尚未選擇來源';

  @override
  String get appimageSuggested => '已根據這個 AppImage 內建的更新資訊自動填寫。';

  @override
  String get appimageSourceKind => '來源類型';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo 程式碼託管';

  @override
  String get appimageKindPackage => '已新增來源中的軟體包';

  @override
  String get appimageKindUrl => '直接下載連結';

  @override
  String get appimageOwner => '擁有者';

  @override
  String get appimageRepo => '儲存庫';

  @override
  String get appimageApiBaseUrl => 'API 基礎網址（選填）';

  @override
  String get appimagePackageId => '軟體包 ID';

  @override
  String get appimageRepositoryId => '來源 ID（選填）';

  @override
  String get appimageUrl => '.AppImage 的下載連結';

  @override
  String get appimageInclude => '檔名篩選（正規表示式，選填）';

  @override
  String get appimageSave => '儲存';

  @override
  String get appimageCancel => '取消';

  @override
  String get appimageUnbind => '移除來源';

  @override
  String get appimageCheck => '檢查更新';

  @override
  String get appimageCheckAll => '檢查全部更新';

  @override
  String get appimageUpdate => '更新';

  @override
  String get appimageRemove => '停止追蹤';

  @override
  String appimageUpdateAvailable(String version) {
    return '有可用更新：$version';
  }

  @override
  String get appimageUpToDate => '已是最新';

  @override
  String appimageUpdated(String version) {
    return '已更新到 $version。';
  }

  @override
  String get appimageNoMatchingAsset => '來源中沒有適用於此架構的 .AppImage。';

  @override
  String get appimageNotWritable => '該檔案所在的資料夾無法寫入，因此沒有取代。';

  @override
  String get appImageInstallTitle => '要安裝 UpgradeAll 嗎？';

  @override
  String get appImageInstallBody =>
      '你正在直接執行下載的 UpgradeAll 檔案。要為目前的使用者安裝它嗎？它會被複製到你的個人應用程式目錄並加入應用程式選單，之後還能自行更新。原本的檔案會留在原處。';

  @override
  String get appImageInstallAction => '安裝';

  @override
  String get appImageInstallNotNow => '暫時不要';

  @override
  String get appImageInstallDontAskAgain => '不要再詢問';

  @override
  String get appImageInstalledTitle => 'UpgradeAll 已安裝';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll 已複製到你的個人應用程式目錄，並加入應用程式選單。要現在開啟安裝好的那一份嗎？';

  @override
  String get appImageInstalledLaunch => '開啟已安裝的副本';

  @override
  String get appImageInstalledLater => '暫時不要';

  @override
  String appImageInstallFailed(String error) {
    return '無法安裝 UpgradeAll：$error';
  }

  @override
  String get appImageUninstall => '移除已安裝的副本';

  @override
  String get appImageUninstallSubtitle => '刪除已安裝的 AppImage、應用程式選單項目和圖示';

  @override
  String get appImageUninstallBody =>
      '這會刪除已安裝的 AppImage、它的應用程式選單項目和圖示。你最初下載的檔案不會被刪除。';

  @override
  String get appImageUninstallAction => '移除';

  @override
  String get appImageUninstalled => '已移除安裝的 UpgradeAll 副本';

  @override
  String get appImageUpdatedRestart => 'UpgradeAll 已更新，重新啟動後即可使用新版本。';

  @override
  String get appImageUpdateNotWritable => 'UpgradeAll 有新版本，但所在資料夾無法寫入，因此沒有取代。';

  @override
  String get appImageUpdateVerificationFailed =>
      '下載的 UpgradeAll 更新未通過驗證，因此沒有安裝。';

  @override
  String get syspkgRefreshMetadata => '重新整理來源';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return '重新整理 $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return '已重新整理 $manager 的套件來源。';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return '已透過 $method 授權重新整理 $manager 的套件來源。';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return '重新整理 $manager 的套件來源失敗。';
  }

  @override
  String get syspkgScopeInstalled => '已安裝';

  @override
  String get syspkgScopeAll => '全部可用';

  @override
  String get syspkgSearchAll => '搜尋所有可用套件';

  @override
  String get syspkgSearchAllPrompt => '輸入關鍵字以搜尋所有可用套件。';

  @override
  String get syspkgInstalledBadge => '已安裝';

  @override
  String get settingsGetterDaemon => 'getter 背景服務';

  @override
  String get getterDaemonAutoStart => '自動啟動 getter';

  @override
  String get getterDaemonAutoStartBody =>
      'getter 背景服務未執行時自動啟動它。此開關就是 getter 自己的 daemon.auto_start 設定。';

  @override
  String get webuiPort => 'Web UI 連接埠';

  @override
  String get webuiPortBody => 'UpgradeAll Web UI 啟動器使用的連接埠，預設 6262。';

  @override
  String get webuiPortInvalid => '請輸入 1 到 65535 之間的連接埠。';

  @override
  String get webuiPortUseDefault => '使用預設值';

  @override
  String get getterDaemonNotRunning => 'getter 背景服務未執行';

  @override
  String get getterDaemonNotRunningBody => '已關閉自動啟動，而且目前沒有 getter daemon 在執行。';

  @override
  String get getterDaemonStartOnce => '啟動一次';

  @override
  String get getterDaemonStartHint =>
      '你也可以自行執行 getter daemon，或交給 systemd、launchd 等服務管理器管理。';

  @override
  String getterDaemonStartFailed(String error) {
    return '無法啟動 getter 背景服務：$error';
  }

  @override
  String get uninstallSelf => '解除安裝 UpgradeAll';

  @override
  String get uninstallSelfSubtitle => '從這部裝置移除 UpgradeAll';

  @override
  String get uninstallSelfTitle => '要解除安裝 UpgradeAll 嗎？';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll 及其開始功能表和桌面捷徑將被移除。除非你選擇刪除，否則你的資料會保留。';

  @override
  String get uninstallSelfDeleteData => '同時刪除我的資料';

  @override
  String get uninstallSelfKeepDataHint => '包括設定、追蹤的應用程式和已下載的檔案';

  @override
  String get uninstallSelfAction => '解除安裝';

  @override
  String uninstallSelfFailed(String error) {
    return '無法解除安裝 UpgradeAll：$error';
  }

  @override
  String get windowsInstallTitle => '要安裝 UpgradeAll 嗎？';

  @override
  String get windowsInstallBody =>
      '你正在從安裝位置以外的地方執行 UpgradeAll。要為目前的使用者安裝它嗎？它會安裝到你的個人程式資料夾並加入開始功能表，之後還能自行更新。不需要系統管理員權限。';

  @override
  String get windowsInstallAction => '安裝';

  @override
  String get windowsInstallNotNow => '暫時不要';

  @override
  String get windowsInstallDontAskAgain => '不要再詢問';

  @override
  String get windowsInstalling => '正在下載 UpgradeAll 安裝程式…';

  @override
  String windowsInstallFailed(String error) {
    return '無法安裝 UpgradeAll：$error';
  }

  @override
  String get windowsUpdatingRestart => 'UpgradeAll 即將關閉並安裝更新，更新完成後會重新開啟。';

  @override
  String get windowsUpdateVerificationFailed =>
      '下載的 UpgradeAll 更新未通過驗證，因此沒有安裝。';

  @override
  String get discoverStoreEmpty => '這個商店裡還沒有應用程式。';

  @override
  String discoverPatSet(String provider) {
    return '已設定 $provider PAT';
  }

  @override
  String get discoverRemovePatButton => '移除 PAT';

  @override
  String get discoverCategoryWindowsApps => 'Windows 應用程式';

  @override
  String get discoverCategoryMacosApps => 'macOS 應用程式';

  @override
  String platformPackageEscalatedNotice(String method) {
    return '已透過系統管理員授權（$method）完成操作。';
  }

  @override
  String get selfInstallManagedExternally => '由外部套件管理器管理；已停用自我安裝';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll 及其選單項目和圖示將被移除。除非你選擇刪除，否則你的資料會保留。';

  @override
  String get uninstallSelfMacBody => 'UpgradeAll 將被移到垃圾桶。除非你選擇刪除，否則你的資料會保留。';

  @override
  String get uninstallSelfAndroidBody => 'Android 會請你確認後再解除安裝 UpgradeAll。';

  @override
  String get uninstallSelfAndroidDataNote =>
      '在下一個畫面中，你可以選擇是否保留 UpgradeAll 的資料。';

  @override
  String get clearCache => '清除快取';

  @override
  String clearCacheSubtitle(String size) {
    return '快取大小：$size';
  }

  @override
  String get clearCacheSubtitleUnknown => '釋放暫存檔案佔用的空間';

  @override
  String clearCacheDone(String size) {
    return '快取已清除。快取大小：$size';
  }

  @override
  String clearCacheFailed(String error) {
    return '無法清除快取：$error';
  }

  @override
  String get settingsTelemetry => '遙測與當機報告';

  @override
  String get settingsTelemetryBody => '傳送使用情況、效能資料和當機報告，協助改善 UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed => '無法更新遙測與當機報告設定';

  @override
  String get addFromPerforce => '從 Perforce 新增';

  @override
  String get addFromPerforceBody => '透過 p4 CLI 或 Swarm 追蹤倉庫檔案、變更清單或標籤';

  @override
  String get perforceP4PortLabel => '伺服器位址 (P4PORT)';

  @override
  String get perforceP4PortHint => '例如：ssl:perforce.company.com:1666';

  @override
  String get perforceUsernameLabel => 'Perforce 使用者名稱（可選）';

  @override
  String get perforceUnicodeServerLabel => 'Unicode 伺服器 (UTF-8)';

  @override
  String get perforceUnicodeServerSubtitle =>
      '連線啟用 Unicode 的伺服器時設定 P4CHARSET=utf8';

  @override
  String get perforceClientLabel => '工作區 / Client 名稱（可選）';

  @override
  String get perforceSslFingerprintLabel => 'SSL 指紋（可選）';

  @override
  String get perforceSwarmUrlLabel => 'P4 Code Review (Swarm) 位址（可選）';

  @override
  String get perforceSwarmUrlHint => '例如：https://swarm.company.com';

  @override
  String get perforceP4PathLabel => '自訂 p4 CLI 路徑（可選）';

  @override
  String get perforceAuthNote =>
      '桌面端會自動重複使用本機已有的 p4 login 票據。如需儲存密碼或票據（或在 Android 上使用 Swarm），請在憑證管理中為該節點綁定憑證。';

  @override
  String get perforceTestConnection => '測試連線';

  @override
  String get perforceTestingConnection => '測試中…';

  @override
  String get perforceManageCredentials => '管理憑證';

  @override
  String get perforceNeedPortOrSwarm => '請至少填寫 P4PORT 伺服器位址或 Swarm 位址。';

  @override
  String get perforceInstanceLabel => 'Perforce 節點';

  @override
  String get perforceNoInstancesTitle => '尚未設定 Perforce 節點';

  @override
  String get perforceNoInstancesBody =>
      '請先新增 Perforce 伺服器或 Swarm 位址，再回來追蹤倉庫檔案、變更清單或標籤。';

  @override
  String get perforceConfigureInstance => '設定節點';

  @override
  String get perforcePackageNameLabel => '軟體套件顯示名稱（可選）';

  @override
  String get perforceTrackModeLabel => '追蹤方式';

  @override
  String get perforceModeFile => '單一檔案（依修訂版本）';

  @override
  String get perforceModeChanges => '目錄 / Stream（依變更清單）';

  @override
  String get perforceModeLabels => '標籤（依 Label 發佈）';

  @override
  String get perforceDepotPathLabel => '倉庫路徑 (Depot path)';

  @override
  String get perforceDepotPathHintFile => '例如：//depot/main/tools/app.exe';

  @override
  String get perforceDepotPathHintDir => '例如：//depot/main/...';

  @override
  String get perforceVersionFileLabel => '版本號檔案路徑（可選）';

  @override
  String get perforceVersionFileHint => '例如：//depot/main/VERSION';

  @override
  String get perforceArtifactPathLabel => '要下載的產物路徑（可選）';

  @override
  String get perforceLabelPatternLabel => '標籤比對模式';

  @override
  String get perforceLabelPatternHint => '例如：release-*';

  @override
  String get perforceArchiveZipLabel => '將目錄打包為 ZIP 下載';

  @override
  String get perforceTransportLabel => '傳輸方式';

  @override
  String get perforceTransportAuto => '自動（優先 p4 CLI，回退至 Swarm）';

  @override
  String get perforceTransportCli => 'p4 命令列';

  @override
  String get perforceTransportSwarm => 'Swarm 介面 (HTTP)';

  @override
  String get perforcePreviewButton => '預覽版本';

  @override
  String get perforceSaveButton => '儲存並追蹤';

  @override
  String get perforceNoCandidates => '找不到符合的版本。';

  @override
  String perforceSavedMessage(String packageId) {
    return '已儲存 Perforce 軟體套件 $packageId';
  }

  @override
  String get releaseFilesTitle => '版本檔案';

  @override
  String get releaseFileManualOnly => '僅供手動選擇';

  @override
  String get releaseFileSelected => '已選擇';
}
