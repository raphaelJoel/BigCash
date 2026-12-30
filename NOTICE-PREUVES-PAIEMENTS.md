# BIGCASH — Rubrique Preuves de paiements

## Fonctionnalités ajoutées à la maquette
- Une rubrique « Preuves » visible dans la navigation utilisateur.
- Affichage public uniquement des preuves dont le statut est publié.
- Formulaire administrateur : nom public anonymisé, montant, date, moyen de paiement, référence masquée, capture image et consentement du bénéficiaire.
- Workflow : ajout en attente → vérification manuelle → publication explicite.
- Possibilité de retirer une publication ou de supprimer une entrée.
- Les preuves non publiées ne sont pas affichées dans l'espace utilisateur.

## Limites importantes de cette version
Cette livraison est une maquette front-end. Les données sont stockées dans le `localStorage` du navigateur : elles ne sont pas partagées entre appareils ou utilisateurs et peuvent être perdues si les données du navigateur sont effacées. L'espace administrateur de cette maquette n'est pas sécurisé et ne doit pas être utilisé pour gérer de vrais paiements.

Pour la production, il faudra un serveur et une base de données, une authentification avec rôles vérifiés côté serveur, un stockage privé des justificatifs, un contrôle réel des transactions et une publication côté serveur après vérification et consentement. Ne publiez jamais une capture contenant un numéro complet, un nom complet ou une référence permettant d'identifier le bénéficiaire.

**Aucune preuve fictive n'est préchargée et aucun paiement réel n'est effectué par cette maquette.**

## Bandeau défilant de l'accueil
- Un bandeau d'actualités défile automatiquement de droite à gauche sous les bannières de l'accueil.
- Depuis le Centre d'administration, l'administrateur peut créer une annonce, la publier, la retirer ou la supprimer.
- Les messages restent en attente tant qu'ils ne sont pas publiés.
- Pour un témoignage de paiement, l'interface exige une confirmation de vérification du transfert réel et du consentement du bénéficiaire ; le nom doit rester anonymisé.
- Le défilement se met en pause au survol.
- Cette fonctionnalité de maquette utilise le stockage local du navigateur : les messages ne sont pas synchronisés entre appareils. Une version réelle nécessitera une API et une base de données avec contrôle d'accès serveur.
