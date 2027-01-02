import 'package:flutter/foundation.dart';

/// Stable widget keys used by widget/integration tests and automation.
class AppKeys {
  static const autogenPasteUrl = ValueKey<String>('action.autogen_paste_url');
  static const autogenPasteUrlDialog = ValueKey<String>(
    'dialog.autogen_paste_url',
  );
  static const autogenPasteUrlField = ValueKey<String>(
    'input.autogen_paste_url',
  );
  static const autogenPasteUrlDone = ValueKey<String>(
    'action.autogen_paste_url_done',
  );
  static const autogenPasteUrlCancel = ValueKey<String>(
    'action.autogen_paste_url_cancel',
  );
  static const autogenSourceGithub = ValueKey<String>(
    'action.autogen_source_github',
  );
  static const autogenSourceGitlab = ValueKey<String>(
    'action.autogen_source_gitlab',
  );
  static const autogenSourceCodeberg = ValueKey<String>(
    'action.autogen_source_codeberg',
  );
  static const autogenSourceGitea = ValueKey<String>(
    'action.autogen_source_gitea',
  );
  static const autogenSourceGit = ValueKey<String>('action.autogen_source_git');
  static const autogenGitUrlField = ValueKey<String>('field.autogen_git_url');
  static const autogenSourceInstalled = ValueKey<String>(
    'action.autogen_source_installed',
  );
  static const forgeAutogenRoute = ValueKey<String>('route.forge_autogen');
  static const forgeAutogenContextHeader = ValueKey<String>(
    'state.forge_autogen_context',
  );
  static const autogenPickInstalledApp = ValueKey<String>(
    'action.autogen_pick_installed_app',
  );
  static const installedAppPickerDialog = ValueKey<String>(
    'dialog.installed_app_picker',
  );
  static const installedAppPickerSearch = ValueKey<String>(
    'input.installed_app_picker_search',
  );
  static const installedAppPickerEmpty = ValueKey<String>(
    'state.installed_app_picker_empty',
  );
  static const autogenOwnerRepoSeparator = ValueKey<String>(
    'state.autogen_owner_repo_separator',
  );
  static const autogenCheckRepo = ValueKey<String>('action.autogen_check_repo');
  static const autogenRepoCheckStatus = ValueKey<String>(
    'state.autogen_repo_check_status',
  );
  static const gitlabAutogenHostField = ValueKey<String>(
    'input.gitlab_autogen_host',
  );
  static ValueKey<String> installedAppPickerRow(String packageName) =>
      ValueKey<String>('state.installed_app_picker.$packageName');
  static const homeRoute = ValueKey<String>('route.home');
  static const appsRoute = ValueKey<String>('route.apps');
  static const appDetailRoute = ValueKey<String>('route.app_detail');
  static const repositoriesRoute = ValueKey<String>('route.repositories');
  static const downloadsRoute = ValueKey<String>('route.downloads');
  static const logsRoute = ValueKey<String>('route.logs');
  static const settingsRoute = ValueKey<String>('route.settings');
  static const migrationRoute = ValueKey<String>('route.migration');
  static const installedAutogenRoute = ValueKey<String>(
    'route.installed_autogen',
  );

  static const openApps = ValueKey<String>('action.open_apps');
  static const openRepositories = ValueKey<String>('action.open_repositories');
  static const openDownloads = ValueKey<String>('action.open_downloads');
  static const openLogs = ValueKey<String>('action.open_logs');
  static const openSettings = ValueKey<String>('action.open_settings');
  static const openMigration = ValueKey<String>('action.open_migration');
  static const openInstalledAutogen = ValueKey<String>(
    'action.open_installed_autogen',
  );
  static const openFreshInstallSetup = ValueKey<String>(
    'action.open_fresh_install_setup',
  );
  static const applyFreshInstallSetup = ValueKey<String>(
    'action.apply_fresh_install_setup',
  );
  static const retryFreshInstallSetup = ValueKey<String>(
    'action.retry_fresh_install_setup',
  );
  static ValueKey<String> setupCandidate(String packageId) =>
      ValueKey<String>('setup.candidate.$packageId');
  static const openFirstApp = ValueKey<String>('action.open_first_app');
  static const startLegacyMigration = ValueKey<String>(
    'action.start_legacy_migration',
  );
  static const previewInstalledAutogen = ValueKey<String>(
    'action.preview_installed_autogen',
  );
  static const refreshDefaultFdroidCatalogCache = ValueKey<String>(
    'action.refresh_default_fdroid_catalog_cache',
  );
  static const previewInstalledFdroidAutogen = ValueKey<String>(
    'action.preview_installed_fdroid_autogen',
  );
  static const previewGithubAutogen = ValueKey<String>(
    'action.preview_github_autogen',
  );
  static const applyInstalledAutogen = ValueKey<String>(
    'action.apply_installed_autogen',
  );
  static const installedAutogenConfirmDialog = ValueKey<String>(
    'dialog.installed_autogen_confirm',
  );
  static const cancelInstalledAutogenApply = ValueKey<String>(
    'action.cancel_installed_autogen_apply',
  );
  static const confirmInstalledAutogenApply = ValueKey<String>(
    'action.confirm_installed_autogen_apply',
  );
  static const githubAutogenOwnerField = ValueKey<String>(
    'input.github_autogen_owner',
  );
  static const githubAutogenRepoField = ValueKey<String>(
    'input.github_autogen_repo',
  );
  static const githubAutogenAndroidPackageField = ValueKey<String>(
    'input.github_autogen_android_package',
  );
  static const githubAutogenDisplayNameField = ValueKey<String>(
    'input.github_autogen_display_name',
  );
  static const updateCheckStatus = ValueKey<String>(
    'state.update_check_status',
  );
  static const updateCheckError = ValueKey<String>('state.update_check_error');

