# Running DoomTrack

A short guide to getting DoomTrack running. For the full setup, every troubleshooting case and the project layout, see [README.md](README.md). The exact steps used to get it running on this PC are in the [Run log](#run-log-23-nov-2026) at the end.

DoomTrack is **Android only** (Android 7.0 / API 24 or newer). It won't run on iOS, Windows, web or desktop, even if Flutter lists those as devices.

---

## 1. What you need

- **Flutter SDK 3.47.x** (stable, Dart 3.13.5+)
- **Android Studio** or the Android command-line tools (for the SDK, `adb` and the emulator)
- **JDK 17 or newer** (Android Studio includes one; JDK 25 also works)
- An **Android phone** with USB debugging on, **or** an **Android emulator**

Check your setup:

```bash
flutter doctor
flutter doctor --android-licenses   # only if it reports unaccepted licences
```

Only the **Flutter** and **Android toolchain** sections need to pass.

---

## 2. Keep the project outside OneDrive

**Android builds fail inside a OneDrive folder.** OneDrive turns the generated `build\` folder into a cloud placeholder that Gradle can't delete, so every build after the first stops with:

```
Execution failed for task ':app:...'.
> Unable to delete directory '...\doomtrack\build\app\intermediates\...'
```

`flutter clean` doesn't fix it, because it can't delete the folder either. Copy the project to a folder OneDrive doesn't sync and build from there (PowerShell):

```powershell
robocopy "$env:USERPROFILE\OneDrive\Appdev\doomtrack" "C:\dev\doomtrack" /E /XD build .dart_tool .gradle ephemeral
cd C:\dev\doomtrack
```

The copy includes `.git`, so you can keep working and committing in `C:\dev\doomtrack`. Choose one folder to work in from now on. If you edit both, they'll drift apart.

---

## 3. Install dependencies

From the project folder:

```bash
flutter pub get
```

Run it again whenever `pubspec.yaml` changes. (`flutter run` also does this automatically.)

---

## 4. Start a device

**Option A: emulator (no phone needed).** You only need to create the virtual phone once (PowerShell):

```powershell
$sdk = "$env:LOCALAPPDATA\Android\Sdk"
& "$sdk\cmdline-tools\latest\bin\sdkmanager.bat" "emulator" "system-images;android-35;google_apis_playstore;x86_64"
& "$sdk\cmdline-tools\latest\bin\avdmanager.bat" create avd -n DoomTrack_Pixel_7 -k "system-images;android-35;google_apis_playstore;x86_64" -d pixel_7
```

Then, every time:

```bash
flutter emulators --launch DoomTrack_Pixel_7
```

**Option B: real phone.** Turn on **Developer options** (tap **Build number** 7 times) and then **USB debugging**. Plug the phone in and accept the prompt on its screen.

Check that Flutter can see the device:

```bash
flutter devices
```

If the emulator doesn't appear, or `adb devices` shows it as `offline` for more than a few minutes, its boot is stuck. Close the emulator window and cold-boot it:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -avd DoomTrack_Pixel_7 -no-snapshot-load -gpu host
```

---

## 5. Run the app

```bash
flutter run
```

If Flutter asks which device to use, pick the emulator or phone, or name it directly:

```bash
flutter run -d emulator-5554   # use the ID that `flutter devices` shows
```

A fresh build takes about 5 minutes (10+ on the very first build on a PC, while Gradle downloads the NDK and SDK parts). Later builds take 2–3 minutes. While it runs, press `r` to hot reload, `R` to restart and `q` to quit.

Ignore the `WARNING: A restricted method in java.lang.System`, the Kotlin Gradle Plugin (`usage_stats`) notice, and the `Skipped N frames` or `HWUI` lines. They're harmless.

> If Flutter suggests running `flutter create .`, **don't**. It means no Android device is connected. Go back to step 4.

---

## 6. On first launch

Tap **Grant** on each permission row:

| Permission | Needed? |
|---|---|
| Usage access | **Required.** Turn DoomTrack on in the list |
| Notifications | Recommended, so bedtime nudges can appear |
| Battery optimisation | Recommended, so the background watcher keeps running |

**Continue** becomes available once usage access is granted.

**To see a nudge straight away:** open **Settings**, turn on **Demo mode**, then stay in a tracked app (YouTube is preinstalled on the emulator). A nudge should arrive within about 45 seconds. Turn demo mode off when you're done.

To open YouTube on the running emulator from PowerShell, instead of finding it in the app list:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" shell monkey -p com.google.android.youtube -c android.intent.category.LAUNCHER 1
```

---

## 7. Other commands

```bash
flutter test                 # unit tests, no device needed
flutter build apk --release  # → build/app/outputs/flutter-apk/app-release.apk
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

To test on a real device, work through [docs/device-checklist.md](docs/device-checklist.md).

---

## Run log (23 Nov 2026)

These are the steps used to get DoomTrack running on the `DoomTrack_Pixel_7` emulator on this PC (Windows 11, Flutter 3.47.6), including what went wrong along the way.

1. **Ran the app with no device available.** `flutter run -d emulator-5554` printed `No supported devices found with name or id matching 'emulator-5554'` and listed only Windows, Chrome and Edge.

2. **Checked the emulator.** The SDK, system image and `DoomTrack_Pixel_7` virtual phone were all installed, and hardware acceleration was working (`emulator.exe -accel-check` → `WHPX ... is installed and usable`). But `adb devices` showed `emulator-5554 offline`, and it had been like that for 30 minutes, so the boot was stuck. The emulator was also set to software rendering (`hw.gpu.enabled = no`), which makes booting slow.

3. **Cold-booted the emulator with GPU rendering.** Stopped the stuck emulator processes (`emulator.exe` and `qemu-system-x86_64.exe`), then ran:

   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -avd DoomTrack_Pixel_7 -no-snapshot-load -gpu host
   ```

   It finished booting in about 1 minute (`adb shell getprop sys.boot_completed` → `1`). Then turned on GPU rendering for future launches by editing `%USERPROFILE%\.android\avd\DoomTrack_Pixel_7.avd\config.ini`:

   ```ini
   hw.gpu.enabled = yes
   hw.gpu.mode = host
   ```

   `flutter devices` now listed `sdk gphone64 x86 64 • emulator-5554 • android-x64 • Android 15 (API 35) (emulator)`.

4. **Built from the OneDrive folder, which failed.** `flutter run -d emulator-5554` in `C:\Users\danie\OneDrive\Appdev\doomtrack` stopped twice with `BUILD FAILED ... Unable to delete directory '...\build\app\intermediates\...'`. These didn't help:
   - deleting the folder named in the error (the next build failed on a different folder)
   - `flutter clean` (`Failed to remove ...\build. A program may still be using a file`)
   - stopping the Gradle daemon (`android\gradlew.bat --stop`)

   `build\` turned out to have the `ReparsePoint, ReadOnly` attributes, which means OneDrive had made it a cloud placeholder. See section 2.

5. **Built from a copy outside OneDrive, which worked.** Copied the project to a temporary local folder, leaving out the generated folders, git history and the unused iOS and desktop folders:

   ```powershell
   robocopy "C:\Users\danie\OneDrive\Appdev\doomtrack" "<temp folder>\doomtrack" /E /XD build .dart_tool .gradle ephemeral .git .superpowers .impeccable ios linux macos web windows /XF .flutter-plugins-dependencies
   ```

   For your own working copy, use the command in section 2, which keeps `.git`.

   Then ran `flutter run -d emulator-5554` from the copy. Result:

   ```
   √ Built build\app\outputs\flutter-apk\app-debug.apk
   Installing build\app\outputs\flutter-apk\app-debug.apk...  3.2s
   Flutter run key commands.
   ```

   The build took about 5 minutes. DoomTrack opened on its home screen showing "0m today", the "Last night" bedtime card (10:00 PM – 6:00 AM) and the 7-day chart. Permissions had already been granted by an earlier install, so onboarding was skipped.
