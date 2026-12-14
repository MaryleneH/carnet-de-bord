---
title: "Séance 3 bis — Harness Engineering"
subtitle: "Du chiffre à la phrase · Atelier du laboratoire"
date: 2026-12-14
toc: true
toc-depth: 2
---

> **En bref.** Dans son brouillon, le modèle a relié deux chiffres exacts de l'EcoDef n° 273 et produit une phrase fausse. Quel composant de mon assistant pouvait s'en apercevoir ? Pour répondre, je remonte de la phrase au calcul. Je dessine le système qui entoure le modèle, je retrouve une partie de ce système dans le carnet lui-même, puis je transforme l'erreur en épreuve que chacun peut rejouer. Ce détour prépare le registre de faits de la séance 4.

## Comment lire ce cours

Ce chapitre prend place entre la [séance 3](/cours/seance-03-cours.md) et la construction du registre. C'est un atelier de conception. Les observations sur le modèle viennent de la séance précédente. Les essais de cette page utilisent un petit programme indépendant. Les changements proposés pour le laboratoire restent à éprouver.

On peut faire tout le parcours avec une feuille de papier. Pour le refaire sur machine, il suffit de Python 3 et du [script de l'atelier](https://github.com/MaryleneH/carnet-de-bord/blob/main/scripts/atelier_03bis.py). Aucune clé, aucune donnée individuelle, aucun accès au serveur de modèles.

**Le geste à répéter.** Avant de lire un résultat, écrivez ce que vous attendez et la raison de votre pari. Si vous vous trompez, gardez les deux lignes. Elles vous diront quelle règle vous prêtiez au programme.

## Le fil rouge

Je voudrais qu'un chargé d'études puisse partir d'une question, constituer un projet de calcul, obtenir des tableaux et des graphiques, faire proposer un texte au modèle, le corriger et décider de sa diffusion. Si une source est révisée le lendemain, il doit pouvoir retrouver les phrases et les figures touchées.

À la séance 3, je n'avais encore qu'une fiche et un paragraphe. C'est assez pour rencontrer le problème à petite échelle.

**Question de départ.** « Si je développe déjà un banc de fiabilité, une enveloppe d'appel et un graphe qui rédige, est-ce que je suis en train de construire un *harness* ? »

Gardez la question ouverte jusqu'au chapitre 2. Commencez par essayer de prendre en défaut le paragraphe.

## Plan du cours

<!-- largeurs: 10,34,56 -->
| N° | Étape | Question |
| --- | --- | --- |
| 1 | [Lire comme un statisticien](#chapitre-1) | Quel mot engage le calcul ? |
| 2 | [Délimiter le harness](#chapitre-2) | Qui décide de la prochaine action ? |
| 3 | [Lire du code ailleurs](#chapitre-3) | Quelle idée emprunter à chaque outil ? |
| 4 | [Faire échouer une phrase](#chapitre-4) | Comment contrôler une relation avant le rendu ? |
| 5 | [Dessiner la production](#chapitre-5) | Que partage le texte avec le graphique ? |
| 6 | [Changer la source](#chapitre-6) | Que faut-il refaire, et qui peut donner son accord ? |
| 7 | [Fiche bilan](#chapitre-7) | Que transmettre à la séance suivante ? |

Le [glossaire](#annexe-a), la [décision à discuter](#annexe-b), le [corrigé](#annexe-c) et les [lectures](#annexe-d) ferment l'atelier.

## Chapitre 1 — Le mot qui engage le calcul

### Ce que nous avons fait

Reprenons le [premier texte de Q2](/cours/seance-03-cours.md#chapitre-12). C'est le brouillon de l'assistant qui contient l'erreur. Le modèle parle de l'industrie. Il écrit que les paiements aux grandes entreprises privées résidentes « atteignent 15,8 Md€ [F11] […] et constituent 90,6 % [F15] des paiements à l'industrie ».

Cachez les chiffres. Il reste « les paiements […] constituent […] des paiements à l'industrie ». **Quel calcul le verbe « constituent » vous autorise-t-il à faire ?** Écrivez le numérateur et le dénominateur en toutes lettres.

### Pourquoi cette étape

Le vérificateur de la séance 3 contrôle notamment les valeurs et leurs références. Les identifiants existent. Les deux valeurs sont fidèles à la fiche. Pour trouver le défaut, il faut vérifier une troisième chose, la relation que le verbe vient d'établir.

### Comment ça marche

On repart des libellés de la [fiche vérifiée, annexe A de la séance 3](/cours/seance-03-cours.md#annexe-a). Toutes les lignes concernent 2024.

<!-- largeurs: 14,56,30 -->
| Fait | Ce qu'on mesure | Où le lire dans l'EcoDef |
| --- | --- | --- |
| `F11` | Paiements aux grandes entreprises **privées résidentes, tous secteurs** confondus | 15,8 Md€, figure 1 |
| `F09` | Paiements aux entreprises résidentes de **l'industrie** | 17,7 Md€, figure 2 |
| `F15` | Part des paiements à l'industrie versée aux **grandes entreprises**, publiques comprises | 90,6 %, figure 3 |

Le numérateur recherché est le montant versé aux grandes entreprises résidentes **de l'industrie, publiques comprises**. Pour le fabriquer à partir de `F11`, il faudrait enlever les autres secteurs et réintégrer certaines entreprises publiques. La fiche ne donne pas cette décomposition.

### Ce que nous avons observé

On peut même mettre la phrase à l'épreuve par un calcul. À l'arrondi au dixième près, le rapport le plus élevé que l'on puisse tirer des montants affichés est majoré par :

$$100 \times \frac{15{,}85}{17{,}65} \simeq 89{,}80 \,\%.$$

La borne basse du pourcentage publié est 90,55 %. Les intervalles sont disjoints. Même en choisissant les arrondis les plus favorables, la phrase ne tient pas. La [réconciliation par les figures](/cours/seance-03-cours.md#chapitre-3) explique pourquoi.

> **Attention.** Deux intervalles qui se recouvrent disent seulement que les arrondis peuvent expliquer l'écart. Ils ne prouvent jamais que les populations coïncident.

### La question à se poser

Peut-on garder les deux chiffres ? Oui. Voici une rédaction possible, avec les champs explicites.

> En 2024, les grandes entreprises reçoivent 90,6 % des paiements à l'industrie. Tous secteurs confondus, les paiements aux grandes entreprises privées résidentes s'élèvent à 15,8 Md€.

La relecture porte désormais sur la pertinence de juxtaposer ces deux constats pour répondre à la question posée. On peut préférer retirer la seconde phrase.

### Pour vérifier que vous avez compris

1. Si le quotient donnait exactement 90,6 %, accepteriez-vous la phrase initiale ?
2. Un contrôleur qui interdirait toujours la présence de `F11` et `F15` dans le même paragraphe ferait-il mieux ?

**À lire.** [Thomson et Reiter](#annexe-d) distinguent notamment les erreurs de valeur et les erreurs de contexte. Essayez de classer l'erreur avant de consulter leur typologie.

## Chapitre 2 — Dessiner ce qui entoure le modèle

### Ce que nous avons fait

Sur une feuille, écrivez `rediger` au milieu. À gauche, notez ce qu'il faut lui donner. À droite, ce qui doit arriver à son texte avant qu'une personne puisse l'accepter. Sous la feuille, notez ce qui doit survivre si l'ordinateur s'arrête.

Comparez avec le [graphe de la séance 3](/cours/seance-03-cours.md#chapitre-10).

```text
Question et faits
       │
       ▼
    rediger ◀──── remarques
       │              ▲
       ▼              │
    verifier ─────────┤ correction automatique bornée
       │              │
       ▼              │
    valider ──────────┘ correction demandée à la lecture
       │
       ▼
  Texte accepté
```

Il manque encore deux éléments sur ce dessin. `llm.py` conserve la trace des appels et sait les rejouer. La sauvegarde SQLite de LangGraph conserve l'état du travail. Le premier sait ce que le modèle a répondu. La seconde sait à quelle étape reprendre.

### Pourquoi cette étape

> **Définition.** Dans ce cours, j'appelle *harness* le dispositif logiciel qui prépare ce que le modèle voit, détermine quelles actions il peut proposer ou exécuter, conserve l'état du travail et contrôle ce qui est accepté. Le *Harness Engineering* consiste à concevoir ces mécanismes, à les éprouver et à les modifier à partir des erreurs observées.

Je reprends ici le geste proposé par [Vivek Trivedy](#annexe-d) dans la veille du carnet. Décrire le comportement que l'on veut obtenir, puis chercher ce qui le rend possible. Ainsi, le modèle peut écrire « constituent ». C'est à nous de décider si la forme de sa réponse nous permet de voir ce qu'il vient d'affirmer. Cette décision relève de l'architecture.

### Comment ça marche

Posons une question précise à chaque terme. On peut les distinguer même s'ils vivent dans un seul programme.

<!-- largeurs: 25,34,41 -->
| Terme | Question | Dans le laboratoire |
| --- | --- | --- |
| Modèle | Qui propose la suite du texte ? | Le modèle servi sur le SSP Cloud |
| Contexte | Que voit-il à cet appel ? | La question, les faits utiles, les consignes, les remarques |
| Outil | Quelle opération peut-on appeler ? | Lire une fiche ou exécuter un calcul autorisé |
| Environnement | Où s'exécute le code, avec quels droits ? | Processus, fichiers, dépendances et accès accordés |
| Flux de travail | Quel chemin suit la tâche ? | Rédiger, vérifier, soumettre à la lecture, reprendre ou terminer |
| Orchestrateur | Qui fait avancer le travail ? | Le moteur LangGraph exécute les transitions écrites dans le graphe |
| Agent | Qui choisit la prochaine opération ? | Si le modèle peut choisir de consulter une autre source, ce choix lui est délégué |
| Harness | Qui encadre ces choix et en conserve les preuves ? | L'ensemble des mécanismes précédents, avec les contrôles et les décisions |

**La question posée pendant la préparation.** « Est-ce que je construis déjà un harness ? »

Oui. Suivez deux exécutions. Dans le **banc d'évaluation**, on soumet des épreuves répétées au modèle pour décider si on lui confie une tâche. Dans le **dispositif de production**, on prépare un texte déterminé pour une personne qui doit pouvoir le vérifier. Les deux utilisent l'enveloppe d'appel. Ils diffèrent par la décision finale. Le résultat du banc éclaire un choix d'architecture. La validation concerne une version précise d'une étude.

### Ce que nous avons observé

Dans le graphe existant, le modèle propose un texte. Le programme choisit la suite. Lorsque les reprises automatiques sont épuisées, les anomalies sont montrées à la personne chargée de relire. Le code refuse encore l'acceptation si des anomalies subsistent. On peut donc construire un harness utile avec un flux de travail très dirigé.

> **À retenir.** Pour retrouver le harness dans un projet, choisissez une action et demandez ce qui la déclenche, ce qui peut l'empêcher et ce qui restera après son exécution.

### Pour vérifier que vous avez compris

1. Si le modèle est remplacé par le faux serveur de la séance 2, que peut-on encore tester ?
2. La sauvegarde du graphe suffit-elle pour éviter de payer deux fois un appel si le processus s'arrête juste après la réponse ?

**À lire.** [Schluntz et Zhang](#annexe-d) proposent de repérer qui choisit le chemin d'exécution. Le [cas de panne rejoué](/cours/seance-03-cours.md#chapitre-12) permet de situer les deux mémoires sur notre dessin.

## Chapitre 3 — Lire cinq projets à partir d'une même question

### Ce que nous avons fait

Je pars d'un problème concret. Demain, je veux changer le modèle qui rédige le texte. Quels composants dois-je réévaluer ? Lesquels devraient continuer à fonctionner ?

Pour chaque dépôt, ouvrez le lien et cherchez un seul mécanisme. Les liens pointent sur des branches vivantes. Les noms de fonctions permettent de retrouver les passages si les lignes se déplacent.

### Pourquoi cette étape

Une bibliothèque peut rendre un service précis sans imposer l'organisation de tout le projet. Même si je n'installe rien, je peux reprendre une manière de séparer les responsabilités.

### Comment ça marche

**1. Onyxia Agent Bench.** Dans [`run_cell`](https://github.com/micedre/onyxia-agent-bench/blob/main/bench/runner.py#L203-L222), repérez `driver.run` puis `grade_run`. La première fonction fait produire une réponse. La seconde la note. Cherchez ensuite `aggregate`. Elle prend plusieurs observations. Dans mon cas, je voudrais pouvoir soumettre à un nouveau contrôleur les textes déjà conservés, puis comparer ses verdicts à ceux de la relecture.

**2. OpenCode.** Dans la [présentation des agents](https://github.com/anomalyco/opencode/blob/dev/README.md#agents), comparez `plan` et `build`. Lequel peut modifier les fichiers par défaut ? Dans une étude, proposer une correction de script et l'appliquer au traitement de référence sont deux opérations à autoriser séparément.

**3. Codex.** Les [instructions de projet](https://github.com/openai/codex/blob/main/docs/agents_md.md) et les [règles d'exécution et d'approbation](https://github.com/openai/codex/blob/main/docs/sandbox.md) répondent à deux questions différentes. Écrire « ne publie jamais » dans des instructions aide le modèle à se comporter. Retirer au processus de rédaction le droit d'écrire sur le serveur de diffusion rend la règle applicable même en cas d'erreur.

**4. LangGraph.** Cherchez [`interrupt`](https://github.com/langchain-ai/langgraph/blob/main/libs/langgraph/langgraph/types.py#L976). Le nœud qui reprend après une interruption redémarre du début. Entourez sur votre dessin une opération qui aurait un effet en double si on la plaçait avant la pause. La mise en ligne en serait une.

**5. targets.** Lisez les premières lignes de [`tar_make`](https://github.com/ropensci/targets/blob/main/R/tar_make.R). Pour produire un graphique, le problème est de savoir de quel tableau il dépend et si ce tableau a changé. L'outil R gère ce genre de dépendances. On peut conserver dans le graphe de rédaction les reprises et les décisions humaines, et confier à un pipeline de calcul la mise à jour des résultats.

### Ce que nous avons observé dans le carnet

Le carnet possède déjà un mécanisme qui mérite d'être repris. Ouvrez [`data/seances.yml`](https://github.com/MaryleneH/carnet-de-bord/blob/main/data/seances.yml) et cherchez `{essais-cas-ecodef}`. Retrouvez la mesure dans [`data/mesures.yml`](https://github.com/MaryleneH/carnet-de-bord/blob/main/data/mesures.yml). Suivez maintenant son trajet.

- Dans [`R/valider.R`](https://github.com/MaryleneH/carnet-de-bord/blob/main/R/valider.R), `chiffre_hors_registre` repère les chiffres saisis directement dans les textes de séance, avec des exceptions explicites. `valider_seances` repère les références inconnues.
- Dans [`R/pages.R`](https://github.com/MaryleneH/carnet-de-bord/blob/main/R/pages.R), `remplacer_references` retrouve la valeur et la met en forme.

Faites une expérience de pensée. Intervertissez deux identifiants valides. Le premier contrôle ne trouve aucun chiffre écrit en dur. Le second retrouve les deux références. Et la phrase peut avoir changé de sens. Nous venons de retrouver Q2 sans avoir appelé de modèle.

> **Attention.** Le carnet publie automatiquement ses pages après les tests sur la branche principale. Pour une étude, il faut définir séparément qui autorise la diffusion de la version relue.

### Pour vérifier que vous avez compris

1. Vous améliorez le contrôleur. Dans quels cas pouvez-vous réutiliser les anciens textes, et dans quel cas faut-il une nouvelle génération ?
2. La charte graphique change. Quelle dépendance faudrait-il éviter de créer pour ne pas solliciter de nouveau le modèle ?

**À lire.** [Parnas](#annexe-d) propose de découper un système selon les décisions susceptibles de changer. C'est le critère utilisé ici pour faire nos emprunts.

## Chapitre 4 — Transformer Q2 en test sans modèle

### Ce que nous allons faire

Nous allons remplacer le modèle par trois identifiants saisis à la main. C'est volontaire. Nous voulons savoir si, **même quand la proposition est fausse**, le reste du système prend la bonne décision. Cette fois, la chose à éprouver est le contrôleur.

### Pourquoi cette étape

Imaginez deux versions de l'assistant. Dans la première, le modèle livre une phrase. Le vérificateur doit deviner quel montant est le sujet de « constituent ». Dans la seconde, le modèle propose d'abord une opération et ses arguments. Le code sait exactement quelle relation lui est soumise.

> **Définition.** Un contrat d'interface décrit ce qu'un composant accepte, ce qu'il rend et ce qu'il fait si l'entrée est invalide. On peut le tester sans connaître la manière dont ce composant est construit.

Pour l'atelier, notre contrat tient en une opération. `part(numérateur, dénominateur, part_publiée)` demande si le premier montant est bien la partie du second que désigne le pourcentage cité. Les trois arguments sont des identifiants. Le modèle ne choisit aucune valeur.

### Comment ça marche

**Premier geste. Choisir un témoin que l'on sait juste.** L'industrie représente une part des paiements aux fournisseurs résidents. Voici les rôles lus dans la [fiche de la séance 3](/cours/seance-03-cours.md#annexe-a).

<!-- largeurs: 21,39,40 -->
| Part | Numérateur | Dénominateur |
| --- | --- | --- |
| `F04` | `F03`, paiements aux résidents | `F01`, ensemble des paiements |
| `F10` | `F09`, paiements à l'industrie résidente | `F03`, paiements aux résidents |
| `F15` | Montant absent de la fiche | `F09`, paiements à l'industrie résidente |

Pour `F15`, une part est publiée, mais le montant précis qui lui correspond n'a pas d'identifiant dans notre fiche. Nous pouvons citer la part seule avec son libellé et sa source. Nous ne savons pas lui associer un montant de cette fiche.

**Deuxième geste. Écrire la règle sans modèle.** Voici le cœur du [programme](https://github.com/MaryleneH/carnet-de-bord/blob/main/scripts/atelier_03bis.py).

```python
MONTANTS = {"F01", "F03", "F09", "F11"}
# Part publiée -> (numérateur, dénominateur). None = montant absent de la fiche.
PARTS = {"F04": ("F03", "F01"), "F10": ("F09", "F03"), "F15": (None, "F09")}


def verifier(numerateur, denominateur, part):
    """Peut-on présenter ce montant comme le numérateur de cette part ?"""
    if part not in PARTS or not {numerateur, denominateur} <= MONTANTS:
        return "fait inconnu ou rôle incorrect"
    attendu, base = PARTS[part]
    if denominateur != base:
        return "mauvais dénominateur"
    if attendu is None:
        return "numérateur non documenté"
    if numerateur != attendu:
        return "mauvais numérateur"
    return "relation documentée"
```

Le signe `<=` entre deux ensembles se lit « est inclus dans ». Il vérifie que les deux premiers identifiants figurent parmi les montants. Le dictionnaire `PARTS` nous donne ensuite, pour la part choisie, les deux identifiants attendus. `None` signifie qu'un lien manque. Le remplacer par zéro transformerait une absence d'information en observation.

**Troisième geste. Faire le pari.** Choisissez le verdict de chaque ligne avant d'ouvrir le corrigé.

<!-- largeurs: 18,39,43 -->
| Essai | Proposition | Que change-t-on ? |
| --- | --- | --- |
| A | `F09 F03 F10` | Témoin |
| B | `F09 F01 F10` | Uniquement le dénominateur |
| C | `F11 F09 F15` | Relation affirmée dans Q2 |
| D | `F11 F03 F10` | Uniquement le numérateur du témoin |
| E | `F10 F03 F09` | Inversion du montant et de la part |

<details>
<summary>Voir les verdicts après avoir fait le pari</summary>

- **A.** Relation documentée. La base et le montant correspondent à la définition de `F10`.
- **B.** Mauvais dénominateur. Les mêmes euros sont rapportés à tous les fournisseurs.
- **C.** Numérateur non documenté. Le programme bloque le rapprochement. La lecture des figures au chapitre 1 explique en quoi ce rapprochement est faux.
- **D.** Mauvais numérateur. `F11` est bien un montant, mais le montant de l'industrie attendu pour `F10` est `F09`.
- **E.** Rôle incorrect. La proposition met un pourcentage à la place d'un montant.

</details>

**Quatrième geste. Rejouer.** Depuis la racine d'une copie du carnet, lancez les commandes suivantes. Si vous avez téléchargé uniquement le script, remplacez `scripts/atelier_03bis.py` par `atelier_03bis.py`.

```bash
python3 scripts/atelier_03bis.py --tester F09 F03 F10
python3 scripts/atelier_03bis.py --tester F11 F09 F15
python3 scripts/atelier_03bis.py
```

### Ce que nous avons observé

La dernière commande compare chaque verdict au résultat attendu, avec un accord simulé pour les derniers cas. Elle s'arrête en erreur en cas de différence.

```text
Témoin → à relire
Q2 → à corriger — numérateur non documenté
Autre base → à corriger — mauvais dénominateur
Après accord → accord valable pour cet exemple
Source révisée → à relire
Autre phrase → à relire
```

Pourquoi la première commande répond-elle « relation documentée » alors que la dernière dit « à relire » pour le même témoin ? `verifier` juge la relation. `orienter` décide de l'étape suivante. Une relation documentée peut être utilisée dans une phrase confuse ou hors sujet.

### Pièges et bonnes pratiques

**Le test contiendrait-il la réponse ?** Oui, les relations admises sont inscrites à la main pour l'exercice. Nous prouvons que le programme applique un contrat donné. Si la table de référence est fausse, le programme peut approuver une erreur. La séance 4 devra rattacher ces relations aux définitions et au calcul.

**Où la phrase pourrait-elle redevenir fausse ?** Après le contrôle, si l'on autorise le modèle à réécrire librement la relation. Pour une part, un gabarit peut produire la proposition quantitative depuis le triplet vérifié. Toute retouche ultérieure doit repasser devant le contrôleur et la personne qui relit.

> **À retenir.** Le programme ne comprend pas une phrase libre. Il sait examiner une affirmation exprimée dans le petit langage que nous avons choisi. Une opération inconnue doit rester visible pour la personne qui relit.

### Pour vérifier que vous avez compris

1. Supprimez sur le papier le contrôle du dénominateur. Quel essai change de verdict ? Quel problème aurait-on si tous les exemples étaient des erreurs ?
2. Un modèle propose de calculer le montant absent en multipliant `F15` par `F09`. À quelles conditions pourrait-on publier le résultat ?

**À lire.** Les [six vérifications de la séance 3](/cours/seance-03-cours.md#chapitre-2) donnent un point de comparaison. Repérez celle qui s'approche le plus de notre exercice, puis écrivez ce qui lui manque.

## Chapitre 5 — Du projet de calcul à la page illustrée

### Ce que nous avons fait

Dessinons la cible en partant du lecteur. Il regarde un graphique et lit que l'industrie reçoit une certaine part des paiements aux fournisseurs résidents. Il doit pouvoir poser le doigt sur le point du graphique, sur le nombre dans la phrase et sur la ligne de calcul qui les justifie.

### Pourquoi cette étape

Si la rédaction recalcule une variation et si le graphique la calcule une seconde fois, on obtient deux règles d'arrondi à maintenir et deux occasions de changer de champ. Une valeur publiée doit pouvoir être suivie jusque dans ses différents usages.

### Comment ça marche

Voici l'architecture **proposée**. La partie qui va de la fiche au texte relu existe déjà sous une forme réduite. Le calcul du registre, la production graphique et la diffusion de l'étude restent à construire.

```text
Question et champ approuvés
            │
Projet de calcul versionné
            │
Données datées + traitement relu
            │
Registre de faits et de relations
            │
      ┌─────┴──────────────┐
      ▼                    ▼
Proposition du modèle   Table de tracé
      │                    │
Contrôle puis rendu     Figure et tableau
      └─────┬──────────────┘
            ▼
 Épreuve de la publication
            │
 Contrôles et relecture
            │
 Accord sur cette version
            │
 Diffusion et archivage
```

Le dessin montre les objets produits. Le harness intervient sur chaque flèche. Par exemple, il choisit les faits que le modèle peut lire, refuse un triplet inconnu, mémorise le motif et présente la version corrigée à la relecture.

#### Préparer un nouveau projet

Je voudrais décrire une étude une fois. Le gabarit pourrait créer le dépôt de code, les dossiers R, les tests, le fichier qui fixe les versions des bibliothèques et la maquette de la note. Les données restent dans un espace autorisé. Le dépôt contient la façon de les retrouver et de les traiter, dans les limites de diffusion de ces renseignements.

Un service sur Onyxia peut fournir l'environnement de travail. Un dépôt Git conserve le code. Un espace de stockage conserve les versions de données et les sorties qui lui sont destinées. Le site de diffusion reçoit seulement ce qui a été approuvé. Héberger l'environnement de calcul et héberger le document final sont deux décisions différentes.

#### Peut-on faire écrire du code au modèle ?

En développement, je peux lui demander une fonction R, lire la modification proposée, puis la tester sur un exemple dont je connais la réponse. En production, je veux pouvoir désigner la version revue de la fonction et les paramètres choisis. Le lancement suivant reprend cette version. C'est ainsi que la génération du projet peut coexister avec l'objectif de la séance 9, « Calculer sans laisser le modèle coder ».

#### Donner un contrat à chaque passage

<!-- largeurs: 23,39,38 -->
| Passage | Ce qui circule | Ce qui arrête le passage |
| --- | --- | --- |
| Cadrage → calcul | Population, période, source, définition et règle d'arrondi approuvées | Une population reste ambiguë |
| Calcul → registre | Identifiant, valeur, unité, champ, période, version de source et référence du calcul | Test de calcul en échec ou résultat non diffusable |
| Registre → rédaction | Faits autorisés, définitions utiles et relations documentées | Fait sans source ou non autorisé pour cet usage |
| Rédaction → rendu | Proposition structurée et identifiants | Relation absente ou unité incompatible |
| Registre → figure | Table de tracé avec identifiants, séries, périodes et unités | Champ différent de celui de la légende |
| Épreuve → diffusion | Fichier relu, empreinte, contrôles et décision explicite | Document modifié ou accord absent |

L'empreinte est un résumé calculé à partir du contenu. Elle aide à détecter une modification. La décision signée ou consignée par la personne habilitée apporte une autre information, celle de l'autorisation.

### Ce que nous avons observé

Suivons `F10`. Il vaut 70,7 % dans la fiche. En divisant les montants affichés, 17,7 par 25,1, on obtient environ 70,5 %. Le [calcul par intervalles](/cours/seance-03-cours.md#chapitre-3) montre que cet écart est compatible avec les arrondis.

Pour reproduire la publication à partir de la seule fiche, la phrase et le graphique reprendront tous deux `F10`. Si nous obtenons les données de calcul, nous pourrons vérifier la part avant arrondi, conserver sa précision et définir comment l'afficher. D'ici là, la provenance de `F10` reste « valeur publiée », même si un script a automatisé la lecture de la fiche.

> **Attention.** Lire une publication avec du code et reproduire son calcul à partir des données sources correspondent à deux niveaux de preuve. Le registre doit permettre de les distinguer.

### Pour vérifier que vous avez compris

1. Une figure affiche 70,5 % et le texte 70,7 %. Quel objet examiner avant de demander au modèle de réécrire ?
2. Le modèle propose un nouveau filtre R sur les entreprises résidentes. À quelle condition doit-il entrer dans le calcul de production ?

**À lire.** La [carte d'architecture du laboratoire](https://github.com/MaryleneH/carnet-de-bord/blob/main/docs/atelier-03bis/ARCHITECTURE.md) reprend les interfaces sous une forme à annoter. La [documentation de targets](https://books.ropensci.org/targets/) aide à distinguer dépendances de calcul et décisions de lecture.

## Chapitre 6 — Le lendemain de la relecture

### Ce que nous allons faire

Le chargé d'études a accepté l'épreuve. Le lendemain, la source est révisée. L'arrondi à une décimale donne toujours le même nombre. Je voudrais pouvoir répondre à deux questions. Puis-je réutiliser le brouillon ? Puis-je diffuser le fichier avec l'accord de la veille ?

### Pourquoi cette étape

L'identité de la phrase, la validité du calcul et la portée de l'accord sont trois propriétés différentes. Un texte peut rester utile alors que les preuves sur lesquelles reposait l'accord ont changé.

### Comment ça marche

Regardez `orienter` dans le programme de l'atelier. L'accord simulé désigne un couple, la proposition et la version du registre. On commence toujours par vérifier la proposition. Ensuite, le programme compare le couple à celui qui a été approuvé.

```python
def orienter(proposition, version, accord=None):
    """Un accord simulé désigne le couple (proposition, version du registre)."""
    motif = verifier(*proposition)
    if motif != "relation documentée":
        return "à corriger — " + motif
    if accord != (proposition, version):
        return "à relire"
    return "accord valable pour cet exemple"
```

Pour une étude réelle, ce couple serait trop pauvre. Deux rédactions différentes peuvent exprimer la même relation, et une légende peut changer à texte inchangé. Je propose de conserver avec la décision l'empreinte du registre, celle du document effectivement relu, figures comprises, et la référence des contrôles. Il faudra aussi consigner qui a décidé, quand et avec quelle habilitation.

### Ce que nous avons observé

Dans le script, remplacez `"v2"` par `"v1"` dans le cas « Source révisée », sur une copie de travail. Ne modifiez surtout pas le verdict attendu. Le programme s'arrête. Vous venez d'enlever au contrôleur le seul renseignement qui lui permettait de voir le changement de source. Rétablissez la version initiale du script et relancez-le.

> **Définition.** Un test de non-régression conserve une exigence sous une forme que l'on peut vérifier à nouveau après une modification. Ici, réutiliser un ancien accord sur une source révisée doit provoquer un échec du test.

### La question à se poser

Que doit faire le système si le modèle tombe en panne entre les deux éditions ? Les données et le code permettent toujours de recalculer la table et la figure. Le journal permet de retrouver le texte qui avait été proposé. Il faut encore en vérifier la validité sur la nouvelle source. Un chargé d'études peut le reprendre et le corriger lui-même.

### Pièges et bonnes pratiques

- **Garder les retouches humaines.** Si une nouvelle génération est nécessaire, présenter la différence entre les versions avant de remplacer un paragraphe corrigé.
- **Préciser la portée d'un refus.** Refuser le triplet de Q2, conserver la possibilité de citer `F15` seul et expliquer pourquoi.
- **Séparer les décisions.** Dans le graphe actuel, `valider` accepte un texte. Donner un bon à publier pour une épreuve complète exige une décision distincte dans l'architecture proposée.
- **Maintenir la confidentialité.** Un journal d'appels peut contenir tout ce qui a été transmis au modèle. Les droits d'accès, la durée de conservation et ce qui peut être rejoué ou diffusé se décident avant le premier appel.

### Pour vérifier que vous avez compris

1. La source et le texte sont inchangés. Quelqu'un a remplacé le titre du graphique après relecture. Le programme de l'atelier le voit-il ?
2. Un modèle est mis à jour. Pour comparer ses rédactions à celles du précédent, faut-il rejouer les anciennes réponses ou lancer une nouvelle campagne ?

**À lire.** La [persistance de LangGraph](https://docs.langchain.com/oss/python/langgraph/persistence) explique ce que conserve une sauvegarde. Cherchez ce qu'il resterait à ajouter pour documenter un bon à publier.

## Chapitre 7 — Fiche bilan

### Ce que produit cet atelier

- Un [dessin du système et de ses interfaces](https://github.com/MaryleneH/carnet-de-bord/blob/main/docs/atelier-03bis/ARCHITECTURE.md).
- Un [programme autonome](https://github.com/MaryleneH/carnet-de-bord/blob/main/scripts/atelier_03bis.py) qui donne un verdict et le compare à une attente explicite.
- Une [décision d'architecture en discussion](https://github.com/MaryleneH/carnet-de-bord/blob/main/docs/atelier-03bis/adr-relations.md), à éprouver au prochain atelier de calcul.

Ces documents sont des supports du carnet. Ils ne modifient ni le graphe ni les décisions déjà prises dans le laboratoire.

### Ce que je veux pouvoir expliquer sans mes notes

- [ ] Dessiner le trajet de `F10` du calcul au graphique et au texte.
- [ ] Montrer ce que le journal conserve et ce que sauvegarde LangGraph.
- [ ] Prédire le verdict pour une relation plausible mais non documentée.
- [ ] Expliquer pourquoi le contrôle peut laisser passer deux phrases séparées tout en bloquant le rapprochement de Q2.
- [ ] Distinguer une validation de texte et un accord de diffusion.

### Le passage à la séance 4

Je commencerai par une seule part. Je choisirai une petite table de données publiques ou fictives dont je peux refaire le calcul à la main. Le script produira les deux montants, la part et le lien entre eux. À partir de ces mêmes résultats, je demanderai une phrase à trous et une table de tracé. Je changerai ensuite un seul dénominateur.

**Critère de fin proposé.** La relation correcte se rend avec les unités prévues. La relation modifiée est refusée avec un motif vérifiable. Le texte et la figure désignent la même version des résultats. Aucune reprise d'un ancien accord ne suffit à approuver la nouvelle version. Le jalon suivant reste la note d'une page.

## Annexe A — Glossaire

**Champ.** Ensemble des observations auxquelles un résultat s'applique. Le secteur et le caractère public ou privé d'une entreprise peuvent changer ce champ.

**Contrat.** Entrée attendue, sortie promise et réponse explicite aux cas que le composant ne sait pas traiter.

**État.** Informations dont le programme a besoin pour continuer. Un état peut contenir un brouillon, une anomalie et une décision en attente.

**Gabarit.** Structure à réutiliser. Il peut s'agir d'un projet R à initialiser ou d'une phrase dont le programme renseigne les valeurs.

**Harness.** Ensemble des mécanismes qui organisent et contrôlent l'exécution autour d'un modèle ou d'un autre système. On précisera toujours l'usage, évaluation ou production.

**Orchestration.** Choix et exécution de l'étape suivante selon l'état, les règles et les décisions reçues.

**Provenance.** Informations permettant de remonter d'un résultat à la source, à sa version et aux transformations appliquées.

**Registre de faits.** Ensemble de résultats identifiés et documentés. Pour l'atelier, on lui adjoint une table de relations entre faits.

**Témoin.** Cas de référence dont on connaît à l'avance le verdict attendu. Un témoin accepté permet de déceler un programme qui refuse tout.

## Annexe B — La décision à discuter

Dans la séance 2, un ADR servait à conserver le problème, la décision, les preuves et les conditions de réexamen. Voici la proposition de cet atelier.

**Question.** Pour une part, à quel endroit faut-il faire préciser le numérateur et la base ?

**Proposition.** Demander les identifiants avant de rendre la proposition quantitative. Le contrôleur vérifie la relation dans le registre. Il conserve son verdict et son motif. Le chargé d'études juge la formulation, la pertinence et les réserves à apporter.

**Coût.** Il faut préparer les relations autorisées et traiter explicitement les cas où l'un des montants manque. Le langage des opérations sera plus étroit que celui d'un texte libre.

**Ce qui me ferait revoir ce choix.** Si des formulations correctes sont systématiquement bloquées, classer les refus, relire les définitions et enrichir le contrat sur des exemples distincts de Q2. Si une relation fausse atteint l'épreuve malgré un contrôle favorable, examiner le rendu et les phrases de liaison.

[Lire la proposition complète et ses cas d'acceptation](https://github.com/MaryleneH/carnet-de-bord/blob/main/docs/atelier-03bis/adr-relations.md).

## Annexe C — Corrigé des questions

### Chapitre 1

1. Non. Un quotient identique peut être une coïncidence. Il faut établir le champ du numérateur et du dénominateur avec les libellés, les figures ou le code.
2. Non. Ce serait un faux positif pour deux constats indépendants. La règle doit porter sur la relation revendiquée.

### Chapitre 2

1. Le faux serveur permet d'éprouver les transitions du graphe, les refus, le journal, le rendu et le chemin de correction. Il ne permet pas de mesurer la fidélité rédactionnelle du modèle réel.
2. Non. Entre la réponse et la sauvegarde suivante, le nœud peut être relancé. Dans l'essai de la séance 3, la réponse était déjà inscrite dans le journal. Si la panne précède aussi cette inscription, cet essai ne garantit plus l'absence d'un second appel.

### Chapitre 3

1. Si la nouvelle règle ne lit que les données et le texte déjà conservés, on peut les noter de nouveau. Si elle exige un triplet que l'ancien protocole ne demandait pas, il faut annoter les exemples à la main pour tester le contrôleur, puis mesurer séparément la capacité du modèle à proposer ce triplet.
2. La charte doit intervenir au moment du rendu. Si le texte décrit un code couleur, ce passage devient lui aussi dépendant de la charte et doit être revu.

### Chapitre 4

1. B est accepté à tort. Un programme qui refuse tout réussirait une série composée exclusivement d'erreurs. A révèle ce défaut.
2. Le produit donnerait une estimation à partir de valeurs arrondies. Il faudrait vérifier les champs, qualifier l'estimation, documenter son incertitude et faire valider l'usage. Pour retrouver un montant exact, il faut revenir aux données de calcul. Dans cet atelier, le montant reste absent.

### Chapitre 5

1. Examiner la table qui alimente le graphique et l'identifiant cité par le texte. Le tracé a pu recalculer un rapport sur deux montants déjà arrondis.
2. La définition du champ doit être approuvée. Il faut relire le code, tester des observations incluses et exclues, comparer le résultat à une référence, puis conserver la version retenue.

### Chapitre 6

1. Non. Un titre ne figure pas dans le couple du petit programme. La modification changerait l'empreinte de l'épreuve complète, ce qui doit déclencher une nouvelle relecture dans le système proposé.
2. Le rejeu sert à comparer deux contrôleurs sur les mêmes sorties. Comparer les modèles exige de nouvelles réponses du modèle mis à jour, sur les mêmes questions et avec un protocole comparable.

## Annexe D — Références et pistes de lecture

### Ce qui vient du laboratoire

- [Séance 1](/cours/seance-01-cours.md). Reprendre le journal et l'empreinte d'un appel.
- [Séance 2](/cours/seance-02-cours.md). Retrouver la différence entre tester l'instrument avec une doublure et mesurer le modèle.
- [Séance 3, annexe A](/cours/seance-03-cours.md#annexe-a). Fiche de l'EcoDef Statistiques n° 273, janvier 2026, et calculs d'intervalles. Les identifiants utilisés dans cet atelier viennent de cette fiche.
- [Séance 3, chapitre 12](/cours/seance-03-cours.md#chapitre-12). Texte de Q2 avant correction, remarque et rédaction corrigée.

### Articles scientifiques

- Parnas, D. L. (1972). [On the Criteria To Be Used in Decomposing Systems into Modules](https://doi.org/10.1145/361598.361623). *Communications of the ACM*, 15(12), 1053–1058. Pour choisir les frontières entre calcul, vérification et rendu.
- Thomson, C. et Reiter, E. (2020). [A Gold Standard Methodology for Evaluating Accuracy in Data-To-Text Systems](https://doi.org/10.18653/v1/2020.inlg-1.22). *INLG*, 158–168. Pour décrire et annoter les erreurs que la seule présence des bonnes valeurs ne révèle pas.

### Pratique et documentation technique

- Schluntz, E. et Zhang, B. (2024). [Building effective agents](https://www.anthropic.com/engineering/building-effective-agents). Billet technique sur les chemins choisis par le code ou par le modèle.
- Trivedy, V. (2026). [The Anatomy of an Agent Harness](https://www.langchain.com/blog/the-anatomy-of-an-agent-harness). Billet technique du blog de LangChain. Pour relier chaque composant à une limite concrète du modèle.
- Kumar, A. [The Latent Harness Model](https://moderndata101.substack.com/p/the-latent-harness-model). Article de réflexion signalé dans la [veille du carnet](/veille/index.qmd). Sa grille de lecture aide à repérer les fonctions déjà présentes dans une plateforme. Elle ne constitue pas un résultat expérimental sur notre assistant.
- [LangGraph, interruptions](https://docs.langchain.com/oss/python/langgraph/interrupts) et [manuel de targets](https://books.ropensci.org/targets/). Pour comparer l'attente d'une décision et le recalcul d'une dépendance.
- [Parcours de lecture du chapitre 3](#chapitre-3). Les liens vers le code et les notices des cinq projets sont placés à côté du mécanisme à observer.

[Revenir à la fiche de la séance 3 bis](/seances/seance-03bis.qmd) · [Retrouver le plan du cours](/cours/index.qmd)
