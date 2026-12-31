package net.xzos.upgradeall.telemetry

/** Entry point discovered reflectively by [TelemetryBridge] in telemetry builds. */
class OptionalTelemetryInstaller : TelemetryInstaller {
    override fun create(): TelemetryBackend = RemoteTelemetryBackend()
}
