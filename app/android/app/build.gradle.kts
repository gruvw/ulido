plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// given by scripts/build, dev by default, see "Channels" in README.md
fun option(name: String, default: String) = providers.environmentVariable(name).getOrElse(default)
val channel = option("ULIDO_CHANNEL", "dev")

android {
    namespace = "org.ulido"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = option("ULIDO_ID", "org.ulido.dev")
        manifestPlaceholders["appLabel"] = option("ULIDO_NAME", "Ulido Dev")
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
    }

    buildTypes {
        release {
            // the beta and release channels are signed after the build, see .github/actions/sign-apk
            signingConfig = if (channel == "dev") signingConfigs.getByName("debug") else null
        }
    }

    // replaces the icons of dev and beta, in "main"
    if (channel == "release") {
        buildTypes.configureEach { sourceSets.getByName(name).res.srcDir("src/icons_release/res") }
    }

    packaging {
        jniLibs {
            // Compresses the native code, which is there once for each processor type.
            // APK is half the size, Android then unpacks the code when installing.
            useLegacyPackaging = true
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
