package net.xzos.upgradeall

import com.aurora.gplayapi.PlayClient
import com.aurora.gplayapi.PlayException
import com.aurora.gplayapi.device.DeviceProfile
import com.aurora.gplayapi.device.DeviceRegistry
import com.aurora.gplayapi.engine.OkHttpEngine
import com.aurora.gplayapi.model.App
import com.aurora.gplayapi.model.AppFile
import com.aurora.gplayapi.model.Delivery
import com.aurora.gplayapi.session.AnonymousSession
import com.aurora.gplayapi.session.AuthenticatedSession
import com.aurora.gplayapi.session.DefaultPlaySessions
import com.aurora.gplayapi.session.SessionFactory
import com.aurora.gplayapi.session.TokenType
import java.io.IOException
import java.util.Locale
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import okhttp3.FormBody
import okhttp3.OkHttpClient
import okhttp3.Request
import org.json.JSONArray
import org.json.JSONObject

/**
 * Pure-JVM formatting and error-mapping helpers for [PlayBridgeClient].
 */
object PlayFormatters {
    fun maskEmail(email: String): String {
        val trimmed = email.trim()
        val at = trimmed.indexOf('@')
        if (at <= 0 || at == trimmed.lastIndex) {
            return "***"
        }
        val local = trimmed.substring(0, at)
        val domain = trimmed.substring(at + 1)
        return "${local.first()}***@$domain"
    }

    fun maskGsfId(gsfId: String): String {
        val trimmed = gsfId.trim()
        if (trimmed.length <= 4) {
            return "****"
        }
        return "****${trimmed.takeLast(4)}"
    }

    fun artifactToJson(
        file: AppFile,
        requiresAuthCookies: Boolean,
        requiresAuthHeaders: Boolean = false,
    ): JSONObject {
        val obj = JSONObject()
            .put("name", file.name)
            .put("url", file.url)
            .put("size", file.size)
            .put("file_type", file.type.name.lowercase(Locale.ROOT))
            .put("requires_auth_cookies", requiresAuthCookies)
            .put("requires_auth_headers", requiresAuthHeaders)
        if (file.sha256.isNotEmpty()) {
            obj.put("sha256", file.sha256)
        }
        if (file.sha1.isNotEmpty()) {
            obj.put("sha1", file.sha1)
        }
        if (file.md5.isNotEmpty()) {
            obj.put("md5", file.md5)
        }
        return obj
    }

    fun appDetailsToJson(app: App, mode: String): JSONObject {
        val artifacts = JSONArray()
        for (file in app.fileList) {
            artifacts.put(artifactToJson(file, requiresAuthCookies = false))
        }
        return JSONObject()
            .put("ok", true)
            .put("mode", mode)
            .put("package_name", app.packageName)
            .put("title", app.displayName)
            .put("developer_name", app.developerName)
            .put("version_name", app.versionName)
            .put("version_code", app.versionCode)
            .put("offer_type", app.offerType)
            .put("is_free", app.isFree)
            .put("restriction", app.restriction.name)
            .put("restriction_code", app.restrictionCode)
            .put("changes", app.changes)
            .put("updated_on", app.updatedOn)
            .put("artifacts", artifacts)
    }

    fun deliveryToJson(
        packageName: String,
        app: App?,
        offerType: Int,
        fallbackVersionCode: Long,
        delivery: Delivery,
        mode: String,
    ): JSONObject {
        val requiresAuthCookies = delivery.downloadAuthCookies.isNotEmpty()
        val artifacts = JSONArray()
        for (file in delivery.files) {
            artifacts.put(
                artifactToJson(
                    file = file,
                    requiresAuthCookies = requiresAuthCookies,
                    requiresAuthHeaders = false,
                ),
            )
        }
        val resolvedVersionCode = if (delivery.versionCode > 0L) {
            delivery.versionCode
        } else {
            fallbackVersionCode
        }
        return JSONObject()
            .put("ok", true)
            .put("mode", mode)
            .put("package_name", packageName)
            .put("title", app?.displayName ?: "")
            .put("version_name", app?.versionName ?: "")
            .put("version_code", resolvedVersionCode)
            .put("offer_type", offerType)
            .put("requires_auth_cookies", requiresAuthCookies)
            .put("requires_auth_headers", false)
            .put("artifacts", artifacts)
    }

