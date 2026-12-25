plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release workflow signs with one private key, so a new version installs
// over the old one. Unset or empty means a local build.
val releaseKeystore: String? =
    System.getenv("ANDROID_KEYSTORE_PATH")?.takeIf { it.isNotBlank() }

android {
    namespace = "com.youssefhikal.mikohero"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.youssefhikal.mikohero"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseKeystore != null) {
            create("release") {
                val password = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                if (password.isNullOrBlank()) {
                    error("ANDROID_KEYSTORE_PASSWORD is needed with ANDROID_KEYSTORE_PATH.")
                }
                storeFile = file(releaseKeystore)
                storePassword = password
                keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                    ?.takeIf { it.isNotBlank() } ?: "iam-hero"
                keyPassword = password
            }
        }
    }

    buildTypes {
        release {
            // Local builds keep the debug key of the computer that made them.
            signingConfig = signingConfigs.getByName(
                if (releaseKeystore != null) "release" else "debug"
            )
        }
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
