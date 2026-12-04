try {
    val pe = Class.forName("java.lang.ProcessEnvironment")
    val envField = pe.getDeclaredField("theEnvironment")
    envField.isAccessible = true
    val env = envField.get(null) as? MutableMap<String, String>
    env?.remove("ANDROID_PREFS_ROOT")

    val ciEnvField = pe.getDeclaredField("theCaseInsensitiveEnvironment")
    ciEnvField.isAccessible = true
    val ciEnv = ciEnvField.get(null) as? MutableMap<String, String>
    ciEnv?.remove("ANDROID_PREFS_ROOT")
} catch (_: Throwable) {}

System.clearProperty("android.prefs.root")
System.clearProperty("ANDROID_PREFS_ROOT")

pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}

include(":app")
