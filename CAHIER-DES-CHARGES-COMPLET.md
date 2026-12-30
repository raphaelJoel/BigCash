# BIGCASH — cahier des charges consolidé

> Version de préparation technique. Le site fourni reste une maquette front-end. Aucun paiement réel, dépôt, retrait, investissement, gain, bonus ou parrainage n'est exécuté par cette version.

## 1. Objectif et plateformes
- Application web mobile-first et PWA installable depuis un navigateur Android/iPhone compatible.
- Un compte unique utilisable sur Android, iPhone et navigateur, synchronisé par une API et une base de données centrales.
- Interface française, identité visuelle violet/noir/or, mascotte BIGI, roue décorée et animations d'état.
- Hébergement envisagé : Cloudflare Pages pour le front ; Supabase ou backend équivalent pour Auth/PostgreSQL/fonctions serveur. Les offres gratuites sont adaptées aux essais, pas une garantie de capacité ou de conformité pour l'argent réel.

## 2. Rôles et accès
- Connexion unique ; le serveur reconnaît le rôle et dirige vers l'espace utilisateur, administrateur ou super administrateur.
- Utilisateur : profil, portefeuille, dépôts, retraits, investissements, échéances, gains réellement payés, roue, historique, notifications, assistance, parrainage, demande VIP et preuves publiques vérifiées.
- Administrateur : contrôle des dépôts, retraits, investissements arrivés à échéance, paiements, preuves, utilisateurs, annonces, offres, roue, VIP, coûts, trésorerie et rapprochements.
- Super administrateur principal : identifiant de rôle initial `Blaze`, créé une seule fois via une procédure sécurisée hors ligne ; création/révocation des administrateurs, permissions, paramètres globaux et audit.
- Toutes les autorisations sont vérifiées côté serveur à chaque action. Masquer un bouton dans l'interface ne protège rien.
- Mot de passe jamais écrit dans GitHub ni communiqué dans une conversation. Hachage géré par le fournisseur Auth, MFA fortement recommandé, sessions révocables.

## 3. Dépôts — validation manuelle (méthode B)
1. L'utilisateur choisit un montant ; le serveur crée un dépôt `pending` et affiche les instructions et le numéro marchand officiel configuré.
2. L'utilisateur effectue lui-même le transfert Mobile Money et soumet référence et justificatif.
3. Le justificatif est privé, visible uniquement aux personnes autorisées. Une capture seule ne prouve jamais la réception.
4. L'administrateur vérifie indépendamment le crédit dans le compte marchand / relevé opérateur, contrôle montant, référence, date et expéditeur, puis valide ou rejette.
5. Le serveur crédite le portefeuille une seule fois, dans une transaction atomique avec écriture du ledger et audit. Une référence déjà utilisée ne peut pas être créditée une seconde fois.
6. États recommandés : `pending`, `proof_submitted`, `under_review`, `confirmed`, `rejected`, `cancelled`.

## 4. Retraits — paiement manuel réellement exécuté
1. L'utilisateur demande un retrait sur le solde disponible ; le serveur vérifie solde, limites, identité et éventuels contrôles.
2. Le montant demandé est réservé / bloqué afin d'empêcher une double dépense ; il n'est pas présenté comme payé.
3. L'administrateur approuve ou rejette. S'il approuve, il effectue le transfert réel depuis le compte marchand vers le bénéficiaire.
4. L'administrateur ne marque `paid` qu'après confirmation réelle de l'opérateur et saisie de la référence de transfert. Une capture ou un clic ne suffit pas.
5. Le serveur enregistre le paiement et les écritures comptables de manière atomique, avec identifiant unique anti-doublon, opérateur, référence, auteur et horodatage.
6. États : `requested`, `reserved`, `approved`, `processing`, `paid`, `rejected`, `failed`, `cancelled`. En cas d'échec, le montant réservé est libéré selon une procédure auditée.
7. Les gros montants nécessitent une double validation par deux personnes distinctes ; seuil à décider avant production.

## 5. Investissements et échéances
- Le serveur enregistre le montant, l'offre/version des conditions, le début, l'échéance, le statut et les obligations correspondantes.
- Le compte à rebours affiché est informatif ; à l'échéance, le serveur génère une tâche/notification de règlement pour l'administration.
- L'arrivée à échéance ne crédite jamais automatiquement un gain fictif. L'administrateur vérifie les fonds réellement disponibles et les obligations.
- Le capital et tout rendement ne deviennent disponibles qu'après paiement réel confirmé, ou selon un mécanisme légal et financé validé par les professionnels compétents.
- L'utilisateur peut ensuite demander un retrait ou réinvestir le solde disponible. Un capital bloqué ou un gain non réglé ne peut pas être réinvesti.
- Ne jamais afficher un gain comme acquis avant règlement effectif. Ne jamais promettre de rendement garanti.

## 6. Offres historiques à ne pas activer sans validation
Les montants précédemment proposés sont conservés uniquement comme notes de conception : standard 2 000 F → 2 800 F / 14 jours ; 5 000 F → 7 000 F / 7 jours ; 10 000 F → 25 000 F / 5 jours ; 25 000 F → 60 000 F / 4 jours ; 35 000 F → 100 000 F / 3 jours ; VIP 50 000 F → 125 000 F / 3 jours ; 65 000 F → 170 000 F / 2 jours ; 100 000 F → 300 000 F / 24 h.

