# BIGCASH — architecture backend à implémenter avant production

## Architecture cible
- Front/PWA : Cloudflare Pages (HTTPS), interface statique.
- Authentification + PostgreSQL : Supabase Auth + Postgres ou équivalent.
- Logique sensible : fonctions serveur / Edge Functions. Le navigateur ne décide jamais d'un solde, rôle, résultat de roue, bonus, échéance ou paiement.
- Paiements : compte marchand autorisé et processus contractuel avec l'opérateur. Phase initiale manuelle B ; API/webhooks signés seulement après contrat et tests.

## Règles transactionnelles essentielles
1. **Dépôt :** création d'une demande → instructions de paiement → référence/preuve privée → vérification indépendante du crédit reçu sur le compte marchand → validation serveur → ledger atomique et unique. Une capture seule ne suffit jamais.
2. **Retrait :** demande → vérification → réservation du solde → approbation → transfert réel par l'administrateur → confirmation opérateur + référence → statut payé et ledger atomique. Échec = libération contrôlée de la réservation.
3. **Investissement :** montant, version des conditions, début, échéance et obligation sont enregistrés. L'échéance déclenche une tâche admin, pas un gain automatique. Les fonds ne deviennent disponibles qu'après règlement réel confirmé et légalement autorisé.
4. **Ledger immuable :** pas de modification directe de solde ; écritures compensatoires pour corrections ; clés d'idempotence ; transaction SQL atomique.
5. **Rapprochement :** comparaison quotidienne des dépôts/retraits du registre avec les relevés opérateur, frais et écarts.
6. **Double validation :** deux administrateurs distincts au-dessus d'un seuil à définir.

## Rôles et identité
`user`, `admin`, `super_admin`. Connexion unique ; rôle issu de la base protégée et vérifié côté serveur pour chaque endpoint. `Blaze` est l'identifiant de rôle prévu pour le super administrateur initial, créé une seule fois par procédure sécurisée hors bande. Mot de passe créé directement dans le fournisseur Auth, jamais dans GitHub. MFA recommandé. Un admin ne peut pas se promouvoir super-admin.

## Modèle de données
Le fichier `supabase-schema-starter.sql` fournit une première structure pour profils, rôles, appareils, offres, portefeuilles, dépôts, retraits, investissements, ledger, parrainages, récompenses, VIP, preuves, notifications, audit et rapprochements. Ce SQL est un point de départ, pas un backend fonctionnel. Il faut ajouter fonctions serveur, politiques RLS précises, tests et revue de sécurité. RLS est activée sans politique permissive par défaut.

## Règles produit consolidées
- Parrainage multi-filleuls : +5 % après inscription validée, +10 % après première opération éligible confirmée ; les deux bases sont le premier investissement du parrain, figé. Une fois par étape et par filleul, un seul parrain, aucun auto-parrainage.
- VIP : demande volontaire, approbation admin auditée ; onglet accessible après approbation serveur.
- Roue : résultat calculé côté serveur avec probabilités versionnées et limites ; animation front-end seulement après résultat reçu.
- Preuves : privé par défaut ; publication après vérification réelle, consentement et anonymisation.
- Synchronisation : une base unique pour Android, iPhone et navigateur ; révocation des sessions/appareils.
- Tableau financier : fonds réellement reçus, paiements réellement exécutés, réserves, engagements, remboursements, frais et écarts séparés.

## Sécurité et conformité
- Aucun secret dans le dépôt, le navigateur ou le service worker.
- RLS restrictive ; aucun `allow all` ; vérification de propriété et de rôle côté serveur.
- Limitation de débit, validation des entrées, MFA admin, audit append-only, sauvegardes chiffrées et restauration testée.
- Les comptes marchands Mobile Money doivent être adaptés à l'entité et à l'usage ; obtenir confirmation écrite de l'opérateur.
- Faire examiner le modèle d'activité, la collecte de fonds et les rendements par des professionnels compétents au Cameroun/CEMAC avant toute sollicitation publique. Ne pas activer les rendements historiques sans modèle financé et validation réglementaire.

## Étapes
A. Maquette sans argent réel. B. Backend de test et tests automatisés. C. Contrats opérateurs, conformité et audit sécurité. D. Pilote fermé autorisé. E. Production seulement après validation de tous les prérequis.
