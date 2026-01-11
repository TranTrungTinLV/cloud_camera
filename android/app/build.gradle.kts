import java.util.Properties
import java.io.FileInputStream
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("C:/Users/Admin/Workspace/camera-app/android/app/keystore")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.foursgen.cameraiot"
    ndkVersion = "29.0.14206865"
    compileSdk = 36
    defaultConfig {
        applicationId = "com.foursgen.cameraiot"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
        ndk {
            abiFilters += listOf( "arm64-v8a")
        }
    }

    packagingOptions {
        jniLibs {
            useLegacyPackaging = false
        }
        exclude("AndroidManifest.xml")
        exclude("**/module-info.class")
        exclude("META-INF/LICENSE.txt")
        exclude("META-INF/NOTICE")
        exclude("META-INF/LICENSE")
        exclude("META-INF/NOTICE.txt")
        exclude("META-INF/INDEX.LIST")
        exclude("META-INF/maven/com.squareup.okio/okio/pom.properties")
        exclude("META-INF/maven/com.squareup.okio/okio/pom.xml")
        exclude("META-INF/android-offlinelog-api_release.kotlin_module")
        exclude("META-INF/android-offlinelog-upload_release.kotlin_module")

        pickFirst("lib/*/libc++_shared.so")
        pickFirst("lib/*/libgnustl_shared.so")
        pickFirst("lib/*/libv8android.so")
        pickFirst("lib/*/libv8wrapper.so")
        pickFirst("lib/*/libopenh264.so")
        pickFirst("lib/*/libyuv.so")
        pickFirst("lib/*/liblog.so")
        pickFirst("lib/*/libbytehook.so")
        pickFirst("lib/*/libxdl.so")
        pickFirst("lib/*/libsqlcipher.so")
        doNotStrip("*/mips/*.so")
        doNotStrip("*/mips64/*.so")
    }



    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }


    signingConfigs {
    getByName("debug") {
        storeFile = file("C:/Users/Admin/Workspace/camera-app/android/app/keystore")
        storePassword = "Ttt@2000"
        keyAlias = "key0"
        keyPassword = "Ttt@2000"
    }
}

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android.txt"),
                "proguard-rules.pro"
            )
        }
    }

}

configurations.all {
    exclude(group = "com.thingclips.smart", module = "thingsmart-modularCampAnno")
    exclude (group= "com.facebook.react", module= "react-native")
}

dependencies {
    implementation(fileTree(mapOf("dir" to "libs", "include" to listOf("*.jar", "*.aar"))))
    implementation("com.alibaba:fastjson:1.1.67.android")
    implementation("com.squareup.okhttp3:okhttp-urlconnection:3.14.9")

    // Tuya Smart Life SDK
    implementation(platform("com.thingclips.smart:thingsmart-BizBundlesBom:6.11.1"))
    implementation("com.thingclips.smart:thingsmart-bizbundle-cloud_storage")
    implementation("com.thingclips.smart:thingsmart-bizbundle-family")
    implementation("com.thingclips.smart:thingsmart-bizbundle-scene")
    implementation("com.google.firebase:firebase-analytics:17.4.1")
    implementation("com.google.firebase:firebase-messaging:24.0.2")  // version mới nhất tương ứng BoM
    implementation ("com.facebook.android:facebook-android-sdk:[5,6)"){
        exclude(group = "com.facebook.android", module = "facebook-share")
    }
    // Source - https://stackoverflow.com/a
// Posted by HaiN
// Retrieved 2025-12-19, License - CC BY-SA 4.0
    implementation("com.google.ai.edge.litert:litert:1.4.0")
    implementation(platform("com.google.firebase:firebase-bom:34.6.0"))
    implementation("com.google.ai.edge.litert:litert-support:1.4.0")
    implementation("com.google.ai.edge.litert:litert-metadata:1.4.0")
    implementation("com.google.ai.edge.litert:litert-api:1.4.0")
    implementation("com.thingclips.smart:thingsmart-bizbundle-camera")
    implementation("com.thingclips.smart:thingsmart-bizbundle-miniapp")
    implementation("com.thingclips.smart:thingsmart-bizbundle-homekit")
    implementation("com.thingclips.smart:thingsmart-bizbundle-ipckit")
    implementation("com.thingclips.smart:thingsmart-bizbundle-bizkit")
    implementation("com.facebook.soloader:soloader:0.11.0")
    implementation("com.thingclips.smart:thingsmart:6.11.1")
    implementation("com.thingclips.smart:thingsmart-bizbundle-basekit") {
        exclude(group = "com.thingclips.smart", module = "thingplugin-annotation")
    }
    implementation("com.thingclips.smart:thingsmart-expansion-sdk:6.7.0")
    implementation("com.google.zxing:core:3.5.2")
    implementation("androidx.appcompat:appcompat:1.7.1")
    implementation ("com.thingclips.smart:thingsmart-ipcsdk:6.11.1")
    implementation("com.tuya.smart:tuyasmart-imagepipeline-okhttp3:0.0.1")
    implementation ("androidx.constraintlayout:constraintlayout:2.2.1")
    implementation ("com.thingclips.smart:thingsmart-p2p-channel-sdk:3.4.62")
    implementation ("com.thingclips.smart:thingsmart-ipc-camera-autotest:5.0.0")
    implementation ("com.thingclips.smart:thingsmart-ipc-camera-cloudtool:5.0.0")
    //timeline view
    implementation ("com.thingclips.smart:thingsmart-ipc-camera-timeline:1.1.0")
    implementation("com.thingclips.smart:thingsmart-bizbundle-panel")

}

repositories {
    google()
    mavenCentral()
    mavenCentral()
    jcenter()
    maven (  "https://maven-other.tuya.com/repository/maven-releases/" )
    maven (  "https://maven-other.tuya.com/repository/maven-public/" )
    maven (  "https://maven-other.tuya.com/repository/maven-commercial-releases/" )
    maven ( "https://maven.aliyun.com/nexus/content/repositories/central/" )
    maven (  "https://jitpack.io" )
    maven (  "https://maven.aliyun.com/repository/public" )
    maven (  "https://central.maven.org/maven2/" )
    maven (  "https://oss.sonatype.org/content/repositories/snapshots/" )
    maven (  "https://developer.huawei.com/repo/" )
}
