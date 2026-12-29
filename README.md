# DirectHire — Direct Employer & Job Seeker App (Flutter + Firebase)

A mobile app built with Flutter and Firebase that connects **employers / companies** directly with **job seekers** — with built-in **in-app APK auto-updates** (matching `sahib-stock`) and a **Firestore schema ready for a React Admin Panel**.

## Features
- **Job Seekers:** Browse/search jobs, filter by category and work mode (`On-site`, `Hybrid`, `Remote`), bookmark jobs, apply directly with resume URL & note, track application statuses, and message employers directly.
- **Employers / Companies:** Post jobs, pause/reopen/close/delete listings, review candidate profiles, update hiring pipeline statuses (`Reviewing`, `Shortlisted`, `Interview`, `Hired`, `Rejected`) with candidate notes, and chat directly.
- **Direct In-App Auto-Updater:** Silent startup check + manual check button, release notes, forced-update support, live download progress bar, Android 8+ unknown-apps permission prompt, and 1-tap `FileProvider` APK install.
- **React Admin Panel Ready:** Shared Firestore roles (`admin`, `staff`, `employer`, `job_seeker`), moderation fields (`verified`, `featured`, `status`), `app_config/release` remote controls, and append-only `audit_logs`.
- **Seamless Demo Mode:** Works immediately out of the box before Firebase is connected, with an instant role switcher (`Job Seeker` ↔ `Employer`).

## Getting Started
```bash
flutter pub get
flutter run
```

See:
- `firebase/FIREBASE_SETUP.md` — Connect Firebase Auth/Firestore & future React Admin Panel schema.
- `UPDATES_GUIDE.md` — Set up release signing and publish automatic in-app APK updates.
