---
title: "Séance 4 — Le registre de faits"
subtitle: "Cours détaillé du laboratoire · assistant d'étude statistique sourcée"
date: 2026-12-19
toc: true
toc-depth: 2
---

18 et 19 décembre 2026 · deux soirées, cinq heures de travail · sans modèle ni clé d'API · serveur de calcul du SSP Cloud

> **En bref.** Ce chapitre reprend la séance 4 du laboratoire, menée en deux soirées : les blocs 0 à 6 le 18 décembre, les blocs 7 à 10 le 19. La séance remplace la fiche de faits tapée à la main au jour 3 par un registre de faits écrit par du code. Chaque nombre publiable y a sa fiche : sa valeur, sa règle d'affichage, son champ, sa relation s'il s'agit d'un taux, sa provenance et son état de relecture. R écrit le registre. Python le relit sans lui faire confiance, écrit les nombres et contrôle les textes. Aucun modèle n'est appelé de toute la séance. La première soirée a montré trois choses. La publication elle-même se contredit sur deux évolutions, que j'ai déclarées sans les corriger. La phrase fausse du premier jet de Q2 est réfutée par le calcul, arrondis compris. Et le rejeu de ce premier jet montre la limite exacte du code : il refuse deux des trois erreurs relevées au jour 3, et rend la troisième visible sans pouvoir la juger. La seconde soirée a éprouvé le registre dans le temps, puis l'a branché sur le graphe. Une révision du lendemain fait passer les rendus « à relire », un octet changé dans une donnée les fait passer « à corriger », et deux faits intervertis passent tous les contrôles. Les vingt-neuf cas de test passent. Enfin, le graphe du jour 3 n'écrit plus aucune valeur : le modèle cite des identifiants, le contrôleur du registre lui renvoie un mauvais dénominateur, et l'humain valide le texte rendu par le code.

## Comment lire ce cours

### Organisation d'un chapitre

Chaque chapitre correspond à un bloc de la séance. Tous suivent le plan des chapitres précédents :

- **Ce que nous avons fait** : l'étape, concrètement, avec la commande ou le fichier concerné.
- **Pourquoi cette étape** : le problème qu'elle résout, et d'où vient la pratique.
- **Comment ça marche** : le mécanisme, au niveau technique nécessaire pour le comprendre vraiment.
- **Ce que nous avons observé** : nos résultats, et ce qu'ils permettent ou non de conclure.
- **La question posée pendant la séance**, quand il y en a eu une, reformulée avec sa réponse.
- **Ce qui m'a posé problème, et ce que j'ai compris**, quand une réponse de ma part était fausse ou incomplète.
- **Pièges et bonnes pratiques**, dont ceux dans lesquels je suis tombée.
- **Pour vérifier que vous avez compris** : deux questions. Le corrigé est à l'annexe E.
- **Références** : deux ou trois lectures, avec ce que chacune apporte. L'annexe F les rassemble.

### Les encadrés

> **À retenir.** Les idées essentielles du chapitre.

> **Attention.** Un piège qui coûte cher s'il n'est pas vu à temps.

> **Définition.** Un terme employé pour la première fois. Le glossaire de l'annexe D les reprend tous.

> **Formule.** Un calcul, avec ses notations.

> **Décision.** Un choix fait pendant la séance, avec ses raisons.

### Le niveau attendu

Le cours suppose lus les chapitres des séances 1 à 3 et l'[atelier 3 bis](/cours/seance-03bis-cours.md) : l'enveloppe d'appel, le journal et le rejeu, le préenregistrement, le graphe d'états, et le contrat `part()` qui vérifie qu'un taux est rapporté aux bons montants.

## Le fil rouge

Le projet vise un assistant qui conduit une question jusqu'à une étude statistique publiable et sourcée. Une règle commande toute l'architecture : **le modèle ne calcule aucun chiffre et n'en cite aucun de mémoire**.

La séance 3 a montré la limite d'une fiche de faits tapée à la main. Le premier jet de la question n° 2, que j'appelle Q2, n'avait aucun chiffre faux, et pourtant sa phrase était fausse. Elle présentait 90,6 % comme la part des paiements aux grandes entreprises privées, 15,8 Md€, dans les paiements à l'industrie, 17,7 Md€. L'atelier 3 bis en a tiré un petit contrat, `part()`, qui vérifie qu'un taux est rapporté aux bons montants.

La séance 4 généralise ce contrat. Chaque nombre publiable devient un fait, écrit par un script R et versionné avec lui. Un taux porte sa relation, part ou évolution, que le code vérifie compte tenu des arrondis. Le modèle n'écrira plus de chiffres : il citera des identifiants, `{{F03}}` ou `{{F10 = part(F09, F03)}}`, et le code écrira les valeurs.

La leçon de la séance prolonge celle de la séance 3 : **le code réfute, il ne prouve pas**. Un calcul peut montrer qu'une relation est impossible. Il ne peut pas montrer qu'une phrase dit vrai.

## Plan du cours

<!-- largeurs: 8,30,62 -->
| N° | Chapitre | La question à laquelle il répond |
| --- | --- | --- |
| 1 | Reprendre | Comment déplacer du code sans changer ce qu'il fait, et le prouver ? |
| 2 | La fiche d'un fait, avant de parier | Que faut-il savoir d'un nombre pour pouvoir le publier ? |
| 3 | Vérifier les transcriptions | Comment savoir qu'un fichier dit exactement ce que dit la publication ? |
| 4 | Enregistrer les faits en R | Que faire quand une publication se contredit ? |
| 5 | L'erreur de Q2, vue par le registre | Que peut conclure un calcul fait sur des valeurs arrondies ? |
| 6 | Lire le rendu et le contrôleur | Pourquoi revérifier en Python, et comment écrire un nombre ? |
| 7 | Relire, rendre, rejouer Q2 | Que voit le code dans une phrase fausse, et que ne voit-il pas ? |
| 8 | Le lendemain de la relecture | Que vaut une relecture quand le registre change ? |
| 9 | Les vingt-neuf cas de test | Comment un test sait-il ce qu'une sortie devrait être ? |
| 10 | Le graphe passe aux identifiants | Comment faire écrire un texte chiffré à un modèle qui ne voit aucun chiffre ? |
| 11 | Clore | Qu'est-ce qui doit survivre à la fusion, et que faut-il écrire avant de clore ? |
| — | Les décisions de la séance, et la suite | SQLite ou DuckDB, uv, le banc de couverture, la séance 5 |
| A à F | Annexes | Chiffres et paris ; incidents ; commits ; glossaire ; corrigé ; bibliographie |

## Chapitre 1 — Reprendre

### Ce que nous avons fait

Trois semaines avaient passé depuis la séance 3. Nous sommes repartis de `main`, étiqueté `jour-3`, sur une nouvelle branche `jour-4`. Nous avons vérifié que R répondait, en UTF-8, puis déposé le paquet du jour, `jour4.zip`. `git status` montrait huit fichiers modifiés et des fichiers nouveaux.

Le premier changement à entrer dans l'historique était un déménagement. Le détecteur de nombres quittait `redaction/ecodef.py` pour `registre/nombres.py`, et `ecodef.py` l'importait désormais. Pour prouver que ce déménagement ne changeait rien, nous avons rejoué les campagnes des jours 2 et 3 depuis le journal des appels, sans réseau et sans clé :

```bash
env -u LLM_CLE LLM_MODE=rejeu python3 -m banc --campagne 2026-11-22-gemma4-26b-moe > /dev/null
env -u LLM_CLE LLM_MODE=rejeu python3 -m banc --campagne 2026-11-24-gemma4-26b-moe-ecodef --cas ecodef > /dev/null
git diff --exit-code mesures/ && echo "jours 2 et 3 rejoués à l'identique, sans clé"
```

La phrase attendue s'est affichée. Le déménagement a été commité seul : trois fichiers.

### Pourquoi cette étape

- **Déménager du code, c'est le modifier sans changer ce qu'il fait.** Le détecteur de nombres sert au banc, au graphe, et désormais au registre. Il ne doit exister qu'en un seul exemplaire, sinon les copies finiront par diverger. Fowler (2018) appelle réusinage ce changement de structure à comportement constant, et le décompose en petites étapes sûres.
- **Le rejeu en est la preuve.** Feathers (2004) appelle tests de caractérisation les sorties enregistrées qui fixent le comportement d'un code avant qu'on le touche. Les rapports des jours 2 et 3 jouent ce rôle : identiques à l'octet près après le déménagement, ils prouvent qu'aucune vérification n'a changé.
- **Un commit par intention.** Le paquet apportait d'un coup ce qui entrerait dans l'historique par étapes : le déménagement, les données, le code R, le code Python, puis le graphe. Le registre notera, pour chaque fait, le commit qui l'a calculé. Ce commit doit donc contenir exactement ce qui a calculé, et rien d'autre.

### Comment ça marche

En mode `rejeu`, l'enveloppe `llm.py` ne contacte aucun serveur. Elle retrouve chaque réponse dans `journal/appels.jsonl` par la clé de l'appel, l'empreinte SHA-256 de l'adresse, du libellé et de la requête. Les variables qui entrent dans cette clé doivent donc avoir leurs valeurs d'origine. La clé d'API, elle, ne sert à rien : `env -u LLM_CLE` la retire de l'environnement, par habitude, car l'habitude coûte moins qu'une fuite. `git diff --exit-code mesures/` sort en erreur au moindre octet différent dans les rapports.

### Ce que nous avons observé

« jours 2 et 3 rejoués à l'identique, sans clé » : le déménagement est neutre pour toutes les vérifications des deux campagnes.

### Ce qui m'a posé problème, et ce que j'ai compris

J'ai d'abord lancé les commandes dans le mauvais dépôt : celui de ce carnet, qui a lui aussi une branche `main`. Le premier `git log` affichait un commit de veille au lieu de `19446e4`. La parade est simple : avant un bloc de commandes, vérifier où l'on est, avec `pwd` ou avec le commit attendu. J'ai aussi collé tel quel un exemple qui contenait `<le chemin affiché>`. Les chevrons signalent un texte à remplacer, pas un texte à taper.

### Pièges et bonnes pratiques

- **Tout commiter d'un coup.** Les données, les scripts R, le code Python et le graphe entrent dans l'historique chacun à son bloc.
- **`git commit -am`.** L'option `-a` embarque tous les fichiers suivis et modifiés. On nomme toujours les fichiers avec `git add`.
- **Oublier une des variables de la clé d'appel.** Le rejeu ne retrouve plus les réponses du journal.

> **À retenir.** Un réusinage change la structure, jamais le comportement, et le rejeu le prouve. Un commit par intention : c'est la condition d'une provenance lisible.

### Pour vérifier que vous avez compris

1. Pourquoi le rejeu prouve-t-il que le déménagement ne change rien, alors qu'aucun test n'a été écrit pour lui ?
2. Que perdrait-on à commiter tout le paquet en une seule fois ?

### Références

- Feathers, M. (2004). *Working Effectively with Legacy Code*. Prentice Hall. — **Ce qu'on y apprend :** les tests de caractérisation, qui fixent le comportement d'un code avant qu'on le touche.
- Fowler, M. (2018). *Refactoring: Improving the Design of Existing Code*, 2e édition. Addison-Wesley. — **Ce qu'on y apprend :** déplacer une fonction par petites étapes sûres, sans changer son comportement.

## Chapitre 2 — La fiche d'un fait, avant de parier

### Ce que nous avons fait

J'ai lu `docs/registre.md`, le schéma du fait, puis `faits/enregistrer.R`, sans rien lancer. J'ai fait deux calculs à la main, puis écrit sept paris dans mon journal. Ils sont entrés dans l'historique au bloc suivant, avec le code R, avant toute exécution.

Les deux calculs portaient sur des valeurs publiées au dixième. La figure 1 publie 25,1 Md€ pour 2024 et 22,9 Md€ pour 2023 : les vraies valeurs sont entre 25,05 et 25,15, et entre 22,85 et 22,95. L'évolution entre les deux années est donc comprise entre 25,05 / 22,95 − 1 = 9,15 % et 25,15 / 22,85 − 1 = 10,07 %. Sur les valeurs publiées, elle vaut 9,61 %. Ensuite, 15,8 Md€ rapportés à 17,7 Md€ ne dépassent jamais 15,85 / 17,65 = 89,80 %.

### Pourquoi cette étape

- **Un nombre sans provenance n'est qu'une affirmation.** Le W3C a normalisé en 2013 la description de la provenance, sous le nom de PROV-DM. Trois notions la composent : une entité, ce qui a été produit ; une activité, ce qui l'a produit ; un agent, qui en répond. Le registre les reprend : le fait est l'entité, l'exécution du script l'activité, et moi l'agent qui relit et décide de la diffusion.
- **Des identifiants plutôt que des valeurs.** Wiseman, Shieber et Rush (2017) ont mesuré ce que produisent les modèles qui rédigent à partir de tableaux de données : des textes fluides, dont une bonne part des faits, chiffres compris, ne figure pas dans les données. Avec un identifiant, la citation devient explicite : le texte dit « F05 », et l'on peut vérifier que F05 est le bon fait. Le chiffre, lui, est écrit par le code.
- **Une phrase peut être fausse avec des chiffres justes.** Thomson et Reiter (2020) ont classé les erreurs d'un texte généré à partir de données : nombre faux, nom faux, mot faux, erreur de contexte, affirmation invérifiable. Le premier jet de Q2 avait une erreur de mot, « constituent », et une erreur de contexte, « au sein de ce secteur ». Un contrôle des valeurs ne voit ni l'une ni l'autre. D'où les deux ajouts du jour : la relation, que le texte déclare et que le code vérifie, et la mention de champ, que le code écrit.
- **Parier avant de regarder.** Écrire sa prédiction avant le résultat, c'est le principe du préenregistrement (Chambers, 2013). C'est aussi la séquence prédire, observer, expliquer de White et Gunstone (1992) : une prédiction fausse, écrite à l'avance, apprend davantage qu'une bonne explication trouvée après coup.

