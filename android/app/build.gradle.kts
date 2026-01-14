plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    // الهوية الجديدة للتطبيق
    namespace = "com.mchoose.admin.test"
    compileSdk = flutter.compileSdkVersion

    // 🚀 تم التحديث إلى النسخة المطلوبة من قبل المكتبات (app_links, image_picker, إلخ)
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        // معرف التطبيق الفريد
        applicationId = "com.mchoose.admin.test"
        
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        getByName("release") {
            // يستخدم توقيع debug حالياً، قم بتغييره عند النشر الرسمي
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // نظام إدارة إصدارات Kotlin الحديث لضمان التوافق
    implementation(platform("org.jetbrains.kotlin:kotlin-bom"))
    implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk7")
}