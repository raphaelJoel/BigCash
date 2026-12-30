# BIGCASH — prototype et dossier de préparation

**Important : cette livraison est une maquette front-end. Elle ne traite aucun paiement réel et ne doit pas servir à collecter des fonds.** Les montants, soldes, dépôts, retraits, investissements, gains, roue, VIP et parrainage visibles dans la démo ne sont pas des opérations financières réelles.

## Contenu
- `index.html` : interface mobile et PWA de démonstration.
- `manifest.webmanifest`, `sw.js` : installation et cache des ressources statiques uniquement ; aucune opération financière hors ligne.
- `CAHIER-DES-CHARGES-COMPLET.md` : règles fonctionnelles consolidées.
- `ARCHITECTURE-BACKEND-A-IMPLEMENTER.md` : architecture et exigences de sécurité.
- `REAL-TRANSACTIONS-CHECKLIST.md` : conditions avant le premier paiement réel.
- `supabase-schema-starter.sql` : structure de base de données de départ, à compléter/auditer.
- `NOTICE-PREUVES-PAIEMENTS.md` : politique de preuve et publication.
- Images : logo et visuels de bannière.

## Tester
Ouvrir `index.html` pour visualiser la maquette. Pour tester l'installation PWA, héberger sur HTTPS. Les données locales de la démo ne sont pas partagées entre appareils.

## Transactions réelles : état
Aucun compte Orange Money/MTN MoMo n'est connecté. Aucun webhook n'est reçu. Aucune API, aucun serveur de paiement et aucune confirmation opérateur ne sont installés. Le code d'interface ne doit jamais être interprété comme preuve d'un paiement.

Le circuit retenu est la validation manuelle (méthode B) : dépôt crédité uniquement après contrôle indépendant de la réception dans le compte marchand ; retrait marqué payé uniquement après transfert réel confirmé et référence enregistrée. Les écritures doivent être atomiques, auditables et protégées contre les doublons.

## Stack envisagée
- Cloudflare Pages pour le front HTTPS/PWA.
- Supabase Auth + PostgreSQL + fonctions serveur, ou backend équivalent.
- Secrets uniquement dans l'environnement serveur, jamais dans le HTML/JavaScript public ou GitHub.

## Avant tout argent réel
Développer les fonctions serveur et permissions, obtenir un compte marchand adapté et l'accord écrit de l'opérateur pour l'usage envisagé, vérifier les obligations juridiques/réglementaires au Cameroun/CEMAC, démontrer la capacité financière, tester les procédures et faire auditer la sécurité. Les offres de rendement historiques restent désactivées jusqu'à validation juridique et économique ; aucun rendement n'est garanti.

Consulter `CAHIER-DES-CHARGES-COMPLET.md` et `REAL-TRANSACTIONS-CHECKLIST.md` avant toute mise en production.