### Comment ça marche

#### Les rubriques d'une fiche

<!-- largeurs: 22,78 -->
| Rubrique | Ce qu'elle contient |
| --- | --- |
| Identité | l'identifiant (F03), le libellé, le type : direct ou dérivé |
| Mesure et affichage | la valeur brute, jamais arrondie par R, et la règle d'écriture : décimales, signe, symbole, mention de champ |
| Relation | pour un taux seulement : `part` ou `evolution`, et ses deux opérandes |
| Définition | champ, période, publication, source jusqu'à la cellule, millésime |
| Provenance | le script, le commit, la date, la version de R, l'empreinte de chaque entrée |
| Diffusion | à vérifier, diffusable ou sous secret, et la valeur relue par une personne |

#### Direct, dérivé, et la relation

Un fait **direct** est recopié d'une source, avec la précision de cette source : 25,1 Md€, publié au dixième, vaut entre 25,05 et 25,15. Un fait **dérivé** est calculé par le code à partir d'autres faits du registre. Un **taux** porte toujours sa relation, qu'il soit recopié ou calculé : `F10 = part(F09, F03)` dit que F10 est la part de F09 dans F03. Quand un opérande manque au registre, il s'écrit `NULL` : `F15 = part(?, F09)`. La relation est alors déclarée, mais rien ne peut la vérifier.

> **Définition.** Le **champ** d'un fait dit sur quoi porte le nombre. Pour F11, ce sont les paiements aux grandes entreprises privées résidentes, tous secteurs d'activité. Quand ce champ risque d'être mal lu, le fait porte une **mention**, que le code écrit lui-même après la valeur, à la première citation : « 15,8 Md€ (tous secteurs confondus) ».

#### Ce que le registre garantit, et ce qu'il ne garantit pas

Il garantit la traçabilité, la fidélité de transcription, la cohérence d'affichage, les relations déclarées et la fraîcheur. Il ne garantit ni la justesse d'un calcul, ni le choix de la source, ni le sens de la phrase. Ces trois-là restent à la charge de qui relit.

### Ce que nous avons observé

Mes sept paris, tels qu'écrits avant toute exécution, sont dans l'annexe A, avec leur résultat. Mes deux calculs se sont révélés exacts : le code a trouvé les mêmes bornes.

### Ce qui m'a posé problème, et ce que j'ai compris

**Ce qu'est un pari.** J'ai d'abord cru que je ne comprenais rien aux paris. Un pari n'est pas un examen : c'est une prédiction écrite avant de voir le résultat, pour que le résultat puisse me surprendre. Deux sortes de paris se côtoient : ceux que je peux trancher par un calcul avant d'exécuter le code, comme les n° 2 et 4, et ceux qui portent sur ce que fera le code, comme les autres.

**Un pari doit pouvoir se trancher sans interprétation.** Mon pari n° 2 disait d'abord que le code « retrouverait » 9,4 %, alors que mon propre calcul donnait 9,61 %. Les deux ne s'accordaient que si « retrouver » voulait dire « 9,4 % tombe entre mes bornes ». La formulation finale répond séparément aux deux parties de la question : la valeur recalculée, et la place du chiffre publié par rapport aux bornes. Mon pari n° 4 concluait d'abord sur le mauvais nombre. C'est 90,6 % qui ne peut pas être la part, puisque celle-ci ne dépasse jamais 89,8 %.

**Deux paris avaient leur réponse sous mes yeux.** Les règles 5 et 9 de `docs/registre.md`, lu juste avant de parier, répondaient aux paris n° 4 et 5. Je l'ai noté sous chacun : un pari tranché par une lecture ne mesure pas une intuition. J'ai pourtant perdu le n° 5, faute d'avoir appliqué ce que je venais de lire.

### Pièges et bonnes pratiques

- **Confondre précision et décimales.** La précision dit ce que vaut la source ; les décimales disent comment écrire le nombre. Afficher plus de décimales que la source n'en donne invente une précision : le registre le refuse.
- **Croire que la relation vérifie le sens.** Elle vérifie un rapport entre trois faits. Si la phrase affirme autre chose, seule la relecture le voit.
- **Parier après avoir lu la réponse.** Si c'est inévitable, l'écrire à côté du pari.

> **À retenir.** Une fiche par nombre publiable. Le texte cite, le code écrit. Ce qui n'est pas au registre n'existe pas, et un taux dit de quoi il est fait.

### Pour vérifier que vous avez compris

1. Pourquoi F15 porte-t-il une relation avec un opérande `NULL`, plutôt que pas de relation du tout ?
2. Peut-on recalculer un taux publié au dixième à partir de deux montants publiés au dixième ? Que faut-il calculer pour le savoir ?

### Références

- Moreau, L., et Missier, P. (dir.) (2013). *PROV-DM: The PROV Data Model*. Recommandation du W3C. — **Ce qu'on y apprend :** décrire la provenance par des entités, des activités et des agents.
- Wiseman, S., Shieber, S. M., et Rush, A. M. (2017). *Challenges in Data-to-Document Generation*. Actes d'EMNLP 2017. — **Ce qu'on y apprend :** des textes générés à partir de tableaux, fluides, mais dont une bonne part des faits ne figure pas dans les données.
- Thomson, C., et Reiter, E. (2020). *A Gold Standard Methodology for Evaluating Accuracy in Data-To-Text Systems*. Actes d'INLG 2020. — **Ce qu'on y apprend :** une typologie des erreurs d'un texte généré, dont les erreurs de mot et de contexte, celles du premier jet de Q2.

## Chapitre 3 — Vérifier les transcriptions

### Ce que nous avons fait

Les trois figures de l'EcoDef n° 273 avaient été transcrites en fichiers CSV avant la séance, par une IA qui lisait les pages du PDF transformées en images. J'ai comparé chaque cellule au PDF : 63 pour la figure 1, 14 pour la figure 2, 28 pour la figure 3, dont une vide. Je n'ai rien eu à corriger. J'ai signé la vérification dans `donnees/LISEZMOI.md`, puis commité les données seules, avec le fichier `.gitattributes`.

### Pourquoi cette étape

- **Une transcription est une saisie, et toute saisie se trompe.** Barchard et Pace (2011) ont comparé, auprès de 195 étudiants, trois façons de vérifier une saisie : la double saisie, la relecture visuelle et l'absence de vérification. La relecture visuelle laisse passer beaucoup plus d'erreurs que la double saisie. Ma vérification était une relecture visuelle : un premier filet, pas une preuve. Deux autres devaient suivre, les contrôles de cohérence du bloc 3 et la double saisie du bloc 6.
- **Contrôler la cohérence d'un tableau est un métier ancien de la statistique publique.** Fellegi et Holt (1976) ont formalisé les règles de contrôle qu'un jeu de données doit respecter, et la façon de localiser les erreurs qui les violent. Une figure publiée en contient : des sommes, des évolutions qui découlent des niveaux, des parts qui font 100. Trois figures tirées des mêmes données en contiennent davantage : les sept secteurs de la figure 2 doivent redonner le total de la figure 1.
- **Le type d'erreur dépend de qui a transcrit.** Un logiciel de reconnaissance de caractères lit mal un caractère, un 8 pour un 3. Une IA qui lit une image peut aussi écrire une valeur plausible mais fausse, ou intervertir deux lignes, ou deux années. La figure 2, qui montre 2024 au-dessus de 2023, s'y prête.

### Comment ça marche

> **Formule.** Une valeur publiée au dixième s'écarte de sa vraie valeur de 0,05 au plus. La somme de k valeurs arrondies et un total arrondi peuvent donc s'écarter de (k + 1) × 0,05 au plus : 0,40 pour les sept secteurs de la figure 2. Les k parts d'une ligne de la figure 3 font exactement 100 avant l'arrondi : leur somme arrondie s'en écarte de k × 0,05 au plus, soit 0,20 pour quatre parts.

Le fichier `.gitattributes` déclare `donnees/** -text` : Git ne convertit jamais les fins de ligne de ces fichiers. Sans lui, une machine qui convertit les fins de ligne changerait l'empreinte d'un fichier sans qu'aucun chiffre ne change, et tous les faits qui en dépendent deviendraient périmés à tort.

### Ce que nous avons observé

Aucune erreur de transcription. Et une leçon sur le champ, en lisant la figure 3 : ses catégories couvrent toutes les entreprises résidentes, publiques comprises, alors que les lignes « dont ETI » et « dont grandes entreprises » de la figure 1 ne concernent que les entreprises privées. Les deux figures parlent de « grandes entreprises » ; elles ne parlent pas de la même population. C'est l'origine de l'erreur de Q2.

### Ce qui m'a posé problème, et ce que j'ai compris

En signant, j'ai collé le modèle de signature à la suite du début de la ligne existante. Le commit des données contenait donc deux fois « Vérification cellule par cellule contre le PDF : ». Ce commit n'avait pas encore été envoyé sur GitHub : je l'ai corrigé avec `git commit --amend`. On ne réécrit un commit que tant que personne d'autre ne l'a.

### Pièges et bonnes pratiques

- **Vérifier contre sa mémoire, ou contre la fiche du jour 3,** au lieu du PDF. On comparerait deux recopies, et une erreur commune aux deux passerait.
- **Corriger un CSV pour faire passer un contrôle.** Le fichier dit ce que dit la publication, même quand elle se contredit.
- **Remplir la cellule vide de la figure 3** avec la part déduite par différence, environ 0,3. Ce serait un calcul, pas une transcription.

> **À retenir.** Relire à l'œil est le filet le plus faible : on l'empile avec des contrôles de cohérence et une double saisie. Deux figures qui emploient le même mot peuvent ne pas parler de la même population.

### Pour vérifier que vous avez compris

1. Pourquoi la tolérance est-elle de 0,40 pour les sept secteurs de la figure 2, et non de 0,05 ?
2. Deux figures emploient l'expression « grandes entreprises ». Comment savoir si elles parlent de la même population ?

### Références

- Barchard, K. A., et Pace, L. A. (2011). *Preventing human error: The impact of data entry methods on data accuracy and statistical results*. Computers in Human Behavior, 27(5). — **Ce qu'on y apprend :** la double saisie laisse beaucoup moins d'erreurs que la relecture visuelle.
- Fellegi, I. P., et Holt, D. (1976). *A Systematic Approach to Automatic Edit and Imputation*. Journal of the American Statistical Association, 71(353). — **Ce qu'on y apprend :** les règles de contrôle d'un jeu de données, et la localisation des erreurs qui les violent.
- de Waal, T., Pannekoek, J., et Scholtus, S. (2011). *Handbook of Statistical Data Editing and Imputation*. Wiley. — **Ce qu'on y apprend :** l'état de l'art du contrôle des données dans les instituts statistiques.

## Chapitre 4 — Enregistrer les faits en R

### Ce que nous avons fait

Nous avons d'abord commité le code R et mes paris, avant toute exécution : dix fichiers. Puis le script de la question n° 1 s'est arrêté :

```text
Error: Figure 1, transcription : 2 écart(s) à examiner
  eti:fournisseurs_evolution : 2189 -> 2485 donne 13,5 %, la figure affiche 13,6
  ge:fournisseurs_evolution : 285 -> 294 donne 3,2 %, la figure affiche 2,4
```

J'ai relu ces deux lignes dans le PDF : la transcription est juste, et le texte de la page 2 reprend les mêmes chiffres. J'ai donc déclaré les deux écarts dans `faits/figure1.R` :

```r
ECARTS_FIGURE1 <- c(
  "eti:fournisseurs_evolution" = "Relu dans le PDF : 2 189, 2 485 et 13,6 y figurent bien.",
  "ge:fournisseurs_evolution" = "Relu dans le PDF : 285, 294 et 2,4 y figurent bien.")
```

Après le commit de cette déclaration, `q1.R` a écrit ses huit faits. `q2.R` a contrôlé les trois figures et écrit ses neuf faits, en empruntant F03 à la question n° 1. Les vingt et une vérifications du côté R ont passé, et le registre a été commité : dix-sept faits, tous « à vérifier ».

### Pourquoi cette étape

- **Le commit noté doit contenir ce qui a calculé.** Sandve et ses coauteurs (2013) donnent dix règles pour une recherche computationnelle reproductible. La première est de garder, pour chaque résultat, la trace de la façon dont il a été produit ; la quatrième, de versionner tous ses scripts. Le script refuse donc de tourner si l'une de ses entrées diffère du dernier commit : sinon, le commit noté dans le fait ne contiendrait pas ce qui l'a vraiment calculé. C'est aussi pourquoi les paris sont commités avant l'exécution : le commit les date.
- **Une empreinte plutôt qu'une date.** La date d'un fichier change quand on change de branche, et ne change pas si l'on recopie un ancien fichier par-dessus le nouveau. L'empreinte SHA-256 ne dépend que du contenu. Les outils de compilation décident de la même façon s'il faut refaire un calcul (Mokhov, Mitchell et Peyton Jones, 2018). Comme `q2.R` emprunte F03 à `q1.R`, `q1.R` devient une entrée de `q2.R` : si `q1.R` change, les faits de Q2 deviennent périmés eux aussi. C'est un graphe de dépendances.
- **Un contrôle ne dit pas qui a tort.** Il dit où regarder. Déclarer un écart, c'est écrire qu'on l'a vu, vérifié dans la source, et laissé tel quel.

