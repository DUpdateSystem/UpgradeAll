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
  String get devicesBody => '每台设备都运行着自己的 UpgradeAll：本机，或通过网络连接的其他设备（如电脑或备用机）。';

  @override
  String get addDevice => '添加设备';

  @override
  String get deviceName => '设备名称';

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
    return '仓库 $repo 还没有同步。请先在“发现软件包”中同步，然后再试。';
  }

  @override
  String get errorRepositoryNotSyncedUnknown => '有仓库还没有同步。请先在“发现软件包”中同步，然后再试。';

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
}
