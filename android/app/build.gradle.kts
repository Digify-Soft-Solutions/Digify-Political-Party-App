import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasKeystoreProperties = keystorePropertiesFile.exists()
if (hasKeystoreProperties) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.rpp.akhandbharat.rpp_akhand_bharat"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.rpp.akhandbharat.rpp_akhand_bharat"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = maxOf(flutter.targetSdkVersion, 35)
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (hasKeystoreProperties) {
                val storeFilePath = keystoreProperties.getProperty("storeFile")
                    ?: throw GradleException("storeFile is missing in android/key.properties")
                val resolvedStoreFile = rootProject.file(storeFilePath)
                if (!resolvedStoreFile.exists()) {
                    throw GradleException("Release keystore file not found at: ${resolvedStoreFile.path}")
                }
                storeFile = resolvedStoreFile
                storePassword = keystoreProperties.getProperty("storePassword")
                    ?: throw GradleException("storePassword is missing in android/key.properties")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                    ?: throw GradleException("keyAlias is missing in android/key.properties")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                    ?: throw GradleException("keyPassword is missing in android/key.properties")
            }
        }
    }

    packaging {
        jniLibs {
            // Required for 16 KB page-size alignment in Android App Bundles.
            useLegacyPackaging = false
        }
    }

    buildTypes {
        debug {
            // Speed up wireless debug installs on arm64 devices (e.g. Realme RMX3151)
            ndk {
                abiFilters += listOf("arm64-v8a")
            }
        }
        release {
            // Enable R8 code shrinking & resource shrinking for production AABs.
            // Release signing requires android/key.properties (never falls back to debug).
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

gradle.taskGraph.whenReady {
    val runningReleaseBuild = allTasks.any {
        it.name.contains("Release", ignoreCase = false) &&
            (it.name.startsWith("bundle") ||
                it.name.startsWith("assemble") ||
                it.name.startsWith("package") ||
                it.name.startsWith("sign"))
    }
    if (runningReleaseBuild && !hasKeystoreProperties) {
        throw GradleException(
            "Production release build blocked: android/key.properties is missing. " +
                "Debug signing fallback is disabled for Google Play Store releases."
        )
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
