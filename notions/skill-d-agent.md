---
title: "Skill d'agent"
subtitle: "Un savoir-faire rangé dans un dossier, étudié sur les 31 skills du dépôt wisdom"
date: 2026-12-23
toc: true
toc-depth: 3
---

*Ce cours explique ce qu'est un skill, comment un agent s'en sert, et comment savoir s'il vaut la peine d'être installé. Il s'appuie sur un cas réel : [wisdom](https://github.com/alexewerlof/wisdom), un dépôt public de 31 skills écrit par Alex Ewerlöf, ingénieur spécialisé dans la fiabilité des systèmes.*

*Nous l'avons lu et mesuré le 23 décembre 2026 (commit `184ef7c`). Les tailles sont estimées à quatre caractères par token, et les calculs se refont avec les [deux scripts donnés à la fin](#scripts).*

> **En bref.** Un skill est un dossier d'instructions que l'agent n'ouvre qu'au besoin : une courte description d'abord, puis un mode d'emploi, puis une page ou deux. Wisdom est un bon dépôt pour apprendre à en écrire : ses skills sont courts, ils tranchent, et tous suivent le même plan. Deux réserves : l'une de ses formules se trompe d'un facteur 13, et rien ne montre encore que ses skills améliorent les réponses. **Lisez-le, puis essayez un skill à la fois.**

## Le dépôt en un coup d'œil

Wisdom réunit 31 skills en six domaines. Chacun est un dossier : un mode d'emploi, `SKILL.md`, et de 5 à 23 pages de référence. Tout est en anglais et en Markdown, sans aucun programme à exécuter. La licence Apache 2.0 permet de copier et de modifier, à condition de citer l'auteur.

| Domaine | Skills | Ce qu'on y trouve |
| ------------ | --- | ----------------------------- |
| Systèmes d'IA | 6 | architecture, petits modèles, modèles locaux, sécurité, plusieurs agents ensemble, adoption |
| Fiabilité | 4 | objectifs de service, budget d'erreur, résistance aux pannes, exploitation |
| Écrits de travail | 9 | décision, essai, conception, besoin, relecture avant mise en service |
| Rôle technique | 5 | poste d'expert, prise de fonction, clarté, attention |
| Stratégie | 4 | cap technique, carte du terrain, dette, méthodes copiées sans les comprendre |
| Équipes | 3 | qui répond de quoi, découpage des équipes, plateformes |

Si vous travaillez avec des données et des modèles, lisez dans cet ordre :

