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

#### Microsoft Store MSIX

The Windows workflows can also build an unsigned `.msix` package for Microsoft Store submission.
The Store signs the submitted package, so this path does not require a paid signing certificate.
The existing ZIP remains a separate, unsigned download and may be blocked by Smart App Control.

After creating a Microsoft Store developer account and reserving the app name, add these repository
variables using the package identity shown in Partner Center:

- `STORE_PACKAGE_IDENTITY_NAME`
- `STORE_PUBLISHER`
- `STORE_PUBLISHER_DISPLAY_NAME`

With those variables set, both Windows workflows upload an `echo-windows-x64-msix` artifact. The
MSIX step is skipped until the identity values are configured. The Store will sign the package
during submission; the unsigned CI artifact is not intended for direct installation.

Store listing copy and basic artwork assets are preserved in `docs/store-listing.md`
and `docs/store-assets/`.

To build an MSIX locally, install the Windows SDK (which provides `MakeAppx.exe`), build the release
ZIP, then run the packager with the identity values from Partner Center:

```powershell
winget install --id Microsoft.WindowsSDK.10.0.26100 --exact
.\gradlew.bat :apps:desktop:packageWindowsX64ReleaseZip
.\apps\desktop\package-msix.ps1 `
  -SourceZip (Get-ChildItem apps/desktop/build/distributions/*-windows-x86_64.zip | Select-Object -First 1).FullName `
  -IdentityName "<Store package identity>" `
  -Publisher "<Store publisher>" `
  -PublisherDisplayName "<Store publisher display name>" `
  -PackageVersion "0.1.0" `
  -OutputPath "apps/desktop/build/distributions/Echo-windows-x86_64.msix"
```

Microsoft's new individual developer onboarding has no registration fee, but requires identity
verification. Store certification also reviews the app's functionality and extension flow. See
[open a Microsoft Store developer account](https://learn.microsoft.com/windows/apps/publish/partner-center/open-a-developer-account)
and [MSIX signing options](https://learn.microsoft.com/windows/msix/package/signing-package-overview).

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
