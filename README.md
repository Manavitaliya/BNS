# BNS 2023 — Android Flutter App

A Flutter Android legal reference app for the Bharatiya Nyaya Sanhita, 2023.

## Included in this source package
- Home dashboard and bottom navigation
- 20 chapter index and all 358 section entries
- Full English section text supplied in the bundled BNS reader dataset (edition marked 6 October 2025)
- Search across section number, title, chapter and text
- Section reading view with colour-coded subsection/clause/explanation/illustration indentation
- Expandable bottom context panel
- Local bookmarks, recently viewed sections and per-section notes
- Copy statutory text and previous/next section navigation

## Build an Android APK (Windows)

1. Install Flutter SDK and Android Studio. In a terminal, run `flutter doctor` and resolve Android toolchain issues.
2. Extract this folder.
3. Double-click `BUILD_APK.bat`. It generates the Android platform scaffold without replacing the app code, downloads the Flutter packages and builds the release APK. Alternatively, open a terminal in this folder and run `BUILD_APK.bat`.

4. The installable APK will be created at:

`build\app\outputs\flutter-apk\app-release.apk`

5. Copy that APK to your Android phone and install it. If Android asks, allow installation from that file manager/browser.

The batch file requires Flutter to be installed and available on PATH. Android Studio should be installed so the Android SDK and licenses are available.

## Legal text / amendment note
The bundled statutory reader contains 358 sections and identifies its source edition as “As on 6 October 2025”. A BNS (Amendment) Bill, 2026 proposing insertion of section 24A was introduced in the Rajya Sabha on 13 March 2026; a Bill is not itself an enacted amendment, so proposed section 24A is deliberately not inserted into the enacted bare-act text in this build. Verify the latest Gazette/India Code text before relying on the app in legal proceedings.

## Scope note
The Case Laws and Quick Insights tabs are clearly marked as research placeholders; no unverified judgments or legal commentary are fabricated. Related navigation currently offers nearby provisions in the same section index. The app works offline after installation.
