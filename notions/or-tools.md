---
title: "OR-Tools"
subtitle: "Décrire un problème, laisser un solveur chercher, et savoir ce qu'il a prouvé"
date: 2026-12-28
page-layout: full
toc: false
tbl-colwidths: true
resources:
  - pas-a-pas.js
---

:::::: {.fiche}

*Ce cours explique ce qu'est un solveur d'optimisation, comment lui décrire un problème, et ce que vaut sa réponse. Il part de zéro et s'appuie sur [OR-Tools](https://github.com/google/or-tools), la suite libre de Google, [repérée en veille](/veille/index.qmd#lien-github-com-google-or-tools). Chaque figure rejoue un calcul que nous avons fait, et les programmes sont donnés.*

> **En bref.** Choisir, répartir, planifier : beaucoup de problèmes ont trop de réponses possibles pour les essayer une à une. Avec un solveur, on n'écrit pas comment chercher. On décrit ce qui est permis et ce que l'on préfère. Il rend une réponse, et un statut : la meilleure, c'est prouvé ; bonne, mais peut-être pas la meilleure ; impossible, c'est prouvé. Un modèle de langue trouve parfois la bonne réponse, mais il annonce une erreur sur le même ton. D'où un partage utile dans un agent : le modèle de langue traduit la demande, le solveur cherche, le code contrôle. Sur trente petites demandes, un même petit modèle de langue n'en réussit aucune du premier coup, vingt en écrivant ses étapes, et vingt-cinq avec un solveur. Sur six demandes plus grandes, seul le solveur donne encore de bonnes réponses. Reste le plus délicat : vérifier que le problème écrit est bien le problème posé. Le code y aide, une personne le relit.

::::: {.panel-tabset .fiche-onglets}

# L'idée

## Décrire au lieu de chercher {#idee}

Nous voulons tester un assistant qui répond à des questions sur des relevés de température, dans des serres. Huit questions sont prêtes. Chacune met l'assistant face à une ou plusieurs situations : calculer une moyenne, suivre une évolution, convertir une unité, signaler une donnée absente, comparer deux serres, repérer un piège. Chaque question a un coût : il faut l'exécuter, puis relire la réponse. Nous cherchons donc le plus petit choix qui couvre les six situations.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Le choix le plus tentant est de trop</strong> Huit questions d’évaluation, six situations à tester. Un point&nbsp;: la question couvre la situation.</figcaption>
<div class="skill-carte">
<div class="choix-scene">
<div class="grille" role="img" aria-label="Q1 couvre moyenne, évolution et unité. Q2 couvre moyenne et absence. Q3 couvre évolution et deux serres. Q4 couvre unité et piège. Q5 couvre évolution et absence. Q6 couvre moyenne et piège. Q7 couvre unité et deux serres. Q8 couvre moyenne et unité.">
<ol class="grille-lignes">
<li>moyenne</li>
<li>évolution</li>
<li>unité</li>
<li data-actif="5">absence</li>
<li data-actif="5">deux serres</li>
<li data-actif="5">piège</li>
</ol>
<ol class="grille-colonnes">
<li data-lu="2-3" data-su="4-"><b>Q1</b><i class="est-point"></i><i class="est-point"></i><i class="est-point"></i><i></i><i></i><i></i></li>
<li data-lu="3-"><b>Q2</b><i class="est-point"></i><i></i><i></i><i class="est-point" data-actif="5"></i><i></i><i></i></li>
<li data-lu="3-" style="--rang-pris: 1"><b>Q3</b><i></i><i class="est-point"></i><i></i><i></i><i class="est-point" data-actif="5"></i><i></i></li>
<li data-lu="3-" style="--rang-pris: 2"><b>Q4</b><i></i><i></i><i class="est-point"></i><i></i><i></i><i class="est-point" data-actif="5"></i></li>
<li><b>Q5</b><i></i><i class="est-point"></i><i></i><i class="est-point" data-actif="5"></i><i></i><i></i></li>
<li><b>Q6</b><i class="est-point"></i><i></i><i></i><i></i><i></i><i class="est-point" data-actif="5"></i></li>
<li><b>Q7</b><i></i><i></i><i class="est-point"></i><i></i><i class="est-point" data-actif="5"></i><i></i></li>
<li><b>Q8</b><i class="est-point"></i><i></i><i class="est-point"></i><i></i><i></i><i></i></li>
</ol>
<ol class="grille-bilan">
<li><i class="est-juste" data-pas="2-"></i></li>
<li><i class="est-juste" data-pas="2-"></i></li>
<li><i class="est-juste" data-pas="2-"></i></li>
<li><i class="est-juste" data-pas="3-"></i></li>
<li><i class="est-juste" data-pas="3-"></i></li>
<li><i class="est-juste" data-pas="3-"></i></li>
</ol>
</div>
<div class="choix-bilan">
<p class="choix-qui"><span data-pas="1">à vous</span><span data-pas="2-3">le glouton</span><span data-pas="4-">le solveur</span></p>
<p class="choix-nombre"><b data-valeurs="0 1 4 3 3">3</b> questions prises</p>
<p class="choix-nombre"><b data-valeurs="0 3 6 6 6">6</b> situations couvertes sur 6</p>
</div>
</div>
<ol class="pas-textes">
<li>Il faut choisir <b>le moins de questions possible</b>, sans laisser une ligne vide. Combien en prendriez-vous&nbsp;?</li>
<li><b>Une méthode naturelle&nbsp;: prendre à chaque fois la question la plus utile.</b> On l’appelle un algorithme glouton. Q1 couvre trois situations d’un coup, aucune autre ne fait mieux. Il la prend.</li>
<li><b>Il lui en faut trois de plus.</b> Les trois lignes qui restent n’ont aucune question en commun. Il prend Q2, puis Q3, puis Q4. Total&nbsp;: quatre questions.</li>
<li><b>Un solveur n’en garde que trois.</b> Q2, Q3 et Q4 couvrent déjà tout. Q1, la plus tentante, était de trop.</li>
<li><b>Et il prouve qu’on ne fera pas mieux.</b> Regardez les trois lignes en bleu&nbsp;: aucune question n’en couvre deux à la fois. Il en faut donc une pour chacune, trois au moins.</li>
</ol>
</div>
<p class="skill-note">Il y a 256 choix possibles. Nous les avons tous essayés&nbsp;: deux seulement tiennent en trois questions, l’autre est Q5, Q6 et Q7.</p>
</figure>
```

La méthode gloutonne n'est pas bête : à chaque pas, elle prend ce qu'il y a de mieux. Mais elle ne revient jamais sur une décision, et sa première était de trop. Avec huit questions, cela se voit à l'œil nu. Avec 200 questions et 40 situations, chacune à couvrir trois fois, plus personne ne voit rien :

| Méthode | Questions retenues | Ce qu'on sait du résultat |
| :------------------------------------ | -----------: | :---------------------- |
| gloutonne | 31 | rien |
| gloutonne, puis on retire les questions inutiles | 30 | rien |
| la même, relancée 200 fois au hasard : le meilleur essai | 26 | rien |
| CP-SAT, un solveur d'OR-Tools, en quelques centièmes de seconde | 25 | personne ne fera mieux |

La dernière colonne compte plus que la deuxième. Avec 26 questions, on peut toujours se demander s'il fallait chercher encore. Avec 25, le sujet est clos.

> **Définition.** Un *solveur* est un programme qui reçoit la description d'un problème et en cherche une solution. On ne lui dit pas comment faire. On lui dit ce qui est permis, et ce que l'on préfère.

### Une suite, plusieurs solveurs

OR-Tools réunit les solveurs de Google, sous licence libre Apache 2.0. « OR » vient d'*operations research*, la recherche opérationnelle : les mathématiques de la décision. La suite est écrite en C++, et s'utilise aussi depuis Python, Java et C#. Pour l'installer : `pip install ortools`.

Son solveur le plus connu s'appelle CP-SAT. Au [MiniZinc Challenge 2026](https://www.minizinc.org/challenge/2026/results/), le concours annuel des solveurs de contraintes, il a pris l'or dans quatre catégories sur cinq. C'est lui que nous suivons dans ce cours. [Les autres](#solveurs) ont leur onglet.

### Reconnaître un problème d'optimisation {#reconnaitre}

| Quand vous demandez… | c'est un problème de… | par exemple |
| :---------------------------- | :---------------- | :-------------------------- |
| Quel est le plus petit choix qui couvre tout ? | couverture | des questions d'évaluation |
| Qui fait quoi, et quand ? | planning | des calculs sur une machine |
| Dans quel ordre passer ? | tournée | des serres à visiter |
| Qu'est-ce qui rentre, et où ? | remplissage | des fichiers sur des disques |
| Combien de chaque ? | dosage | des bacs de cactus et de fougères |

Un indice ne trompe pas : il y a beaucoup de possibilités, et vous savez dire laquelle de deux est la meilleure.

### À ne pas confondre

- **Un solveur ne prédit rien.** Il n'apprend pas de vos données, il les prend pour exactes. Si une durée est fausse, son planning est parfait pour une durée fausse.
- **Un solveur ne lit pas votre phrase.** Il faut la lui traduire, contrainte par contrainte. C'est là qu'un [modèle de langue](#agent) peut aider.
- **Un solveur ne choisit pas ce qui compte.** Le moins de questions, le moins de minutes, le plus de plantes : cette préférence est la vôtre.

> **À retenir.** On décrit le problème, le solveur cherche. Sa réponse vient avec une garantie, ce qu'aucune méthode gloutonne ne donne.

[Le modèle](#modele){.fiche-suite}

# Le modèle

## Des variables, des contraintes, un objectif {#modele}

> **Attention.** Le mot *modèle* a deux sens dans ce cours. Un *modèle d'optimisation* est la description mathématique d'un problème : c'est le sujet de cet onglet. Un *modèle de langue* écrit du texte. Pour le second, nous dirons toujours « modèle de langue ».

> **Définition.** Les *variables* sont les décisions à prendre. Les *contraintes* disent ce qui est permis. L'*objectif* dit ce que l'on préfère. Les trois ensemble forment le modèle.

Voici le choix des questions, dit de trois façons. La variable x₂ vaut 1 si nous prenons Q2, et 0 sinon.

::: {.tableau-empile .est-langues}
| En français | En mathématiques | En Python, pour CP-SAT |
| :-------------- | :----------- | :--------------------------------- |
| Prendre Q2, ou non | x₂ ∈ {0, 1} | `modele.new_bool_var("Q2")` |
| Couvrir « absence » | x₂ + x₅ ≥ 1 | `modele.add(prise["Q2"] + prise["Q5"] >= 1)` |
| Ne pas prendre Q3 | x₃ = 0 | `modele.add(prise["Q3"] == 0)` |
| Jamais Q5 avec Q8 | x₅ + x₈ ≤ 1 | `modele.add_at_most_one(prise["Q5"], prise["Q8"])` |
| En prendre le moins possible | min x₁ + … + x₈ | `modele.minimize(sum(prise.values()))` |
:::

Regardez la deuxième ligne. Seules Q2 et Q5 couvrent « absence ». L'une des deux au moins doit donc valoir 1, et leur somme ne peut pas être nulle. Chaque ligne de la grille du premier onglet donne ainsi une contrainte.

Le programme complet tient en 24 lignes :

```python
"""Le plus petit choix de questions qui couvre toutes les situations.
   pip install ortools, puis python3 couvrir.py"""
from ortools.sat.python import cp_model

TABLE = {
    "Q1": ["moyenne", "évolution", "unité"], "Q2": ["moyenne", "absence"],
    "Q3": ["évolution", "deux serres"], "Q4": ["unité", "piège"],
    "Q5": ["évolution", "absence"], "Q6": ["moyenne", "piège"],
    "Q7": ["unité", "deux serres"], "Q8": ["moyenne", "unité"]}
SITUATIONS = sorted({s for situations in TABLE.values() for s in situations})

modele = cp_model.CpModel()
# Les variables : prendre chaque question, ou non
prise = {q: modele.new_bool_var(q) for q in TABLE}
# Les contraintes : chaque situation est couverte au moins une fois
for s in SITUATIONS:
    modele.add(sum(prise[q] for q in TABLE if s in TABLE[q]) >= 1)
# L'objectif : en prendre le moins possible
modele.minimize(sum(prise.values()))

solveur = cp_model.CpSolver()
statut = solveur.solve(modele)
print(solveur.status_name(statut),
      [q for q in TABLE if solveur.value(prise[q])])