### Comment ça marche

#### Déclarer un écart

La déclaration associe à chaque écart sa justification. Le script accepte alors ces écarts-là et continue. Il s'arrêtera encore sur tout écart nouveau, et sur toute déclaration dont l'écart aurait disparu, par exemple si la publication était corrigée.

#### Pourquoi ces deux écarts ne sont pas des arrondis

Les effectifs de fournisseurs sont des nombres entiers, exacts. L'évolution recalculée à partir d'eux est donc certaine : 2 485 / 2 189 − 1 = 13,52 %, qui s'écrit 13,5 et non 13,6 ; 294 / 285 − 1 = 3,16 %, qui s'écrit 3,2 et non 2,4. Ce sont des contradictions de la publication elle-même. Les évolutions de montants, elles, sont restées dans leurs intervalles : sur des montants arrondis, un écart au dixième n'aurait rien prouvé.

### Ce que nous avons observé

- **Pari n° 1 perdu** : j'attendais que tout passe du premier coup.
- **Les figures 2 et 3 passent, sans écart.** En 2024, les sept secteurs font 25,1 Md€, exactement le total de la figure 1. En 2023, ils font 22,8 Md€ pour 22,9 publiés, sous la tolérance de 0,40. Six lignes de la figure 3 font 100,0 ; celle de l'industrie fait 99,7, les 0,3 restants revenant aux microentreprises, que la figure n'affiche pas.
- **Dix-sept faits au registre,** et vingt et une vérifications R passées.

**Une piste pour les deux écarts, pas une preuve.** La figure 1 précise que les données de 2023 sont révisées. Or 13,6 % correspond à 2 187 ou 2 188 ETI en 2023, et 2,4 % à 287 grandes entreprises, contre 2 189 et 285 dans la figure. Les évolutions auraient pu être calculées sur les effectifs de 2023 d'avant la révision. Pour le vérifier, il faudrait comparer avec les effectifs de 2023 publiés dans l'édition précédente.

### La question posée pendant la séance

**« C'est donc le PDF qui a tort ? »** En partie seulement. La transcription est juste : c'est la publication qui se contredit. Mais on ne sait pas lequel de ses chiffres est faux, l'effectif de 2023 ou l'évolution. Si la piste de la révision se confirme, ce sont les évolutions qui ont été calculées sur une autre version des données. D'où la déclaration plutôt que la correction : le registre garde ce que la publication affiche, et la déclaration dit que la contradiction a été vue.

### Pièges et bonnes pratiques

- **Corriger la transcription ou élargir une tolérance pour faire passer un contrôle.** C'est casser le thermomètre. Seule une relecture de la source autorise une déclaration.
- **Lancer `q2.R` avant `q1.R`.** Il s'arrête : F03 est absent du registre.
- **Modifier un script puis le relancer sans commiter.** Il refuse, et c'est voulu.

> **À retenir.** Le commit noté contient exactement ce qui a calculé. L'empreinte dit si une entrée a changé, la date ne le dit pas. Un écart vérifié se déclare, il ne se corrige pas.

### Pour vérifier que vous avez compris

1. Pourquoi le script refuse-t-il de tourner quand l'une de ses entrées diffère du dernier commit ?
2. Pourquoi un écart d'un dixième sur une évolution d'effectifs est-il une contradiction, alors que le même écart sur une évolution de montants n'en serait pas forcément une ?

### Références

- Sandve, G. K., Nekrutenko, A., Taylor, J., et Hovig, E. (2013). *Ten Simple Rules for Reproducible Computational Research*. PLoS Computational Biology, 9(10). — **Ce qu'on y apprend :** tracer la production de chaque résultat, versionner ses scripts, relier chaque énoncé au résultat qui le fonde.
- Mokhov, A., Mitchell, N., et Peyton Jones, S. (2018). *Build Systems à la Carte*. Proceedings of the ACM on Programming Languages, 2(ICFP). — **Ce qu'on y apprend :** comment un outil de compilation décide qu'un résultat est périmé, à partir des empreintes de ses entrées et du graphe de ses dépendances.

## Chapitre 5 — L'erreur de Q2, vue par le registre

### Ce que nous avons fait

Nous avons affiché les intervalles de toutes les relations :

```bash
Rscript faits/montrer_intervalles.R
```

```text
(F03 / F20 - 1) x 100  vaut 9,6070, entre 9,15 et 10,07 : à une décimale, de 9,2 à 10,1
                       F05 publie 9,4 : compatible
F03 / F01 x 100        vaut 82,8383, entre 82,54 et 83,14 : à une décimale, de 82,5 à 83,1
                       F04 publie 82,9 : compatible
(F06 / F21 - 1) x 100  vaut 4,7855, entre 4,79 et 4,79 : à une décimale, toujours 4,8
F09 / F03 x 100        vaut 70,5179, entre 70,18 et 70,86 : à une décimale, de 70,2 à 70,9
                       F10 publie 70,7 : compatible
F11 / F09 x 100        vaut 89,2655, entre 88,73 et 89,80 : à une décimale, de 88,7 à 89,8
                       F15 publie 90,6 : INCOMPATIBLE, ce n'est pas la même relation
```

Puis, dans une session R jetable qui n'écrit rien, nous avons demandé au registre d'enregistrer la relation du premier jet de Q2, qui fait de F15 la part de F11 dans F09. Il a refusé : « Fait F15 refusé : incompatible avec F11 / F09 x 100, qui vaut entre 88,73 et 89,80 ». Enfin, j'ai lu dans `faits/q2.R` l'enregistrement de F15, `relation = part(NULL, reg$faits$F09)`, et celui de F10, `relation = part(reg$faits$F09, reg$empruntes$F03)`.

### Pourquoi cette étape

- **Un calcul sur des valeurs arrondies est incertain, et le code sait de combien.** C'est l'objet de l'arithmétique d'intervalles (Moore, Kearfott et Cloud, 2009). Quand l'arrondi au dixième d'un calcul n'est pas certain, recalculer publierait un chiffre différent de celui de la publication. Le code refuse alors de calculer, et l'on recopie le taux publié avec sa relation : le code vérifie seulement qu'il reste dans l'intervalle permis.
- **Une relation se réfute par le calcul.** Au jour 3, une relecture humaine avait vu que la phrase était fausse, en lisant les libellés. Le calcul le dit sans rien lire : arrondis compris, 15,8 Md€ rapportés à 17,7 Md€ ne dépassent jamais 89,80 %, sous la borne basse de 90,6 %, qui est 90,55 %. Les deux intervalles ne se touchent pas : aucun jeu d'arrondis ne sauve la phrase.
- **Mais un calcul compatible ne prouve rien.** F10, publié à 70,7 %, tombe dans l'intervalle de F09 / F03, de 70,18 à 70,86. Cela montre seulement que les arrondis peuvent expliquer l'écart avec 70,5. Que F10 soit bien cette part, c'est la publication qui le dit, dans le titre de sa deuxième partie, et c'est ma lecture qui l'a inscrit dans `q2.R`. Thomson, Reiter et Sundararajan (2023) ont décrit, sur des textes écrits à partir de données complexes par des humains comme par des modèles, les erreurs factuelles les plus fréquentes et la façon de les mesurer : des chiffres justes ne suffisent pas à rendre un texte exact.

### Comment ça marche

> **Formule.** Si a vaut entre a min et a max, et b entre b min et b max, tous positifs, l'évolution (a / b − 1) × 100 vaut entre (a min / b max − 1) × 100 et (a max / b min − 1) × 100. La part a / b × 100 suit la même règle.

> **Définition.** Un fait dérivé a un **arrondi certain** quand les deux bornes de son intervalle s'écrivent de la même façon à la décimale publiée. « Toujours 4,8 » : un seul affichage est possible.

Un opérande `NULL` dit qu'un montant manque. Le numérateur de F15 serait le montant versé aux grandes entreprises de l'industrie, publiques comprises : il n'est publié nulle part. On pourrait l'estimer, 90,6 % de 17,7 Md€, soit environ 16,0 Md€. Ce serait un chiffre tiré d'arrondis, dont personne n'a vérifié sur quelles entreprises il porte. L'écrire, ou écrire zéro, ferait passer une absence pour une observation.

### Ce que nous avons observé

- **Pari n° 2 gagné.** Recalculée, l'évolution vaut 9,6 % et non 9,4 %. Elle est comprise entre 9,15 et 10,07 %, mes bornes à l'identique, et le 9,4 % publié y tombe : il est compatible.
- **Pari n° 3 perdu.** J'avais parié que le code calculerait F04, F05 et F22. Seul F22 a un arrondi certain, parce qu'il vient d'effectifs exacts : 23 451 contre 22 380. F04 et F05 viennent de montants arrondis : le code les recopie avec leur relation. Mes propres bornes du pari n° 2 montraient déjà que l'arrondi de F05 n'était pas certain : je n'avais pas relié mes deux paris.
- **Pari n° 4 gagné.** Le maximum de 89,80 % est celui que j'avais calculé à la main.

### Pièges et bonnes pratiques

- **Conclure de « compatible » que la relation est juste.** Elle est seulement possible.
- **Modifier `q2.R` pour essayer une relation.** Il faudrait commiter un script faux pour le lancer ; la session R jetable suffit.
- **Remplacer un `NULL` par une estimation, ou par zéro.**

> **À retenir.** Un intervalle réfute, il ne prouve pas. La relation du premier jet de Q2 est impossible ; celle de F10 est possible, et c'est la lecture de la publication qui l'établit. Un montant absent s'écrit `NULL`.

### Pour vérifier que vous avez compris

1. Pourquoi le code calcule-t-il F22 mais recopie-t-il F05 ?
2. F10 est compatible avec F09 / F03. Qu'est-ce qui établit que F10 est bien cette part ?

### Références

- Moore, R. E., Kearfott, R. B., et Cloud, M. J. (2009). *Introduction to Interval Analysis*. SIAM. — **Ce qu'on y apprend :** calculer avec des intervalles plutôt qu'avec des nombres ; un intervalle qui exclut une valeur la réfute, un intervalle qui la contient ne dit rien de plus.
- Thomson, C., Reiter, E., et Sundararajan, B. (2023). *Evaluating factual accuracy in complex data-to-text*. Computer Speech & Language, 80. — **Ce qu'on y apprend :** les erreurs les plus fréquentes des textes générés à partir de données complexes, et comment les mesurer.

## Chapitre 6 — Lire le rendu et le contrôleur

### Ce que nous avons fait

J'ai lu les trois modules Python du registre : `registre/faits.py`, qui charge et revalide le registre ; `registre/nombres.py`, qui écrit les nombres ; `registre/rendu.py`, qui contrôle et rend les textes. Puis nous avons vérifié deux promesses de `nombres.py`, interrogé le registre, et commité le code Python : six fichiers.

```bash
python3 -c "from registre.nombres import formater; print(round(0.25, 1), formater(0.25, 1), formater(-18.2, 1, True, '%'), repr(formater(23451, 0)))"
Rscript -e 'round(0.25, 1)'
```

```text
0.2 0,3 −18,2 % '23\u202f451'
[1] 0.2
```

### Pourquoi cette étape

- **Une frontière se contrôle des deux côtés.** Meyer (1992) décrit la relation entre deux composants comme un contrat : chacun a des obligations, et chacun en tire des bénéfices. Dans un même programme, celui qui fournit un service n'a pas à revérifier ce que son client garantit. Mais R et Python se passent un fichier, qu'une main ou un ancien script a pu modifier : Python revérifie donc tout. Le schéma de `docs/registre.md` est ce contrat.
- **Écrire un nombre est un calcul, donc une source de bogues.** Goldberg (1991) explique pourquoi l'arithmétique binaire des ordinateurs surprend. Un exemple : 2,675 n'a pas d'écriture binaire exacte, l'ordinateur stocke 2,67499999…, et `round(2.675, 2)` donne 2,67. `round()` arrondit en outre une moitié au chiffre pair, en R comme en Python. Le registre calcule donc en décimal, et arrondit la moitié en s'éloignant de zéro. L'écriture française suit les conventions que reprend le référentiel de l'Unicode : virgule décimale, espace fine insécable entre les milliers, vrai signe moins.
- **Contrôler avant de rendre, puis recontrôler après.** Reiter et Dale (2000) distinguent, dans un système qui écrit à partir de données, le choix du contenu et sa réalisation de surface. Ici, la réalisation des nombres, des mentions et de la ligne de source est retirée au modèle, et confiée au code. Un second contrôle, après le rendu, vérifie que chaque nombre du texte est la valeur d'un fait cité.

### Comment ça marche

#### Ce que refuse le contrôleur

