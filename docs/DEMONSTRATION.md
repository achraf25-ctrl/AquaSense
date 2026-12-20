# Démonstration sur téléphone ou émulateur · 6 min 30

**0:00–0:45 · Introduction.** Ouvrir À propos. « Notre mini-serre est un simulateur. Aucun capteur ni actionneur physique n’est connecté. Nous allons montrer ce qui déclenche une alerte et pourquoi le pilotage reste manuel. » Présenter les contributions réelles.

**0:45–1:30 · Accueil.** Lire M1, 24 °C, air 48 %, sol 42 %. Comparer au seuil de 35 %. Montrer le journal encore vide puis revenir à l’accueil. Expliquer comment SensorReading regroupe valeurs et heure.

**1:30–2:20 · Détection.** Appuyer une fois sur Simuler une mesure. « M2 contient 25 % d’humidité du sol. Il manque 10 points pour atteindre le seuil. » Montrer l’alerte. Simuler M3. À 50 %, l’alerte disparaît. Montrer les deux transitions dans le journal.

**2:20–3:25 · Réglage.** Passer par M4 puis M1 et revenir à M2. Montrer les cinq dernières lectures. Ouvrir Commande et choisir 20 %. « La mesure est toujours 25 %. Seule la comparaison a changé. » Glisser vers 25 % pour démontrer l’égalité puis rétablir 35 %. Expliquer onChangeEnd et la création d’un seul événement par validation.

**3:25–4:15 · Pompe.** Activer le Switch. Montrer le flux, l’événement et la valeur du sol inchangée sur Accueil. Revenir à Commande et couper la pompe. Expliquer comment ChangeNotifier actualise plusieurs vues.

**4:15–5:20 · Extension.** Depuis l’alerte, demander conseil à AquaBot. Avec une clé configurée, comparer le diagnostic aux 10 points calculés. Sinon, montrer le message de configuration ou de connexion. Vérifier que le bouton de navigation laisse l’utilisateur décider. Expliquer les données envoyées et la séparation de la clé côté serveur.

**5:20–6:00 · Journal.** Parcourir les événements récents, appuyer sur Vider puis Confirmer. Montrer « Aucun événement » et vérifier que M2 et le seuil sont conservés.

**6:00–6:30 · Conclusion.** Rappeler le test d’égalité et les limites du simulateur. Chaque membre doit pouvoir expliquer une classe, un widget, une interaction et un test, par exemple GreenhouseProvider, Slider, le changement de seuil et la disparition de l’alerte à 25 %.
