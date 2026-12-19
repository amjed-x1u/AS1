# How to run Student System (Windows)

## One-time setup (milestone 0)

1. Install **Git for Windows**: https://git-scm.com/download/win (accept the defaults).
2. Install **Flutter**: follow https://docs.flutter.dev/get-started/install/windows/mobile
   and choose "Android" as the target. Unzip Flutter to a simple path such as
   `C:\dev\flutter` (no spaces) and add `C:\dev\flutter\bin` to your PATH.
3. Install **Android Studio**: https://developer.android.com/studio. Open it once,
   let it download the Android SDK, then in *Device Manager* create a virtual
   phone (for example Pixel 8, latest Android).
4. Install **VS Code** and its **Flutter** extension.
5. Open a new terminal (PowerShell) and run:

   ```
   flutter doctor
   flutter doctor --android-licenses
   ```

   Accept the licenses. `flutter doctor` should show green ticks for Flutter,
   Android toolchain and Android Studio. (Visual Studio and Chrome can stay
   red; we do not need them.)

This project was built and tested with **Flutter 3.50.3** (Dart 3.14.3).

## Run the app

From the `student_system` folder:

```
flutter pub get
flutter run
```

Start the virtual phone from Android Studio's Device Manager first, or plug in
an Android phone with USB debugging turned on. While the app runs, press `r`
in the terminal to reload your code changes instantly, and `q` to quit.

## Run it in a browser (web)

```
flutter build web
python -m http.server 8080 --directory build/web
```

Then open http://localhost:8080 in Edge or Chrome. (`flutter run -d edge` also
works on most PCs; if it fails with a firewall message, use the two commands
above.)

## After changing a database table

```
dart run build_runner build
```

This regenerates `lib/core/database/app_database.g.dart`.

## Check the code

```
flutter analyze     # finds mistakes without running the app; should say "No issues found!"
flutter test        # runs the automatic tests; should say "All tests passed!"
```

If you change a file in `lib/core/l10n/*.arb`, run `flutter gen-l10n` (or just
`flutter run`, which does it for you).
