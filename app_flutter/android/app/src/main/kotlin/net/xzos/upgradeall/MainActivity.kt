package net.xzos.upgradeall

import android.app.Activity
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import android.content.Intent
import android.os.Handler
import android.os.Looper
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors
import net.xzos.upgradeall.getter.NativeLib
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    private val pairingScanner = PairingScanner(this)
    private val legacyRoom = LegacyRoomImportPreparer()
    private val legacyCopy get() = File(noBackupFilesDir, "legacy-room/$LEGACY_ROOM_DB_NAME")
    private val getterBridgeExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    @Volatile
    private var runtimeEventSink: EventChannel.EventSink? = null
    private val nativeLib by lazy { NativeLib() }
    private var hostBridgeHandler: HostBridgeChannelHandler? = null
    private var pendingSafExport: PendingSafExport? = null
    private var pendingBackupExport: PendingBackupExport? = null
    private var pendingBackupImport: MethodChannel.Result? = null

    private class PendingBackupExport(val content: String, val result: MethodChannel.Result)

    private class PendingSafExport(val sourcePath: String, val result: MethodChannel.Result)
    @Volatile
    private var pendingPlayWebLoginResult: MethodChannel.Result? = null
    @Volatile
    private var bridgeInitialized = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // Draw edge to edge behind transparent system bars on every supported
        // Android version (API 35+ enforces this anyway). Without it the
        // status bar / camera cutout area can stay an opaque black strip.
        WindowCompat.setDecorFitsSystemWindows(window, false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode =
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                        WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
                    } else {
                        WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
                    }
            }
        }
        super.onCreate(savedInstanceState)
        // FlutterActivity.onCreate ends with
        // configureStatusBarForFullscreenFlutterExperience(), which paints the
        // status bar translucent black (0x40000000) on API < 35 and resets the
        // decor system UI flags. That showed as a gray status bar and black
        // navigation bar for the frames between activity start and Flutter's
        // first frame. Restore the transparent edge-to-edge bars right away.
        restoreTransparentSystemBars()
        applySystemBarAppearance()
    }

    @Suppress("DEPRECATION")
    private fun restoreTransparentSystemBars() {
        window.addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS)
        window.clearFlags(
            WindowManager.LayoutParams.FLAG_TRANSLUCENT_STATUS or
                WindowManager.LayoutParams.FLAG_TRANSLUCENT_NAVIGATION,
        )
        window.statusBarColor = android.graphics.Color.TRANSPARENT
        window.navigationBarColor = android.graphics.Color.TRANSPARENT
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }

    /**
     * Whether the Flutter UI is currently dark. Null until Dart reports it;
     * before that the system (launch theme) night mode decides.
     */
    private var systemBarsDark: Boolean? = null

    /**
     * Status / navigation bar icons must contrast with the app surface:
     * light icons on the dark theme, dark icons on the light theme. The
     * launch theme sets this for the system night mode, and Dart reports the
     * effective in-app theme (which the user can override) once it runs.
     */
    private fun applySystemBarAppearance() {
        val dark = systemBarsDark
            ?: ((resources.configuration.uiMode and android.content.res.Configuration.UI_MODE_NIGHT_MASK) ==
                android.content.res.Configuration.UI_MODE_NIGHT_YES)
        val controller = WindowCompat.getInsetsController(window, window.decorView)
        controller.isAppearanceLightStatusBars = !dark
        controller.isAppearanceLightNavigationBars = !dark
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.isStatusBarContrastEnforced = false
            window.isNavigationBarContrastEnforced = false
        }
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        // Returning from another activity (file picker, installer, settings)
        // can restore the theme defaults; re-apply the app's appearance.
        if (hasFocus) applySystemBarAppearance()
    }

    override fun onResume() {
        super.onResume()
        applySystemBarAppearance()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val bridgeHandler = HostBridgeChannelHandler(
            applicationContext,
            { result -> launchPlayWebLogin(result) },
            { intent, sourcePath, result -> launchSafExport(intent, sourcePath, result) },
            { result -> requestNotificationPermission(result) },
            { intent, content, result -> launchBackupExport(intent, content, result) },
            { intent, result -> launchBackupImport(intent, result) },
        )
        LaunchDestination.record(intent)
        UpdateNotifications.ensureChannels(applicationContext)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "net.xzos.upgradeall/pairing_scan").setMethodCallHandler(pairingScanner)
        net.xzos.upgradeall.telemetry.TelemetryBridge.register(messenger)
        MethodChannel(messenger, "net.xzos.upgradeall/window").setMethodCallHandler { call, result ->
            when (call.method) {
                "isScreenRound" -> result.success(resources.configuration.isScreenRound)
                "setSystemBarsDark" -> {
                    val dark = call.arguments as? Boolean
                    if (dark == null) {
                        result.error("window.invalid_argument", "setSystemBarsDark expects a bool", null)
                    } else {
                        systemBarsDark = dark
                        applySystemBarAppearance()
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(messenger, "net.xzos.upgradeall/appearance").setMethodCallHandler { call, result ->
            val prefs = getSharedPreferences(AppPreferences.PREFS_NAME, MODE_PRIVATE)
            when (call.method) {
                "read" -> result.success(AppPreferences.read(prefs))
                "save" -> {
                    AppPreferences.save(prefs, call.arguments as Map<*, *>)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(messenger, "net.xzos.upgradeall/user_certificates").setMethodCallHandler { call, result ->
            if (call.method != "getUserCertificates") {
                result.notImplemented()
            } else {
                Thread {
                    try {
                        val store = java.security.KeyStore.getInstance("AndroidCAStore")
                        store.load(null)
                        val certificates = store.aliases().toList()
                            .filter { it.startsWith("user:") }
                            .mapNotNull { store.getCertificate(it)?.encoded }
                        mainHandler.post { result.success(certificates) }
                    } catch (e: Exception) {
                        mainHandler.post {
                            result.error("user_certificates_unavailable", e.message, null)
                        }
                    }
                }.start()
            }
        }
        bridgeHandler.register(messenger)
        AppMaintenance(this).register(messenger)
        MethodChannel(messenger, "net.xzos.upgradeall/autogen_platform").setMethodCallHandler { call, result ->
            when (call.method) {
                "listInstalledApps" -> getterBridgeExecutor.execute {
                    try {
                        val includeSystem = (call.arguments as? Map<*, *>)?.get("include_system_apps") as? Boolean ?: false
                        val json = AutogenPlatform.listInstalledApps(applicationContext, includeSystem)
                        mainHandler.post { result.success(json) }
                    } catch (error: Exception) {
                        mainHandler.post { result.error("autogen.installed_apps_failed", error.message, null) }
                    }
                }
                "writeGitlabAutogenPackage" -> getterBridgeExecutor.execute {
                    try {
                        val args = call.arguments as? Map<*, *>
                            ?: throw IllegalArgumentException("arguments are required")
                        val json = AutogenPlatform.writeGitlabPackage(getterDataDir(), args)
                        mainHandler.post { result.success(json) }
                    } catch (error: Exception) {
                        mainHandler.post { result.error("autogen.gitlab_write_failed", error.message, null) }
                    }
                }
                else -> result.notImplemented()
            }
        }
        hostBridgeHandler = bridgeHandler
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            RUNTIME_NOTIFICATION_CHANNEL,
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    runtimeEventSink = events
                    emitRuntimeNotifications()
                }

                override fun onCancel(arguments: Any?) {
                    runtimeEventSink = null
                }
            },
        )

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            GETTER_BRIDGE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "initializeBridge" -> runGetterBridge(result) {
                    val response = nativeLib.initializeBridge(applicationContext)
                    bridgeInitialized = true
                    response
                }

                "prepareInstall" -> runGetterBridge(result) {
                    val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
                    nativeLib.prepareInstall(
                        GetterBridgeRequestBuilder.prepareInstallRequest(
                            getterDataDir().absolutePath,
                            args,
                        ),
                    )
                }

                "previewInstalledAutogen" -> runGetterBridge(result) {
                    nativeLib.previewInstalledAutogen(
                        applicationContext,
                        previewInstalledAutogenRequest(call),
                    )
                }

                "applyInstalledAutogen" -> runGetterBridge(result) {
                    nativeLib.applyInstalledAutogen(applyInstalledAutogenRequest(call))
                }

                "previewFreshInstallSetup" -> runGetterBridge(result) {
                    nativeLib.previewFreshInstallSetup(
                        applicationContext,
                        withGetterDataDir(
                            GetterBridgeRequestBuilder.freshInstallSetupPreviewRequest(
                                call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>(),
                            ),
                        ),
                    )
                }

                "applyFreshInstallSetup" -> runGetterBridge(result) {
                    nativeLib.applyFreshInstallSetup(
                        withGetterDataDir(
                            GetterBridgeRequestBuilder.freshInstallSetupApplyRequest(
                                call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>(),
                            ),
                        ),
                    )
                }

                "previewInstalledFdroidAutogen" -> runGetterBridge(result) {
                    nativeLib.previewInstalledFdroidAutogen(
                        applicationContext,
                        previewInstalledAutogenRequest(call),
                    )
                }

                "applyInstalledFdroidAutogen" -> runGetterBridge(result) {
                    nativeLib.applyInstalledFdroidAutogen(applyInstalledAutogenRequest(call))
                }

                "previewGithubAutogen" -> runGetterBridge(result) {
                    nativeLib.previewGithubAutogen(
                        applicationContext,
                        previewGithubAutogenRequest(call),
                    )
                }

                "applyGithubAutogen" -> runGetterBridge(result) {
                    nativeLib.applyGithubAutogen(applyGithubAutogenRequest(call))
                }

                "previewFdroidAutogen" -> runGetterBridge(result) {
                    nativeLib.previewFdroidAutogen(previewFdroidAutogenRequest(call))
                }

                "applyFdroidAutogen" -> runGetterBridge(result) {
                    nativeLib.applyFdroidAutogen(applyFdroidAutogenRequest(call))
                }

                "refreshDefaultFdroidCatalogCache" -> runGetterBridge(result) {
                    nativeLib.refreshDefaultFdroidCatalogCache(
                        applicationContext,
                        GetterBridgeRequestBuilder.fdroidCatalogRefreshRequest(
                            getterDataDir().absolutePath,
                        ),
                    )
                }

                "importLegacyRoomDatabase" -> runGetterBridge(result) {
                    legacyRoom.consume(legacyCopy, call.argument<String>("database_path")) {
                        nativeLib.importLegacyRoomDatabase(importLegacyRoomDatabaseRequest(call))
                    }
                }

                "legacyReportList" -> runGetterBridge(result) {
                    nativeLib.legacyReportList(legacyReportListRequest())
                }

                "startup" -> runGetterBridge(result) {
                    bridgeInitialized = true
                    nativeLib.startup(
                        applicationContext,
                        GetterBridgeRequestBuilder.startupRequest(
                            getterDataDir().absolutePath,
                            call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>(),
                        ),
                    )
                }

                "readOperation" -> runGetterBridge(result) {
                    nativeLib.readOperation(readOperationRequest(call))
                }

                "runtimeOperation" -> runGetterBridge(result, emitRuntimeNotifications = true) {
                    ensureBridgeInitialized()
                    nativeLib.runtimeOperation(runtimeOperationRequest(call))
                }

                "jsonRpc" -> runGetterBridge(result) {
                    val args = call.arguments as? Map<*, *>
                        ?: throw IllegalArgumentException("jsonRpc arguments are required")
                    val request = args["request"] as? String
                        ?: throw IllegalArgumentException("request is required")
                    ensureBridgeInitialized()
                    nativeLib.jsonRpc(getterDataDir().absolutePath, request)
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            LEGACY_MIGRATION_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "prepareLegacyRoomImport" -> {
                    getterBridgeExecutor.execute {
                        try {
                            val candidate = prepareLegacyRoomImport()
                            mainHandler.post { result.success(candidate) }
                        } catch (_: Exception) {
                            mainHandler.post {
                                result.error(
                                    "legacy.prepare_failed",
                                    "Failed to prepare legacy data",
                                    null,
                                )
                            }
                        }
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun launchPlayWebLogin(result: MethodChannel.Result) {
        if (pendingPlayWebLoginResult != null) {
            result.success(
                JSONObject()
                    .put("ok", false)
                    .put("error_code", "already_in_progress")
                    .put("message", "Google sign-in is already open.")
                    .toString(),
            )
            return
        }
        pendingPlayWebLoginResult = result
        @Suppress("DEPRECATION")
        startActivityForResult(
            Intent(this, PlayWebLoginActivity::class.java),
            REQUEST_PLAY_WEB_LOGIN,
        )
    }

    private fun launchSafExport(intent: Intent, sourcePath: String, result: MethodChannel.Result) {
        if (pendingSafExport != null) {
            result.success(
                InstallLogic.installResultJson(
                    installer = "saf_export",
                    status = "failure",
                    message = "Another export is already open.",
                    errorCode = "already_in_progress",
                ).toString(),
            )
            return
        }
        pendingSafExport = PendingSafExport(sourcePath, result)
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQUEST_SAF_EXPORT)
        } catch (e: Exception) {
            pendingSafExport = null
            result.success(
                InstallLogic.installResultJson(
                    installer = "saf_export",
                    status = "failure",
                    message = e.message ?: "Cannot open the document picker",
                    errorCode = "unavailable",
                ).toString(),
            )
        }
    }

    private fun launchBackupExport(intent: Intent, content: String, result: MethodChannel.Result) {
        if (pendingBackupExport != null) {
            result.success(
                JSONObject()
                    .put("ok", false)
                    .put("status", "failure")
                    .put("error_code", "already_in_progress")
                    .put("message", "Another backup export is already open.")
                    .toString(),
            )
            return
        }
        pendingBackupExport = PendingBackupExport(content, result)
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQUEST_BACKUP_EXPORT)
        } catch (e: Exception) {
            pendingBackupExport = null
            result.success(
                JSONObject()
                    .put("ok", false)
                    .put("status", "failure")
                    .put("error_code", "unavailable")
                    .put("message", e.message ?: "Cannot open the document picker")
                    .toString(),
            )
        }
    }

    private fun launchBackupImport(intent: Intent, result: MethodChannel.Result) {
        if (pendingBackupImport != null) {
            result.success(
                JSONObject()
                    .put("ok", false)
                    .put("status", "failure")
                    .put("error_code", "already_in_progress")
                    .put("message", "Another backup import is already open.")
                    .toString(),
            )
            return
        }
        pendingBackupImport = result
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQUEST_BACKUP_IMPORT)
        } catch (e: Exception) {
            pendingBackupImport = null
            result.success(
                JSONObject()
                    .put("ok", false)
                    .put("status", "failure")
                    .put("error_code", "unavailable")
                    .put("message", e.message ?: "Cannot open the document picker")
                    .toString(),
            )
        }
    }

    private var pendingNotificationPermission: MethodChannel.Result? = null

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (android.os.Build.VERSION.SDK_INT < 33 || UpdateNotifications.permissionGranted(this)) {
            result.success(UpdateNotifications.permissionStatusJson(this, requested = false).toString())
            return
        }
        pendingNotificationPermission?.success(
            UpdateNotifications.permissionStatusJson(this, requested = false).toString(),
        )
        pendingNotificationPermission = result
        try {
            requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), REQUEST_POST_NOTIFICATIONS)
        } catch (e: Exception) {
            pendingNotificationPermission = null
            result.success(UpdateNotifications.permissionStatusJson(this, requested = false).toString())
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (requestCode == REQUEST_POST_NOTIFICATIONS) {
            val pending = pendingNotificationPermission
            pendingNotificationPermission = null
            if (pending != null) {
                val handler = hostBridgeHandler
                if (handler != null) {
                    handler.completeNotificationPermissionRequest(pending)
                } else {
                    pending.success(UpdateNotifications.permissionStatusJson(this, requested = true).toString())
                }
            }
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        LaunchDestination.record(intent)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == PairingScanner.REQUEST_CODE) {
            pairingScanner.complete(resultCode, data)
            return
        }
        if (requestCode == REQUEST_BACKUP_EXPORT) {
            val pending = pendingBackupExport
            pendingBackupExport = null
            if (pending != null) {
                val handler = hostBridgeHandler
                if (handler != null) {
                    handler.completeBackupExport(pending.content, resultCode, data?.data, pending.result)
                } else {
                    pending.result.success(
                        JSONObject().put("ok", false).put("status", "cancelled").toString(),
                    )
                }
            }
            return
        }
        if (requestCode == REQUEST_BACKUP_IMPORT) {
            val pending = pendingBackupImport
            pendingBackupImport = null
            if (pending != null) {
                val handler = hostBridgeHandler
                if (handler != null) {
                    handler.completeBackupImport(resultCode, data?.data, pending)
                } else {
                    pending.success(
                        JSONObject().put("ok", false).put("status", "cancelled").toString(),
                    )
                }
            }
            return
        }
        if (requestCode == REQUEST_SAF_EXPORT) {
            val pending = pendingSafExport
            pendingSafExport = null
            if (pending != null) {
                val handler = hostBridgeHandler
                if (handler != null) {
                    handler.completeSafExport(pending.sourcePath, resultCode, data?.data, pending.result)
                } else {
                    pending.result.success(ArtifactExport.exportCancelledJson().toString())
                }
            }
            return
        }
        if (requestCode == REQUEST_PLAY_WEB_LOGIN) {
            val pending = pendingPlayWebLoginResult
            pendingPlayWebLoginResult = null
            if (pending != null) {
                val email = data?.getStringExtra(PlayWebLoginActivity.EXTRA_EMAIL)
                val oauthToken = data?.getStringExtra(PlayWebLoginActivity.EXTRA_OAUTH_TOKEN)
                val handler = hostBridgeHandler
                if (handler != null) {
                    handler.completePlayWebLogin(resultCode, email, oauthToken, pending)
                } else {
                    pending.success(
                        JSONObject()
                            .put("ok", false)
                            .put("cancelled", resultCode != Activity.RESULT_OK)
                            .put("error_code", "unavailable")
                            .put("message", "Host bridge is no longer active.")
                            .toString(),
                    )
                }
            }
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        pairingScanner.cancel()
        pairingScanner.complete(Activity.RESULT_CANCELED, null)
        pendingPlayWebLoginResult?.let { pending ->
            pendingPlayWebLoginResult = null
            pending.success(
                JSONObject()
                    .put("ok", false)
                    .put("cancelled", true)
                    .put("error_code", "cancelled")
                    .put("message", "Host activity was destroyed.")
                    .toString(),
            )
        }
        pendingSafExport?.let { pending ->
            pendingSafExport = null
            pending.result.success(ArtifactExport.exportCancelledJson().toString())
        }
        hostBridgeHandler?.dispose()
        hostBridgeHandler = null
        getterBridgeExecutor.shutdown()
        super.onDestroy()
    }

    private fun runGetterBridge(
        result: MethodChannel.Result,
        emitRuntimeNotifications: Boolean = false,
        operation: () -> String,
    ) {
        getterBridgeExecutor.execute {
            try {
                val response = operation()
                val notifications = if (emitRuntimeNotifications) {
                    drainRuntimeNotificationEvents()
                } else {
                    emptyList<String>()
                }
                mainHandler.post {
                    result.success(response)
                    emitRuntimeNotifications(notifications)
                }
            } catch (error: LinkageError) {
                // Only on failure: a missing or wrong-architecture libapi_proxy.so
                // (for example a per-ABI APK installed on another architecture)
                // is reported with this device's exact ABIs so Flutter can tell
                // the user which package to download.
                val code = NativeLibraryLoadFailure.errorCode(error)
                val details = if (code == NativeLibraryLoadFailure.ABI_MISMATCH_CODE) {
                    NativeLibraryLoadFailure.deviceAbiDetails(
                        Build.SUPPORTED_ABIS,
                        NativeLibraryLoadFailure.rootMessage(error),
                    )
                } else {
                    null
                }
                mainHandler.post {
                    result.error(
                        code,
                        NativeLibraryLoadFailure.rootMessage(error)
                            ?: "Getter native bridge is unavailable",
                        details,
                    )
                }
            } catch (error: Exception) {
                mainHandler.post {
                    result.error(
                        "bridge.call_failed",
                        error.message ?: "Getter native bridge call failed",
                        null,
                    )
                }
            }
        }
    }

    private fun previewInstalledAutogenRequest(call: MethodCall): String {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
        return JSONObject(GetterBridgeRequestBuilder.installedAutogenPreviewRequest(args))
            .put("data_dir", getterDataDir().absolutePath)
            .toString()
    }

    private fun applyInstalledAutogenRequest(call: MethodCall): String {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
        return JSONObject(GetterBridgeRequestBuilder.autogenApplyRequest(args))
            .put("data_dir", getterDataDir().absolutePath)
            .toString()
    }

    private fun previewGithubAutogenRequest(call: MethodCall): String {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
        return JSONObject(GetterBridgeRequestBuilder.githubAutogenPreviewRequest(args))
            .put("data_dir", getterDataDir().absolutePath)
            .toString()
    }

    private fun applyGithubAutogenRequest(call: MethodCall): String {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
        return JSONObject(GetterBridgeRequestBuilder.autogenApplyRequest(args))
            .put("data_dir", getterDataDir().absolutePath)
            .toString()
    }

    private fun previewFdroidAutogenRequest(call: MethodCall): String {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
        return JSONObject(GetterBridgeRequestBuilder.fdroidAutogenPreviewRequest(args))
            .put("data_dir", getterDataDir().absolutePath)
            .toString()
    }

    private fun applyFdroidAutogenRequest(call: MethodCall): String {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
        return JSONObject(GetterBridgeRequestBuilder.autogenApplyRequest(args))
            .put("data_dir", getterDataDir().absolutePath)
            .toString()
    }

    private fun importLegacyRoomDatabaseRequest(call: MethodCall): String {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
        val databasePath = args["database_path"] as? String
            ?: throw IllegalArgumentException("database_path is required")
        return JSONObject()
            .put("data_dir", getterDataDir().absolutePath)
            .put("database_path", databasePath)
            .toString()
    }

    private fun legacyReportListRequest(): String {
        return JSONObject()
            .put("data_dir", getterDataDir().absolutePath)
            .toString()
    }

    private fun readOperationRequest(call: MethodCall): String {
        val args = call.arguments as? Map<*, *>
            ?: throw IllegalArgumentException("read operation arguments are required")
        return JSONObject(GetterBridgeRequestBuilder.readOperationRequest(args))
            .put("data_dir", getterDataDir().absolutePath)
            .toString()
    }

    private fun runtimeOperationRequest(call: MethodCall): String {
        val args = call.arguments as? Map<*, *>
            ?: throw IllegalArgumentException("runtime operation arguments are required")
        return JSONObject(GetterBridgeRequestBuilder.runtimeOperationRequest(args))
            .put("data_dir", getterDataDir().absolutePath)
            .toString()
    }

    private fun emitRuntimeNotifications() {
        getterBridgeExecutor.execute {
            val notifications = drainRuntimeNotificationEvents()
            mainHandler.post { emitRuntimeNotifications(notifications) }
        }
    }

    private fun emitRuntimeNotifications(notifications: List<String>) {
        val sink = runtimeEventSink ?: return
        for (notification in notifications) {
            sink.success(notification)
        }
    }

    private fun drainRuntimeNotificationEvents(): List<String> {
        return try {
            val envelope = JSONObject(nativeLib.drainRuntimeNotifications())
            if (!envelope.optBoolean("ok", false)) {
                return emptyList()
            }
            val notifications = envelope
                .getJSONObject("data")
                .getJSONArray("notifications")
            List(notifications.length()) { index -> notifications.getJSONObject(index).toString() }
        } catch (_: LinkageError) {
            emptyList()
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun ensureBridgeInitialized() {
        if (!bridgeInitialized) {
            nativeLib.initializeBridge(applicationContext)
            bridgeInitialized = true
        }
    }

    private fun withGetterDataDir(requestJson: String): String = JSONObject(requestJson)
        .put("data_dir", getterDataDir().absolutePath)
        .toString()

    private fun getterDataDir(): File = File(filesDir, "getter")

    private fun prepareLegacyRoomImport(): Map<String, Any?> {
        // Remove copies left by older preview builds. Never clean the source database.
        val oldImports = File(filesDir, "getter-imports")
        legacyRoom.clean(File(oldImports, "legacy-room/$LEGACY_ROOM_DB_NAME"))
        oldImports.delete()
        LegacyPreferences.migrate(applicationContext)
        try {
            BackgroundCheckScheduler.apply(applicationContext, BackgroundCheckPreferences(applicationContext).load())
        } catch (e: Exception) {
            android.util.Log.w("UpgradeAllBgCheck", "cannot apply background check schedule", e)
        }
        return legacyRoom.prepare(getDatabasePath(LEGACY_ROOM_DB_NAME), legacyCopy, getterDataDir())
            .toMethodChannelResult()
    }

    private companion object {
        const val GETTER_BRIDGE_CHANNEL = "net.xzos.upgradeall/getter_bridge"
        const val RUNTIME_NOTIFICATION_CHANNEL = "net.xzos.upgradeall/runtime_notifications"
        const val LEGACY_MIGRATION_CHANNEL = "net.xzos.upgradeall/legacy_migration"
        const val LEGACY_ROOM_DB_NAME = LegacyRoomImportPreparer.DATABASE_NAME
        const val REQUEST_PLAY_WEB_LOGIN = 4091
        const val REQUEST_SAF_EXPORT = 4092
        const val REQUEST_POST_NOTIFICATIONS = 4093
        const val REQUEST_BACKUP_EXPORT = 4094
        const val REQUEST_BACKUP_IMPORT = 4095
    }
}
