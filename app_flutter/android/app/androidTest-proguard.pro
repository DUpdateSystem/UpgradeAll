# Applies only to the instrumentation APK, not to the UpgradeAll application.
-dontwarn com.google.errorprone.annotations.CanIgnoreReturnValue
-dontwarn com.google.errorprone.annotations.MustBeClosed
-keep class net.xzos.upgradeall.integration.** { *; }
