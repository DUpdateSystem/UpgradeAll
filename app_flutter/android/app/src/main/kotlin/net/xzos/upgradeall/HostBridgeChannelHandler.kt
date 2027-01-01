package net.xzos.upgradeall

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import net.xzos.upgradeall.getter.platform.GooglePlayBridge
import net.xzos.upgradeall.getter.platform.GooglePlayBridgeCallback
import net.xzos.upgradeall.getter.platform.HostSecretStoreCallback
import net.xzos.upgradeall.getter.platform.RootModulesBridge
import net.xzos.upgradeall.getter.platform.SecretStoreBridge
import org.json.JSONObject

/**
 * Registers the narrow host bridge [MethodChannel] for Keystore-backed secret
 * slots, the anonymous-first [PlayBridgeClient], and root module management.
 *
 * Also wires [SecretStoreBridge] and [GooglePlayBridge] JNI callbacks so Rust
 * (getter) can access Keystore secrets and Play release resolution directly.
 * Raw secret reads (e.g. `secrets.get`) are intentionally never exposed to Flutter.
 */
class HostBridgeChannelHandler(
    private val context: Context,
    private val webLoginLauncher: ((MethodChannel.Result) -> Unit)? = null,
    private val safExportLauncher: ((Intent, String, MethodChannel.Result) -> Unit)? = null,
    private val notificationPermissionRequester: ((MethodChannel.Result) -> Unit)? = null,
    private val backupExportLauncher: ((Intent, String, MethodChannel.Result) -> Unit)? = null,
    private val backupImportLauncher: ((Intent, MethodChannel.Result) -> Unit)? = null,
) : MethodChannel.MethodCallHandler {
    private val secretStore = HostSecretStore(context.applicationContext)
    private val playBridgeClient = PlayBridgeClient(secretStore)
    private val installPreferences = InstallPreferences(context.applicationContext)
    private val backgroundCheckPreferences = BackgroundCheckPreferences(context.applicationContext)
    private val dataBackupHost = DataBackupHost(context.applicationContext, secretStore)
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val mainHandler = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null

    private val secretStoreCallback = object : HostSecretStoreCallback {
        override fun has(ref: String): Boolean = secretStore.has(ref)

        override fun put(ref: String, value: String) {
            secretStore.put(ref, value)
            if (isPlayCredentialRef(ref)) {
                playBridgeClient.invalidateAccountSession()
            }
        }

        override fun delete(ref: String): Boolean {
            val deleted = secretStore.delete(ref)
            if (isPlayCredentialRef(ref)) {
                playBridgeClient.invalidateAccountSession()
            }
            return deleted
        }

        override fun getForHost(ref: String): String? = secretStore.get(ref)
    }

    private val googlePlayCallback = object : GooglePlayBridgeCallback {
        override fun probeAnonymousJson(): String {
            if (Looper.myLooper() == Looper.getMainLooper()) {
                return JSONObject()
                    .put("ok", false)
                    .put("message", "Google Play bridge cannot run on the Android main thread")
                    .toString()
            }
            return runBlocking(Dispatchers.IO) {
                playBridgeClient.probeAnonymous().toString()
            }
        }

        override fun fetchReleaseJson(requestJson: String): String {
            if (Looper.myLooper() == Looper.getMainLooper()) {
                return PlayBridgeResponseMapper
                    .unavailableResponse("Google Play bridge cannot run on the Android main thread")
                    .toString()
            }
            val request = PlayBridgeResponseMapper.parseReleaseRequest(requestJson)
            val clientJson = runBlocking(Dispatchers.IO) {
                playBridgeClient.resolveDownload(
                    packageName = request.packageName,
                    versionCode = null,
                    offerType = null,
                    preferredMode = PlayBridgeClient.MODE_ANONYMOUS,
                )
            }
            return PlayBridgeResponseMapper.toGetterBridgeResponse(clientJson).toString()
        }
    }

    fun register(messenger: BinaryMessenger) {
        SecretStoreBridge.register(secretStoreCallback)
        GooglePlayBridge.register(googlePlayCallback)
        val methodChannel = MethodChannel(messenger, CHANNEL_NAME)
        methodChannel.setMethodCallHandler(this)
        channel = methodChannel
    }

    /**
     * Completes a pending `play.launchWebLogin` call with the Activity result
     * from [PlayWebLoginActivity]. Exchanges the transient `oauth_token` into
     * an AAS token and stores credentials directly in [HostSecretStore].
     */
    fun completePlayWebLogin(
        resultCode: Int,
        email: String?,
        oauthToken: String?,
        result: MethodChannel.Result,
    ) {
        if (resultCode != Activity.RESULT_OK) {
            mainHandler.post {
                result.success(
                    JSONObject()
                        .put("ok", false)
                        .put("cancelled", true)
                        .put("error_code", "cancelled")
                        .put("message", "Google sign-in was cancelled.")
                        .toString(),
                )
            }
            return
        }
        if (email.isNullOrBlank() || oauthToken.isNullOrBlank()) {
            mainHandler.post {
                result.success(
                    JSONObject()
                        .put("ok", false)
                        .put("error_code", "missing_token")
                        .put("message", "Google sign-in did not return an email and OAuth token.")
                        .toString(),
                )
            }
            return
        }
        runAsync(result, "play.web_login_failed") {
            playBridgeClient.authenticateWithOAuthToken(email, oauthToken).toString()
        }
    }

    fun dispose() {
        SecretStoreBridge.unregisterIfSame(secretStoreCallback)
        GooglePlayBridge.unregisterIfSame(googlePlayCallback)
        channel?.setMethodCallHandler(null)
        channel = null
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any?, Any?>()
        when (call.method) {
            "secrets.has" -> runBlockingSecretOp(result) {
                val ref = requireStringArg(args, "ref")
                secretStore.has(ref)
            }

            "secrets.put" -> runBlockingSecretOp(result) {
                val ref = requireStringArg(args, "ref")
                val value = requireStringArg(args, "value")
                secretStoreCallback.put(ref, value)
                true
            }

            "secrets.delete" -> runBlockingSecretOp(result) {
                val ref = requireStringArg(args, "ref")
                secretStoreCallback.delete(ref)
            }

            "play.status" -> runAsync(result, "play.status_failed") {
                playBridgeClient.status().toString()
            }

            "play.probeAnonymous" -> runAsync(result, "play.probe_failed") {
                playBridgeClient.probeAnonymous().toString()
            }

            "play.fetchDetails" -> runAsync(result, "play.details_failed") {
                val packageName = requireStringArg(args, "package_name")
                val mode = (args["mode"] as? String) ?: PlayBridgeClient.MODE_ANONYMOUS
                playBridgeClient.fetchAppDetails(packageName, mode).toString()
            }

            "play.resolveDownload" -> runAsync(result, "play.delivery_failed") {
                val packageName = requireStringArg(args, "package_name")
                val versionCode = (args["version_code"] as? Number)?.toLong()
                val offerType = (args["offer_type"] as? Number)?.toInt()
                val mode = (args["mode"] as? String) ?: PlayBridgeClient.MODE_ANONYMOUS
                playBridgeClient.resolveDownload(
                    packageName = packageName,
                    versionCode = versionCode,
                    offerType = offerType,
                    preferredMode = mode,
                ).toString()
            }

            "play.authenticateAas" -> runAsync(result, "play.auth_failed") {
                val email = requireStringArg(args, "email")
                val aasToken = requireStringArg(args, "aas_token")
                playBridgeClient.authenticateWithAas(email, aasToken).toString()
            }

            "play.launchWebLogin" -> {
                val launcher = webLoginLauncher
                if (launcher == null) {
                    mainHandler.post {
                        result.success(
                            JSONObject()
                                .put("ok", false)
                                .put("error_code", "unavailable")
                                .put("message", "WebView login requires an active Activity")
                                .toString(),
                        )
                    }
                } else {
                    mainHandler.post { launcher(result) }
                }
            }

            "play.reset" -> runAsync(result, "play.reset_failed") {
                playBridgeClient.reset().toString()
            }

            "root.detect" -> runAsync(result, "root.detect_failed") {
                val forceRefresh = args["force_refresh"] as? Boolean ?: false
                if (forceRefresh) RootModulesBridge.detectForce() else RootModulesBridge.detect()
            }

            "root.listModules" -> runAsync(result, "root.list_failed") {
                RootModulesBridge.listModules()
            }

            "install.apkSession" -> installApkSession(args, result)

            "install.rootApk" -> privilegedApkInstall(args, result, PrivilegedInstallLogic.KIND_ROOT_APK)

            "install.shizukuApk" -> privilegedApkInstall(args, result, PrivilegedInstallLogic.KIND_SHIZUKU_APK)

            "install.permissionStatus" -> result.success(
                JSONObject()
                    .put(
                        "authorized",
                        android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.O ||
                            context.packageManager.canRequestPackageInstalls(),
                    )
                    .toString(),
            )

            "install.openPermissionSettings" -> mainHandler.post {
                val pkg = android.net.Uri.parse("package:" + context.packageName)
                val intents = listOf(
                    Intent(android.provider.Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, pkg),
                    Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg),
                )
                var opened = false
                for (intent in intents) {
                    try {
                        context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                        opened = true
                        break
                    } catch (_: Exception) {
                        // Try the app details page next.
                    }
                }
                result.success(JSONObject().put("ok", opened).toString())
            }

            "install.verifyExport" -> runAsync(result, "install.verify_export_failed") {
                ArtifactExport.verifyForExport(
                    context,
                    requireStringArg(args, "path"),
                    args["sha256"] as? String,
                    args["package_name"] as? String,
                ).toString()
            }

            "install.preferences" -> runAsync(result, "install.preferences_failed") {
                installPreferences.toJson().toString()
            }

            "install.setPreferences" -> runAsync(result, "install.preferences_failed") {
                val method = args["installer_method"] as? String
                val autoDelete = args["auto_delete_staged_artifact"] as? Boolean
                installPreferences.update(method, autoDelete).toString()
            }

            "install.deleteStagedArtifact" -> runAsync(result, "install.cleanup_failed") {
                val path = requireStringArg(args, "path")
                val roots = PrivilegedInstallLogic.stagingRoots(java.io.File(context.applicationContext.filesDir, "getter"))
                PrivilegedInstallLogic.deleteStagedArtifact(path, roots).toJson().toString()
            }

            "shizuku.status" -> runAsync(result, "shizuku.status_failed") {
                ShizukuSupport.status(context).toJson().toString()
            }

            "shizuku.requestPermission" -> runAsync(result, "shizuku.permission_failed") {
                ShizukuSupport.requestPermission(context).toString()
            }

            "install.magiskModule" -> runAsync(result, "install.magisk_failed") {
                val zipPath = requireStringArg(args, "zip_path")
                val manager = args["manager"] as? String
                val taskId = args["task_id"] as? String
                val request = JSONObject().put("zip_path", zipPath)
                if (!manager.isNullOrBlank()) {
                    request.put("manager", manager)
                }
                installPreferences.cleanupAfterInstall(
                    InstallLogic.magiskResultJson(RootModulesBridge.installModule(request.toString()), taskId),
                    listOf(zipPath),
                ).toString()
            }

            "install.exportSaf" -> {
                val launcher = safExportLauncher
                val path = args["path"] as? String ?: ""
                val intent = try {
                    ArtifactExport.createDocumentIntent(
                        path,
                        args["suggested_name"] as? String,
                        args["mime_type"] as? String,
                    )
                } catch (e: IllegalArgumentException) {
                    null
                }
                mainHandler.post {
                    when {
                        intent == null -> result.success(
                            InstallLogic.installResultJson(
                                installer = "saf_export",
                                status = "failure",
                                message = "File does not exist: $path",
                                errorCode = "invalid_artifact",
                            ).toString(),
                        )
                        launcher == null -> result.success(
                            InstallLogic.installResultJson(
                                installer = "saf_export",
                                status = "failure",
                                message = "SAF export requires an active Activity",
                                errorCode = "unavailable",
                            ).toString(),
                        )
                        else -> launcher(intent, path, result)
                    }
                }
            }

            "install.openExternal" -> runAsync(result, "install.open_failed") {
                val path = requireStringArg(args, "path")
                try {
                    ArtifactExport.openExternal(context, path, args["mime_type"] as? String).toString()
                } catch (e: IllegalArgumentException) {
                    InstallLogic.installResultJson(
                        installer = "external_open",
                        status = "failure",
                        message = e.message,
                        errorCode = "invalid_artifact",
                    ).toString()
                }
            }

            "root.installModule" -> runAsync(result, "root.install_failed") {
                val zipPath = requireStringArg(args, "zip_path")
                val manager = args["manager"] as? String
                val request = JSONObject().put("zip_path", zipPath)
                if (!manager.isNullOrBlank()) {
                    request.put("manager", manager)
                }
                RootModulesBridge.installModule(request.toString())
            }

            "backgroundCheck.config" -> runAsync(result, "background_check.config_failed") {
                backgroundCheckConfigJson()
            }

            "backgroundCheck.setConfig" -> runAsync(result, "background_check.config_failed") {
                val next = backgroundCheckPreferences.update(args.entries.associate { it.key.toString() to it.value })
                BackgroundCheckScheduler.apply(context, next)
                backgroundCheckConfigJson()
            }

            "backgroundCheck.runNow" -> runAsync(result, "background_check.run_failed") {
                BackgroundCheckScheduler.runNow(context)
                JSONObject().put("scheduled", true).put("trigger", BackgroundCheckScheduler.TRIGGER_MANUAL).toString()
            }

            "notifications.permissionStatus" -> runAsync(result, "notifications.status_failed") {
                UpdateNotifications.permissionStatusJson(context).toString()
            }

            "notifications.requestPermission" -> {
                val requester = notificationPermissionRequester
                if (requester == null || UpdateNotifications.permissionGranted(context)) {
                    runAsync(result, "notifications.request_failed") {
                        UpdateNotifications.permissionStatusJson(context, requested = false).toString()
                    }
                } else {
                    mainHandler.post { requester(result) }
                }
            }

            "foregroundService.sync" -> runAsync(result, "foreground_service.sync_failed") {
                DownloadForegroundService.sync(context, ForegroundTaskState.fromArgs(args)).toString()
            }

            "foregroundService.status" -> runAsync(result, "foreground_service.status_failed") {
                DownloadForegroundService.statusJson().toString()
            }

            "backgroundCheck.consumeLaunchDestination" -> runAsync(result, "background_check.launch_failed") {
                JSONObject().put("destination", LaunchDestination.consume() ?: JSONObject.NULL).toString()
            }

            "backup.exportDocument" -> {
                val content = args["content"] as? String ?: ""
                val launcher = backupExportLauncher
                mainHandler.post {
                    if (launcher == null) {
                        result.success(
                            dataBackupHost.documentResult(
                                "unavailable",
                                "Saving a backup requires an active Activity",
                                errorCode = "unavailable",
                            ).toString(),
                        )
                    } else {
                        launcher(
                            dataBackupHost.createExportIntent(args["suggested_name"] as? String),
                            content,
                            result,
                        )
                    }
                }
            }

            "backup.importDocument" -> {
                val launcher = backupImportLauncher
                mainHandler.post {
                    if (launcher == null) {
                        result.success(
                            dataBackupHost.documentResult(
                                "unavailable",
                                "Opening a backup requires an active Activity",
                                errorCode = "unavailable",
                            ).toString(),
                        )
                    } else {
                        launcher(dataBackupHost.createImportIntent(), result)
                    }
                }
            }

            "webdav.config" -> runAsync(result, "webdav.config_failed") {
                dataBackupHost.webdavConfigJson().toString()
            }

            "webdav.setConfig" -> runAsync(result, "webdav.config_failed") {
                dataBackupHost.setWebdavConfig(args).toString()
            }

            "webdav.test" -> runAsync(result, "webdav.test_failed") {
                dataBackupHost.webdavTest().toString()
            }

            "webdav.list" -> runAsync(result, "webdav.list_failed") {
                dataBackupHost.webdavList().toString()
            }

            "webdav.upload" -> runAsync(result, "webdav.upload_failed") {
                dataBackupHost.webdavUpload(args).toString()
            }

            "webdav.download" -> runAsync(result, "webdav.download_failed") {
                dataBackupHost.webdavDownload(args).toString()
            }

            "devices.remote.list" -> runAsync(result, "devices.list_failed") {
                dataBackupHost.remoteDevicesJson(migration = args["migration"] == true).toString()
            }

            "devices.remote.save" -> runAsync(result, "devices.save_failed") {
                dataBackupHost.saveRemoteDevices(args).toString()
            }

            // Intentionally never expose secrets.get or list values.
            else -> result.notImplemented()
        }
    }

    private fun backgroundCheckConfigJson(): String {
        val json = backgroundCheckPreferences.load().toJson()
        val last = backgroundCheckPreferences.lastResultJson()
        json.put("last_result", last ?: JSONObject.NULL)
        json.put("notifications", UpdateNotifications.permissionStatusJson(context))
        return json.toString()
    }

    /** Completes `notifications.requestPermission` after the runtime permission dialog. */
    fun completeNotificationPermissionRequest(result: MethodChannel.Result) {
        runAsync(result, "notifications.request_failed") {
            UpdateNotifications.permissionStatusJson(context, requested = true).toString()
        }
    }

    private fun collectApkPaths(args: Map<*, *>): MutableList<String> {
        val paths = mutableListOf<String>()
        (args["apk_paths"] as? List<*>)?.forEach { item ->
            if (item is String && item.isNotBlank()) paths.add(item)
        }
        (args["apk_path"] as? String)?.takeIf { it.isNotBlank() }?.let { paths.add(it) }
        return paths
    }

    /** Root / Shizuku APK install; replies with the terminal install result. */
    private fun privilegedApkInstall(args: Map<*, *>, result: MethodChannel.Result, kind: String) {
        val paths = collectApkPaths(args)
        val taskId = args["task_id"] as? String
        val packageName = args["package_name"] as? String
        if (paths.isEmpty()) {
            mainHandler.post {
                result.success(
                    InstallLogic.installResultJson(
                        installer = kind,
                        status = "failure",
                        taskId = taskId,
                        message = "apk_path is required",
                        errorCode = "invalid_artifact",
                    ).toString(),
                )
            }
            return
        }
        scope.launch {
            val json = try {
                val installed = if (kind == PrivilegedInstallLogic.KIND_ROOT_APK) {
                    RootApkInstaller(context).install(paths, taskId, packageName)
                } else {
                    ShizukuApkInstaller(context).install(paths, taskId, packageName)
                }
                installPreferences.cleanupAfterInstall(installed, paths)
            } catch (e: Exception) {
                InstallLogic.installResultJson(
                    installer = kind,
                    status = "failure",
                    taskId = taskId,
                    message = e.message ?: "Install failed",
                    errorCode = "session_failed",
                )
            }
            mainHandler.post { result.success(json.toString()) }
        }
    }

    private fun installApkSession(args: Map<*, *>, result: MethodChannel.Result) {
        val paths = mutableListOf<String>()
        (args["apk_paths"] as? List<*>)?.forEach { item ->
            if (item is String && item.isNotBlank()) paths.add(item)
        }
        (args["apk_path"] as? String)?.takeIf { it.isNotBlank() }?.let { paths.add(it) }
        val taskId = args["task_id"] as? String
        val packageName = args["package_name"] as? String
        val replied = java.util.concurrent.atomic.AtomicBoolean(false)
        fun reply(json: JSONObject) {
            if (replied.compareAndSet(false, true)) {
                scope.launch {
                    val cleaned = try {
                        installPreferences.cleanupAfterInstall(json, paths)
                    } catch (_: Exception) {
                        json
                    }
                    mainHandler.post { result.success(cleaned.toString()) }
                }
            }
        }
        if (paths.isEmpty()) {
            reply(
                InstallLogic.installResultJson(
                    installer = InstallLogic.KIND_PACKAGE_INSTALLER,
                    status = "failure",
                    taskId = taskId,
                    message = "apk_path is required",
                    errorCode = "invalid_artifact",
                ),
            )
            return
        }
        scope.launch {
            try {
                val immediate = ApkSessionInstaller(context).install(paths, taskId, packageName) { json ->
                    reply(json)
                }
                if (immediate != null) reply(immediate)
            } catch (e: Exception) {
                reply(
                    InstallLogic.installResultJson(
                        installer = InstallLogic.KIND_PACKAGE_INSTALLER,
                        status = "failure",
                        taskId = taskId,
                        message = e.message ?: "Install failed",
                        errorCode = "session_failed",
                    ),
                )
            }
        }
    }

    /** Completes a pending `install.exportSaf` call with the SAF picker result. */
    fun completeBackupExport(content: String, resultCode: Int, uri: android.net.Uri?, result: MethodChannel.Result) {
        if (resultCode != Activity.RESULT_OK || uri == null) {
            mainHandler.post {
                result.success(dataBackupHost.documentResult("cancelled", "Export cancelled").toString())
            }
            return
        }
        runAsync(result, "backup.export_failed") {
            dataBackupHost.writeDocument(uri, content).toString()
        }
    }

    fun completeBackupImport(resultCode: Int, uri: android.net.Uri?, result: MethodChannel.Result) {
        if (resultCode != Activity.RESULT_OK || uri == null) {
            mainHandler.post {
                result.success(dataBackupHost.documentResult("cancelled", "Restore cancelled").toString())
            }
            return
        }
        runAsync(result, "backup.import_failed") {
            dataBackupHost.readDocument(uri).toString()
        }
    }

    fun completeSafExport(sourcePath: String, resultCode: Int, uri: android.net.Uri?, result: MethodChannel.Result) {
        if (resultCode != Activity.RESULT_OK || uri == null) {
            mainHandler.post { result.success(ArtifactExport.exportCancelledJson().toString()) }
            return
        }
        runAsync(result, "install.export_failed") {
            try {
                ArtifactExport.copyToDocument(context, sourcePath, uri).toString()
            } catch (e: Exception) {
                InstallLogic.installResultJson(
                    installer = "saf_export",
                    status = "failure",
                    message = e.message ?: "Export failed",
                    errorCode = "export_failed",
                ).toString()
            }
        }
    }

    private fun runBlockingSecretOp(
        result: MethodChannel.Result,
        operation: () -> Any?,
    ) {
        scope.launch {
            try {
                val value = operation()
                mainHandler.post { result.success(value) }
            } catch (e: CancellationException) {
                throw e
            } catch (e: IllegalArgumentException) {
                mainHandler.post {
                    result.error("secrets.invalid_argument", e.message, null)
                }
            } catch (e: Exception) {
                mainHandler.post {
                    result.error("secrets.error", e.message ?: "Secret store operation failed", null)
                }
            }
        }
    }

    private fun runAsync(
        result: MethodChannel.Result,
        errorCode: String,
        operation: suspend () -> String,
    ) {
        scope.launch {
            try {
                val json = operation()
                mainHandler.post { result.success(json) }
            } catch (e: CancellationException) {
                throw e
            } catch (e: IllegalArgumentException) {
                mainHandler.post {
                    result.error("play.invalid_argument", e.message, null)
                }
            } catch (e: Exception) {
                mainHandler.post {
                    result.error(errorCode, e.message ?: "Host bridge call failed", null)
                }
            }
        }
    }

    private fun requireStringArg(args: Map<*, *>, key: String): String {
        val value = args[key] as? String
        if (value.isNullOrEmpty()) {
            throw IllegalArgumentException("$key is required")
        }
        return value
    }

    private fun isPlayCredentialRef(ref: String): Boolean =
        ref == PlayBridgeClient.REF_EMAIL || ref == PlayBridgeClient.REF_AAS_TOKEN

    companion object {
        const val CHANNEL_NAME: String = "net.xzos.upgradeall/host_bridge"
    }
}
