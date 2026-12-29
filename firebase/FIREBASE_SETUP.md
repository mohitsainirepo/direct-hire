# Firebase Setup & React Admin Panel Architecture — DirectHire

DirectHire is built so both this **Flutter mobile app** and your upcoming **React Admin Panel** share the exact same Firebase project, Auth, and Firestore collections.

## 1. Connect Firebase to Flutter
1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com).
2. Enable **Authentication → Email/Password**.
3. Enable **Cloud Firestore** and deploy `firebase/firestore.rules`.
4. Add an Android app with package name **`com.directhire.direct_hire`**.
5. Download `google-services.json` and place it at:
   `android/app/google-services.json`
6. Uncomment the Google Services plugin line in `android/app/build.gradle.kts`:
   ```kotlin
   id("com.google.gms.google-services")
   ```
   And add it to `android/settings.gradle.kts` under `plugins`:
   ```kotlin
   id("com.google.gms.google-services") version "4.4.2" apply false
   ```
7. Rebuild the app — `FirebaseBootstrap.tryInitialize()` automatically switches from **Demo Mode** to **Live Firebase Mode**.

## 2. Firestore Collections (Shared with React Admin Panel)
| Collection | Purpose | React Admin Control |
|---|---|---|
| `users/{uid}` | Job seekers, employers, staff, and owner admin | Suspend/activate users, verify employers (`verified: true`), assign `staff` role |
| `jobs/{jobId}` | All job postings | Approve/reject/close jobs, toggle `featured: true`, delete spam |
| `applications/{jobId}_{seekerId}` | Candidate applications & pipeline status | Full visibility & audit across all applications |
| `conversations/{jobId}_{seekerId}` | Direct employer ↔ seeker chat threads | Moderation read access for `admin` & `staff` |
| `conversations/.../messages/{msgId}` | Chat messages | Moderation read access |
| `app_config/release` | Remote flags & live APK auto-update override | Toggle `maintenanceMode`, push `forceUpdate`, update `apkUrl` / `versionCode` live |
| `audit_logs/{logId}` | Append-only action trail | Every admin/staff change logged permanently |

## 3. Creating the Owner Admin & Staff Accounts
For security, `firestore.rules` blocks self-signup from setting `role` to `admin` or `staff`.
1. Create your account normally (or via Firebase Auth Console).
2. In Firestore Console → `users/{your-uid}`, set `"role": "admin"`.
3. From your future React Admin Panel (or Firestore Console), create staff accounts with `"role": "staff"`.

## 4. Controlling In-App Updates From Your React Admin Panel
Create the document `app_config/release` with:
```json
{
  "maintenanceMode": false,
  "maintenanceMessage": "",
  "latestVersionName": "1.1.0",
  "latestVersionCode": 2,
  "apkUrl": "https://raw.githubusercontent.com/mohitsainirepo/direct-hire/releases/direct-hire-latest.apk",
  "changelog": "Added new filters and bug fixes.",
  "forceUpdate": false
}
```
DirectHire checks this Firestore document first (when Firebase is connected), and automatically falls back to `AppUpdateConfig.manifestUrl` (`version.json` on GitHub).
