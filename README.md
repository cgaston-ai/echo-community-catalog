# WIP
you have stumbled upon the compose version of echo

## Description

This repository expands on the work-in-progress Compose Multiplatform version of Echo, originating
in [brahmkshatriya/echo](https://github.com/brahmkshatriya/echo). The upstream contributors created
the original app, shared architecture, and platform support; this project preserves that history
and builds on their work.

## Project structure
- `client`: shared Echo logic, Compose UI, resources, and platform-specific implementations.

The app itself is multiple Gradle application modules that depend on the `client` module.
- `apps/android`
- `apps/desktop` (Linux, Windows, Mac) (we don't allow JVM here)
- `apps/web`
- `apps/ios`

To run:
- Android: `./gradlew :apps:android:runDebug`
- Desktop: `./gradlew :apps:desktop:runDebugExecutableDesktop` (Windows: `gradlew.bat :apps:desktop:runDebugExecutableDesktop`)
- Web: `./gradlew :apps:web:wasmJsBrowserDevelopmentRun`
- iOS: Open `apps/ios/iosApp.xcodeproj` in Xcode

## Community extension catalog

The bundled `client/src/commonMain/composeResources/files/community_extensions.json` contains
33 extension listings collected from the available GitHub repository JSON catalog supplied for
this project. It preserves each listing's name, description, icon, homepage, and latest-release
URL. Listings are available in Extensions search; their release URL is resolved when an extension
is installed, rather than making a network request for every listing during search.

## Building desktop and Android artifacts

Use JDK 21 and the Gradle wrapper. Build outputs are kept under the respective module's `build`
directory.

### Windows x64

```powershell
.\gradlew.bat :apps:desktop:runtimeLoaderNativeBuildMingwX64
```

The runtime-loader executable and staged resources are written to
`apps/desktop/build/runtime-loader/mingwX64/out/`; the executable is `echo.exe`.

The desktop app currently declares only Kotlin/Native's `mingwX64` Windows target. This repository
does not produce a 32-bit Windows executable.

### Android

Install the Android SDK platform matching `compileSdk` in `gradle/libs.versions.toml`, then run:

```powershell
.\gradlew.bat :apps:android:assembleRelease
```

The APK is written under `apps/android/build/outputs/apk/release/`. The app targets the configured
compile SDK (currently API 37.2) and supports Android API 24 and newer. No ABI splits are configured,
so Gradle produces a single release APK using the native libraries available from its dependencies.
The release build currently uses the debug signing configuration; use a production signing
configuration before publishing through an app store.