  static const updateSummary = ValueKey<String>('state.update_summary');
  static const getterStatus = ValueKey<String>('state.getter_status');
  static const appsList = ValueKey<String>('state.apps_list');
  static const repositoriesList = ValueKey<String>('state.repositories_list');
  static const downloadsList = ValueKey<String>('state.downloads_list');
  static const downloadsEmpty = ValueKey<String>('state.downloads_empty');
  static const taskEventsList = ValueKey<String>('state.task_events_list');
  static const logsEmpty = ValueKey<String>('state.logs_empty');
  static const settingsShell = ValueKey<String>('state.settings_shell');
  static const migrationReady = ValueKey<String>('state.migration_ready');
  static const migrationStatus = ValueKey<String>('state.migration_status');
  static const migrationBridgeUnavailable = ValueKey<String>(
    'state.migration_bridge_unavailable',
  );
  static const migrationImported = ValueKey<String>('state.migration_imported');
  static const migrationError = ValueKey<String>('state.migration_error');
  static const migrationReportsList = ValueKey<String>(
    'state.migration_reports_list',
  );
  static const installedAutogenReady = ValueKey<String>(
    'state.installed_autogen_ready',
  );
  static const installedAutogenBridgeUnavailable = ValueKey<String>(
    'state.installed_autogen_bridge_unavailable',
  );
  static const installedAutogenPreview = ValueKey<String>(
    'state.installed_autogen_preview',
  );
  static const installedAutogenCandidatesList = ValueKey<String>(
    'state.installed_autogen_candidates_list',
  );
  static const installedAutogenSkipsList = ValueKey<String>(
    'state.installed_autogen_skips_list',
  );
  static const installedAutogenDiagnosticsList = ValueKey<String>(
    'state.installed_autogen_diagnostics_list',
  );
  static const installedAutogenScanStats = ValueKey<String>(
    'state.installed_autogen_scan_stats',
  );
  static const fdroidCatalogRefreshStatus = ValueKey<String>(
    'state.fdroid_catalog_refresh_status',
  );
  static const fdroidCatalogRefreshDiagnosticsList = ValueKey<String>(
    'state.fdroid_catalog_refresh_diagnostics_list',
  );
  static const installedAutogenApplied = ValueKey<String>(
    'state.installed_autogen_applied',
  );
  static const installedAutogenError = ValueKey<String>(
    'state.installed_autogen_error',
  );

  static ValueKey<String> checkPackageUpdate(String packageId) =>
      ValueKey<String>('action.check_update.$packageId');
  static ValueKey<String> downloadPackageUpdate(String packageId) =>
      ValueKey<String>('action.download_update.$packageId');
  static ValueKey<String> appRow(String packageId) =>
      ValueKey<String>('state.app.$packageId');
  static ValueKey<String> repoRow(String repositoryId) =>
      ValueKey<String>('state.repository.$repositoryId');
  static ValueKey<String> downloadTaskRow(String taskId) =>
      ValueKey<String>('state.download_task.$taskId');
  static ValueKey<String> taskEventRow(int cursor) =>
      ValueKey<String>('state.task_event.$cursor');
  static ValueKey<String> autogenCandidateRow(String packageId) =>
      ValueKey<String>('state.autogen_candidate.$packageId');
  static ValueKey<String> autogenConfirmCandidateRow(String packageId) =>
      ValueKey<String>('state.autogen_confirm_candidate.$packageId');
  static ValueKey<String> autogenSkipRow(String packageId) =>
      ValueKey<String>('state.autogen_skip.$packageId');
  static ValueKey<String> autogenDiagnosticRow(int index) =>
      ValueKey<String>('state.autogen_diagnostic.$index');
  static ValueKey<String> fdroidCatalogRefreshDiagnosticRow(int index) =>
      ValueKey<String>('state.fdroid_catalog_refresh_diagnostic.$index');
  static ValueKey<String> autogenAppliedRow(String packageId) =>
      ValueKey<String>('state.autogen_applied.$packageId');

