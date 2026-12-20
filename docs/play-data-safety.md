# Play Console — Data safety & checklist (Contrac)

À utiliser pour remplir les formulaires Play Console. Héberger d’abord [privacy.md](privacy.md) à une URL HTTPS publique stable.

## Formulaire Data safety (réponses suggérées)

| Question | Réponse suggérée |
|----------|------------------|
| L’app collecte-t-elle ou partage-t-elle des données ? | **Non** — aucune collecte, aucun partage avec le développeur. Les données restent sur l’appareil. |
| Données chiffrées en transit ? | N/A (rien n’est envoyé). |
| Données chiffrées au repos sur l’appareil ? | **Oui** — fichier journal chiffré AES-GCM, clé dans le Keystore Android / secure storage. |
| L’utilisateur peut-il demander la suppression ? | Oui — « Effacer le journal » dans l’app (supprime les données chiffrées). La désinstallation supprime aussi le stockage (`allowBackup=false`). |
| Types de données collectées par le développeur | **Aucun** (pas de compte, pas de backend, aucun envoi réseau de données). |
| Export facultatif | Partage par l’utilisateur d’un texte ou CSV en clair via la feuille de partage Android — pas une collecte par le développeur ; documenté dans la politique de confidentialité. |

## Déclaration apps santé

- Contrac est un **journal personnel**, pas un dispositif médical.
- L’app ne fournit **aucun diagnostic, traitement ou aide à la décision clinique** : pas de classification « vraie/fausse » contraction, pas d’alerte « il est temps d’y aller », pas de stade du travail, pas de score.
- Seuls des calculs arithmétiques sont affichés (nombre, durées, intervalles moyens).
- La description du store (en anglais, seule langue de la fiche) contient l’avertissement « not a medical device » (texte exact ci-dessous, déjà en place dans la fiche Play).

## Checklist listing

1. URL de la politique de confidentialité en ligne, liée dans Play Console.
2. Formulaire Data safety aligné avec ce document.
3. Déclaration apps santé remplie (journal, non médical).
4. Description du store (en anglais) avec l’avertissement médical, texte exact :

   > Contrac is a personal journal, not a medical device. It does not tell whether contractions are "real", does not predict labor, and does not replace medical advice. If in doubt, contact your maternity ward or midwife.
5. AAB release signé avec la clé d’upload ; Play App Signing activé.