    /**
     * Extracts the `Token` value from a key=value Google `/auth` response
     * without logging or returning unrelated fields.
     */
    fun parseAuthTokenResponse(body: String): String? {
        for (rawLine in body.lineSequence()) {
            val line = rawLine.trim()
            if (line.startsWith("Token=")) {
                return line.substringAfter("Token=").trim().ifEmpty { null }
            }
        }
        return null
    }

    fun mapErrorCode(error: Throwable): String = when (error) {
        is PlayException.RequiresAccount -> "requires_account"
        is PlayException.AppNotPurchased -> "app_not_purchased"
        is PlayException.Unauthorized -> "unauthorized"
        is PlayException.RateLimited -> "rate_limited"
        is PlayException.NotFound,
        is PlayException.AppRemoved,
        is PlayException.NoFilesAvailable,
        -> "not_found"
        is PlayException.ServerError,
        is IOException,
        -> "network_error"
        else -> "unknown"
    }

    fun errorToJson(error: Throwable, mode: String? = null): JSONObject {
        val obj = JSONObject()
            .put("ok", false)
            .put("error_code", mapErrorCode(error))
            .put("message", error.message ?: error.javaClass.simpleName)
        if (!mode.isNullOrBlank()) {
            obj.put("mode", mode)
        }
        when (error) {
            is PlayException.AppRemoved -> {
                obj.put("detail_code", "app_removed")
                obj.put("play_code", error.code)
            }
            is PlayException.AppNotSupported -> {
                obj.put("detail_code", "app_not_supported")
                obj.put("play_code", error.code)
            }
            is PlayException.NoFilesAvailable -> {
                obj.put("detail_code", "no_files_available")
                obj.put("play_code", error.code)
            }
            is PlayException.ServerError -> {
                obj.put("detail_code", "server_error")
                obj.put("play_code", error.code)
            }
            is PlayException.Unauthorized -> obj.put("play_code", error.code)
            is PlayException.AppNotPurchased -> obj.put("play_code", error.code)
            is PlayException.RateLimited -> obj.put("play_code", error.code)
            is PlayException.NotFound -> obj.put("play_code", error.code)
            is PlayException.Unknown -> obj.put("play_code", error.code)
            is PlayException.RequiresAccount -> obj.put("detail_code", "requires_account")
            else -> Unit
        }
        return obj
    }
}

/**
 * Anonymous-first Android wrapper over [com.aurora.gplayapi] 4.0.1.
 *
 * Uses the account-less anonymous checkin channel by default and falls back to
 * stored personal account credentials (read directly from [HostSecretStore])
 * only when Play rejects the anonymous request or when account mode is
 * explicitly requested. Raw credentials are never returned or logged.
 */
