plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("com.google.gms.google-services")
}

android {
    compileSdk = 34
    namespace = "com.example.pratice"

    defaultConfig {
        applicationId = "com.example.pratice"
        minSdk = 21
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"

        // Only if you use a placeholder
        manifestPlaceholders["applicationName"] = "io.flutter.app.FlutterApplication"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:33.4.0"))
    implementation("com.google.firebase:firebase-messaging")
}