Ces rendements sont extraordinairement élevés et ne sont ni vérifiés, ni garantis, ni financés par cette maquette. Ils doivent rester désactivés tant qu'un modèle économique démontrable, les fonds nécessaires, les contrats et les autorisations réglementaires applicables au Cameroun/CEMAC n'ont pas été confirmés par des professionnels compétents. Le dépôt GitHub n'autorise pas la collecte publique de fonds.

## 7. Portefeuille et comptabilité
- Afficher séparément : solde disponible, capital investi/bloqué, gains réellement payés, dépôts confirmés, retraits en attente/réservés, retraits payés et remboursements.
- Ledger append-only : aucune modification/suppression silencieuse d'une écriture financière ; toute correction passe par une écriture inverse documentée.
- Tableau admin : entrées réellement reçues, sorties réellement payées, engagements à payer, trésorerie disponible, frais réels, remboursements, écarts et rapprochement par opérateur.
- Rapprochement Mobile Money quotidien ; alertes sur référence dupliquée, écart, paiement incomplet ou solde insuffisant.

## 8. Parrainage
- Un code personnel par utilisateur ; plusieurs filleuls possibles ; un seul parrain par filleul ; auto-parrainage interdit.
- Pour chaque filleul : bonus de 5 % après inscription validée et bonus additionnel de 10 % après sa première opération éligible confirmée.
- Les deux pourcentages sont calculés sur le premier investissement du parrain, base fixe même s'il investit davantage ensuite.
- Exemple : premier investissement du parrain = 10 000 F ; chaque filleul validé déclenche 500 F, puis 1 000 F après l'opération éligible confirmée.
- Chaque étape ne peut être attribuée qu'une fois par filleul. Les bonus ne sont crédités qu'après vérification et écriture au ledger. Plafond global à décider.

## 9. VIP
- Adhésion volontaire : l'utilisateur demande à devenir VIP, l'admin accepte ou refuse.
- L'onglet VIP est accessible seulement après approbation côté serveur.
- Toute décision est journalisée ; avantages et conditions doivent être publiés clairement.

## 10. Roue bonus et BIGI
- Roue décorée avec secteurs mélangés ; pointeur fixe à 12 h ; animation ralentie ; le résultat doit correspondre au secteur sous le pointeur.
- Secteurs de démonstration définis : 0, +10 %, -2 %, ↻, +50 %, -5 %, 0, +2 %, -50 %, +5 %, -10 %, 0.
- En production, le serveur décide du résultat, applique probabilités versionnées, limites, éligibilité et journal d'audit. Le navigateur ne choisit jamais le résultat.
- BIGI anime les événements : dépôt soumis/reçu (sans confondre soumission et réception), demande de retrait reçue (pas paiement), paiement confirmé, bonus positif, résultat nul/négatif et erreur. L'animation reflète toujours le vrai statut serveur.

## 11. Preuves de paiement publiques
- Les preuves sont privées par défaut. Publication seulement après vérification d'un transfert réel, consentement explicite et anonymisation des noms, numéros, références et données personnelles.
- Les utilisateurs non VIP peuvent voir les preuves publiées par l'administration.
- L'admin peut ajouter, vérifier, publier, retirer ou supprimer une publication selon politique de conservation ; l'original privé n'est jamais exposé publiquement.
- Une demande de retrait, un écran de confirmation ou une capture non vérifiée n'est jamais une preuve de paiement.

## 12. Synchronisation, sécurité et support
- Une base unique synchronise soldes, investissements, règlements, retraits, parrainages, notifications et historiques sur tous les appareils.
- Liste des appareils/sessions, date de dernière activité, possibilité de révoquer un appareil perdu ou inconnu.
- RLS restrictive, validation serveur, protection CSRF/XSS, limitation de débit, journalisation, sauvegardes chiffrées, restauration testée, minimisation des données et politique de conservation.
- Assistance utilisateur, fils de discussion, annonces officielles et notifications persistantes.
- Service worker limité aux ressources statiques ; aucune action financière hors ligne.

## 13. Déploiement par étapes
1. Publier le prototype sans argent réel.
2. Créer environnement de test Supabase, schéma de base et authentification ; aucun secret dans le dépôt public ou le navigateur.
3. Développer fonctions serveur, ledger, permissions, dépôt/retrait manuel et tests anti-doublons.
4. Obtenir les comptes marchands et accords écrits des opérateurs ; vérifier l'autorisation d'utiliser ces comptes pour l'activité envisagée.
5. Faire examiner le modèle et les obligations légales/réglementaires au Cameroun/CEMAC avant toute collecte ou promesse de rendement.
6. Audit sécurité, tests de rapprochement, pilote fermé sans rendement garanti, puis décision de mise en production.

## 14. Paramètres encore à décider
Seuil double validation ; limites de dépôt/retrait ; horaires définitifs de retrait (l'ancien horaire de démo 08 h–20 h n'est pas confirmé) ; politique de remboursement/litiges ; opération éligible au bonus 10 % ; plafond de parrainage ; probabilités/limites de roue ; avantages VIP ; durée de conservation ; politique de confidentialité ; modèle économique et avis réglementaire.
