# Forging XP Calculator — Project Eternity

A blacksmithing XP calculator for the Roblox game **Project Eternity**, available as a
**Windows desktop app** and an **Android app**. It tells you how much material you need to reach a
level, how far the materials you already have will take you, and the fastest route through the
material unlocks.

<p align="center">
  <img src="docs/screenshots/desktop-needed.png" width="640" alt="Desktop — Materials Needed">
</p>
<p align="center">
  <img src="docs/screenshots/mobile-needed.png" width="210" alt="Mobile — Materials Needed">
  <img src="docs/screenshots/mobile-projection.png" width="210" alt="Mobile — Level Projection">
  <img src="docs/screenshots/mobile-settings.png" width="210" alt="Mobile — Settings">
</p>

## Download

Grab the latest build from the **[Releases](../../releases)** page. See what changed in each version (desktop and mobile) in the **[Changelog](CHANGELOG.md)**.

| Platform | File | Notes |
|---|---|---|
| Windows 10/11 | `ForgingXpCalculator.exe` | Single file. Uses the WebView2 runtime that ships with Windows. |
| Android 7.0+ | `ForgingXP.apk` | Sideload: open the file on your phone and allow *Install unknown apps*. |

Every push to `main` is also built automatically by GitHub Actions; the latest builds are under
**Actions → Build → Artifacts**.

### In-app updates

Both apps compare their own version with the latest release here
(`https://api.github.com/repos/Robloxplayz7777/ProjectEternityCalculator/releases/latest`).

- **Windows:** downloads `ForgingXpCalculator.exe` from the release next to the running app, swaps it in, and restarts. The old copy is cleaned up on the next launch. If the app sits in a read-only folder, it shows an error instead, and you can download it manually.
- **Android:** downloads `ForgingXP.apk` with the system download manager, then opens the Android installer. The first time, Android asks you to allow installs from Forging XP. **Android only accepts the update if the APK is signed with the same key as the installed app**, so set the two signing secrets below.

Users can click **Later** or **Skip this version**, or turn off *Check on launch* in Settings → Updates.
Release assets must keep the names `ForgingXpCalculator.exe` and `ForgingXP.apk`, and the version in
`desktop/Cargo.toml` and `mobile/android/AndroidManifest.xml` must match the release tag.

### Publishing a new release

Add a new section at the top of [`CHANGELOG.md`](CHANGELOG.md), for example
`## [1.2.0] — 2026-11-02`, with **Desktop** and **Mobile** notes, and push it to `main`. GitHub
Actions builds both apps and publishes **v1.2.0**, using that changelog section as the release notes.
You can also run **Actions → Release → Run workflow** or push a `v1.2.0` tag. For the APK to install over an existing copy, CI has
to sign it with the project key. Add two repository secrets under
**Settings → Secrets and variables → Actions**:

- `ANDROID_KEYSTORE_B64`: your `forgingxp.keystore`, base64-encoded
  (PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("forgingxp.keystore")) | Set-Clipboard`)
- `ANDROID_KEYSTORE_PASSWORD`: the keystore password

Releases **require** both secrets: without them, or with a key whose certificate doesn't match
[`mobile/android/signing-cert.sha256`](mobile/android/signing-cert.sha256), the Android build fails
instead of publishing an APK that can't update installed copies. The fingerprint file only holds the
public certificate hash, so it's safe to commit; the key itself never is.

## Features

- **Materials Needed**: pick a start level (plus current XP) and a target level and see exactly how
  many items and crafts you need, with overshoot, progress across levels 1–65, and the same goal in
  every other material.
- **Fastest route**: automatically uses the best material unlocked at each stage
  (Iron → Steel → Kobold → Crystalite → Obsidian → Verdite → Fathomite).
- **Forge quality**: pick Rough, Serviceable, Fine or Masterwork. Better forges give more XP per craft, and every result updates to match.
- **Level Projection**: enter what you have (one material or several) and see the level you'll
  reach, progress into it, each material's share of the XP, and what you need for the next level.
  Materials that aren't unlocked yet are only used once you reach their level.
- **XP Table**: the full curve. Click or tap a row to set your target, Shift-click or hold to set
  your start.
- **Theoretical mode**: a toggle in the top bar that lifts the Lv 65 cap so the formula keeps going (up to Lv 500). It's off every time the app starts.
- **Built-in updates**: on launch the app checks this repo's latest release. If there's a newer version, a card shows what's new. Click **Update & restart** on Windows, or **Download & install** on Android, to update in one go.
- **Crafting-accurate rounding**: crafts consume 4 items at a time, so every count is a whole
  number of crafts (a multiple of 4), and leftover items are flagged as spare.
- Synthesized sound effects, animations, dark/light themes, accent colours, brightness, and
  editable material values and unlock levels.
- **Desktop**: frameless window with edge resizing, true window transparency, always-on-top, and
  a window that always fits on screen.
- **Mobile**: swipe between tabs, a bottom navigation bar, haptics, hold-to-repeat steppers, and
  sliders that only move when you drag them sideways, so scrolling never changes a setting.

## How the math works

```
XP to go from level L to L+1  =  XP(L) = 136·L² + 1088·L + 3876
Max level 65  ·  14,674,944 total XP from level 1
```

**Where the formula comes from:** it was derived from in-game measurements. The max XP of every
blacksmithing level from 1 to 25 was recorded, and this formula was fitted to those values. It
reproduces every measured value exactly. Levels 26–65, and Theoretical mode beyond 65, are
extrapolated from the same formula. If the game ever disagrees, the in-game value is right.

| Level | XP to next | Total XP from Lv 1 |
|---|---:|---:|
| 1 → 2 | 5,100 | 5,100 |
| 5 → 6 | 12,716 | 43,180 |
| 10 → 11 | 28,356 | 150,960 |
| 15 → 16 | 50,796 | 357,340 |
| 20 → 21 | 80,036 | 696,320 |
| 25 → 26 | 116,076 | 1,201,900 |
| 34 → 35 | 198,084 | 2,640,304 |
| 40 → 41 | 264,996 | 4,058,240 |
| 45 → 46 | 328,236 | 5,570,220 |
| 49 → 50 | 383,724 | 7,020,524 |
| 54 → 55 | 459,204 | 9,162,864 |
| 59 → 60 | 541,484 | 11,703,004 |
| 64 → 65 | 630,564 | 14,674,944 |

The full table is in the app's **XP Table** tab.

XP per craft of 4 items, by forge quality:

| Material | Unlocks at | Rough | Serviceable | Fine | Masterwork |
|---|---:|---:|---:|---:|---:|
| Iron | Lv 1 | 276 | 317 | 386 | 483 |
| Steel | Lv 6 | 729 | 838 | 1,021 | 1,276 |
| Kobold | Lv 15 | 1,992 | 2,291 | 2,789 | 3,486 |
| Crystalite | Lv 25 | 3,806 | 4,377 | 5,328 | 6,661 |
| Obsidian | Lv 35 | 5,875 | 6,756 | 8,225 | 10,281 |
| Verdite | Lv 45 | 8,105 | 9,321 | 11,347 | 14,184 |
| Fathomite | Lv 55 | ? | ? | ? | ? |

Fathomite is the new ore from the sea; its XP isn't known yet. Enter it in **Settings** (or in the
Fathomite row) once you know it. If you only enter Rough, the other qualities fill in with the usual
multipliers (×1.15, ×1.40, ×1.75).

All values (XP per quality and unlock levels) can be edited in **Settings** if the game changes them.

## Building from source

### Desktop (Windows)

Requirements:
- [Rust](https://rustup.rs) (stable)
- Windows 10/11 with the Microsoft Edge **WebView2 runtime** (pre-installed on current Windows)
- To build on Windows natively: the MSVC toolchain (Visual Studio Build Tools, "Desktop development with C++")

```powershell
cd desktop
cargo build --release
# -> desktop\target\release\ForgingXpCalculator.exe
```

With the default MSVC toolchain the WebView2 loader is linked statically, so the `.exe` is all you
need.

**Cross-compiling from Linux** (how the release builds were made):

```bash
rustup target add x86_64-pc-windows-gnu
sudo apt install gcc-mingw-w64-x86-64      # linker + windres
cd desktop
cargo build --release --target x86_64-pc-windows-gnu
```

The GNU target links WebView2 dynamically, so ship `WebView2Loader.dll` next to the `.exe`. You'll
find it in your cargo registry under `webview2-com-sys-*/x64/WebView2Loader.dll`.

### Android

Requirements:
- JDK 17 or newer
- Android SDK with **platform `android-34`** and **build-tools `35.0.0`**
  (`sdkmanager "platforms;android-34" "build-tools;35.0.0"`)
- `ANDROID_HOME` pointing at the SDK
- `bash` and `zip` (on Windows, use Git Bash or WSL)

```bash
bash mobile/android/build.sh
# -> mobile/android/ForgingXP.apk
```

The script builds without Gradle (`aapt2 → javac → d8 → zipalign → apksigner`). To build an APK
that updates the published app, put the release key `forgingxp.keystore` in `mobile/android/` and
run `KEYSTORE_PASSWORD='…' bash mobile/android/build.sh`. The script checks the result against
`signing-cert.sha256`. Without the key it signs with a throwaway test key; that APK installs fresh
but can't update an existing install. **Never commit the keystore** (it's in `.gitignore`). You can override
the SDK packages with `BUILD_TOOLS=… PLATFORM=… bash mobile/android/build.sh`.

To preview the mobile UI without a phone, open `mobile/www/index.html` in Chrome with device
emulation (DevTools → toggle device toolbar).

## Project layout

```
desktop/
  src/main.rs        Rust shell (tao + wry/WebView2): frameless window, resizing, opacity, persistence
  ui/                HTML / CSS / JS user interface (embedded into the .exe at build time)
  assets/            icon + Windows version resource
mobile/
  www/               mobile HTML / CSS / JS user interface
  android/           Java WebView shell (storage, haptics, back button, system bars) + build script
docs/screenshots/
.github/workflows/   CI: builds the .exe and .apk on every push
```

## Where settings are stored

- **Windows**: `%APPDATA%\ForgingXpCalculator\` (`settings.json`, `window.json`)
- **Android**: private app storage (cleared if you uninstall the app)

## Disclaimer

Fan-made tool. Not affiliated with or endorsed by the developers of Project Eternity or by Roblox
Corporation. Game values may change; edit them in Settings.

## License

[MIT](LICENSE)