  // --- MD3 shell (ui/md3-redesign) ---
  static const listBottomSpacer = ValueKey<String>('state.list_bottom_spacer');
  static const summaryDeviceLines = ValueKey<String>(
    'state.summary_device_lines',
  );
  static const addDevice = ValueKey<String>('devices.add');
  static const settingsSignOut = ValueKey<String>('settings.sign_out');
  static const shellNavigation = ValueKey<String>('shell.navigation');
  static const openUpdates = ValueKey<String>('action.open_updates');
  static const openAddPackage = ValueKey<String>('action.open_add_package');

  // --- Dependencies & autoremove ---
  static const unusedDependenciesSection = ValueKey<String>(
    'section.unused_dependencies',
  );
  static const unusedDependenciesUninstallAll = ValueKey<String>(
    'action.unused_dependencies_uninstall_all',
  );
  static const uninstallAllConfirmDialog = ValueKey<String>(
    'dialog.uninstall_all_confirm',
  );
  static const confirmUninstallAll = ValueKey<String>(
    'action.confirm_uninstall_all',
  );
  static ValueKey<String> unusedDependencyRow(String packageId) =>
      ValueKey<String>('unused_dependency.row.$packageId');
  static ValueKey<String> keepUnusedDependency(String packageId) =>
      ValueKey<String>('action.keep_unused_dependency.$packageId');
  static ValueKey<String> uninstallUnusedDependency(String packageId) =>
      ValueKey<String>('action.uninstall_unused_dependency.$packageId');
  static const detailDependenciesSection = ValueKey<String>(
    'section.detail_dependencies',
  );
  static const detailAutoInstalledBanner = ValueKey<String>(
    'banner.detail_auto_installed',
  );
  static const detailKeepAsManual = ValueKey<String>(
    'action.detail_keep_as_manual',
  );
  static const addPackageRoute = ValueKey<String>('route.add_package');
  static const addPackageInput = ValueKey<String>('input.add_package');
  static const addPackageDetected = ValueKey<String>(
    'state.add_package_detected',
  );
  static const updateAll = ValueKey<String>('action.update_all');
  static const updateSelected = ValueKey<String>('action.update_selected');
  static const selectPackages = ValueKey<String>('action.select_packages');
  static const cancelSelection = ValueKey<String>('action.cancel_selection');
  static const selectionBar = ValueKey<String>('state.selection_bar');
  static const refreshUpdates = ValueKey<String>('action.refresh_updates');
  static const updatesList = ValueKey<String>('state.updates_list');
  static const updatesEmpty = ValueKey<String>('state.updates_empty');
  static const librarySearch = ValueKey<String>('input.library_search');
  static const libraryEmpty = ValueKey<String>('state.library_empty');
  static const detailPane = ValueKey<String>('state.detail_pane');
  static const librarySplitDivider = ValueKey<String>('library.split_divider');
  static const sidebarSplitDivider = ValueKey<String>('shell.sidebar_divider');
  static const detailPlaceholder = ValueKey<String>('state.detail_placeholder');
  static const providersList = ValueKey<String>('state.providers_list');
  static const cleanTasks = ValueKey<String>('action.clean_tasks');
  static const themeModeTile = ValueKey<String>('settings.theme_mode');
  static const dynamicColorSwitch = ValueKey<String>('settings.dynamic_color');
  static const languageTile = ValueKey<String>('settings.language');
  static const backgroundSettings = ValueKey<String>('settings.background');
  static const backgroundChecksSwitch = ValueKey<String>(
    'settings.background_checks',
  );
  static const backgroundIntervalTile = ValueKey<String>(
    'settings.background_interval',
  );
  static const backgroundIntervalDropdown = ValueKey<String>(
    'settings.background_interval_dropdown',
  );
  static const backgroundWifiOnlySwitch = ValueKey<String>(
    'settings.background_wifi_only',
  );
  static const backgroundChargingOnlySwitch = ValueKey<String>(
    'settings.background_charging_only',
  );
  static const notifyUpdatesSwitch = ValueKey<String>(
    'settings.notify_updates',
  );
  static const notificationPermissionTile = ValueKey<String>(
    'settings.notification_permission',
  );
  static const notificationPermissionBadge = ValueKey<String>(
    'settings.notification_permission_badge',
  );
  static const notificationPermissionGrant = ValueKey<String>(
    'settings.notification_permission_grant',
  );
  static const backgroundRunNow = ValueKey<String>(
    'settings.background_run_now',
  );
  static const installationSettings = ValueKey<String>('settings.installation');
  static const installerMethodTile = ValueKey<String>(
    'settings.installer_method',
  );
  static const installerWarning = ValueKey<String>(
    'settings.installer_warning',
  );
  static const shizukuStatusTile = ValueKey<String>('settings.shizuku_status');
  static const shizukuStatusBadge = ValueKey<String>('settings.shizuku_badge');
  static const shizukuRequestPermission = ValueKey<String>(
    'settings.shizuku_request_permission',
  );
  static const rootStatusTile = ValueKey<String>('settings.root_status');
  static const rootStatusBadge = ValueKey<String>('settings.root_badge');
  static const autoDeleteStagedSwitch = ValueKey<String>(
    'settings.auto_delete_staged',
  );
  static ValueKey<String> updateRow(String packageId) =>
      ValueKey<String>('state.update.$packageId');
  static ValueKey<String> rowCheckbox(String packageId) =>
      ValueKey<String>('action.row_checkbox.$packageId');
  static ValueKey<String> rowStatus(String packageId) =>
      ValueKey<String>('state.row_status.$packageId');
  static ValueKey<String> deviceDivider(String deviceId) =>
      ValueKey<String>('state.device_divider.$deviceId');
  static ValueKey<String> platformFilter(String tag) =>
      ValueKey<String>('action.platform_filter.$tag');
  static ValueKey<String> platformTag(String packageId) =>
      ValueKey<String>('state.platform_tag.$packageId');
  static ValueKey<String> libraryFilter(String filter) =>
      ValueKey<String>('action.library_filter.$filter');
  static const magiskRefresh = ValueKey<String>('action.magisk_refresh');
  static const magiskUnavailable = ValueKey<String>('state.magisk_unavailable');
  static const magiskInstalledEmpty = ValueKey<String>(
    'state.magisk_installed_empty',
  );
  static ValueKey<String> magiskModuleRow(String moduleId) =>
      ValueKey<String>('state.magisk_module.$moduleId');

