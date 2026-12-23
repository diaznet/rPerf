plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.diaznet.rPerf"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.diaznet.rPerf"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Release signing happens in CI, after the build, with apksigner --alignment-preserved
            // (see .github/workflows/release.yml): the published APK must be the unsigned build plus
            // a signature, so F-Droid can reproduce it. RPERF_UNSIGNED_RELEASE=true leaves the APK
            // unsigned for that step; otherwise the debug key lets `flutter run --release` install.
            signingConfig = if (System.getenv("RPERF_UNSIGNED_RELEASE") == "true") null
                else signingConfigs.getByName("debug")
        }
    }

    // F-Droid rejects the encrypted dependency report AGP embeds in the signing block
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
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