<!-- largeurs: 26,44,30 -->
| Anomalie | Ce qui la déclenche | Exemple |
| --- | --- | --- |
| `mal_forme` | une citation mal écrite, une opération inconnue | `{{F3}}`, `{{F10 = ecart(F09, F03)}}` |
| `inconnu` | un identifiant absent du registre : le monde est clos | `{{F99}}` |
| `non_affecte` | un fait que ce texte n'a pas le droit de citer | F01, si seuls F03, F04 et F05 sont permis |
| `non_diffusable` | un fait à vérifier, ou sous secret | tout fait non relu |
| `perime` | une entrée du fait a changé depuis son calcul | un octet ajouté à un CSV |
| `nombre_nu` | un nombre écrit à la main | `30,3 Md€` |
| `symbole_double`, `signe_double`, `sens_double` | un symbole, un signe ou un mot de sens à côté d'un fait qui les porte déjà | `{{F03}} Md€`, `une baisse de {{F14}}` |
| `source_double` | une ligne de source écrite à la main | `Source : …` |
| `relation` | une relation que le registre ne documente pas, avec son motif | `{{F15 = part(F11, F09)}}` |
| `relation_non_declaree` | un taux cité sans sa relation, dans une phrase qui cite un montant | `{{F09}}, soit {{F10}}` |
| `retouche` | après le rendu, un nombre qui n'est la valeur d'aucun fait cité | 25,1 retouché en 25,2 |

#### Le verdict d'une relation

`verdict()` vérifie d'abord que le fait cité a une relation, et la même opération. Il examine ensuite le second opérande, la base, puis le premier. La base est le dénominateur d'une part, ou le niveau de départ d'une évolution. Un opérande `NULL` dans le registre donne « non documenté », un opérande différent « mauvais ». Le message rend toujours la relation proposée, le motif, et ce que dit le registre : qui relit voit la correction à faire.

#### La règle de phrase

Le contrôleur découpe le texte en phrases. S'il trouve, dans une même phrase, un niveau (un montant ou un effectif) et un taux cité sans sa relation, il refuse le taux. C'est une cooccurrence, pas une compréhension : deux constats indépendants dans la même phrase sont refusés à tort, et le remède est de couper la phrase.

### Ce que nous avons observé

- **Pari n° 5 perdu.** J'avais parié 0,3 en R et en Python : les deux donnent 0,2. Le registre, lui, écrit 0,3.
- **Le registre se relit sans faute :** dix-sept faits, schéma valide ; sept taux, dont cinq recopiés et compatibles avec leurs niveaux, un calculé (F22) et un sans opérande (F15) ; dix-sept faits frais ; aucun diffusable, dix-sept à vérifier.

### La question posée pendant la séance

**Pourquoi examiner le dénominateur en premier ?** Parce que c'est la base qui dit ce que mesure un pourcentage : « 70,7 % » ne veut rien dire tant qu'on ne sait pas « de quoi ». Si la base est fausse, la phrase parle d'une autre grandeur, et vérifier le numérateur n'aurait plus de sens. Le message signale donc d'abord l'erreur qui change le plus le sens. L'ordre vient du contrat de l'atelier 3 bis. Dans le premier jet de Q2, la base était juste, F09, l'industrie : c'est le numérateur qui n'était pas documenté.

### Pièges et bonnes pratiques

- **Lire `9.4` dans le JSON comme ce qui sera publié.** Le JSON garde la valeur brute ; ce qui sera publié, c'est son rendu, « +9,4 % ».
- **Utiliser `round()` pour afficher,** en R comme en Python.
- **Croire que la règle de phrase comprend le texte.** Elle repère des voisinages, pas un sens.

> **À retenir.** Le registre est un contrat entre deux langages, et chacun le vérifie, parce qu'un fichier ne garde pas la mémoire de qui l'a écrit. Un nombre s'écrit une fois, par le code, en décimal. On contrôle avant de rendre, puis on recontrôle le texte rendu.

### Pour vérifier que vous avez compris

1. `round(0.25, 1)` donne 0,2 et `round(2.675, 2)` donne 2,67. Pourquoi ces deux résultats ont-ils des causes différentes ?
2. Que rattrape le contrôle fait après le rendu, que le contrôle d'avant ne peut pas voir ?

### Références

- Meyer, B. (1992). *Applying « Design by Contract »*. Computer, 25(10). — **Ce qu'on y apprend :** décrire ce que deux composants se doivent, et ce que chacun peut alors tenir pour acquis.
- Goldberg, D. (1991). *What Every Computer Scientist Should Know About Floating-Point Arithmetic*. ACM Computing Surveys, 23(1). — **Ce qu'on y apprend :** pourquoi un décimal comme 2,675 n'a pas d'écriture binaire exacte, et ce que cela fait aux arrondis.
- Reiter, E., et Dale, R. (2000). *Building Natural Language Generation Systems*. Cambridge University Press. — **Ce qu'on y apprend :** les étapes d'un système qui écrit à partir de données, du choix du contenu à la réalisation de surface.

## Chapitre 7 — Relire, rendre, rejouer Q2

### Ce que nous avons fait

1. **Un rendu avant relecture.** Le rendu de la question n° 1 a été refusé, avec trois anomalies `non_diffusable`, pour F03, F05 et F04 : personne ne les avait encore relus.
2. **La relecture.** Les dix-sept fiches ont été confrontées au PDF : libellé, champ, période, cellule source. Les valeurs relues ont été inscrites dans `faits/q1.R` et `faits/q2.R`, puis commitées. Les deux scripts ont été relancés dans l'ordre. Le registre annonce alors dix-sept faits diffusables.
3. **Le rendu des deux questions,** avec leur traçabilité, gardé dans `sorties/`.
4. **Le rejeu du premier jet de Q2,** trois fois : tel quel, sans aucune relation déclarée, puis corrigé de ses seules fautes détectées.
5. **Le commit** du registre et des rendus.

### Pourquoi cette étape

- **Rien n'est publiable par défaut.** Saltzer et Schroeder (1975) ont énoncé les principes de conception d'un système qui protège l'information. L'un d'eux, les valeurs par défaut sûres, veut qu'on décide sur une autorisation, jamais sur une exclusion. Un fait naît « à vérifier », et seule une relecture le rend diffusable : un oubli bloque la publication, au lieu de la laisser passer.
- **Relire, c'est ressaisir.** Quand un système affiche une valeur, l'humain qui le surveille tend à l'accepter : Parasuraman et Manzey (2010) appellent cela le biais d'automatisation. Recopier la valeur de la fiche ne vérifierait rien. Taper ce qu'on lit dans le PDF, sans voir la valeur attendue, fait une seconde saisie indépendante de la première.
- **Un chiffre se publie avec ce qui permet de le vérifier.** Rashkin et ses coauteurs (2023) définissent un énoncé attribuable comme un énoncé qu'un lecteur peut vérifier à partir d'une source identifiée. Le tableau de traçabilité place chaque nombre du texte à côté de sa cellule source, de sa relation, du script et du commit qui l'ont calculé.

### Comment ça marche

La relecture est liée à une valeur, pas à un identifiant. `enregistrer_fait()` compare la valeur relue, une fois normalisée (« 23 451 » devient « 23451 », « +9,4 » devient « 9,4 »), à la valeur du fait arrondie selon sa règle. Si les deux concordent, le fait devient diffusable ; sinon, il reste à vérifier, avec un message. Si la valeur d'un fait change un jour, il redevient « à vérifier » tout seul.

> **Décision.** Ce soir, je n'ai pas fait la double saisie. En fin de séance, je risquais surtout des fautes de frappe. Les valeurs relues reprennent donc les CSV que j'avais vérifiés à l'œil au bloc 2. F04 et F10, qui se lisent dans le texte et non dans une figure, et que le bloc 2 ne couvrait pas, ont été vérifiés à l'œil dans le PDF. Conséquence : ce soir, « diffusable » repose sur une seule relecture visuelle, et mon journal comme le message du commit le disent. Une vraie double saisie reste possible : il suffira de réécrire les deux lignes de relecture.

### Ce que nous avons observé

Le texte de la question n° 1, rendu par le code :

```text
En 2024, le ministère des Armées a versé 25,1 Md€ à ses fournisseurs résidents. Ce montant a évolué de +9,4 % par rapport à 2023. Il représente 82,9 % de l'ensemble des paiements du ministère à ses fournisseurs.
Source : EcoDef Statistiques n° 273.
```

Celui de la question n° 2 :

```text
En 2024, les entreprises résidentes de l'industrie reçoivent 17,7 Md€, soit 70,7 % des paiements du ministère des Armées à ses fournisseurs résidents. Les grandes entreprises reçoivent 90,6 % (publiques comprises) des paiements à l'industrie. Les paiements aux grandes entreprises privées résidentes s'élèvent à 15,8 Md€ (tous secteurs confondus), soit une évolution de +24,0 % par rapport à 2023. Ceux aux entreprises de taille intermédiaire (ETI) privées résidentes s'élèvent à 3,3 Md€ (tous secteurs confondus), soit une évolution de −18,2 %.
Source : EcoDef Statistiques n° 273.
```

Le rejeu du premier jet de Q2, écrit avec des identifiants, a été refusé pour deux raisons :

```text
Rendu refusé : 2 anomalie(s)
  [relation] F15 = part(F11, F09) : numérateur non documenté ; le registre dit F15 = part(?, F09)
  [sens_double] « baisse de » F14 : le signe rendu par le code dit déjà le sens, écris « une évolution de »
```

Le même texte, sans aucune relation déclarée, a donné cinq anomalies : la même « baisse de », et quatre `relation_non_declaree`, pour F10, F12, F15 et F14. Dès qu'une phrase cite un taux à côté d'un montant, le texte doit dire quelle relation il affirme.

Enfin, le texte corrigé de ses deux seules fautes détectées s'est rendu. Sa deuxième phrase dit : « Au sein de ce secteur, les paiements aux grandes entreprises privées résidentes atteignent 15,8 Md€ (tous secteurs confondus) ». La troisième erreur relevée au jour 3 est là, sous les yeux : « au sein de ce secteur » et « tous secteurs confondus » se contredisent. C'est une erreur de contexte, au sens de Thomson et Reiter (2020). Aucune règle du code ne comprend cette phrase, mais la mention que le code écrit lui-même rend la contradiction visible. Le code ne remplace pas la relecture : il lui montre où regarder.

**Pari n° 6 perdu, et doublement.** J'attendais quatre anomalies, et un contrôleur qui verrait les corrections n° 1 et 2 du jour 3 en laissant passer la n° 3. Il en trouve deux, voit les corrections n° 2 (« constituent ») et n° 3 (« une baisse de −18,2 % »), et laisse passer la n° 1 (« au sein de ce secteur »).

### Ce qui m'a posé problème, et ce que j'ai compris

Mon pari n° 6 attendait l'inverse de ce qui s'est passé pour les corrections n° 1 et n° 3. La leçon : une règle simple et précise attrape « une baisse de » à coup sûr, alors qu'aucune règle ne comprend « au sein de ce secteur ». Ce qu'un code voit dépend de la forme de l'erreur, pas de sa gravité.

### Pièges et bonnes pratiques

- **Recopier la fiche au lieu de lire le PDF.** La relecture devient une formalité, et le biais d'automatisation gagne.
- **Oublier `--faits` au rendu.** Le texte peut alors citer n'importe quel fait diffusable du registre.
- **Ne relire que les nombres.** « Il représente 82,9 % » est juste ; une phrase qui attribuerait ce taux aux entreprises plutôt qu'aux paiements passerait tous les contrôles.
- **Corriger le texte de Q2 jusqu'à ce qu'il se rende, et s'arrêter là.** Le texte corrigé se rend, et il est encore faux.

> **À retenir.** Par défaut, rien n'est publiable. Relire, c'est ressaisir ce qu'on lit dans la source. Le texte se publie avec sa traçabilité. Le code refuse ce qu'un texte déclare de faux, et rend visible ce qu'il ne sait pas juger.

### Pour vérifier que vous avez compris

1. Pourquoi la relecture est-elle liée à une valeur, et pas seulement à un identifiant ?
2. Le texte corrigé de Q2 se rend sans anomalie. Pourquoi est-il encore faux, et qu'est-ce qui permet de le voir ?

### Références

- Saltzer, J. H., et Schroeder, M. D. (1975). *The Protection of Information in Computer Systems*. Proceedings of the IEEE, 63(9). — **Ce qu'on y apprend :** les principes de conception d'un système sûr, dont les valeurs par défaut qui refusent tant que rien n'autorise.
- Parasuraman, R., et Manzey, D. H. (2010). *Complacency and Bias in Human Use of Automation: An Attentional Integration*. Human Factors, 52(3). — **Ce qu'on y apprend :** pourquoi l'humain qui surveille un système automatique tend à accepter ce qu'il affiche.
- Rashkin, H., et coauteurs (2023). *Measuring Attribution in Natural Language Generation Models*. Computational Linguistics, 49(4). — **Ce qu'on y apprend :** ce qu'est un énoncé attribuable à une source identifiée, et comment le mesurer.

## Chapitre 8 — Le lendemain de la relecture

### Ce que nous avons fait

1. **Le statut d'un rendu.** `python3 -m registre statut sorties/q1-rendu.json` a répondu : « À jour : même gabarit, même registre, même texte. »
2. **Une révision.** Le lendemain de la relecture, j'ai ajouté en tête de `faits/q1.R` une ligne de commentaire qui date ma relecture des libellés, puis je l'ai commitée. Le registre a aussitôt annoncé `Fraîcheur : 0 frais, 17 périmé(s).`
3. **Le recalcul,** `q1.R` puis `q2.R`, dans l'ordre, puis le statut des deux rendus.
4. **Un octet de plus** au bout de `donnees/ecodef273_figure2.csv`, puis le statut du rendu de Q2. Ensuite, `git restore` a remis la donnée dans son état commité, et le registre a été vérifié de nouveau.
5. **Deux faits intervertis.** Dans une copie du gabarit de Q1, F04 et F05 ont échangé leur place, relations comprises. La copie a été rendue.
6. **Les deux textes relus et rendus à nouveau,** puis commités avec le registre recalculé.

