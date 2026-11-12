# DoomTrack

An Android app that tracks how long you spend in social apps (Instagram, TikTok, YouTube, and others), shows daily usage reports, and sends a gentle nudge when you've been in one app too long at bedtime. Tapping the nudge opens a 60-second breathing exercise and then a short list of wind-down activities.

Everything stays on the phone. The app makes no network calls.

**Platform:** Android only (7.0 / API 24 or newer). There is no iOS build, and an iPhone can't run it: iOS doesn't let apps read other apps' usage, and iPhone builds need a Mac. **No Android phone? Run it on the Android emulator on your PC (section 3A).**

---

## 1. Prerequisites

| Tool | Version | Notes |
|---|---|---|
| Flutter SDK | 3.47.x, stable channel (Dart 3.13.5+) | `pubspec.yaml` requires Dart `^3.13.5` |
| Android Studio or Android command-line tools | latest | Provides the Android SDK, `adb`, and an emulator |
| JDK | 17 | Bundled with Android Studio; the Gradle build targets Java 17 |
| Android phone **or** emulator | Android 7.0+ | An emulator works for the main flow (section 3A); a real phone tests everything |

Gradle downloads the Android SDK platform, NDK and CMake it needs on the first build.

**Real phone vs emulator:** DoomTrack reads Android usage stats for social apps, so the device needs at least one tracked app installed (Instagram, YouTube, …). An emulator with the **Play Store** image can install them, and onboarding, reports, demo mode nudges, breathing and activities all work. Background behaviour (nudges after a reboot, during long screen-off periods, or when a phone brand's battery saver closes apps) can only be tested properly on a real phone.

### Check your setup

```bash
flutter --version
flutter doctor
```

Fix anything `flutter doctor` flags under **Flutter** and **Android toolchain**. You can ignore the other sections. For example, **Visual Studio is missing necessary components** only matters for Windows desktop apps. To hide that check, run `flutter config --no-enable-windows-desktop`.

If it reports unaccepted Android licenses, run:

```bash
flutter doctor --android-licenses
```

---

## 2. Get the code and dependencies

```bash
git clone <repo-url>
cd doomtrack
flutter pub get
```

Run `flutter pub get` again after every pull that changes `pubspec.yaml`. If you skip it, tests and builds fail with `Couldn't resolve the package ...`.

---

## 3. Pick a device

Use **A** if you don't have an Android phone (for example, you have an iPhone). Use **B** if you do.

### A. Android emulator (no phone needed)

The emulator is a virtual Android phone that runs in a window on your PC. On iOS this is called a "simulator". These steps create a **Pixel 7 running Android 15 with the Play Store**. You need about 3 GB of disk space and 8 GB+ of RAM. The commands are for **PowerShell** on Windows.

**One-time setup:**

```powershell
$sdk = "$env:LOCALAPPDATA\Android\Sdk"

# 1. Download the emulator and an Android 15 Play Store image (~2-3 GB). Answer "y" to licence prompts.
& "$sdk\cmdline-tools\latest\bin\sdkmanager.bat" "emulator" "system-images;android-35;google_apis_playstore;x86_64"

# 2. Check hardware acceleration. It should say "WHPX ... is installed and usable".
& "$sdk\emulator\emulator.exe" -accel-check

# 3. Create the virtual phone. Answer "no" to the custom hardware profile question.
& "$sdk\cmdline-tools\latest\bin\avdmanager.bat" create avd -n DoomTrack_Pixel_7 -k "system-images;android-35;google_apis_playstore;x86_64" -d pixel_7
```

If step 2 says acceleration isn't usable, turn on **Windows Hypervisor Platform**. Open **Turn Windows features on or off**, tick it, then reboot. Virtualization must also be enabled in your BIOS/UEFI.

**Start the emulator (every time):**

```powershell
flutter emulators --launch DoomTrack_Pixel_7
```

A phone window opens. Wait until it shows the Android home screen; the first boot takes 1–2 minutes. Then check Flutter sees it:

```powershell
flutter devices    # should list "sdk gphone64 x86 64 ... emulator-5554"
```

**Using the emulator:** click to tap, click-and-drag to swipe, and drag down from the top edge to open notifications. The side toolbar has Back, Home, Recents, rotate and power. Closing the window shuts the virtual phone down.

**Tracked apps:** **YouTube comes preinstalled**, so you can test straight away. For more apps, open the **Play Store** on the emulator, sign in with a Google account and install Instagram, TikTok, and so on.

### B. Real Android phone

1. On the phone, open **Settings → About phone** and tap **Build number** 7 times. This turns on Developer options.
2. Go to **Settings → System → Developer options** and turn on **USB debugging**. The menu location varies by brand.
3. Connect the phone by USB and accept the **Allow USB debugging?** prompt on the phone.
4. Check that Flutter sees it:

   ```bash
   flutter devices
   ```

   The phone should appear in the list. If it doesn't, run `adb devices`. A device marked `unauthorized` means you haven't accepted the prompt on the phone yet.

---

## 4. Run the app

From the `doomtrack` folder, with the emulator running or the phone connected:

```bash
flutter run
```

This builds a **debug** APK, installs it on the emulator or phone and starts it with hot reload (`r` to reload, `R` to restart, `q` to quit). Leave this terminal open while you use the app.

Flutter may list Windows, Chrome and Edge as well. If it asks, pick the emulator or phone, or name it directly:

```bash
flutter run -d emulator-5554   # emulator; for a phone, use its ID from `flutter devices`
```

The **first build is slow**, often 10+ minutes, because Gradle downloads the NDK, CMake and SDK platform. Later builds take 2–3 minutes. The app starts on the DoomTrack welcome screen. In a debug build it can sit on the Flutter logo for a few seconds first.

---

## 5. First launch: grant permissions

DoomTrack opens on a welcome screen with three permission rows. Tap **Grant** on each one. Android sends you to a system screen for each permission. When you come back, the row turns green.

| Permission | Required? | What to do in system Settings |
|---|---|---|
| **Usage access** | **Yes** | Find **DoomTrack** in the list and turn it on |
| **Notifications** | Recommended | Allow, otherwise bedtime nudges can't appear |
| **Battery (optional)** | Recommended | Allow, so Android doesn't stop the background watcher and nudges arrive on time |

**Continue** unlocks once usage access is granted. You land on the home screen, and the bedtime watcher starts in the background as a foreground service with an ongoing notification.

> **Usage access toggle greyed out?** On Android 13+, APKs installed from a file (not through `flutter run`/`adb`) can be blocked with a "Restricted setting" message. Open **Settings → Apps → DoomTrack**, tap **⋮ → Allow restricted settings**, then try again.

---

## 6. Try it out

### See your usage
Use Instagram, YouTube or another tracked app for a few minutes, then open DoomTrack. The home screen shows today's total, your top apps and a bar chart of the last 7 days. Usage gets imported each time you open the app.

### Trigger a nudge quickly (demo mode)
Normally a nudge only fires during your bedtime window (default **23:00–06:00**) after **10 minutes** in one app. To test it right away:

1. Open **Settings** (gear icon) and turn on **Demo mode**. This sets a 30-second limit and treats any time as bedtime.
2. Open a tracked app (YouTube on the emulator, or Instagram and so on) and stay in it.
3. A nudge notification arrives within about 45 seconds.
4. Tap it. **Breathing** opens (60 s, skippable), then **Activities**.
5. Turn demo mode **off** when you're done.

### Adjust settings
In **Settings** you can change the bedtime start and end, the nudge limit (5–60 min) and which installed social apps are tracked.

### Debug screen (debug builds only)
**Settings → Debug: raw events & sessions** shows raw usage events from the last hour and today's stored sessions. Tap refresh after using an app. This entry is hidden in release builds.

---

## 7. Build an installable APK

```bash
# Debug APK (includes the Debug screen)
flutter build apk --debug
# → build/app/outputs/flutter-apk/app-debug.apk

# Release APK (smaller and faster)
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

Install it on a connected phone:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

You can also copy the APK to the phone and open it there. Allow installs from unknown sources when Android asks.

> The release build is currently signed with the **debug key** (see `android/app/build.gradle.kts`). That's fine for personal use and testing. Set up your own signing config before publishing to the Play Store.

---

## 8. Run the tests

```bash
flutter test
```

The unit tests cover session building, report math, bedtime logic, the nudge decider and settings. They need no device.

To check the app on a real phone, work through the manual checklist in [`docs/device-checklist.md`](docs/device-checklist.md) in order.

---

## Tracked apps

| App | Package |
|---|---|
| Instagram | `com.instagram.android` |
| TikTok | `com.zhiliaoapp.musically`, `com.ss.android.ugc.trill` |
| Facebook | `com.facebook.katana` |
| X | `com.twitter.android` |
| YouTube | `com.google.android.youtube` |
| Snapchat | `com.snapchat.android` |
| Reddit | `com.reddit.frontpage` |

Settings lists only the apps installed on the phone. To add an app, put it in `lib/tracking/tracked_apps.dart` **and** in the `<queries>` block of `android/app/src/main/AndroidManifest.xml`.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `Couldn't resolve the package '...'` | Run `flutter pub get` |
| Warning about plugins that apply Kotlin Gradle Plugin (`usage_stats`) | Harmless for now. It's a plugin deprecation notice and the build still succeeds |
| `flutter run` says *"consider running `flutter create .` to generate projects for these platforms"* | **Don't run it.** It means no Android device is connected, so Flutter only found Windows/Chrome/Edge. DoomTrack is Android only. Connect your phone (section 3) and check it appears in `flutter devices` |
| `adb: command not found` | `adb` lives in the Android SDK at `%LOCALAPPDATA%\Android\Sdk\platform-tools`. Add that folder to your `PATH`, or call `adb.exe` by its full path |
| Phone not listed by `flutter devices` | Check the USB cable carries data, USB debugging is on, and you accepted the prompt. Run `adb kill-server && adb devices` |
| Home screen says "DoomTrack can't see app usage." | Usage access was revoked. Tap **Open settings** on the banner and turn it back on |
| "Nudges are off because notifications are blocked." | Tap **Allow** on the banner, or allow notifications for DoomTrack in system Settings |
| "Nudges may be unreliable" banner | Tap **Fix** and allow the battery exemption. Some brands (Xiaomi, Huawei, Oppo, Samsung) also need DoomTrack set to "No restrictions" or allowed to autostart in their own battery settings |
| No nudge in demo mode | Make sure the app you're using is tracked (Settings), notifications are allowed, and the DoomTrack ongoing notification is present. If it isn't, reopen the app to restart the watcher |
| Reports are empty | Open a tracked app for a bit, then reopen DoomTrack. On the emulator, use YouTube or install a tracked app from the Play Store (section 3A) |
| Emulator window is black or very slow | Run `emulator.exe -accel-check` (section 3A). If acceleration isn't usable, turn on Windows Hypervisor Platform and reboot |
| `flutter emulators` says "Unable to find any emulator sources" | The virtual phone hasn't been created yet. Do the one-time setup in section 3A |
| Terminal shows `Skipped N frames` or `HWUI`/`EGL` warnings | Normal for a debug build on the emulator. You can ignore them |

---

## Project layout

```
lib/
  main.dart              App entry, routes, starts the watcher
  permissions.dart       Usage / notification / battery permission helpers
  tracking/              Usage events → sessions, sqflite storage, tracked app list
  reports/               Daily totals and top-app math
  nudge/                 Bedtime watcher (foreground task), nudge rules, notifications
  settings/              Bedtime window, limit, tracked apps, demo mode
  screens/               Onboarding, home, settings, breathing, activities, debug
test/                    Unit tests (mirrors lib/)
docs/device-checklist.md Manual on-device test plan
```
