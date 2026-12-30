import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val appVersion = Properties().apply { rootProject.file("../version.properties").inputStream().use { load(it) } }

android {
    namespace = "com.homeboard.homeboard_flutter"
    compileSdk = 35


    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.homeboard.homeboard_flutter"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        ndk { abiFilters += "armeabi-v7a" }
        minSdk = 29
        targetSdk = 35
        versionCode = appVersion.getProperty("versionCode").toInt()
        versionName = appVersion.getProperty("versionName")
    }

    packaging { jniLibs { excludes += setOf("lib/arm64-v8a/**", "lib/x86_64/**", "lib/x86/**") } }

    buildTypes {
        release {
            // Hosted CI produces an unsigned candidate; the local prototype keeps
            // its existing identity so adb upgrades preserve installed app data.
            signingConfig = if (providers.gradleProperty("homeboardUnsignedRelease").orNull == "true") {
                null
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("com.google.mlkit:digital-ink-recognition:19.0.0")
    implementation("androidx.core:core:1.13.1")
}