  static const trackingOptions = ValueKey<String>('section.tracking_options');
  static const trackingPinField = ValueKey<String>('field.tracking_pin');
  static const trackingPinSave = ValueKey<String>('action.tracking_pin_save');
  static const trackingPinClear = ValueKey<String>('action.tracking_pin_clear');
  static const trackingBeta = ValueKey<String>('action.tracking_beta');
  static const trackingPrerelease = ValueKey<String>(
    'action.tracking_prerelease',
  );
  static const trackingMask = ValueKey<String>('action.tracking_mask');
  static const trackingTags = ValueKey<String>('field.tracking_tags');
  static const trackingNote = ValueKey<String>('field.tracking_note');
  static const trackingSaveAnnotations = ValueKey<String>(
    'action.tracking_save_annotations',
  );
  static const trackingOpenEditor = ValueKey<String>(
    'action.tracking_open_editor',
  );
  static const trackingError = ValueKey<String>('state.tracking_error');
  static ValueKey<String> taskInstallStatus(String taskId) =>
      ValueKey<String>('task-install-status-$taskId');

  static ValueKey<String> taskAction(String taskId, String action) =>
      ValueKey<String>('action.task.$taskId.$action');
  static ValueKey<String> providerRow(String providerId) =>
      ValueKey<String>('state.provider.$providerId');
  static const grantConfirmSheet = ValueKey<String>('dialog.grant_permissions');
  static const confirmGrant = ValueKey<String>('action.confirm_grant');
  static const cancelGrant = ValueKey<String>('action.cancel_grant');
  static const authorizeAndUpdate = ValueKey<String>(
    'action.authorize_and_update',
  );
  static const authorizeAttention = ValueKey<String>(
    'action.authorize_attention',
  );
  static const detailAuthorizePermission = ValueKey<String>(
    'action.detail_authorize_permission',
  );
  static ValueKey<String> authorizePermission(String packageId) =>
      ValueKey<String>('action.authorize_permission.$packageId');
  static const grantBuiltinSources = ValueKey<String>(
    'action.grant_builtin_sources',
  );
  static ValueKey<String> sourceGrantAll(String sourceId) =>
      ValueKey<String>('action.grant_all.$sourceId');
  static ValueKey<String> revokeSourcePermission(
    String sourceId,
    String permissionId,
  ) => ValueKey<String>('action.revoke.$sourceId.$permissionId');
  // --- Slice 2a: config / entries / hooks / raw editor / repo sync ---
  static const configRoute = ValueKey<String>('route.config');
  static const configRawFileRoute = ValueKey<String>('route.config_raw_file');
  static const configEntriesRoute = ValueKey<String>('route.config_entries');
  static const hooksRoute = ValueKey<String>('route.hooks');
  static const openConfiguration = ValueKey<String>(
    'action.open_configuration',
  );
  static const openHooks = ValueKey<String>('action.open_hooks');
  static const configSimpleControls = ValueKey<String>(
    'state.config_simple_controls',
  );
  static const configAdvancedCard = ValueKey<String>(
    'state.config_advanced_card',
  );
  static const configMakeOptsSlider = ValueKey<String>(
    'input.config_makeopts_slider',
  );
  static const configMakeOptsValue = ValueKey<String>(
    'state.config_makeopts_value',
  );
  static const configMakeOptsPreservedNotice = ValueKey<String>(
    'state.config_makeopts_preserved',
  );
  static const configHttpProxyField = ValueKey<String>(
    'input.config_http_proxy',
  );
  static const configHttpsProxyField = ValueKey<String>(
    'input.config_https_proxy',
  );
  static const configSaveProxy = ValueKey<String>('action.config_save_proxy');
  static const configConflictBanner = ValueKey<String>(
    'state.config_conflict_banner',
  );
  static const configReloadButton = ValueKey<String>('action.config_reload');
  static const configRawEditorField = ValueKey<String>(
    'input.config_raw_editor',
  );
  static const configRawSaveButton = ValueKey<String>('action.config_raw_save');
  static const configCodeEditor = ValueKey<String>('input.config_code_editor');
  static const configEditorUndo = ValueKey<String>('action.config_editor_undo');
  static const configEditorRedo = ValueKey<String>('action.config_editor_redo');
  static const configEditorWrapToggle = ValueKey<String>(
    'action.config_editor_wrap',
  );
  static const configEditorComplete = ValueKey<String>(
    'action.config_editor_complete',
  );
  static const configEditorHover = ValueKey<String>(
    'action.config_editor_hover',
  );
  static const configEditorCheck = ValueKey<String>(
    'action.config_editor_check',
  );
  static const configEditorFormatInfo = ValueKey<String>(
    'action.config_editor_format_info',
  );
  static const configEditorDiagnosticsBanner = ValueKey<String>(
    'state.config_editor_diagnostics_banner',
  );
  static const configEditorAutocompletePopup = ValueKey<String>(
    'state.config_editor_autocomplete_popup',
  );
  static const configEditorHoverSheet = ValueKey<String>(
    'sheet.config_editor_hover',
  );
  static const configEditorSyntaxBadge = ValueKey<String>(
    'state.config_editor_syntax',
  );
  static const configEditorCursorPosition = ValueKey<String>(
    'state.config_editor_cursor',
  );
  static const configAddEntryButton = ValueKey<String>(
    'action.config_add_entry',
  );
  static const repoSyncButton = ValueKey<String>('action.repo_sync');
  static const repoSyncSheet = ValueKey<String>('dialog.repo_sync');
  static ValueKey<String> repoSyncRow(String repo) =>
      ValueKey<String>('state.repo_sync.$repo');
  static ValueKey<String> hookFileSwitch(String file) =>
      ValueKey<String>('action.hook_file_switch.$file');
  static ValueKey<String> hookFunctionSwitch(String file, String fn) =>
      ValueKey<String>('action.hook_fn_switch.$file.$fn');
  static ValueKey<String> hookOpenEditor(String file) =>
      ValueKey<String>('action.hook_open_editor.$file');
  static ValueKey<String> configFileTile(String path) =>
      ValueKey<String>('state.config_file.$path');
  static ValueKey<String> configEntryCard(int line) =>
      ValueKey<String>('state.config_entry.$line');
  static ValueKey<String> configEntryPinBadge(int line) =>
      ValueKey<String>('state.config_entry_pin.$line');
  static ValueKey<String> configEntryVersionBadge(int line) =>
      ValueKey<String>('state.config_entry_version.$line');