### Pourquoi cette étape

- **Une relecture porte sur une version.** L'atelier 3 bis l'a posé : l'identité d'une phrase, la validité de son calcul et la portée de l'accord donné sur elle sont trois propriétés différentes. `statut` les examine dans cet ordre : la validité d'abord, l'accord ensuite. Kung et Robinson (1981) ont décrit le même geste pour les bases de données. Une transaction lit sans verrou, puis, au moment de valider, vérifie que ce qu'elle a lu n'a pas changé ; sinon, elle recommence. Ici, le rendu lit le registre et la relecture valide. Si le registre a changé entre les deux, on relit.
- **Une version, c'est une empreinte.** La version du registre est l'empreinte SHA-256 de son fichier. Elle change dès qu'un octet change, l'heure d'un calcul comprise. Git nomme de même chaque objet, fichier ou commit, par l'empreinte de son contenu (Chacon et Straub, 2014, chapitre 10). Une empreinte dit qu'un contenu a changé, pas ce qui a changé. La preuve d'un rendu garde donc aussi les faits cités tels qu'ils étaient : `statut` peut ainsi dire ce qui a bougé, fait par fait.
- **Un contrôle se prouve en le faisant échouer.** DeMillo, Lipton et Sayward (1978) ont proposé de juger des tests aux fautes semées exprès qu'ils détectent : c'est l'analyse de mutation. Ce bloc en sème deux à la main. L'octet est vu. L'inversion passe, et la liste des limites de `docs/registre.md` le dit.

### Comment ça marche

`statut` relit la preuve du rendu, le fichier JSON que `--sortie` a écrit à côté du Markdown : le gabarit et son empreinte, les faits autorisés, la version du registre, les faits cités tels qu'ils étaient, et le texte. Il recontrôle d'abord le gabarit avec le registre actuel. Puis il compare.

<!-- largeurs: 16,50,34 -->
| Statut | Ce qui le donne | Ce qu'il faut faire |
| --- | --- | --- |
| À jour | même gabarit, même version du registre, même texte | rien |
| À relire | le gabarit passe encore le contrôleur, mais la version du registre, le gabarit ou le texte a changé depuis le rendu | relire le texte, puis le rendre à nouveau |
| À corriger | le gabarit ne passe plus le contrôleur avec le registre actuel | corriger les données, le registre ou le gabarit, avant toute relecture |

Pour chaque fait cité, `statut` écrit « inchangé », ou « modifié » suivi de ce qui a changé, la provenance par exemple. L'heure du calcul n'entre pas dans cette comparaison : relancer un script sans rien changer laisse les faits identiques, mais change la version.

Pourquoi un commentaire rend-il un fait périmé ? Chaque fait garde l'empreinte de ses entrées : les données qu'il lit, et les scripts qui l'ont calculé. Le registre compare des octets, pas des intentions : il ne peut pas savoir qu'un commentaire ne calcule rien. Il préfère un faux signal à un silence, comme un fait préfère naître « à vérifier ». Les faits de Q2 sont périmés eux aussi, car `q1.R` est une de leurs entrées : `q2.R` lui emprunte F03.

### Ce que nous avons observé

- Après la révision, les dix-sept faits sont périmés : les huit de Q1, et les neuf de Q2.
- Après le recalcul, les deux rendus sont « à relire ». Le registre a changé de version, de `38847e8cb7af` à `a6398c75004b`, et chaque fait cité est « modifié (provenance) ». Les valeurs n'ont pas bougé, ni rien de ce que j'avais relu. Le texte reste juste, mais l'accord portait sur l'ancienne version.
- Avec un octet de plus dans la figure 2, le rendu de Q2 passe « à corriger » : sept anomalies `perime`, une par fait cité, qui nomment toutes `donnees/ecodef273_figure2.csv`. Après `git restore`, les dix-sept faits sont de nouveau frais.
- Les deux faits intervertis passent tous les contrôles. Le texte se rend sans un mot :

```text
En 2024, le ministère des Armées a versé 25,1 Md€ à ses fournisseurs résidents. Ce montant a évolué de 82,9 % par rapport à 2023. Il représente +9,4 % de l'ensemble des paiements du ministère à ses fournisseurs.
```

Chaque relation est documentée, chaque fait diffusable et frais. Le contrôleur vérifie qu'une citation déclare la relation que dit le registre. Il ne vérifie pas que le verbe de la phrase convient à cette relation. Seule la lecture voit que la deuxième et la troisième phrase sont fausses.

- Après les nouveaux rendus, le statut du rendu de Q1 est revenu à « À jour ».

### Pièges et bonnes pratiques

- **Oublier `git restore`.** Le registre resterait périmé, et les tests 27 et 28 du bloc 8 échoueraient.
- **Lire « à relire » comme « faux ».** Le texte est peut-être juste ; ce qui est caduc, c'est l'accord donné sur une autre version.
- **Relancer `q1.R` sans `q2.R`.** Les faits de Q2 restent périmés, et leur rendu passe « à corriger ».
- **Chercher une règle pour chaque faute qui passe.** Une règle attraperait « a évolué de » devant une part. Elle n'attraperait pas la faute suivante. Une limite vue s'écrit, et la relecture la couvre.

> **À retenir.** Un accord porte sur un texte et sur une version. On vérifie d'abord, on compare ensuite. Un contrôle qu'on n'a jamais vu échouer ne prouve rien, et une limite qu'on a vue passer s'écrit.

### Pour vérifier que vous avez compris

1. Une ligne de commentaire ne change aucun calcul. Pourquoi rend-elle pourtant les dix-sept faits périmés, ceux de Q2 compris ?
2. Après le recalcul, pourquoi le rendu de Q1 est-il « à relire », et non « à corriger » ?

### Références

- Kung, H. T., et Robinson, J. T. (1981). *On Optimistic Methods for Concurrency Control*. ACM Transactions on Database Systems, 6(2). — **Ce qu'on y apprend :** lire sans verrou, puis valider au dernier moment que rien n'a changé depuis la lecture.
- Chacon, S., et Straub, B. (2014). *Pro Git*, 2e édition. Apress. — **Ce qu'on y apprend :** au chapitre 10, comment Git nomme chaque objet par l'empreinte de son contenu.
- DeMillo, R. A., Lipton, R. J., et Sayward, F. G. (1978). *Hints on Test Data Selection: Help for the Practicing Programmer*. Computer, 11(4). — **Ce qu'on y apprend :** l'analyse de mutation, qui juge des tests aux fautes semées qu'ils détectent.

## Chapitre 9 — Les vingt-neuf cas de test

### Ce que nous avons fait

`python3 -m unittest verifier_registre -v` a lancé les vingt-neuf cas de test du registre, puis nous avons commité les tests et leur registre d'essai. Le tableau relie chaque groupe de tests à ce qu'il garantit.

<!-- largeurs: 13,51,36 -->
| Tests | Ce qu'ils vérifient | Garantie ou règle |
| --- | --- | --- |
| 1 à 7 | un registre correct accepté ; provenance incomplète, identifiants incohérents, décimales inventées, dérivé incertain, taux sans relation refusés ; 90,6 % relié à F11 refusé | le schéma, revérifié par Python |
| 8 et 9 | séparateurs, signes, symboles ; l'arrondi de la moitié | cohérence d'affichage |
| 10 à 16 | identifiant inconnu, nombre écrit à la main, années admises, citation mal formée, symbole, signe, sens ou source en double, fait non diffusable, fait non affecté | monde clos et diffusion |
| 17 à 19 | le témoin de l'atelier accepté ; ses essais refusés, chacun avec son motif ; un taux sans relation à côté d'un montant refusé | relations déclarées |
| 20 et 21 | données modifiées, script modifié | fraîcheur |
| 22 et 23 | un rendu exact, sa mention et sa source ; une retouche après rendu détectée | fidélité de transcription |
| 24 et 25 | la version suit le fichier ; un rendu à jour, puis à relire, puis à corriger | version et statut |
| 26 à 29 | le vrai registre égal à la fiche vérifiée au jour 3 ; Q1 et Q2 rendues ; le premier jet de Q2 refusé pour deux raisons | les questions de référence |

### Pourquoi cette étape

- **Un test vaut ce que vaut son oracle.** Pour juger une sortie, il faut savoir ce qu'elle devrait être : Barr et ses coauteurs (2015) appellent cela le problème de l'oracle. Quatre oracles servent ici. Des chaînes exactes, écrites à la main (tests 8, 9 et 22). Des fautes semées exprès, dont on attend le refus, sa classe et son motif (tests 10 à 21). Une transcription indépendante : la fiche vérifiée contre le PDF au jour 3, que le registre doit retrouver (test 26). Et une erreur réelle : le premier jet de Q2, dont le test 29 fait un test de non-régression. Si un jour le contrôleur la laisse passer, le test échoue.
- **Un registre d'essai, pour ne pas dépendre du vrai.** Les vingt-cinq premiers cas construisent leur propre registre dans un dossier temporaire, avec ses données et son script, grâce à `registre/essai.py`. On peut y changer un octet sans risque, et ils passent même avant qu'aucun fait ne soit écrit. Meszaros (2007) appelle cela une installation de test : un état connu, construit pour le test et détruit après. Les quatre derniers cas lisent le vrai registre, et sont sautés tant qu'il lui manque des faits. `unittest` joue en Python le rôle que `testthat` joue en R.
- **Un test qui passe ne prouve pas qu'il n'y a pas d'erreur.** Dijkstra (1972) l'a dit d'une phrase : un test peut montrer la présence d'une erreur, jamais son absence. Vingt-neuf tests qui passent ne disent pas que le registre est juste. Ils disent que vingt-neuf comportements précis tiennent, dont des fautes précises refusées. C'est la leçon de la séance, appliquée aux tests eux-mêmes : le code réfute, il ne prouve pas.

### Comment ça marche

Un test de refus vérifie trois choses : que le texte est refusé, avec quelle classe d'anomalie, et avec quel motif. Un refus pour une mauvaise raison fait donc échouer le test. Les tests d'acceptation font contrepoids : le registre correct du test 1, le témoin du test 17, le rendu exact du test 22, Q1 et Q2 rendues. Un contrôleur qui refuserait tout passerait les tests de refus ; il échouerait à ceux-là.

### Ce que nous avons observé

`Ran 29 tests`, puis `OK` : les vingt-neuf cas passent au premier lancement.

**Pari n° 7 perdu.** J'attendais tous les cas sauf un. Les vingt-neuf passent. Leurs fautes, je les avais déjà vues échouer, à la main, au bloc 7 : les tests rejouent ce que j'avais observé.

### Pièges et bonnes pratiques

- **Lancer les tests depuis un autre dossier que la racine.** Python ne trouverait ni `registre` ni `redaction`.
- **Un test 27 ou 28 qui échoue.** Un fait cité n'est pas relu, ou il est périmé ; `python3 -m registre verifier` dit lequel.
- **Ne tester que les refus.** Un contrôleur qui refuserait tout les passerait tous.

> **À retenir.** Vingt-neuf cas, un par promesse. Un test vaut son oracle : des chaînes exactes, des fautes connues, une transcription indépendante, et une erreur réelle devenue un test. Un test qui passe montre ce qui tient, jamais ce qui manque.

### Pour vérifier que vous avez compris

1. Le test 29 rejoue le premier jet de Q2. Que garantit-il pour la suite du projet ?
2. Pourquoi les vingt-cinq premiers cas construisent-ils leur propre registre, au lieu de lire le vrai ?

### Références

- Barr, E. T., Harman, M., McMinn, P., Shahbaz, M., et Yoo, S. (2015). *The Oracle Problem in Software Testing: A Survey*. IEEE Transactions on Software Engineering, 41(5). — **Ce qu'on y apprend :** comment un test sait ce qu'une sortie devrait être, et pourquoi c'est souvent le plus difficile.
- Meszaros, G. (2007). *xUnit Test Patterns: Refactoring Test Code*. Addison-Wesley. — **Ce qu'on y apprend :** les installations de test, et les doublures, ces faux composants qui remplacent une dépendance coûteuse.
- Dijkstra, E. W. (1972). *Notes on Structured Programming*. Dans *Structured Programming*, Academic Press. — **Ce qu'on y apprend :** pourquoi un test peut montrer une erreur, mais jamais prouver qu'il n'y en a pas.

## Chapitre 10 — Le graphe passe aux identifiants

### Ce que nous avons fait

1. **Ce que le modèle reçoit.** Nous avons affiché les messages que le graphe enverrait au modèle pour Q2. Le message de l'utilisateur commence ainsi :

```text
Faits du registre (EcoDef Statistiques n° 273) :
- {{F09}} — montant — Paiements aux entreprises résidentes de l'industrie en 2024.
- {{F10}} — part — Part de l'industrie dans les paiements aux fournisseurs résidents en 2024. Relation : {{F10 = part(F09, F03)}}.
- {{F11}} — montant — Paiements aux grandes entreprises privées résidentes en 2024. Le code ajoute : « (tous secteurs confondus) ».
```

   Chaque fait a son identifiant, sa nature, son libellé, sa relation et sa mention. Aucune valeur.

