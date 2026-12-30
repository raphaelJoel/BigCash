# BIGCASH — checklist des transactions réelles

## Ce que la version actuelle fait
- Affiche une maquette de l'interface.
- Simule localement certaines interactions dans le navigateur.
- Ne communique avec aucun compte Orange Money ou MTN MoMo.
- Ne reçoit aucun webhook opérateur et ne confirme aucun transfert réel.
- Ne synchronise pas réellement les portefeuilles entre utilisateurs/appareils.

## Conditions obligatoires avant le premier dépôt réel
- [ ] Statut juridique de l'activité et autorisations applicables vérifiés par un professionnel compétent au Cameroun/CEMAC.
- [ ] Compte marchand officiel au nom de l'entité autorisée, et confirmation écrite de l'opérateur que l'usage prévu est permis.
- [ ] Backend sécurisé et base de données en production.
- [ ] Authentification, rôles et permissions côté serveur.
- [ ] Dépôt : vérification indépendante du crédit reçu, référence unique, contrôle anti-doublon, validation et ledger atomiques.
- [ ] Retrait : réservation du solde, approbation, transfert exécuté, référence opérateur, confirmation puis statut payé.
- [ ] Procédure d'échec, remboursement, contestation et rapprochement quotidien.
- [ ] Tests avec comptes et montants de test, audit de sécurité et sauvegarde/restauration testée.

## Règle manuelle B — rappel opérationnel
Un administrateur ne doit jamais valider un dépôt sur la seule base d'une capture. Il consulte le compte/relevé marchand et confirme que les fonds sont réellement reçus. Un retrait n'est marqué payé qu'après le transfert réel confirmé. Une animation ou un bouton ne déplace pas l'argent.

## Confidentialité
Les clés API, mots de passe, secrets de service et identifiants Mobile Money ne doivent jamais être ajoutés au code front-end, à ce dépôt GitHub ou à un message. Les justificatifs originaux restent privés ; toute publication exige consentement et anonymisation.
