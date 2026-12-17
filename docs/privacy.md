# Politique de confidentialité — Contrac

**Dernière mise à jour :** 26 novembre 2026

Contrac (« l’application ») est un journal personnel de contractions pour Android. Elle ne demande aucun compte et n’opère aucun serveur qui recevrait votre journal.

## Données stockées sur votre téléphone

Si vous utilisez l’application, elle peut stocker sur votre appareil :

- Les contractions que vous enregistrez (heure de début, durée, sensation)
- La dernière sensation choisie (pour la pré-sélectionner)

Ce journal est stocké **chiffré sur l’appareil** (AES-GCM, clé conservée dans le Keystore Android). L’application ne l’envoie à aucun serveur. `allowBackup` est désactivé : le journal n’est pas inclus dans les sauvegardes Android.

## Ce que l’application ne collecte pas

L’application ne :

- ne crée aucun compte et ne demande aucune connexion
- n’envoie jamais votre journal sur le réseau : aucun backend, aucun envoi de données (la permission INTERNET présentes dans le manifeste est injectée par le moteur Flutter et n’est utilisée pour aucune transmission)
- n’utilise aucun identifiant publicitaire
- n’intègre aucun SDK d’analytics ou de crash-reporting

## Permissions

L’application ne déclare **aucune permission sensible** : pas de notifications, pas de localisation, pas de contacts, pas de caméra, pas de micro, pas d’accès au stockage externe. L’écran reste allumé pendant l’enregistrement d’une contraction via l’API de wake lock, qui ne demande pas de permission.

## Export

Vous pouvez partager un **résumé texte** ou un **fichier CSV** via la feuille de partage Android. Ces exports **ne sont pas chiffrés** : toute personne ou application qui les reçoit peut les lire. Ne les partagez qu’avec des personnes de confiance (sage-femme, maternité).

## Effacement

« Effacer le journal » supprime le journal chiffré et la clé de chiffrement de l’appareil. La désinstallation de l’application supprime également le stockage de l’app.

## Avertissement médical

Contrac est **un simple journal, pas un dispositif médical**. L’application ne diagnostique rien, ne dit pas si une contraction est « vraie » ou « fausse », ne prédit pas le début du travail et ne remplace pas un avis médical. En cas de doute, contactez votre maternité ou votre sage-femme.

## Contact

Questions sur cette politique ou sur l’application : [farshianadev@gmail.com](mailto:farshianadev@gmail.com).
