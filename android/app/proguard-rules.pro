# Unused since 2.2.1: release builds are no longer shrunk (android/app/build.gradle.kts). Kept in case R8 is ever
# switched on again.
# 1.6.3: the real app did not ask for "Geräte in der Nähe" while the DEV app did. GymLog now asks itself
# (MainActivity); keeping the Bluetooth plugin whole rules out that shrinking breaks the plugin otherwise.
-keep class com.navideck.universal_ble.** { *; }
