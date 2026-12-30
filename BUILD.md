# Muin — build notes (verified 28 Dec 2026)

## Environment finding
This sandbox cannot build a Flutter APK: 2 GB RAM, 1 CPU, no swap, and swapon is not permitted.
`dart compile kernel` on a hello-world succeeds; on a Flutter app it fails with
"Bad state: Generating kernel failed!" and `dart analyze` crashes the analysis server (OOM).
Gradle/AGP/NDK all resolve fine, so the block is the Dart frontend's memory need.

## Toolchain that worked (on a machine with >=4 GB RAM)
    curl -sL https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.4-stable.tar.xz -o f.tar.xz
    xz -d -T0 -c f.tar.xz | tar xf -            # -> flutter/  (3.50.4 stable, Dart 3.14.4)
    curl -sL 'https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse' -o jdk.tar.gz
    curl -sL https://dl.google.com/android/repository/commandlinetools-linux-13114758_latest.zip -o cmd.zip
    mkdir -p $ANDROID_HOME/cmdline-tools && cp -r cmdline-tools $ANDROID_HOME/cmdline-tools/latest
    yes | sdkmanager --sdk_root=$ANDROID_HOME --licenses
    sdkmanager --sdk_root=$ANDROID_HOME "platform-tools" "platforms;android-36" "build-tools;36.0.0"
    flutter config --no-analytics --android-sdk $ANDROID_HOME
    flutter create --org com.muin --project-name muin --platforms android,web muin_app

## Project settings already applied
- android/app/build.gradle.kts: compileSdk = 36, minSdk = 24, targetSdk = 36
- AndroidManifest: android:label="مُعين"
- applicationId com.muin.muin

## Build
    flutter pub get
    flutter build apk --debug        # installable test APK, no keystore needed
    # output: build/app/outputs/flutter-apk/app-debug.apk

## Screenshots without an emulator
    flutter build web
    # serve build/web and open in headless Chrome at 412x915, device pixel ratio 2.5
    google-chrome --headless=new --window-size=412,915 --force-device-scale-factor=2.5 \
      --screenshot=out.png --virtual-time-budget=6000 "file://.../index.html"