1. `ai-systems-architecture` : choisir la forme la plus simple qui suffit, avant de parler d'agents ;
2. `multi-agent-reliability` : ce qui casse quand plusieurs modèles travaillent ensemble, en corrigeant [sa formule du vote](#vote) ;
3. `poc` : cadrer un essai qui a le droit d'échouer ;
4. `service-level-modeling`, puis `slo-error-budgets` : dire ce que « fiable » veut dire, et le chiffrer ;
5. `slm-harness` : faire travailler un petit modèle sans qu'il tourne en rond.

Les trois derniers domaines visent surtout de grandes organisations d'ingénierie : gardez-les pour plus tard.

## Comment ça marche

> **Définition.** Un *skill* est un dossier qui contient au moins un fichier `SKILL.md` : un nom, une description qui dit quand s'en servir, puis des instructions. Il peut aussi contenir des pages de référence et des scripts. Le format est ouvert : [une même spécification](https://agentskills.io/specification) sert à de nombreux agents.

Un skill dit *comment faire*, pas ce qui est vrai ni ce qui s'est passé. C'est ce qu'on appelle une [mémoire procédurale](/notions/memoire-d-agent.md#procedurale), l'une des quinze du cours Mémoire d'agent.

### Trois lectures, de plus en plus précises

Un modèle ne connaît d'une tâche que ce qu'on lui met sous les yeux : son contexte. Y verser les 31 dossiers coûterait 254 000 tokens à chaque conversation, et noierait l'essentiel. Le format prévoit donc trois lectures, et l'agent s'arrête dès qu'il en sait assez.

```{=html}
<figure class="skill-figure">
<figcaption><strong>31 descriptions lues, 2 fichiers ouverts sur 239</strong> Chaque colonne est un skill&nbsp;: son <code>SKILL.md</code> en haut, puis ses pages de référence, un rectangle par fichier. En corail, ce que lit un agent à qui l’on demande de fiabiliser trois modèles qui votent.</figcaption>
<div class="skill-carte">
<div class="skill-depot">
<div class="skill-plan" aria-hidden="true">
<span>IA</span><s></s><span>Fiabilité</span><s></s><span>Écrits</span><s></s><span>Rôle</span><s></s><span>Stratégie</span><s></s><span>Équipes</span>
<i class="est-lu" style="--n: 5"><b>1</b><b>2</b><b>3</b></i><i style="--n: 9"></i><i style="--n: 6"></i><i style="--n: 6"></i><i style="--n: 5"></i><i style="--n: 5"></i><s></s>
<i style="--n: 23"></i><i style="--n: 9"></i><i style="--n: 9"></i><i style="--n: 8"></i><s></s>
<i style="--n: 8"></i><i style="--n: 6"></i><i style="--n: 6"></i><i style="--n: 6"></i><i style="--n: 6"></i><i style="--n: 6"></i><i style="--n: 6"></i><i style="--n: 6"></i><i style="--n: 6"></i><s></s>
<i style="--n: 7"></i><i style="--n: 7"></i><i style="--n: 6"></i><i style="--n: 6"></i><i style="--n: 6"></i><s></s>
<i style="--n: 5"></i><i style="--n: 5"></i><i style="--n: 5"></i><i style="--n: 5"></i><s></s>
<i style="--n: 5"></i><i style="--n: 5"></i><i style="--n: 5"></i>
</div>
<p class="skill-part"><strong>2,2&#8239;%</strong> <span>du texte est lu&nbsp;: <span>5&#8239;685 tokens sur 253&#8239;984</span></span></p>
</div>
<ol class="skill-etapes">
<li>
<p class="skill-tete"><b><span class="visually-hidden">Lecture </span>1</b> <strong>Les descriptions</strong> <span>2&#8239;630 tokens</span></p>
<p>Au démarrage, l’agent ne lit que le nom et la description des 31&nbsp;skills.</p>
</li>
<li>
<p class="skill-tete"><b><span class="visually-hidden">Lecture </span>2</b> <strong>Un mode d’emploi</strong> <span>1&#8239;597 tokens</span></p>
<p>La demande correspond à l’une d’elles&nbsp;: il ouvre le <code>SKILL.md</code> de <code>multi-agent-reliability</code>.</p>
</li>
<li>
<p class="skill-tete"><b><span class="visually-hidden">Lecture </span>3</b> <strong>Une référence</strong> <span>1&#8239;458 tokens</span></p>
<p>Ce fichier en annonce cinq, avec leur taille et leur usage. La question n’en demande qu’une&nbsp;: <code>multi-agent-patterns.md</code>.</p>
</li>
</ol>
</div>
<p class="skill-note">Trajet prévu par le format, et non relevé sur un agent. Avec un vrai découpage en tokens (o200k), la part lue est de 2,1&#8239;%.</p>
</figure>
```

Vous pouvez nommer vous-même le skill à ouvrir. Sinon, **c'est le modèle qui choisit, et il ne connaît que les descriptions.** D'où deux pannes propres aux skills. Une description trop vague, et le dossier ne s'ouvre jamais. Deux descriptions voisines, et le mauvais s'ouvre.

### Skill, consigne, recherche ou outil ?

| Vous voulez donner à l'agent… | Le bon support | Pourquoi |
| --------------------- | ----------------- | ----------------- |
| une règle valable à chaque échange | les instructions permanentes, comme `AGENTS.md` | toujours lues, donc courtes |
| une façon de faire, utile de temps en temps | un skill | lu au besoin |
| un fait, parmi beaucoup de documents | la recherche documentaire (RAG) | le passage est retrouvé, puis cité |
| une action, ou une donnée qui change | un outil, local ou fourni par un serveur MCP | du code répond à chaque appel |

Wisdom résume bien la différence : la recherche documentaire étend ce que l'agent *sait* ; les skills et les outils étendent ce qu'il *sait faire*.

> **Attention.** Un skill reste un texte : le modèle peut mal le comprendre, ou l'oublier en route. Une règle qui doit tenir à chaque fois s'écrit dans le code, pas dans un skill. Le cours [Agent de codage](/notions/agent-de-codage.md#conseiller) montre à quel endroit.

## Ce que wisdom fait bien

Les 31 skills suivent le même plan, et c'est d'abord ce plan qu'il faut étudier.

- **Une description qui aiguille.** Chacune tient en 300 caractères environ : ce que fait le skill, puis quand l'utiliser (*Use when…*). Un programme les compare deux à deux et signale celles qui se ressemblent trop.
- **Un sommaire qui annonce le prix.** Chaque page de référence est présentée avec sa taille en tokens et le cas où l'ouvrir. La consigne suit : une ou deux pages, pas plus.
- **Des règles qui tranchent.** Pas de leçon sur ce que le modèle sait déjà, mais des refus motivés. `decision-record`, par exemple, interdit de rédiger avant d'avoir posé ses questions, et impose de comparer chaque option à celle de ne rien faire.
- **Le droit de ne pas savoir.** Tous demandent d'écrire `[DATA NEEDED]` (donnée manquante) plutôt que d'inventer un chiffre.
- **Une grille de relecture.** Un fichier `rubric.md` liste les défauts à chercher avant de rendre le travail.
- **Une taille surveillée.** À chaque modification, un programme refuse un `SKILL.md` de plus de 150 lignes, un lien cassé ou une page que rien ne cite.

Cette sobriété semble payer. Dans SkillsBench, une étude sur 87 tâches, les skills courts ou de taille moyenne font gagner de 19 à 21,5 points de réussite. Les plus longs n'apportent presque rien, mais cinq tâches seulement permettent d'en juger (Li *et al.*, 2026).

## Cinq idées à garder

### La logique dans le code

« *Sortez la logique du prompt et mettez-la dans le code. Traitez le modèle de langue comme un appel de fonction puissant, mais capricieux.* » (`multi-agent-reliability`, notre traduction)

Au code reviennent les droits, les validations, les reprises après échec, les plafonds de dépense et l'état du travail. Au modèle, la langue : comprendre une demande, extraire, résumer, rédiger. C'est la règle de notre laboratoire depuis la [séance 4](/cours/seance-04-cours.md#chapitre-10) : le modèle écrit des appels, le code les exécute.

### Dire combien d'erreurs on accepte

C'est la spécialité de l'auteur. « Fiable » ne veut rien dire sans un chiffre. `service-level-modeling` part de ce qui gêne l'usager et en tire un indicateur, le SLI (*service level indicator*) : la part des demandes bien traitées. `slo-error-budgets` fixe ensuite un objectif, le SLO (*service level objective*), jamais 100 %, et en déduit un **budget d'erreur**. Viser 99 %, c'est accepter une réponse fausse sur cent. Tant qu'il reste du budget, on peut faire évoluer le système ; quand il est épuisé, on répare d'abord.

Dans une chaîne, les taux de réussite se multiplient. Un agent qui enchaîne cinq étapes, chacune réussie à 95 %, ne va au bout sans faute que 77 fois sur 100 (0,95^5^), si leurs erreurs sont indépendantes. Retirer une étape vaut donc autant que la rendre parfaite.

### Vérifier, du moins cher au plus cher

Qui contrôle ce qu'un modèle produit ? Wisdom range les vérificateurs dans cet ordre :

1. **un programme** : format, types, tests, requête SQL lancée à blanc, calcul refait ;
2. **un jeu de référence** : une centaine de cas réels au moins, rejoués à chaque changement ;
3. **un modèle juge**, d'une autre famille que le modèle jugé, avec une grille écrite ;
4. **une personne**, pour ce qui ne se rattrape pas.

On ne fait appel au suivant que pour ce que le précédent ne sait pas voir. Une personne à qui l'on demande de tout valider finit par tout approuver.

### Arrêter une boucle sans demander son avis au modèle

Un agent qui tourne en rond ressemble à un agent qui travaille. `slm-harness` l'arrête par du code, sans appel de modèle supplémentaire :

| Ce que le code observe | Ce qu'il fait |
| ------------------- | ------------------------- |
| le même appel revient | il rend le résultat déjà obtenu, avec un avertissement |
| quatre lectures de suite, sans rien produire | il retire les outils de lecture |
| trois résultats presque identiques | il demande de répondre, sans outil |
| trop d'étapes, ou trop de temps | il arrête, et rend le travail partiel |

Ces seuils sont des points de départ. L'auteur demande de les régler sur les traces de votre agent.

### Fixer l'échec avant l'essai

`poc` refuse un essai sans date de fin, sans responsable du démontage, ou dont l'hypothèse ne pourrait pas être démentie. Il exige **deux seuils écrits d'avance** : celui du succès et celui de l'échec. C'est la logique d'un protocole, celle que nous suivons depuis la [séance 2](/cours/seance-02-cours.md#chapitre-4).

## Ce que nous avons vérifié

Un texte sûr de lui n'est pas forcément exact. Nous avons donc refait un calcul et examiné les tests.

### Une formule à corriger {#vote}

Pour fiabiliser une réponse, wisdom conseille de faire voter plusieurs modèles et de suivre la majorité. Si chacun se trompe une fois sur cinq, l'erreur de trois modèles indépendants tomberait à 0,2^3^ = 0,8 %.

Le calcul est juste, mais il répond à une autre question. 0,8 %, c'est la probabilité que **les trois** se trompent. Or une majorité se trompe dès que **deux** modèles se trompent.

> **Formule.** Trois modèles indépendants, chacun faux avec la probabilité *p*, une question à deux réponses : la majorité est fausse avec la probabilité 3*p*^2^(1 − *p*) + *p*^3^. Pour *p* = 0,2, cela fait 0,096 + 0,008 = **10,4 %**, treize fois plus que 0,8 %.

D'où vient l'erreur ? L'auteur donne un indice [dans son essai](https://blog.alexewerlof.com/p/multi-agent-system-reliability) : il reconnaît là le calcul des *composite SLO*, qui sert à combiner la fiabilité de plusieurs serveurs. Trois serveurs de secours indépendants tombent ensemble avec la probabilité *p*^3^, et c'est bien ce qui compte, car **un seul** survivant suffit pour répondre. Dans un vote, un seul modèle qui a raison ne suffit pas : il en faut deux, et rien ne dit lesquels.

```{=html}
<figure class="skill-figure">
<figcaption><strong>Trois votants divisent l’erreur par&nbsp;2, pas par&nbsp;25</strong> Part de réponses fausses selon le nombre de modèles qui votent, sur une question à deux réponses, quand chacun se trompe une fois sur cinq.</figcaption>
<div class="skill-carte skill-vote">
<ul class="skill-legende">
<li class="est-formule"><span>la formule du dépôt, <i>p</i><sup>N</sup></span></li>
<li class="est-libre">la majorité, si les erreurs sont indépendantes</li>
<li class="est-liee">la majorité, si les erreurs sont liées</li>
</ul>
<div class="skill-courbes" role="img" aria-label="Avec trois modèles, la formule annonce 0,8&nbsp;% d’erreur. La majorité en laisse 10,4&nbsp;% si les erreurs sont indépendantes, 16,4&nbsp;% si elles sont liées. Avec onze modèles, il en reste 1,2&nbsp;% et 13,6&nbsp;%.">
<ul class="skill-echelle"><li style="--y: 0%">0</li><li style="--y: 25%">5</li><li style="--y: 50%">10</li><li style="--y: 75%">15</li><li style="--y: 100%">20&#8239;%</li></ul>
<svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><path d="M0 0H100M0 25H100M0 50H100M0 75H100M0 100H100"/><polyline class="est-formule" points="0,0 20,96 40,99.84 60,99.99 80,100 100,100"/><polyline class="est-libre" points="0,0 20,48 40,71.04 60,83.33 80,90.21 100,94.17"/><polyline class="est-liee" points="0,0 20,18.08 40,24.85 60,28.35 80,30.5 100,31.95"/></svg>
<ol class="skill-colonnes">
<li style="--x: 0%"><b class="est-depart" style="--y: 100%"><span>20&#8239;%</span></b><span>1</span></li>
<li class="est-cas" style="--x: 20%"><b class="est-formule" style="--y: 4%"><span>0,8&#8239;%</span></b><b class="est-libre" style="--y: 52%"><span>10,4&#8239;%</span></b><b class="est-liee" style="--y: 81.92%"><span>16,4&#8239;%</span></b><span>3</span></li>
<li style="--x: 40%"><b class="est-formule" style="--y: 0.16%"><span>0,03&#8239;%</span></b><b class="est-libre" style="--y: 28.96%"><span>5,8&#8239;%</span></b><b class="est-liee" style="--y: 75.15%"><span>15,0&#8239;%</span></b><span>5</span></li>
<li style="--x: 60%"><b class="est-formule" style="--y: 0%"><span>0,001&#8239;%</span></b><b class="est-libre" style="--y: 16.67%"><span>3,3&#8239;%</span></b><b class="est-liee" style="--y: 71.65%"><span>14,3&#8239;%</span></b><span>7</span></li>
<li style="--x: 80%"><b class="est-formule" style="--y: 0%"><span>≈&nbsp;0</span></b><b class="est-libre" style="--y: 9.79%"><span>2,0&#8239;%</span></b><b class="est-liee" style="--y: 69.5%"><span>13,9&#8239;%</span></b><span>9</span></li>
<li class="est-fin" style="--x: 100%"><b class="est-formule" style="--y: 0%"></b><b class="est-libre" style="--y: 5.83%"><span>1,2&#8239;%</span></b><b class="est-liee" style="--y: 68.05%"><span>13,6&#8239;%</span></b><span>11</span></li>
</ol>
</div>
<p class="skill-abscisse" aria-hidden="true">nombre de modèles qui votent</p>
</div>
<p class="skill-note">Erreurs liées&nbsp;: quand un modèle se trompe, un autre se trompe aussi dans 44&#8239;% des cas, au lieu de 20&#8239;%. C’est une hypothèse choisie pour l’exemple (loi bêta-binomiale, corrélation de 0,3), pas une mesure.</p>
</figure>
```

<details class="skill-details">
<summary>Voir toutes les valeurs</summary>

| Modèles | Formule | Indépendantes | Liées |
| ---: | ---: | ---: | ---: |
| 1 | 20 % | 20 % | 20 % |
| 3 | 0,8 % | 10,4 % | 16,4 % |
| 5 | 0,03 % | 5,8 % | 15,0 % |
| 7 | 0,001 % | 3,3 % | 14,3 % |
| 9 | ≈ 0 | 2,0 % | 13,9 % |
| 11 | ≈ 0 | 1,2 % | 13,6 % |

</details>

L'indépendance est elle-même un pari. Les modèles apprennent sur des textes voisins et butent souvent sur les mêmes questions. Dans une étude portant sur 14 042 questions à quatre choix, deux modèles qui se trompent donnent la même mauvaise réponse 60 % du temps, contre 33 % au hasard (Kim *et al.*, 2025). Quand les erreurs sont liées, ajouter des votants ne sert bientôt plus à rien : avec cent un modèles, notre exemple garderait 12,3 % d'erreurs.

**Que faire ?** Changer la règle, pas le nombre de votants. Ne gardez une réponse que si les trois modèles sont d'accord, et confiez les autres questions à une personne. La formule redevient alors exacte : si les erreurs sont indépendantes, 0,8 % des questions reçoivent une réponse fausse ; dans notre exemple d'erreurs liées, 5 %. Rapporté aux seules réponses gardées, cela fait 1,5 % et 7,5 %. Le prix est clair, lui aussi : de 34 à 48 % des questions restent à traiter à la main. Le désaccord devient un signal, au lieu d'être effacé par le vote.

Soyons justes : wisdom prévient qu'il faut des modèles différents, interrogés sans se voir. Et sur une question ouverte, deux modèles qui se trompent peuvent donner deux réponses différentes : le vote échoue, mais cela se voit. Le risque est entier sur une question à deux réponses, comme le tri de messages indésirables que l'auteur cite en exemple.

### Des tests qui contiennent leurs réponses {#tests}

Wisdom fournit un banc d'essai, et c'est une bonne idée. Trente et une questions sont posées avec et sans le skill. Les réponses sont notées par des motifs à retrouver, puis par un modèle juge. Mais ce juge suit la grille `rubric.md`, que le skill a mise sous les yeux du modèle : **le barème est distribué avec le sujet.** Nous avons compté les motifs trouvés dans trois textes, sans appeler aucun modèle :

| Texte noté | Motifs trouvés |
| ------------------------------- | ------------- |
| le skill lui-même, recopié | 114 sur 114 |
| la question, simplement répétée | 54 sur 114 |
| un autre skill, en moyenne | 47 % |

Une bonne note dirait que le modèle a suivi le skill. Elle ne dirait pas que sa réponse est meilleure. Et le dépôt ne publie aucun résultat.

Le test d'aiguillage est lui aussi trop facile. Ses 63 demandes directes reprennent les mots des descriptions : un simple comptage de mots trouve le bon skill 63 fois sur 63. La documentation du format [conseille au contraire](https://agentskills.io/skill-creation/optimizing-descriptions) des demandes qui décrivent le besoin sans le nommer.

### Ce que mesurent les études

Les skills aident-ils, en général ? Deux études de 2026 donnent deux réponses.

- **SkillsBench** (Li *et al.*) : 87 tâches variées, un gain moyen de 16,6 points de réussite, et 13 tâches où le skill fait perdre.
- **SWE-Skills-Bench** (Han *et al.*) : 98 skills publics de développement logiciel, un gain moyen de 0,3 point. Quatre aident, deux nuisent, et 92 n'ont pas d'effet mesurable.

La seconde explique ce qui fait la différence. Un skill aide quand il apporte **une étape que le modèle aurait oubliée**. Il nuit quand ses gabarits, trop précis, prennent le pas sur la demande. Et l'effet mesuré avec un agent ne prédit presque pas l'effet obtenu avec un autre : personne ne peut donc mesurer à votre place.

## Notre avis

| Critère | Ce que nous avons vu | Avis |
| ---------- | ------------------------------- | ------------ |
| Fond | l'expérience d'un praticien : des règles qui tranchent, des refus argumentés | solide |
| Forme | 31 dossiers bâtis pareil, courts, contrôlés par un programme | exemplaire |
| Exactitude | une formule à corriger, des chiffres ronds sans source | à vérifier |
| Preuves | des tests qui mesurent l'obéissance, aucun résultat publié | trop minces |
| Recul | un seul auteur, quatre commits en deux jours | trop tôt pour juger |

**Oui, c'est un dépôt de qualité**, à lire comme le carnet d'un ingénieur expérimenté, et non comme une source. Nous en retenons surtout la forme et cinq idées. Nous n'avons pas mesuré l'effet de ses skills sur des réponses : cela se fait avec votre modèle, sur vos tâches.

## En pratique

### Lire avant d'installer

Un skill est un texte auquel l'agent obéit, avec vos droits. Sur 31 132 skills publics analysés, 26 % présentaient au moins une faille, plus souvent quand ils embarquent des scripts (Liu *et al.*, 2026). Ceux de wisdom ne contiennent que du texte : il suffit de les lire, et la plupart se lisent en moins de vingt minutes.

### Copier un seul skill

```bash
git clone https://github.com/alexewerlof/wisdom
git -C wisdom checkout 184ef7c
mkdir -p mon-projet/.agents/skills
cp -r wisdom/skills/poc mon-projet/.agents/skills/
```

Le dossier `.agents/skills/` est une convention que beaucoup d'agents reconnaissent ; le vôtre peut en attendre un autre. La deuxième ligne fige la version que vous avez lue : une mise à jour changerait les consignes de l'agent sans vous prévenir. C'est le principe du *vendoring*, [présenté dans la veille](/veille/index.qmd#lien-cynkra-com-blog-2026-12-14-vendoring-one-commit-at-a-time). Si votre projet est public, joignez les fichiers `LICENSE` et `NOTICE`, et signalez vos modifications.

### L'essayer à l'aveugle

1. Réunissez vingt tâches tirées de votre travail.
2. Écrivez la grille de notation **avant** d'ouvrir le skill.
3. Lancez chaque tâche deux fois, dans une conversation neuve : avec le skill, puis sans.
4. Mélangez les réponses et comparez-les deux à deux, sans savoir laquelle vient du skill.
5. Comptez ses victoires. Les égalités ne comptent pas.

> **Exemple.** Sur 20 tâches, il faut 15 victoires pour écarter le hasard (test des signes, seuil de 5 %). Sur 10 tâches, il en faut 9. Huit ne suffisent pas : leur [intervalle de Wilson](/notions/intervalle-de-wilson.md), de 49 % à 94 %, contient encore 50 %, le résultat du pile ou face.

Un petit essai laisse aussi passer de vrais progrès. Un skill qui gagne réellement 7 fois sur 10 ne franchit ce seuil que dans 15 % des essais de 10 tâches, 42 % des essais de 20, et 78 % des essais de 50. C'est la comparaison appariée de la [séance 2](/cours/seance-02-cours.md#chapitre-7).

### Écrire le sien

Un bon skill est petit. Celui-ci, écrit pour ce cours, relit les taux de réussite mesurés sur trop peu d'essais. Il tient en deux fichiers, `SKILL.md` et `scripts/wilson.py`, dans un dossier nommé `lire-un-taux` :

```markdown
---
name: lire-un-taux
description: >-
  Relit un taux de réussite mesuré sur peu d'essais. À utiliser
  quand un texte annonce un pourcentage de réussite ou d'erreur,
  ou conclut qu'une méthode « marche » après quelques essais.
---

# Lire un taux

## Règles

- Un taux sans son nombre d'essais ne se commente pas : écrire
  `[EFFECTIF MANQUANT]` et demander le chiffre.
- L'intervalle se calcule avec `scripts/wilson.py`, jamais de tête.
- Aucun échec observé ne veut pas dire aucun échec possible.

## Étapes

1. Relever chaque taux, avec ses succès et ses essais.
2. Pour chacun, lancer `python3 scripts/wilson.py <succès> <essais>`.
3. Dire ce que l'intervalle permet de conclure, puis ce qu'il ne
   permet pas.

## Hors sujet

Comparer deux taux demande un autre calcul : le signaler et
s'arrêter là.
```

```python
"""Intervalle de Wilson à 95 %. Exemple : python3 wilson.py 8 10"""
import sys
from math import sqrt

succes, essais = int(sys.argv[1]), int(sys.argv[2])
z, taux = 1.96, succes / essais
base = 1 + z**2 / essais
centre = (taux + z**2 / (2 * essais)) / base
variance = taux * (1 - taux) / essais + z**2 / (4 * essais**2)
demi = z / base * sqrt(variance)
print(f"{succes} sur {essais} : {taux:.0%},",
      f"intervalle de {centre - demi:.0%} à {centre + demi:.0%}")
```

On y retrouve ce qui précède : une description qui dit quand l'ouvrir, trois règles qui tranchent, le droit d'écrire `[EFFECTIF MANQUANT]`, un calcul confié au code, une limite annoncée.

Nous l'avons essayé une fois, avec un petit modèle, sur un texte qui annonçait « 90 % des cas », « 7 sur 10 » et « aucun échec sur 12 essais ». Il a réclamé l'effectif du premier taux, lancé le script pour les deux autres (de 40 % à 89 %, puis de 76 % à 100 %) et refusé de les comparer. Une réussite sur un essai : le script vous dira ce que cela prouve.

## Pièges et bonnes pratiques

- **Tout installer d'un coup.** Les 31 descriptions coûtent 2 630 tokens à chaque conversation, qu'elles servent ou non. Et trop de skills se gênent : dans SkillsBench, le gain passe de 19 points avec deux ou trois skills à 10 points avec quatre ou plus.
- **Prendre un chiffre rond pour une mesure.** « Au-delà de 50 outils », « chaque niveau hiérarchique perd 20 % du signal » : ces repères sont donnés sans source, et viennent sans doute de l'expérience de l'auteur. 25 skills sur 31 ne contiennent aucun lien vers une source.
- **Laisser le modèle écrire le skill tout seul.** Dans SkillsBench, les skills que le modèle rédige lui-même font perdre de 8 à 11,5 points. Un skill vaut par ce que le modèle ignore : votre métier, vos règles, vos erreurs passées.
- **Oublier de le réessayer.** Un skill corrige les défauts d'un modèle donné. Quand vous changez de modèle ou d'agent, refaites l'essai.
- **Décrire un calcul au lieu de le programmer.** Un calcul, un tri ou une vérification se confient à un script, que le skill dit de lancer. Aucun skill de wisdom n'en contient. Le skill *archify*, [présenté dans la veille](/veille/index.qmd#lien-github-com-tt-a1i-archify), pousse au contraire cette idée très loin.

> **À retenir.** Un skill est un savoir-faire rangé dans un dossier, que l'agent ouvre s'il en reconnaît la description. Un bon skill est court, il tranche, il dit quand s'arrêter, et il confie les calculs au code. Wisdom en est un beau modèle. Vérifiez ses chiffres, et mesurez son utilité sur vos propres tâches.

## Pour vérifier que vous avez compris

1. Un agent dispose des 31 skills de wisdom. Vous lui demandez de corriger une faute d'orthographe. Que lit-il du dépôt, et pour quel coût ?
2. Cinq modèles indépendants se trompent chacun une fois sur dix, et votent sur une question à deux réponses. La formule *p*^N^ annonce 0,001 % d'erreur. Combien en reste-t-il vraiment ?
3. Vous comparez vos réponses avec et sans un skill, sur dix tâches : il gagne huit fois. Faut-il l'adopter ?

Les réponses sont [à la fin de ce cours](#corrige).

## Références

- Ewerlöf, A. (2026). *Wisdom*. Dépôt GitHub, licence Apache 2.0. <https://github.com/alexewerlof/wisdom> — **Ce qu'on y apprend :** les 31 skills, et dans `AGENTS.md` les règles d'écriture qu'ils respectent.
- Ewerlöf, A. (2026). *Multi-Agent System Reliability*. <https://blog.alexewerlof.com/p/multi-agent-system-reliability> — **Ce qu'on y apprend :** quatre façons d'organiser plusieurs modèles, et l'origine de la formule du vote.
- Agent Skills. *Specification*. <https://agentskills.io/specification> — **Ce qu'on y apprend :** le format officiel, en quelques pages.
- Agent Skills. *Optimizing skill descriptions*. <https://agentskills.io/skill-creation/optimizing-descriptions> — **Ce qu'on y apprend :** écrire une description, et vérifier qu'elle ouvre le skill au bon moment.
- Li, X. *et al.* (2026). *SkillsBench: Benchmarking How Well Agent Skills Work Across Diverse Tasks*. <https://arxiv.org/abs/2602.12670> — **Ce qu'on y apprend :** ce que gagnent 18 configurations d'agents avec des skills, selon le domaine, le nombre et la longueur.
- Han, T. *et al.* (2026). *SWE-Skills-Bench: Do Agent Skills Actually Help in Real-World Software Engineering?* <https://arxiv.org/abs/2603.15401> — **Ce qu'on y apprend :** pourquoi la plupart des skills de développement ne changent rien, et comment certains nuisent.
- Kim, E., Garg, A., Peng, K., Garg, N. (2025). *Correlated Errors in Large Language Models*. ICML 2025, PMLR 267, p. 30038–30066. <https://proceedings.mlr.press/v267/kim25e.html> — **Ce qu'on y apprend :** les modèles se trompent souvent ensemble, et les meilleurs plus que les autres.
- Liu, Y. *et al.* (2026). *Agent Skills in the Wild: An Empirical Study of Security Vulnerabilities at Scale*. <https://arxiv.org/abs/2601.10338> — **Ce qu'on y apprend :** les failles les plus courantes, et pourquoi lire un skill avant de l'installer.
- Pour aller plus loin : Dietrich, F., Spiekermann, K. (2021). *Jury Theorems*. Stanford Encyclopedia of Philosophy. <https://plato.stanford.edu/entries/jury-theorems/> — **Ce qu'on y apprend :** ce que vaut une majorité, de Condorcet (1785) à nos jours, et ce qui arrive quand les votes sont liés.

## Les scripts {#scripts}

Le premier refait les calculs du vote et de l'essai à l'aveugle, sans rien installer. Le second relit une copie du dépôt et retrouve les tailles et les résultats de ses tests ; il ne demande que PyYAML.

<details class="skill-details">
<summary>Afficher <code>vote.py</code> (82 lignes)</summary>

```python
"""Quand plusieurs modèles votent, quelle part de réponses fausses reste-t-il ?

Chaque modèle se trompe avec la probabilité P sur une question à deux réponses.
RHO est la corrélation entre les erreurs de deux modèles : 0 s'ils se trompent
indépendamment, plus s'ils butent sur les mêmes questions.
Lancement : python3 vote.py (rien à installer)
"""
import random
from math import comb, exp, lgamma, sqrt

P, RHO = 0.20, 0.30


def log_beta(a, b):
    return lgamma(a) + lgamma(b) - lgamma(a + b)


def difficulte(p, rho):
    """Paramètres de la loi bêta : la difficulté change d'une question à l'autre."""
    return p * (1 - rho) / rho, (1 - p) * (1 - rho) / rho


def proba(k, n, p, rho=0):
    """Probabilité que k modèles sur n se trompent : binomiale, ou bêta-binomiale."""
    if rho == 0:
        return comb(n, k) * p**k * (1 - p)**(n - k)
    a, b = difficulte(p, rho)
    return comb(n, k) * exp(log_beta(k + a, n - k + b) - log_beta(a, b))


def majorite(n, p, rho=0):
    """Probabilité que plus de la moitié des modèles se trompent."""
    return sum(proba(k, n, p, rho) for k in range(n // 2 + 1, n + 1))


def tirage(n, p, rho, questions=200_000, graine=2026):
    """La même chose, par tirage au sort."""
    hasard = random.Random(graine)
    ratees = 0
    for _ in range(questions):
        q = p if rho == 0 else hasard.betavariate(*difficulte(p, rho))
        ratees += sum(hasard.random() < q for _ in range(n)) > n / 2
    return ratees / questions


def test_des_signes(victoires, n):
    """Probabilité d'un résultat au moins aussi net si le skill ne changeait rien."""
    return min(1, 2 * sum(comb(n, i) for i in range(victoires, n + 1)) / 2**n)


def wilson(k, n, z=1.96):
    p, base = k / n, 1 + z**2 / n
    centre = (p + z**2 / (2 * n)) / base
    demi = z / base * sqrt(p * (1 - p) / n + z**2 / (4 * n**2))
    return centre - demi, centre + demi


print("1. Part de réponses fausses après un vote à la majorité")
print("   modèles     p^N   indépendantes   liées")
for n in (1, 3, 5, 7, 9, 11, 101):
    print(f"{n:10d} {P**n:7.2%} {majorite(n, P):15.2%} {majorite(n, P, RHO):7.2%}")
print(f"   par tirage, 3 modèles : {tirage(3, P, 0):.1%} et {tirage(3, P, RHO):.1%}")
print("   erreurs liées : quand un modèle se trompe, un autre aussi,",
      f"{P + RHO * (1 - P):.0%} du temps")

print("2. Trois modèles, réponse gardée seulement s'ils sont d'accord")
for nom, rho in (("indépendantes", 0), ("liées", RHO)):
    fausses = proba(3, 3, P, rho)
    gardees = fausses + proba(0, 3, P, rho)
    print(f"   erreurs {nom} : {1 - gardees:.0%} des questions sans réponse,",
          f"{fausses:.1%} mal répondues,",
          f"soit {fausses / gardees:.1%} des réponses gardées")

print("3. Avec ou sans skill : combien de victoires pour écarter le hasard ?")
for n in (10, 20, 50):
    seuil = next(k for k in range(n // 2, n + 1) if test_des_signes(k, n) < 0.05)
    vu = sum(proba(k, n, 0.7) for k in range(seuil, n + 1))
    print(f"   {n} tâches : {seuil} victoires (p = {test_des_signes(seuil, n):.3f}) ;",
          f"un skill qui gagne 7 fois sur 10 y arrive {vu:.0%} du temps")
bas, haut = wilson(8, 10)
print(f"   8 victoires sur 10 : p = {test_des_signes(8, 10):.2f},",
      f"intervalle de Wilson de {bas:.0%} à {haut:.0%}")
```

</details>

<details class="skill-details">
<summary>Afficher <code>verifier_wisdom.py</code> (61 lignes)</summary>

```python
"""Ce que pèse le dépôt wisdom, et ce que valent ses tests. Lecture seule.

Lancement : pip install pyyaml, puis python3 verifier_wisdom.py chemin/vers/wisdom
"""
import re
import sys
from collections import Counter
from math import log, sqrt
from pathlib import Path

import yaml

racine = Path(sys.argv[1])
lire = lambda chemin: chemin.read_text(encoding="utf-8")
tokens = lambda texte: round(len(texte) / 4)      # règle d'usage : 4 caractères par token
charger = lambda nom: yaml.safe_load(lire(racine / "evals" / nom))["cases"]
skill = {f.parent.name: lire(f) for f in sorted(racine.glob("skills/*/SKILL.md"))}
fiche = {nom: yaml.safe_load(texte.split("---\n")[1]) for nom, texte in skill.items()}

print("1. Ce qu'un agent lit pour une question sur le vote")
dossier = racine / "skills/multi-agent-reliability"
lectures = {
    "les 31 descriptions": "".join(f["name"] + f["description"] for f in fiche.values()),
    "un SKILL.md": lire(dossier / "SKILL.md"),
    "une référence": lire(dossier / "references/multi-agent-patterns.md"),
}
for nom, texte in lectures.items():
    print(f"   {nom} : {tokens(texte)} tokens")
fichiers = list(racine.glob("skills/**/*.md"))
lus, total = sum(map(tokens, lectures.values())), sum(tokens(lire(f)) for f in fichiers)
print(f"   en tout : {lus} tokens sur {total}, soit {lus / total:.1%} ({len(fichiers)} fichiers)")

print("2. Motifs exigés par les tests de qualité, retrouvés dans…")
motifs = [(cas, groupe["patterns"]) for cas in charger("quality_cases.yaml")
          for groupe in cas["deterministic_checks"]["must_match_groups"]]
trouve = lambda texte, groupe: any(re.search(motif, texte, re.I) for motif in groupe)
recopie = sum(trouve(skill[cas["skill"]], groupe) for cas, groupe in motifs)
question = sum(trouve(cas["prompt"], groupe) for cas, groupe in motifs)
autres = [trouve(texte, groupe) for cas, groupe in motifs
          for nom, texte in skill.items() if nom != cas["skill"]]
print(f"   le texte du skill, recopié : {recopie} sur {len(motifs)}")
print(f"   la question, répétée : {question} sur {len(motifs)}")
print(f"   le texte d'un autre skill, en moyenne : {sum(autres) / len(autres):.0%}")

print("3. Trouver le bon skill en comptant les mots, sans aucun modèle")
compter = lambda texte: Counter(re.findall(r"[a-z0-9]{2,}", texte.lower()))
mots = {nom: compter(nom + " " + f["description"]) for nom, f in fiche.items()}
rarete = lambda mot: log(len(mots) / (1 + sum(mot in m for m in mots.values()))) + 1
poids = lambda compte: {mot: n * rarete(mot) for mot, n in compte.items()}


def proximite(demande, nom):
    """Mots en commun, pesés par leur rareté (TF-IDF et cosinus)."""
    a, b = poids(compter(demande)), poids(mots[nom])
    return sum(x * b.get(mot, 0) for mot, x in a.items()) / sqrt(sum(x * x for x in b.values()))


demandes = [d for d in charger("trigger_cases.yaml") if d["category"] == "positive"]
justes = sum(max(mots, key=lambda nom: proximite(d["prompt"], nom)) == d["expected"]
             for d in demandes)
print(f"   demandes bien aiguillées : {justes} sur {len(demandes)}")
```

</details>

## Corrigé des questions {#corrige}

1. Les 31 noms et descriptions, soit 2 630 tokens, et rien d'autre : aucune description ne correspond à la demande. C'est le prix fixe d'un catalogue, payé à chaque conversation, même quand aucun skill ne sert.
2. La majorité se trompe quand trois modèles au moins se trompent : 10 × 0,1^3^ × 0,9^2^ + 5 × 0,1^4^ × 0,9 + 0,1^5^ = 0,0081 + 0,00045 + 0,00001 = **0,86 %**. Le progrès est réel, puisqu'on part de 10 %, mais il reste 856 fois plus d'erreurs qu'annoncé. Si les erreurs sont liées, il en reste davantage.
3. Pas encore. Si le skill ne changeait rien, un écart aussi net, dans un sens ou dans l'autre, arriverait une fois sur neuf (p = 0,11). Refaites l'essai sur 20 tâches nouvelles, un nombre fixé d'avance : il faudra 15 victoires. Ajouter des tâches une à une jusqu'au résultat voulu fausserait le test.
