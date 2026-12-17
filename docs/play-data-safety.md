# Play Console — Data safety & checklist (Contrac)

À utiliser pour remplir les formulaires Play Console. Héberger d’abord [privacy-policy.md](privacy-policy.md) à une URL HTTPS publique stable.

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
- La description du store contient l’avertissement « pas un avis médical » (texte exact ci-dessous, à recopier dans la fiche Play).

## Checklist listing

1. URL de la politique de confidentialité en ligne, liée dans Play Console.
2. Formulaire Data safety aligné avec ce document.
3. Déclaration apps santé remplie (journal, non médical).
4. Description du store avec l’avertissement médical, texte exact :

   > Journal uniquement. L’application ne dit pas si ce sont de « vraies » contractions, ne prédit rien et ne remplace pas un avis médical. En cas de doute, contactez votre maternité ou votre sage-femme.
6. AAB release signé avec la clé d’upload ; Play App Signing activé.