class PlayBridgeClient(
    private val secretStore: HostSecretStore,
    private val httpClient: OkHttpClient = defaultHttpClient(),
    private val deviceProvider: () -> DeviceProfile = { DeviceRegistry.default },
    private val localeProvider: () -> Locale = { Locale.getDefault() },
    private val additionalLocalesProvider: () -> List<Locale> = { emptyList() },
) {
    private val engine = OkHttpEngine(httpClient)
    private val sessionFactory = SessionFactory(engine)

    private val authMutex = Mutex()
    @Volatile
    private var authEpoch: Long = 0L
    @Volatile
    private var cachedAccountSession: AuthenticatedSession? = null
    @Volatile
    private var cachedAccountEmail: String? = null

    @Volatile
    private var lastAnonymousOkAtMillis: Long = 0L
    @Volatile
    private var lastAnonymousDeviceId: String? = null
    @Volatile
    private var lastAnonymousGsfMasked: String? = null

    private val anonymousSessions = DefaultPlaySessions(
        engine = engine,
        device = deviceProvider,
        locale = localeProvider,
        additionalLocales = additionalLocalesProvider,
        authenticated = null,
    )
    private val anonymousClient = PlayClient(engine, anonymousSessions)

    private val accountSessions = DefaultPlaySessions(
        engine = engine,
        device = deviceProvider,
        locale = localeProvider,
        additionalLocales = additionalLocalesProvider,
        authenticated = { cachedAccountSession },
    )
    private val accountClient = PlayClient(engine, accountSessions)

    /**
     * Returns masked local status without issuing any network call.
     */
    fun status(): JSONObject {
        val email = secretStore.get(REF_EMAIL)
        val hasAas = secretStore.has(REF_AAS_TOKEN)
        val accountConfigured = !email.isNullOrBlank() && hasAas
        val device = deviceProvider()
        return JSONObject()
            .put("ok", true)
            .put("provider_id", PROVIDER_ID)
            .put("device_profile", device.id)
            .put("locale", localeProvider().toLanguageTag())
            .put("anonymous_ready", lastAnonymousOkAtMillis > 0L)
            .put("anonymous_last_checked_at_ms", lastAnonymousOkAtMillis)
            .put("anonymous_device_id", lastAnonymousDeviceId ?: JSONObject.NULL)
            .put("anonymous_gsf_masked", lastAnonymousGsfMasked ?: JSONObject.NULL)
            .put("account_configured", accountConfigured)
            .put(
                "account_email_masked",
                if (!email.isNullOrBlank()) PlayFormatters.maskEmail(email) else JSONObject.NULL,
            )
    }

    /**
     * Triggers or reuses the account-less anonymous Play session and returns
     * masked status plus the active device profile.
     */
    suspend fun probeAnonymous(): JSONObject {
        return try {
            val session = anonymousSessions.session()
            val mintedAt = (session as? AnonymousSession)?.mintedAtMillis
                ?: System.currentTimeMillis()
            val gsfMasked = PlayFormatters.maskGsfId(session.gsfId)
            lastAnonymousOkAtMillis = mintedAt
            lastAnonymousDeviceId = session.device.id
            lastAnonymousGsfMasked = gsfMasked
            val capabilities = JSONArray()
            for (capability in session.capabilities) {
                capabilities.put(capability.name.lowercase(Locale.ROOT))
            }
            JSONObject()
                .put("ok", true)
                .put("mode", MODE_ANONYMOUS)
                .put("device_profile", session.device.id)
                .put("device_name", session.device.name)
                .put("locale", session.locale.toLanguageTag())
                .put("gsf_id_masked", gsfMasked)
                .put("minted_at_ms", mintedAt)
                .put("capabilities", capabilities)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            PlayFormatters.errorToJson(e, MODE_ANONYMOUS)
        }
    }

    /**
     * Fetches Play Store app details, anonymous-first with optional account fallback.
     */
    suspend fun fetchAppDetails(
        packageName: String,
        preferredMode: String = MODE_ANONYMOUS,
    ): JSONObject {
        val pkg = packageName.trim()
        require(pkg.isNotEmpty()) { "package_name must not be empty" }
        val normalizedMode = normalizeMode(preferredMode)
        return try {
            val result = executePlayCall(normalizedMode) { client ->
                client.apps.details(pkg)
            }
            PlayFormatters.appDetailsToJson(result.value, result.mode)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            PlayFormatters.errorToJson(e, normalizedMode)
        }
    }

    /**
     * Resolves Play Store download artifacts, anonymous-first with optional account fallback.
     */
    suspend fun resolveDownload(
        packageName: String,
        versionCode: Long? = null,
        offerType: Int? = null,
        preferredMode: String = MODE_ANONYMOUS,
    ): JSONObject {
        val pkg = packageName.trim()
        require(pkg.isNotEmpty()) { "package_name must not be empty" }
        val normalizedMode = normalizeMode(preferredMode)
        return try {
            val result = executePlayCall(normalizedMode) { client ->
                val needsDetails = versionCode == null || versionCode <= 0L || offerType == null
                val app = if (needsDetails) client.apps.details(pkg) else null
                val resolvedVersionCode = if (versionCode != null && versionCode > 0L) {
                    versionCode
                } else {
                    app?.versionCode ?: 0L
                }
                val resolvedOfferType = offerType ?: app?.offerType ?: 0
                val delivery = client.delivery.resolveDelivery(
                    packageName = pkg,
                    versionCode = resolvedVersionCode,
                    offerType = resolvedOfferType,
                )
                DeliveryResolution(
                    app = app,
                    offerType = resolvedOfferType,
                    fallbackVersionCode = resolvedVersionCode,
                    delivery = delivery,
                )
            }
            PlayFormatters.deliveryToJson(
                packageName = pkg,
                app = result.value.app,
                offerType = result.value.offerType,
                fallbackVersionCode = result.value.fallbackVersionCode,
                delivery = result.value.delivery,
                mode = result.mode,
            )
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            PlayFormatters.errorToJson(e, normalizedMode)
        }
    }

    /**
     * Exchanges an `oauth_token` captured from Google's `EmbeddedSetup`
     * WebView flow into an AAS token against Google's standard `/auth`
     * endpoint, then validates and persists the resulting account credentials
     * through [authenticateWithAas] inside [HostSecretStore].
     *
     * Raw tokens are never returned or logged.
     */
    suspend fun authenticateWithOAuthToken(email: String, oauthToken: String): JSONObject {
        val trimmedEmail = email.trim()
        val trimmedOAuth = oauthToken.trim()
        require(trimmedEmail.isNotEmpty()) { "email must not be empty" }
        require(trimmedOAuth.isNotEmpty()) { "oauth_token must not be empty" }
        return try {
            val anonSession = anonymousSessions.session()
            val aasToken = exchangeOAuthForAas(
                email = trimmedEmail,
                oauthToken = trimmedOAuth,
                gsfId = anonSession.gsfId,
                device = anonSession.device,
                locale = anonSession.locale,
            )
            authenticateWithAas(trimmedEmail, aasToken)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            PlayFormatters.errorToJson(e, MODE_ACCOUNT)
        }
    }

    private fun exchangeOAuthForAas(
        email: String,
        oauthToken: String,
        gsfId: String,
        device: DeviceProfile,
        locale: Locale,
    ): String {
        val sdkVersion = device.properties["Build.VERSION.SDK_INT"] ?: "33"
        val gmsVersion = device.properties["GSF.version"] ?: "241016025"
        val formBody = FormBody.Builder()
            .add("androidId", gsfId)
            .add("sdk_version", sdkVersion)
            .add("Email", email)
            .add("google_play_services_version", gmsVersion)
            .add("device_country", locale.country.lowercase(Locale.ROOT))
            .add("lang", locale.language.lowercase(Locale.ROOT))
            .add("callerSig", GMS_CALLER_SIG)
            .add("app", GMS_PACKAGE)
            .add("client_sig", GMS_CALLER_SIG)
            .add("callerPkg", GMS_PACKAGE)
            .add("Token", oauthToken)
            .add("service", "ac2dm")
            .add("ACCESS_TOKEN", "1")
            .add("add_account", "1")
            .add("get_accountid", "1")
            .add("check_email", "1")
            .add("oauth2_foreground", "1")
            .add("system_partition", "1")
            .add("token_request_options", "CAA4AVAB")
            .add("droidguard_results", "null")
            .build()
        val request = Request.Builder()
            .url(GOOGLE_AUTH_URL)
            .header("User-Agent", "GoogleAuth/1.4")
            .post(formBody)
            .build()
        httpClient.newCall(request).execute().use { response ->
            val body = response.body?.string().orEmpty()
            if (!response.isSuccessful) {
                throw IOException("Google /auth exchange failed with HTTP ${response.code}")
            }
            return PlayFormatters.parseAuthTokenResponse(body)
                ?: throw PlayException.Unauthorized(response.code, "Could not obtain AAS token")
        }
    }

    /**
     * Validates personal Google account credentials using [TokenType.AAS],
     * stores them in [HostSecretStore] only on success, and returns masked status.
     */
    suspend fun authenticateWithAas(email: String, aasToken: String): JSONObject {
        val trimmedEmail = email.trim()
        val trimmedToken = aasToken.trim()
        require(trimmedEmail.isNotEmpty()) { "email must not be empty" }
        require(trimmedToken.isNotEmpty()) { "aas_token must not be empty" }
        val epochAtStart = authEpoch
        return try {
            val device = deviceProvider()
            val locale = localeProvider()
            val additionalLocales = additionalLocalesProvider()
            val session = sessionFactory.authenticate(
                email = trimmedEmail,
                token = trimmedToken,
                tokenType = TokenType.AAS,
                device = device,
                locale = locale,
                additionalLocales = additionalLocales,
            )
            authMutex.withLock {
                if (authEpoch == epochAtStart) {
                    secretStore.put(REF_EMAIL, trimmedEmail)
                    secretStore.put(REF_AAS_TOKEN, trimmedToken)
                    cachedAccountSession = session
                    cachedAccountEmail = trimmedEmail
                }
            }
            JSONObject()
                .put("ok", true)
                .put("mode", MODE_ACCOUNT)
                .put("account_email_masked", PlayFormatters.maskEmail(trimmedEmail))
                .put("display_name", session.userProfile?.name ?: "")
                .put("device_profile", session.device.id)
                .put("locale", session.locale.toLanguageTag())
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            PlayFormatters.errorToJson(e, MODE_ACCOUNT)
        }
    }

    /**
     * Clears any in-memory authenticated session without deleting stored secrets.
     * Called when credentials are updated or deleted externally through [HostSecretStore].
     */
    fun invalidateAccountSession() {
        authEpoch += 1L
        cachedAccountSession = null
        cachedAccountEmail = null
        accountSessions.invalidateAnonymous()
    }

    /**
     * Discards anonymous and account sessions and removes stored Play credentials.
     */
    suspend fun reset(): JSONObject {
        anonymousSessions.invalidateAnonymous()
        accountSessions.invalidateAnonymous()
        lastAnonymousOkAtMillis = 0L
        lastAnonymousDeviceId = null
        lastAnonymousGsfMasked = null
        var deletedAny = false
        authMutex.withLock {
            authEpoch += 1L
            cachedAccountSession = null
            cachedAccountEmail = null
            val deletedEmail = secretStore.delete(REF_EMAIL)
            val deletedToken = secretStore.delete(REF_AAS_TOKEN)
            deletedAny = deletedEmail || deletedToken
        }
        return JSONObject()
            .put("ok", true)
            .put("cleared_secrets", deletedAny)
    }

    private suspend fun <T> executePlayCall(
        preferredMode: String,
        action: suspend (client: PlayClient) -> T,
    ): PlayCallResult<T> {
        if (preferredMode == MODE_ACCOUNT) {
            return executeWithAccount(action)
        }
        return try {
            PlayCallResult(MODE_ANONYMOUS, action(anonymousClient))
        } catch (e: CancellationException) {
            throw e
        } catch (e: PlayException.Unauthorized) {
            anonymousSessions.invalidateAnonymous()
            lastAnonymousOkAtMillis = 0L
            lastAnonymousGsfMasked = null
            try {
                PlayCallResult(MODE_ANONYMOUS, action(anonymousClient))
            } catch (retryError: CancellationException) {
                throw retryError
            } catch (retryError: PlayException) {
                if (shouldFallbackToAccount(retryError) && hasStoredAccountCredentials()) {
                    executeWithAccount(action)
                } else {
                    throw retryError
                }
            }
        } catch (e: PlayException) {
            if (shouldFallbackToAccount(e) && hasStoredAccountCredentials()) {
                executeWithAccount(action)
            } else {
                throw e
            }
        }
    }

    private suspend fun <T> executeWithAccount(
        action: suspend (client: PlayClient) -> T,
    ): PlayCallResult<T> {
        val hadCachedSession = ensureAccountSession()
        return try {
            PlayCallResult(MODE_ACCOUNT, action(accountClient))
        } catch (e: CancellationException) {
            throw e
        } catch (e: PlayException.Unauthorized) {
            if (!hadCachedSession) {
                throw e
            }
            // Cached OAuth token may have expired; re-mint once from stored AAS token.
            authMutex.withLock {
                cachedAccountSession = null
                cachedAccountEmail = null
            }
            ensureAccountSession()
            PlayCallResult(MODE_ACCOUNT, action(accountClient))
        }
    }

    /**
     * Ensures [cachedAccountSession] is populated from [secretStore].
     * Returns true if a previously cached session was reused.
     */
    private suspend fun ensureAccountSession(): Boolean {
        val email = secretStore.get(REF_EMAIL)?.trim()
        val aasToken = secretStore.get(REF_AAS_TOKEN)?.trim()
        if (email.isNullOrEmpty() || aasToken.isNullOrEmpty()) {
            throw PlayException.RequiresAccount(
                capability = "Google Play account",
                reason = "No Google Play account credentials configured",
            )
        }
        val device = deviceProvider()
        val locale = localeProvider()
        val existing = cachedAccountSession
        if (existing != null &&
            cachedAccountEmail == email &&
            existing.device.fingerprint == device.fingerprint &&
            existing.locale == locale
        ) {
            return true
        }
        val epochAtStart = authEpoch
        val minted = sessionFactory.authenticate(
            email = email,
            token = aasToken,
            tokenType = TokenType.AAS,
            device = device,
            locale = locale,
            additionalLocales = additionalLocalesProvider(),
        )
        authMutex.withLock {
            if (authEpoch == epochAtStart) {
                cachedAccountSession = minted
                cachedAccountEmail = email
            }
        }
        return false
    }

    private fun hasStoredAccountCredentials(): Boolean =
        secretStore.has(REF_EMAIL) && secretStore.has(REF_AAS_TOKEN)

    private fun shouldFallbackToAccount(error: PlayException): Boolean = when (error) {
        is PlayException.RequiresAccount,
        is PlayException.AppNotPurchased,
        is PlayException.Unauthorized,
        is PlayException.AppNotSupported,
        -> true
        else -> false
    }

    private fun normalizeMode(mode: String): String = when (mode.trim().lowercase(Locale.ROOT)) {
        "", MODE_ANONYMOUS -> MODE_ANONYMOUS
        MODE_ACCOUNT -> MODE_ACCOUNT
        else -> throw IllegalArgumentException("Unsupported Play mode '$mode'")
    }

    private data class PlayCallResult<T>(
        val mode: String,
        val value: T,
    )

    private data class DeliveryResolution(
        val app: App?,
        val offerType: Int,
        val fallbackVersionCode: Long,
        val delivery: Delivery,
    )

    companion object {
        const val PROVIDER_ID: String = "google_play"
        const val REF_EMAIL: String = "google_play.email"
        const val REF_AAS_TOKEN: String = "google_play.aas_token"
        const val MODE_ANONYMOUS: String = "anonymous"
        const val MODE_ACCOUNT: String = "account"
        private const val GOOGLE_AUTH_URL: String = "https://android.clients.google.com/auth"
        private const val GMS_PACKAGE: String = "com.google.android.gms"
        private const val GMS_CALLER_SIG: String = "38918a453d07199354f8b19af05ec6562ced5788"

        fun defaultHttpClient(): OkHttpClient = OkHttpClient.Builder()
            .connectTimeout(15, TimeUnit.SECONDS)
            .readTimeout(30, TimeUnit.SECONDS)
            .writeTimeout(30, TimeUnit.SECONDS)
            .callTimeout(60, TimeUnit.SECONDS)
            .build()
    }
}