2. **L'environnement virtuel.** Il manquait sur ce service. Je l'ai recréé avec uv, à partir de la liste figée du jour 3 : `uv venv .venv`, puis `uv pip sync requirements-fige.txt`, qui installe exactement les paquets de la liste, LangGraph 1.2.24 compris.
3. **Les six comportements du graphe,** éprouvés contre le faux serveur avec `python3 verifier_graphe.py`.
4. **Un fil mené à la main** contre mon vrai registre et le faux serveur, réglé pour glisser un mauvais dénominateur dans chaque premier jet. Le journal, la sauvegarde et le texte validé allaient dans `/tmp`. J'ai lu le texte rendu, puis je l'ai validé.
5. **Le dessin du graphe,** régénéré par Python dans `docs/graphe.md`, sans passer par le terminal.
6. **Les commits** du graphe, puis de son dessin.

### Pourquoi cette étape

- **Le modèle ne connaît pas les valeurs, et n'en a pas besoin.** Parnas (1972) a proposé de découper un système en modules selon ce que chacun cache aux autres : chaque module garde un secret derrière une interface. Ici, le secret, ce sont les valeurs, et l'interface, ce sont les identifiants. Le modèle reçoit ce qu'il faut pour écrire, le libellé, la nature, la mention, la relation, et rien de ce qu'il pourrait recopier de travers. Il ne peut pas écrire un chiffre qu'il ne voit pas, ni en tirer un qualificatif que personne ne vérifie. Le prix : il ne sait pas si une évolution monte ou descend, d'où la consigne d'écrire « une évolution de ».
- **Le modèle écrit des appels, le code les exécute.** Gao et ses coauteurs (2023) font écrire au modèle un programme, que l'interpréteur Python exécute : le modèle décompose, la machine calcule. Schick et ses coauteurs (2023) apprennent au modèle à insérer dans son texte des appels à des outils, une calculatrice par exemple, dont le résultat vient s'insérer dans le texte. `{{F10 = part(F09, F03)}}` est de cette famille : une citation que le code vérifie, puis remplace par une valeur qu'il a lui-même écrite.
- **Une porte de contrôle, tenue par du code.** Schluntz et Zhang (2024) décrivent des flux de travail où des étapes programmées contrôlent le résultat intermédiaire d'un modèle, et d'autres où un évaluateur renvoie au générateur ce qu'il doit corriger. Le nœud `verifier` est les deux à la fois, avec une différence : l'évaluateur est du code, pas un second modèle. Il ne se trompe pas de la même façon que le premier, et ses refus se testent.
- **Un faux serveur, pour éprouver sans payer.** Le faux serveur est une doublure, au sens de Meszaros (2007). Il remplace le vrai, coûteux, lent et changeant, par un faux qui répond vite, toujours pareil, et se trompe exprès quand on le lui demande. Les six comportements se vérifient ainsi en quelques secondes, à chaque modification du graphe.

### Comment ça marche

<!-- largeurs: 16,42,42 -->
| Nœud | Au jour 3 | Au jour 4 |
| --- | --- | --- |
| `rediger` | le modèle reçoit la fiche avec ses valeurs, et écrit « 25,1 Md€ [F03] » | le modèle reçoit les faits du registre sans leurs valeurs, et écrit `{{F03}}` ou `{{F10 = part(F09, F03)}}` |
| `verifier` | les six consignes du cas 7, contre la fiche | le contrôleur du registre, plus une consigne sur le texte brut ; puis le rendu, et la version du registre |
| `valider` | l'humain lit le texte du modèle | l'humain lit le texte rendu par le code ; si le registre a changé depuis le contrôle, le texte repasse par `verifier` avant toute décision |

Après `verifier`, le texte retourne à `rediger` s'il reste une anomalie que le modèle peut corriger, et s'il reste des tours ; sinon, il va à `valider`. Une anomalie `perime` ou `non_diffusable` ne compte pas : le modèle n'y peut rien, elle se règle dans le registre, et va droit à l'humain. Après `valider`, « corriger » renvoie à `rediger`. « reverifier », que seul le code décide, renvoie à `verifier`, sans rappeler le modèle : c'est l'arête nouvelle du dessin, `valider -.-> verifier`.

Le cas 7 du banc, lui, garde la fiche, les consignes et les six vérifications du jour 3, dans `redaction/ecodef.py`. Ses campagnes se rejouent ainsi à l'identique, comme le chapitre 1 l'a prouvé.

### Ce que nous avons observé

```text
1. Arrêt pour la décision humaine, après une reprise automatique : vérifié.
2. Décisions humaines prises dans d'autres processus : vérifié.
3. Panne après l'appel au modèle, reprise sans renvoyer l'appel : vérifié.
4. Panne pendant la vérification, rédaction non refaite : vérifié.
5. Registre réglé pendant l'attente : texte recontrôlé, sans nouvel appel : vérifié.
6. Fil rejoué sans réseau ni clé, texte validé identique : vérifié.

Les six comportements du graphe sont vérifiés.
```

Le fil mené à la main s'est arrêté au tour 2, en attente de ma décision. Son état disait : `prochain nœud ('valider',) ; tours 2 ; anomalies 0 ; décisions [] ; appels 2`. Les deux jets citaient F10 ainsi :

```text
jet 1 : {{F10 = part(F09, F09)}}
jet 2 : {{F10 = part(F09, F03)}}
```

Le premier jet a été refusé pour son mauvais dénominateur, puis corrigé au second tour, sans me déranger. Je n'ai vu que le texte rendu, avec ses mentions et sa ligne de source, et je l'ai validé. Le dépôt est resté intact.

Le dessin régénéré ne contient aucun caractère invisible, et sa ligne 17 porte l'arête nouvelle, `valider -.-> verifier`. Le point laissé en attente à la séance 3 est réglé : les codes que le terminal de VS Code glissait dans le fichier n'y entrent plus, puisque Python écrit le fichier lui-même.

### Ce qui m'a posé problème, et ce que j'ai compris

L'environnement virtuel avait disparu du service, et LangGraph avec lui. Le dépôt n'avait pas changé : un environnement virtuel n'est pas versionné, il se reconstruit. Ce qui se garde, c'est la liste figée des versions, et c'est elle qui rend la reconstruction exacte. Sandve et ses coauteurs (2013) en font une de leurs règles : archiver les versions exactes de tous les programmes utilisés.

### Pièges et bonnes pratiques

- **Lancer le fil à la main sans les variables du faux serveur.** Si les variables du vrai serveur étaient définies dans le terminal, le graphe l'appellerait, avec la vraie clé, et écrirait dans le vrai journal. `echo $LLM_URL` avant `lancer` doit afficher l'adresse du faux serveur.
- **Oublier `kill $SERVEUR`.** Le faux serveur continue d'occuper son port.
- **Croire le graphe prêt pour le vrai modèle.** Il est éprouvé contre un faux qui obéit toujours au second tour. Le vrai modèle dira, à la séance 5, s'il déclare ses relations de lui-même, et combien de phrases la règle refuse à tort.

> **À retenir.** Le modèle cite, le code écrit : les valeurs restent un secret du registre. Le contrôle est une porte tenue par du code, qui renvoie au modèle ce qu'il peut corriger, et à l'humain le reste. Un faux serveur éprouve les chemins ; seul le vrai modèle éprouvera la rédaction.

### Pour vérifier que vous avez compris

1. Le modèle ne voit aucune valeur. Pourquoi doit-il écrire « une évolution de », plutôt que « une hausse de » ?
2. Le premier jet du fil écrivait `{{F10 = part(F09, F09)}}`. Qui l'a refusé, pour quel motif, et pourquoi l'humain ne l'a-t-il jamais vu ?

### Références

- Parnas, D. L. (1972). *On the Criteria To Be Used in Decomposing Systems into Modules*. Communications of the ACM, 15(12). — **Ce qu'on y apprend :** découper un système selon ce que chaque module cache aux autres, derrière une interface.
- Gao, L., et coauteurs (2023). *PAL: Program-aided Language Models*. Actes d'ICML 2023. — **Ce qu'on y apprend :** faire écrire au modèle un programme, et confier le calcul à l'interpréteur.
- Schick, T., et coauteurs (2023). *Toolformer: Language Models Can Teach Themselves to Use Tools*. NeurIPS 2023. — **Ce qu'on y apprend :** des appels d'outils écrits par le modèle dans son texte, que le code exécute et dont le résultat s'y insère.
- Schluntz, E., et Zhang, B. (2024). *Building effective agents*. Billet technique, 19 décembre 2024. — **Ce qu'on y apprend :** la différence entre flux de travail et agents, les portes de contrôle programmées, et la boucle d'un générateur et d'un évaluateur.

## Chapitre 11 — Clore

### Ce que nous avons fait

1. **Les deux ADR acceptés.** L'ADR-004, le registre de faits, et l'ADR-005, les relations entre faits, ont reçu leurs preuves, tirées de mes sorties des deux soirées. Ils sont passés au statut « accepté », datés du 19 décembre 2026.
2. **Le README et le journal.** Le tableau du README date le jour 4 : « 18 et 19 décembre 2026 ». Le journal reçoit la section des blocs 7 à 10.
3. **Le commit de clôture,** puis le contrôle de la clé sur tout l'historique.
4. **La fusion et l'étiquette.** La branche `jour-4` est fusionnée dans `main` par un commit de fusion. L'étiquette `jour-4` est posée sur ce commit, puis poussée. Deux vérifications, sur `main` : `git merge-base --is-ancestor 71e7214 main`, puis `python3 -m registre verifier`.

### Pourquoi cette étape

- **Le commit noté par le registre doit survivre à la fusion.** Chaque fait garde le commit qui l'a calculé : ici `71e7214`, pour les dix-sept. Une fusion par écrasement (*squash*) remplacerait les commits de la branche par un seul commit nouveau, au même contenu. Le commit noté ne serait alors plus dans l'historique de `main`, et la provenance pointerait dans le vide. Le commit de fusion, lui, a deux parents, et garde l'historique de la branche tel quel (Chacon et Straub, 2014).
- **Une décision d'architecture s'écrit le jour où on la prend.** L'ADR-004 dit pourquoi le texte cite des identifiants, pourquoi R écrit et Python revérifie, et pourquoi le modèle ne voit pas les valeurs. L'ADR-005 répond à la question laissée ouverte par l'atelier 3 bis, et dit ce que la réponse ne couvre pas. Dans trois mois, la question reviendra, et la réponse sera dans le dépôt (Nygard, 2011).
- **Une preuve, ce sont ses propres sorties.** Les preuves d'un ADR recopient ce qui a été observé, pas ce qui était attendu. Sandve et ses coauteurs (2013) demandent, pour chaque résultat, de garder la trace de la façon dont il a été produit, et de relier chaque affirmation d'un texte au résultat qui la fonde. Le registre le fait pour les chiffres d'une note ; les ADR, pour les décisions du projet.

### Comment ça marche

L'étiquette est annotée : `git tag -a` crée un objet qui porte un nom, un message, un auteur et une date, et qui désigne un commit. `git ls-remote --tags origin` l'affiche sur deux lignes : l'objet étiquette, puis, avec `^{}`, le commit qu'il désigne.

`git merge-base --is-ancestor 71e7214 main` réussit si `71e7214` est dans l'historique de `main`. C'est la provenance des faits vérifiée en une commande.

Le contrôle de la clé lit tout l'historique : `git log -p --all` écrit chaque changement de chaque branche, et `grep -cF` compte les lignes qui contiennent la clé, tapée à une invite qui ne l'affiche pas.

### Ce que nous avons observé

- Les deux ADR sont acceptés, avec leurs preuves. Le contrôle de la clé affiche `0`.
- L'étiquette `jour-4` est sur GitHub, et désigne le commit de fusion.
- `71e7214`, le commit des dix-sept faits, est dans l'historique de `main`.
- Sur `main`, le registre dit :

```text
Registre registre/faits.json : 17 faits, schéma valide, version a6398c75004b.
Relations : 7 taux ; 5 recopié(s), compatible(s) avec leurs niveaux ; 1 calculé(s) ; 1 sans opérande (F15).
Fraîcheur : 17 frais, 0 périmé(s).
Diffusion : 17 diffusable, 0 à vérifier, 0 sous secret.
```

### Pièges et bonnes pratiques

- **Fusionner par écrasement, par habitude.** La provenance des dix-sept faits deviendrait introuvable depuis `main`. `git merge-base --is-ancestor` le vérifie.
- **Oublier de pousser l'étiquette.** `git ls-remote --tags origin` le vérifie.
- **Compléter un ADR avec les sorties attendues,** plutôt qu'avec les siennes.

> **À retenir.** La provenance tient tant que le commit noté reste dans l'historique : on fusionne par un commit de fusion, et on le vérifie. Une décision d'architecture s'écrit le jour où on la prend, avec ses preuves et ce qu'elle ne couvre pas.

### Pour vérifier que vous avez compris

1. Après une fusion par écrasement, les fichiers de `main` seraient les mêmes. Pourquoi la provenance des faits deviendrait-elle pourtant introuvable ?
2. Qu'apporte un ADR « accepté », avec ses preuves, par rapport au même texte resté « proposé » ?

### Références

