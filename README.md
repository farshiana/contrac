# Contrac

Contrac is a simple contraction journal for Android:

* One tap when a contraction starts, one tap when it ends
* Last-hour summary
* Full history grouped by day
* Export a summary

Privacy first: your journal is stored on your device and never leaves your phone. No account, no ads, no analytics, no cloud.

Contrac is a personal journal, not a medical device. It does not tell whether contractions are "real", does not predict labor, and does not replace medical advice. If in doubt, contact your maternity ward or midwife.

## Security

- Journal stored **AES-GCM encrypted** in the app's internal storage; key in the Android Keystore via `flutter_secure_storage` (`resetOnError: false`).
- **Atomic** writes (`.tmp` → `.bak` → live); if the Keystore key is lost, the app **fails closed** instead of creating a key that would orphan the encrypted journal.
- `android:allowBackup="false"`: no cloud backup of the journal.
- **No Android permission declared**, no network connection, no account, no analytics.
- Export in plaintext only on explicit user action, with a warning.
- "Erase journal" deletes both the encrypted file and the key.

See [docs/privacy.md](docs/privacy.md) and [docs/play-data-safety.md](docs/play-data-safety.md) for the Play Store listing.

## Development

```bash
flutter pub get
flutter test
flutter analyze
flutter run          # debug on a connected phone
flutter build apk    # release (signing configured in android/app/build.gradle.kts)
```
