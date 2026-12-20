# AquaSense · ENIAD Berkane
Robotique et Objets Connectés · Développement mobile multiplateforme · Pr. Mohamed Boudchiche

Cette mini-serre pédagogique permet d’observer trois grandeurs et de comprendre une alerte d’irrigation. Mesures et commandes simulées ; aucun capteur ni actionneur connecté.

## Démarrage sous PowerShell
Avec Flutter stable et Python 3.11+, depuis la racine du projet

~~~powershell
Set-Location frontend
flutter pub get
Set-Location ..
.\start_frontend.ps1
~~~

Pour une démonstration hors ligne sur Android, utiliser le fichier APK de débogage ou lancer `.\start_frontend.ps1 -Device emulator-5554` avec l’identifiant fourni par `flutter devices`. Les dépendances doivent être installées au préalable.

## Parcours
Accueil affiche l’état et les cinq dernières lectures. Commande règle le seuil et la pompe. Historique consigne les actions et transitions. À propos présente l’équipe et le thème. Assistant IA transmet le contexte à Groq sur demande. Les quatre autres écrans fonctionnent sans serveur. Les données restent en mémoire jusqu’à la fermeture.

| Mesure | °C | Air | Sol |
|---|---:|---:|---:|
| M1 | 24,0 | 48 % | 42 % |
| M2 | 28,0 | 39 % | 25 % |
| M3 | 22,0 | 55 % | 50 % |
| M4 | 30,0 | 35 % | 20 % |

Après M4, le bouton revient à M1. Le seuil initial vaut 35 %. L’égalité est normale. La pompe démarre à l’arrêt et ne modifie aucune valeur.

## Assistance facultative
Flutter, Dart, Material 3, Provider, intl et HTTP côté client. FastAPI, Pydantic, Uvicorn et SDK Groq côté Python. Suivre [l’installation Windows](docs/INSTALLATION_WINDOWS.md), renseigner GROQ_API_KEY uniquement dans backend/.env puis lancer `.\start_backend.ps1` dans un second terminal.

## Répartition à compléter
| Membre | Contribution effective |
|---|---|
| 1 · … | … |
| 2 · … | … |
| 3 · … | … |
| 4 · … | … |

[Architecture](docs/ARCHITECTURE.md) · [Code](docs/EXPLICATION_CODE.md) · [Démonstration](docs/DEMONSTRATION.md) · [Tests](docs/TESTS.md) · [Captures](docs/captures)
