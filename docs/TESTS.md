# Recette AquaSense

Le 20 décembre 2026 sous Windows 11, Flutter stable 3.47.9, Dart 3.13.7 et Python 3.11.9.

| Scénarios du cahier des charges | Vérification | Résultat |
|---|---|---|
| 1 à 5 | M1 initial, alerte M2, retour M3, seuils 20 et 25 à sol 25 | Réussi |
| 6 et 7 | Marche et arrêt, événements et identité de la mesure | Réussi |
| 8 et 12 | Changement d’onglet, confirmation, état vide, réglage conservé | Réussi |
| 9 à 11 et 13 | Cycle M1–M4, bornes, absence de mesure, cinq lectures | Réussi |
| 14 et 19 | JSON réel de M2 intercepté par MockClient, commande de pompe injectée dans une réponse et ignorée | Réussi |
| 15 | Échec HTTP puis utilisation de Commande | Réussi |
| 16 | Clé absente, état du serveur et HTTP 503 | Réussi |
| 17 | SDK Groq remplacé par un mock, déficit recalculé de 10 points | Réussi |
| 18 | Délai dépassé, quota Groq et limitation locale | Réussi |
| 20 | Pas de nouvelle alerte en restant sous le seuil | Réussi |

13 tests Flutter réussis, dont trois parcours à 320, 390 et 800 pixels logiques de largeur. Analyse sans anomalie. Quatre tests pytest réussis, dont la validation des entrées. Avertissement Starlette relatif au futur remplacement de httpx dans TestClient.

Le serveur local a répondu à GET /health avec status ok et configured false. Chrome a envoyé une question depuis M2 et reçu HTTP 503 avec possibilité de réessayer. Aucun appel payant ni test du compte Groq. Sept captures de Flutter Web à 412 × 915 dans [captures](captures). Les ressources compilées ont été lues depuis le disque par Playwright après une interruption du transfert HTTP local. Les requêtes vers FastAPI sont réelles.

~~~powershell
Set-Location D:\APPMOBILE
$env:TEMP = "$PWD\tmp"
$env:TMP = $env:TEMP
Set-Location backend
.\.venv\Scripts\python.exe -m pytest -q
Set-Location ..\frontend
flutter pub get --offline
dart format lib test
flutter analyze --no-pub
flutter test --no-pub -r expanded
flutter build web --debug --no-pub --no-web-resources-cdn --no-wasm-dry-run
~~~

La compilation Web de débogage a réussi. Aucun test sur téléphone physique. Visual Studio est absent pour la cible Windows. Le SDK Android indiqué par flutter doctor est incomplet sur C, notamment pour les outils en ligne de commande, le NDK et Build Tools 36.


Android · La commande flutter build apk --debug a échoué avec le SDK par défaut. La compilation directe Gradle :app:assembleDebug avec le SDK de D et le dépôt Maven local a réussi (55 tâches). Signature de débogage vérifiée avec apksigner. Voir INSTALLATION_WINDOWS.md.

Validation complémentaire après configuration de Groq et correction TLS sous Windows. Modèle disponible, quatre tests réussis et réponse réelle HTTP 200 sur /api/chat avec un déficit de 10 points pour M2.