  static const providerSetupSection = ValueKey<String>(
    'section.provider_setup',
  );
  static const providerSetupList = ValueKey<String>('list.provider_setup');
  static const providerSetupSheet = ValueKey<String>('sheet.provider_setup');
  static const providerSetupSubmit = ValueKey<String>(
    'action.provider_setup.submit',
  );
  static const providerSetupCancel = ValueKey<String>(
    'action.provider_setup.cancel',
  );
  static const providerSetupRetry = ValueKey<String>(
    'action.provider_setup.retry',
  );
  static const providerSetupFallback = ValueKey<String>(
    'action.provider_setup.fallback',
  );
  static const providerSetupCopyCode = ValueKey<String>(
    'action.provider_setup.copy_code',
  );
  static const providerSetupOpenWeb = ValueKey<String>(
    'action.provider_setup.open_web',
  );
  static const providerSetupProbeHost = ValueKey<String>(
    'action.provider_setup.probe_host',
  );
  static const providerSetupDoneReset = ValueKey<String>(
    'action.provider_setup.done_reset',
  );
  static const providerSetupDoneSwitchMode = ValueKey<String>(
    'action.provider_setup.done_switch_mode',
  );
  static ValueKey<String> providerSetupCard(String id) =>
      ValueKey<String>('state.provider_setup.$id');
  static ValueKey<String> providerSetupQuickStart(String id) =>
      ValueKey<String>('action.provider_setup.quick_start.$id');
  static ValueKey<String> providerSetupConfigure(String id) =>
      ValueKey<String>('action.provider_setup.configure.$id');
  static ValueKey<String> providerSetupReset(String id) =>
      ValueKey<String>('action.provider_setup.reset.$id');
  static ValueKey<String> providerSetupModeChip(
    String providerId,
    String modeId,
  ) => ValueKey<String>('action.provider_setup.mode.$providerId.$modeId');
  static ValueKey<String> providerSetupStep(String kind) =>
      ValueKey<String>('state.provider_setup.step.$kind');
  static ValueKey<String> providerSetupField(String id) =>
      ValueKey<String>('input.provider_setup.field.$id');
  static ValueKey<String> providerSetupChoice(String id) =>
      ValueKey<String>('action.provider_setup.choice.$id');
  static const logsRefresh = ValueKey<String>('action.logs_refresh');
  static const logsTail = ValueKey<String>('action.logs_tail');
  static const logsCopy = ValueKey<String>('action.logs_copy');
  static const logsClear = ValueKey<String>('action.logs_clear');
  static const logsClearDialog = ValueKey<String>('dialog.logs_clear');
  static const logsClearConfirm = ValueKey<String>('action.logs_clear_confirm');
  static const logsSearch = ValueKey<String>('input.logs_search');
  static const logsLevelAll = ValueKey<String>('action.logs_level_all');
  static const logsLevelInfo = ValueKey<String>('action.logs_level_info');
  static const logsLevelWarn = ValueKey<String>('action.logs_level_warn');
  static const logsLevelError = ValueKey<String>('action.logs_level_error');
  static const logsStats = ValueKey<String>('state.logs_stats');
  static const logsError = ValueKey<String>('state.logs_error');
  static const logsList = ValueKey<String>('state.logs_list');
  static ValueKey<String> logsEntry(int id) =>
      ValueKey<String>('state.logs_entry.$id');
  static ValueKey<String> logsEntryFields(int id) =>
      ValueKey<String>('state.logs_entry_fields.$id');
  static ValueKey<String> discoverStoreRow(String id) =>
      ValueKey<String>('row.discover_store.$id');
  static ValueKey<String> discoverForgeRow(String id) =>
      ValueKey<String>('row.discover_forge.$id');
  static ValueKey<String> discoverGroupHeader(String id) =>
      ValueKey<String>('header.discover_group.$id');
  static ValueKey<String> discoverPatPanel(String id) =>
      ValueKey<String>('panel.discover_pat.$id');
  static ValueKey<String> discoverBindPatFor(String id) =>
      ValueKey<String>('action.discover_bind_pat.$id');
  static ValueKey<String> discoverChangePatFor(String id) =>
      ValueKey<String>('action.discover_change_pat.$id');
  static ValueKey<String> discoverRemovePatFor(String id) =>
      ValueKey<String>('action.discover_remove_pat.$id');
  static ValueKey<String> discoverCheckScopesFor(String id) =>
      ValueKey<String>('action.discover_check_scopes.$id');
  static const librarySystemPackages = ValueKey<String>(
    'action.library_system_packages',
  );

