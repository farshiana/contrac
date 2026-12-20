# Privacy Policy — Contrac

**Last updated:** 26 November 2026

Contrac ("the app") is a personal contraction journal for Android. It requires no account and operates no server that receives your journal.

## Data stored on your device

The app stores on your device only:

- The contractions you record (start time, duration, sensation)
- Your last selected sensation (to pre-select it next time)

This journal is stored **encrypted on the device** (AES-GCM, key in the Android Keystore). The app never sends it to any server. `allowBackup` is disabled, so the journal is not included in Android backups. Screenshots and the recent-apps thumbnail are blocked while the app is open.

## What the app does not do

The app does not:

- create an account or require a login
- send your journal or any data to the developer or any third party (no backend; the release build declares no INTERNET permission at all — it appears only in debug builds for Flutter hot reload)
- use advertising identifiers or show ads
- include analytics or crash-reporting SDKs

## Permissions

The app declares **no sensitive permissions**: no notifications, location, contacts, camera, microphone, or external storage. The screen stays on while timing a contraction via the wake-lock API, which requires no permission.

## Export

You can share a **text summary** or a **CSV file** via the Android share sheet, at your own initiative. These exports are **not encrypted**: anyone who receives them can read them. Share them only with people you trust (midwife, maternity ward).

## Deletion

"Erase journal" deletes the encrypted journal and the encryption key from the device. Uninstalling the app also removes its storage.

## Medical disclaimer

Contrac is **a personal journal, not a medical device**. It does not diagnose anything, does not tell whether a contraction is "real" or "false", does not predict the onset of labor, and does not replace medical advice. If in doubt, contact your maternity ward or midwife.

## Changes

If this policy changes, the "Last updated" date above will change.

## Contact

Questions about this policy or the app: [afa-dev@protonmail.com](mailto:afa-dev@protonmail.com).
