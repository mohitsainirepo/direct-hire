# In-App Auto-Updater Guide — DirectHire

Uses the exact same direct APK auto-updater workflow as **`sahib-stock`**:

## How It Works
- On startup (and via the update button in the top bar or **Profile → Check for App Updates**), DirectHire checks:
  1. Firestore `app_config/release` (if Firebase is connected — controllable directly from your future **React Admin Panel**!)
  2. `AppUpdateConfig.manifestUrl` (default: `https://raw.githubusercontent.com/mohitsainirepo/direct-hire/releases/version.json`, overridable via `--dart-define=DIRECTHIRE_UPDATE_URL=...`).
- If a newer version (`versionCode` or semver `versionName`) is found, users see an **Update Available** dialog with release notes and a live download progress bar (with MB counters).
- The APK downloads inside the app (`cacheDir/updates/direct-hire-update.apk`) and launches Android's **1-tap Update** installer via `FileProvider`.
- On Android 8+, the dialog automatically guides users to allow **"Install unknown apps"** for DirectHire the first time.

## 1. Set Up Your Permanent Release Keystore (Do Once)
Generate one keystore and **back it up safely** — every future APK update must be signed with the exact same key to update in place:
```bash
keytool -genkey -v -keystore ~/directhire-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias directhire_release
```
Copy `android/key.properties.example` to `android/key.properties` and fill in your passwords and keystore path.

## 2. Publish a New Update

### Option A — GitHub `releases` Branch (Instant Push, matches `sahib-stock`)
1. Bump `version` in `pubspec.yaml` (e.g., `1.0.0+1` → `1.1.0+2`).
2. Build the release APK:
   ```bash
   flutter build apk --release
   ```
3. Push `direct-hire-latest.apk` and `version.json` to an orphan `releases` branch:
   ```json
   {
     "versionCode": 2,
     "versionName": "1.1.0",
     "apkUrl": "https://raw.githubusercontent.com/mohitsainirepo/direct-hire/releases/direct-hire-latest.apk",
     "changelog": "Improved job search filters and direct messaging.",
     "forceUpdate": false
   }
   ```
   (Keeping an orphan `releases` branch keeps `main` lightweight while serving public HTTPS downloads without embedding any token in the APK.)

### Option B — Custom HTTPS Host / Firebase / GitHub Releases API
Build with:
```bash
flutter build apk --release --dart-define=DIRECTHIRE_UPDATE_URL=https://api.github.com/repos/mohitsainirepo/direct-hire/releases/latest
```
Add `[FORCE]` in the GitHub release body to require the update before using the app.
