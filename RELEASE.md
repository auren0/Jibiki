# Releasing Jibiki

Targets: Android, Windows, Linux. Run commands from the project root (PowerShell). Read the open point in THIRD_PARTY.md before publishing.

## Prepare
    python tool/build_db.py
    python tool/split_db.py
    flutter pub get
    flutter analyze
    flutter test

## Refresh dictionary data
Delete `tool/cache/`, then run the two Python commands above (downloads current sources; `assets/db/version.txt` is rewritten). Then bump the app version and release.

## Version bump
- `pubspec.yaml`: `version: X.Y.Z+N` (N must increase for every Android upload).
- `assets/db/version.txt`: written by `build_db.py`; a changed value reinstalls the dictionary on users' devices. Do not edit by hand unless you want that.

## Android
Create the keystore once (keep it outside the project):

    & "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore "$env:USERPROFILE\keys\jibiki.jks" -alias jibiki -keyalg RSA -keysize 4096 -validity 10000

(create the `keys` folder first; `keytool` from any JDK works)

`android/key.properties` (gitignored; forward slashes):

    storeFile=C:/Users/YOU/keys/jibiki.jks
    storePassword=...
    keyAlias=jibiki
    keyPassword=...

Without it the release build warns and signs with the debug key (not for distribution).

    flutter build apk --release --split-per-abi      # build/app/outputs/flutter-apk/
    flutter build appbundle --release                # build/app/outputs/bundle/release/app-release.aab

minSdk/targetSdk follow Flutter (24 / 36). R8 and resource shrinking are on. The release manifest removes INTERNET; check with `aapt2 dump badging <apk>`. Play Store icon: `dictionary_icons/play_store_512.png` (upload only, not in the build).

## Windows
Needs Inno Setup 6.

    powershell -ExecutionPolicy Bypass -File tool/installer/package_windows.ps1

Output in `dist/`: portable zip and `jibiki-X.Y.Z-setup.exe` (per-user, no admin, into `%LOCALAPPDATA%\Programs\Jibiki`). Installer only, after the script has staged `dist/Jibiki`:

    & "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe" tool\installer\jibiki.iss

The installer takes its version from the staged `jibiki.exe` (override with `/DAppVersion=X.Y.Z`).

Uninstall keeps user data in `%APPDATA%\Jibiki\Jibiki` (history, favorites, settings, log, and the dictionary copy). Delete that folder to remove everything. The portable zip uses the same data folder. The binaries are not code-signed, so SmartScreen may warn.

## Linux (CachyOS) - documentation only, not yet built or tested
    sudo pacman -S --needed base-devel clang cmake ninja pkgconf gtk3 xz git unzip curl
    flutter build linux --release      # build/linux/x64/release/bundle/

Build `assets/db_parts` first (or copy it from the Windows machine). Keep the bundle directory together.

Check:
- SQLite: the `sqlite3` package bundles its own library by default (look for `libsqlite3.so` in `bundle/lib`). If you switch it to the system library, `sqlite3` must have FTS5: `sqlite3 :memory: "create virtual table t using fts5(x)"`.
- Data: `~/.local/share/io.github.auren0.jibiki/` (dictionary.db, user.db, jibiki.log).
- First-launch install, search, handwriting, window title, taskbar icon (X11 and Wayland).

Install for one user:

    mkdir -p ~/.local/opt ~/.local/bin ~/.local/share/applications
    cp -r build/linux/x64/release/bundle ~/.local/opt/jibiki
    ln -s ~/.local/opt/jibiki/jibiki ~/.local/bin/jibiki
    cp -r linux/icons/hicolor ~/.local/share/icons/
    cp linux/jibiki.desktop ~/.local/share/applications/

`~/.local/bin` must be in PATH for `Exec=jibiki`. System-wide: `/opt/jibiki`, `/usr/bin/jibiki`, `/usr/share/icons/hicolor/`, `/usr/share/applications/`.

## Where the name and ids live
| What | File |
|---|---|
| Dart package, version | `pubspec.yaml` |
| In-app name | `lib/ui/app.dart`, `lib/ui/search_page.dart`, `lib/ui/about_page.dart` |
| Android id / namespace | `android/app/build.gradle.kts`, `android/app/src/main/kotlin/io/github/auren0/jibiki/` |
| Android label | `android/app/src/main/AndroidManifest.xml` |
| Windows exe, title, strings | `windows/CMakeLists.txt`, `windows/runner/main.cpp`, `windows/runner/Runner.rc` |
| Installer (never change AppId) | `tool/installer/jibiki.iss` |
| Linux id, binary, title | `linux/CMakeLists.txt`, `linux/runner/my_application.cc`, `linux/jibiki.desktop` |

Changing the Windows CompanyName/ProductName or an application id moves the app data folder.