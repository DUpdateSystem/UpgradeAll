package net.xzos.upgradeall

import android.annotation.SuppressLint
import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.graphics.Bitmap
import android.os.Bundle
import android.text.InputType
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.webkit.CookieManager
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebSettings
import android.webkit.WebStorage
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView
import java.util.Locale
import org.json.JSONTokener

/**
 * Pure-JVM parsing and host allow-list helpers for [PlayWebLoginActivity].
 */
object PlayWebLoginParser {
    private val EMAIL_REGEX = Regex("[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}")

    /**
     * Extracts the `oauth_token` cookie value from a Cookie header string.
     * Never logs or mutates the value.
     */
    fun extractOAuthToken(cookieHeader: String?): String? {
        if (cookieHeader.isNullOrBlank()) return null
        for (part in cookieHeader.split(';')) {
            val trimmed = part.trim()
            val eq = trimmed.indexOf('=')
            if (eq <= 0) continue
            val name = trimmed.substring(0, eq).trim()
            if (name == "oauth_token") {
                val value = trimmed.substring(eq + 1).trim().trim('"')
                return value.ifEmpty { null }
            }
        }
        return null
    }

    /**
     * Extracts the first plausible email address from a raw string (such as a
     * JSON-encoded `evaluateJavascript` result).
     */
    fun extractEmailFromText(raw: String?): String? {
        if (raw.isNullOrBlank()) return null
        val match = EMAIL_REGEX.find(raw) ?: return null
        return match.value.trim().ifEmpty { null }
    }

    /**
     * Restricts WebView navigation to HTTPS Google sign-in origins so third-party
     * redirects or custom schemes cannot escape the sandboxed login flow.
     */
    fun isAllowedNavigation(scheme: String?, host: String?): Boolean {
        if (!scheme.equals("https", ignoreCase = true)) return false
        val normalized = host?.trim()?.lowercase(Locale.ROOT) ?: return false
        return normalized == "google.com" ||
            normalized.endsWith(".google.com") ||
            normalized.endsWith(".gstatic.com") ||
            normalized.endsWith(".googleusercontent.com")
    }
}

/**
 * Non-persistent, internal WebView activity for Google Play `EmbeddedSetup`
 * sign-in. Captures the `oauth_token` cookie and account email, returns them
 * strictly via [Activity.RESULT_OK] extras to [MainActivity], and wipes all
 * cookies, storage, cache, and form data before loading and on exit.
 *
 * Raw tokens and cookies are never logged or persisted by this activity.
 */