  static const discoverRoute = ValueKey<String>('route.discover');
  static const discoverReload = ValueKey<String>('action.discover_reload');
  static const discoverSearch = ValueKey<String>('input.discover_search');
  static const discoverList = ValueKey<String>('state.discover_list');
  static const discoverUnavailable = ValueKey<String>(
    'state.discover_unavailable',
  );
  static const discoverNoMatches = ValueKey<String>(
    'state.discover_no_matches',
  );
  static const discoverResultCount = ValueKey<String>('state.discover_count');
  static const discoverOfficialAdd = ValueKey<String>(
    'action.discover_official_add',
  );
  static const discoverSyncError = ValueKey<String>(
    'state.discover_sync_error',
  );
  static const updatesEmptyImport = ValueKey<String>(
    'action.updates_empty_import',
  );
  static const discoverOfficialConfigured = ValueKey<String>(
    'state.discover_official_configured',
  );
  static const sourcesOpenDiscover = ValueKey<String>(
    'action.sources_discover',
  );
  static const addPackageDiscover = ValueKey<String>(
    'action.add_package_discover',
  );
  static const discoverRepoStatus = ValueKey<String>(
    'state.discover_repo_status',
  );
  static ValueKey<String> discoverRepoStatusRow(String repo) =>
      ValueKey<String>('state.discover_repo_status.$repo');
  static const discoverInvalidPackages = ValueKey<String>(
    'state.discover_invalid_packages',
  );
  static ValueKey<String> discoverFilter(String category) =>
      ValueKey<String>('action.discover_filter.$category');
  static ValueKey<String> discoverRow(String repo, String packageId) =>
      ValueKey<String>('row.discover.$repo.$packageId');
  static ValueKey<String> discoverTrackToggle(String packageId) =>
      ValueKey<String>('action.discover_track.$packageId');
  static ValueKey<String> discoverTrackedBadge(String packageId) =>
      ValueKey<String>('state.discover_tracked.$packageId');
  static ValueKey<String> providerSetupPermissions(String providerId) =>
      ValueKey<String>('action.provider_setup_permissions.$providerId');