```

Il affiche :

```text
OPTIMAL ['Q2', 'Q3', 'Q4']
```

Relisez-le en cherchant la recherche : elle n'y est pas. Aucune ligne ne dit par quelle question commencer, ni quand changer d'avis. Le programme décrit, `solve` s'occupe du reste.

### Ranger dans le temps et dans la mémoire {#planning}

Une variable n'est pas toujours un oui ou un non. Pour un planning, c'est une heure de départ. Voici sept évaluations à faire tourner sur la même machine. Plusieurs peuvent tourner à la fois, si leur mémoire tient.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Les mêmes sept évaluations, vingt minutes de moins</strong> Une machine de 24&nbsp;Go doit faire tourner sept évaluations. Chaque rectangle en est une&nbsp;: sa largeur est sa durée, sa hauteur la mémoire qu’elle occupe.</figcaption>
<div class="skill-carte">
<div class="planning">
<dl class="fenetre-chiffres trois-chiffres">
<div><dt>Tout est fini à</dt><dd><b data-valeurs="80 80 60 60 60">60</b> <small>min</small></dd></div>
<div><dt>Mémoire utilisée</dt><dd><b data-valeurs="69 69 92 92 92">92</b> <small>%</small></dd></div>
</dl>
<div class="planning-cadre" role="img" aria-label="Tâches A à G, en minutes et en gigaoctets&nbsp;: A 20&nbsp;minutes et 6&nbsp;Go, B 10&nbsp;minutes et 14&nbsp;Go, C 15&nbsp;minutes et 16&nbsp;Go, D 20&nbsp;minutes et 10&nbsp;Go, E 25&nbsp;minutes et 6&nbsp;Go, F 25&nbsp;minutes et 8&nbsp;Go, G 35&nbsp;minutes et 8&nbsp;Go.">
<ol class="planning-memoire"><li style="--v: 0">0</li><li style="--v: 8">8</li><li style="--v: 16">16</li><li style="--v: 24">24&nbsp;Go</li></ol>
<i class="planning-trous" data-pas="2"></i>
<ul class="planning-taches">
<li style="--d: 20; --v: 0" data-valeurs="0 0 0 0 0"><i style="--g: 6; --v: 18" data-nom="A" data-valeurs="0 0 18 18 18" data-lu="4"></i></li>
<li style="--d: 10; --v: 50" data-valeurs="0 0 50 50 50"><i style="--g: 14; --v: 8" data-nom="B" data-valeurs="6 6 8 8 8"></i></li>
<li style="--d: 15; --v: 0" data-valeurs="10 10 0 0 0"><i style="--g: 16; --v: 1" data-nom="C" data-valeurs="6 6 1 1 1" data-actif="4"></i></li>
<li style="--d: 20; --v: 15" data-valeurs="25 25 15 15 15"><i style="--g: 10; --v: 0" data-nom="D" data-valeurs="0 0 0 0 0"></i></li>
<li style="--d: 25; --v: 20" data-valeurs="25 25 20 20 20"><i style="--g: 6; --v: 18" data-nom="E" data-valeurs="10 10 18 18 18"></i></li>
<li style="--d: 25; --v: 35" data-valeurs="25 25 35 35 35"><i style="--g: 8; --v: 0" data-nom="F" data-valeurs="16 16 0 0 0" data-lu="4"></i></li>
<li style="--d: 35; --v: 15" data-valeurs="45 45 15 15 15"><i style="--g: 8; --v: 10" data-nom="G" data-valeurs="0 0 10 10 10" data-actif="4"></i></li>
</ul>
<i class="planning-fin" style="--v: 60" data-valeurs="80 80 60 60 60"></i>
<b class="planning-borne" style="--v: 55" data-nom="55&nbsp;min" data-pas="5"></b>
<ol class="planning-heures"><li style="--v: 0">0</li><li style="--v: 20">20</li><li style="--v: 40">40</li><li style="--v: 60">60</li><li style="--v: 80">80&nbsp;min</li></ol>
</div>
</div>
<ol class="pas-textes">
<li><b>Dans l’ordre d’arrivée</b>, de A à G, chacune prend la première place libre. F attend le résultat de A, et G celui de C. La dernière s’achève à 80&nbsp;minutes.</li>
<li><b>Près d’un tiers de la mémoire n’a servi à rien</b>&nbsp;: ce sont les trous entre les rectangles. On peut essayer un autre ordre d’arrivée. Il y en a 1&#8239;260, et 11 seulement tiennent en une heure.</li>
<li><b>Le solveur les range autrement&nbsp;: 60&nbsp;minutes.</b> Il a tout choisi à la fois, l’heure de départ et la place de chacune.</li>
<li><b>Les deux attentes sont respectées.</b> F part après A, en corail. G part après C, en bleu.</li>
<li><b>Et c’est prouvé.</b> Les sept rectangles occupent 1&#8239;330&nbsp;minutes × Go. En 55&nbsp;minutes, la machine n’en offre que 1&#8239;320. Comme toutes les durées vont de cinq en cinq, la première fin possible est 60.</li>
</ol>
</div>
<p class="skill-note">Sept tâches inventées pour l’exemple. Le solveur a mis deux centièmes de seconde.</p>
</figure>
```

Il y a deux inconnues par évaluation : quand elle commence, et où elle se place en mémoire. Ensuite, trois lignes portent presque tout :

```python
modele.add_no_overlap_2d(durees, memoires)   # jamais l'un sur l'autre
modele.add(debut["F"] >= debut["A"] + 20)    # F attend le résultat de A
modele.minimize(fin)                         # tout finir au plus tôt
```

`add_no_overlap_2d` est une contrainte toute faite. Sans elle, il faudrait écrire des dizaines d'inégalités, une série par paire de rectangles. CP-SAT en propose pour les plannings, les tournées ou les tableaux de valeurs permises. Quand l'une d'elles dit ce que vous voulez dire, prenez-la : le solveur en tire bien plus de conséquences.

<details class="skill-details">
<summary>Afficher <code>planifier.py</code> (38 lignes)</summary>

```python
"""Sept évaluations sur une machine de 24 Go : tout finir au plus tôt.
   pip install ortools, puis python3 planifier.py"""
from ortools.sat.python import cp_model

MEMOIRE = 24                                   # en Go
TACHES = {                                     # nom : (minutes, Go)
    "A": (20, 6), "B": (10, 14), "C": (15, 16), "D": (20, 10),
    "E": (25, 6), "F": (25, 8), "G": (35, 8)}
ATTENTES = [("A", "F"), ("C", "G")]            # F attend A, G attend C
HORIZON = sum(minutes for minutes, _ in TACHES.values())

modele = cp_model.CpModel()
# Les variables : quand chaque tâche commence, et où elle se place en mémoire
debut = {t: modele.new_int_var(0, HORIZON, f"début {t}") for t in TACHES}
place = {t: modele.new_int_var(0, MEMOIRE - go, f"place {t}")
         for t, (_, go) in TACHES.items()}
fin = modele.new_int_var(0, HORIZON, "fin")

# Les contraintes : aucun rectangle n'en recouvre un autre…
modele.add_no_overlap_2d(
    [modele.new_fixed_size_interval_var(debut[t], d, f"durée {t}")
     for t, (d, _) in TACHES.items()],
    [modele.new_fixed_size_interval_var(place[t], go, f"mémoire {t}")
     for t, (_, go) in TACHES.items()])
# … chacune attend ce qu'il lui faut, et toutes finissent avant la fin
for avant, apres in ATTENTES:
    modele.add(debut[apres] >= debut[avant] + TACHES[avant][0])
for t, (minutes, _) in TACHES.items():
    modele.add(debut[t] + minutes <= fin)
# L'objectif : que cette fin arrive le plus tôt possible
modele.minimize(fin)

solveur = cp_model.CpSolver()
statut = solveur.solve(modele)
print(solveur.status_name(statut), solveur.value(fin), "minutes")
for t in sorted(TACHES, key=lambda t: solveur.value(debut[t])):
    print(f"{t} : départ à {solveur.value(debut[t])} min, "
          f"{TACHES[t][1]} Go à partir de {solveur.value(place[t])}")
```

</details>

Lancez-le : votre rangement sera peut-être différent de celui de la figure. Deux versions d'OR-Tools nous en ont donné deux. Ils finissent tous à 60 minutes, et [nous y reviendrons](#plusieurs).

Pourquoi ne pas essayer tous les ordres d'arrivée ? Avec sept évaluations, il y en a 1 260, et c'est vite fait. Avec vingt, il y en aurait des centaines de millions de milliards. Les règles de bon sens ne suffisent pas non plus : « la plus longue d'abord » finit à 70 minutes, « la plus gourmande d'abord » à 85.

### Des nombres entiers, toujours {#entiers}

CP-SAT ne connaît que les nombres entiers. Dans une contrainte, il refuse 0,375 comme 1,5. La parade est de tout multiplier. « Au moins 37,5 % des questions retenues contiennent un piège » s'écrit ainsi :

```python
pieges = sum(prise[q] for q in TABLE if "piège" in TABLE[q])
modele.add(1000 * pieges >= 375 * sum(prise.values()))
```

Ajoutée au programme, cette règle change la réponse. Une question piège sur trois ne suffit plus, et le solveur passe à quatre questions, dont deux pièges.

### À vous de jouer

Ajoutez chaque règle à `couvrir.py`, avant `minimize`. Devinez la réponse, puis lancez.

<details class="fiche-question">
<summary>Q3 est périmée. Que deviennent les trois questions ?</summary>

`modele.add(prise["Q3"] == 0)` donne Q5, Q6 et Q7. Toujours trois : il existait un second choix, et le solveur n'avait pas de raison de le préférer.

</details>

<details class="fiche-question">
<summary>Q3 est périmée, et Q7 aussi. Et maintenant ?</summary>

`INFEASIBLE`. Seules Q3 et Q7 comparaient deux serres : plus aucun choix ne couvre cette situation. Regardez maintenant la liste affichée après ce mot. Elle n'est pas vide. Chez nous, elle contenait même Q7, que nous venions d'interdire. Cette liste ne vaut rien, et l'onglet [La preuve](#preuve) dit pourquoi.

</details>

<details class="fiche-question">
<summary>« Piège » doit être couvert deux fois. Combien de questions ?</summary>

Quatre : Q4, Q5, Q6 et Q7. La contrainte s'écrit `modele.add(prise["Q4"] + prise["Q6"] >= 2)`.

</details>

> **À retenir.** Modéliser, c'est traduire : une décision devient une variable, une règle devient une contrainte, une préférence devient l'objectif. La recherche n'est pas votre affaire.