- Chacon, S., et Straub, B. (2014). *Pro Git*, 2e édition. Apress. — **Ce qu'on y apprend :** la fusion et le rebasage, au chapitre 3, puis la fusion par écrasement, au chapitre 5 : ce que devient, dans chaque cas, l'historique d'une branche.
- Nygard, M. (2011). *Documenting Architecture Decisions*. Billet technique, 15 novembre 2011. — **Ce qu'on y apprend :** la forme légère du relevé de décision d'architecture.
- Sandve, G. K., Nekrutenko, A., Taylor, J., et Hovig, E. (2013). *Ten Simple Rules for Reproducible Computational Research*. PLoS Computational Biology, 9(10). — **Ce qu'on y apprend :** garder la trace de la production de chaque résultat, versionner ses scripts, archiver les versions exactes des programmes, et relier chaque affirmation d'un texte au résultat qui la fonde.

## Les décisions de la séance, et la suite

### SQLite pour la sauvegarde du graphe, DuckDB pour les analyses

> **Décision.** La sauvegarde du graphe LangGraph reste dans SQLite ; DuckDB servira à analyser le journal des appels, le registre et les mesures. DuckDB est conçu pour les traitements en masse, pas pour une suite de petites transactions comme les sauvegardes d'un graphe, et un seul processus peut y écrire à la fois. Le connecteur de sauvegarde de LangGraph pour DuckDB n'a plus été publié depuis sa version 2.0.2, en janvier 2025, bien avant les versions de LangGraph que nous utilisons. Et `sqlite3` fait partie de la bibliothèque standard de Python. Chaque outil fait donc ce pour quoi il a été conçu.

### uv pour reconstruire l'environnement

> **Décision.** L'environnement virtuel du laboratoire se reconstruit avec uv : `uv venv .venv`, puis `uv pip sync requirements-fige.txt`. La commande `sync` installe exactement la liste figée, et retire ce qui n'y figure pas : l'environnement reconstruit est celui du jour 3, paquet pour paquet. L'environnement se jette ; la liste figée se garde, et se commite.

### Un banc de couverture à la séance 6

Le harnais est réglé sur une seule publication : les unités qu'il reconnaît, les numéros qu'il tolère, deux relations, deux questions. Une autre EcoDef pourrait contenir des nombres qu'il ne sait pas vérifier. À la séance 6, un banc de couverture mesurera, sur d'autres EcoDef publiques et sans modèle, deux choses : la part des nombres d'un texte que le code sait vérifier, et le nombre de ceux qui passeraient sans contrôle. Pour ce second chiffre, l'objectif est zéro : ce que le code ne sait pas vérifier doit être refusé ou signalé, jamais accepté en silence.

### La séance 5

La prochaine séance traverse les neuf étapes de l'agent, de la question à une note d'une page en `.docx`, chiffres tracés. Elle appellera le vrai modèle. Il dira s'il déclare ses relations de lui-même, et combien de phrases la règle de phrase refuse à tort. La double saisie des relectures reste possible à tout moment : il suffira de réécrire les deux lignes de relecture.

## Annexe A — Les chiffres de la séance

### Mes paris

Écrits avant toute exécution, et commités avec le code R.

<!-- largeurs: 5,41,24,30 -->
| N° | Question | Mon pari | Résultat |
| --- | --- | --- | --- |
| 1 | Les contrôles des trois transcriptions passeront-ils du premier coup ? | Tout passe du premier coup | Perdu : deux écarts, tous deux dans la figure 1 |
| 2 | Recalculée sur 25,1 et 22,9 Md€, l'évolution retrouve-t-elle les 9,4 % publiés ? Entre quelles bornes ? | Bornes de 9,15 et 10,07 % ; 9,61 % sur les valeurs publiées | Gagné : 9,6 % et non 9,4 % ; 9,4 % compatible |
| 3 | Lesquels de F04, F05 et F22 le code peut-il calculer avec un arrondi certain ? | Les trois | Perdu : F22 seul |
| 4 | 90,6 % peut-il être la part de 15,8 Md€ dans 17,7 Md€ ? Quelle est la plus grande part possible ? | Non : 89,8 % au plus | Gagné : 89,80 % ; réponse lisible dans `docs/registre.md` |
| 5 | Que vaut `round(0.25, 1)` en Python, et en R ? | 0,3 et 0,3 | Perdu : 0,2 et 0,2 ; réponse lisible dans `docs/registre.md` |
| 6 | Le premier jet de Q2 : combien d'anomalies, et lesquelles des trois corrections du jour 3 ? | Quatre ; les n° 1 et 2 vues, la n° 3 manquée | Perdu : deux ; les n° 2 et 3 vues, la n° 1 manquée |
| 7 | Combien des vingt-neuf cas de test passeront au premier lancement ? | Tous sauf un | Perdu : les vingt-neuf passent |

### Les intervalles des relations

<!-- largeurs: 24,14,24,38 -->
| Relation | Valeur publiée | Intervalle permis | Verdict |
| --- | --- | --- | --- |
| F05 = evolution(F03, F20) | +9,4 % | 9,15 à 10,07 | compatible ; arrondi incertain, recopié |
| F04 = part(F03, F01) | 82,9 % | 82,54 à 83,14 | compatible ; arrondi incertain, recopié |
| F22 = evolution(F06, F21) | +4,8 % | 4,79 à 4,79 | calculé par le code, arrondi certain |
| F10 = part(F09, F03) | 70,7 % | 70,18 à 70,86 | compatible ; recopié |
| F12 = evolution(F11, F23) | +24,0 % | 23,53 à 25,30 | compatible ; recopié |
| F14 = evolution(F13, F24) | −18,2 % | −21,69 à −17,28 | compatible ; recopié |
| F15 = part(F11, F09), le premier jet de Q2 | 90,6 % | 88,73 à 89,80 | incompatible : relation impossible |

### Les dix-sept faits du registre

<!-- largeurs: 8,62,16,14 -->
| Fait | Ce qu'il mesure | Valeur | Type |
| --- | --- | --- | --- |
| F01 | Paiements à l'ensemble des fournisseurs en 2024 | 30,3 Md€ | direct |
| F03 | Paiements aux fournisseurs résidents en 2024 | 25,1 Md€ | direct |
| F04 | Part des paiements versés aux fournisseurs résidents dans l'ensemble des paiements en 2024 | 82,9 % | direct |
| F05 | Évolution des paiements aux fournisseurs résidents, 2023 à 2024 | +9,4 % | direct |
| F06 | Nombre d'entreprises résidentes fournisseurs en 2024 | 23 451 | direct |
| F09 | Paiements aux entreprises résidentes de l'industrie en 2024 | 17,7 Md€ | direct |
| F10 | Part de l'industrie dans les paiements aux fournisseurs résidents en 2024 | 70,7 % | direct |
| F11 | Paiements aux grandes entreprises privées résidentes en 2024 | 15,8 Md€ | direct |
| F12 | Évolution de ces paiements, 2023 à 2024 | +24,0 % | direct |
| F13 | Paiements aux ETI privées résidentes en 2024 | 3,3 Md€ | direct |
| F14 | Évolution de ces paiements, 2023 à 2024 | −18,2 % | direct |
| F15 | Part des paiements à l'industrie versée aux grandes entreprises, publiques comprises, en 2024 | 90,6 % | direct |
| F20 | Paiements aux fournisseurs résidents en 2023 (révisés) | 22,9 Md€ | direct |
| F21 | Nombre d'entreprises résidentes fournisseurs en 2023 (révisé) | 22 380 | direct |
| F22 | Évolution du nombre d'entreprises résidentes fournisseurs, 2023 à 2024 | +4,8 % | dérivé |
| F23 | Paiements aux grandes entreprises privées résidentes en 2023 | 12,7 Md€ | direct |
| F24 | Paiements aux ETI privées résidentes en 2023 | 4,1 Md€ | direct |

## Annexe B — Incidents, erreurs et correctifs

<!-- largeurs: 12,44,44 -->
| Moment | Ce qui s'est passé | Correctif et conséquence |
| --- | --- | --- |
| Bloc 0 | Commandes lancées dans le dépôt de ce carnet au lieu de celui du laboratoire | Branche créée par erreur supprimée, bon dossier retrouvé ; sans conséquence |
| Bloc 0 | `cd <le chemin affiché>` collé tel quel | Erreur de syntaxe sans effet ; les chevrons marquent un texte à remplacer |
| Bloc 1 | Paris n° 2 et 4 mal formulés : un verbe ambigu, une conclusion sur le mauvais nombre | Reformulés avant d'être figés ; sans conséquence |
| Bloc 2 | Ligne de signature en double dans le commit des données | `git commit --amend`, le commit n'étant pas encore publié |
| Bloc 2 | Qui a transcrit les figures : à préciser dans `donnees/LISEZMOI.md` | « une IA qui lisait les pages du PDF transformées en images » : le type d'erreurs à chercher en dépend |
| Bloc 6 | Double saisie non faite, en fin de séance | Décision consignée dans le journal et le message de commit ; « diffusable » repose sur une relecture visuelle |
| Bloc 9 | L'environnement virtuel manquait sur le service, et LangGraph avec lui | Recréé avec uv depuis `requirements-fige.txt` ; les six comportements du graphe vérifiés |

## Annexe C — Commits de la séance

<!-- largeurs: 10,90 -->
| Bloc | Message |
| --- | --- |
| 0 | `refactor: les nombres d'un texte dans registre/nombres.py, rejeux identiques` |
| 2 | `data: figures 1 à 3 de l'EcoDef n° 273, transcrites puis vérifiées contre le PDF` |
| 3 | `feat: enregistrer_fait() en R, relations, contrôles des figures 1 à 3, faits des questions n° 1 et n° 2 ; mes paris` |
| 3 | `fix: deux écarts de la figure 1 déclarés, relus dans le PDF` |
| 3 | `feat: registre des questions n° 1 et n° 2, à vérifier` |
| 5 | `feat: lecture, relations, rendu et contrôleur du registre en Python` |
| 6 | `feat: faits des questions n° 1 et n° 2 marqués relus, d'après les CSV vérifiés au bloc 2 (sans double saisie)` |
| 6 | `feat: questions n° 1 et n° 2 rendues depuis le registre, dix-sept faits diffusables` |
| — | `docs: journal du jour 4, paris tranchés et relecture (blocs 3 à 6)` |
| — | `docs: « l'IA » au lieu du nom de l'outil, journal et plan du banc` |
| 7 | `docs: q1.R, date de relecture des libellés` |
| 7 | `feat: registre recalculé après la révision, rendus relus à nouveau` |
| 8 | `test: les vingt-neuf cas du registre, et son registre d'essai` |
| 9 | `feat: le graphe écrit des identifiants, le contrôleur du registre vérifie` |
| 9 | `docs: graphe redessiné, avec l'arête valider -.-> verifier` |
| 10 | `docs: clôture du jour 4 (ADR-004 et ADR-005, journal, README)` |
| 10 | `Merge branch 'jour-4' : les commits du jour 4 dans l'historique de main` |

La branche `jour-4` est fusionnée dans `main` par un commit de fusion, et l'étiquette `jour-4` désigne ce commit.

## Annexe D — Glossaire

- **Analyse de mutation** : juger des tests aux fautes semées exprès qu'ils détectent.
- **Arrondi certain** : un calcul sur des valeurs arrondies dont les deux bornes s'écrivent de la même façon à la décimale publiée.
- **Biais d'automatisation** : la tendance de l'humain qui surveille un système automatique à accepter ce qu'il affiche.
- **Champ** : la population et l'objet exacts sur lesquels porte un nombre.
- **Commit de fusion** : un commit à deux parents, qui fait entrer l'historique d'une branche dans celui d'une autre, commits compris.
- **Compatible, incompatible** : un taux publié est compatible avec sa relation si sa valeur, à sa précision près, rencontre l'intervalle du calcul ; sinon il est incompatible, et la relation est impossible.
- **Double saisie** : ressaisir une valeur depuis la source, sans voir la première saisie, puis comparer les deux.
- **Doublure** : un faux composant qui remplace le vrai pendant les tests ; ici, le faux serveur.
- **Écart déclaré** : une incohérence de la source, vue, vérifiée et laissée telle quelle, avec sa justification.
- **Empreinte (SHA-256)** : un résumé de 64 caractères calculé à partir des octets d'un fichier ; un octet changé change l'empreinte.
- **Erreur de contexte** : une phrase qui place un fait juste dans un cadre faux, comme « au sein de ce secteur » pour un fait de tous les secteurs.
- **Étiquette annotée** : un objet git qui porte un nom, un message, un auteur et une date, et qui désigne un commit ; ici, la fin de chaque jour.
- **Fait direct, fait dérivé** : recopié d'une source avec sa précision, ou calculé par le code à partir d'autres faits.
- **Fusion par écrasement** : une fusion qui remplace les commits d'une branche par un seul commit nouveau, au même contenu ; les commits d'origine ne sont pas dans l'historique de la branche d'arrivée.
- **Installation de test** : un état connu, construit pour un test et détruit après ; ici, le registre d'essai.
- **Mention** : la précision de champ que le code écrit après une valeur, à sa première citation.
- **Monde clos** : un texte ne cite que des faits qui existent au registre ; tout le reste est refusé.
- **Oracle** : ce qui permet à un test de savoir ce qu'une sortie devrait être.
- **Périmé** : un fait dont une entrée a changé depuis son calcul.
- **Relation** : le calcul qui définit un taux, `part` ou `evolution`, avec ses deux opérandes.
- **Réusinage** : un changement de structure du code qui ne change pas son comportement.
- **Statut d'un rendu** : à jour, à relire ou à corriger, selon que le gabarit passe encore le contrôleur, et que le registre, le gabarit et le texte sont ceux qu'on a relus.
- **Test de non-régression** : un test qui rejoue une erreur déjà commise, pour qu'elle ne revienne pas sans qu'on le voie.
- **Tests de caractérisation** : des sorties enregistrées qui fixent le comportement d'un code avant qu'on le modifie.
- **Valeurs par défaut sûres** : le principe qui fait refuser tant que rien n'autorise ; ici, un fait naît « à vérifier ».
- **Version du registre** : l'empreinte SHA-256 du fichier du registre ; elle change dès qu'un octet change.