  static const nodeIdTile = ValueKey<String>('action.node_id');
  static const nodeIdField = ValueKey<String>('field.node_id');
  static const nodeIdRandom = ValueKey<String>('action.node_id_random');
  static const nodeIdConfirm = ValueKey<String>('action.node_id_confirm');
  static const restoreNodeId = ValueKey<String>('action.restore_node_id');
  static const restoreNodeIdHelp = ValueKey<String>(
    'action.restore_node_id_help',
  );
  static const openBackup = ValueKey<String>('action.open_backup');
  static const dataBackupRoute = ValueKey<String>('route.data_backup');
  static const backupProgress = ValueKey<String>('state.backup_progress');
  static const backupStatus = ValueKey<String>('state.backup_status');
  static const backupExport = ValueKey<String>('action.backup_export');
  static const backupImport = ValueKey<String>('action.backup_import');
  static const backupPasteField = ValueKey<String>('field.backup_paste');
  static const backupPasteConfirm = ValueKey<String>(
    'action.backup_paste_confirm',
  );
  static const backupRestoreConfirm = ValueKey<String>(
    'action.backup_restore_confirm',
  );
  static const webdavUrl = ValueKey<String>('field.webdav_url');
  static const webdavPath = ValueKey<String>('field.webdav_path');
  static const webdavFilename = ValueKey<String>('field.webdav_filename');
  static const webdavUsername = ValueKey<String>('field.webdav_username');
  static const webdavPassword = ValueKey<String>('field.webdav_password');
  static const webdavSave = ValueKey<String>('action.webdav_save');
  static const webdavTest = ValueKey<String>('action.webdav_test');
  static const webdavUpload = ValueKey<String>('action.webdav_upload');
  static const webdavRestore = ValueKey<String>('action.webdav_restore');
  static const webdavList = ValueKey<String>('action.webdav_list');
  static const peerReconcile = ValueKey<String>('action.peer_reconcile');
  static const peerReconcileSeconds = ValueKey<String>(
    'field.peer_reconcile_seconds',
  );
  static const peerReconcileSave = ValueKey<String>(
    'action.peer_reconcile_save',
  );
  static const pairingDefaults = ValueKey<String>('action.pairing_defaults');
  static const pairingVerified = ValueKey<String>('field.pairing_verified');
  static const pairingContinue = ValueKey<String>('action.pairing_continue');
  static ValueKey<String> pairingPermission(String id) =>
      ValueKey<String>('field.pairing_permission.$id');
  static const deviceNameField = ValueKey<String>('field.device_name');
  static const deviceUrlField = ValueKey<String>('field.device_url');
  static const deviceDialogSave = ValueKey<String>('action.device_save');
  static const deviceSaveLater = ValueKey<String>('action.device_save_later');
  static const deviceDialogStatus = ValueKey<String>('state.device_dialog');
  static ValueKey<String> deviceRow(String id) =>
      ValueKey<String>('row.device.$id');
  static ValueKey<String> devicePermissions(String id) =>
      ValueKey<String>('action.device_permissions.$id');
  static ValueKey<String> deviceInventory(String id) =>
      ValueKey<String>('action.device_inventory.$id');
  static ValueKey<String> deviceSubscription(String id) =>
      ValueKey<String>('action.device_subscription.$id');
  static ValueKey<String> deviceUnpair(String id) =>
      ValueKey<String>('action.device_unpair.$id');
  static ValueKey<String> deviceEdit(String id) =>
      ValueKey<String>('action.device_edit.$id');
  static ValueKey<String> deviceRemove(String id) =>
      ValueKey<String>('action.device_remove.$id');
  static ValueKey<String> deviceStatus(String id) =>
      ValueKey<String>('state.device_status.$id');

