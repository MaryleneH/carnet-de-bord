# Proposition de décision — Déclarer la relation avant de rendre une part

**Statut** — À discuter avant la séance 4. Ce document est un exercice d'ADR. Il ne préjuge ni du numéro ni de l'acceptation d'une décision du laboratoire.

## Contexte

Dans [Q2](https://maryleneh.github.io/carnet-de-bord/cours/seance-03-cours.html#chapitre-12), le texte associe les paiements aux grandes entreprises privées résidentes de tous les secteurs à une part des paiements à l'industrie. Chaque valeur est citée avec le bon identifiant. Le champ du numérateur est erroné.

## Choix proposé

Pour une phrase qui lie explicitement deux montants à une part, faire proposer les trois identifiants avec leur rôle. Le code confronte la relation au registre de la même version. Il rend ensuite les valeurs et unités depuis ce registre. Une relation absente est signalée avec son motif. Le chargé d'études vérifie le sens, les liaisons et la pertinence pour la question.

La mention d'une part seule suit un autre contrat. Elle exige le libellé et la source de la part. Elle peut rester justifiée même quand le montant du numérateur est indisponible.

## Options examinées

- **Accentuer la consigne de rédaction.** Facile à mettre en œuvre. Un nouveau texte erroné peut conserver des identifiants tous valides.
- **Recalculer chaque quotient à partir des chiffres affichés.** Utile pour détecter certaines contradictions. Les arrondis peuvent écarter un résultat valide et la proximité numérique ne démontre aucune identité de champ.
- **Interdire la coexistence des deux faits.** Règle simple, qui rejetterait aussi deux constats indépendants correctement libellés.

## Essais et limites

Dans le [script de l'atelier](../../scripts/atelier_03bis.py), le témoin `F09 / F03 → F10` doit arriver à la lecture. Remplacer `F03` par `F01` doit provoquer un refus pour mauvaise base. `F11 / F09 → F15` doit être bloqué car le numérateur de `F15` manque dans la fiche. Une nouvelle version du registre doit entraîner une nouvelle lecture.

Le script vérifie des triplets saisis à la main. Il n'extrait aucune relation d'une phrase libre. Il ne garantit ni le calcul initial, ni la qualité d'une légende, ni l'identité de la personne qui donne son accord.

Le contrat ne couvre que les parts. Dans Q2, « Au sein de ce secteur » range déjà `F11` dans l'industrie : c'est une erreur de contexte sur un fait isolé, qu'aucun triplet ne décrit. Le registre devra porter le champ de chaque fait, et le gabarit l'écrire. L'évolution citée avec `F12` demandera aussi sa propre opération.

## Conséquences et réexamen

Il faut construire et réviser la table de relations avec les définitions statistiques, puis lier chaque décision à une version. Si la décision est retenue, la table rejoint le registre de faits prévu à la séance 4. Les mutations de la base relèvent des tests par mutation de la séance 6. Avant de généraliser, examiner sur de nouveaux exemples les faux refus et les erreurs qui passent jusqu'à l'épreuve. Si le modèle peut réintroduire une relation libre après contrôle, revoir le rendu.

[Retour à la carte d'architecture](ARCHITECTURE.md)
