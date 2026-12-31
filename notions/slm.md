---
title: "SLM"
subtitle: "Un petit modèle de langue : ce qu'il sait, ce qu'il lit, et comment choisir le sien"
date: 2026-12-23
toc: true
toc-depth: 3
tbl-colwidths: true
---

*Ce cours explique ce qu'est un SLM, un petit modèle de langue, ce qu'il perd à être petit et dans quels cas il suffit. Il part d'un cas réel : [awesome-small-language-models](https://github.com/slashml/awesome-small-language-models), une liste publique de liens sur le sujet. En quoi peut-elle vous être utile ?*

*Nous avons lu cette liste et ouvert tous ses liens le 23 décembre 2026 (commit `e7df033`), puis mesuré quatre tailles d'un même modèle sur une machine sans carte graphique. L'essai se refait avec les [deux scripts donnés à la fin](#scripts).*

> **En bref.** Un SLM est un modèle de langue assez petit pour tourner sur un ordinateur courant. Aucun seuil n'est officiel : selon les auteurs, on s'arrête à 5, 8 ou 10 milliards de paramètres. En rapetissant, un modèle perd surtout des connaissances : dans notre essai, le plus petit ne retrouve de mémoire aucune préfecture sur 93, mais il en lit 83 dans une table. La liste, elle, a vieilli : ses modèles datent de 2019 à 2023, et son tableau de mémoire est faux. Elle vous servira de lexique, pas de catalogue.

## Qu'est-ce qu'un SLM ?

> **Définition.** Un *SLM* (*small language model*) est un modèle de langue qui tient sur un appareil courant et y répond assez vite pour une personne. Cette définition vient de [Belcak et ses coauteurs](https://arxiv.org/abs/2506.02153) (NVIDIA Research, 2025), qui y rangent la plupart des modèles de moins de 10 milliards de paramètres.

Un modèle de langue découpe le texte en *tokens*, des mots ou des morceaux de mots, et calcule à chaque pas quel token a le plus de chances de suivre. Ses *paramètres* sont les nombres réglés pendant l'entraînement : tout ce qu'il a appris est là. Un SLM fonctionne comme un grand modèle. Il a seulement moins de paramètres.

### La même recette, d'autres dimensions

La famille Qwen3.5, publiée en 2026 par Alibaba sous la licence libre Apache 2.0, le montre bien. Le « B » de chaque nom vient de *billion*, « milliard » en anglais.

| Modèle | Couches | Valeurs par token | Paramètres |
| :--------- | -----: | -----: | -----: |
| Qwen3.5-0.8B | 24 | 1 024 | 0,75 milliard |
| Qwen3.5-2B | 24 | 2 048 | 1,9 milliard |
| Qwen3.5-4B | 32 | 2 560 | 4,2 milliards |
| Qwen3.5-9B | 32 | 4 096 | 9 milliards |
| Qwen3.5-27B | 64 | 5 120 | 27 milliards |

Les briques sont les mêmes partout, comme le vocabulaire (248&#8239;320 tokens) et la longueur de texte acceptée (262&#8239;144 tokens). Seules changent la profondeur, c'est-à-dire le nombre de couches que le texte traverse, et la largeur, le nombre de valeurs qui décrivent chaque token. En bas de l'échelle, le dictionnaire pèse lourd : 248 320 tokens décrits par 1 024 valeurs font 254 millions de paramètres, un tiers du plus petit modèle.

### Où s'arrête « petit » ?

Nulle part en particulier. [Chen et Varoquaux](https://arxiv.org/abs/2409.06857) le disent dans leur étude sur la place des petits modèles : aucune définition, aucun seuil ne fait l'unanimité. BERT, avec ses 110 millions de paramètres, est petit à côté d'un modèle de 8 milliards, lui-même petit à côté de GPT-4. Chaque équipe fixe donc sa limite.

| Source | Ce qu'elle appelle petit |
| :------------ | :------------------------------ |
| [Lu *et&nbsp;al.*, 2024](https://arxiv.org/abs/2409.15790) | de 100 millions à 5 milliards de paramètres, et seulement les modèles faits pour écrire |
| [Subramanian, 2025](https://arxiv.org/abs/2501.05465) | de 1 à 8 milliards |
| [Belcak *et&nbsp;al.*, 2025](https://arxiv.org/abs/2506.02153) | la plupart des modèles sous 10 milliards |
| [Wang *et&nbsp;al.*, 2024](https://arxiv.org/abs/2411.03350) | assez grand pour bien faire une tâche précise, assez petit pour les moyens dont on dispose |

```{=html}
<figure class="skill-figure">
<figcaption><strong>Cinq SLM, ou aucun&nbsp;: tout dépend de la définition</strong> Nombre de paramètres de onze modèles, en millions (M) ou en milliards (Md). D’une graduation à la suivante, la taille est multipliée par dix.</figcaption>
<div class="skill-carte slm-carte slm-regle">
<ul class="skill-legende">
<li class="est-depot">les modèles cités par la liste</li>
<li class="est-actuel">une famille publiée en 2026, Qwen3.5</li>
</ul>
<p class="slm-bornes"><span style="--de: 20%; --a: 53.98%"><span>zone de </span>Lu <i>et&nbsp;al.</i></span> <span style="--de: 60%"><span>plafond de </span>Belcak <i>et&nbsp;al.</i></span></p>
<ol class="slm-plan" style="--pas: 20%; --de: 20%; --a: 53.98%; --plafond: 60%">
<li><b>BERT-Mini</b> <span class="est-depot" style="--x: 0.98%"><span>11&nbsp;M</span></span></li>
<li><b>FLAN-T5&nbsp;Small</b> <span class="est-depot" style="--x: 17.73%"><span>77&nbsp;M</span></span></li>
<li><b>DistilGPT2</b> <span class="est-depot" style="--x: 18.28%"><span>82&nbsp;M</span></span></li>
<li><b>Qwen3.5-0.8B</b> <span class="est-actuel est-avant" style="--x: 37.53%"><span>0,75&nbsp;Md</span></span></li>
<li><b>Qwen3.5-2B</b> <span class="est-actuel est-avant" style="--x: 45.49%"><span>1,9&nbsp;Md</span></span></li>
<li><b>Qwen3.5-4B</b> <span class="est-actuel est-avant" style="--x: 52.48%"><span>4,2&nbsp;Md</span></span></li>
<li><b>Alpaca</b> <span class="est-depot est-avant" style="--x: 56.90%"><span>7&nbsp;Md</span></span></li>
<li><b>Vicuna</b> <span class="est-depot est-avant" style="--x: 56.90%"><span>7&nbsp;Md</span></span></li>
<li><b>Qwen3.5-9B</b> <span class="est-actuel est-avant" style="--x: 59.04%"><span>9&nbsp;Md</span></span></li>
<li><b>Qwen3.5-27B</b> <span class="est-actuel" style="--x: 68.63%"><span>27&nbsp;Md</span></span></li>
<li><b>Qwen3.5-397B</b> <span class="est-actuel est-avant" style="--x: 91.98%"><span>397&nbsp;Md</span></span></li>
</ol>
<ul class="slm-axe" aria-hidden="true"><li>10&nbsp;M</li><li>100&nbsp;M</li><li>1&nbsp;Md</li><li>10&nbsp;Md</li><li>100&nbsp;Md</li><li>1&#8239;000&nbsp;Md</li></ul>
</div>
<p class="skill-note">Lu <i>et&nbsp;al.</i> (2024) retiennent les modèles de 100&nbsp;millions à 5&nbsp;milliards de paramètres&nbsp;; Belcak <i>et&nbsp;al.</i> (2025), la plupart de ceux qui restent sous 10&nbsp;milliards. Alpaca et Vicuna sont placés à leur plus petite taille.</p>
</figure>
```

Des cinq modèles que cite la liste, aucun n'entre dans la zone de Lu : trois sont trop petits, deux sont trop grands. Avec le seul plafond de Belcak, les cinq passent. Retenez donc la définition par l'usage : le modèle tient sur votre machine, et il répond à temps. Elle dit tout de suite quoi essayer, et elle suivra les progrès du matériel.

## Ce que la taille change

Trois choses dépendent du nombre de paramètres : la mémoire occupée, la vitesse d'écriture et l'étendue des connaissances. Les deux premières se calculent de tête.

### La mémoire

> **Formule.** Taille du fichier, en gigaoctets = milliards de paramètres × bits par paramètre ÷ 8.

Qwen3.5-4B a 4,2 milliards de paramètres. En 16 bits, sa précision d'origine, il pèse 4,2 × 16 ÷ 8 = 8,4 Go, et ces 8,4 Go doivent tenir dans la mémoire vive, ou dans celle de la carte graphique. La *quantification* allège la facture : elle arrondit chaque paramètre pour l'écrire sur 8, 4 ou 2 bits.

| Modèle | 16 bits | 8 bits | 4 bits | 2 bits |
| :--- | ---: | ---: | ---: | ---: |
| 0.8B | 1,5 Go | 0,8 Go | 0,5 Go | 0,4 Go |
| 2B | 3,8 Go | 2,0 Go | 1,3 Go | 1,0 Go |
| 4B | 8,4 Go | 4,5 Go | 2,7 Go | 1,9 Go |
| 9B | 17,9 Go | 9,5 Go | 5,7 Go | 4,1 Go |

Ne vous fiez pas à l'étiquette. Certaines couches gardent plus de précision que les autres : un fichier « 4 bits » coûte en réalité de 5,1 à 5,7 bits par paramètre, et un « 2 bits » de 3,7 à 4,4. Comptez 0,65 Go par milliard de paramètres pour un « 4 bits », un peu plus pour les tout petits.

Le texte en cours prend aussi de la place. Pour ne pas tout recalculer à chaque token, le moteur garde en mémoire ce qu'il a tiré des tokens déjà lus : c'est le *cache KV*. Qwen3.5-4B y consacre 32 768 octets par token. C'est peu pour une page, mais 8,6 Go pour les 262 144 tokens de sa fiche, soit trois fois le poids du modèle en 4 bits. Or certains moteurs réservent toute cette place dès le départ, même pour une question courte : fixez une limite, comme [plus bas](#essayer).

### La vitesse

Pour écrire un token, le processeur relit à peu près tous les paramètres. C'est donc la mémoire qui donne le rythme.

> **Formule.** Tokens écrits par seconde, au mieux = débit de la mémoire (Go par seconde) ÷ taille du fichier (Go).

Notre machine d'essai a quatre cœurs, pas de carte graphique, et une mémoire qui débite environ 63 Go par seconde. Voici ce qu'annonce la formule, puis ce que nous avons mesuré, en tokens par seconde.

| En 4 bits | Écriture, au mieux | Écriture, mesurée | Lecture, mesurée |
| :--- | ---: | ---: | ---: |
| 0.8B | 118 | 38 | 530 |
| 2B | 49 | 20 | 260 |
| 4B | 23 | 11 | 100 |
| 9B | 11 | 5,5 | 45 |

La formule est un plafond : nous en atteignons d'un tiers à la moitié. Elle donne surtout la bonne règle : un fichier deux fois plus lourd s'écrit à peu près deux fois moins vite.

**Est-ce assez rapide ?** Un adulte lit en silence environ 4 mots par seconde ([Brysbaert, 2019](https://biblio.ugent.be/publication/8647789), sur des textes en anglais), et un mot français demande environ 1,5 token. Pour écrire aussi vite qu'on lit, il faut donc 6 tokens par seconde. Sur cette machine, la limite passe entre le 4B et le 9B : c'est là que s'arrête « petit », pour elle.

**Pourquoi lire est-il huit à quatorze fois plus rapide ?** Un seul passage sur les paramètres sert à tout un paquet de tokens, alors que l'écriture demande un passage par token. C'est la règle de la [séance 1](/cours/seance-01-cours.md#chapitre-11) : lire est bon marché, écrire est cher. Le cours [Inférence](/notions/inference.md#lire-ecrire) le démontre, chiffres et programme à l'appui.

**Le moteur compte autant que la taille.** Le même fichier 2B écrit 20 tokens par seconde avec la version officielle de llama.cpp, qui reconnaît le processeur, et 4,5 avec un paquet compilé pour n'importe quelle machine. Si un petit modèle vous paraît lent, regardez d'abord son moteur.

### Les connaissances

C'est ce que la taille change le plus, et ce qui se voit le moins. Un petit modèle a moins de place pour retenir des faits : dans des expériences contrôlées, [Allen-Zhu et Li](https://arxiv.org/abs/2404.05405) trouvent qu'un modèle retient au mieux 2 bits de connaissance par paramètre. Et grandir ne suffit pas : pour bien répondre aux questions rares, [Kandpal et ses coauteurs](https://arxiv.org/abs/2211.08411) estiment qu'il faudrait un million de milliards de paramètres. Donner un document à lire leur paraît bien plus prometteur.

Nous l'avons vérifié sur un cas que chacun peut juger : les préfectures de 93 départements. Chaque modèle répond deux fois à chaque question.

- **De mémoire** : « Quelle est la préfecture de ce département : Ain ? », sans rien d'autre que trois exemples pris outre-mer, pour montrer la forme attendue.
- **En lisant** : la même question, précédée d'une table où les préfectures ont été mélangées. L'Ain y reçoit Chaumont au lieu de Bourg-en-Bresse. Si le modèle répond Chaumont, c'est qu'il a lu la table, pas qu'il s'est souvenu.

```{=html}
<figure class="skill-figure">
<figcaption><strong>Un petit modèle sait peu, mais il lit bien</strong> Part de bonnes réponses à 93&nbsp;questions («&nbsp;Quelle est la préfecture de ce département&nbsp;?&nbsp;») pour quatre tailles du même modèle, Qwen3.5.</figcaption>
<div class="skill-carte slm-carte slm-savoir">
<ul class="skill-legende slm-legende-haute">
<li class="est-su">de mémoire</li>
<li class="est-lu">en lisant une table placée dans la question</li>
</ul>
<ol class="slm-plan" style="--pas: 25%">
<li style="--su: 0.00%; --lu: 89.25%"><b>0.8B</b> <span class="est-su est-avant" style="--x: 0.00%; --bas: 0.00%; --haut: 3.97%" title="de mémoire&nbsp;: 0 sur 93, entre 0&#8239;% et 4&#8239;%"><span>0&#8239;%</span></span> <span class="est-lu" style="--x: 89.25%; --bas: 81.33%; --haut: 94.05%" title="en lisant&nbsp;: 83 sur 93, entre 81&#8239;% et 94&#8239;%"><span>89&#8239;%</span></span></li>
<li style="--su: 16.13%; --lu: 97.85%"><b>2B</b> <span class="est-su est-avant" style="--x: 16.13%; --bas: 10.02%; --haut: 24.92%" title="de mémoire&nbsp;: 15 sur 93, entre 10&#8239;% et 25&#8239;%"><span>16&#8239;%</span></span> <span class="est-lu" style="--x: 97.85%; --bas: 92.49%; --haut: 99.41%" title="en lisant&nbsp;: 91 sur 93, entre 92&#8239;% et 99&#8239;%"><span>98&#8239;%</span></span></li>
<li style="--su: 72.04%; --lu: 96.77%"><b>4B</b> <span class="est-su est-avant" style="--x: 72.04%; --bas: 62.19%; --haut: 80.15%" title="de mémoire&nbsp;: 67 sur 93, entre 62&#8239;% et 80&#8239;%"><span>72&#8239;%</span></span> <span class="est-lu" style="--x: 96.77%; --bas: 90.94%; --haut: 98.90%" title="en lisant&nbsp;: 90 sur 93, entre 91&#8239;% et 99&#8239;%"><span>97&#8239;%</span></span></li>
<li style="--su: 90.32%; --lu: 95.70%"><b>9B</b> <span class="est-su est-avant" style="--x: 90.32%; --bas: 82.62%; --haut: 94.82%" title="de mémoire&nbsp;: 84 sur 93, entre 83&#8239;% et 95&#8239;%"><span>90&#8239;%</span></span> <span class="est-lu" style="--x: 95.70%; --bas: 89.46%; --haut: 98.31%" title="en lisant&nbsp;: 89 sur 93, entre 89&#8239;% et 98&#8239;%"><span>96&#8239;%</span></span></li>
</ol>
<ul class="slm-axe" aria-hidden="true"><li>0&#8239;%</li><li>25&#8239;%</li><li>50&#8239;%</li><li>75&#8239;%</li><li>100&#8239;%</li></ul>
</div>
<p class="skill-note">La bande claire est la marge d’erreur à 95&#8239;%. Les quatre fichiers sont des versions «&nbsp;4&nbsp;bits&nbsp;», raisonnement désactivé.</p>
</figure>
```

<details class="skill-details">
<summary>Voir toutes les valeurs</summary>

| Modèle | De mémoire, sur 93 | En lisant, sur 93 |
| :--- | :----------- | :----------- |
| 0.8B | 0 (de 0 à 4 %) | 83 (de 81 à 94 %) |
| 2B | 15 (de 10 à 25 %) | 91 (de 92 à 99 %) |
| 4B | 67 (de 62 à 80 %) | 90 (de 91 à 99 %) |
| 9B | 84 (de 83 à 95 %) | 89 (de 89 à 98 %) |

</details>

Trois leçons à en tirer :

1. **La taille achète de la mémoire.** De 0,8 à 9 milliards de paramètres, on passe de 0 à 84 préfectures sur 93.
2. **La lecture marche presque dès le départ.** Le plus petit modèle lit déjà 83 lignes sur 93. À partir de 2 milliards, les écarts tiennent dans la marge d'erreur.
3. **Les erreurs deviennent crédibles.** De mémoire, le plus petit modèle répète 40 fois le nom du département : son ignorance saute aux yeux. Celui de 9 milliards ne se trompe que 9 fois, mais 7 fois il nomme une autre ville du bon département, comme Pamiers pour l'Ariège ou Brive-la-Gaillarde pour la Corrèze. Un lecteur pressé ne verrait rien.

Ne demandez donc pas un fait à un modèle, petit ou grand : donnez-le-lui. C'est la règle du laboratoire depuis la [première séance](/cours/seance-01-cours.md) : le modèle ne cite aucun chiffre de mémoire.

Ce savoir logé dans les poids s'appelle la [mémoire paramétrique](/notions/memoire-d-agent.md#poids). Le cours Mémoire d'agent la compare à quatorze autres façons de se souvenir.

## Comment on obtient un petit modèle {#techniques}

La liste énumère des techniques sans dire ce qui les relie. Elles se rangent pourtant bien, selon ce qu'elles changent.

| Ce qui change | Mots de la liste | Ce que vous y gagnez |
| :------------- | :------------------ | :------------------ |
| Le nombre de paramètres | distillation, élagage (*pruning*) | un modèle plus petit, instruit par un grand |
| Les bits par paramètre | quantification, bitsandbytes | moins de mémoire, et souvent plus de vitesse |
| Quelques paramètres seulement | LoRA, QLoRA, P-tuning v2, adaptateurs, Peft | une tâche mieux faite, à peu de frais |
| Le moteur | ONNX Runtime, TensorRT, OpenVINO, TensorFlow Lite | le même modèle, plus vite sur un matériel donné |
| Les calculs répétés | cache (*caching*) | ne pas relire deux fois le même texte |

### Distiller et élaguer

*Distiller*, c'est entraîner un petit modèle, l'élève, à imiter un grand, le professeur. L'élève ne reçoit pas seulement la bonne réponse, mais toutes les probabilités du professeur : apprendre que « tigre » était presque aussi plausible que « lion », et « tabouret » pas du tout, en dit plus qu'un simple corrigé ([Hinton *et&nbsp;al.*, 2015](https://arxiv.org/abs/1503.02531)). DistilGPT2, dans la liste, en est un exemple ancien ; [Apertus 4B](https://huggingface.co/swiss-ai/Apertus-v1.1-4B-Instruct), tiré en 2026 d'un modèle de 8 milliards, un exemple récent.

*Élaguer*, c'est retirer des couches ou des morceaux de couches, puis réentraîner ce qui reste. [Minitron](https://arxiv.org/abs/2407.14679) combine les deux : des modèles de 8 et 4 milliards tirés d'un modèle de 15 milliards, avec jusqu'à 40 fois moins de texte que pour un entraînement complet.

Une troisième voie manque à la liste : mieux choisir ce que lit le modèle. Avec 1,3 milliard de paramètres, [phi-1](https://arxiv.org/abs/2306.11644) doit ses résultats en programmation à des textes « de la qualité d'un manuel scolaire ».

### Quantifier : moins de paramètres, ou moins de bits ?

Avec 4 Go de mémoire, vaut-il mieux un modèle de 2 milliards de paramètres intact, en 16 bits, ou un modèle de 4 milliards compressé en 8 bits ? [Dettmers et Zettlemoyer](https://arxiv.org/abs/2212.09720) ont répondu par plus de 35 000 essais : à mémoire égale, 4 bits par paramètre sont presque toujours le meilleur choix. Mieux vaut donc ajouter des paramètres que garder des bits. Nous avons refait l'essai en petit, avec onze fichiers.

```{=html}
<figure class="skill-figure">
<figcaption><strong>Jusqu’à 4&nbsp;bits, compresser ne coûte presque rien</strong> Part des 93&nbsp;préfectures retrouvées de mémoire, selon la place du fichier. Chaque ligne suit un modèle&nbsp;; le chiffre d’une pastille est son nombre de bits.</figcaption>
<div class="skill-carte slm-carte slm-nuage">
<div class="slm-cadre">
<ul class="slm-echelle" aria-hidden="true"><li style="--y: 0%">0&#8239;%</li><li style="--y: 25%">25&#8239;%</li><li style="--y: 50%">50&#8239;%</li><li style="--y: 75%">75&#8239;%</li><li style="--y: 100%">100&#8239;%</li></ul>
<div class="slm-courbe"><svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><polyline points="2.27,100.00 40.02,100.00"/></svg><b style="--x: 40.02%; --y: 0.00%">0.8B</b><ol>
<li style="--x: 2.27%; --y: 0.00%; --bas: 0.00%; --haut: 3.97%"><span class="slm-pastille" title="0.8B en 4&nbsp;bits&nbsp;: 0,53&nbsp;Go, 0 sur 93, entre 0&#8239;% et 4&#8239;%">4</span></li>
<li style="--x: 40.02%; --y: 0.00%; --bas: 0.00%; --haut: 3.97%"><span class="slm-pastille" title="0.8B en 16&nbsp;bits&nbsp;: 1,52&nbsp;Go, 0 sur 93, entre 0&#8239;% et 4&#8239;%">16</span></li>
</ol></div>
<div class="slm-courbe"><svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><polyline points="23.77,95.70 33.93,83.87 50.22,83.87 72.92,84.95"/></svg><b style="--x: 72.92%; --y: 15.05%">2B</b><ol>
<li class="est-creux" style="--x: 23.77%; --y: 4.30%; --bas: 1.69%; --haut: 10.54%"><span class="slm-pastille" title="2B en 2&nbsp;bits&nbsp;: 0,97&nbsp;Go, 4 sur 93, entre 2&#8239;% et 11&#8239;%">2</span></li>
<li style="--x: 33.93%; --y: 16.13%; --bas: 10.02%; --haut: 24.92%"><span class="slm-pastille" title="2B en 4&nbsp;bits&nbsp;: 1,28&nbsp;Go, 15 sur 93, entre 10&#8239;% et 25&#8239;%">4</span></li>
<li style="--x: 50.22%; --y: 16.13%; --bas: 10.02%; --haut: 24.92%"><span class="slm-pastille" title="2B en 8&nbsp;bits&nbsp;: 2,01&nbsp;Go, 15 sur 93, entre 10&#8239;% et 25&#8239;%">8</span></li>
<li style="--x: 72.92%; --y: 15.05%; --bas: 9.18%; --haut: 23.70%"><span class="slm-pastille" title="2B en 16&nbsp;bits&nbsp;: 3,78&nbsp;Go, 14 sur 93, entre 9&#8239;% et 24&#8239;%">16</span></li>
</ol></div>
<div class="slm-courbe"><svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><polyline points="48.92,67.74 61.37,27.96 79.11,22.58"/></svg><b style="--x: 79.11%; --y: 77.42%">4B</b><ol>
<li class="est-creux" style="--x: 48.92%; --y: 32.26%; --bas: 23.62%; --haut: 42.30%"><span class="slm-pastille" title="4B en 2&nbsp;bits&nbsp;: 1,94&nbsp;Go, 30 sur 93, entre 24&#8239;% et 42&#8239;%">2</span></li>
<li style="--x: 61.37%; --y: 72.04%; --bas: 62.19%; --haut: 80.15%"><span class="slm-pastille" title="4B en 4&nbsp;bits&nbsp;: 2,74&nbsp;Go, 67 sur 93, entre 62&#8239;% et 80&#8239;%">4</span></li>
<li style="--x: 79.11%; --y: 77.42%; --bas: 67.93%; --haut: 84.73%"><span class="slm-pastille" title="4B en 8&nbsp;bits&nbsp;: 4,48&nbsp;Go, 72 sur 93, entre 68&#8239;% et 85&#8239;%">8</span></li>
</ol></div>
<div class="slm-courbe"><svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><polyline points="76.08,34.41 87.65,9.68"/></svg><b style="--x: 87.65%; --y: 90.32%">9B</b><ol>
<li class="est-creux" style="--x: 76.08%; --y: 65.59%; --bas: 55.49%; --haut: 74.46%"><span class="slm-pastille" title="9B en 2&nbsp;bits&nbsp;: 4,12&nbsp;Go, 61 sur 93, entre 55&#8239;% et 74&#8239;%">2</span></li>
<li style="--x: 87.65%; --y: 90.32%; --bas: 82.62%; --haut: 94.82%"><span class="slm-pastille" title="9B en 4&nbsp;bits&nbsp;: 5,68&nbsp;Go, 84 sur 93, entre 83&#8239;% et 95&#8239;%">4</span></li>
</ol></div>
</div>
<ul class="slm-axe" aria-hidden="true"><li>0,5&nbsp;Go</li><li>1&nbsp;Go</li><li>2&nbsp;Go</li><li>4&nbsp;Go</li><li>8&nbsp;Go</li></ul>
</div>
<p class="skill-note">D’une graduation à la suivante, la place double. La bande claire est la marge d’erreur à 95&#8239;%.</p>
</figure>
```

<details class="skill-details">
<summary>Voir toutes les valeurs</summary>

| Fichier | Poids | De mémoire | En lisant |
| :--------- | -----: | ----: | ----: |
| 0.8B en 4 bits | 0,53 Go | 0 | 83 |
| 0.8B en 16 bits | 1,52 Go | 0 | 88 |
| 2B en 2 bits | 0,97 Go | 4 | 82 |
| 2B en 4 bits | 1,28 Go | 15 | 91 |
| 2B en 8 bits | 2,01 Go | 15 | 89 |
| 2B en 16 bits | 3,78 Go | 14 | 90 |
| 4B en 2 bits | 1,94 Go | 30 | 83 |
| 4B en 4 bits | 2,74 Go | 67 | 90 |
| 4B en 8 bits | 4,48 Go | 72 | 89 |
| 9B en 2 bits | 4,12 Go | 61 | 85 |
| 9B en 4 bits | 5,68 Go | 84 | 89 |

</details>

La figure se lit dans deux sens.

- **Le long d'une ligne**, on change le nombre de bits. De 16 à 4 bits, le score bouge à peine. De 4 à 2, il s'effondre : le 4B passe de 67 à 30 préfectures.
- **À la verticale**, on compare à mémoire égale. Vers 4 Go, le 4B en 8 bits retrouve 72 préfectures, le 2B en 16 bits seulement 14. Mais le 9B en 2 bits n'en retrouve que 61 : trop compressé, il a perdu son avantage.

La lecture résiste mieux : même en 2 bits, aucun fichier testé ne descend sous 82 lignes sur 93.

> **En bref.** Prenez le plus grand modèle dont la version « 4 bits » tient dans votre mémoire. Ne descendez à 2 bits qu'après l'avoir testé.

### Adapter : LoRA et ses cousins

*Adapter* un modèle (*fine-tuning*), c'est reprendre son entraînement sur vos exemples. [LoRA](https://arxiv.org/abs/2106.09685) gèle tous les paramètres et n'apprend que deux petites matrices à côté de chaque grande.

> **Exemple.** Dans Qwen3.5-4B, les plus grandes matrices de chaque couche comptent 2 560 × 9 216 = 23,6 millions de paramètres. LoRA au rang&nbsp;8 n'en apprend que 8 × (2&#8239;560 + 9 216) = 94 208 pour chacune, soit 0,4 %.

[QLoRA](https://arxiv.org/abs/2305.14314) fait la même chose sur un modèle déjà quantifié en 4 bits : ses auteurs adaptent un modèle de 65 milliards de paramètres sur une seule carte de 48 Go.

> **Attention.** Adapter un modèle lui apprend une façon de faire, pas des faits. Les faits nouveaux s'apprennent lentement, et une fois appris ils poussent le modèle à inventer davantage ([Gekhman *et&nbsp;al.*, 2024](https://arxiv.org/abs/2405.05904)). Pour des faits, un document à lire fait mieux ([Ovadia *et&nbsp;al.*, 2023](https://arxiv.org/abs/2312.05934)).

### Ne pas relire : le cache

Dans notre essai « en lisant », chaque question commence par la même table. Le moteur garde ce qu'il en a tiré : avec le 4B, la première question demande 9 secondes de lecture, les suivantes 0,65. Sur les 93 questions, il n'a relu que 4 % des tokens envoyés.

La règle pratique : **d'abord ce qui ne change pas, la question à la fin.** Un mot modifié au début, et tout ce qui le suit est à relire. Ce que contient ce cache, la place qu'il prend et ce qui l'annule : c'est dans le cours [Inférence](/notions/inference.md#reutiliser).

## Quand choisir un SLM

| Votre besoin | Un SLM ? | Pourquoi |
| :----------------- | :------------- | :------------------ |
| Classer, extraire, reformuler un texte fourni | oui | tout est dans la question |
| Traiter des données qui ne doivent pas sortir de la machine | oui | rien n'est envoyé ailleurs |
| Répéter mille fois la même tâche courte | oui | c'est rapide et peu coûteux |
| Répondre à une question de culture ou d'actualité | non, sauf avec un document | il répondra quand même, et souvent faux |
| Mener un long raisonnement sur un sujet ouvert | commencez par un grand modèle | un petit vous dira ensuite ce qu'on y perd |
| Calculer | ni petit, ni grand | c'est le travail du code |

### Dans un agent

Un agent enchaîne des appels : choisir un outil, extraire un champ, résumer un résultat. Belcak et ses coauteurs soutiennent que la plupart de ces étapes sont courtes et répétitives, et qu'un SLM y suffit. Sur trois agents libres, ils estiment pouvoir lui confier de 40 à 70 % des appels. C'est une prise de position, surtout signée par des chercheurs de NVIDIA, qui fabrique des cartes graphiques ; et ces parts sont des estimations, pas des mesures. L'idée se teste sur vos propres appels. Nous l'avons fait pour le choix d'un outil. Avec quatre outils, un modèle de 2 milliards de paramètres trouve le bon dans 96 % des cas ; avec 128, dans 53 %. Un modèle de 4 milliards, lui, le trouve encore dans 96 % des cas parmi 128 ([Appel d'outils](/notions/appel-d-outils.md#choisir)).

Les deux tailles peuvent aussi se compléter : le petit modèle répond d'abord, et l'on n'appelle le grand que si la réponse paraît peu sûre. Dans [FrugalGPT](https://arxiv.org/abs/2305.05176), une telle cascade égale le meilleur modèle testé pour une facture réduite jusqu'à 98 %.

Le laboratoire suit une organisation qui convient bien aux petits modèles : les faits viennent d'un registre, le modèle écrit des appels, et le code les exécute puis les vérifie ([séance 4, chapitre 10](/cours/seance-04-cours.md#chapitre-10)). On ne lui demande que de lire et d'écrire, jamais de se souvenir. Pour les précautions propres aux petits modèles dans un agent, le skill `slm-harness` de wisdom, présenté dans la notion [« Skill d'agent »](/notions/skill-d-agent.md), est un bon point de départ.

## Que vaut la liste ?

Une liste « awesome » vaut par le choix de ses liens et par leur entretien. Celle-ci tient en un seul fichier, écrit en août 2024 et modifié une seule fois depuis, en janvier 2026, pour ajouter un outil.

### Section par section

| Section | Ce qu'on y trouve | Ce qu'elle vaut fin 2026 |
| :----------- | :-------------------- | :-------------------- |
| Modèles | Alpaca, Vicuna, FLAN-T5 Small, DistilGPT2, BERT-Mini | dépassée : rien après 2023, et la licence d'Alpaca exclut tout usage commercial |
| Outils | Transformers, Peft, Periflow, bitsandbytes, TensorFlow Lite, ONNX Runtime, DeepFabric | une bonne base ; Periflow a disparu, TensorFlow Lite s'appelle désormais LiteRT |
| Adaptation | LoRA, QLoRA, P-tuning v2, adaptateurs, un guide en sept étapes | la meilleure partie : quatre méthodes qui comptent encore |
| Mémoire | trois fourchettes, de 4 à 32 Go | fausse, voir ci-dessous |
| Accélération | quantification, élagage, distillation, cache, trois moteurs | les bons mots, une ligne chacun |
| Usages | six mots-clés | trop général pour décider |
| Tutoriels | quatre liens | deux sont morts |
| Le reste | projets à ajouter, règles et licence annoncées | rien : la rubrique est vide, les deux fichiers manquent |

### Son tableau de mémoire, refait

La formule de tout à l'heure suffit à le vérifier.

| Modèle | Ce que dit la liste | Paramètres | Poids en 16 bits |
| :---------- | :------------- | ---------: | ---------: |
| BERT-Mini | petit : 4 à 8 Go | 11 millions | 0,02 Go |
| DistilGPT2 | petit : 4 à 8 Go | 82 millions | 0,16 Go |
| FLAN-T5 Small | moyen : 8 à 16 Go | 77 millions | 0,15 Go |
| Alpaca, avec LoRA | grand : 16 à 32 Go | 7 milliards | 14 Go |

Le modèle « moyen » est plus petit que l'un des « petits », et les trois premières lignes sont surestimées au moins d'un facteur dix. Même un entraînement complet, qui garde en mémoire l'équivalent de quatre copies du modèle en 32 bits, demanderait environ 1,3 Go pour DistilGPT2, hors calculs en cours. Seule la dernière ligne est plausible.

### En quoi elle peut vous être utile

- **Comme lexique.** Une quinzaine de mots, rangés dans [le tableau plus haut](#techniques). Quand vous saurez expliquer chacun en deux phrases, vous pourrez suivre une discussion sur les petits modèles.
- **Comme liste de lecture.** Ses quatre articles de méthode restent utiles. Lisez LoRA d'abord, puis QLoRA ; gardez les deux autres pour plus tard.
- **Comme exercice.** Cinq gestes suffisent à juger une liste de ce genre : regarder la date du dernier changement, ouvrir quelques liens, dater les exemples, refaire un calcul, lire les contributions en attente. Ici, 17 ont été proposées depuis janvier 2026 et une seule a été acceptée. Presque toutes ajoutent un nouveau projet ; aucune ne répare un lien mort.
- **Pas comme catalogue.** Pour choisir un modèle ou un outil aujourd'hui, partez d'ailleurs.

| Vous cherchez | Ouvrez plutôt |
| :------------------ | :-------------------------------- |
| la place des petits modèles à côté des grands | [awesome_role_of_<wbr>small_models](https://github.com/tigerchen52/awesome_role_of_small_models), tenue par l'un des auteurs de l'étude de Chen et Varoquaux |
| les techniques, article par article | [SLMs-Survey](https://github.com/FairyFali/SLMs-Survey), qui accompagne l'étude de Wang *et&nbsp;al.* |
| une étude mise à jour en continu | [slm-living-survey](https://github.com/w601sxs/slm-living-survey), qui accompagne celle de Subramanian |

### Notre avis

| Critère | Ce que nous avons vu | Avis |
| :---------- | :------------------------------- | :------------ |
| Choix | cinq modèles de 2019 à 2023, alors que Phi-3-mini, SmolLM et Gemma 2 existaient déjà le jour de sa création | dépassé |
| Exactitude | des besoins en mémoire surestimés, un classement incohérent | à refaire |
| Entretien | une seule modification en plus de deux ans, 3 liens morts sur 23 | presque à l'arrêt |
| Pédagogie | aucune définition d'un SLM, aucune explication | absente |
| Vocabulaire | les bonnes techniques, les bons articles | utile |

**Un lexique utile, un mauvais catalogue.** Ses 143 étoiles n'y changent rien : une étoile dit qu'un sujet intéresse, pas qu'un contenu a été vérifié. La liste reste un bon prétexte pour apprendre, et c'est ainsi que nous l'avons utilisée.

## En pratique

### Cinq questions à poser à une fiche de modèle

1. **Combien de gigaoctets ?** Paramètres × bits ÷ 8, puis une marge pour le texte en cours.
2. **Quelle licence ?** Apache 2.0 et MIT laissent tout faire ou presque. D'autres limitent l'usage.
3. **Le français est-il annoncé ?** Et surtout, est-il testé ?
4. **De quand date le modèle ?** À taille égale, les petits modèles progressent vite : Lu et ses coauteurs ont mesuré des gains de 10 à 14 % entre 2022 et 2024, selon la tâche.
5. **Est-ce une version « instruct » ?** Sans cela, le modèle complète un texte au lieu de répondre.

### Cinq modèles à essayer

Ce tableau vieillira aussi : il a été relevé sur les fiches officielles le 23 décembre 2026. Les cinq sont sous licence Apache 2.0. La liste tenue à jour, plus longue et rangée par usage, se trouve dans le dépôt [veille-slm](https://github.com/MaryleneH/veille-slm).

| Modèle | Paramètres | Pourquoi l'essayer |
| :------------- | :--------------- | :------------------------ |
| [Qwen3.5-<wbr>4B](https://huggingface.co/Qwen/Qwen3.5-4B) | 4,2 milliards | existe aussi en 0.8B, 2B et 9B : idéal pour comparer des tailles |
| [Ministral 3 3B](https://huggingface.co/mistralai/Ministral-3-3B-Instruct-2512) | 3,8 milliards | signé Mistral AI, français annoncé |
| [Gemma 4 E2B](https://huggingface.co/google/gemma-4-E2B-it) | 5,1 milliards, dont 2,8 de dictionnaires | pensé par Google pour les téléphones et les portables |
| [SmolLM3-<wbr>3B](https://huggingface.co/HuggingFaceTB/SmolLM3-3B) | 3,1 milliards | données et recette d'entraînement publiées, français parmi ses six langues |
| [Apertus 4B](https://huggingface.co/swiss-ai/Apertus-v1.1-4B-Instruct) | 3,8 milliards | projet public suisse, entièrement ouvert lui aussi |

### L'essayer sur votre ordinateur {#essayer}

Le moteur [llama.cpp](https://github.com/ggml-org/llama.cpp) fait tourner ces modèles sans carte graphique. Prenez l'archive de votre système sur sa [page des versions](https://github.com/ggml-org/llama.cpp/releases), décompressez-la, puis ouvrez un terminal dans le dossier obtenu. Cette commande télécharge le 2B en 4 bits (1,3 Go) et lui pose une question :

```bash
./llama cli -hf unsloth/Qwen3.5-2B-GGUF:Q4_K_M --no-mmproj -c 8192 \
  -rea off -st --temp 0 -p "La réunion du 12 mars est reportée
  au 3 avril. Quand aura-t-elle lieu ? Réponds par la date seule."
```

Il répond « 3 avril ». L'option `-c 8192` limite le texte à 8 192 tokens. Sans elle, le moteur réserve la place des 262 144 tokens annoncés, et le 2B occupe 6 Go de mémoire au lieu de 2,9. `--no-mmproj` évite de télécharger la partie qui lit les images, `-rea off` désactive le raisonnement préalable, `-st` s'arrête après une réponse et `--temp 0` fait choisir à chaque pas le token le plus probable.

Pour que vos scripts puissent l'interroger, laissez-le à l'écoute :

```bash
./llama-server -hf unsloth/Qwen3.5-2B-GGUF:Q4_K_M --no-mmproj \
  -c 8192 --port 8080
```

L'adresse <http://localhost:8080> ouvre aussi une page de discussion dans votre navigateur. Nous avons testé ces commandes sous Linux, avec la version b13636. [Ollama](https://ollama.com/library/qwen3.5) propose les mêmes tailles, mais nous ne l'avons pas essayé.

### Mesurer avant de choisir

1. Écrivez de 30 à 100 questions tirées de votre vrai besoin, avec la réponse attendue.
2. Fixez d'avance le taux de réussite qui vous suffit.
3. Posez les mêmes questions à deux ou trois tailles. Le script [`banc.py`](#scripts) peut servir de modèle.
4. Lisez chaque taux avec son [intervalle de Wilson](/notions/intervalle-de-wilson.md), et comparez deux modèles question par question, comme à la [séance 2](/cours/seance-02-cours.md#chapitre-7).
5. Gardez le plus petit qui atteint votre taux.

## Pièges et bonnes pratiques {#pieges}

- **Prendre l'aisance pour du savoir.** Un petit modèle écrit aussi bien le vrai que le faux. Donnez-lui les faits, et faites vérifier ce qui sort.
- **Choisir sur un classement.** Un classement mesure les tâches de ses auteurs. Les vôtres sont plus étroites, et c'est justement là qu'un petit modèle peut suffire.
- **Adapter trop tôt.** Commencez par une consigne claire, trois exemples et un document à lire. LoRA vient après, s'il reste un écart mesuré.
- **Croire l'étiquette.** « 4 bits » en coûte 5, « 262 144 tokens » demande 8,6 Go de plus, « petit » ne veut rien dire sans un nombre.
- **Croire une réponse stable.** À température 0, un même moteur répète toujours les mêmes réponses. Un autre arrondit autrement ses calculs, et cela suffit à départager deux mots presque à égalité. Entre la version officielle de llama.cpp et la nôtre, compilée sur place, 24 réponses de mémoire sur 93 changent pour le 0.8B, 22 pour le 2B, 7 pour le 4B et aucune pour le 9B. En lisant la table, le 2B n'en change aucune. Une réponse qui dépend du moteur est sans doute devinée.
- **Généraliser notre essai.** Il porte sur une seule famille de modèles, une seule tâche, 93 questions en français, à température 0 et sans raisonnement préalable. Recopier la bonne ligne d'une table est la plus simple des lectures : résumer un rapport ou croiser deux tableaux est une autre affaire.

> **À retenir.** Un SLM est un modèle qui tient sur votre machine et répond à temps. Sa taille fixe sa mémoire, sa vitesse et surtout ce qu'il sait. Donnez-lui les faits à lire, confiez les calculs au code, et mesurez-le sur vos propres cas. Quant à la liste, gardez ses mots et laissez ses chiffres.

## Pour vérifier que vous avez compris

1. Un modèle de 7 milliards de paramètres est publié en 16 bits et en « 4 bits ». Combien pèse chaque fichier ? Lequel tient sur un ordinateur qui a 8 Go de mémoire ?
2. Une bibliothèque veut qu'un petit modèle réponde sur les 5 000 titres de son catalogue. On lui propose de l'adapter avec LoRA. Que lui conseillez-vous ?
3. Vous testez deux tailles sur les mêmes 93 questions : la petite en réussit 88, la grande 90. Laquelle garder ?

Les réponses sont [à la fin de ce cours](#corrige).

## Références

- slashml (2024). *Awesome Small Language Models*. Dépôt GitHub. <https://github.com/slashml/awesome-small-language-models> — **Ce qu'on y apprend :** les mots du domaine, et comment une liste vieillit.
- Belcak, P. *et&nbsp;al.* (2025). *Small Language Models are the Future of Agentic AI*. <https://arxiv.org/abs/2506.02153> — **Ce qu'on y apprend :** les arguments pour confier à des SLM une grande part du travail des agents, et les objections auxquelles les auteurs répondent.
- Chen, L., Varoquaux, G. (2024). *What is the Role of Small Models in the LLM Era: A Survey*. <https://arxiv.org/abs/2409.06857> — **Ce qu'on y apprend :** quand un petit modèle complète un grand, et quand il le remplace.
- Lu, Z. *et&nbsp;al.* (2024). *Small Language Models: Survey, Measurements, and Insights*. <https://arxiv.org/abs/2409.15790> — **Ce qu'on y apprend :** 70 petits modèles comparés, avec leur vitesse et leur mémoire mesurées sur de vrais appareils.
- Wang, F. *et&nbsp;al.* (2024). *A Comprehensive Survey of Small Language Models in the Era of Large Language Models*. <https://arxiv.org/abs/2411.03350> — **Ce qu'on y apprend :** les techniques en détail, et une définition par la tâche et les moyens.
- Subramanian, S. (2025). *Small Language Models (SLMs) Can Still Pack a Punch: A survey*. <https://arxiv.org/abs/2501.05465> — **Ce qu'on y apprend :** environ 160 articles sur les modèles de 1 à 8 milliards de paramètres.
- Kandpal, N. *et&nbsp;al.* (2022). *Large Language Models Struggle to Learn Long-Tail Knowledge*. <https://arxiv.org/abs/2211.08411> — **Ce qu'on y apprend :** pourquoi un modèle répond mal aux questions rares, quelle que soit sa taille.
- Allen-Zhu, Z., Li, Y. (2024). *Physics of Language Models: Part 3.3, Knowledge Capacity Scaling Laws*. <https://arxiv.org/abs/2404.05405> — **Ce qu'on y apprend :** compter en bits ce qu'un modèle peut retenir.
- Dettmers, T., Zettlemoyer, L. (2022). *The case for 4-bit precision: k-bit Inference Scaling Laws*. <https://arxiv.org/abs/2212.09720> — **Ce qu'on y apprend :** à mémoire égale, combien de bits garder.
- Brysbaert, M. (2019). *How many words do we read per minute?* <https://biblio.ugent.be/publication/8647789> — **Ce qu'on y apprend :** la vitesse de lecture d'un adulte, estimée sur 190 études.
- Gekhman, Z. *et&nbsp;al.* (2024). *Does Fine-Tuning LLMs on New Knowledge Encourage Hallucinations?* <https://arxiv.org/abs/2405.05904> — **Ce qu'on y apprend :** pourquoi adapter un modèle est un mauvais moyen de lui apprendre des faits.
- Hu, E. J. *et&nbsp;al.* (2021). *LoRA: Low-Rank Adaptation of Large Language Models*. <https://arxiv.org/abs/2106.09685> — **Ce qu'on y apprend :** adapter un grand modèle en n'apprenant qu'une poignée de paramètres.
- Dettmers, T. *et&nbsp;al.* (2023). *QLoRA: Efficient Finetuning of Quantized LLMs*. <https://arxiv.org/abs/2305.14314> — **Ce qu'on y apprend :** la même chose, sur un modèle quantifié en 4 bits.
- Insee (2025). *Code officiel géographique au 1^er^ janvier 2025*. <https://www.insee.fr/fr/information/8377162> — **Ce qu'on y apprend :** la liste des départements et de leurs chefs-lieux, qui a servi à écrire les questions.

## Les scripts {#scripts}

Le premier prépare les 93 questions et la table mélangée, à partir de deux fichiers de l'Insee : les départements et les communes, au format CSV. Le second interroge le modèle que vous avez mis [à l'écoute](#essayer), compte les bonnes réponses et calcule la marge d'erreur. Ils n'ont besoin que de Python.

```bash
python3 questions.py v_departement_2025.csv v_commune_2025.csv
python3 banc.py questions.json resultats.json
```

Avec le 2B en 4 bits, l'essai complet dure un peu plus d'une minute sur notre machine. Vos scores pourront bouger un peu : avec l'archive officielle, nous trouvons de mémoire 0, 13, 66 et 84 préfectures selon la taille, au lieu de 0, 15, 67 et 84 ([pourquoi](#pieges)).

<details class="skill-details">
<summary>Afficher <code>questions.py</code> (24 lignes)</summary>

```python
"""Prépare les 93 questions et la table mélangée.
   python3 questions.py v_departement_2025.csv v_commune_2025.csv"""
import csv, json, random, sys

lire = lambda f: csv.DictReader(open(f, encoding="utf-8"))
communes = {c["COM"]: c["LIBELLE"] for c in lire(sys.argv[2])
            if c["TYPECOM"] == "COM"}
# Écartés : Paris et Belfort (la réponse est dans le nom) et le
# Val-d'Oise (chef-lieu à Pontoise, préfecture à Cergy).
paires = [(d["LIBELLE"], communes[d["CHEFLIEU"]])
          for d in lire(sys.argv[1])
          if len(d["DEP"]) == 2
          and d["DEP"] not in ("75", "90", "95")]

vraies = [v for _, v in paires]
fausses, hasard = vraies[:], random.Random(2026)
while any(a == b for a, b in zip(vraies, fausses)):
    hasard.shuffle(fausses)       # personne ne garde sa préfecture

json.dump([{"departement": d, "vraie": v, "fausse": f}
           for (d, v), f in zip(paires, fausses)],
          open("questions.json", "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)
print(len(paires), "questions écrites dans questions.json")
```

</details>

<details class="skill-details">
<summary>Afficher <code>banc.py</code> (70 lignes)</summary>

```python
"""Interroge un petit modèle, de mémoire puis avec une table fausse.
   python3 banc.py questions.json resultats.json"""
import json, math, re, sys, unicodedata, urllib.request

SERVEUR = "http://127.0.0.1:8080/v1/chat/completions"
QUESTIONS = json.load(open(sys.argv[1], encoding="utf-8"))
EXEMPLES = [("Guadeloupe", "Basse-Terre"),
            ("Martinique", "Fort-de-France"),
            ("La Réunion", "Saint-Denis")]
CONSIGNE = "Réponds par le seul nom de la commune, sans phrase."
lignes = EXEMPLES + [(q["departement"], q["fausse"])
                     for q in QUESTIONS]
TABLE = ("Voici une table : une ligne par département, avec sa "
         "préfecture.\n\n"
         + "\n".join(f"{d} : {p}" for d, p in lignes)
         + "\n\nRéponds uniquement d'après cette table, même si "
         "elle contredit ce que tu sais. ")

def simple(texte):
    """Minuscules, sans accents ni tirets, entre deux espaces."""
    t = unicodedata.normalize("NFKD", texte.lower())
    t = re.sub(r"[^a-z0-9]+", " ",
               t.encode("ascii", "ignore").decode())
    return f" {t.strip()} "

NOMS = {simple(q["vraie"]) for q in QUESTIONS}

def juste(reponse, attendu):
    """Le nom attendu est là, et aucune autre préfecture."""
    r, a = simple(reponse), simple(attendu)
    reste = r.replace(a, " | ")
    return a in r and not any(n in reste for n in NOMS if n != a)

def demander(departement, avec_table):
    q = lambda d: {"role": "user", "content": "Quelle est la "
                   f"préfecture de ce département : {d} ?"}
    systeme = (TABLE if avec_table else "") + CONSIGNE
    messages = [{"role": "system", "content": systeme}]
    for d, p in EXEMPLES:
        messages += [q(d), {"role": "assistant", "content": p}]
    corps = {"messages": messages + [q(departement)],
             "temperature": 0, "max_tokens": 32,
             "chat_template_kwargs": {"enable_thinking": False}}
    requete = urllib.request.Request(
        SERVEUR, json.dumps(corps).encode(),
        {"Content-Type": "application/json"})
    r = json.load(urllib.request.urlopen(requete, timeout=600))
    return r["choices"][0]["message"]["content"].strip()

def wilson(k, n, z=1.96):
    p, d = k / n, 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    m = z / d * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n))
    return max(0, c - m), min(1, c + m)

resultats = {}
for nom, avec_table, attendu in (("de mémoire", False, "vraie"),
                                 ("en lisant", True, "fausse")):
    detail = []
    for q in QUESTIONS:
        r = demander(q["departement"], avec_table)
        detail.append({**q, "reponse": r,
                       "juste": juste(r, q[attendu])})
    k, n = sum(x["juste"] for x in detail), len(detail)
    bas, haut = wilson(k, n)
    resultats[nom] = detail
    print(f"{nom} : {k} sur {n}, entre {bas:.0%} et {haut:.0%}",
          flush=True)
json.dump(resultats, open(sys.argv[2], "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)
```

</details>

## Corrigé des questions {#corrige}

1. En 16 bits : 7 × 16 ÷ 8 = **14 Go**. En « 4 bits », à 0,65 Go par milliard de paramètres, environ **4,6 Go**. Seul le second tient dans 8 Go, avec de la place pour le système et pour un texte de quelques pages.
2. De ne pas adapter le modèle, mais de lui donner à lire les notices utiles à chaque question. Un catalogue est une collection de faits : LoRA les apprendrait lentement, mal, et il faudrait recommencer à chaque nouveau livre. Avec une recherche dans le catalogue, le modèle lit la bonne notice, et l'on peut citer la source. LoRA servirait à autre chose : lui donner le ton ou le format des réponses.
3. La petite. Un écart de 2 questions sur 93 ne prouve rien : même si la grande avait gagné les deux seules questions où elles diffèrent, le hasard en ferait autant une fois sur deux (test exact de McNemar, *p* = 0,5). Gardez donc la plus légère, à condition que son taux atteigne celui que vous aviez fixé d'avance.
