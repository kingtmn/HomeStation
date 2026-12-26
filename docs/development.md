# Development

## Layout

- `app/` — Android sources, assets, and build scripts
- `demo/` — browser preview using the same front-end files
- `scripts/` — Magisk helpers
- `audio/` — OnePlus 7T DAC notes and a patcher for a user-supplied policy file

This is not a Gradle / Android Studio project. The current build is `aapt2` + `javac` + `d8` + `zipalign` + `apksigner`.

## Requirements

- JDK 17
- Android SDK Platform 36
- Build-Tools 34 or newer (`36.1.0` was used for the local public build)

Environment variables:

- `JAVA_HOME`
- `ANDROID_HOME` or `ANDROID_SDK_ROOT`
- Optional signing: `HOMESTATION_KEYSTORE`, `HOMESTATION_KEYSTORE_PASS`, `HOMESTATION_KEY_ALIAS`
- Optional test key directory: `HOMESTATION_TEST_KEY_DIR`

If no release keystore is provided, the build creates a clearly named **TESTSIGNED** APK. The default test key lives in the user config directory, not in the project parent folder. That is not a store or GitHub release signature.

## Version

- `versionName` 1.4.0
- `versionCode` 5
- `minSdk` 34
- `targetSdk` 36
- application id `dev.homestation.dashboard`

## Front-end

Edit files in `app/assets/`, then copy them to `demo/` so the browser preview stays in sync.

Weather uses Open-Meteo and needs attribution, which the UI shows.
