# AquaBot
Depuis la racine, suivre [l’installation](../docs/INSTALLATION_WINDOWS.md). Le lancement par start_backend.ps1 lit HOST et PORT dans backend/.env. GET /health indique la disponibilité du serveur et la présence de la clé, sans tester le compte Groq. POST /api/chat accepte message, context et history. Voir /docs sur le serveur pour le schéma interactif.

La limite locale est de 15 tentatives par minute et par IP. Le SDK attend 12 secondes par tentative et peut réessayer une fois. Les codes 422, 429, 502, 503 et 504 indiquent respectivement une entrée invalide, un quota dépassé, un problème fournisseur, une clé absente et un délai dépassé. Les tests remplacent le client Groq sans envoyer de données réelles.
