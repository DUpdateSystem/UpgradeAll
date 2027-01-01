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
  String get importLegacyBody => '恢复旧版追踪的应用并查看迁移报告';

  @override
  String get legacyRecoveryNote =>
      '旧版数据库和偏好设置仍保留在此设备上。请重新确认来源授权、重新登录并再次输入 WebDAV 密码。自动安装和自定义下载设置未迁移。';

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
  String get deviceUnreachable => '无法连接设备，未保存。如需保留地址，请选择「仅保存地址」。';

  @override
  String get deviceIdentityMismatch => '设备身份不匹配。请检查设备及其密钥。';

  @override
  String get deviceBindingMismatch => '只有一台设备保留了配对记录。请在两台设备上重新核对。';

  @override
  String get deviceUnconfirmed => '配对尚未确认，请核对两台设备的状态后再试。';

  @override
  String get deviceInvalid => '请检查设备名称和地址（主机:端口）。';

  @override
  String get deviceLoadError => '无法加载设备列表。';

  @override
  String get deviceSaveError => '无法保存设备更改。';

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

  @override
  String get settingsConfiguration => '配置与钩子';

  @override
  String get configurationTitle => '配置';

  @override
  String get configurationBody => '基于 schema 的 make.conf、纯文本状态列表与钩子管理。';

  @override
  String get configRpcUnavailableTitle => 'Getter RPC 不可用';

  @override
  String get configRpcUnavailableBody => '请连接实时 getter 后端以编辑配置、管理钩子或同步仓库。';

  @override
  String get configModeSimple => '简单';

  @override
  String get configModeAdvanced => '高级';

  @override
  String get configReadonly => '只读';

  @override
  String get configAdvancedCardTitle => '高级模式';

  @override
  String configAdvancedCardBody(String path) {
    return '$path 不再符合简单模板，已隐藏简单控件以保留原有 Lua 内容。';
  }

  @override
  String get configOpenRawFile => '在编辑器中打开';

  @override
  String get configOpenFile => '打开文件';

  @override
  String get configConflictBanner => '文件已在磁盘上发生变化（base_hash 不匹配），请先重新加载再保存。';

  @override
  String get configReload => '重新加载';

  @override
  String get configSave => '保存';

  @override
  String configSaved(String path) {
    return '已保存 $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      '纯文本编辑器（带 base_hash 冲突检测）；语法高亮与诊断将在下一版编辑器升级中提供。';

  @override
  String get configValidationErrors => '校验诊断';

  @override
  String get configMakeConfSection => 'make.conf.lua';

  @override
  String get configFilesSection => '配置文件与文本状态';

  @override
  String get configAcceptKeywords => '通道（ACCEPT_KEYWORDS）';

  @override
  String get configFeatures => '特性（FEATURES）';

  @override
  String get configFeatureLocked => '由 getter 强制开启';

  @override
  String get configMakeOpts => '并发数（MAKEOPTS）';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return '当前值 $raw 超过滑块上限 $max，在您主动调整前将原样保留。';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return '当前值：$raw';
  }

  @override
  String get configMirrors => '镜像（GENTOO_MIRRORS）';

  @override
  String get configAddMirror => '添加镜像 URL';

  @override
  String get configProxySection => '代理';

  @override
  String get configHttpProxy => 'http_proxy';

  @override
  String get configHttpsProxy => 'https_proxy';

  @override
  String get configSaveProxy => '保存代理';

  @override
  String get configHooksTitle => '钩子';

  @override
  String get configHooksBody => '钩子文件始终在编辑器中打开，可分别开关整个文件或单个函数。';

  @override
  String get configHooksExposedPhases => '已开放阶段';

  @override
  String get configHooksEmpty => '未找到钩子文件。';

  @override
  String get configHooksFileEnabled => '文件已启用';

  @override
  String get configHooksFileHidden => '已禁用（点前缀）';

  @override
  String get configHooksMayAbort => '可中止';

  @override
  String get configEntriesEmpty => '暂无条目。';

  @override
  String get configAddAtom => '添加 atom';

  @override
  String get configAddSet => '添加集合';

  @override
  String get configSetName => '集合名称';

  @override
  String get configAtomLabel => 'Atom（如 app/example）';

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
  String get configNoteHint => '留空可清除 # note: 备注行';

  @override
  String configEntryVersion(String version) {
    return '版本：$version';
  }

  @override
  String configEntryPinned(String version) {
    return '固定版本：$version';
  }

  @override
  String get configMaskNotice => '屏蔽规则（package.mask）与固定版本（pin_version）相互独立。';

  @override
  String get configWorld => 'World';

  @override
  String get configWorldSets => 'World 集合';

  @override
  String get configWorldSetsHint => '在 world_sets 中以 @集合 名记录。';

  @override
  String get configRepoSync => '同步仓库';

  @override
  String get configRepoSyncRunning => '正在同步仓库…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return '成功 $synced · 跳过 $skipped · 失败 $failed';
  }

  @override
  String get configRepoSyncPartialFailure => '部分仓库同步失败';

  @override
  String get configRepoSyncSynced => '成功';

  @override
  String get configRepoSyncSkipped => '跳过';

  @override
  String get configRepoSyncFailed => '失败';

  @override
  String get configRepoSyncChanged => '有更新';

  @override
  String get configRepoSyncEmpty => '未处理任何仓库。';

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
  String get configEditorFormatOnSaveNote =>
      '保存时由 getter 自动执行规范 U8 Lua 格式化（2 空格缩进、100 列、双引号、强制调用括号、LF 换行）。';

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
  String get configEditorNoHover => '当前光标处无文档说明。';

  @override
  String get configEditorHoverType => '类型';

  @override
  String get configEditorHoverDefault => '默认值';

  @override
  String get configEditorHoverInvariants => '规则';

  @override
  String get configEditorSyntaxLua => 'Lua';

  @override
  String get configEditorSyntaxIni => 'INI';

  @override
  String get configEditorSyntaxDiff => 'Diff';

  @override
  String get configEditorSyntaxPortage => 'Portage';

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
  String get setupSectionTitle => '来源配置';

  @override
  String get setupSectionBody => '所有内置与第三方 Lua 来源均使用同一套匿名优先配置流程，凭据仅保存在宿主安全存储中。';

  @override
  String get setupPrivacyNone => '免账号';

  @override
  String get setupPrivacyAnonymous => '匿名';

  @override
  String get setupPrivacyAccount => '登录';

  @override
  String get setupStateReady => '已就绪';

  @override
  String get setupStateUnconfigured => '待配置';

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
  String get setupQuickStart => '一键启用';

  @override
  String get setupConfigure => '配置';

  @override
  String get setupSwitchMode => '切换模式';

  @override
  String get setupReset => '重置';

  @override
  String setupResetConfirmTitle(String provider) {
    return '重置 $provider？';
  }

  @override
  String get setupResetConfirmBody => '将清除已保存的凭据并重置该来源的配置状态。';

  @override
  String setupResetDone(String provider) {
    return '已重置 $provider';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider 已就绪';
  }

  @override
  String get setupThirdPartyBadge => 'Lua 模块';

  @override
  String get setupEmpty => 'getter 未返回任何可配置来源。';

  @override
  String setupLoadFailed(String error) {
    return '加载来源配置失败：$error';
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
  String get setupHostCapabilityCheck => '检测宿主能力';

  @override
  String get setupHostCapabilityGranted => '当前宿主已支持';

  @override
  String get setupHostCapabilityMissing => '当前宿主未提供';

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
  String get setupActiveMode => '当前模式';

  @override
  String setupErrorCode(String code) {
    return '错误码：$code';
  }

  @override
  String get setupStoredSecretsNotice => '凭据直达宿主安全存储，不会暴露给 Lua 或明文配置。';

  @override
  String get setupRefresh => '刷新';

  @override
  String get logsEmptyBody => '检查更新、下载和同步后，getter 的运行日志会显示在这里。';

  @override
  String get logsUnavailable => '运行日志需要支持 runtime.logs 的 getter 连接。';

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
  String get logsClearConfirmBody => '这会删除 getter 内存日志缓冲区中的所有条目。';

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
  String get logsLevelInfo => 'Info+';

  @override
  String get logsLevelWarn => 'Warn+';

  @override
  String get logsLevelError => 'Error';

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
  String get magiskNotTracked => 'getter 未跟踪';

  @override
  String get trackingOptionsTitle => '跟踪选项';

  @override
  String get trackingUnavailable => '跟踪选项需要 getter 的配置 RPC，当前 getter 连接不提供。';

  @override
  String get trackingLoadFailed => '无法加载跟踪选项';

  @override
  String get trackingNotTracked => '此包不在 world 或已选 set 中，因此没有跟踪选项。';

  @override
  String trackingSaveFailed(String error) {
    return '保存失败：$error';
  }

  @override
  String get trackingPinTitle => '固定本地基线版本';

  @override
  String get trackingPinBody =>
      '在跟踪条目上写入 # pin-version。它会覆盖用作比较基线的本地版本，但不会把更新锁定在该版本。';

  @override
  String get trackingPinLabel => '基线版本';

  @override
  String get trackingPinSet => '设置基线';

  @override
  String get trackingPinClear => '清除基线';

  @override
  String get trackingPinInvalid => '请输入不含空格的版本。';

  @override
  String get trackingEntryMissing => '无法在 world 或 sets 中找到该跟踪条目。';

  @override
  String get trackingBetaTitle => '接受 beta 版本 (~beta)';

  @override
  String get trackingBetaBody => '为此包在 package.accept_keywords 中加入 ~beta。';

  @override
  String get trackingPrereleaseTitle => '接受预发布版本 (~prerelease)';

  @override
  String get trackingPrereleaseBody =>
      '为此包在 package.accept_keywords 中加入 ~prerelease。beta 与预发布是两个独立关键字。';

  @override
  String get trackingMaskTitle => '忽略更新 (package.mask)';

  @override
  String get trackingMaskBody => '在 package.mask 中屏蔽此包，从而忽略它的版本。这与固定基线不同。';

  @override
  String get trackingMaskInherited =>
      '此包被并非针对它的 package.mask 条目的规则屏蔽，请在编辑器中修改 package.mask。';

  @override
  String get trackingTagsLabel => '标签';

  @override
  String get trackingTagsHelp => 'world 条目上的标签，用逗号分隔 (# tags:)。';

  @override
  String get trackingNoteLabel => '备注';

  @override
  String get trackingSaveTagsNotes => '保存标签和备注';

  @override
  String get trackingOpenInEditor => '在 Lua 编辑器中打开';

  @override
  String trackingAdvancedFile(String path) {
    return '$path 是高级文件';
  }

  @override
  String get trackingAdvancedBody => '高级文件会隐藏简单控件，请在 Lua 编辑器中修改。';

  @override
  String get discoverTitle => '发现软件包';

  @override
  String get discoverReload => '重新加载';

  @override
  String get discoverSearchHint => '搜索仓库中的软件包';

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
    return '$visible / $total 个软件包';
  }

  @override
  String get discoverNoMatches => '没有匹配的软件包';

  @override
  String get discoverEmptyTitle => '仓库中还没有软件包';

  @override
  String get discoverEmptyBody => '添加并同步官方 Lua 软件包仓库后即可浏览其中的软件包。';

  @override
  String get discoverEmptyConfiguredBody => '官方仓库已配置，但没有找到软件包。请同步后重新加载。';

  @override
  String get discoverUnavailableTitle => '无法浏览仓库';

  @override
  String get discoverUnavailableBody => '当前 getter 连接无法列出仓库中的软件包。';

  @override
  String get discoverLoadFailed => '无法加载仓库软件包';

  @override
  String get discoverOfficialTitle => '官方 Lua 软件包仓库';

  @override
  String get discoverOfficialBody =>
      '将 DUpdateSystem/UpgradeAll-rules 添加到 etc/portage/repos.conf 并同步。';

  @override
  String get discoverOfficialConfigured => '已配置';

  @override
  String discoverOfficialConfiguredBody(String alias) {
    return '已配置为仓库 $alias。';
  }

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
    return '当前检出 $actual，但 sync-git-branch 为 $expected。请同步以切换。';
  }

  @override
  String discoverRepoPackageCount(int count) {
    return '$count 个软件包';
  }

  @override
  String discoverInvalidPackages(int count) {
    return '$count 个无效软件包';
  }

  @override
  String get discoverBrowse => '浏览仓库软件包';

  @override
  String get discoverBrowseBody => '发现已配置 Lua 仓库中的软件包并进行追踪。';

  @override
  String get setupPermissionsGranted => '权限已授予';

  @override
  String setupPermissionsPending(int count) {
    return '$count 项权限待授予';
  }

  @override
  String get setupReviewPermissions => '查看权限';
}