[La recherche](#recherche){.fiche-suite}

# La recherche

## Décider, propager, apprendre {#recherche}

Huit questions font 256 choix possibles : on peut tous les essayer. Avec 200 questions, leur nombre s'écrit avec 61 chiffres. Aucune machine n'en verra le bout. Un solveur n'essaie pas plus vite. Il s'arrange pour ne pas avoir à essayer.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Un échec bien compris en évite trois</strong> Deux questions peuvent-elles suffire&nbsp;? La grille montre l’état du problème. L’arbre montre les choix possibles, branche par branche.</figcaption>
<div class="skill-carte">
<div class="recherche-scene">
<div class="grille" role="img" aria-label="Q1 couvre moyenne, évolution et unité. Q2 couvre moyenne et absence. Q3 couvre évolution et deux serres. Q4 couvre unité et piège. Q5 couvre évolution et absence. Q6 couvre moyenne et piège. Q7 couvre unité et deux serres. Q8 couvre moyenne et unité.">
<ol class="grille-lignes">
<li>moyenne</li>
<li>évolution</li>
<li>unité</li>
<li data-actif="6- 1">absence</li>
<li data-actif="6- 3">deux serres</li>
<li data-actif="6-">piège</li>
</ol>
<ol class="grille-colonnes">
<li data-su="4-"><b>Q1</b><i class="est-point"></i><i class="est-point"></i><i class="est-point"></i><i></i><i></i><i></i></li>
<li data-actif="1" data-lu="2-"><b>Q2</b><i class="est-point"></i><i></i><i></i><i class="est-point" data-actif="6-"></i><i></i><i></i></li>
<li data-lu="3-"><b>Q3</b><i></i><i class="est-point"></i><i></i><i></i><i class="est-point" data-actif="6-"></i><i></i></li>
<li data-su="4-"><b>Q4</b><i></i><i></i><i class="est-point"></i><i></i><i></i><i class="est-point" data-actif="6-"></i></li>
<li data-actif="1" data-su="4-"><b>Q5</b><i></i><i class="est-point"></i><i></i><i class="est-point" data-actif="6-"></i><i></i><i></i></li>
<li data-su="4-"><b>Q6</b><i class="est-point"></i><i></i><i></i><i></i><i></i><i class="est-point" data-actif="6-"></i></li>
<li data-actif="3" data-su="4-"><b>Q7</b><i></i><i></i><i class="est-point"></i><i></i><i class="est-point" data-actif="6-"></i><i></i></li>
<li data-su="4-"><b>Q8</b><i class="est-point"></i><i></i><i class="est-point"></i><i></i><i></i><i></i></li>
</ol>
<ol class="grille-bilan">
<li><i class="est-juste" data-pas="2-"></i></li>
<li><i class="est-juste" data-pas="3-"></i></li>
<li><i class="est-faux" data-pas="5-"></i></li>
<li><i class="est-juste" data-pas="2-"></i></li>
<li><i class="est-juste" data-pas="3-"></i></li>
<li><i class="est-faux" data-pas="5-"></i></li>
</ol>
</div>
<div class="branches" aria-hidden="true">
<svg viewBox="0 0 100 100" preserveAspectRatio="none"><path d="M50 8 25 48" data-lu="2-"/><path d="M50 8 75 48"/><path d="M25 48 12 82" data-lu="3-"/><path d="M25 48 36 82"/><path d="M75 48 64 82"/><path d="M75 48 88 82"/></svg>
<ul>
<li class="branches-racine" style="--x: 50%; --y: 8%">deux questions&#8239;?</li>
<li style="--x: 25%; --y: 48%" data-lu="2-">Q2</li>
<li style="--x: 75%; --y: 48%" data-su="7">Q5</li>
<li style="--x: 12%; --y: 82%" data-lu="3-">Q3<span data-pas="5-">échec</span></li>
<li style="--x: 36%; --y: 82%" data-su="7">Q7<span data-pas="7">fermée</span></li>
<li style="--x: 64%; --y: 82%" data-su="7">Q3<span data-pas="7">fermée</span></li>
<li style="--x: 88%; --y: 82%" data-su="7">Q7<span data-pas="7">fermée</span></li>
</ul>
</div>
</div>
<ol class="pas-textes">
<li><b>Commencer par le plus contraint.</b> La situation «&nbsp;absence&nbsp;» n’a que deux candidates, Q2 et Q5. Il faudra prendre l’une ou l’autre.</li>
<li><b>Décider.</b> Le solveur essaie Q2. Elle couvre aussi «&nbsp;moyenne&nbsp;»&nbsp;: deux lignes de faites.</li>
<li><b>Décider encore.</b> «&nbsp;deux serres&nbsp;» n’a que Q3 et Q7. Il essaie Q3, qui couvre aussi «&nbsp;évolution&nbsp;».</li>
<li><b>Propager.</b> Deux questions sont prises, il n’en reste plus à prendre. Les six autres sont donc écartées&nbsp;: ce n’est pas un choix, c’est une conséquence.</li>
<li><b>Conflit.</b> Il manque encore «&nbsp;unité&nbsp;» et «&nbsp;piège&nbsp;», et plus aucune question ne peut les couvrir. Cette branche est un échec.</li>
<li><b>Comprendre l’échec.</b> «&nbsp;absence&nbsp;», «&nbsp;deux serres&nbsp;» et «&nbsp;piège&nbsp;» n’ont aucune question en commun. Il en faut donc trois&nbsp;: Q2 et Q3 n’y sont pour rien.</li>
<li><b>Retenir la leçon.</b> Cette règle s’ajoute au problème, et ferme d’un coup les trois branches jamais visitées. Réponse&nbsp;: non, deux questions ne suffiront pas.</li>
</ol>
</div>
<p class="skill-note">Déroulé simplifié, écrit à la main pour rester lisible. Sur ce problème, CP-SAT conclut avant même de chercher, dès sa simplification préalable. Privé d’elle, il prend 38 décisions et rencontre 7 conflits.</p>
</figure>
```

> **Définition.** *Propager*, c'est tirer toutes les conséquences d'une décision avant d'en prendre une autre. *Apprendre*, c'est transformer un échec en une règle nouvelle, qui fermera d'autres branches.

Cette façon d'apprendre de ses échecs vient des solveurs SAT, des programmes qui cherchent si une formule logique peut être vraie. C'est le « SAT » de CP-SAT. Le « CP » vient de *constraint programming*, la programmation par contraintes : des règles toutes faites, chacune avec sa façon de propager.

La règle apprise vaut plus que l'échec. Un programme qui se contente de revenir en arrière aurait visité les quatre branches. Sur huit questions, la différence est mince. Sur 200, c'est elle qui rend la recherche possible.

### Se rapprocher par les deux bouts {#borne}

Un solveur mène un second travail en même temps : il encadre la réponse.

> **Définition.** La *borne* est une valeur qu'aucune solution ne peut battre. Quand on cherche le plus petit nombre de questions, c'est un plancher : « il en faut au moins 11 ». L'*écart* entre la meilleure solution trouvée et la borne mesure ce que le solveur ignore encore.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>La bonne réponse en un éclair, la preuve en vingt secondes</strong> 250&nbsp;questions, 60&nbsp;situations, chacune à couvrir une fois. L’écart entre la meilleure solution et la borne est ce que le solveur ignore encore.</figcaption>
<div class="skill-carte">
<div class="approche">
<dl class="fenetre-chiffres trois-chiffres">
<div><dt class="est-lu">Meilleure solution</dt><dd data-valeurs="22 21 13 13 13 13">13</dd></div>
<div><dt class="est-prouve">Borne prouvée</dt><dd data-valeurs="0 11 11 11 12 13">13</dd></div>
<div><dt>Écart</dt><dd data-valeurs="22 10 2 2 1 0">0</dd></div>
</dl>
<div class="approche-cadre" aria-hidden="true">
<ol class="approche-hauteurs"><li style="--v: 0">0</li><li style="--v: 5">5</li><li style="--v: 10">10</li><li style="--v: 15">15</li><li style="--v: 20">20</li></ol>
<i style="--de: 7.16; --a: 9.47; --h: 22; --b: 0; --duree: 0.3s" data-pas="1-"></i>
<i style="--de: 9.47; --a: 10.57; --h: 21; --b: 0; --duree: 0.25s" data-pas="2-"></i>
<i style="--de: 10.57; --a: 15.92; --h: 21; --b: 11; --duree: 0.35s; --attente: 0.25s" data-pas="2-"></i>
<i style="--de: 15.92; --a: 18.12; --h: 20; --b: 11; --duree: 0.25s" data-pas="3-"></i>
<i style="--de: 18.12; --a: 31.43; --h: 14; --b: 11; --duree: 0.6s; --attente: 0.25s" data-pas="3-"></i>
<i style="--de: 31.43; --a: 43.31; --h: 13; --b: 11; --duree: 0.4s; --attente: 0.85s" data-pas="3-"></i>
<i style="--de: 43.31; --a: 96.38; --h: 13; --b: 11; --duree: 3.2s" data-pas="4-"></i>
<i style="--de: 96.38; --a: 97.24; --h: 13; --b: 12; --duree: 0.3s" data-pas="5-"></i>
<b class="approche-fin" style="--de: 97.24; --h: 13" data-pas="6"></b>
<ol class="approche-temps"><li style="--v: 8.14">0,01&nbsp;s</li><li style="--v: 35.17">0,1&nbsp;s</li><li style="--v: 62.21">1&nbsp;s</li><li style="--v: 89.24">10&nbsp;s</li></ol>
</div>
</div>
<ol class="pas-textes">
<li><b>0,009&nbsp;seconde.</b> Une première solution&nbsp;: 22&nbsp;questions. La borne est encore à 0. Le solveur ne sait rien de ce qu’il reste à gagner.</li>
<li><b>0,012&nbsp;seconde.</b> Il résout le même problème en acceptant des fractions de question. Il trouve 10,5&nbsp;: il en faut donc au moins 11, puisqu’une question ne se coupe pas.</li>
<li><b>0,07&nbsp;seconde.</b> 20, puis 14, puis 13. C’est déjà la meilleure réponse possible, mais il ne le sait pas. Peut-être en existe-t-il une à 12, ou à 11.</li>
<li><b>18&nbsp;secondes.</b> À l’écran, rien ne bouge. Huit recherches menées de front ferment, une à une, les branches où une meilleure réponse pourrait se cacher.</li>
<li><b>18,4&nbsp;secondes.</b> La borne monte à 12&nbsp;: il est prouvé que 11 est impossible.</li>
<li><b>19,8&nbsp;secondes.</b> 12 l’est aussi. La borne rejoint la solution&nbsp;: 13 est la meilleure réponse, et c’est démontré.</li>
</ol>
</div>
<p class="skill-note">Le premier de trois enregistrements, sans choisir. Le temps est sur une échelle logarithmique&nbsp;: chaque graduation vaut dix fois la précédente.</p>
</figure>
```

D'où vient la première borne ? D'un problème plus facile. On accepte de prendre 0,3 question, ou 0,7. C'est absurde, mais cela se calcule en un éclair. Et la réponse ne peut pas être plus grande que la vraie, puisque tous les vrais choix restent permis. On appelle cela une *relaxation*. Ici, elle donne 10,5 questions. Un nombre entier de questions vaut donc au moins 11.

Le reste de la montée, de 11 à 13, se gagne branche par branche.

### Regarder le solveur travailler

CP-SAT lance plusieurs recherches à la fois, réglées différemment, qui se transmettent leurs solutions et leurs bornes. Pour les suivre, demandez le journal :

```python
solveur.parameters.log_search_progress = True
```

Sur nos 200 questions, on y lit une première solution à 36, puis 27, puis 25. Pendant ce temps, la borne passe de 3 à 4, puis d'un coup à 24. La dernière étape, prouver que 24 est impossible, revient à la recherche.

> **À retenir.** Un solveur n'essaie pas tout. Il ferme des branches entières en apprenant de ses échecs, et il encadre la réponse entre la meilleure solution trouvée et une borne.

[La preuve](#preuve){.fiche-suite}

# La preuve

## Le statut d'abord, la solution ensuite {#preuve}

La réponse d'un solveur a deux parties. La plus importante n'est pas la solution, c'est le statut.

::: {.tableau-empile .est-statuts}
| Statut | Ce que le solveur affirme | Ce que vous pouvez écrire |
| :----------------- | :------------------------------ | :------------------------------ |
| `OPTIMAL` | cette solution est permise, et aucune n'est meilleure | « Il faut 13 questions, pas moins. » |
| `FEASIBLE` | cette solution est permise ; une meilleure existe peut-être | « 13 questions suffisent, et il en faut au moins 11. » |
| `INFEASIBLE` | aucune solution n'existe | « Avec ces règles, c'est impossible. » |
| `UNKNOWN` | rien : le temps a manqué | « Nous ne savons pas. » |
| `MODEL_INVALID` | le modèle est mal écrit | rien, corrigez le programme |
:::

Ne confondez pas `INFEASIBLE` et `UNKNOWN`. « Je n'ai rien trouvé » n'est pas « il n'y a rien à trouver ».

> **Attention.** Sans solution, OR-Tools ne proteste pas quand vous la lisez. Il renvoie ce qui traîne en mémoire. Dans un de nos essais, une variable qui ne pouvait valoir que 0 ou 1 valait 140 019 551 945 776.

D'où un réflexe : le statut se teste avant de lire quoi que ce soit.

```python
if statut in (cp_model.OPTIMAL, cp_model.FEASIBLE):
    print([q for q in TABLE if solveur.value(prise[q])])
else:
    print("pas de solution :", solveur.status_name(statut))
```

### Un oui se montre, un non s'épuise {#oui-non}

```{=html}
<figure class="skill-figure" data-film="course">
<figcaption><strong>Trouver, puis prouver</strong> Cinq problèmes de même taille&nbsp;: 250&nbsp;questions, 60&nbsp;situations. Le temps pour tomber sur la meilleure solution, puis le temps de plus pour prouver que c’est elle.</figcaption>
<div class="skill-carte">
<div class="course est-preuves">
<div class="course-tete">
<ul class="skill-legende"><li class="est-outils">trouver</li><li class="est-ecriture">prouver</li></ul>
<p class="course-cadran">Temps écoulé <span class="course-horloge">15&nbsp;s</span></p>
</div>
<ol class="course-pistes" data-echelle="16" data-acceleration="2">
<li data-total="4.03"><b>Problème 1 <small>12 questions</small></b><div class="course-piste"><i class="est-outils" style="--v: 22.64%"></i><i class="est-ecriture" style="--v: 2.53%"></i></div><span class="course-temps">4&nbsp;s</span></li>
<li data-total="6.29"><b>Problème 2 <small>13 questions</small></b><div class="course-piste"><i class="est-outils" style="--v: 1.46%"></i><i class="est-ecriture" style="--v: 37.84%"></i></div><span class="course-temps">6&nbsp;s</span></li>
<li data-total="1.26"><b>Problème 3 <small>12 questions</small></b><div class="course-piste"><i class="est-outils" style="--v: 6.98%"></i><i class="est-ecriture" style="--v: 0.91%"></i></div><span class="course-temps">1&nbsp;s</span></li>
<li data-total="14.87"><b>Problème 4 <small>13 questions</small></b><div class="course-piste"><i class="est-outils" style="--v: 0.63%"></i><i class="est-ecriture" style="--v: 92.27%"></i></div><span class="course-temps">15&nbsp;s</span></li>
<li data-total="0.97"><b>Problème 5 <small>12 questions</small></b><div class="course-piste"><i class="est-outils" style="--v: 4.56%"></i><i class="est-ecriture" style="--v: 1.52%"></i></div><span class="course-temps">1&nbsp;s</span></li>
</ol>
<ul class="course-axe"><li>0</li><li>4</li><li>8</li><li>12</li><li>16&nbsp;s</li></ul>
</div>
</div>
<p class="skill-note">Médiane de quatre essais, avec huit recherches menées de front sur quatre cœurs. Les durées changent d’un essai à l’autre&nbsp;: de 13 à 17&nbsp;secondes pour le problème 4.</p>
</figure>
```

Les cinq problèmes ont la même taille, et la même borne de départ : 11. Pourquoi la preuve prend-elle une seconde dans un cas, quinze dans un autre ? Tout tient à une question : existe-t-il un choix de 12 ?

- **Oui**, pour les problèmes 1, 3 et 5. Il faut le trouver, et c'est parfois long. Mais une fois sous les yeux, il répond à la question. Reste à écarter 11, tout près de la borne : la preuve suit presque aussitôt.
- **Non**, pour les problèmes 2 et 4. Un choix de 13 se trouve en un éclair. Il faut ensuite écarter tous les choix de 12, et cela prend de 6 à 15 secondes.

Pour montrer qu'une chose existe, il suffit d'en exhiber une. Pour montrer qu'elle n'existe pas, il faut épuiser les possibilités. Rien, dans l'énoncé, n'annonce de quel côté vous êtes.

### Arrêter avant la preuve {#arreter}

Vous n'avez pas toujours besoin de la preuve. Donnez une limite de temps, et publiez les deux nombres :

```python
solveur.parameters.max_time_in_seconds = 1
statut = solveur.solve(modele)
print(solveur.objective_value, solveur.best_objective_bound)
```

En une seconde, les problèmes 2 et 4 avaient leur meilleure réponse depuis longtemps. Vous n'auriez simplement pas pu dire que c'était la meilleure. « 13 questions, et au moins 11 » est une phrase juste. « 13 questions, le minimum » ne le serait pas encore.

### Contrôler sans le solveur {#controler}

Le statut est une affirmation du solveur. La solution, elle, se vérifie sans lui, en deux lignes :

```python
choix = [q for q in TABLE if solveur.value(prise[q])]
assert all(any(s in TABLE[q] for q in choix) for s in SITUATIONS)
```

Ce contrôle ne coûte rien, et il attrape l'erreur la plus fréquente : une contrainte mal écrite. Il ne dit rien de l'optimalité, mais une preuve se vérifie parfois à la main elle aussi. Nous l'avons fait dès le premier onglet : trois lignes sans question commune, donc trois questions au moins. C'est un *certificat*. N'importe qui peut le relire, sans faire confiance au solveur.

<details class="skill-details">
<summary>Pour aller plus loin : fabriquer un certificat avec des poids</summary>

Donnez un poids à chaque situation, de façon qu'aucune question ne porte plus de 1 au total. La somme de tous les poids est alors une borne. En effet, chaque question apporte 1 au plus, et il faut couvrir chaque situation au moins une fois.

Dans notre exemple, donnez 1 à « absence », « deux serres » et « piège », et 0 aux trois autres. Aucune question ne dépasse 1, et la somme vaut 3. Les meilleurs poids possibles donnent exactement la valeur de la relaxation : c'est la *dualité* de la programmation linéaire.

Cette preuve a une limite. Sur le problème 4, les meilleurs poids ont pour somme 10,5. Ils prouvent 11, pas 13. Le reste demande une recherche, et il n'en existe pas toujours de résumé court.

</details>

### Quand c'est impossible {#impossible}

`INFEASIBLE` est une vraie réponse, mais elle n'explique rien. Il y a deux façons d'avancer.

**Demander quelles règles se contredisent.** On attache un interrupteur à chaque règle, on les suppose tous allumés, et on interroge le solveur. Ici, avec deux questions au plus :

```python
regle = {s: modele.new_bool_var(s) for s in SITUATIONS}   # active, ou non
for s in SITUATIONS:
    fois = sum(prise[q] for q in TABLE if s in TABLE[q])
    modele.add(fois >= 1).only_enforce_if(regle[s])
modele.add(sum(prise.values()) <= 2)
modele.add_assumptions(regle.values())                    # toutes actives
if solveur.solve(modele) == cp_model.INFEASIBLE:
    for i in solveur.sufficient_assumptions_for_infeasibility():
        print(modele.get_bool_var_from_proto_index(i).name)
```

CP-SAT nomme cinq situations : absence, deux serres, moyenne, unité, évolution. L'explication est juste, mais ce n'est pas la plus courte. Nous savons que trois suffisent : absence, deux serres et piège. Prenez-la comme une piste : il existe d'autres façons de l'expliquer.

**Laisser une règle céder.** On autorise chaque situation à manquer, et on cherche à en manquer le moins possible :

```python
manque = {s: modele.new_bool_var(f"manque {s}") for s in SITUATIONS}
for s in SITUATIONS:
    fois = sum(prise[q] for q in TABLE if s in TABLE[q])
    modele.add(fois + manque[s] >= 1)
modele.add(sum(prise.values()) <= 2)
modele.minimize(sum(manque.values()))
```

Au lieu de « impossible », on obtient « avec deux questions, vous couvrez quatre situations sur six ». Une personne peut décider avec cela.

> **À retenir.** Lisez le statut avant la solution. Publiez la borne quand la preuve manque. Et vérifiez la solution sans le solveur, toujours.

[Les solveurs](#solveurs){.fiche-suite}

# Les solveurs

## À chaque problème son solveur {#solveurs}

Une question décide presque de tout : vos quantités peuvent-elles se couper ? On verse 2,67 litres d'eau. On n'installe pas 2,67 bacs.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Le meilleur plan n’est pas l’arrondi du meilleur point</strong> Combien de bacs de cactus et de bacs de fougères installer dans une serre, pour y loger le plus de plantes&nbsp;?</figcaption>
<div class="skill-carte">
<div class="plan-scene">
<div class="plan-dessin" aria-hidden="true">
<svg viewBox="0 0 740 680" preserveAspectRatio="none">
<path class="plan-zone" d="M0 680 600 680 600 613 267 169 0 80z"/>
<path d="M0 0 0 680 740 680"/>
<path class="plan-limite" d="M650 680 140 0"/><path class="plan-limite" d="M0 80 740 327"/><path class="plan-limite" d="M600 680 600 0"/>
<path class="plan-niveau" style="--rang: 0" d="M0 430 200 680" data-pas="2"/><path class="plan-niveau" style="--rang: 1" d="M0 180 400 680" data-pas="2"/><path class="plan-niveau" style="--rang: 2" d="M72 20 600 680" data-pas="2"/><path class="plan-niveau" style="--rang: 3" d="M148 20 676 680" data-pas="2"/>
<path class="plan-simplexe" pathLength="1" d="M0 680 600 680 600 613 267 169" data-pas="3"/>
<path class="plan-ordre" pathLength="1" d="M0 680 600 200 504 382 520 415 525 418 512 404 475 398 441 393 419 379 405 360 393 339 380 319 365 300 351 281 336 262 322 242 307 223 293 204 278 185 264 166 249 151 236 139 226 130 220 124 218 122 220 124 225 129 233 137 243 146 254 156 265 167 275 177 284 186 291 192 296 197 298 199 297 198 295 196 290 192 284 186 277 179 270 172 263 166 257 160 252 155 249 152 247 150 247 150 248 151 250 153 254 157 258 161 263 165 267 169 271 173 275 177 277 179 279 181 280 181 279 181 278 180 276 178 273 175 270 172 267 169 264 167 262 164 260 163 259 161 258 161 259 161 259 162 260 163 262 164 264 166 266 168 267 170 269 171 270 173 271 173 272 174 272 174 272 174 271 173 270 172" data-pas="4"/>
</svg>
<ul class="plan-points" data-pas="6"><li style="--x: 0; --y: 0"></li><li style="--x: 0; --y: 1"></li><li style="--x: 0; --y: 2"></li><li style="--x: 0; --y: 3"></li><li style="--x: 0; --y: 4"></li><li style="--x: 0; --y: 5"></li><li style="--x: 0; --y: 6"></li><li style="--x: 1; --y: 0"></li><li style="--x: 1; --y: 1"></li><li style="--x: 1; --y: 2"></li><li style="--x: 1; --y: 3"></li><li style="--x: 1; --y: 4"></li><li style="--x: 1; --y: 5"></li><li style="--x: 2; --y: 0"></li><li style="--x: 2; --y: 1"></li><li style="--x: 2; --y: 2"></li><li style="--x: 2; --y: 3"></li><li style="--x: 2; --y: 4"></li><li style="--x: 2; --y: 5"></li><li style="--x: 3; --y: 0"></li><li style="--x: 3; --y: 1"></li><li style="--x: 3; --y: 2"></li><li style="--x: 3; --y: 3"></li><li style="--x: 3; --y: 4"></li><li style="--x: 4; --y: 0"></li><li style="--x: 4; --y: 1"></li><li style="--x: 4; --y: 2"></li><li style="--x: 4; --y: 3"></li><li style="--x: 5; --y: 0"></li><li style="--x: 5; --y: 1"></li><li style="--x: 5; --y: 2"></li><li style="--x: 6; --y: 0"></li></ul>
<ul class="plan-marques">
<li class="est-sommet" style="--x: 2.667; --y: 5.111" data-pas="2-"></li>
<li class="est-faux" style="--x: 2; --y: 5" data-pas="5-"></li>
<li class="est-faux est-dehors" style="--x: 3; --y: 5" data-pas="5"></li>
<li class="est-meilleur" style="--x: 5; --y: 2" data-pas="6"></li>
</ul>
<ol class="plan-valeurs" data-pas="2"><li style="--x: 1; --y: 1.25">10</li><li style="--x: 2; --y: 2.5">20</li><li style="--x: 3; --y: 3.75">30</li></ol>
<ol class="plan-abscisses"><li style="--v: 0">0</li><li style="--v: 1">1</li><li style="--v: 2">2</li><li style="--v: 3">3</li><li style="--v: 4">4</li><li style="--v: 5">5</li><li style="--v: 6">6</li><li style="--v: 7">7</li></ol>
<ol class="plan-ordonnees"><li style="--v: 1">1</li><li style="--v: 2">2</li><li style="--v: 3">3</li><li style="--v: 4">4</li><li style="--v: 5">5</li><li style="--v: 6">6</li></ol>
<p class="plan-axe">bacs de fougères</p>
<p class="plan-axe">bacs de cactus</p>
</div>
<div class="plan-cote">
<table class="plan-donnees" data-lu="1">
<thead><tr><th>Par bac</th><th>cactus</th><th>fougères</th><th>limite</th></tr></thead>
<tbody>
<tr><td>plantes</td><td>5</td><td>4</td><td>max.</td></tr>
<tr><td>m²</td><td>4</td><td>3</td><td>26</td></tr>
<tr><td>litres d’eau</td><td>1</td><td>3</td><td>18</td></tr>
<tr><td>au soleil</td><td>1</td><td>0</td><td>6</td></tr>
</tbody>
</table>
<ul class="plan-cotes">
<li data-pas="2-"><i></i><span>Le sommet&nbsp;: 2,67 et 5,11</span><b>33,8</b></li>
<li class="est-faux" data-pas="5-"><i></i><span>L’arrondi qui tient&nbsp;: 2 et 5</span><b>30</b></li>
<li class="est-meilleur" data-pas="6"><i></i><span>Le meilleur plan entier&nbsp;: 5 et 2</span><b>33</b></li>
</ul>
</div>
</div>
<ol class="pas-textes">
<li><b>Trois limites dessinent une zone.</b> Chacune est une droite&nbsp;: la surface, l’eau, les places au soleil. Tout point de la zone claire est un plan possible, même avec une fraction de bac.</li>
<li><b>Le meilleur point est un coin.</b> Chaque ligne en tirets relie les plans qui logent autant de plantes&nbsp;: 10, 20, 30… On la pousse aussi loin que possible. Le dernier point touché est un coin de la zone.</li>
<li><b>Le simplexe va de coin en coin.</b> Il longe les bords et s’arrête quand aucun voisin ne fait mieux&nbsp;: trois pas ici. C’est Glop.</li>
<li><b>Une méthode du premier ordre coupe à travers.</b> Elle vise trop loin, sort de la zone, y est ramenée, puis glisse jusqu’au coin. Il lui faut 84 pas, mais chacun ne demande que quelques multiplications. C’est l’idée de PDLP, pour les problèmes géants.</li>
<li><b>Mais personne n’installe 2,67&nbsp;bacs.</b> Arrondir à 3 et 5 demande 27&nbsp;m²&nbsp;: cela ne rentre pas. Arrondir à 2 et 5 rentre, avec 30&nbsp;plantes.</li>
<li><b>Le meilleur plan entier est ailleurs.</b> Parmi les 32 plans permis, c’est 5&nbsp;bacs de cactus et 2 de fougères&nbsp;: 33&nbsp;plantes. Aucun arrondi n’y mène. C’est le travail de CP-SAT.</li>
</ol>
</div>
<p class="skill-note">L’optimum est celui que rendent Glop et CP-SAT. Le chemin en bleu vient de la méthode de base, avec des pas fixes choisis pour la lisibilité&nbsp;; PDLP y ajoute plusieurs accélérations.</p>
</figure>
```

> **Définition.** Un problème est *linéaire* quand l'objectif et les limites sont des sommes, où chaque quantité est multipliée par un nombre fixe. Pas de carré, pas de produit de deux inconnues, pas de « si ».

Un problème linéaire à quantités continues est facile, même très grand. Le même problème en nombres entiers peut devenir très difficile. La figure montre pourquoi : les coins de la zone ne servent plus à rien, et il n'y a plus de bord à longer.

> **Attention.** Résoudre en continu, puis arrondir, est tentant. Ici, un arrondi sort de la zone, l'autre perd trois plantes. Si vos quantités sont entières, dites-le au solveur.

### Le prix d'une limite {#prix}

Un solveur linéaire rend un second résultat, souvent plus utile que le premier : ce que vaudrait un peu plus de chaque ressource. Dans notre serre, un mètre carré de plus permettrait de loger 1,22 plante de plus. Un litre d'eau, 0,11. Une place au soleil, rien du tout : cette limite ne gêne pas. On sait où investir.

Ce sont les mêmes poids que ceux du [certificat](#controler). Ils ont un nom dans chaque métier : *variables duales* en optimisation, *multiplicateurs de Lagrange* en mathématiques, *prix* en économie. Ils ne valent que pour un petit changement, et disparaissent dès qu'on passe aux nombres entiers.

### Lequel prendre {#lequel}

::: {.tableau-empile .est-solveurs}
| Votre problème | Le solveur | Ce qu'il faut savoir |
| :-------------------------- | :----------------------- | :------------------------------------ |
| des choix, un planning, des quantités entières | **CP-SAT** | nombres entiers seulement ; une borne et un statut ; le premier à essayer |
| des quantités continues, des limites linéaires | **Glop** | le simplexe ; le point de départ que conseille Google |
| le même, en beaucoup plus grand | **PDLP** | une méthode du premier ordre : elle passe à l'échelle, mais atteint moins facilement une grande précision |
| des tournées, avec des capacités ou des horaires | **la bibliothèque de tournées** | de bonnes tournées, pas toujours les meilleures |
| des chemins, des flots, des affectations | **les algorithmes de graphes** | une méthode dédiée à chaque question, très rapide |
| un solveur que vous avez déjà, libre ou payant | **MathOpt** | une seule façon d'écrire le modèle, et plusieurs solveurs derrière : Gurobi, HiGHS, SCIP… |
:::

### La version 10 déplace des modules {#version-10}

Fin décembre 2026, la version stable est la 9.15. La version 10 est en préversion depuis novembre. Nous avons essayé les deux :

::: {.tableau-empile .est-versions}
| Dans la version 9 | Dans la version 10 |
| :------------------------------ | :------------------------------ |
| `ortools.sat.python.cp_model` | au même endroit |
| `ortools.linear_solver.pywraplp` | `ortools.linear_solver.python.pywraplp` |
| `ortools.constraint_solver.pywrapcp`, pour les tournées | `ortools.routing.python.routing` |
:::

Les programmes de ce cours utilisent `cp_model`, et tournent dans les deux. En revanche, les exemples du guide de Google sur les tournées et les problèmes linéaires étaient encore écrits pour la version 9 quand nous les avons lus. Notez aussi l'écriture des noms : beaucoup de tutoriels disent `NewBoolVar` et `AddNoOverlap2D`. C'est l'ancienne forme de `new_bool_var` et `add_no_overlap_2d`.

> **À retenir.** Des entiers ou des choix : CP-SAT. Des quantités continues : Glop, puis PDLP si le problème est énorme. Et on n'arrondit pas : on pose le vrai problème.

[L'agent](#agent){.fiche-suite}

# L'agent

## Le modèle de langue traduit, le solveur cherche {#agent}

Un modèle de langue comprend « laisse-la de côté ». Un solveur, non. Un solveur explore des millions de possibilités sans en oublier. Un modèle de langue, non. Chacun fait donc ce qu'il sait faire :

| Qui | Fait quoi | Ce qui lui échappe |
| :---------------- | :------------------------------ | :------------------------------ |
| le modèle de langue | traduit la demande en contraintes, puis la réponse en phrase | une recherche un peu longue, et la preuve |
| le solveur | cherche, et dit ce qu'il a prouvé | le sens de la demande |
| le code | cherche les oublis dans la traduction, puis vérifie la solution | une consigne traduite de travers |
| vous | relisez ce qui a été compris | peu de choses, si la demande lue est affichée en clair |

C'est la règle du laboratoire, [le code garantit les chiffres, l'humain le sens](/methode.qmd#le-code-garantit-les-chiffres-lhumain-le-sens), appliquée à une décision.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>De la phrase au formulaire</strong> La première demande de notre essai, telle quelle. Elle porte sur huit questions, avec un autre tableau que celui du début.</figcaption>
<div class="skill-carte">
<div class="formulaire">
<p class="formulaire-demande">Choisis le moins de questions possible. Couvre chaque situation <mark data-lu="3">au moins une fois</mark>. <mark data-lu="5">N’utilise pas Q3</mark>, elle est périmée. <mark data-lu="6">Si tu prends Q5, ne prends pas Q8.</mark> <mark data-lu="4">Pour «&nbsp;absence&nbsp;», il faut au moins deux questions.</mark> Q7 est réservée à un autre test&nbsp;: <mark data-lu="5">laisse-la de côté</mark>.</p>
<dl class="formulaire-champs">
<div data-actif="3"><dt>minimum</dt><dd data-pas="3-">1</dd></div>
<div data-actif="4"><dt>exceptions</dt><dd data-pas="4-">absence&nbsp;: 2</dd></div>
<div data-actif="5"><dt>exclues</dt><dd data-pas="5-">Q3, Q7</dd></div>
<div data-actif="6"><dt>séparées</dt><dd data-pas="6-">Q5 et Q8</dd></div>
</dl>
<div class="duel-camp">
<p class="duel-nom">Du premier coup <span>le modèle de langue répond seul</span></p>
<p class="duel-choix" data-pas="2-">Q1, Q2, Q4, Q5, Q6</p>
<p class="duel-verdict est-faux" data-pas="2-">Permis, mais deux de trop</p>
</div>
<div class="duel-camp">
<p class="duel-nom">Avec le solveur <span>il remplit, le solveur cherche</span></p>
<p class="duel-choix" data-pas="7-">Q4, Q5, Q6</p>
<p class="duel-verdict est-juste" data-pas="7-">Prouvé&nbsp;: pas moins de trois</p>
</div>
</div>
<ol class="pas-textes">
<li><b>Une demande en français, avec cinq consignes.</b> On la confie à un petit modèle de langue. Le plus petit choix permis compte trois questions. À lui de le trouver.</li>
<li><b>Du premier coup, il en prend cinq.</b> Tout est couvert, aucune consigne n’est oubliée. Mais deux questions sont de trop, et rien dans sa réponse ne vous en avertit.</li>
<li><b>Avec l’outil, il ne cherche plus&nbsp;: il remplit un formulaire.</b> «&nbsp;Au moins une fois&nbsp;» devient un nombre, 1.</li>
<li><b>Une exception.</b> «&nbsp;Absence&nbsp;» demande deux questions au lieu d’une.</li>
<li><b>Deux façons de dire non.</b> Q3 est périmée, Q7 est réservée. Les phrases diffèrent, la consigne est la même&nbsp;: on les exclut. C’est le travail que le modèle de langue fait bien.</li>
<li><b>Une paire à séparer.</b> Q5 et Q8, jamais ensemble.</li>
<li><b>Le solveur cherche, puis le code contrôle.</b> Trois questions, et la preuve qu’on ne fera pas mieux.</li>
<li><b>Le modèle de langue reprend la parole.</b> Sa phrase, telle quelle&nbsp;: «&nbsp;Les questions Q4, Q5 et Q6 sont suffisantes pour couvrir toutes les situations demandées.&nbsp;»</li>
</ol>
</div>
<p class="skill-note">Qwen3.5-4B, sur un ordinateur sans carte graphique.</p>
</figure>
```

### Trente demandes, trois façons de répondre {#essai}

Une demande ne prouve rien. Nous en avons fabriqué trente, au hasard : à chaque fois huit questions, six situations, et des consignes en français. Sept sont impossibles. Pour chacune, nous connaissons toutes les bonnes réponses, trouvées en essayant les 256 choix.

Le même petit modèle de langue, Qwen3.5-4B, a reçu chaque demande de trois façons :

- **Du premier coup.** Il répond aussitôt par une liste de questions.
- **En raisonnant.** Il écrit ses étapes, puis il conclut.
- **Avec le solveur.** Il remplit le formulaire de la figure précédente, et le solveur cherche.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Trente demandes, une par une</strong> Un rond par demande, toujours à la même place. Le petit modèle de langue est le même partout.</figcaption>
<div class="skill-carte">
<div class="issues">
<p class="issues-tete" aria-hidden="true"><span>30 demandes à huit questions</span><span data-pas="5-">6 demandes à quarante questions</span></p>
<ol class="issues-rangs">
<li>
<p class="issues-nom"><b>Du premier coup</b> <span data-pas="2-">0 sur 30</span></p>
<ol class="issues-ronds" role="img" aria-label="Du premier coup&nbsp;: 0 réponse juste sur 30."><li style="--rang: 0"><i class="est-trop" data-pas="2-">+2</i></li><li style="--rang: 1"><i class="est-trop" data-pas="2-">+2</i></li><li style="--rang: 2"><i class="est-faux" data-pas="2-"></i></li><li style="--rang: 3"><i class="est-trop" data-pas="2-">+5</i></li><li style="--rang: 4"><i class="est-faux" data-pas="2-"></i></li><li style="--rang: 5"><i class="est-trop" data-pas="2-">+4</i></li><li style="--rang: 6"><i class="est-trop" data-pas="2-">+1</i></li><li style="--rang: 7"><i class="est-trop" data-pas="2-">+1</i></li><li style="--rang: 8"><i class="est-faux" data-pas="2-"></i></li><li style="--rang: 9"><i class="est-trop" data-pas="2-">+2</i></li><li style="--rang: 10"><i class="est-faux" data-pas="2-"></i></li><li style="--rang: 11"><i class="est-faux" data-pas="2-"></i></li><li style="--rang: 12"><i class="est-trop" data-pas="2-">+1</i></li><li style="--rang: 13"><i class="est-trop" data-pas="2-">+2</i></li><li style="--rang: 14"><i class="est-trop" data-pas="2-">+3</i></li><li style="--rang: 15"><i class="est-faux" data-pas="2-"></i></li><li style="--rang: 16"><i class="est-faux" data-pas="2-"></i></li><li style="--rang: 17"><i class="est-trop" data-pas="2-">+3</i></li><li style="--rang: 18"><i class="est-trop" data-pas="2-">+2</i></li><li style="--rang: 19"><i class="est-trop" data-pas="2-">+3</i></li><li style="--rang: 20"><i class="est-faux" data-pas="2-"></i></li><li style="--rang: 21"><i class="est-trop" data-pas="2-">+4</i></li><li style="--rang: 22"><i class="est-faux" data-pas="2-"></i></li><li class="est-vide" style="--rang: 23"><i class="est-faux" data-pas="2-"></i></li><li class="est-vide" style="--rang: 24"><i class="est-faux" data-pas="2-"></i></li><li class="est-vide" style="--rang: 25"><i class="est-faux" data-pas="2-"></i></li><li class="est-vide" style="--rang: 26"><i class="est-faux" data-pas="2-"></i></li><li class="est-vide" style="--rang: 27"><i class="est-faux" data-pas="2-"></i></li><li class="est-vide" style="--rang: 28"><i class="est-faux" data-pas="2-"></i></li><li class="est-vide" style="--rang: 29"><i class="est-faux" data-pas="2-"></i></li></ol>
<div class="issues-grandes" data-pas="5-">
<ol class="issues-ronds" role="img" aria-label="Sur les grandes demandes&nbsp;: 0 réponse juste sur 6."><li style="--rang: 0"><i class="est-faux" data-pas="5-"></i></li><li style="--rang: 1"><i class="est-faux" data-pas="5-"></i></li><li style="--rang: 2"><i class="est-faux" data-pas="5-"></i></li><li style="--rang: 3"><i class="est-faux" data-pas="5-"></i></li><li style="--rang: 4"><i class="est-faux" data-pas="5-"></i></li><li style="--rang: 5"><i class="est-faux" data-pas="5-"></i></li></ol>
<p>0 sur 6</p>
</div>
</li>
<li>
<p class="issues-nom"><b>En raisonnant</b> <span data-pas="3-">20 sur 30</span></p>
<ol class="issues-ronds" role="img" aria-label="En raisonnant&nbsp;: 20 réponses justes sur 30."><li style="--rang: 0"><i class="est-trop" data-pas="3-">+1</i></li><li style="--rang: 1"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 2"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 3"><i class="est-trop" data-pas="3-">+1</i></li><li style="--rang: 4"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 5"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 6"><i class="est-faux" data-pas="3-"></i></li><li style="--rang: 7"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 8"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 9"><i class="est-faux" data-pas="3-"></i></li><li style="--rang: 10"><i class="est-trop" data-pas="3-">+1</i></li><li style="--rang: 11"><i class="est-faux" data-pas="3-"></i></li><li style="--rang: 12"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 13"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 14"><i class="est-faux" data-pas="3-"></i></li><li style="--rang: 15"><i class="est-faux" data-pas="3-"></i></li><li style="--rang: 16"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 17"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 18"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 19"><i class="est-trop" data-pas="3-">+1</i></li><li style="--rang: 20"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 21"><i class="est-juste" data-pas="3-"></i></li><li style="--rang: 22"><i class="est-juste" data-pas="3-"></i></li><li class="est-vide" style="--rang: 23"><i class="est-juste" data-pas="3-"></i></li><li class="est-vide" style="--rang: 24"><i class="est-juste" data-pas="3-"></i></li><li class="est-vide" style="--rang: 25"><i class="est-faux" data-pas="3-"></i></li><li class="est-vide" style="--rang: 26"><i class="est-juste" data-pas="3-"></i></li><li class="est-vide" style="--rang: 27"><i class="est-juste" data-pas="3-"></i></li><li class="est-vide" style="--rang: 28"><i class="est-juste" data-pas="3-"></i></li><li class="est-vide" style="--rang: 29"><i class="est-juste" data-pas="3-"></i></li></ol>
<div class="issues-grandes" data-pas="5-">
<ol class="issues-ronds" role="img" aria-label="Sur les grandes demandes&nbsp;: 0 réponse juste sur 6."><li style="--rang: 0"><i class="est-coupe" data-pas="5-">…</i></li><li style="--rang: 1"><i class="est-coupe" data-pas="5-">…</i></li><li style="--rang: 2"><i class="est-coupe" data-pas="5-">…</i></li><li style="--rang: 3"><i class="est-coupe" data-pas="5-">…</i></li><li style="--rang: 4"><i class="est-coupe" data-pas="5-">…</i></li><li style="--rang: 5"><i class="est-coupe" data-pas="5-">…</i></li></ol>
<p>0 sur 6</p>
</div>
</li>
<li>
<p class="issues-nom"><b>Avec le solveur</b> <span data-pas="4-">25 sur 30</span></p>
<ol class="issues-ronds" role="img" aria-label="Avec le solveur&nbsp;: 25 réponses justes sur 30."><li style="--rang: 0"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 1"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 2"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 3"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 4"><i class="est-faux" data-pas="4-"></i></li><li style="--rang: 5"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 6"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 7"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 8"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 9"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 10"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 11"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 12"><i class="est-faux" data-pas="4-"></i></li><li style="--rang: 13"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 14"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 15"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 16"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 17"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 18"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 19"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 20"><i class="est-juste" data-pas="4-"></i></li><li style="--rang: 21"><i class="est-faux" data-pas="4-"></i></li><li style="--rang: 22"><i class="est-faux" data-pas="4-"></i></li><li class="est-vide" style="--rang: 23"><i class="est-juste" data-pas="4-"></i></li><li class="est-vide" style="--rang: 24"><i class="est-juste" data-pas="4-"></i></li><li class="est-vide" style="--rang: 25"><i class="est-juste" data-pas="4-"></i></li><li class="est-vide" style="--rang: 26"><i class="est-juste" data-pas="4-"></i></li><li class="est-vide" style="--rang: 27"><i class="est-faux" data-pas="4-"></i></li><li class="est-vide" style="--rang: 28"><i class="est-juste" data-pas="4-"></i></li><li class="est-vide" style="--rang: 29"><i class="est-juste" data-pas="4-"></i></li></ol>
<div class="issues-grandes" data-pas="5-">
<ol class="issues-ronds" role="img" aria-label="Sur les grandes demandes&nbsp;: 4 réponses justes sur 6."><li style="--rang: 0"><i class="est-juste" data-pas="5-"></i></li><li style="--rang: 1"><i class="est-juste" data-pas="5-"></i></li><li style="--rang: 2"><i class="est-faux" data-pas="5-"></i></li><li style="--rang: 3"><i class="est-faux" data-pas="5-"></i></li><li style="--rang: 4"><i class="est-juste" data-pas="5-"></i></li><li style="--rang: 5"><i class="est-juste" data-pas="5-"></i></li></ol>
<p>4 sur 6</p>
</div>
</li>
</ol>
<ul class="issues-legende"><li><i class="est-juste"></i>juste</li><li><i class="est-trop">+2</i>permis, deux de trop</li><li><i class="est-faux"></i>faux</li><li><span class="est-vide"></span>aucun choix possible</li><li><i class="est-coupe">…</i>coupé avant la fin</li></ul>
</div>
<ol class="pas-textes">
<li><b>Trente demandes, tirées au sort.</b> Vingt-trois ont au moins une bonne réponse. Les sept autres, en pointillé, n’en ont aucune&nbsp;: il faut alors répondre «&nbsp;impossible&nbsp;».</li>
<li><b>Du premier coup, rien de juste.</b> Quatorze choix respectent les consignes, mais ils sont trop grands. Et le modèle de langue n’a jamais dit «&nbsp;impossible&nbsp;».</li>
<li><b>On lui demande de raisonner par écrit.</b> Vingt réponses justes. Quand il se trompe, c’est presque toujours d’une question en trop, ou d’une situation mal couverte.</li>
<li><b>Il remplit le formulaire, et le solveur cherche.</b> Vingt-cinq réponses justes. Les cinq erreurs viennent du formulaire.</li>
<li><b>Quarante questions au lieu de huit.</b> En raisonnant, le modèle de langue n’a jamais fini&nbsp;: ses 3&#8239;000 tokens étaient épuisés. Le solveur, lui, ne ralentit pas. Ses deux erreurs viennent encore du formulaire.</li>
</ol>
</div>
<p class="skill-note">Qwen3.5-4B en 4 bits, avec llama.cpp (version b13636), à température 0 et un seul essai par demande. En raisonnant, il écrit ses étapes dans la réponse, sans son mode de réflexion intégré&nbsp;: 2&#8239;000 tokens au plus, 3&#8239;000 pour les grandes demandes.</p>
</figure>
```

| Réponses justes | un choix, sur 23 | impossible, sur 7 | total, sur 30 |
| :-------------------------- | ---------------: | -----------------: | -------------: |
| Du premier coup | 0 | 0 | **0** |
| En raisonnant | 14 | 6 | **20** |
| Avec le solveur | 19 | 6 | **25** |

Du premier coup, le modèle de langue propose souvent un choix permis. Mais ce choix compte de une à cinq questions de trop, et rien dans sa réponse ne vous en avertit. Il n'a jamais répondu « impossible » non plus : les sept fois, il a donné une liste, avec la même assurance.

Il suffit pourtant de lui demander d'écrire ses étapes, et il réussit vingt fois. L'effet est connu [depuis 2022](https://arxiv.org/abs/2201.11903). À l'époque, seuls les modèles de langue d'environ cent milliards de paramètres en profitaient. Le nôtre en compte quatre. Encore faut-il lui laisser la place d'écrire : avec 500 tokens, les huit réponses essayées étaient coupées avant la fin. Nous lui en avons donné 2 000.

Trente demandes, c'est peu. L'[intervalle de Wilson](/notions/intervalle-de-wilson.md) à 95 % va de 0 à 11 % du premier coup, de 49 à 81 % en raisonnant, de 66 à 93 % avec le solveur. Les deux dernières fourchettes se recouvrent. Demande par demande, dix ne sont réussies qu'avec le solveur, et cinq qu'en raisonnant. Si les deux façons se valaient, le hasard donnerait un écart au moins aussi net trois fois sur dix (test exact de McNemar, *p* = 0,30). Sur huit questions, nous ne pouvons donc pas affirmer que le solveur fait mieux.

### Alors, pourquoi un solveur ? {#raisonner}

Sur huit questions, un modèle de langue qui raisonne a donc réussi deux fois sur trois. Le solveur garde trois avantages.

**Sa preuve n'est pas un texte.** Voici deux conclusions du modèle de langue, telles quelles :

| Ce qu'il conclut | Ce qu'il en est |
| :------------------------------------------ | :---------------------- |
| « Donc le minimum est 4 questions : Q1 (ou Q6), Q3, Q4, Q8. » | juste |
| « Donc le minimum est 2 questions : Q4 et Q6. » | faux : il en faut trois |

La même phrase, la même assurance. Dans la seconde, il a sauté une des six situations, « deux serres », dès sa première liste. La suite est logique, mais elle répond à un autre problème. Pour s'en apercevoir, il faut reprendre ses étapes une par une, le tableau sous les yeux. Un solveur, lui, ne saute pas une contrainte écrite.

**Il supporte les grands problèmes.** Nous avons préparé six demandes plus grandes : quarante questions et douze situations, soit plus de mille milliards de choix. Du premier coup, le modèle de langue cite presque toutes les questions. En raisonnant, il n'est jamais arrivé au bout : les six réponses ont été coupées à 3 000 tokens. Sur la première, il tenait alors un choix permis de treize questions, quand dix suffisent. Avec le solveur, quatre réponses sur six sont justes. Les deux autres ont la même cause : une consigne oubliée dans le formulaire.

**Il va vite.** En raisonnant, le modèle de langue écrit environ mille tokens par demande, soit trois minutes sur un ordinateur sans carte graphique. Avec le formulaire, une centaine de tokens suffisent, et la réponse arrive en une demi-minute. Le solveur n'y compte que pour une dizaine de millisecondes, à huit questions comme à quarante.

### Un problème résolu, mais pas le vôtre {#traduction}

Cinq réponses restent fausses avec le solveur. Aucune ne vient de lui : les cinq fois, le formulaire était mal rempli. Voici la fin de la demande 25, telle quelle :

> « Q8 est réservée à un autre test : laisse-la de côté. Pour « moyenne », il faut au moins deux questions. Q4 et Q6 se ressemblent trop : jamais les deux ensemble. Si tu prends Q2, ne prends pas Q5. »

Et voici ce que l'outil a répondu :

```text
Demande lue : {'moyenne': 1,
'évolution': 1, 'unité': 1,
'absence': 1, 'deux serres': 1,
'piège': 1} ; exclues : ['Q8'] ;
séparées : [['Q4', 'Q6']].
3 questions : Q1, Q2, Q5.
PROUVÉ : aucun choix plus petit
ne convient.
```

Comparez. Deux consignes ont disparu : le minimum de « moyenne », et la paire Q2, Q5. Avec elles, la bonne réponse était « impossible ». Le solveur ne s'est pas trompé. Il a prouvé le minimum d'un problème que personne n'avait posé.

En plus du minimum commun, les trente demandes contiennent 91 consignes. Le petit modèle de langue en a bien traduit 78. Les 31 interdictions simples sont toutes passées. Ce qui casse, ce sont les règles plus fines. « Jamais les deux ensemble » devient une interdiction pure et simple. Un minimum de deux disparaît, ou passe à une autre situation.

Une consigne ratée sur sept, cela paraît peu. Mais il y en a trois par demande en moyenne. Résultat : onze formulaires faux sur trente. Six fois, l'erreur n'a rien changé à la réponse. C'était de la chance.

Au moment de conclure, le modèle de langue avait pourtant la demande sous les yeux. Sur les cinq réponses fausses, il en a recopié quatre sans rien dire. Une seule fois, il a vu que le choix de l'outil ne respectait pas les consignes. Il en a proposé un autre, permis, mais plus grand que nécessaire.

### Qui relit le formulaire ? {#relire}

Quelqu'un doit donc comparer la ligne « Demande lue » avec la demande. Nous avons essayé deux relecteurs.

**Le même modèle de langue.** Sur les quinze premières demandes, nous lui avons fait comparer les deux, consigne par consigne. Cinq formulaires étaient faux. Il en a corrigé un, et il en a gâché un autre, qui était juste. Devant une exigence qu'il avait lui-même inventée, il conclut : « Aucune correction n'est nécessaire. » L'essai est petit. Mais une [étude présentée à ICLR 2024](https://arxiv.org/abs/2310.01798) a observé la même chose sur quatre modèles de langue, dont GPT-4 : quand ils se relisent sans avis extérieur, leurs résultats baissent.

**Quelques lignes de code.** Le code ne comprend pas la demande, mais il sait y chercher des noms. Une question ou une situation citée d'un côté doit l'être aussi de l'autre. Sinon, l'outil refuse le formulaire, et dit ce qui manque ou ce qui est en trop.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Un refus qui aide</strong> La demande 7 de notre essai, du premier formulaire au bon.</figcaption>
<div class="skill-carte">
<div class="formulaire est-relu">
<p class="formulaire-demande">Choisis le moins de questions possible. Couvre chaque situation au moins une fois. Pour <mark data-lu="2">«&nbsp;piège&nbsp;»</mark>, il faut au moins deux questions. N’utilise pas <mark data-lu="2">Q6</mark>, elle est périmée. <mark data-lu="2">Q1</mark> et <mark data-lu="2">Q5</mark> se ressemblent trop&nbsp;: jamais les deux ensemble. La situation <mark data-lu="2 4-6">«&nbsp;absence&nbsp;»</mark> doit être couverte au moins deux fois.</p>
<dl class="formulaire-champs">
<div><dt>minimum</dt><dd>1</dd></div>
<div data-actif="6"><dt>exceptions</dt><dd><mark data-lu="3">piège</mark>&nbsp;: 2<span data-pas="6-">, absence&nbsp;: 2</span></dd></div>
<div><dt>exclues</dt><dd><mark data-lu="3">Q6</mark></dd></div>
<div><dt>séparées</dt><dd><mark data-lu="3">Q1</mark> et <mark data-lu="3">Q5</mark></dd></div>
</dl>
<div class="noms">
<p>Cités dans la demande</p>
<ol>
<li><b data-pas="2-">piège</b><i data-pas="4-"></i><b data-pas="3-">piège</b></li>
<li><b data-pas="2-">Q6</b><i data-pas="4-"></i><b data-pas="3-">Q6</b></li>
<li><b data-pas="2-">Q1</b><i data-pas="4-"></i><b data-pas="3-">Q1</b></li>
<li><b data-pas="2-">Q5</b><i data-pas="4-"></i><b data-pas="3-">Q5</b></li>
<li data-actif="4-5"><b data-pas="2-">absence</b><i data-pas="6-"></i><b class="est-vide" data-pas="3-5">rien</b><b data-pas="6-">absence</b></li>
</ol>
<p>Cités dans le formulaire</p>
</div>
<div class="duel-camp">
<p class="duel-nom">Ce que l’outil répond</p>
<div class="refus-dit">
<div data-pas="1"><p class="duel-choix">Q1, Q2, Q4, Q7, Q8</p><p class="duel-verdict est-juste">Prouvé&nbsp;: pas moins de cinq</p></div>
<div data-pas="2-4"><p class="refus-attente">Le contrôle passe d’abord. Le solveur attend.</p></div>
<div data-pas="5-6"><p class="duel-choix">Formulaire refusé</p><p class="duel-verdict est-faux">Dans la demande, mais pas dans le formulaire&nbsp;: absence</p></div>
<div data-pas="7"><p class="duel-choix">Q1, Q2, Q3, Q4, Q7, Q8</p><p class="duel-verdict est-juste">Prouvé&nbsp;: pas moins de six</p></div>
</div>
</div>
</div>
<ol class="pas-textes">
<li><b>Cinq questions, et la preuve.</b> Voilà ce que l’outil répondait sans contrôle. Le formulaire a l’air complet.</li>
<li><b>Le code relève les noms cités dans la demande.</b> Il y en a cinq. Il ne cherche pas à comprendre les phrases.</li>
<li><b>Il fait de même dans le formulaire.</b> Il n’en trouve que quatre.</li>
<li><b>Il compare.</b> «&nbsp;Absence&nbsp;» n’est que d’un côté&nbsp;: une consigne s’est perdue en route.</li>
<li><b>L’outil refuse, et dit ce qui manque.</b> Le solveur n’a encore rien cherché.</li>
<li><b>Le modèle de langue relit, et complète.</b> «&nbsp;Absence&nbsp;» demande au moins deux questions.</li>
<li><b>Les noms concordent, le solveur cherche.</b> Six questions, et c’est prouvé. Cinq l’était aussi. Les deux preuves sont justes, mais une seule répond à la demande.</li>
</ol>
</div>
</figure>
```

Le modèle de langue reçoit alors l'avis extérieur qui lui manquait. Cela ne suffit pas toujours. Nous avons rejoué les neuf formulaires que ce contrôle refuse. Quatre sont devenus justes. Trois n'ont jamais été acceptés. Et deux ont passé le contrôle en restant faux. Dans l'un, la demande disait : « Si tu prends Q1, ne prends pas Q6. » Le formulaire, lui, écartait Q6 dans tous les cas. Le code a réclamé Q1. Le modèle de langue a ajouté la paire, sans retirer l'interdiction. Il a satisfait le contrôle, pas la demande.

Nous avons réglé ce contrôle en regardant les erreurs des trente demandes. Le noter sur les mêmes serait flatteur. Nous en avons donc tiré trente nouvelles, pour une seule mesure :

| Trente demandes nouvelles | Sans contrôle | Avec contrôle |
| :------------------------------------------ | ----------: | ----------: |
| Réponse juste | 27 | 27 |
| Réponse fausse, annoncée comme prouvée | 3 | 1 |
| Demande rendue à une personne | 0 | 2 |

Pas une bonne réponse de plus. Le contrôle a pourtant bien travaillé : il a repéré sept des neuf formulaires faux, et n'a refusé aucun des vingt et un justes. Grâce à lui, deux réponses fausses sont devenues justes. Mais deux autres demandes, dont la réponse était juste par chance, n'ont jamais obtenu de formulaire accepté.

Voilà ce qu'apporte un contrôle : moins de réponses fausses dites avec assurance, contre quelques « je ne sais pas » à traiter à la main. C'est souvent une bonne affaire. Mais trois erreurs contre une, sur trente demandes, ne suffisent pas à le démontrer.

**Ce que le code ne voit pas.** La réponse fausse qui reste vient d'une consigne retournée. « Q3 et Q4 se ressemblent trop : jamais les deux ensemble » est devenu « ni Q3, ni Q4 ». Les noms sont là, mais dans la mauvaise case. Et nos demandes facilitent la tâche du code, car elles nomment tout exactement comme le tableau. Devant « la question sur les capteurs en panne », il serait perdu. La ligne « Demande lue » reste donc là, pour une personne.

<details class="fiche-question est-seule">
<summary>Deux formulaires ont passé le contrôle en restant faux. Quelle vérification de plus les aurait arrêtés ?</summary>

Compter. Q6 est citée une fois dans la demande, et deux fois dans le formulaire : écartée d'un côté, en paire de l'autre. L'idée nous est venue avant de lire les réponses aux trente demandes nouvelles. Nous pouvons donc l'essayer sur elles : le décompte repère huit formulaires faux sur neuf, au lieu de sept, et ne refuse toujours aucun formulaire juste.

</details>

### Un formulaire vaut mieux qu'une page blanche {#formulaire}

Nos premiers essais étaient bien plus mauvais. L'outil acceptait alors du texte libre, comme « absence=2, piège=2 ». Le petit modèle de langue y recopiait l'exemple donné dans la description, ou la liste entière des situations. Trois changements, faits ensemble, ont tout débloqué :

- **Des listes fermées.** Le modèle de langue ne peut nommer qu'une question ou une situation qui existe. Le serveur l'y oblige, mot par mot.
- **Aucun exemple à recopier.** La description dit ce que contient le champ, et rien d'autre. Un exemple devient vite une réponse.
- **Un écho.** L'outil commence sa réponse par « Demande lue : », suivi de ce qu'il a compris. C'est la seule ligne qui permette à quelqu'un de voir l'erreur.

Une liste fermée a un revers. Nous avons demandé d'écarter Q12, qui n'existe pas. Obligé de choisir dans la liste, le petit modèle de langue a écarté Q1. Il n'avait aucun moyen de répondre « je ne connais pas Q12 ». C'est encore au code de le voir : la demande ne parle pas de Q1, donc le formulaire est refusé.

<details class="skill-details">
<summary>Afficher <code>choisir.py</code> (76 lignes)</summary>

```python
"""Un outil pour un agent : choisir le moins de questions possible.
   python3 choisir.py    (il résout l'exemple du cours)"""
from ortools.sat.python import cp_model

TABLE = {                              # question : situations couvertes
    "Q1": ["moyenne", "évolution", "unité"], "Q2": ["moyenne", "absence"],
    "Q3": ["évolution", "deux serres"], "Q4": ["unité", "piège"],
    "Q5": ["évolution", "absence"], "Q6": ["moyenne", "piège"],
    "Q7": ["unité", "deux serres"], "Q8": ["moyenne", "unité"]}
SITUATIONS = ["moyenne", "évolution", "unité", "absence", "deux serres",
              "piège"]
SECONDES = 10                          # au-delà, on rend ce que l'on a

# 1. Le formulaire : tout ce que le modèle a le droit de demander
QUESTION = {"type": "string", "enum": list(TABLE)}
SITUATION = {"type": "string", "enum": SITUATIONS}
FORMULAIRE = {"type": "object", "required": [
    "minimum", "exceptions", "exclues", "separees"], "properties": {
    "minimum": {"type": "integer", "description":
        "combien de fois couvrir chaque situation, au moins"},
    "exceptions": {"type": "array", "description":
        "les situations pour lesquelles la demande fixe un autre minimum",
        "items": {"type": "object", "required": ["situation", "minimum"],
                  "properties": {"situation": SITUATION,
                                 "minimum": {"type": "integer"}}}},
    "exclues": {"type": "array", "items": QUESTION, "description":
        "les questions que la demande interdit"},
    "separees": {"type": "array", "description":
        "les paires de questions à ne jamais prendre ensemble",
        "items": {"type": "array", "items": QUESTION,
                  "minItems": 2, "maxItems": 2}}}}

def choisir(minimum, exceptions, exclues, separees):
    "Trouve le plus petit choix de questions, et dit si c'est prouvé."
    besoin = dict.fromkeys(SITUATIONS, minimum)
    besoin.update({e["situation"]: e["minimum"] for e in exceptions})

    # 2. Le problème : des variables, des contraintes, un objectif
    modele = cp_model.CpModel()
    prise = {q: modele.new_bool_var(q) for q in TABLE}
    for s, fois in besoin.items():
        modele.add(sum(prise[q] for q in TABLE if s in TABLE[q]) >= fois)
    for q in exclues:
        modele.add(prise[q] == 0)
    for a, b in separees:
        modele.add_at_most_one(prise[a], prise[b])
    modele.minimize(sum(prise.values()))
    solveur = cp_model.CpSolver()
    solveur.parameters.max_time_in_seconds = SECONDES
    statut = solveur.solve(modele)

    # 3. Le statut d'abord, la solution ensuite
    lu = (f"Demande lue : {besoin} ; exclues : {exclues or 'aucune'} ; "
          f"séparées : {separees or 'aucune'}.\n")
    if statut == cp_model.INFEASIBLE:
        return lu + "IMPOSSIBLE, et c'est prouvé : aucun choix ne convient."
    if statut not in (cp_model.OPTIMAL, cp_model.FEASIBLE):
        return lu + "INCONNU : rien trouvé, rien prouvé dans le temps donné."
    choix = [q for q in TABLE if solveur.value(prise[q])]

    # 4. Le contrôle : relire la solution sans le solveur
    assert all(sum(s in TABLE[q] for q in choix) >= fois
               for s, fois in besoin.items())
    assert not set(choix) & set(exclues)
    assert not any({a, b} <= set(choix) for a, b in separees)
    borne = round(solveur.best_objective_bound)
    fin = ("PROUVÉ : aucun choix plus petit ne convient."
           if statut == cp_model.OPTIMAL else
           f"NON PROUVÉ : il en faut au moins {borne}.")
    return lu + f"{len(choix)} questions : {', '.join(choix)}. {fin}"

if __name__ == "__main__":
    print(choisir(1, [], [], []))
    print(choisir(1, [{"situation": "piège", "minimum": 2}], ["Q3"],
                  [["Q2", "Q7"]]))
    print(choisir(2, [], ["Q5"], []))
```

</details>

Lancé seul, il résout trois exemples, dont un impossible. Pour le donner à un agent, il suffit de le brancher sur le [mini-harness](/notions/harness-d-agent.md#essayer) d'un cours précédent. Le contrôle des noms se place à cet endroit, où l'on a sous la main la demande et le formulaire.

<details class="skill-details">
<summary>Afficher <code>brancher.py</code> (50 lignes)</summary>

```python
"""L'outil choisir, donné à un agent, avec une relecture par le code.
   mini_harness.py et choisir.py sont dans le même dossier."""
import re
from itertools import chain

import mini_harness as harness
from choisir import FORMULAIRE, SITUATIONS, TABLE, choisir

DEMANDE = ("Couvre chaque situation au moins une fois, avec le moins de "
           "questions possible. Q3 est périmée, ne la prends pas. Pour "
           "« piège », il faut au moins deux questions.")
ACCEPTES = []                          # les formulaires sans écart

def ecarts(minimum, exceptions, exclues, separees):
    "Les noms de la demande absents du formulaire, puis l'inverse."
    cites = {nom for nom in [*TABLE, *SITUATIONS]
             if re.search(rf"\b{nom}\b", DEMANDE)}
    ecrits = {*exclues, *chain(*separees), *(
        e["situation"] for e in exceptions if e["minimum"] != minimum)}
    return sorted(cites - ecrits), sorted(ecrits - cites)

def choisir_relu(**formulaire):
    "Trouve le plus petit choix de questions, et dit si c'est prouvé."
    oublis, ajouts = ecarts(**formulaire)
    if not oublis and not ajouts:
        ACCEPTES.append(formulaire)
        return choisir(**formulaire)
    refus = "FORMULAIRE REFUSÉ. "
    if oublis:
        refus += ("Dans la demande, mais pas dans le formulaire : "
                  + ", ".join(oublis) + ". ")
    if ajouts:
        refus += ("Dans le formulaire, mais pas dans la demande : "
                  + ", ".join(ajouts) + ". ")
    return refus + ("Relis la demande, puis appelle l'outil de nouveau "
                    "avec le formulaire corrigé.")

harness.OUTILS = {"choisir": choisir_relu}
harness.schema = lambda outil: {"type": "function", "function": {
    "name": "choisir", "description": outil.__doc__,
    "parameters": FORMULAIRE}}
harness.CONSIGNE = (
    "Tu choisis des questions d'évaluation. L'outil choisir connaît déjà "
    "le tableau et fait la recherche. Remplis son formulaire avec les "
    "contraintes de la demande, puis réponds en une phrase.")

if __name__ == "__main__":
    reponse = harness.boucle(DEMANDE)
    print(reponse if ACCEPTES else
          "Aucun formulaire accepté : une personne doit relire.")
```

</details>

On pourrait aussi servir l'outil par [MCP](/notions/mcp.md#serveur), pour s'en servir partout.

### Il dit avoir appelé l'outil {#appel}

Raisonner aide. Pourquoi ne pas demander au modèle de langue d'écrire d'abord les consignes, une par une, et de remplir le formulaire ensuite ? Nous l'avons essayé sur les trente demandes nouvelles. Vingt formulaires sont exacts, contre vingt et un sans ce détour. Cinq demandes y gagnent un formulaire exact, six le perdent. Rien ne montre donc que ce détour aide.

Cette liberté a aussi un prix. Deux fois, le modèle de langue a écrit, et n'a jamais appelé l'outil. Voici pourtant comment il conclut la quatrième demande :

> « L'outil a trouvé le choix optimal : Q1, Q2, Q4, Q7. Ce choix est prouvé […]. »

Rien n'a été calculé, et trois questions suffisaient. La phrase, elle, est impeccable. Seule la trace de l'échange, gardée par le [harness](/notions/harness-d-agent.md#idee), montre ce qui s'est passé : aucun appel, donc aucune preuve. `brancher.py` compte donc les appels, pas les promesses. Quand aucun formulaire n'a été accepté, il écarte la réponse, et rend la demande à une personne.

### Et si le modèle de langue écrivait le programme ? {#ecrire}

Notre outil ne sait résoudre qu'une sorte de problème. L'autre voie est plus libre : laisser le modèle de langue écrire lui-même les variables et les contraintes. La recherche y travaille. Le banc d'essai [DCP-Bench-Open](https://arxiv.org/abs/2506.06052) lui soumet des problèmes connus, décrits en phrases : avec les meilleurs réglages, 91 % des programmes sont justes. [MCP-Solver](https://arxiv.org/abs/2501.00539) branche un solveur par [MCP](/notions/mcp.md), et valide le modèle à chaque modification.

| | Remplir un formulaire | Écrire le programme |
| :---------------- | :------------------------------ | :------------------------------ |
| Problèmes possibles | un seul, prévu d'avance | presque tous |
| Ce qui peut mal tourner | une consigne mal recopiée | aussi une contrainte fausse, ou oubliée |
| Ce qu'il faut relire | un écho de deux lignes | tout le programme |
| Quand le choisir | une tâche qui revient souvent | une exploration, relue par quelqu'un qui sait modéliser |

Même à 91 %, un programme sur onze est faux. Et rien ne l'empêche d'afficher le même `OPTIMAL` rassurant.

> **À retenir.** Le solveur garantit la réponse au problème écrit. Que ce soit le problème posé, personne ne le garantit. Faites chercher les oublis par le code, et affichez ce qui a été compris, pour qu'une personne puisse le relire.

[Le résultat](#resultat){.fiche-suite}

# Le résultat

## Optimal ne veut pas dire représentatif {#resultat}

Revenons aux 200 questions. Le solveur en retient 25, et chaque situation est testée. Peut-on mesurer sur ces 25 questions le taux de réussite de l'assistant ? C'est tentant, et c'est faux.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Le hasard se compense, le biais reste</strong> Des assistants fictifs, un peu plus fragiles sur les situations rares. Chacun est mesuré sur 25&nbsp;questions, puis comparé à son vrai taux de réussite sur les 200. Au trait, l’erreur est nulle.</figcaption>
<div class="skill-carte">
<div class="biais">
<div class="biais-cadre">
<div class="biais-rang">
<p class="biais-nom">25 questions tirées au sort <span class="biais-dit"><span data-pas="1-3">erreur moyenne&nbsp;: <b data-valeurs="-1.8 -0.7 -0.1 -0.1">−0,1</b> points</span><span data-pas="4"><b>4,1</b> situations par question</span></span></p>
<ol class="biais-barres"><li style="--v: 0" data-valeurs="0 0 0 0"></li><li style="--v: 0" data-valeurs="0 0 0 0"></li><li style="--v: 0" data-valeurs="0 0 0 0"></li><li style="--v: 0" data-valeurs="0 0 0 0"></li><li style="--v: 0.2" data-valeurs="0 0 0.2 0.2"></li><li style="--v: 0.7" data-valeurs="0 1 0.7 0.7"></li><li style="--v: 2.1" data-valeurs="0 3 2.1 2.1"></li><li style="--v: 5.2" data-valeurs="5 5.5 5.2 5.2"></li><li style="--v: 11.4" data-valeurs="20 14.5 11.4 11.4"></li><li style="--v: 18.1" data-valeurs="15 16.5 18.1 18.1"></li><li style="--v: 20.3" data-valeurs="35 19.5 20.3 20.3"></li><li style="--v: 21.6" data-valeurs="15 22 21.6 21.6"></li><li style="--v: 13.2" data-valeurs="10 15 13.2 13.2"></li><li style="--v: 5.6" data-valeurs="0 2.5 5.6 5.6"></li><li style="--v: 1.4" data-valeurs="0 0.5 1.4 1.4"></li><li style="--v: 0.1" data-valeurs="0 0 0.1 0.1"></li><li style="--v: 0" data-valeurs="0 0 0 0"></li><li style="--v: 0" data-valeurs="0 0 0 0"></li></ol>
<i class="biais-moyenne" style="--v: -0.1" data-valeurs="-1.8 -0.7 -0.1 -0.1"></i>
</div>
<div class="biais-rang est-optimal">
<p class="biais-nom">25 questions choisies par le solveur <span class="biais-dit"><span data-pas="1-3">erreur moyenne&nbsp;: <b data-valeurs="-6.6 -8 -8.8 -8.8">−8,8</b> points</span><span data-pas="4"><b>5,3</b> situations par question</span></span></p>
<ol class="biais-barres"><li style="--v: 0" data-valeurs="0 0 0 0"></li><li style="--v: 0.1" data-valeurs="0 0 0.1 0.1"></li><li style="--v: 0.6" data-valeurs="0 1.5 0.6 0.6"></li><li style="--v: 1.5" data-valeurs="5 0.5 1.5 1.5"></li><li style="--v: 3.3" data-valeurs="5 1 3.3 3.3"></li><li style="--v: 7.5" data-valeurs="0 9 7.5 7.5"></li><li style="--v: 12.2" data-valeurs="10 12 12.2 12.2"></li><li style="--v: 16.7" data-valeurs="10 16 16.7 16.7"></li><li style="--v: 19.7" data-valeurs="10 18 19.7 19.7"></li><li style="--v: 17.6" data-valeurs="20 17 17.6 17.6"></li><li style="--v: 11.2" data-valeurs="25 13.5 11.2 11.2"></li><li style="--v: 6.6" data-valeurs="10 8 6.6 6.6"></li><li style="--v: 2.4" data-valeurs="5 2.5 2.4 2.4"></li><li style="--v: 0.5" data-valeurs="0 1 0.5 0.5"></li><li style="--v: 0.1" data-valeurs="0 0 0.1 0.1"></li><li style="--v: 0" data-valeurs="0 0 0 0"></li><li style="--v: 0" data-valeurs="0 0 0 0"></li><li style="--v: 0" data-valeurs="0 0 0 0"></li></ol>
<i class="biais-moyenne" style="--v: -8.8" data-valeurs="-6.6 -8 -8.8 -8.8"></i>
</div>
<ol class="biais-axe" aria-hidden="true"><li style="--v: -30">−30</li><li style="--v: -20">−20</li><li style="--v: -10">−10</li><li style="--v: 0">0</li><li style="--v: 10">+10</li><li style="--v: 20">+20</li></ol>
</div>
</div>
<ol class="pas-textes">
<li><b>Vingt assistants.</b> Chaque barre compte ceux qui ont la même erreur, en points. À gauche du trait, le taux est sous-estimé. À cette taille, on ne peut pas encore conclure.</li>
<li><b>Deux cents.</b> En haut, les erreurs se répartissent des deux côtés du trait. En bas, elles penchent à gauche.</li>
<li><b>Quatre mille.</b> Au tirage au sort, les erreurs se compensent. Avec les jeux du solveur, il manque presque 9&nbsp;points en moyenne, et ajouter des assistants n’y change rien&nbsp;: c’est un biais.</li>
<li><b>D’où vient-il&nbsp;?</b> Pour en prendre peu, le solveur choisit des questions qui cumulent les situations&nbsp;: 5,3 en moyenne, contre 4,1 dans le lot. Elles sont plus difficiles, et le taux baisse.</li>
</ol>
</div>
<p class="skill-note">Simulation sur les 200&nbsp;questions de l’exemple. Chaque situation ajoute son risque d’échec&nbsp;: 2 % pour la plus fréquente, 10 % pour la plus rare.</p>
</figure>
```

Le solveur n'a pas mal travaillé. Nous lui avons demandé le moins de questions possible, et il a choisi les plus chargées. Un échantillon choisi pour son efficacité n'est pas un petit portrait de l'ensemble. La situation la plus rare occupe 2 % de la réserve, et 12 % du jeu retenu.

> **Attention.** Ajouter des assistants ne corrige rien. Un écart dû au hasard diminue quand on accumule les mesures. Un biais, lui, devient seulement plus net.

### Tirer d'abord, compléter ensuite {#recette}

On peut avoir les deux, un taux honnête et une couverture complète. L'ordre compte :

1. **Tirez au sort** 50 questions sur les 200.
2. **Mesurez le taux** sur ces 50 questions, et sur elles seules. Donnez-le avec son [intervalle](/notions/intervalle-de-wilson.md).
3. **Imposez-les au solveur**, et demandez-lui le plus petit complément qui couvre tout :

   ```python
   for q in tirees:
       modele.add(prise[q] == 1)
   ```
4. **Lisez les questions ajoutées une par une.** Elles servent à trouver des défauts, pas à calculer un taux.

Sur notre exemple, il faut ajouter de 5 à 11 questions selon le tirage. Et la mesure n'a plus de biais. Les statisticiens connaissent une version plus fine, le *tirage équilibré*, qui tire au sort tout en respectant des totaux connus : la [méthode du cube](https://doi.org/10.1093/biomet/91.4.893) en est la référence.

### Plusieurs réponses, toutes les meilleures {#plusieurs}

Dans le petit exemple, deux choix de trois questions couvrent tout. Sur les 200 questions, nous avons compté plus de 500 jeux de 25 questions en trente secondes, et nous nous sommes arrêtés là. Le solveur en rend un, sans dire qu'il y en a d'autres.

Ce n'est pas un défaut, c'est une place libre. Donnez un second critère. Par exemple, éviter les questions déjà posées la dernière fois :

```python
solveur.solve(modele)
# La taille est acquise…
modele.add(sum(prise.values()) == round(solveur.objective_value))
# … et le second critère départage
modele.minimize(sum(prise[q] for q in deja_posees))
solveur.solve(modele)
```

Avec Q2 et Q3 déjà posées, notre petit exemple passe à Q5, Q6 et Q7.

### Le même programme, une autre réponse {#reproduire}

Relancez un solveur, et la réponse peut changer. Sur un problème de 1 000 questions, avec huit recherches menées de front, vingt-neuf lancements nous ont donné quatre jeux différents. Tous de la même taille, tous prouvés. L'explication est simple : la première recherche qui aboutit l'emporte, et ce n'est pas toujours la même.

Pour retrouver le même résultat, demandez une seule recherche et fixez la graine :

```python
solveur.parameters.num_workers = 1
solveur.parameters.random_seed = 2026
```

C'est souvent plus lent. Et cela ne vaut que pour la même version, sur le même type de machine, prévient la [documentation](https://github.com/google/or-tools/blob/main/ortools/sat/docs/troubleshooting.md). La seule vraie parade est plus simple : **enregistrez la solution**, pas seulement le programme qui l'a trouvée. Et dans vos tests, vérifiez la taille et les contraintes, jamais la liste exacte.

Un modèle de langue a ce travers lui aussi, y compris à température 0. Nous avons relancé la demande 18 de notre [essai](#essai), seule cette fois. Au bout de quelques lignes, le raisonnement prend un autre chemin : 910 tokens au lieu de 1 012, pour la même réponse fausse. La première fois, le serveur traitait six demandes de front. Or ses calculs [ne sont pas garantis au bit près](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md) quand la taille du lot change. Gardez donc aussi les réponses brutes de vos essais, pas seulement leur note.

### Avant de publier une solution {#publier}

- Le statut est écrit à côté du résultat, avec la borne s'il n'est pas `OPTIMAL`.
- La solution est relue par un contrôle qui n'utilise pas le solveur.
- L'énoncé est relu par quelqu'un, règle par règle.
- La solution, la version d'OR-Tools et les paramètres sont enregistrés.
- Aucun taux n'est calculé sur un échantillon choisi par optimisation.

> **À retenir.** « Optimal » répond à la question écrite, et à elle seule. Ni représentatif, ni unique, ni bien posé : ces trois vérifications restent à faire.

[Vérifier](#verifier){.fiche-suite}

# Vérifier

## Avez-vous compris ? {#verifier}

Répondez à voix haute avant d'ouvrir. Si une réponse vous surprend, l'onglet concerné est en lien.

<details class="fiche-question">
<summary>Un algorithme glouton donne 26 questions, un solveur 25. Pourquoi l'écart d'une seule question n'est-il pas l'essentiel ?</summary>

Parce que le glouton ne dit rien de ses 26. Peut-être existait-il une solution à 20 : il n'en saurait rien. Le solveur, lui, a prouvé que 24 est impossible. On sait qu'il est inutile de chercher encore. ([L'idée](#idee))

</details>

<details class="fiche-question">
<summary>Comment écririez-vous, pour CP-SAT, « si je prends Q1, je prends aussi Q6 » ?</summary>

Avec une inégalité : x₁ ≤ x₆. Si x₁ vaut 1, x₆ doit valoir 1. Si x₁ vaut 0, x₆ reste libre. En Python : `modele.add(prise["Q1"] <= prise["Q6"])`, ou plus lisible, `modele.add_implication(prise["Q1"], prise["Q6"])`. ([Le modèle](#modele))

</details>

<details class="fiche-question">
<summary>Le solveur a trouvé 13, et sa borne est à 11. Que savez-vous ? Que ne savez-vous pas ?</summary>

La bonne réponse est 11, 12 ou 13. Vous ne savez pas laquelle. Mais vous savez que la solution en main est au pire à deux questions du minimum. Cela suffit souvent pour décider. ([La recherche](#borne))

</details>

<details class="fiche-question">
<summary><span>Après dix secondes, le statut est <code>UNKNOWN</code>. Votre programme affiche « aucune solution ». Où est l'erreur ?</span></summary>

Il confond « je n'ai rien trouvé » et « il n'y a rien ». Seul `INFEASIBLE` permet de dire qu'aucune solution n'existe. Avec `UNKNOWN`, il faut plus de temps, ou un modèle mieux écrit. ([La preuve](#preuve))

</details>

<details class="fiche-question">
<summary>Glop vous conseille 2,67 bacs de cactus. Vous arrondissez à 3. Que risquez-vous ?</summary>

Deux choses. D'abord de sortir de ce qui est permis : ici, 3 bacs de cactus et 5 de fougères demandent 27 m², et la serre en a 26. Ensuite de passer à côté du meilleur plan, qui est ailleurs : 5 et 2. ([Les solveurs](#solveurs))

</details>

<details class="fiche-question">
<summary><span>Un agent répond « Q1, Q2 et Q5, c'est le choix optimal », et le solveur a bien rendu <code>OPTIMAL</code>. Que relisez-vous avant de le croire ?</span></summary>

La ligne « Demande lue ». Le solveur a peut-être résolu à la perfection un problème où il manque une de vos consignes. C'est arrivé dans notre essai. ([L'agent](#traduction))

</details>

<details class="fiche-question">
<summary>Vous lisez onze erreurs, puis vous écrivez un contrôle. Il en attrape neuf. Pouvez-vous annoncer « neuf sur onze » ?</summary>

Pas comme une mesure. Vous l'avez réglé sur ces erreurs-là : il les connaît. Il faut des demandes nouvelles, que ni vous ni lui n'avez vues, et une seule mesure. C'est la séparation habituelle entre le jeu qui sert à régler et celui qui sert à mesurer. Chez nous, la vraie mesure a donné sept sur neuf. ([L'agent](#relire))

</details>

<details class="fiche-question">
<summary>Un modèle de langue démontre, étape par étape, qu'il faut au moins quatre questions. Comment vérifier sans tout relire ?</summary>

En cherchant un choix de trois questions. S'il en existe un, le montrer suffit, et la démonstration tombe. C'est arrivé dès la première demande de notre essai : Q4, Q5 et Q6 suffisaient. S'il n'en existe pas, vous ne le saurez qu'après les avoir tous essayés. Il faut alors relire chaque étape, ou confier le calcul au solveur. ([L'agent](#raisonner))

</details>

<details class="fiche-question">
<summary>Vous mesurez 73 % de réussite sur les 25 questions choisies par le solveur. Quel taux annoncez-vous ?</summary>

Aucun. Ces questions ont été choisies parce qu'elles cumulent les situations : elles sont plus difficiles que la moyenne. Dans notre simulation, le vrai taux était de 82 %. Tirez des questions au sort pour mesurer, et gardez les autres pour chercher des défauts. ([Le résultat](#recette))

</details>

### Pièges à éviter

- **Lire la solution avant le statut.** Quand il n'y a pas de solution, vous lisez du bruit, sans aucun message d'erreur.
- **Écrire un nombre à virgule dans CP-SAT.** Multipliez par 10, 100 ou 1 000, et gardez la même échelle partout.
- **Limiter le temps, puis oublier la borne.** `FEASIBLE` sans la borne, c'est une solution sans mode d'emploi.
- **Écrire un test qui attend une solution précise.** Il cassera à la prochaine version, sans que rien ne soit faux.
- **Prendre « c'est le minimum » pour une preuve.** Un modèle de langue l'écrit aussi quand il se trompe. Cherchez un choix plus petit, ou faites faire le calcul.
- **Croire une phrase qui cite l'outil.** Le modèle de langue peut l'écrire sans l'avoir appelé. Regardez la trace.
- **Faire relire une traduction par celui qui l'a faite.** Un contrôle extérieur, même tout simple, en voit davantage.
- **Sortir le solveur pour rien.** S'il y a vingt possibilités, essayez-les toutes : trois lignes suffisent, et la preuve est immédiate.

## Références

- Google (2026). *OR-Tools*. <https://developers.google.com/optimization> — **Ce qu'on y apprend :** un guide par famille de problèmes, avec des exemples complets en quatre langages.
- Google (2026). *CP-SAT : documentation du dépôt*. <https://github.com/google/or-tools/tree/main/ortools/sat/docs> — **Ce qu'on y apprend :** des recettes de modélisation, et une page de dépannage qui explique ce qui est reproductible et ce qui ne l'est pas.
- Krupke, D. (2026). *The CP-SAT Primer*. <https://d-krupke.github.io/cpsat-primer/> — **Ce qu'on y apprend :** le cours le plus complet sur CP-SAT, du premier modèle à la lecture du journal.
- Perron, L., Didier, F. et Gay, S. (2023). *The CP-SAT-LP Solver*. <https://doi.org/10.4230/LIPIcs.CP.2023.3> — **Ce qu'on y apprend :** par les auteurs du solveur, comment les contraintes, la logique et le simplexe travaillent ensemble.
- Applegate, D. et coll. (2021). *Practical Large-Scale Linear Programming using Primal-Dual Hybrid Gradient*. <https://arxiv.org/abs/2106.04756> — **Ce qu'on y apprend :** la méthode derrière PDLP, et pourquoi elle passe à l'échelle.
- MiniZinc (2026). *MiniZinc Challenge 2026, results*. <https://www.minizinc.org/challenge/2026/results/> — **Ce qu'on y apprend :** les médailles par catégorie, et les solveurs qui ont tourné hors concours.
- Michailidis, K., Tsouros, D. et Guns, T. (2026). *DCP-Bench-Open*. <https://arxiv.org/abs/2506.06052> — **Ce qu'on y apprend :** ce que valent les modèles de langue quand ils écrivent eux-mêmes les contraintes.
- Huang, J. et coll. (2024). *Large Language Models Cannot Self-Correct Reasoning Yet*. <https://arxiv.org/abs/2310.01798> — **Ce qu'on y apprend :** pourquoi un modèle de langue se relit mal, et ce qui change avec un avis extérieur.
- Wei, J. et coll. (2022). *Chain-of-Thought Prompting Elicits Reasoning in Large Language Models*. <https://arxiv.org/abs/2201.11903> — **Ce qu'on y apprend :** pourquoi demander les étapes avant la réponse, et cette réserve des auteurs : rien ne garantit que les étapes soient justes.
- Kambhampati, S. et coll. (2024). *LLMs Can't Plan, But Can Help Planning in LLM-Modulo Frameworks*. <https://arxiv.org/abs/2402.01817> — **Ce qu'on y apprend :** le partage de cette page, poussé plus loin : le modèle de langue propose, des vérificateurs extérieurs disposent.
- Szeider, S. (2025). *MCP-Solver*. <https://arxiv.org/abs/2501.00539> — **Ce qu'on y apprend :** brancher un solveur sur un modèle de langue par MCP, et valider à chaque pas.
- Deville, J.-C. et Tillé, Y. (2004). *Efficient balanced sampling: the cube method*. <https://doi.org/10.1093/biomet/91.4.893> — **Ce qu'on y apprend :** tirer au sort en respectant des totaux connus, sans fausser la mesure.

[Revenir au début](#idee){.fiche-suite .est-retour}

:::::

::::::

```{=html}
<script src="pas-a-pas.js" defer></script>
```
