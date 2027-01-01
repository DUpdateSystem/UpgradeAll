package net.xzos.upgradeall.telemetry

import com.google.firebase.crashlytics.FirebaseCrashlytics

/** Non-fatal error reported from Dart. Its stack trace is the Dart stack. */
class DartReportedError(message: String) : Exception(message)

/** Sends Dart and bridge errors to Firebase Crashlytics as non-fatal events. */
class RemoteTelemetryBackend : TelemetryBackend {
    private val crashlytics: FirebaseCrashlytics
        get() = FirebaseCrashlytics.getInstance()

    override fun recordError(
        message: String,
        stackTrace: String?,
        fatal: Boolean,
        keys: Map<String, String>,
    ) = synchronized(RemoteTelemetrySettings) {
        if (!RemoteTelemetrySettings.read()) return@synchronized
        val client = crashlytics
        for ((key, value) in keys) {
            client.setCustomKey(key.take(64), value.take(1024))
        }
        client.setCustomKey("dart_fatal", fatal)
        val error = DartReportedError(message)
        val frames = parseDartStackTrace(stackTrace)
        if (frames.isNotEmpty()) {
            error.stackTrace = frames.toTypedArray()
        }
        if (!stackTrace.isNullOrBlank()) {
            client.log(stackTrace.take(MAX_LOG_CHARS))
        }
        client.recordException(error)
    }

    override fun log(message: String) = synchronized(RemoteTelemetrySettings) {
        if (RemoteTelemetrySettings.read()) {
            crashlytics.log(message.take(MAX_LOG_CHARS))
        }
    }

    override fun isCollectionEnabled(): Boolean = synchronized(RemoteTelemetrySettings) {
        RemoteTelemetrySettings.read()
    }

    override fun setCollectionEnabled(enabled: Boolean) = synchronized(RemoteTelemetrySettings) {
        RemoteTelemetrySettings.set(enabled)
    }

    private companion object {
        const val MAX_LOG_CHARS = 16_000

        // Dart frames look like: #3      Foo.bar (package:app/foo.dart:12:34)
        val FRAME = Regex("^#(\\d+)\\s+(.+?)\\s+\\((.+):(\\d+)(?::\\d+)?\\)\\s*$")

        fun parseDartStackTrace(stackTrace: String?): List<StackTraceElement> {
            if (stackTrace.isNullOrBlank()) return emptyList()
            return stackTrace.lineSequence().mapNotNull { line ->
                val match = FRAME.find(line.trim()) ?: return@mapNotNull null
                val member = match.groupValues[2]
                val file = match.groupValues[3]
                val lineNumber = match.groupValues[4].toIntOrNull() ?: 0
                StackTraceElement("dart", member, file, lineNumber)
            }.take(128).toList()
        }
    }
}