  static ValueKey<String> providerSetupRow(String id) =>
      ValueKey<String>('row.provider_setup.$id');
  static const providerDetailRoute = ValueKey<String>('route.provider_detail');
  static const sourcesPermissionsRow = ValueKey<String>(
    'row.sources_permissions',
  );
  static const sourcesDevicesRow = ValueKey<String>('row.sources_devices');
  static const permissionsRoute = ValueKey<String>('route.permissions');
  static const devicesRoute = ValueKey<String>('route.devices');
  static const grantAllPermissions = ValueKey<String>(
    'action.grant_all_permissions',
  );
  static ValueKey<String> globalPermissionRow(String id) =>
      ValueKey<String>('row.global_permission.$id');
  static ValueKey<String> grantPermission(String id) =>
      ValueKey<String>('action.grant_permission.$id');
  static ValueKey<String> revokePermission(String id) =>
      ValueKey<String>('action.revoke_permission.$id');
  static const settingsBackgroundRow = ValueKey<String>(
    'row.settings_background',
  );
  static const settingsInstallationRow = ValueKey<String>(
    'row.settings_installation',
  );
  static const settingsDevicesRow = ValueKey<String>('row.settings_devices');
  static const backgroundSettingsRoute = ValueKey<String>(
    'route.background_settings',
  );
  static const installationSettingsRoute = ValueKey<String>(
    'route.installation_settings',
  );
  static const detailPermissionBanner = ValueKey<String>(
    'banner.detail_permission',
  );

  static const settingsNetworkTlsRow = ValueKey<String>(
    'settings.network_tls_row',
  );
  static const networkTlsRoute = ValueKey<String>('route.network_tls');
  static const tlsPrioritySegment = ValueKey<String>('network.tls_priority');
  static const tlsAddCaButton = ValueKey<String>('network.tls_add_ca');
  static const serverExposeSwitch = ValueKey<String>('network.server_expose');
  static const serverAllowlistSwitch = ValueKey<String>(
    'network.server_allowlist',
  );
  static const serverAddIpButton = ValueKey<String>('network.server_add_ip');
  static const serverSaveButton = ValueKey<String>('network.server_save');
  static const backupReplaceSwitch = ValueKey<String>('backup.replace_mode');
  static const backupReplaceConfirm = ValueKey<String>(
    'backup.replace_confirm',
  );

  static const openDiscover = ValueKey<String>('action.open_discover');
  static const openSources = ValueKey<String>('action.open_sources');
  static const libraryStatusBar = ValueKey<String>('state.library_status_bar');
  static const libraryCheckUpdatesButton = ValueKey<String>(
    'action.library_check_updates',
  );
  static const libraryUpdatesSection = ValueKey<String>(
    'section.library_updates',
  );
  static const libraryUpdatesToggle = ValueKey<String>(
    'action.library_updates_toggle',
  );
  static const libraryUpToDateSection = ValueKey<String>(
    'section.library_up_to_date',
  );
  static const libraryUpToDateToggle = ValueKey<String>(
    'action.library_up_to_date_toggle',
  );
  static const inlineTasksSection = ValueKey<String>('section.inline_tasks');
  static const discoverDirectAddCard = ValueKey<String>(
    'card.discover_direct_add',
  );
  static const discoverStarredSection = ValueKey<String>(
    'section.discover_starred',
  );
  static ValueKey<String> discoverStarredRow(String fullName) =>
      ValueKey<String>('row.discover_starred.$fullName');
  static ValueKey<String> discoverStarredAdd(String fullName) =>
      ValueKey<String>('action.discover_starred_add.$fullName');
  static const tokenScopesDialog = ValueKey<String>('dialog.token_scopes');
  static const tokenScopesInfoButton = ValueKey<String>(
    'action.token_scopes_info',
  );
  static const tokenScopesRawIds = ValueKey<String>('state.token_scopes_raw');
  static ValueKey<String> sourceGroupSection(String groupId) =>
      ValueKey<String>('section.source_group.$groupId');
  static ValueKey<String> discoverSourceGroupChip(String groupId) =>
      ValueKey<String>('chip.discover_source_group.$groupId');
  static const unsavedChangesDialog = ValueKey<String>(
    'dialog.unsaved_changes',
  );
  static const unsavedChangesSave = ValueKey<String>(
    'action.unsaved_changes.save',
  );
  static const unsavedChangesDiscard = ValueKey<String>(
    'action.unsaved_changes.discard',
  );
  static const unsavedChangesCancel = ValueKey<String>(
    'action.unsaved_changes.cancel',
  );
  static const sourcesGroupAppStores = ValueKey<String>(
    'section.sources_group.app_stores',
  );
  static const sourcesGroupCodeHosting = ValueKey<String>(
    'section.sources_group.code_hosting',
  );
  static const discoverGroupAppStores = ValueKey<String>(
    'chip.discover_group.app_stores',
  );
  static const discoverGroupCodeHosting = ValueKey<String>(
    'chip.discover_group.code_hosting',
  );
  static const libraryInProgressSection = ValueKey<String>(
    'section.library_in_progress',
  );
  static ValueKey<String> providerCheckScopes(String providerId) =>
      ValueKey<String>('action.provider_check_scopes.$providerId');
}