class PlayWebLoginActivity : Activity() {
    private var webView: WebView? = null
    private var progressBar: ProgressBar? = null
    @Volatile
    private var delivered: Boolean = false
    private var capturedEmail: String? = null

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
            )
        }

        val header = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(16), dp(12), dp(12), dp(12))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            )
        }

        val titleView = TextView(this).apply {
            text = "Google Play Sign-In"
            textSize = 18f
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }

        val cancelButton = Button(this).apply {
            text = "Cancel"
            setOnClickListener { finishCancelled() }
        }

        header.addView(titleView)
        header.addView(cancelButton)

        val progress = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal).apply {
            max = 100
            isIndeterminate = false
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                dp(3),
            )
        }
        progressBar = progress

        val view = WebView(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                0,
                1f,
            )
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.databaseEnabled = false
            settings.allowFileAccess = false
            settings.allowContentAccess = false
            @Suppress("DEPRECATION")
            settings.saveFormData = false
            settings.cacheMode = WebSettings.LOAD_NO_CACHE
            settings.mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
            settings.javaScriptCanOpenWindowsAutomatically = false
            settings.setSupportMultipleWindows(false)
            webChromeClient = object : WebChromeClient() {
                override fun onProgressChanged(view: WebView?, newProgress: Int) {
                    progress.progress = newProgress
                    progress.visibility = if (newProgress >= 100) View.GONE else View.VISIBLE
                }
            }
            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(
                    view: WebView?,
                    request: WebResourceRequest?,
                ): Boolean {
                    val uri = request?.url ?: return true
                    return !PlayWebLoginParser.isAllowedNavigation(uri.scheme, uri.host)
                }

                override fun onPageStarted(view: WebView?, url: String?, favicon: Bitmap?) {
                    super.onPageStarted(view, url, favicon)
                    inspectCookies(url)
                }

                override fun onPageFinished(view: WebView?, url: String?) {
                    super.onPageFinished(view, url)
                    captureEmailHint(view)
                    inspectCookies(url)
                }
            }
        }
        webView = view

        root.addView(header)
        root.addView(progress)
        root.addView(view)
        setContentView(root)

        clearWebState()
        CookieManager.getInstance().setAcceptCookie(true)
        CookieManager.getInstance().setAcceptThirdPartyCookies(view, true)
        view.loadUrl(EMBEDDED_SETUP_URL)
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        val current = webView
        if (current != null && current.canGoBack() && !delivered) {
            current.goBack()
        } else {
            finishCancelled()
        }
    }

    override fun onDestroy() {
        clearWebState()
        webView?.let { view ->
            (view.parent as? ViewGroup)?.removeView(view)
            view.stopLoading()
            view.destroy()
        }
        webView = null
        super.onDestroy()
    }

    private fun inspectCookies(url: String?) {
        if (delivered) return
        val manager = CookieManager.getInstance()
        val token = PlayWebLoginParser.extractOAuthToken(manager.getCookie(EMBEDDED_SETUP_URL))
            ?: url?.let { PlayWebLoginParser.extractOAuthToken(manager.getCookie(it)) }
            ?: return

        val view = webView
        if (view == null) {
            val email = capturedEmail
            if (!email.isNullOrBlank()) {
                finishWithCredentials(email, token)
            } else {
                promptForEmail(token)
            }
            return
        }

        view.evaluateJavascript(EXTRACT_EMAIL_JS) { raw ->
            if (delivered) return@evaluateJavascript
            val decoded = decodeJsString(raw)
            val foundEmail = PlayWebLoginParser.extractEmailFromText(decoded) ?: capturedEmail
            if (!foundEmail.isNullOrBlank()) {
                finishWithCredentials(foundEmail, token)
            } else {
                promptForEmail(token)
            }
        }
    }

    private fun captureEmailHint(view: WebView?) {
        if (delivered || view == null) return
        view.evaluateJavascript(EXTRACT_EMAIL_JS) { raw ->
            val decoded = decodeJsString(raw)
            val found = PlayWebLoginParser.extractEmailFromText(decoded)
            if (!found.isNullOrBlank()) {
                capturedEmail = found
            }
        }
    }

    private fun promptForEmail(oauthToken: String) {
        if (delivered || isFinishing || isDestroyed) return
        val input = EditText(this).apply {
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS
            hint = "you@gmail.com"
        }
        AlertDialog.Builder(this)
            .setTitle("Confirm Google account")
            .setMessage("Enter the email address for the signed-in Google account.")
            .setView(input)
            .setCancelable(false)
            .setNegativeButton("Cancel") { _, _ -> finishCancelled() }
            .setPositiveButton("Continue") { _, _ ->
                val email = input.text?.toString()?.trim().orEmpty()
                if (email.contains('@')) {
                    finishWithCredentials(email, oauthToken)
                } else {
                    finishCancelled()
                }
            }
            .show()
    }

    private fun finishWithCredentials(email: String, oauthToken: String) {
        if (delivered) return
        delivered = true
        val data = Intent()
            .putExtra(EXTRA_EMAIL, email.trim())
            .putExtra(EXTRA_OAUTH_TOKEN, oauthToken.trim())
        setResult(RESULT_OK, data)
        finish()
    }

    private fun finishCancelled() {
        if (delivered) return
        delivered = true
        setResult(RESULT_CANCELED)
        finish()
    }

    private fun clearWebState() {
        try {
            val cookieManager = CookieManager.getInstance()
            cookieManager.removeAllCookies(null)
            cookieManager.flush()
        } catch (_: Throwable) {
        }
        try {
            WebStorage.getInstance().deleteAllData()
        } catch (_: Throwable) {
        }
        webView?.let { view ->
            try {
                view.clearCache(true)
                view.clearFormData()
                view.clearHistory()
            } catch (_: Throwable) {
            }
        }
    }

    private fun decodeJsString(raw: String?): String? {
        if (raw.isNullOrBlank() || raw == "null") return null
        return try {
            val parsed = JSONTokener(raw).nextValue()
            parsed as? String
        } catch (_: Throwable) {
            raw
        }
    }

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()

    companion object {
        const val EMBEDDED_SETUP_URL: String = "https://accounts.google.com/EmbeddedSetup"
        const val EXTRA_EMAIL: String = "net.xzos.upgradeall.play.EXTRA_EMAIL"
        const val EXTRA_OAUTH_TOKEN: String = "net.xzos.upgradeall.play.EXTRA_OAUTH_TOKEN"

        private val EXTRACT_EMAIL_JS: String = """
            (function() {
              try {
                var el = document.querySelector('[data-email]');
                if (el && el.getAttribute('data-email')) return el.getAttribute('data-email');
                var input = document.querySelector('input[type="email"]');
                if (input && input.value) return input.value;
                var m = (document.body && document.body.innerText || '').match(/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/);
                return m ? m[0] : '';
              } catch (e) {
                return '';
              }
            })();
        """.trimIndent()
    }
}
