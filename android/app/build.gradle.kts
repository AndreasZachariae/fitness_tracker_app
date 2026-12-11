import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (SPEC §3): ../.secrets/key.properties relative to android/; storeFile is relative to .secrets/.
// Never fall back to the debug key for release builds.
val keystorePropertiesFile = rootProject.file("../.secrets/key.properties")
val keystoreProperties =
    Properties().apply {
        if (keystorePropertiesFile.exists()) {
            keystorePropertiesFile.inputStream().use { load(it) }
        }
    }

android {
    // Never change namespace/applicationId: the installed release app with real data depends on it.
    namespace = "de.gymlog.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Required by flutter_local_notifications (1.2.0).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "de.gymlog.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Native libraries of packages (sqlite3, jni) only for the platforms Flutter builds, e.g. arm64 only
        // with --target-platform android-arm64 (scripts/build-release-apk.sh, ~23 MB instead of ~70 MB).
        // The Flutter Gradle plugin always lists all three ABIs; it runs before this block.
        val abiOf = mapOf("android-arm" to "armeabi-v7a", "android-arm64" to "arm64-v8a", "android-x64" to "x86_64")
        (project.findProperty("target-platform") as String?)
            ?.split(",")
            ?.mapNotNull { abiOf[it.trim()] }
            ?.takeIf { it.isNotEmpty() }
            ?.let { abis ->
                ndk {
                    abiFilters.clear()
                    abiFilters.addAll(abis)
                }
            }
    }

    buildFeatures {
        resValues = true
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                storeFile = File(keystorePropertiesFile.parentFile, keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            // Separate DEV app with its own data; signed with the default debug keystore in ~/.android.
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "body.dev()")
        }
        // The Flutter Gradle plugin creates "profile" via initWith(debug) before this block runs,
        // so it would not inherit the suffix. Keep it a DEV app, never the real one.
        maybeCreate("profile").apply {
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "body.dev()")
        }
        release {
            resValue("string", "app_name", "body.fit()")
            signingConfig = signingConfigs.findByName("release")
            // 2.2.1: not shrunk, like the DEV builds. Flutter switches R8 on for release only, so the real app ran
            // other Android code than the tested DEV app: the QR scanner of the Play services did nothing (2.2.1),
            // before that the Bluetooth plugin (1.6.3) and the notification icon (1.3.1). Costs ~3.5 MB.
            isMinifyEnabled = false
            isShrinkResources = false
        }
        // DEV app over the air (1.2.2): release-mode Dart (fast, small), but the DEV app de.gymlog.app.dev with its
        // yellow icon, signed with the same debug key as install-dev.sh, so both update each other. The real app
        // and its release signing above are not touched. Built by scripts/build-dev-apk.sh (gradle assembleBeta).
        create("beta") {
            initWith(getByName("release"))
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "body.dev()")
            signingConfig = signingConfigs.getByName("debug")
            matchingFallbacks += listOf("release")
            // Not shrunk: Flutter copies this build type with its minify flag into the plugin modules, which would
            // then be shrunk on their own and lose their classes. Release-only resource problems (the notification
            // icon, 1.3.1) are caught by res/raw/keep.xml, its test and the APK check in scripts/release-build.sh.
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }

    // The DEV icons of debug/profile also for beta.
    sourceSets.getByName("beta").res.srcDir("src/debug/res")
}

// Version of DEV builds (beta) from scripts/build-dev-apk.sh: -Pgymlog-version-code / -Pgymlog-version-name.
androidComponents {
    onVariants(selector().withBuildType("beta")) { variant ->
        val code = (project.findProperty("gymlog-version-code") as String?)?.toInt()
        val name = project.findProperty("gymlog-version-name") as String?
        variant.outputs.forEach { output ->
            if (code != null) output.versionCode.set(code)
            if (name != null) output.versionName.set(name)
        }
    }
}

val verifyReleaseSigning by tasks.registering {
    description = "Fails release builds when the release signing key is missing."
    val propertiesFile = keystorePropertiesFile
    doFirst {
        if (!propertiesFile.exists()) {
            throw GradleException(
                "Signaturschlüssel fehlt – siehe README, Schritt 4 (erwartet: ${propertiesFile.absolutePath})",
            )
        }
    }
}

tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    dependsOn(verifyReleaseSigning)
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Java time APIs on older Android for flutter_local_notifications (1.2.0).
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // 2.0.0: QR scanner of the Google Play services for robot battles, without camera permission.
    implementation("com.google.android.gms:play-services-code-scanner:16.1.0")
}
