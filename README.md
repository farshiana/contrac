# Contrac

Journal de contractions pour Android, dans le même esprit que Peak : tout reste sur le téléphone, chiffré, sans compte.

## Fonctionnalités

- **Un geste en deux temps** : « Démarrer une contraction » puis « Arrêter » (l’écran reste allumé pendant l’enregistrement, chrono affiché).
- **Sensation en un tap** : Serrage / Douloureuse / Très forte — le dernier choix reste présélectionné.
- **Résumé arithmétique** : dernière heure (nombre, durée moyenne, intervalle moyen début à début), nombre en 10 minutes, 3 derniers intervalles un par un.
- **Journal groupé par jour** : liste des contractions avec durée et intervalle depuis la précédente ; modification et suppression (les intervalles sont recalculés) ; ajout de contractions **rétroactives** (date, heure, durée).
- **Export par la feuille de partage Android** : résumé texte (dernière heure, 10 minutes, 3 derniers intervalles), ou CSV (début, fin, durée, intervalle, sensation).

## Ce que l’app n’est pas

Pas un dispositif médical : pas de diagnostic, pas de classification « vraie/fausse » contraction, pas d’alerte « il est temps d’y aller », pas de stade du travail. Calculs arithmétiques uniquement. L’avertissement « pas un avis médical » doit figurer dans la description du store (voir `docs/play-data-safety.md`) ; en cas de doute, contactez votre maternité ou votre sage-femme.

## Sécurités (identiques à Peak)

- Journal stocké **chiffré AES-GCM** dans le stockage interne de l’app ; clé dans le Keystore Android via `flutter_secure_storage` (`resetOnError: false`).
- Écriture **atomique** (`.tmp` → `.bak` → live) ; si la clé du Keystore est perdue, l’app **échoue en fermé** plutôt que de créer une clé qui orphelinerait le journal chiffré.
- `android:allowBackup="false"` : pas de sauvegarde cloud du journal.
- **Aucune permission Android déclarée**, aucune connexion réseau, pas de compte, pas d’analytics.
- Export en clair uniquement sur action de l’utilisateur, avec avertissement.
- « Effacer le journal » supprime le fichier chiffré et la clé.

Voir [docs/privacy-policy.md](docs/privacy-policy.md) et [docs/play-data-safety.md](docs/play-data-safety.md) pour la publication sur le Play Store.

## Développement

```bash
flutter pub get
flutter test
flutter analyze
flutter run          # debug sur un téléphone branché
flutter build apk    # release (signing à configurer dans android/app/build.gradle.kts)
```