## Annexe E — Corrigé des questions

### Chapitre 1

1. Les rapports des jours 2 et 3 ont été produits avant le déménagement, à partir des mêmes réponses du journal. Si un octet de ces rapports change après le déménagement, c'est qu'une vérification a changé. `git diff --exit-code` ne trouvant aucune différence, le comportement est identique sur tous les cas des deux campagnes : ces rapports servent de tests de caractérisation.
2. La lisibilité de la provenance. Un commit unique mêlerait le déménagement, les données, le code et le graphe ; le commit noté dans chaque fait ne permettrait plus de savoir ce qui l'a calculé, ni de revenir sur une seule étape.

### Chapitre 2

1. Parce que la relation est connue même si un opérande manque : F15 est une part des paiements à l'industrie, F09. La déclarer documente le dénominateur, et interdit à un texte de rapporter F15 à un autre montant. Sans relation, rien n'empêcherait d'écrire que F15 est la part de F11.
2. On calcule l'intervalle de la valeur à partir des bornes des deux montants. Si les deux bornes s'arrondissent pareil à la décimale publiée, le taux peut être recalculé ; sinon, non. Pour 25,1 et 22,9 Md€, l'évolution peut tomber de 9,2 à 10,1 : on ne peut pas la recalculer.

### Chapitre 3

1. La somme compare huit nombres arrondis : sept secteurs et un total. Chacun peut s'écarter de 0,05 de sa vraie valeur, et les écarts peuvent s'ajouter : (7 + 1) × 0,05 = 0,40.
2. En lisant le champ de chaque figure : sa note, son titre, et le champ de ses lignes. La figure 3 couvre toutes les entreprises résidentes, publiques comprises ; les lignes « dont » de la figure 1 ne couvrent que les entreprises privées. Le même mot ne dit rien du champ.

### Chapitre 4

1. Parce que le fait note le commit du script et de ses données. Si une entrée différait du dernier commit, ce commit ne contiendrait pas ce qui a vraiment calculé le fait, et sa provenance serait fausse.
2. Un effectif est un nombre exact : l'évolution calculée à partir de lui est certaine, et un écart au dixième ne peut venir d'un arrondi. Un montant publié au dixième est incertain de 0,05 : l'évolution calculée sur des montants a un intervalle, et un écart au dixième peut y tenir.

### Chapitre 5

1. F22 vient de deux effectifs exacts : son intervalle se réduit à 4,79, et son arrondi au dixième est certain. F05 vient de deux montants arrondis : son intervalle va de 9,15 à 10,07, et son arrondi peut tomber de 9,2 à 10,1. Recalculer F05 publierait un chiffre, 9,6, qui n'est pas celui de la publication.
2. La publication elle-même, qui le dit dans le titre de sa deuxième partie, et la lecture qui l'a inscrit dans `q2.R`. La compatibilité montre seulement que la relation est possible.

### Chapitre 6

1. 0,25 s'écrit exactement en binaire : c'est une vraie moitié, et `round()` l'arrondit au chiffre pair, 0,2. 2,675 n'a pas d'écriture binaire exacte : l'ordinateur stocke 2,67499999…, déjà sous la moitié, d'où 2,67. La première cause est une règle d'arrondi, la seconde une représentation.
2. Un bogue du rendu lui-même, et une retouche faite à la main après coup : par exemple un 25,1 changé en 25,2 dans le texte rendu. Le premier contrôle ne voit que le texte à identifiants.

### Chapitre 7

1. Pour que l'accord porte sur ce qui sera publié. Si la valeur d'un fait change, par une révision de la source ou du script, la relecture faite sur l'ancienne valeur ne vaut plus, et le fait redevient « à vérifier » tout seul.
2. Parce qu'il place F11, un fait de tous les secteurs, « au sein » de l'industrie : c'est une erreur de contexte, qu'aucune règle ne comprend. La mention « (tous secteurs confondus) », écrite par le code juste après la valeur, contredit la phrase sous les yeux de qui relit.

### Chapitre 8

1. Chaque fait garde l'empreinte de ses entrées, dont les scripts qui l'ont calculé. Le commentaire change les octets de `q1.R`, donc son empreinte, et le registre compare des octets : il ne peut pas savoir qu'un commentaire ne calcule rien. Les faits de Q2 ont `q1.R` parmi leurs entrées, puisque `q2.R` lui emprunte F03 : ils sont périmés aussi.
2. Parce que le gabarit passe encore le contrôleur avec le registre recalculé : aucune anomalie, donc rien à corriger. Mais la version du registre a changé depuis le rendu relu, et chaque fait cité a une provenance nouvelle. L'accord portait sur l'ancienne version : il faut relire.

### Chapitre 9

1. Que le contrôleur continuera de refuser cette erreur réelle, pour ses deux mêmes raisons. Si une modification future le laisse passer, le test échoue : c'est un test de non-régression, dont l'oracle est une erreur réellement commise.
2. Pour pouvoir y semer des fautes sans risque, un octet ou un script modifié ; pour qu'ils passent avant même qu'aucun fait ne soit écrit ; et pour que leur résultat ne dépende pas de l'état du vrai registre. C'est une installation de test : un état connu, construit pour le test et détruit après.

### Chapitre 10

1. Parce qu'il ne voit pas le signe de l'évolution : il ne sait pas si elle monte ou si elle descend. Le code écrit le signe avec la valeur, +24,0 % ou −18,2 %, et un mot de sens écrit par le modèle pourrait le contredire. Le contrôleur refuse donc tout mot de sens devant une évolution : c'est l'anomalie `sens_double`.
2. Le nœud `verifier`, c'est-à-dire le contrôleur du registre. La relation déclarée n'avait pas la base que documente le registre, F03 : le dénominateur, examiné en premier, était mauvais. Le modèle pouvait corriger cette anomalie. Le graphe a donc renvoyé le texte à `rediger`, le second jet était juste, et seul son texte rendu est arrivé à `valider`.

### Chapitre 11

1. Parce que chaque fait note un commit précis, `71e7214`, et non un contenu. L'écrasement crée sur `main` un commit nouveau, au même contenu, dont l'historique ne passe pas par les commits de la branche. `71e7214` ne serait l'ancêtre d'aucun commit de `main`, et disparaîtrait pour de bon avec la branche. Le commit de fusion, lui, a deux parents : la branche reste dans l'historique de `main`.
2. Un ADR proposé est une hypothèse. Accepté, avec ses preuves et sa date, il devient une référence : ce qui a été choisi, pourquoi, sur quelles observations, et ce que la décision ne couvre pas. Quand la question reviendra, la réponse sera dans le dépôt.

## Annexe F — Bibliographie

- Barchard, K. A., et Pace, L. A. (2011). *Preventing human error: The impact of data entry methods on data accuracy and statistical results*. Computers in Human Behavior, 27(5), p. 1834–1839. https://doi.org/10.1016/j.chb.2011.04.004
- Barr, E. T., Harman, M., McMinn, P., Shahbaz, M., et Yoo, S. (2015). *The Oracle Problem in Software Testing: A Survey*. IEEE Transactions on Software Engineering, 41(5), p. 507–525. https://doi.org/10.1109/TSE.2014.2372785
- Chacon, S., et Straub, B. (2014). *Pro Git*, 2e édition. Apress. https://git-scm.com/book/fr/v2
- Chambers, C. D. (2013). *Registered Reports: A new publishing initiative at Cortex*. Cortex, 49(3), p. 609–610.
- de Waal, T., Pannekoek, J., et Scholtus, S. (2011). *Handbook of Statistical Data Editing and Imputation*. Wiley. ISBN 978-0-470-54280-4.
- DeMillo, R. A., Lipton, R. J., et Sayward, F. G. (1978). *Hints on Test Data Selection: Help for the Practicing Programmer*. Computer, 11(4), p. 34–41. https://doi.org/10.1109/C-M.1978.218136
- Dijkstra, E. W. (1972). *Notes on Structured Programming*. Dans Dahl, O.-J., Dijkstra, E. W., et Hoare, C. A. R., *Structured Programming*. Academic Press.
- Feathers, M. (2004). *Working Effectively with Legacy Code*. Prentice Hall. ISBN 978-0-13-117705-5.
- Fellegi, I. P., et Holt, D. (1976). *A Systematic Approach to Automatic Edit and Imputation*. Journal of the American Statistical Association, 71(353), p. 17–35.
- Fowler, M. (2018). *Refactoring: Improving the Design of Existing Code*, 2e édition. Addison-Wesley. ISBN 978-0-13-475759-9.
- Gao, L., Madaan, A., Zhou, S., Alon, U., Liu, P., Yang, Y., Callan, J., et Neubig, G. (2023). *PAL: Program-aided Language Models*. Actes d'ICML 2023, PMLR 202, p. 10764–10799. https://proceedings.mlr.press/v202/gao23f.html
- Goldberg, D. (1991). *What Every Computer Scientist Should Know About Floating-Point Arithmetic*. ACM Computing Surveys, 23(1), p. 5–48. https://doi.org/10.1145/103162.103163
- Kung, H. T., et Robinson, J. T. (1981). *On Optimistic Methods for Concurrency Control*. ACM Transactions on Database Systems, 6(2), p. 213–226. https://doi.org/10.1145/319566.319567
- Meszaros, G. (2007). *xUnit Test Patterns: Refactoring Test Code*. Addison-Wesley. ISBN 978-0-13-149505-0.
- Meyer, B. (1992). *Applying « Design by Contract »*. Computer, 25(10), p. 40–51. https://doi.org/10.1109/2.161279
- Mokhov, A., Mitchell, N., et Peyton Jones, S. (2018). *Build Systems à la Carte*. Proceedings of the ACM on Programming Languages, 2(ICFP), article 79. https://doi.org/10.1145/3236774
- Moore, R. E., Kearfott, R. B., et Cloud, M. J. (2009). *Introduction to Interval Analysis*. SIAM. ISBN 978-0-89871-669-6.
- Moreau, L., et Missier, P. (dir.) (2013). *PROV-DM: The PROV Data Model*. Recommandation du W3C, 30 avril 2013. https://www.w3.org/TR/prov-dm/
- Nygard, M. (2011). *Documenting Architecture Decisions*. Billet technique, Cognitect, 15 novembre 2011. https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions
- Parasuraman, R., et Manzey, D. H. (2010). *Complacency and Bias in Human Use of Automation: An Attentional Integration*. Human Factors, 52(3), p. 381–410. https://doi.org/10.1177/0018720810376055
- Parnas, D. L. (1972). *On the Criteria To Be Used in Decomposing Systems into Modules*. Communications of the ACM, 15(12), p. 1053–1058. https://doi.org/10.1145/361598.361623
- Rashkin, H., Nikolaev, V., Lamm, M., Aroyo, L., Collins, M., Das, D., Petrov, S., Tomar, G. S., Turc, I., et Reitter, D. (2023). *Measuring Attribution in Natural Language Generation Models*. Computational Linguistics, 49(4), p. 777–840. https://doi.org/10.1162/coli_a_00486
- Reiter, E., et Dale, R. (2000). *Building Natural Language Generation Systems*. Cambridge University Press.
- Saltzer, J. H., et Schroeder, M. D. (1975). *The Protection of Information in Computer Systems*. Proceedings of the IEEE, 63(9), p. 1278–1308. https://doi.org/10.1109/PROC.1975.9939
- Sandve, G. K., Nekrutenko, A., Taylor, J., et Hovig, E. (2013). *Ten Simple Rules for Reproducible Computational Research*. PLoS Computational Biology, 9(10), e1003285. https://doi.org/10.1371/journal.pcbi.1003285
- Schick, T., Dwivedi-Yu, J., Dessì, R., Raileanu, R., Lomeli, M., Hambro, E., Zettlemoyer, L., Cancedda, N., et Scialom, T. (2023). *Toolformer: Language Models Can Teach Themselves to Use Tools*. Advances in Neural Information Processing Systems 36 (NeurIPS 2023). https://arxiv.org/abs/2302.04761
- Schluntz, E., et Zhang, B. (2024). *Building effective agents*. Anthropic, 19 décembre 2024. https://www.anthropic.com/engineering/building-effective-agents
- Thomson, C., et Reiter, E. (2020). *A Gold Standard Methodology for Evaluating Accuracy in Data-To-Text Systems*. Actes d'INLG 2020, p. 158–168. https://doi.org/10.18653/v1/2020.inlg-1.22
- Thomson, C., Reiter, E., et Sundararajan, B. (2023). *Evaluating factual accuracy in complex data-to-text*. Computer Speech & Language, 80, 101482. https://doi.org/10.1016/j.csl.2023.101482
- Unicode Consortium. *Unicode Technical Standard #35: Unicode Locale Data Markup Language (LDML), Part 3: Numbers*. https://www.unicode.org/reports/tr35/tr35-numbers.html
- White, R., et Gunstone, R. (1992). *Probing Understanding*. Falmer Press.
- Wiseman, S., Shieber, S. M., et Rush, A. M. (2017). *Challenges in Data-to-Document Generation*. Actes d'EMNLP 2017, p. 2253–2263. https://aclanthology.org/D17-1239/
