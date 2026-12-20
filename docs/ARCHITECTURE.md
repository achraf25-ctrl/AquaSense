# Architecture et circulation des données

~~~text
AquaSense → ChangeNotifierProvider → MainScreen → IndexedStack
                   ↑                     ↓
        GreenhouseProvider ← boutons et curseur
                   ↓ instantané lors de chaque envoi
             ChatService → FastAPI → AsyncGroq
                 ↑                       ↓
                 └──── réponse texte ────┘
~~~

Le modèle local vit au-dessus des cinq onglets. Le changement de thème reconstruit la présentation et conserve ce modèle. Les lectures sont ordonnées de la plus ancienne à la plus récente dans la mémoire circulaire de cinq éléments. L’affichage inverse cet ordre. Le journal commence vide et conserve les événements les plus récents en tête. Effacer le journal ne touche ni aux lectures ni aux réglages.

Les interactions avec le curseur utilisent une valeur temporaire. La validation change le seuil central une seule fois. Les deux opérations susceptibles de modifier l’alerte comparent l’état avant et après la modification.

AquaBot envoie au plus cinq lectures, dix événements et huit messages précédents. La salutation locale reste sur le téléphone. Le serveur recalcule le déficit et utilise le modèle défini dans son environnement. Le client extrait uniquement le texte de réponse. Aucun outil de commande n’est exposé au modèle.

Le serveur de démonstration est local, sans comptes ni base de données. La limitation par adresse IP est en mémoire par processus. Pour une exposition publique, prévoir authentification, HTTPS, limitation partagée et gestion des quotas.
