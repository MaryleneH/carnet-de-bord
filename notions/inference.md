---
title: "Inférence"
subtitle: "Ce qui se passe entre une question et sa réponse, et comment servir un modèle de langue vite, à beaucoup de monde, sans se ruiner"
date: 2026-12-31
page-layout: full
toc: false
tbl-colwidths: true
resources:
  - pas-a-pas.js
  - inference/moteur.py
  - inference/mesurer.py
  - inference/combien.py
  - inference/lots.py
  - inference/jardin.txt
  - inference/questions.txt
---

:::::: {.fiche}

*Ce cours apprend à faire tourner un modèle de langue : le comprendre, le mesurer, le loger, l'accélérer, et décider ce qu'il doit coûter. Il s'appuie sur un guide ouvert, le [LLM Inference Handbook](https://handbook.modular.com/) de Modular, que nous avons lu en entier et vérifié à la source. Il y ajoute des mesures faites sur un ordinateur ordinaire, quatre petits programmes à lancer, et des exercices avec leurs solutions.*

> **En bref.** Un modèle lit vite et écrit lentement. Lire occupe le calcul, écrire attend la mémoire. Tout le métier consiste à faire plus de travail avec chaque nombre apporté : servir plusieurs personnes au même passage, ne pas relire ce qui l'a déjà été, deviner plusieurs tokens d'avance. Sur notre ordinateur, une question est lue en moins d'une seconde au lieu de dix-huit quand son début est déjà connu. Trente-deux conversations menées ensemble donnent neuf fois plus de tokens par seconde. Mais on ne règle rien sans avoir mesuré, et on ne loue rien sans avoir compté.

::::: {.panel-tabset .fiche-onglets}

# L'idée {#onglet-idee}

## Entre la question et la réponse {#idee}

Un modèle de langue est un fichier : des milliards de nombres, figés à la fin de l'entraînement. Il ne fait rien tout seul. Pour obtenir une réponse, il faut charger ces nombres, lire la question, calculer la suite, puis recommencer pour la personne suivante. C'est cela, l'inférence.

> **Définition.** L'**inférence** est le calcul qui tire une réponse d'un modèle déjà entraîné. **Servir** un modèle (*serving*), c'est faire ce calcul pour beaucoup de monde, vite, sans panne, et à un prix supportable.

Un entraînement se paie une fois. L'inférence se paie à chaque question.

Tout le cours suit le même exemple. **Un jardin botanique ouvre un assistant.** On lui demande quand arroser l'agave, ou quelle plante est toxique. Avec chaque question, le programme envoie au modèle les mêmes consignes : dix-huit fiches de plantes, 1 414 tokens. (Un *token* est un morceau de mot. L'onglet suivant l'explique.) Il y a d'abord un seul visiteur. Puis trente. Puis mille.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>La vie d’une demande</strong> Un visiteur pose sa question. Voici ce qui se passe pendant les 24&nbsp;secondes qui suivent.</figcaption>
<div class="skill-carte">
<div class="infe demande">
<dl class="trois-chiffres fenetre-chiffres">
<div><dt>Temps écoulé</dt><dd><span data-valeurs="0 18.0 18.0 23.8 23.8">23,8</span><small>&nbsp;s</small></dd></div>
<div><dt>Tokens lus</dt><dd data-valeurs="0 1445 1445 1445 1445">1&#8239;445</dd></div>
<div><dt>Tokens écrits</dt><dd data-valeurs="0 0 1 45 45">45</dd></div>
</dl>
<div class="demande-fil">
<p class="de-vous">Quand arrose-t-on l’agave en hiver&#8239;?</p>
<p class="du-modele" data-pas="2-"><i class="demande-attente" data-pas="2" aria-hidden="true"></i><span data-pas="3-">L’</span><span data-pas="4-">agave se arrose une fois par mois en hiver. C’est dans la grande serre, sur l’allée sèche. Ne le cueille pas, il ne se touche pas.</span></p>
</div>
<div class="demande-piste" role="img" aria-label="Sur une ligne de temps de 25&nbsp;secondes, la lecture dure 18,0&nbsp;secondes, puis 45&nbsp;tokens sont écrits en 5,8&nbsp;secondes.">
<i class="est-lire" style="--d: 0; --l: 71.86" data-pas="2-"></i>
<i class="est-ecrire" style="--d: 71.86; --l: 23.26; --n: 45" data-pas="4-"></i>
<i class="est-repere" style="--d: 71.86" data-pas="3-"><span>premier mot</span></i>
</div>
<ol class="graduations" style="--n: 5" aria-hidden="true"><li>0</li><li>5</li><li>10</li><li>15</li><li>20</li><li>25&nbsp;s</li></ol>
<ul class="skill-legende"><li class="est-lu">lire la question, d’un seul bloc</li><li class="est-consigne">écrire la réponse, un trait par token</li></ul>
</div>
<ol class="pas-textes">
<li><b>La question part.</b> Elle fait une ligne. Mais le programme y joint les consignes du jardin. Le modèle reçoit 1&#8239;445&nbsp;tokens.</li>
<li><b>Il lit.</b> Tout, d’un bloc. L’ordinateur calcule à plein régime pendant 18&nbsp;secondes. Le visiteur, lui, ne voit rien.</li>
<li><b>Le premier mot.</b> C’est l’attente que l’on remarque. Tout ce qui précède s’appelle le temps du premier token.</li>
<li><b>Il écrit.</b> Un token, puis un autre, toutes les 0,13&nbsp;seconde. Le rythme est régulier&nbsp;: chaque token demande presque le même travail.</li>
<li><b>C’est fini, mais il reste une trace.</b> Pour écrire, l’ordinateur a gardé des notes sur toute la conversation&nbsp;: 0,22&nbsp;Go. C’est le cache KV, et tout le cours tourne autour de lui.</li>
</ol>
</div>
<p class="skill-note">Qwen3-4B réduit à 4&nbsp;bits, sur quatre cœurs, sans carte graphique. La réponse est telle que le modèle l’a écrite, faute comprise.</p>
</figure>
```

### Deux temps, deux freins {#deux-temps}

Une réponse se fait en deux temps, et ils ne se ressemblent pas.

- **Lire** (*prefill*). Le modèle lit toute la question d'un coup. Ce qui le freine, c'est le **calcul**.
- **Écrire** (*decode*). Il écrit un token, le relit, écrit le suivant. À chaque token, il doit parcourir de nouveau tous les nombres du modèle. Ce qui le freine, sur une carte graphique, c'est le **débit de la mémoire** : le temps d'amener ces nombres là où l'on calcule.

Sur notre ordinateur, le modèle lit 80 tokens par seconde, et n'en écrit que 8.

> **À retenir.** Quand quelqu'un dit « c'est lent », demandez d'abord : avant le premier mot, ou après ? Ce ne sont ni les mêmes causes, ni les mêmes remèdes.

### La carte du cours {#carte}

Chaque onglet règle le problème que le précédent a laissé.

| Le problème | L'idée | Onglet |
| :---------------------------------------- | :---------------------------------------- | :--------------- |
| Pour écrire un token, il faut tenir compte de tous les autres | Garder ce qu'on a déjà calculé : le cache KV | [Écrire](#ecrire) |
| « C'est lent » ne se corrige pas | Trois durées, et un débit utile | [Mesurer](#mesurer) |
| La mémoire est pleine bien avant que le calcul ne sature | Compter avant de louer, puis réduire | [Loger](#loger) |
| Une carte louée six dollars de l'heure ne sert qu'une personne à la fois | Le lot continu, les tranches, les pages | [Partager](#partager) |
| Mille visiteurs envoient les mêmes consignes | Ne lire qu'une fois le début commun | [Réutiliser](#reutiliser) |
| Le modèle n'écrit qu'un token à la fois | Un petit modèle propose, le gros vérifie | [Accélérer](#accelerer) |
| La nuit, la machine tourne pour personne | Le prix d'un token utile | [Exploiter](#exploiter) |

### Le guide, et ce que nous en avons fait {#guide}

Ce cours est bâti sur un seul document : le [LLM Inference Handbook](https://handbook.modular.com/), un guide en anglais, gratuit et [ouvert](https://github.com/modular/llm-inference-handbook). Il compte 59 pages et il est tenu à jour : sa dernière modification date du 29 décembre 2026. C'est la meilleure vue d'ensemble que nous connaissions. Nous l'avons lu en entier, et nous avons ajouté trois choses.

- **Des mesures.** Nous avons refait les expériences qui tiennent sur un ordinateur ordinaire, à quatre cœurs et sans carte graphique. Sa mémoire débite soixante fois moins que celle d'une carte. Mais les lois sont les mêmes, et on les voit mieux au ralenti.
- **Des vérifications.** Nous sommes remontés aux articles cités. Le guide se trompe parfois, ou va trop vite : ces points sont [réunis ici](#trop-vite).
- **Des exercices.** Les sept onglets du milieu se terminent par « À vous », avec les solutions.

Un mot sur la source. Le guide est publié par Modular, qui vend un moteur d'inférence, MAX, et qui appartient à Qualcomm, un fabricant de puces, [depuis juillet 2026](https://www.modular.com/blog/qualcomm-completes-acquisition-of-modular). Il recommande souvent MAX, essais de l'éditeur à l'appui. Les explications sont solides. Les comparaisons de produits se vérifient.

### Apprendre, pas seulement lire {#methode}

Pour chaque onglet, faites les choses dans cet ordre.

1. Lisez jusqu'à la figure, puis faites-la avancer pas à pas. À chaque étape, devinez la suivante.
2. S'il y a un programme, lancez-le. Il y en a quatre dans le cours, courts, à lire en entier. Aucun n'a besoin d'une carte graphique.
3. Faites « À vous » sur papier, avant d'ouvrir la solution.
4. Lisez la page du guide indiquée. Elle paraîtra facile, et vous aurez les mots anglais.

Le dernier onglet propose [un parcours en huit séances](#seances), des [pannes à diagnostiquer](#pannes) et un [lexique](#lexique).

[Comment écrit-il un token ?](#ecrire){.fiche-suite}

# Écrire {#onglet-ecrire}

## Un token à la fois {#ecrire}

Un modèle ne voit ni lettres ni mots. Un petit programme, le *tokenizer*, découpe d'abord le texte en **tokens** : des mots courts, des morceaux de mots longs, de la ponctuation. Voici la question d'un visiteur, telle que Qwen3 la reçoit. Chaque crochet est un token.

```text
[Qu][and][ ar][rose][-t][-on][ l]['][ag][ave][ ?]
```

Cinq mots, onze tokens. « Bonjour » n'en fait qu'un, « bonjour » en fait deux, et « 1898 » quatre, un par chiffre. Retenez-le, car tout se compte en tokens : la durée, la mémoire et la facture.

### Le modèle est une fonction

On lui donne une suite de tokens. Il rend une note à chacun des tokens qu'il connaît, environ 152 000, pour une seule place : la suivante. On en choisit un, on l'ajoute à la suite, et on recommence. Une réponse de soixante tokens demande donc soixante passages dans le modèle entier.

Le choix se règle.

- **Température 0** : on prend toujours le token le mieux noté.
- **Température plus haute** : on tire au sort, selon les notes. Plus elle monte, plus les chances s'égalisent.
- ***top-k* et *top-p*** : avant le tirage, on écarte les moins bien notés. On garde les *k* premiers, ou juste assez de tokens pour couvrir une part *p* des chances.

Ces réglages changent le texte. Ils ne changent pas la vitesse d'un passage.

### Où finit la question, où commence la réponse ? {#gabarit}

Un modèle ne sait faire qu'une chose : prolonger un texte. Pour qu'il réponde, on habille la question de balises, qui disent qui parle. Il a été entraîné sur des conversations habillées ainsi : après ces balises, la suite la plus probable est une réponse. C'est le **gabarit de conversation** (*chat template*). Voici ce que Qwen3 reçoit vraiment.

```text
<|im_start|>user
À quoi sert un jardin botanique ?<|im_end|>
<|im_start|>assistant
<think>

</think>

```

Il continue à partir de là. Il s'arrête quand il écrit à son tour la balise de fin, `<|im_end|>`, ou quand il atteint la longueur permise. Les balises `<think>`, refermées d'avance, lui demandent de répondre sans réfléchir d'abord.

Et sans balises ? À la même question, notre petit modèle ne répond pas. Il continue : « Quels sont les principes fondamentaux pour le développement d'un jardin botanique ? Quelles sont les principales caractéristiques d'un jardin botanique ? » Il a prolongé le texte, comme on le lui demandait.

Chaque modèle a son gabarit, livré avec lui, et le serveur l'applique pour vous. Quand un bon modèle répond à côté, vérifiez d'abord cela. Les balises comptent aussi dans la longueur : la question fait dix tokens, la demande vingt-deux.

### Imposer une forme {#forme}

Puisque chaque token reçoit une note, on peut en interdire. On met au plus bas la note de tous ceux qui casseraient le format attendu, et ils ne sortiront jamais. C'est le **décodage contraint** (*constrained decoding*). Grâce à lui, un moteur garantit un JSON valide, ou un simple « oui » ou « non ». À condition de le laisser finir : un JSON coupé par la longueur permise reste ouvert.

La forme est garantie. Le fond, non : un modèle peut remplir un JSON impeccable avec un nombre faux. L'un des [exercices](#a-vous-ecrire) vous fait écrire cette contrainte en quatre lignes.

### Ce que regarde un nouveau token {#attention}

Le modèle est un empilement de couches. Dans chacune, chaque token fabrique trois listes de nombres :

- sa **requête** (Q), qui dit ce qu'il cherche ;
- sa **clé** (K), qui dit à quoi on le reconnaît ;
- sa **valeur** (V), qui dit ce qu'il apporte.

Le nouveau token compare sa requête à toutes les clés. Il en tire des parts, dont la somme fait 1. Puis il mélange les valeurs selon ces parts. C'est l'**attention**.

Dans chaque couche, plusieurs attentions travaillent côte à côte. On les appelle des **têtes**. Le petit modèle de la figure en a seize par couche, et vingt-huit couches : 448 têtes. En voici une.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Ce que regarde le nouveau token</strong> «&nbsp;Le lis est blanc. La rose est rouge. Le lis est…&nbsp;» Le modèle doit écrire le quatorzième token.</figcaption>
<div class="skill-carte">
<div class="infe regard">
<p class="regard-titre">Ce que le dernier token accorde à chacun</p>
<ol class="regard-mots">
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.088" data-pas="3-" data-valeurs="0 0 0.088 0.088 0.088 0.088"></i><b style="--v: 0.088" data-pas="3-">9&nbsp;%</b></span><span class="regard-mot" data-su="6">Le</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.001" data-pas="3-" data-valeurs="0 0 0.001 0.001 0.001 0.001"></i></span><span class="regard-mot" data-su="6">lis</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.067" data-pas="3-" data-valeurs="0 0 0.067 0.067 0.067 0.067"></i><b style="--v: 0.067" data-pas="3-">7&nbsp;%</b></span><span class="regard-mot" data-su="6">est</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.695" data-pas="3-" data-valeurs="0 0 0.695 0.695 0.695 0.695"></i><b style="--v: 0.695" data-pas="3-">70&nbsp;%</b></span><span class="regard-mot" data-lu="4" data-su="6">blanc</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.000" data-pas="3-" data-valeurs="0 0 0.000 0.000 0.000 0.000"></i></span><span class="regard-mot" data-su="6">.</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.000" data-pas="3-" data-valeurs="0 0 0.000 0.000 0.000 0.000"></i></span><span class="regard-mot" data-su="6">La</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.000" data-pas="3-" data-valeurs="0 0 0.000 0.000 0.000 0.000"></i></span><span class="regard-mot" data-su="6">rose</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.000" data-pas="3-" data-valeurs="0 0 0.000 0.000 0.000 0.000"></i></span><span class="regard-mot" data-su="6">est</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.139" data-pas="3-" data-valeurs="0 0 0.139 0.139 0.139 0.139"></i><b style="--v: 0.139" data-pas="3-">14&nbsp;%</b></span><span class="regard-mot" data-su="6">rouge</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.000" data-pas="3-" data-valeurs="0 0 0.000 0.000 0.000 0.000"></i></span><span class="regard-mot" data-su="6">.</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.000" data-pas="3-" data-valeurs="0 0 0.000 0.000 0.000 0.000"></i></span><span class="regard-mot" data-su="6">Le</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.000" data-pas="3-" data-valeurs="0 0 0.000 0.000 0.000 0.000"></i></span><span class="regard-mot" data-su="6">lis</span></li>
<li><span class="regard-barre" aria-hidden="true"><i style="--v: 0.009" data-pas="3-" data-valeurs="0 0 0.009 0.009 0.009 0.009"></i></span><span class="regard-mot" data-actif="2-5" data-su="6">est</span></li>
<li class="regard-fin"><span class="regard-mot est-vide est-question" data-pas="1-4">?</span><span class="regard-mot est-suite" data-pas="5-">blanc</span></li>
</ol>
<p class="regard-titre">Les chances du token suivant</p>
<ol class="regard-suites">
<li data-pas="5-"><span>blanc</span><span class="regard-chance"><i style="--v: 0.360"></i>36&nbsp;%</span></li>
<li data-pas="5-"><span>ble…</span><span class="regard-chance"><i style="--v: 0.156"></i>16&nbsp;%</span></li>
<li data-pas="5-"><span>rouge</span><span class="regard-chance"><i style="--v: 0.059"></i>6&nbsp;%</span></li>
<li data-pas="5-"><span>noir</span><span class="regard-chance"><i style="--v: 0.051"></i>5&nbsp;%</span></li>
</ol>
</div>
<ol class="pas-textes">
<li><b>Treize tokens lus.</b> Chacun a sa clé et sa valeur. Il manque la suite.</li>
<li><b>Le dernier interroge les autres.</b> Sa requête est comparée à la clé de chaque token, la sienne comprise.</li>
<li><b>Il en tire des parts.</b> «&nbsp;blanc&nbsp;» reçoit 70&nbsp;%, «&nbsp;rouge&nbsp;» 14&nbsp;%. Presque tous les autres sont ignorés.</li>
<li><b>Il mélange les valeurs, selon ces parts.</b> Il emporte donc surtout ce qu’apporte «&nbsp;blanc&nbsp;», la couleur du lis.</li>
<li><b>La suite tombe.</b> Au bout des 28&nbsp;couches, «&nbsp;blanc&nbsp;» a 36&nbsp;% de chances. C’est le premier choix du modèle.</li>
<li><b>Et tout le reste peut être gardé.</b> Les treize clés et les treize valeurs ne changeront plus. C’est cela, le cache.</li>
</ol>
</div>
<p class="skill-note">Qwen3-0.6B, une tête d’attention parmi 448. Nous l’avons choisie parce qu’elle se lit bien. «&nbsp;ble…&nbsp;» est le début de «&nbsp;bleu&nbsp;».</p>
</figure>
```

Toutes les têtes ne se lisent pas aussi bien. En moyenne, sur les 448, le dernier token donne la moitié de son attention au tout premier token du texte, quel qu'il soit. C'est que les parts doivent faire 1, même quand une tête n'a rien à chercher. Elle les dépose alors au début (*attention sink*).

Regardez surtout ce qui sert à chaque passage. La requête du **nouveau** token, mais les clés et les valeurs de **tous les anciens**. Or un token ne voit que ceux qui le précèdent. Allonger le texte ne change donc ni sa clé, ni sa valeur. Une fois calculées, on peut les garder.

> **Définition.** Le **cache KV** garde, pour chaque couche, les clés (K) et les valeurs (V) de tous les tokens déjà lus. À chaque passage, on ne calcule plus que le nouveau token.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Garder plutôt que recalculer</strong> Une question de huit tokens, une réponse de six. Une ligne par passage dans le modèle.</figcaption>
<div class="skill-carte">
<div class="infe cache">
<div class="cache-camp">
<p class="cache-nom">Sans cache<span>tout recalculer à chaque passage</span></p>
<p class="cache-total"><b data-valeurs="8 17 27 63 63">63</b> tokens calculés</p>
<ol class="cache-cases" aria-hidden="true">
<li data-pas="1-" style="--k: 0"><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-sorti"></i></li>
<li data-pas="2-" style="--k: 0"><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
<li data-pas="3-" style="--k: 0"><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
<li data-pas="4-" style="--k: 0"><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
<li data-pas="4-" style="--k: 1"><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
<li data-pas="4-" style="--k: 2"><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
</ol>
</div>
<div class="cache-camp">
<p class="cache-nom">Avec le cache KV<span>garder les clés et les valeurs</span></p>
<p class="cache-total"><b data-valeurs="8 9 10 13 13">13</b> tokens calculés</p>
<ol class="cache-cases" aria-hidden="true">
<li data-pas="1-" style="--k: 0"><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-calcule"></i><i class="est-sorti"></i></li>
<li data-pas="2-" style="--k: 0"><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
<li data-pas="3-" style="--k: 0"><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
<li data-pas="4-" style="--k: 0"><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde est-ecrit"></i><i class="est-garde est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
<li data-pas="4-" style="--k: 1"><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde est-ecrit"></i><i class="est-garde est-ecrit"></i><i class="est-garde est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
<li data-pas="4-" style="--k: 2"><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde"></i><i class="est-garde est-ecrit"></i><i class="est-garde est-ecrit"></i><i class="est-garde est-ecrit"></i><i class="est-garde est-ecrit"></i><i class="est-calcule est-ecrit"></i><i class="est-sorti"></i></li>
</ol>
</div>
<ul class="skill-legende"><li class="est-lu">calculé à ce passage</li><li class="est-su">gardé du passage précédent</li><li class="est-sorti">le token écrit</li></ul>
</div>
<ol class="pas-textes">
<li><b>Premier passage.</b> Les huit tokens de la question sont nouveaux. Dans les deux cas, il faut tout calculer. Un premier token sort.</li>
<li><b>Deuxième passage.</b> Sans cache, on recalcule les huit anciens pour en ajouter un. Avec, on calcule seulement le nouveau.</li>
<li><b>Troisième passage.</b> Sans cache, il faut calculer de plus en plus de tokens. Avec, un seul à chaque fois.</li>
<li><b>Six passages.</b> 63&nbsp;tokens calculés contre 13. Et ce n’est qu’une réponse de six tokens.</li>
<li><b>Le prix.</b> Tout ce que l’on garde occupe la mémoire tant que la conversation dure. On échange du calcul contre de la place.</li>
</ol>
</div>
<p class="skill-note">Le même texte sort dans les deux cas&nbsp;: garder un nombre ou le recalculer revient au même.</p>
</figure>
```

Que vaut ce cache ? Nous avons envoyé la vraie demande du jardin, 1 445 tokens, à notre propre moteur, [que vous lirez plus bas](#moteur). Le premier token se fait attendre 17 secondes : il faut bien tout lire une fois. Ensuite, avec le cache, un token sort toutes les 0,2 seconde. Sans cache, toutes les 18 secondes, car chaque token oblige à tout relire. C'est plus de quatre-vingts fois plus long, pour la même réponse, au token près.

### Lire et écrire n'ont pas le même frein {#lire-ecrire}

| | Lire (*prefill*) | Écrire (*decode*) |
| :------------------------ | :------------------------------ | :------------------------------ |
| Tokens par passage | Tous ceux de la question | Un seul |
| Ce qui freine une carte | Le calcul | Le débit de la mémoire |
| Ce que ressent le visiteur | L'attente du premier mot | Le rythme des mots suivants |
| Sur notre ordinateur | 60 à 90 tokens par seconde | 8 tokens par seconde |

Pourquoi une telle différence ? Avant de calculer avec un nombre, il faut aller le chercher dans la mémoire. Quand le modèle lit, chaque nombre apporté sert pour tous les tokens de la question à la fois. Quand il écrit, il ne sert qu'une fois. La carte calcule un peu, puis attend la livraison suivante.

> **À retenir.** Lire occupe le calcul. Écrire l'affame. Presque toutes les idées de ce cours consistent à faire plus de travail avec chaque nombre apporté.

### Un moteur en cent lignes {#moteur}

Pour comprendre un moteur, le mieux est d'en lire un. Le nôtre fait 99 lignes. Il charge un vrai modèle, Qwen3-0.6B, lit la question, tient son cache, et répond. Il n'utilise que numpy, une bibliothèque de calcul : aucune boîte noire.

Une chose encore, pour le lire. Après l'attention, chaque couche fait un second calcul, sur chaque token séparément, sans regarder les autres. C'est là que sont la plupart de ses poids.

<details class="skill-details">
<summary><span>Le programme `moteur.py`, à lire dans l'ordre de ses quatre parties</span></summary>

```python
"""Un moteur d'inférence en cent lignes : Qwen3-0.6B, avec numpy pour seul outil de calcul.
   pip install numpy "tokenizers>=1"
   python3 moteur.py qwen3-0.6b "À quoi sert un jardin botanique ?"     (ajoutez « sans » pour couper le cache)"""
import json, sys, time
import numpy as np
from tokenizers import Tokenizer

# 1. LIRE LES POIDS. Un fichier safetensors : la longueur du sommaire, le sommaire en JSON, puis les nombres.
def lire_poids(chemin):
    with open(chemin, "rb") as f:
        n = int.from_bytes(f.read(8), "little")
        sommaire = json.loads(f.read(n))
    octets, poids = np.memmap(chemin, np.uint8, "r", offset=8 + n), {}
    for nom, t in sommaire.items():
        if nom != "__metadata__":
            debut, fin = t["data_offsets"]           # bf16 : les 16 premiers bits d'un nombre écrit sur 32
            bits = octets[debut:fin].view(np.uint16).astype(np.uint32) << 16
            poids[nom] = bits.view(np.float32).reshape(t["shape"])
    return poids

def normer(x, echelle):
    return x / np.sqrt((x * x).mean(-1, keepdims=True) + 1e-6) * echelle

def tourner(x, positions, base=1e6):
    """La position d'un token est écrite dans ses requêtes et ses clés, par une rotation (RoPE)."""
    demi = x.shape[-1] // 2
    angles = positions[:, None, None] * base ** (-np.arange(demi, dtype=np.float32) / demi)
    a, b = x[..., :demi], x[..., demi:]
    return np.concatenate([a * np.cos(angles) - b * np.sin(angles), a * np.sin(angles) + b * np.cos(angles)], -1)

# 2. LE CACHE KV. Pour chaque couche, les clés K et les valeurs V de tous les tokens déjà lus.
class Cache:
    def __init__(self, couches, tetes, taille, places=4096):
        self.K = np.zeros((couches, places, tetes, taille), np.float32)
        self.V = np.zeros_like(self.K)
        self.lus = 0                                 # combien de tokens sont déjà là

class Moteur:
    def __init__(self, dossier):
        c = json.load(open(f"{dossier}/config.json"))
        p = lire_poids(f"{dossier}/model.safetensors")
        self.couches, self.tetes, self.tetes_kv, self.taille = c["num_hidden_layers"], c["num_attention_heads"], c["num_key_value_heads"], c["head_dim"]
        self.table, self.norme = p["model.embed_tokens.weight"], p["model.norm.weight"]
        noms = {"q": "self_attn.q_proj", "k": "self_attn.k_proj", "v": "self_attn.v_proj", "o": "self_attn.o_proj",
                "qn": "self_attn.q_norm", "kn": "self_attn.k_norm", "n1": "input_layernorm", "n2": "post_attention_layernorm",
                "porte": "mlp.gate_proj", "monte": "mlp.up_proj", "descend": "mlp.down_proj"}
        self.w = [{k: p[f"model.layers.{i}.{nom}.weight"] for k, nom in noms.items()} for i in range(self.couches)]

    def cache(self):
        return Cache(self.couches, self.tetes_kv, self.taille)

    # 3. UN PASSAGE. On lit n tokens d'un coup, on range leurs clés et leurs valeurs, on note chaque suite possible.
    def passer(self, tokens, cache, toutes=False):
        n, avant = len(tokens), cache.lus
        apres, positions = avant + n, np.arange(avant, avant + n, dtype=np.float32)
        x = self.table[tokens]
        futur = np.triu(np.full((n, apres), -np.inf, np.float32), avant + 1)    # un token ne voit pas la suite
        for i, w in enumerate(self.w):
            h = normer(x, w["n1"])
            q = normer((h @ w["q"].T).reshape(n, self.tetes, self.taille), w["qn"])
            k = normer((h @ w["k"].T).reshape(n, self.tetes_kv, self.taille), w["kn"])
            v = (h @ w["v"].T).reshape(n, self.tetes_kv, self.taille)
            cache.K[i, avant:apres], cache.V[i, avant:apres] = tourner(k, positions), v
            K, V = cache.K[i, :apres], cache.V[i, :apres]
            groupe = self.tetes // self.tetes_kv                                # GQA : une clé sert à deux requêtes
            K, V = np.repeat(K, groupe, 1).transpose(1, 2, 0), np.repeat(V, groupe, 1).transpose(1, 0, 2)
            notes = tourner(q, positions).transpose(1, 0, 2) @ K / self.taille ** 0.5 + futur
            parts = np.exp(notes - notes.max(-1, keepdims=True))
            parts /= parts.sum(-1, keepdims=True)                               # l'attention : des parts, de somme 1
            x = x + (parts @ V).transpose(1, 0, 2).reshape(n, -1) @ w["o"].T
            h = normer(x, w["n2"])
            porte = h @ w["porte"].T
            x = x + (porte / (1 + np.exp(np.minimum(-porte, 60))) * (h @ w["monte"].T)) @ w["descend"].T
        cache.lus = apres
        return normer(x if toutes else x[-1:], self.norme) @ self.table.T

# 4. ÉCRIRE. Lire la question en un passage (prefill), puis ajouter un token par passage (decode).
GABARIT = "<|im_start|>user\n{}<|im_end|>\n<|im_start|>assistant\n<think>\n\n</think>\n\n"

def ecrire(moteur, tokens, combien, avec_cache=True, fin=None):
    cache, sortie, durees = moteur.cache(), [], []
    while len(sortie) < combien and sortie[-1:] != [fin]:
        depart = time.perf_counter()
        if not avec_cache:
            cache, a_lire = moteur.cache(), tokens + sortie                     # on oublie tout, et on relit tout
        else:
            a_lire = sortie[-1:] or tokens                                      # le premier passage lit la question
        sortie.append(int(moteur.passer(a_lire, cache)[-1].argmax()))           # le token le mieux noté
        durees.append(time.perf_counter() - depart)
    return sortie, durees

if __name__ == "__main__":
    dossier, texte = sys.argv[1], sys.argv[2]
    mots, moteur = Tokenizer.from_file(f"{dossier}/tokenizer.json").compile(), Moteur(dossier)
    tokens, fin = mots.encode(GABARIT.format(texte)).ids, mots.encode("<|im_end|>").ids[0]
    sortie, durees = ecrire(moteur, tokens, 60, "sans" not in sys.argv[3:], fin)
    print(mots.decode(sortie))
    print(f"\n{len(tokens)} tokens lus. Premier token : {durees[0] * 1000:.0f} ms. "
          f"Les suivants : {np.mean(durees[1:]) * 1000:.0f} ms chacun, le dernier {durees[-1] * 1000:.0f} ms.")
```

</details>

Pour l'essayer, téléchargez [moteur.py](inference/moteur.py), puis le modèle (1,5 Go).

```bash
pip install numpy "tokenizers>=1" huggingface_hub
hf download Qwen/Qwen3-0.6B --local-dir qwen3-0.6b
python3 moteur.py qwen3-0.6b "À quoi sert un jardin botanique ?"
python3 moteur.py qwen3-0.6b "À quoi sert un jardin botanique ?" sans
```

Voici ce que la première affiche chez nous.

```text
Un jardin botanique sert plusieurs objectifs :

1. **Éducation et préservation des plantes** : Il permet aux citoyens de comprendre les plantes, les leurres, et les cycles écologiques.  
2. **Aménagement écologique** :

22 tokens lus. Premier token : 519 ms. Les suivants : 76 ms chacun, le dernier 67 ms.
```

La seconde coupe le cache. Elle rend le même texte, et termine par cette ligne.

```text
22 tokens lus. Premier token : 436 ms. Les suivants : 613 ms chacun, le dernier 822 ms.
```

Avec le cache, le dernier token ne coûte pas plus cher que les autres. Sans lui, le prix monte à mesure que le texte s'allonge : 613 millisecondes en moyenne, 822 pour le dernier. Et la question ne fait ici que 22 tokens.

Est-il juste ? Nous avons posé les mêmes questions à llama.cpp, un moteur très répandu, avec les mêmes poids. Six essais, 337 tokens : pas un seul ne diffère. Avec les poids réduits à 8 bits, le texte finit toujours par s'écarter. Une fois après 5 tokens, une autre après 56.

Un piège, au passage. La première version était plus de dix fois trop lente. Une racine carrée rendait un nombre sur 64 bits au lieu de 32. Par contagion, tout le calcul passait en 64 bits. Dans l'inférence, le nombre de bits n'est jamais un détail.

### À vous {#a-vous-ecrire}

::: {.exercices}

<details class="fiche-question">
<summary><span>La question et ses consignes font 1 445 tokens. La réponse en fait 60. Combien de tokens le modèle traite-t-il en tout, avec le cache ? Et sans ?</span></summary>

Avec le cache, il lit la question une fois, puis un token à chacun des 59 passages suivants : 1 504 tokens. Sans cache, il relit tout à chaque passage : 1 445, puis 1 446, et ainsi de suite, soixante fois. Cela fait 88 470 tokens, 59 fois plus. Le dernier token écrit n'est jamais relu : il n'y a plus rien à écrire après lui.

</details>

<details class="fiche-question">
<summary><span>Le modèle lit 1 400 tokens d'un coup. Pourquoi ne peut-il pas en écrire 60 d'un coup ?</span></summary>

Quand il lit, tous les tokens sont déjà connus. On peut donc les traiter ensemble. Quand il écrit, le deuxième token dépend du premier, qui n'existe pas encore. L'onglet [Accélérer](#accelerer) montre comment contourner cela : en devinant.

</details>

<details class="fiche-question">
<summary><span>Dans `moteur.py`, une ligne choisit le token : `.argmax()`. Remplacez-la par un tirage au sort, avec une température.</span></summary>

On divise les notes par la température, on les change en chances, puis on tire.

```python
def tirer(notes, temperature, hasard=np.random.default_rng(1)):
    if temperature == 0:
        return int(notes.argmax())
    chances = np.exp((notes - notes.max()) / temperature)
    return int(hasard.choice(len(notes), p=chances / chances.sum()))
```

Essayez 0,2 puis 1,5. Diviser par un petit nombre creuse les écarts : le premier gagne presque toujours. Diviser par un grand nombre les écrase : le modèle divague. À 1,5, le nôtre a mêlé dans une seule phrase du français, du chinois, de l'arabe et de l'hébreu. La soustraction du maximum ne change pas les chances. Elle évite seulement des nombres trop grands pour l'ordinateur.

</details>

<details class="fiche-question">
<summary><span>Obligez maintenant `moteur.py` à répondre par « oui » ou par « non », et rien d'autre.</span></summary>

On ne regarde que les notes de deux tokens, et l'on prend la meilleure.

```python
def oui_ou_non(moteur, mots, question):
    permis = [mots.encode(mot).ids[0] for mot in ("Oui", "Non")]
    demande = GABARIT.format(question + " Réponds par oui ou par non.")
    notes = moteur.passer(mots.encode(demande).ids, moteur.cache())[-1]
    return ("oui", "non")[int(notes[permis].argmax())]
```

Essayez-la sur seize questions dont vous connaissez la réponse, moitié « oui », moitié « non ». Nous l'avons fait avec trois tailles de modèle. Bonnes réponses sur seize : 8 avec 0,6 milliard de paramètres, 12 avec 1,7 milliard, 13 avec 4 milliards. Le plus petit répond « non » à tout, et a donc juste une fois sur deux. Le plus gros affirme que le laurier-rose n'est pas toxique. Il l'est. Une forme parfaite peut cacher une réponse fausse.

</details>

:::

**Dans le guide :** [How does LLM inference work?](https://handbook.modular.com/llm-inference-basics/how-does-llm-inference-work/), puis [Inference parameters](https://handbook.modular.com/model-interaction/inference-parameters/).

[Comment dire qu'il est rapide ?](#mesurer){.fiche-suite}

# Mesurer {#onglet-mesurer}

## Trois durées {#mesurer}

« L'assistant est lent. » Cette phrase ne se corrige pas. Il faut d'abord savoir quelle attente est longue. On en mesure trois.

- **Le premier token** (*time to first token*, TTFT). De l'envoi de la question au premier mot. Il contient l'attente dans la file, puis la lecture.
- **Les suivants.** Le temps entre deux tokens. Chaque pause s'appelle *inter-token latency* (ITL). Leur moyenne sur une réponse s'appelle *time per output token* (TPOT). La moyenne donne le rythme. Seules les pauses, une à une, montrent les à-coups.
- **Le total** (*end-to-end latency*, E2EL). De l'envoi au dernier mot.

Une formule les relie : **total = premier + (nombre de tokens − 1) × moyenne des suivants**.

Combien viser ? Cela dépend de l'usage. Le guide propose un premier token en moins de 500 millisecondes pour une conversation, et en moins de 100 pour compléter du code. Pour le rythme, pensez au lecteur : un adulte lit [environ six tokens par seconde](/notions/slm.md#la-vitesse). Aller beaucoup plus vite ne lui sert à rien. Un *agent*, c'est-à-dire un programme qui appelle le modèle en boucle, lit aussi vite que le modèle écrit : il y gagne toujours.

### La médiane rassure, le P99 prévient {#centiles}

Rangez cent visiteurs, du mieux servi au plus mal servi. La **médiane** est l'attente du cinquantième. Le **P99** est celle du quatre-vingt-dix-neuvième : un seul a attendu davantage.

Pourquoi s'occuper d'un visiteur sur cent ? Parce que personne ne pose une seule question. Un agent qui appelle le modèle cent fois de suite a 63 % de chances de rencontrer au moins une de ces attentes extrêmes : c'est 1 − 0,99^100^. Le cas rare d'une demande devient le cas courant d'une journée.

### Le débit, et le débit utile {#debit-utile}

Le **débit** (*throughput*) compte les tokens écrits par seconde, pour tous les visiteurs réunis. (Certains y ajoutent les tokens lus : demandez toujours ce que l'on compte.) Il est facile à faire monter : il suffit d'ajouter des visiteurs. Mais passé un certain point, le débit ne monte plus. Seule l'attente monte.

Il faut donc se fixer un **objectif** (*service level objective*, SLO). Ici : un premier token en moins de deux secondes, puis au moins cinq tokens par seconde. Le **débit utile** (*goodput*) ne compte que les demandes servies dans l'objectif.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Le débit s’arrête de monter, pas l’attente</strong> Des visiteurs posent leurs questions au hasard, de plus en plus souvent. Plus on va vers la droite, plus ils sont nombreux. Plus on monte, plus le premier mot se fait attendre.</figcaption>
<div class="skill-carte">
<div class="infe foule">
<dl class="trois-chiffres fenetre-chiffres">
<div><dt>Demandes par seconde</dt><dd data-valeurs="1.0 2.0 3.0 3.5 4.0 4.0">4,0</dd></div>
<div><dt>Tokens par seconde</dt><dd data-valeurs="15 32 48 52 54 54">54</dd></div>
<div><dt>Servis dans l’objectif</dt><dd><span data-valeurs="100 100 84 46 32 32">32</span><small>&nbsp;%</small></dd></div>
</dl>
<div class="foule-cadre" role="img" aria-label="L’attente du premier mot selon le nombre de demandes par seconde.">
<svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><path class="est-p99" d="M25.0 98.23 L50.0 97.32" data-pas="2-"/><path class="est-p99" d="M50.0 97.32 L75.0 79.09" data-pas="3-"/><path class="est-p99" d="M75.0 79.09 L87.5 42.68" data-pas="4-"/><path class="est-p99" d="M87.5 42.68 L100.0 15.43" data-pas="5-"/><path class="est-p50" d="M25.0 99.36 L50.0 99.14" data-pas="2-"/><path class="est-p50" d="M50.0 99.14 L75.0 97.85" data-pas="3-"/><path class="est-p50" d="M75.0 97.85 L87.5 89.0" data-pas="4-"/><path class="est-p50" d="M87.5 89.0 L100.0 77.18" data-pas="5-"/></svg>
<ol class="foule-points"><li class="est-p99" style="--x: 25.0%; --y: 98.23%" data-pas="1-"></li><li class="est-p99" style="--x: 50.0%; --y: 97.32%" data-pas="2-"></li><li class="est-p99" style="--x: 75.0%; --y: 79.09%" data-pas="3-"></li><li class="est-p99" style="--x: 87.5%; --y: 42.68%" data-pas="4-"></li><li class="est-p99" style="--x: 100.0%; --y: 15.43%" data-pas="5-"></li><li class="est-p50" style="--x: 25.0%; --y: 99.36%" data-pas="1-"></li><li class="est-p50" style="--x: 50.0%; --y: 99.14%" data-pas="2-"></li><li class="est-p50" style="--x: 75.0%; --y: 97.85%" data-pas="3-"></li><li class="est-p50" style="--x: 87.5%; --y: 89.0%" data-pas="4-"></li><li class="est-p50" style="--x: 100.0%; --y: 77.18%" data-pas="5-"></li></ol>
<p class="foule-objectif" style="--v: 10"><span>l’objectif&nbsp;: 2&nbsp;secondes</span></p>
<ol class="fois-hauteurs" aria-hidden="true"><li style="--v: 0">0</li><li style="--v: 25">5</li><li style="--v: 50">10</li><li style="--v: 75">15</li><li style="--v: 100">20&nbsp;s</li></ol>
<ol class="foule-axe" aria-hidden="true"><li style="--v: 0.0">0</li><li style="--v: 25.0">1</li><li style="--v: 50.0">2</li><li style="--v: 75.0">3</li><li style="--v: 100.0">4</li></ol>
</div>
<ul class="skill-legende"><li class="est-consigne">médiane du premier token</li><li class="est-lu">P99 du premier token</li></ul>
</div>
<ol class="pas-textes">
<li><b>Une demande par seconde.</b> Le premier mot arrive en 0,13&nbsp;seconde. Tout le monde est servi à temps.</li>
<li><b>Deux.</b> Le débit double. L’attente ne bouge presque pas.</li>
<li><b>Trois.</b> La médiane rassure encore&nbsp;: 0,4&nbsp;seconde. Mais les plus mal servis attendent plus de 4&nbsp;secondes. Le P99 a franchi l’objectif le premier.</li>
<li><b>Trois et demie.</b> La médiane cède à son tour. Moins d’un visiteur sur deux est servi à temps.</li>
<li><b>Quatre.</b> Le serveur n’a jamais écrit autant&nbsp;: 54&nbsp;tokens par seconde. Et seul un visiteur sur trois est servi à temps.</li>
<li><b>Que regarder&#8239;?</b> Le débit dit que tout va mieux. L’objectif dit que le service est perdu. Pour le tenir, ce serveur doit s’arrêter entre deux et trois demandes par seconde.</li>
</ol>
</div>
<p class="skill-note">Qwen3-0.6B sur 8&nbsp;bits, huit conversations à la fois, quatre cœurs. Les consignes, raccourcies à 450&nbsp;tokens, sont déjà en cache. Chaque point réunit deux essais de 50&nbsp;secondes, avec notre programme <code>mesurer.py</code>.</p>
</figure>
```

De trois à quatre demandes par seconde, le débit monte encore, de 48 à 54 tokens par seconde. Le débit utile, lui, s'effondre : le serveur contentait 2,3 visiteurs par seconde, il n'en contente plus qu'un. Un tableau de bord qui n'affiche que le débit ne verrait rien.

Un détail, pour vos propres essais. Quand les demandes arrivent plus vite qu'elles ne partent, la file grandit tant que l'essai dure. L'attente mesurée ne décrit plus le serveur. Elle dit seulement combien de temps vous avez insisté.

> **À retenir.** Un débit sans objectif ne dit rien. Demandez toujours : combien de demandes par seconde, servies en combien de temps, pour quelle part des visiteurs ?

### La loi de Little {#little}

Le guide n'en parle pas, et c'est pourtant l'outil le plus utile pour dimensionner un service.

> **demandes en cours = demandes par seconde × durée d'une demande**

Elle est vraie pour toute file d'attente stable, quelle que soit la façon dont les gens arrivent. S'il arrive deux visiteurs par seconde, et que chaque réponse prend huit secondes, seize conversations sont en cours, en moyenne. Votre serveur n'a que huit places ? Alors la file s'allonge sans fin. Il faut plus de places, si la mémoire le permet, des réponses plus courtes, ou une autre machine.

### Mesurer comme une foule {#mesurer-foule}

Notre programme de mesure fait 72 lignes. Il envoie des questions à des instants tirés au hasard, reçoit chaque réponse morceau par morceau, et note l'heure de chacun. Il parle le format d'OpenAI, que presque tous les serveurs comprennent.

<details class="skill-details">
<summary><span>Le programme `mesurer.py`</span></summary>

```python
"""Mesurer un serveur de modèles comme le ferait une foule.
   python3 mesurer.py http://127.0.0.1:8080 consignes.txt questions.txt 0.5 60
   Les questions partent au hasard, 0,5 par seconde en moyenne, pendant 60 secondes.
   Essayé avec llama.cpp. vLLM, SGLang et MAX parlent le même format : celui d'OpenAI.
   Si le serveur tient plusieurs modèles, ajoutez le nom du vôtre à la fin de la commande."""
import json, math, random, sys, threading, time, urllib.request

SEUIL_PREMIER, SEUIL_SUIVANTS = 2.0, 0.20        # l'objectif : premier token en 2 s, puis 5 tokens par seconde

def premier_modele(adresse):
    """Le nom du premier modèle que le serveur annonce. Beaucoup refusent une demande qui se trompe de nom."""
    return json.load(urllib.request.urlopen(adresse + "/v1/models", timeout=10))["data"][0]["id"]

def demander(adresse, consignes, question, longueur=80, modele="local"):
    """Pose une question et note l'heure de chaque morceau reçu : un token avec llama.cpp, parfois plusieurs avec vLLM."""
    corps = {"messages": [{"role": "system", "content": consignes}, {"role": "user", "content": question}],
             "max_tokens": longueur, "temperature": 0, "stream": True, "model": modele,
             "chat_template_kwargs": {"enable_thinking": False}}     # avec Ollama : "reasoning_effort": "none"
    requete = urllib.request.Request(adresse + "/v1/chat/completions", json.dumps(corps).encode(), {"Content-Type": "application/json"})
    depart, heures = time.perf_counter(), []
    with urllib.request.urlopen(requete, timeout=600) as flux:
        for ligne in flux:
            if ligne.startswith(b"data: {"):
                choix = json.loads(ligne[6:]).get("choices") or [{}]
                if choix[0].get("delta", {}).get("content"):
                    heures.append(time.perf_counter() - depart)
    return heures

def bilan(heures):
    """D'une liste d'heures aux durées qui comptent : premier token, suivants en moyenne, plus longue pause, total."""
    premier, total = heures[0], heures[-1]
    pauses = [b - a for a, b in zip(heures, heures[1:])] or [0]
    return premier, sum(pauses) / len(pauses), max(pauses), total

def rang(valeurs, p):
    """Le centile p : la plus petite valeur que p % des mesures ne dépassent pas."""
    v = sorted(valeurs)
    return v[max(0, math.ceil(p / 100 * len(v)) - 1)]

def essai(adresse, consignes, questions, rythme, duree, graine=1, modele="local"):
    hasard, fils, mesures = random.Random(graine), [], []
    def un_visiteur(question):
        try:
            mesures.append(demander(adresse, consignes, question, modele=modele))
        except OSError:
            mesures.append([])                                       # une erreur est une demande ratée, pas une absence
    debut = time.perf_counter()
    prochain = hasard.expovariate(rythme)                            # des arrivées au hasard, pas un métronome
    while prochain < duree:
        time.sleep(max(0, debut + prochain - time.perf_counter()))
        fils.append(threading.Thread(target=un_visiteur, args=(hasard.choice(questions),)))
        fils[-1].start()
        prochain += hasard.expovariate(rythme)
    for f in fils:
        f.join()
    return mesures, time.perf_counter() - debut

if __name__ == "__main__":
    adresse, consignes, questions = sys.argv[1], open(sys.argv[2], encoding="utf-8").read(), open(sys.argv[3], encoding="utf-8").read().splitlines()
    try:
        modele = sys.argv[6] if len(sys.argv) > 6 else premier_modele(adresse)
    except OSError:
        raise SystemExit("Le serveur ne répond pas. Est-il lancé, à la bonne adresse ?")
    mesures, temps = essai(adresse, consignes, questions, float(sys.argv[4]), float(sys.argv[5]), modele=modele)
    bilans = [bilan(h) for h in mesures if h]
    if not bilans:
        raise SystemExit(f"Aucune réponse. Le serveur connaît-il le modèle « {modele} » ?")
    bons = sum(b[0] <= SEUIL_PREMIER and b[1] <= SEUIL_SUIVANTS for b in bilans)
    print(f"{len(mesures)} demandes, {len(mesures) - len(bilans)} en erreur, {sum(map(len, mesures)) / temps:.1f} tokens par seconde en tout")
    for nom, i in (("premier token", 0), ("suivants", 1), ("plus longue pause", 2), ("total", 3)):
        print(f"{nom:>18} : " + "   ".join(f"{e} {rang([b[i] for b in bilans], p):6.2f} s" for e, p in (("médiane", 50), ("P90", 90), ("P99", 99))))
    print(f"{bons} demandes sur {len(mesures)} dans l'objectif, soit {bons / temps:.2f} par seconde : c'est le débit utile")
```

</details>

```bash
llama-server -m Qwen3-0.6B-Q8_0.gguf -np 8 -c 16384 --kv-unified --port 8080
python3 mesurer.py http://127.0.0.1:8080 jardin.txt questions.txt 0.5 60
```

Voici ce qu'il affiche chez nous.

```text
26 demandes, 0 en erreur, 7.3 tokens par seconde en tout
     premier token : médiane   0.41 s   P90   1.59 s   P99   4.78 s
          suivants : médiane   0.08 s   P90   0.14 s   P99   0.15 s
 plus longue pause : médiane   0.09 s   P90   0.50 s   P99   0.65 s
             total : médiane   1.47 s   P90   3.40 s   P99   6.56 s
24 demandes sur 26 dans l'objectif, soit 0.41 par seconde : c'est le débit utile
```

Le visiteur du milieu attend 0,4 seconde. Le plus mal servi attend 4,8 secondes : c'est le tout premier, celui pour qui le serveur a dû lire les consignes. Les suivants en profitent, grâce à l'option `--kv-unified`, qui met en commun ce que les huit places ont déjà lu. Un exercice de [l'onglet Réutiliser](#a-vous-reutiliser) vous fera mesurer la même chose sans elle.

Téléchargez [mesurer.py](inference/mesurer.py), avec les [consignes du jardin](inference/jardin.txt) et les [trente questions](inference/questions.txt). Pour installer un moteur, voyez la notion [SLM](/notions/slm.md#essayer). La commande ci-dessus envoie une trentaine de demandes. Sur si peu, le P99 n'est que la pire : comptez-en plusieurs centaines avant de le croire.

Cinq pièges faussent la plupart des mesures.

- **Attendre la réponse avant d'envoyer la question suivante.** Quand le serveur ralentit, le test ralentit avec lui et cache le problème. Les vrais visiteurs n'attendent pas que les autres aient fini. C'est pourquoi le programme fixe les départs à l'avance.
- **Reposer toujours la même question.** Le serveur réutilise ce qu'il a déjà lu (c'est l'onglet [Réutiliser](#reutiliser)), et la mesure devient trop belle.
- **Comparer des réponses de longueurs différentes.** Une réponse courte finit plus tôt. Ce n'est pas un moteur plus rapide.
- **Oublier les erreurs.** Une demande refusée est très rapide. Elle doit compter comme un échec.
- **Confondre deux moyennes.** Un visiteur reçoit 11 tokens, espacés d'une seconde. Un autre en reçoit 101, espacés d'un dixième de seconde. La moyenne par visiteur donne 0,55 seconde. La moyenne par token donne 0,18. Les deux sont justes. Demandez laquelle on vous montre.

Pour un vrai service, prenez un outil fait pour cela, comme [AIPerf](https://github.com/ai-dynamo/aiperf). Le guide conseille GenAI-Perf, mais NVIDIA [ne le développe plus](https://github.com/triton-inference-server/perf_analyzer/tree/main/genai-perf) et renvoie vers AIPerf.

### À vous {#a-vous-mesurer}

::: {.exercices}

<details class="fiche-question">
<summary><span>Premier token à 1,2 seconde, puis un token toutes les 40 millisecondes. La réponse fait 250 tokens. Quel est le total ? Que ressent le lecteur ?</span></summary>

1,2 + 249 × 0,04 = 11,2 secondes. Mais le lecteur ne les attend pas : il commence à lire après 1,2 seconde, et le texte avance ensuite à 25 tokens par seconde, quatre fois plus vite qu'il ne lit. Pour lui, l'attente dure 1,2 seconde. Pour un programme qui a besoin de la réponse entière, elle dure 11,2 secondes.

</details>

<details class="fiche-question">
<summary><span>À l'heure de pointe, le jardin attend trois questions par seconde. Une réponse prend six secondes en tout. Combien de conversations faut-il pouvoir tenir à la fois ?</span></summary>

Loi de Little : 3 × 6 = 18 en moyenne. En moyenne seulement : les arrivées se groupent au hasard, et il en faut un peu plus pour ne pas faire attendre. C'est aussi 18 caches à loger dans la mémoire, le sujet de [l'onglet suivant](#loger).

</details>

<details class="fiche-question">
<summary><span>Un nouveau réglage double le débit. Le P99 du premier token passe d'une seconde à neuf. Faut-il le garder ?</span></summary>

Pour les visiteurs, non : un sur cent attendrait neuf secondes devant un écran vide. Pour résumer dix mille fiches pendant la nuit, oui, sans hésiter : personne n'attend. Un réglage n'est ni bon ni mauvais. Il est bon pour un objectif.

</details>

<details class="fiche-question">
<summary><span>Le guide donne un modèle de rapport, rempli de nombres inventés : 50 demandes par seconde, 16 à la fois, des réponses de 512 tokens, 98 tokens par seconde en tout, une réponse complète en 1,4 seconde au P99. Lesquels ne peuvent pas aller ensemble ?</span></summary>

Presque tous. 50 réponses de 512 tokens par seconde font 25 600 tokens par seconde, pas 98. À 98 tokens par seconde, une réponse seule prendrait déjà 5,2 secondes, pas 1,4. Enfin, la loi de Little : 16 conversations en cours, pour 50 demandes par seconde, cela fait 0,32 seconde par réponse en moyenne. Chacune devrait sortir 1 600 tokens par seconde. (Ne mettez pas 1,4 seconde dans la formule : c'est le P99, et la loi veut la moyenne.) Le guide prévient que ses nombres sont fictifs. Un vrai rapport ne prévient pas : refaites ces trois calculs avant de le croire.

</details>

:::

**Dans le guide :** [Key metrics for LLM inference](https://handbook.modular.com/llm-inference-basics/llm-inference-metrics/), puis [LLM performance benchmarks](https://handbook.modular.com/inference-optimization/llm-performance-benchmarks/).

[Combien de conversations tiennent en mémoire ?](#loger){.fiche-suite}

# Loger {#onglet-loger}

## Ce qui remplit la mémoire {#loger}

Une carte graphique calcule vite, mais sa mémoire est petite : 80 Go pour une [H100](https://www.nvidia.com/en-us/data-center/h100/), la carte que le guide prend en exemple. Deux choses la remplissent.

**Les poids.** Ce sont les nombres du modèle. On les charge une fois, pour tout le monde.

> **milliards de paramètres × bits ÷ 8 = gigaoctets**

Qwen3-8B compte 8,2 milliards de paramètres. Sur 16 bits, il pèse 16,4 Go. Sur 8 bits, la moitié.

**Le cache KV.** Lui grandit à chaque token, et pour chaque conversation. La formule a l'air longue. Elle ne fait que compter des nombres rangés.

> **2 × couches × têtes gardées × taille d'une tête × octets par nombre = octets par token**

Le 2, c'est pour les clés et les valeurs. Une *tête* est une des attentions qui travaillent côte à côte dans une couche. Pour Qwen3-8B : 2 × 36 × 8 × 128 × 2 = 147 456 octets, soit 144 Kio par token (1 Kio = 1 024 octets). Une conversation de 2 000 tokens prend 0,29 Go. C'est peu. Mais il en faut une par visiteur.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Où passent les 80&nbsp;Go d’une carte</strong> Qwen3-8B sur une H100. Chaque visiteur a une conversation de 2&#8239;000&nbsp;tokens.</figcaption>
<div class="skill-carte">
<div class="infe loger">
<dl class="trois-chiffres fenetre-chiffres">
<div><dt class="est-bleu">Les poids</dt><dd><span data-valeurs="0 16.4 16.4 16.4 16.4 8.2 8.2">8,2</span><small>&nbsp;Go</small></dd></div>
<div><dt class="est-corail">Un cache</dt><dd><span data-valeurs="0 0 0 0.29 0.29 0.29 0.15">0,15</span><small>&nbsp;Go</small></dd></div>
<div><dt>Visiteurs</dt><dd data-valeurs="0 0 0 1 188 216 432">432</dd></div>
</dl>
<div class="memoire" role="img" aria-label="Une barre de 80&nbsp;Go. Les poids en prennent 16, une marge 8, et les caches de 188&nbsp;conversations remplissent le reste.">
<i class="est-poids" data-valeurs="0 16.38 16.38 16.38 16.38 8.19 8.19"></i><i class="est-caches" data-valeurs="0 0 0 0.29 55.44 63.7 63.7"><b data-valeurs="1 1 1 1 188 216 432"></b></i><i class="est-marge" data-valeurs="0 0 8 8 8 8 8"></i>
</div>
<ol class="graduations" style="--n: 4" aria-hidden="true"><li>0</li><li>20</li><li>40</li><li>60</li><li>80&nbsp;Go</li></ol>
<ul class="skill-legende"><li class="est-consigne">les poids, une fois pour tous</li><li class="est-lu">un trait par conversation</li><li class="est-marge">la marge du moteur</li></ul>
</div>
<ol class="pas-textes">
<li><b>Une carte vide.</b> 80&nbsp;Go, et rien dedans.</li>
<li><b>Les poids.</b> 8,2&nbsp;milliards de nombres sur 16&nbsp;bits&nbsp;: 16,4&nbsp;Go. On les charge une fois, que l’on serve un visiteur ou mille.</li>
<li><b>Une marge.</b> Le moteur a besoin de place pour ses calculs en cours. Comptez un dixième de la carte.</li>
<li><b>Un visiteur.</b> Son cache pèse 0,29&nbsp;Go. Un trait à peine visible.</li>
<li><b>188&nbsp;visiteurs, et c’est plein.</b> Le suivant attendra dehors, même si la carte a encore du calcul à revendre.</li>
<li><b>Les poids sur 8&nbsp;bits.</b> Ils prennent deux fois moins de place. On gagne 28&nbsp;conversations&nbsp;: les caches, eux, n’ont pas changé.</li>
<li><b>Le cache sur 8&nbsp;bits aussi.</b> Cette fois, chaque visiteur prend deux fois moins de place. La carte en accueille 432.</li>
</ol>
</div>
<p class="skill-note">Calculs du programme <code>combien.py</code>, plus bas. La marge d’un dixième est un choix prudent, à régler selon le moteur.</p>
</figure>
```

La formule est-elle juste ? Nous avons demandé à llama.cpp de la place pour 4 096 tokens, avec Qwen3-4B, dont le cache est rangé comme celui de Qwen3-8B. Il en faut 4 096 × 144 Kio, soit 576 Mio (1 Mio = 1 024 Kio). C'est exactement ce qu'il annonce au démarrage.

### Réduire le cache {#reduire}

Chaque nombre du calcul a sa parade.

**Moins de têtes gardées.** Au début, chaque tête gardait ses propres clés et valeurs. Aujourd'hui, plusieurs têtes partagent les mêmes : c'est la GQA (*grouped-query attention*). Llama 3.1 70B a 64 têtes, mais n'en garde que 8.

**Un résumé à la place.** DeepSeek range pour chaque token un petit résumé, et recalcule clés et valeurs à partir de lui : c'est la MLA (*multi-head latent attention*).

**Moins de couches qui gardent tout.** Les modèles *hybrides* de 2026 remplacent la plupart des attentions par un mécanisme dont la mémoire ne grandit pas avec le texte. Dans Qwen3.5-4B, une couche sur quatre seulement garde un vrai cache.

**Moins de bits par nombre.** On peut ranger le cache sur 8 bits au lieu de 16. Le même cache passe alors de 576 à 306 Mio, un peu plus de la moitié : chaque bloc de 32 nombres garde aussi son échelle. Notre question au jardin a reçu la même réponse, une fois par mois en hiver. Une seule question ne prouve rien : refaites l'essai sur les vôtres.

**Moins de tokens gardés.** [StreamingLLM](https://arxiv.org/abs/2309.17453) ne garde que les plus récents et les tout premiers, [là où tant de têtes regardent](#attention). Mais ce qui est jeté est perdu, et c'est encore un sujet de recherche plus qu'un réglage.

::: {.tableau-empile .est-places}

| Modèle | Place d'un token | Pour 128 000 tokens | Ce qui l'explique |
| :------------------ | -----: | -----: | :-------------------------------- |
| Llama 3.1 70B | 320 Kio | 41,9 Go | 80 couches. 8 têtes gardées sur 64 (GQA) |
| Qwen3-8B | 144 Kio | 18,9 Go | 36 couches. 8 têtes gardées sur 32 (GQA) |
| Qwen3.5-4B | 32 Kio | 4,2 Go | 32 couches, dont 8 seulement gardent tout |
| DeepSeek-V3 | 69 Kio | 9,0 Go | 61 couches. Un résumé de 576 nombres (MLA) |

:::

Comparez la dernière ligne à la première : DeepSeek-V3 est presque dix fois plus gros que Llama 3.1 70B, et son cache est près de cinq fois plus petit. La taille d'un modèle ne dit rien de l'appétit de son cache. (Qwen3-8B, lui, est prévu pour 40 960 tokens. Le mener à 128 000 demande de l'étendre.)

> **Attention.** Réduire les bits des **poids** ne réduit pas le **cache**. Ce sont deux réglages séparés. Le guide le dit bien, puis écrit le contraire plus bas dans [la même page](https://handbook.modular.com/model-preparation/llm-quantization/).

Ce que l'on perd en qualité avec moins de bits, nous l'avons mesuré dans la notion [SLM](/notions/slm.md#quantifier-moins-de-paramètres-ou-moins-de-bits), sur onze fichiers.

### Le plafond de vitesse {#plafond}

Pour écrire un token, il faut parcourir tous les poids. D'où une borne que rien ne franchit, si l'on écrit un token à la fois.

> **tokens par seconde ≤ débit de la mémoire ÷ taille du modèle**

On peut donc prévoir la vitesse d'un modèle avant de le télécharger.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Le trajet, puis le calcul</strong> Pour écrire un token, chaque poids doit venir de la mémoire. Celle de notre ordinateur livre au mieux 52&nbsp;Go par seconde.</figcaption>
<div class="skill-carte">
<div class="infe">
<p class="pistes-titre"><span>Le temps d’un token, en millisecondes</span><span>Tokens par seconde</span></p>
<ol class="pistes">
<li data-pas="1-"><b>0,6&nbsp;milliard<small>8 bits, 0,6&nbsp;Go</small></b><span class="piste" aria-hidden="true"><i class="est-trajet" style="--l: 6.04"></i><i class="est-calcul" style="--l: 1.28"></i></span><span class="mesure"><b>68</b><small>plafond 83</small></span></li>
<li data-pas="2-"><b>1,7&nbsp;milliard<small>8 bits, 1,8&nbsp;Go</small></b><span class="piste" aria-hidden="true"><i class="est-trajet" style="--l: 17.45"></i><i class="est-calcul" style="--l: 4.85"></i></span><span class="mesure"><b>22</b><small>plafond 29</small></span></li>
<li data-pas="3-"><b>4&nbsp;milliards<small>8 bits, 4,3&nbsp;Go</small></b><span class="piste" aria-hidden="true"><i class="est-trajet" style="--l: 40.79"></i><i class="est-calcul" style="--l: 8.00"></i></span><span class="mesure"><b>10</b><small>plafond 12</small></span></li>
<li data-pas="4-"><b>4&nbsp;milliards<small>4 bits, 2,5&nbsp;Go</small></b><span class="piste" aria-hidden="true"><i class="est-trajet" style="--l: 23.77"></i><i class="est-calcul" style="--l: 38.68"></i></span><span class="mesure"><b>8,0</b><small>plafond 21</small></span></li>
<li data-pas="5-"><b>8&nbsp;milliards<small>4 bits, 5,0&nbsp;Go</small></b><span class="piste" aria-hidden="true"><i class="est-trajet" style="--l: 47.92"></i><i class="est-calcul" style="--l: 50.36"></i></span><span class="mesure"><b>5,1</b><small>plafond 10</small></span></li>
</ol>
<ol class="graduations est-pistes" style="--n: 4" aria-hidden="true"><li>0</li><li>50</li><li>100</li><li>150</li><li>200&nbsp;ms</li></ol>
<ul class="skill-legende"><li class="est-lu">le trajet : faire défiler tous les poids</li><li class="est-fixe">le reste : calculer, déballer</li></ul>
</div>
<ol class="pas-textes">
<li><b>Un très petit modèle.</b> 0,6&nbsp;Go à faire défiler&nbsp;: au moins 12&nbsp;millisecondes. Il lui en faut 15 en tout. Le trajet, c’est 82&nbsp;% de l’attente.</li>
<li><b>Trois fois plus gros, trois fois plus lent.</b> Voilà pourquoi la taille du fichier prédit la vitesse.</li>
<li><b>Quatre milliards de paramètres.</b> 4,3&nbsp;Go, 98&nbsp;millisecondes. La règle tient toujours.</li>
<li><b>Le même modèle, sur 4&nbsp;bits.</b> Le fichier est bien plus léger, et pourtant il est plus lent. Le trajet raccourcit, mais il faut déballer chaque nombre avant de s’en servir. Ici, c’est le calcul qui freine.</li>
<li><b>Le double de paramètres.</b> 5,0&nbsp;Go sur 4&nbsp;bits. Il est plus lent, et encore loin de son plafond.</li>
</ol>
</div>
<p class="skill-note">Qwen3, cinq fichiers, sur quatre cœurs, avec llama.cpp. Débit de la mémoire&nbsp;: 52&nbsp;Go par seconde, le meilleur de nos essais. Le plafond est ce débit divisé par la taille.</p>
</figure>
```

Comment savoir qui freine, la mémoire ou le calcul ? En comptant les octets. Sur un seul cœur, notre mémoire livre au mieux 13,4 Go par seconde. Avec le fichier sur 8 bits, le moteur en consomme 13,2 : il prend tout ce qui arrive. C'est la mémoire qui freine. Avec le fichier sur 4 bits, il n'en consomme que 6,6. La mémoire attend, c'est le calcul qui freine. Le constat est le même avec deux, trois ou quatre cœurs.

Sur une H100, la mémoire débite 3 350 Go par seconde. Un modèle de 70 milliards de paramètres sur 16 bits pèse 140 Go. Le plafond est de 24 tokens par seconde. C'est un calcul d'école : ce modèle ne tient pas sur une carte de 80 Go. Il en faut deux. Les poids sont alors coupés en deux moitiés lues en même temps, et le plafond double.

### Pourquoi une carte s'ennuie {#seuil-calcul}

Pendant que la mémoire livre, le calcul attend. Combien perd-on ? Une H100 peut faire 989 000 milliards d'opérations par seconde sur des nombres de 16 bits. Sa mémoire livre 3 350 milliards d'octets par seconde. Elle a donc le temps de faire **295 opérations par octet livré**.

Or chaque poids, 2 octets, ne demande que 2 opérations par token : une multiplication, une addition. Il faudrait donc traiter [environ 295 tokens à la fois](https://jax-ml.github.io/scaling-book/roofline/) pour occuper la carte. Une conversation seule n'en traite qu'un. Elle utilise 0,3 % du calcul qu'elle paie.

> **À retenir.** La mémoire décide de tout : combien de conversations tiennent, et à quelle vitesse chacune avance. Le calcul, lui, reste largement disponible. C'est cette place vide que l'onglet suivant va remplir.

### Compter avant de louer {#compter}

`combien.py` lit la configuration d'un modèle publié sur Hugging Face, et fait ces calculs pour vous. Il connaît la GQA, la MLA, les modèles hybrides et les mélanges d'experts.

```bash
python3 combien.py Qwen/Qwen3-8B
```

```text
Qwen/Qwen3-8B, 8.2 milliards de paramètres, sur une carte H100
  poids              16.4 Go en 16 bits
  cache              0.29 Go par conversation de 2000 tokens (144 Kio par token)
  conversations       188 à la fois, dans les 56 Go qui restent
  plafond             201 tokens/s pour une conversation seule, cache compris
                     8769 tokens/s en tout, carte pleine : 47 pour chacune
  prix               0.19 $ par million de tokens écrits, au mieux
```

<details class="skill-details">
<summary><span>Le programme `combien.py`, 69 lignes</span></summary>

```python
"""Combien de mémoire, combien de conversations, à quelle vitesse, à quel prix ?
   python3 combien.py Qwen/Qwen3-8B                                    un modèle publié sur Hugging Face
   python3 combien.py Qwen/Qwen3-8B --bits 8 --carte H200 --tokens 8000 --cout 5"""
import argparse, json, urllib.error, urllib.request

CARTES = {  # mémoire (Go), débit de la mémoire (Go/s), calcul en 16 bits, sans creux (milliards d'opérations/s)
    "H100": (80, 3350, 989e3), "H200": (141, 4800, 989e3), "B200": (180, 8000, 2250e3), "A100": (80, 2039, 312e3)}

def lire(adresse):
    demande = urllib.request.Request("https://huggingface.co/" + adresse, headers={"User-Agent": "Mozilla/5.0"})
    try:
        return json.load(urllib.request.urlopen(demande, timeout=30))
    except urllib.error.HTTPError as e:
        raise SystemExit(f"Hugging Face répond {e.code}. 401 : nom faux, ou licence à accepter avec un compte. 429 : réessayez dans un moment.")

def octets_par_token(config, bits=16):
    """La place d'un token dans le cache : une clé et une valeur, par tête gardée et par couche d'attention."""
    if config.get("kv_lora_rank"):                                        # MLA, chez DeepSeek : un résumé par couche
        return config["num_hidden_layers"] * (config["kv_lora_rank"] + config["qk_rope_head_dim"]) * bits / 8
    tetes = config["num_attention_heads"]
    gardees = config.get("num_key_value_heads") or tetes                  # GQA : moins de têtes gardées que de têtes
    taille = config.get("head_dim") or config["hidden_size"] // tetes
    couches = [c for c in config.get("layer_types") or ["full_attention"] * config["num_hidden_layers"] if "linear" not in c]
    return 2 * len(couches) * gardees * taille * bits / 8

def parametres_lus(config, parametres):
    """Ce qu'un token demande de lire : tout, sauf dans un mélange d'experts, où la plupart des experts dorment."""
    experts = config.get("num_experts") or config.get("n_routed_experts") or config.get("num_local_experts")
    if not experts:
        return parametres
    couches = config["num_hidden_layers"] - config.get("first_k_dense_replace", 0)
    couches += config.get("mtp_num_hidden_layers") or config.get("num_nextn_predict_layers") or 0
    un_expert = 3 * config["hidden_size"] * (config.get("moe_intermediate_size") or config["intermediate_size"])
    return parametres - couches * (experts - config["num_experts_per_tok"]) * un_expert

def compter(parametres, lus, par_token, memoire, debit, calcul, bits=16, tokens=2000, marge=0.10):
    poids, cache = parametres * bits / 8 / 1e9, par_token * tokens / 1e9  # en Go
    place = memoire * (1 - marge) - poids
    n = max(0, int(place // cache))                                       # combien de conversations tiennent
    def par_passage(lot):                                                 # le plus lent des deux : lire la mémoire, ou calculer
        poids_lus = poids * lus / parametres if lot == 1 else poids       # à plusieurs, presque tous les experts servent
        return max((poids_lus + lot * cache) / debit, 2 * lus * lot / 1e9 / calcul)
    return {"poids": poids, "cache": cache, "place": place, "n": n,
            "seule": 1 / par_passage(1), "ensemble": n / par_passage(n) if n else 0, "chacune": 1 / par_passage(n) if n else 0}

if __name__ == "__main__":
    a = argparse.ArgumentParser()
    a.add_argument("modele"); a.add_argument("--carte", default="H100", choices=CARTES)
    a.add_argument("--bits", type=int, default=16, help="précision des poids")
    a.add_argument("--bits-cache", type=int, default=16)
    a.add_argument("--tokens", type=int, default=2000, help="longueur d'une conversation, question et réponse")
    a.add_argument("--cout", type=float, default=5.97, help="prix de la carte, en dollars par heure (une H100 chez Amazon, en octobre 2026)")
    o = a.parse_args()
    config = lire(f"{o.modele}/raw/main/config.json")
    config = config.get("text_config", config)
    parametres = lire(f"api/models/{o.modele}")["safetensors"]["total"]
    lus, par_token = parametres_lus(config, parametres), octets_par_token(config, o.bits_cache)
    r = compter(parametres, lus, par_token, *CARTES[o.carte], o.bits, o.tokens)
    print(f"{o.modele}, {parametres / 1e9:.1f} milliards de paramètres, sur une carte {o.carte}")
    if lus < parametres:
        print(f"  mélange d'experts : au plus {lus / 1e9:.0f} milliards servent à chaque token")
    print(f"  poids          {r['poids']:8.1f} Go en {o.bits} bits")
    print(f"  cache          {r['cache']:8.2f} Go par conversation de {o.tokens} tokens ({par_token / 1024:.0f} Kio par token)")
    if not r["n"]:
        raise SystemExit(f"  Le modèle ne tient pas : il manque {r['cache'] - r['place']:.0f} Go. Moins de bits, ou plusieurs cartes.")
    print(f"  conversations  {r['n']:8d} à la fois, dans les {r['place']:.0f} Go qui restent")
    print(f"  plafond        {r['seule']:8.0f} tokens/s pour une conversation seule, cache compris")
    print(f"                 {r['ensemble']:8.0f} tokens/s en tout, carte pleine : {r['chacune']:.0f} pour chacune")
    print(f"  prix           {o.cout / (3600 * r['ensemble']) * 1e6:8.2f} $ par million de tokens écrits, au mieux")
```

</details>

Ces vitesses sont des plafonds. Un vrai moteur en atteint une partie, qu'il faut mesurer. Mais si le plafond est déjà trop bas pour vous, inutile de louer la carte. [Téléchargez-le](inference/combien.py), et comparez deux modèles que vous hésitez à prendre.

### À vous {#a-vous-loger}

::: {.exercices}

<details class="fiche-question">
<summary><span>Qwen3-32B compte 32,8 milliards de paramètres, 64 couches, 8 têtes gardées de taille 128. Vous le réduisez à 8 bits et le mettez sur une H100. Vos conversations font 4 000 tokens. Combien en tenez-vous à la fois ?</span></summary>

Les poids : 32,8 × 8 ÷ 8 = 32,8 Go. Un token : 2 × 64 × 8 × 128 × 2 = 262 144 octets, soit 256 Kio. Une conversation : 4 000 fois plus, 1,05 Go. Il reste 80 − 8 de marge − 32,8 = 39,2 Go. On y range **37 conversations**. Vérifiez :

```bash
python3 combien.py Qwen/Qwen3-32B --bits 8 --tokens 4000
```

</details>

<details class="fiche-question">
<summary><span>Votre ordinateur a une mémoire qui débite 100 Go par seconde. Vous hésitez entre un fichier de 5 Go et un de 20 Go. Quelle vitesse espérer ?</span></summary>

Au mieux 20 tokens par seconde avec le premier, 5 avec le second. En pratique, moins, et parfois moitié moins. Cinq tokens par seconde, c'est juste sous la vitesse de lecture d'un adulte : supportable pour une réponse courte, pénible pour un agent.

</details>

<details class="fiche-question">
<summary><span>Qwen3.5-35B-A3B pèse environ 20 Go sur 4 bits, et pourtant il écrit vite sur un ordinateur portable. Comment est-ce possible ?</span></summary>

Son nom le dit : 35 milliards de paramètres en tout, mais 3 milliards *actifs* par token. C'est un mélange d'experts : pour chaque token, un aiguillage choisit quelques petits morceaux du modèle et laisse les autres. Il faut **loger** 20 Go, mais n'en **lire** que 1,7 par token. À 100 Go par seconde, le plafond passe de 5 à près de 60 tokens par seconde. `combien.py` en tient compte : essayez-le sur ce modèle. (Il annonce au plus 4 milliards : il compte aussi la table des tokens et la partie qui lit les images.) Le guide lit ces deux nombres comme des nombres d'experts. C'est une erreur : [la fiche du modèle](https://huggingface.co/Qwen/Qwen3.5-35B-A3B) parle bien de paramètres.

</details>

:::

**Dans le guide :** [Calculating GPU memory](https://handbook.modular.com/getting-started/calculating-gpu-memory-for-llms/), [KV cache compression](https://handbook.modular.com/inference-optimization/kv-cache-compression/), puis [LLM quantization](https://handbook.modular.com/model-preparation/llm-quantization/).

[Comment remplir une carte qui s'ennuie ?](#partager){.fiche-suite}

# Partager {#onglet-partager}

## Un trajet, plusieurs passagers {#partager}

Pour écrire un token, il faut faire défiler tous les poids du modèle. C'est surtout le trajet qui coûte, pas le passager. Autant en emmener plusieurs : au même passage, le modèle écrit un token pour chacune des conversations en cours. C'est un **lot** (*batch*).

Voici ce que cela donne avec Qwen3-4B réduit à 4 bits, sur nos quatre cœurs.

| Conversations à la fois | Tokens par seconde, en tout | Pour chacune |
| ----------------: | ----------------: | ----------------: |
| 1 | 7,3 | 7,3 |
| 2 | 10 | 5,0 |
| 4 | 20 | 5,0 |
| 8 | 33 | 4,2 |
| 16 | 46 | 2,9 |
| 32 | 68 | 2,1 |

Un passage pour une seule conversation dure 137 millisecondes. Un passage pour trente-deux en dure 473. C'est trois fois et demie plus long, mais il en sort trente-deux tokens au lieu d'un. Le débit total est multiplié par neuf.

Regardez aussi la dernière colonne. Le partage n'est pas gratuit : à trente-deux, chacun voit son texte avancer trois fois moins vite. Avec notre objectif, cinq tokens par seconde pour chacun, cet ordinateur s'arrête à quatre conversations. Une carte graphique ferait bien mieux. La forme du tableau serait la même.

### Qui attend qui ? {#lot-continu}

Reste à composer le lot. Trois façons de faire, de la plus simple à la meilleure.

- **Le lot statique** est un autocar. Il part quand il est plein, et personne ne descend avant le terminus. Une réponse de deux tokens attend celle de neuf.
- **Le lot dynamique** est un autobus. Il part quand il est plein, ou quand l'heure a sonné. On attend moins le départ, mais toujours autant l'arrivée.
- **Le lot continu** (*continuous batching*) est un télésiège. À chaque passage, celui qui a fini descend, et le suivant prend sa place.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>L’autocar et le télésiège</strong> Huit demandes, A à H, et quatre places. Une colonne par passage. Chaque lettre est un token écrit.</figcaption>
<div class="skill-carte">
<div class="infe lots" role="img" aria-label="Huit demandes sur quatre places. En lot statique, il faut seize passages et 55&nbsp;% des places travaillent. En lot continu, dix passages et 88&nbsp;%.">
<div class="lots-camp">
<p class="lots-nom">Lot statique<span>personne ne sort avant la fin</span></p>
<p class="lots-taux"><b><span data-valeurs="100 92 75 53 58 55">55</span>&nbsp;%</b> <span>des places au travail</span></p>
<ol class="lots-places" aria-hidden="true">
<li><i class="est-premier" data-pas="1-">A</i><i class="est-premier" data-pas="1-">A</i><i class="est-premier" data-pas="2-">A</i><i class="est-perdu" data-pas="3-"></i><i class="est-perdu" data-pas="3-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-second" data-pas="5-">E</i><i class="est-second" data-pas="6-">E</i><i class="est-second" data-pas="6-">E</i><i class="est-second" data-pas="6-">E</i><i class="est-perdu" data-pas="6-"></i><i class="est-perdu" data-pas="6-"></i><i class="est-perdu" data-pas="6-"></i></li>
<li><i class="est-premier" data-pas="1-">B</i><i class="est-premier" data-pas="1-">B</i><i class="est-premier" data-pas="2-">B</i><i class="est-premier" data-pas="3-">B</i><i class="est-premier" data-pas="3-">B</i><i class="est-premier" data-pas="4-">B</i><i class="est-premier" data-pas="4-">B</i><i class="est-premier" data-pas="4-">B</i><i class="est-premier" data-pas="4-">B</i><i class="est-second" data-pas="5-">F</i><i class="est-second" data-pas="6-">F</i><i class="est-second" data-pas="6-">F</i><i class="est-second" data-pas="6-">F</i><i class="est-second" data-pas="6-">F</i><i class="est-second" data-pas="6-">F</i><i class="est-second" data-pas="6-">F</i></li>
<li><i class="est-premier" data-pas="1-">C</i><i class="est-premier" data-pas="1-">C</i><i class="est-perdu" data-pas="2-"></i><i class="est-perdu" data-pas="3-"></i><i class="est-perdu" data-pas="3-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-second" data-pas="5-">G</i><i class="est-second" data-pas="6-">G</i><i class="est-perdu" data-pas="6-"></i><i class="est-perdu" data-pas="6-"></i><i class="est-perdu" data-pas="6-"></i><i class="est-perdu" data-pas="6-"></i><i class="est-perdu" data-pas="6-"></i></li>
<li><i class="est-premier" data-pas="1-">D</i><i class="est-premier" data-pas="1-">D</i><i class="est-premier" data-pas="2-">D</i><i class="est-premier" data-pas="3-">D</i><i class="est-premier" data-pas="3-">D</i><i class="est-perdu" data-pas="4-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-perdu" data-pas="4-"></i><i class="est-second" data-pas="5-">H</i><i class="est-second" data-pas="6-">H</i><i class="est-second" data-pas="6-">H</i><i class="est-perdu" data-pas="6-"></i><i class="est-perdu" data-pas="6-"></i><i class="est-perdu" data-pas="6-"></i><i class="est-perdu" data-pas="6-"></i></li>
</ol>
</div>
<div class="lots-camp">
<p class="lots-nom">Lot continu<span>une place libre, un suivant</span></p>
<p class="lots-taux"><b><span data-valeurs="100 100 100 94 88 88">88</span>&nbsp;%</b> <span>des places au travail</span></p>
<ol class="lots-places" aria-hidden="true">
<li><i class="est-premier" data-pas="1-">A</i><i class="est-premier" data-pas="1-">A</i><i class="est-premier" data-pas="2-">A</i><i class="est-second" data-pas="3-">F</i><i class="est-second" data-pas="3-">F</i><i class="est-second" data-pas="4-">F</i><i class="est-second" data-pas="4-">F</i><i class="est-second" data-pas="4-">F</i><i class="est-second" data-pas="4-">F</i><i class="est-second" data-pas="5-">F</i></li>
<li><i class="est-premier" data-pas="1-">B</i><i class="est-premier" data-pas="1-">B</i><i class="est-premier" data-pas="2-">B</i><i class="est-premier" data-pas="3-">B</i><i class="est-premier" data-pas="3-">B</i><i class="est-premier" data-pas="4-">B</i><i class="est-premier" data-pas="4-">B</i><i class="est-premier" data-pas="4-">B</i><i class="est-premier" data-pas="4-">B</i><i class="est-vide" data-pas="5-"></i></li>
<li><i class="est-premier" data-pas="1-">C</i><i class="est-premier" data-pas="1-">C</i><i class="est-second" data-pas="2-">E</i><i class="est-second" data-pas="3-">E</i><i class="est-second" data-pas="3-">E</i><i class="est-second" data-pas="4-">E</i><i class="est-second" data-pas="4-">H</i><i class="est-second" data-pas="4-">H</i><i class="est-second" data-pas="4-">H</i><i class="est-vide" data-pas="5-"></i></li>
<li><i class="est-premier" data-pas="1-">D</i><i class="est-premier" data-pas="1-">D</i><i class="est-premier" data-pas="2-">D</i><i class="est-premier" data-pas="3-">D</i><i class="est-premier" data-pas="3-">D</i><i class="est-second" data-pas="4-">G</i><i class="est-second" data-pas="4-">G</i><i class="est-vide" data-pas="4-"></i><i class="est-vide" data-pas="4-"></i><i class="est-vide" data-pas="5-"></i></li>
</ol>
</div>
<ol class="lots-axe" aria-hidden="true"><li>1</li><li>2</li><li>3</li><li>4</li><li>5</li><li>6</li><li>7</li><li>8</li><li>9</li><li>10</li><li>11</li><li>12</li><li>13</li><li>14</li><li>15</li><li>16</li></ol>
<ul class="skill-legende"><li class="est-consigne">les quatre premières demandes</li><li class="est-lu">les quatre suivantes</li><li class="est-perdu">place occupée pour rien</li></ul>
</div>
<ol class="pas-textes">
<li><b>Le départ est le même.</b> A, B, C et D s’installent. À chaque passage, chacun reçoit un token.</li>
<li><b>C a fini.</b> En haut, sa place reste vide&nbsp;: on attend les autres. En bas, E s’assoit aussitôt.</li>
<li><b>A finit à son tour.</b> En haut, deux places sur quatre ne servent plus. En bas, F est déjà là.</li>
<li><b>En haut, B travaille seul.</b> La machine fait défiler tous ses poids pour écrire un seul token à la fois. En bas, G et H sont entrés.</li>
<li><b>En bas, tout est fini.</b> Dix passages. En haut, les quatre suivants commencent seulement.</li>
<li><b>Seize passages contre dix.</b> Même machine, même modèle, mêmes réponses. On a seulement cessé d’attendre.</li>
</ol>
</div>
<p class="skill-note">Planning calculé par <code>lots.py</code>, plus bas.</p>
</figure>
```

L'idée a été publiée en 2022, avec [Orca](https://www.usenix.org/conference/osdi22/presentation/yu). Tous les grands moteurs l'appliquent, sans que vous ayez rien à activer. (Ollama fait exception : [d'origine, il sert le plus souvent une demande à la fois](#moteurs).) Mais vous devez savoir qu'elle est là, pour comprendre ce qui suit.

### Une longue question arrive {#tranches}

Le lot continu a un défaut. Quelqu'un envoie un long document. Il faut le lire, et la lecture est un gros calcul. Pendant ce temps, que deviennent ceux qui recevaient leur réponse ? Nous l'avons mesuré.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>La longue question de B gèle la réponse de A</strong> A écoute une histoire. Au bout de quatre secondes, B envoie 2&#8239;841&nbsp;tokens d’un coup. Le même serveur s’occupe des deux.</figcaption>
<div class="skill-carte">
<div class="infe">
<p class="pistes-titre est-double"><span>Ce que reçoit A, un trait par token</span><span>Plus longue pause de A</span><span>Premier mot de B</span></p>
<ol class="pistes est-double">
<li class="est-prelude" data-pas="1"><b>Tout va bien</b><span class="tranche" aria-hidden="true"><svg viewBox="0 0 100 1" preserveAspectRatio="none"><path d="M0.53 0V1M0.6 0V1M0.68 0V1M0.75 0V1M0.82 0V1M0.9 0V1M0.98 0V1M1.05 0V1M1.13 0V1M1.21 0V1M1.28 0V1M1.36 0V1M1.43 0V1M1.51 0V1M1.58 0V1M1.66 0V1M1.74 0V1M1.81 0V1M1.89 0V1M1.97 0V1M2.04 0V1M2.11 0V1M2.19 0V1M2.26 0V1M2.34 0V1M2.42 0V1M2.49 0V1M2.57 0V1M2.65 0V1M2.73 0V1M2.8 0V1M2.88 0V1"/></svg></span><span class="mesure"><b>0,1&nbsp;s</b></span><span class="mesure"></span></li>
<li data-pas="2-"><b>D’un bloc<small>2&#8239;048 tokens au plus</small></b>
<span class="tranche" aria-hidden="true"><svg viewBox="0 0 100 1" preserveAspectRatio="none"><path d="M0.53 0V1M0.6 0V1M0.68 0V1M0.75 0V1M0.82 0V1M0.9 0V1M0.98 0V1M1.05 0V1M1.13 0V1M1.21 0V1M1.28 0V1M1.36 0V1M1.43 0V1M1.51 0V1M1.58 0V1M1.66 0V1M1.74 0V1M1.81 0V1M1.89 0V1M1.97 0V1M2.04 0V1M2.11 0V1M2.19 0V1M2.26 0V1M2.34 0V1M2.42 0V1M2.49 0V1M2.57 0V1M2.65 0V1M2.73 0V1M2.8 0V1M2.88 0V1M23.04 0V1M33.87 0V1M34.05 0V1M34.23 0V1M34.41 0V1M34.6 0V1M34.8 0V1M34.98 0V1M35.16 0V1M35.35 0V1M35.57 0V1M35.75 0V1M35.94 0V1M36.02 0V1M36.09 0V1M36.17 0V1M36.25 0V1M36.37 0V1M36.44 0V1M36.52 0V1M36.6 0V1M36.67 0V1M36.75 0V1M36.82 0V1M36.9 0V1M36.98 0V1M37.06 0V1M37.14 0V1M37.21 0V1M37.29 0V1M37.37 0V1M37.44 0V1M37.52 0V1M37.59 0V1M37.67 0V1M37.75 0V1M37.82 0V1M37.9 0V1M37.98 0V1M38.06 0V1M38.13 0V1M38.21 0V1M38.29 0V1M38.36 0V1M38.44 0V1M38.52 0V1M38.6 0V1M38.68 0V1M38.76 0V1M38.83 0V1M38.91 0V1M38.99 0V1M39.07 0V1M39.14 0V1M39.22 0V1M39.3 0V1M39.38 0V1M39.46 0V1M39.53 0V1M39.61 0V1M39.69 0V1M39.76 0V1M39.84 0V1M39.92 0V1M40.0 0V1M40.07 0V1M40.15 0V1M40.23 0V1M40.31 0V1M40.39 0V1M40.47 0V1M40.54 0V1M40.62 0V1M40.7 0V1M40.78 0V1M40.86 0V1M40.94 0V1M41.02 0V1"/></svg><i class="est-lire" style="--d: 2.86; --l: 31.01"></i></span>
<span class="mesure"><b>28&nbsp;s</b></span><span class="mesure"><b>43&nbsp;s</b></span></li>
<li data-pas="3-"><b>Tranches de 512<small>tokens</small></b>
<span class="tranche" aria-hidden="true"><svg viewBox="0 0 100 1" preserveAspectRatio="none"><path d="M0.46 0V1M0.54 0V1M0.64 0V1M0.72 0V1M0.81 0V1M0.9 0V1M0.99 0V1M1.07 0V1M1.17 0V1M1.26 0V1M1.35 0V1M1.45 0V1M1.54 0V1M1.63 0V1M1.74 0V1M1.85 0V1M1.94 0V1M2.05 0V1M2.14 0V1M2.24 0V1M2.33 0V1M2.42 0V1M2.5 0V1M2.59 0V1M2.68 0V1M2.76 0V1M2.85 0V1M2.94 0V1M7.38 0V1M11.97 0V1M17.45 0V1M23.49 0V1M30.08 0V1M34.34 0V1M34.53 0V1M34.71 0V1M34.89 0V1M35.07 0V1M35.25 0V1M35.43 0V1M35.63 0V1M35.92 0V1M36.13 0V1M36.32 0V1M36.51 0V1M36.62 0V1M36.74 0V1M36.82 0V1M36.9 0V1M36.97 0V1M37.05 0V1M37.13 0V1M37.21 0V1M37.28 0V1M37.36 0V1M37.44 0V1M37.51 0V1M37.59 0V1M37.66 0V1M37.74 0V1M37.82 0V1M37.9 0V1M37.97 0V1M38.05 0V1M38.13 0V1M38.22 0V1M38.29 0V1M38.38 0V1M38.78 0V1M39.79 0V1M40.45 0V1M40.53 0V1M40.61 0V1M40.69 0V1M40.77 0V1M40.85 0V1M40.93 0V1M41.01 0V1M41.09 0V1M41.17 0V1M41.26 0V1M41.34 0V1M41.45 0V1M41.55 0V1M41.64 0V1M41.72 0V1M41.88 0V1M42.11 0V1M42.61 0V1M43.11 0V1M43.19 0V1M43.27 0V1M43.35 0V1M43.43 0V1M43.54 0V1M43.64 0V1M43.74 0V1M43.84 0V1M43.94 0V1M44.02 0V1M44.1 0V1M44.18 0V1M44.26 0V1M44.34 0V1M44.41 0V1M44.49 0V1M44.58 0V1M44.65 0V1M44.73 0V1M44.81 0V1"/></svg><i class="est-lire" style="--d: 2.86; --l: 31.48"></i></span>
<span class="mesure"><b>9,2&nbsp;s</b></span><span class="mesure"><b>44&nbsp;s</b></span></li>
<li data-pas="4-"><b>Tranches de 128<small>tokens</small></b>
<span class="tranche" aria-hidden="true"><svg viewBox="0 0 100 1" preserveAspectRatio="none"><path d="M0.45 0V1M0.53 0V1M0.61 0V1M0.69 0V1M0.76 0V1M0.83 0V1M0.91 0V1M0.99 0V1M1.06 0V1M1.14 0V1M1.22 0V1M1.29 0V1M1.37 0V1M1.44 0V1M1.52 0V1M1.59 0V1M1.67 0V1M1.75 0V1M1.82 0V1M1.9 0V1M1.97 0V1M2.05 0V1M2.12 0V1M2.2 0V1M2.27 0V1M2.35 0V1M2.43 0V1M2.5 0V1M2.58 0V1M2.65 0V1M2.73 0V1M2.8 0V1M2.88 0V1M3.88 0V1M4.91 0V1M6.05 0V1M7.17 0V1M8.34 0V1M9.59 0V1M10.87 0V1M12.17 0V1M13.5 0V1M14.9 0V1M16.35 0V1M17.91 0V1M19.58 0V1M21.2 0V1M22.84 0V1M24.63 0V1M26.46 0V1M28.31 0V1M30.22 0V1M32.09 0V1M34.02 0V1M36.03 0V1M38.63 0V1M38.81 0V1M38.99 0V1M39.17 0V1M39.36 0V1M39.53 0V1M39.72 0V1M39.9 0V1M40.08 0V1M40.26 0V1M40.44 0V1M40.62 0V1M40.7 0V1M40.78 0V1M40.86 0V1M40.93 0V1M41.01 0V1M41.08 0V1M41.16 0V1M41.23 0V1M41.31 0V1M41.39 0V1M41.47 0V1M41.55 0V1M41.62 0V1M41.7 0V1M41.77 0V1M41.85 0V1M41.93 0V1M42.0 0V1M42.11 0V1M42.2 0V1M42.3 0V1M42.38 0V1M42.45 0V1M42.53 0V1M42.61 0V1M42.69 0V1M42.77 0V1M42.85 0V1M42.93 0V1M43.01 0V1M43.08 0V1M43.16 0V1M43.24 0V1M43.32 0V1M43.4 0V1M43.48 0V1M43.56 0V1M43.65 0V1M43.74 0V1M43.84 0V1M43.93 0V1M44.0 0V1M44.08 0V1"/></svg><i class="est-lire" style="--d: 2.86; --l: 35.76"></i></span>
<span class="mesure"><b>3,6&nbsp;s</b></span><span class="mesure"><b>50&nbsp;s</b></span></li>
<li data-pas="5-"><b>Tranches de 32<small>tokens</small></b>
<span class="tranche" aria-hidden="true"><svg viewBox="0 0 100 1" preserveAspectRatio="none"><path d="M0.38 0V1M0.46 0V1M0.54 0V1M0.61 0V1M0.69 0V1M0.76 0V1M0.84 0V1M0.92 0V1M1.0 0V1M1.09 0V1M1.19 0V1M1.28 0V1M1.37 0V1M1.46 0V1M1.55 0V1M1.65 0V1M1.74 0V1M1.83 0V1M1.93 0V1M2.02 0V1M2.11 0V1M2.21 0V1M2.3 0V1M2.4 0V1M2.5 0V1M2.59 0V1M2.69 0V1M2.8 0V1M2.9 0V1M3.38 0V1M3.9 0V1M4.37 0V1M4.84 0V1M5.31 0V1M5.79 0V1M6.2 0V1M6.61 0V1M7.04 0V1M7.44 0V1M7.84 0V1M8.36 0V1M8.84 0V1M9.29 0V1M9.73 0V1M10.29 0V1M10.82 0V1M11.32 0V1M11.9 0V1M12.54 0V1M13.28 0V1M14.11 0V1M14.8 0V1M15.47 0V1M16.17 0V1M16.85 0V1M17.54 0V1M18.22 0V1M18.92 0V1M19.69 0V1M20.45 0V1M21.21 0V1M21.98 0V1M22.79 0V1M23.62 0V1M24.5 0V1M25.37 0V1M26.25 0V1M27.37 0V1M28.48 0V1M29.43 0V1M30.39 0V1M31.33 0V1M32.28 0V1M33.27 0V1M34.27 0V1M35.26 0V1M36.28 0V1M37.31 0V1M38.34 0V1M39.42 0V1M40.67 0V1M41.87 0V1M43.16 0V1M44.66 0V1M46.04 0V1M47.37 0V1M48.73 0V1M50.04 0V1M51.42 0V1M52.82 0V1M54.11 0V1M55.42 0V1M56.71 0V1M58.12 0V1M59.65 0V1M60.97 0V1M62.4 0V1M63.77 0V1M65.15 0V1M66.53 0V1M67.97 0V1M69.43 0V1M70.92 0V1M72.58 0V1M74.08 0V1M75.61 0V1M77.07 0V1M78.54 0V1M80.05 0V1M81.61 0V1"/></svg><i class="est-lire" style="--d: 2.86; --l: 94.62"></i></span>
<span class="mesure"><b>2,3&nbsp;s</b></span><span class="mesure"><b>132&nbsp;s</b></span></li>
</ol>
<ol class="graduations est-pistes est-double" style="--n: 7" aria-hidden="true"><li>0</li><li>20</li><li>40</li><li>60</li><li>80</li><li>100</li><li>120</li><li>140&nbsp;s</li></ol>
<ul class="skill-legende"><li class="est-consigne">un token pour A</li><li class="est-lu">la lecture de la question de B</li></ul>
</div>
<ol class="pas-textes">
<li><b>A est seul.</b> Un token toutes les 0,1&nbsp;seconde. Le texte coule.</li>
<li><b>B arrive, et tout s’arrête.</b> Le serveur lit sa question par paquets de 2&#8239;048&nbsp;tokens. A ne reçoit plus rien pendant 28&nbsp;secondes, puis encore 15.</li>
<li><b>On coupe la lecture en tranches de 512.</b> À chaque tranche, A reçoit un token. B n’attend qu’une seconde de plus. Mais A patiente encore jusqu’à 9&nbsp;secondes.</li>
<li><b>Tranches de 128.</b> A avance au ralenti, mais il avance&nbsp;: sa plus longue pause est divisée par huit. B attend 7&nbsp;secondes de plus. C’est ici le meilleur compromis.</li>
<li><b>Tranches de 32.</b> La plus longue pause descend encore un peu. Mais A finit presque deux fois plus tard, et B attend trois fois plus. Chaque passage parcourt tous les poids pour une poignée de tokens.</li>
</ol>
</div>
<p class="skill-note">Qwen3-4B réduit à 4&nbsp;bits, sur quatre cœurs, avec llama.cpp. Sur une carte graphique, tout irait bien plus vite, mais le choix à faire est le même.</p>
</figure>
```

Avec des tranches de 128 tokens, la plus longue pause de A passe de 28 secondes à 3,6. A avance au ralenti, mais il avance : 24 tokens pendant la lecture, au lieu de 3. Personne ne gagne de temps : B attend 7 secondes de plus, et A finit 4 secondes plus tard. On gagne de la régularité.

> **Définition.** La **lecture par tranches** (*chunked prefill*) coupe une longue question en morceaux. À chaque passage, le moteur lit un morceau et, dans ce même passage, écrit un token pour chacune des autres conversations. Sur le papier, le résultat est le même : seul l'ordre du travail change. (En pratique, [les arrondis](#deux-reponses) s'en mêlent.)

L'idée vient de [SARATHI](https://arxiv.org/abs/2308.16369), en 2023. [vLLM](https://docs.vllm.ai/en/latest/configuration/optimization/) l'active d'office. Le guide écrit à deux endroits qu'une carte ne peut faire qu'une phase à la fois, lire ou écrire. Avec les tranches, ce n'est plus vrai.

### Des pages, pas des réservations {#pages}

Où ranger tous ces caches ? À l'arrivée d'une question, personne ne sait quelle longueur fera la réponse. Les premiers moteurs réservaient donc le maximum pour chacun.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Ne plus réserver toute la rangée</strong> La mémoire du cache, découpée en 64&nbsp;pages. Une conversation peut en occuper 16 au plus.</figcaption>
<div class="skill-carte">
<div class="infe pages">
<div class="pages-camp est-reserve">
<p class="lots-nom">Réserver<span>le maximum, pour chacun</span></p>
<p class="lots-taux"><b data-valeurs="4 4 4 4 4">4</b> <span>conversations, <span data-valeurs="0 20 20 20 20">20</span> pages utiles</span></p>
<ol class="pages-cases" aria-hidden="true"><li class="est-bord" data-actif="1-" data-su="2-">A</li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="est-bord" data-actif="1-" data-su="2-">B</li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="est-bord" data-actif="1-" data-su="2-">C</li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="est-bord" data-actif="1-" data-su="2-">D</li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-" data-su="2-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li><li class="" data-actif="1-"></li></ol>
</div>
<div class="pages-camp est-libre">
<p class="lots-nom">Donner des pages<span>à mesure que le texte avance</span></p>
<p class="lots-taux"><b data-valeurs="0 0 4 12 12">12</b> <span>conversations, <span data-valeurs="0 0 20 62 61">61</span> pages utiles</span></p>
<ol class="pages-cases" aria-hidden="true"><li data-su="3-"><b data-pas="3-">A</b></li><li data-su="3-"><b data-pas="3-">B</b></li><li data-su="3-4" data-lu="5"><b data-pas="3-4">C</b><b data-pas="5">M</b></li><li data-su="3-"><b data-pas="3-">D</b></li><li data-su="3-"><b data-pas="3-">A</b></li><li data-su="3-"><b data-pas="3-">B</b></li><li data-su="3-4" data-lu="5"><b data-pas="3-4">C</b><b data-pas="5">M</b></li><li data-su="3-"><b data-pas="3-">D</b></li><li data-su="3-"><b data-pas="3-">A</b></li><li data-su="3-"><b data-pas="3-">B</b></li><li data-su="3-4" data-lu="5"><b data-pas="3-4">C</b><b data-pas="5">M</b></li><li data-su="3-"><b data-pas="3-">D</b></li><li data-su="3-"><b data-pas="3-">A</b></li><li data-su="3-4" data-lu="5"><b data-pas="3-4">C</b><b data-pas="5">M</b></li><li data-su="3-"><b data-pas="3-">D</b></li><li data-su="3-"><b data-pas="3-">A</b></li><li data-su="3-4" data-lu="5"><b data-pas="3-4">C</b><b data-pas="5">M</b></li><li data-su="3-4" data-lu="5"><b data-pas="3-4">C</b><b data-pas="5">M</b></li><li data-su="3-4" data-lu="5"><b data-pas="3-4">C</b><b data-pas="5">M</b></li><li data-su="3-4"><b data-pas="3-4">C</b></li><li data-su="4-"><b data-pas="4-">E</b></li><li data-su="4-"><b data-pas="4-">F</b></li><li data-su="4-"><b data-pas="4-">G</b></li><li data-su="4-"><b data-pas="4-">H</b></li><li data-su="4-"><b data-pas="4-">I</b></li><li data-su="4-"><b data-pas="4-">J</b></li><li data-su="4-"><b data-pas="4-">K</b></li><li data-su="4-"><b data-pas="4-">L</b></li><li data-su="4-"><b data-pas="4-">E</b></li><li data-su="4-"><b data-pas="4-">F</b></li><li data-su="4-"><b data-pas="4-">G</b></li><li data-su="4-"><b data-pas="4-">H</b></li><li data-su="4-"><b data-pas="4-">I</b></li><li data-su="4-"><b data-pas="4-">J</b></li><li data-su="4-"><b data-pas="4-">K</b></li><li data-su="4-"><b data-pas="4-">L</b></li><li data-su="4-"><b data-pas="4-">E</b></li><li data-su="4-"><b data-pas="4-">G</b></li><li data-su="4-"><b data-pas="4-">H</b></li><li data-su="4-"><b data-pas="4-">I</b></li><li data-su="4-"><b data-pas="4-">J</b></li><li data-su="4-"><b data-pas="4-">K</b></li><li data-su="4-"><b data-pas="4-">L</b></li><li data-su="4-"><b data-pas="4-">E</b></li><li data-su="4-"><b data-pas="4-">G</b></li><li data-su="4-"><b data-pas="4-">H</b></li><li data-su="4-"><b data-pas="4-">I</b></li><li data-su="4-"><b data-pas="4-">J</b></li><li data-su="4-"><b data-pas="4-">L</b></li><li data-su="4-"><b data-pas="4-">E</b></li><li data-su="4-"><b data-pas="4-">G</b></li><li data-su="4-"><b data-pas="4-">H</b></li><li data-su="4-"><b data-pas="4-">J</b></li><li data-su="4-"><b data-pas="4-">L</b></li><li data-su="4-"><b data-pas="4-">E</b></li><li data-su="4-"><b data-pas="4-">G</b></li><li data-su="4-"><b data-pas="4-">J</b></li><li data-su="4-"><b data-pas="4-">L</b></li><li data-su="4-"><b data-pas="4-">G</b></li><li data-su="4-"><b data-pas="4-">L</b></li><li data-su="4-"><b data-pas="4-">L</b></li><li data-su="4-"><b data-pas="4-">L</b></li><li></li><li></li></ol>
</div>
<ul class="skill-legende"><li class="est-consigne">page utilisée</li><li class="est-lu">page reprise à un autre</li><li class="est-perdu">réservée, vide</li></ul>
</div>
<ol class="pas-textes">
<li><b>On réserve.</b> Personne ne sait combien écrira le modèle. On garde donc 16&nbsp;pages par conversation, au cas où. À quatre, la mémoire est pleine.</li>
<li><b>Presque tout est vide.</b> Vingt pages servent, sur 64. C’est 31&nbsp;%, l’ordre de grandeur mesuré sur les moteurs d’avant 2023.</li>
<li><b>On donne des pages, une par une.</b> Les quatre mêmes conversations n’en prennent que vingt. Le reste est libre.</li>
<li><b>Huit autres entrent.</b> Douze conversations au lieu de quatre, et 62&nbsp;pages utiles sur 64.</li>
<li><b>C s’en va, M arrive.</b> M reprend les pages de C, là où elles se trouvent. Elles ne se touchent pas, et ce n’est pas grave&nbsp;: une table dit où est chacune.</li>
</ol>
</div>
<p class="skill-note">Exemple construit pour la figure. Les mesures sont dans l’article cité plus bas.</p>
</figure>
```

L'article qui a changé cela s'appelle [PagedAttention](https://arxiv.org/abs/2309.06180). Il est à l'origine de vLLM. Il a mesuré que dans les systèmes d'avant, 20 à 38 % seulement de la mémoire réservée contenait quelque chose. Avec des pages, 96 %. Et deux à quatre fois plus de demandes servies, à attente égale.

L'idée n'est pas neuve. Les ordinateurs rangent ainsi leurs programmes depuis les années 1960.

Et quand il n'y a plus de page libre ? Le moteur met en pause la conversation la plus récente, rend ses pages, et la relira plus tard. C'est la **préemption**. Elle ne fait perdre que du temps, mais elle en fait perdre beaucoup. Un service qui préempte souvent est un service trop petit.

### Un simulateur dans la main {#simulateur}

`lots.py` ne contient ni modèle ni carte. Il simule seulement le temps qui passe. Sa première partie rejoue la figure des lots. La seconde envoie une foule, et mesure ce que chacun attend.

```bash
python3 lots.py
python3 lots.py 1.2 300
```

```text
statique : 16 passages, 55 % des places au travail
  place 1 A A A - - - - - - E E E E - - -
  place 2 B B B B B B B B B F F F F F F F
  place 3 C C - - - - - - - G G - - - - -
  place 4 D D D D D - - - - H H H - - - -

continu : 10 passages, 88 % des places au travail
  place 1 A A A F F F F F F F
  place 2 B B B B B B B B B .
  place 3 C C E E E E H H H .
  place 4 D D D D D G G . . .

     façon          premier token   pause la plus longue  tokens/s
  statique    31.17 s, P99  48.3 s     0.62 s, P99  3.0 s        63
 dynamique    29.69 s, P99  46.2 s     0.74 s, P99  2.0 s        64
   continu     1.33 s, P99   7.4 s     0.83 s, P99  1.3 s        73
+ tranches     1.60 s, P99   7.7 s     0.23 s, P99  0.2 s        73
```

Au bout de cinq minutes, l'autocar est débordé. Chaque seconde, il faudrait écrire 73 tokens. Il n'en écrit que 63. La file s'allonge, et un visiteur sur deux attend plus d'une demi-minute. Le télésiège, lui, suit : un peu plus d'une seconde pour le visiteur du milieu, 7 pour les plus mal servis, avec la même machine. Les tranches ne changent presque rien au premier mot. Mais les pires pauses passent de 1,3 à 0,2 seconde.

<details class="skill-details">
<summary><span>Le programme `lots.py`, 86 lignes</span></summary>

```python
"""Servir plusieurs demandes à la fois. Ni modèle ni carte graphique : on simule seulement le temps qui passe.
   python3 lots.py             huit demandes, quatre places : le planning de trois façons de faire
   python3 lots.py 2 300       deux demandes par seconde pendant 300 secondes : les attentes et le débit"""
import math, random, sys

# La durée d'un passage, en secondes : une part fixe, une part par token écrit, une part par token lu.
# Mesurées avec Qwen3-0.6B sur quatre cœurs. Remplacez-les par les vôtres.
FIXE, ECRIT, LU = 0.020, 0.0020, 0.0015

class Demande:
    def __init__(self, nom, arrivee, a_lire, a_ecrire):
        self.nom, self.arrivee, self.a_lire, self.a_ecrire, self.heures = nom, arrivee, a_lire, a_ecrire, []

    def finie(self):
        return len(self.heures) >= self.a_ecrire

def servir(demandes, facon, places, tranche=2048, patience=0.5, duree=lambda ecrits, lus: FIXE + ECRIT * ecrits + LU * lus):
    """Sert toutes les demandes. Rend, pour chaque passage, son heure de fin et le nom posé à chaque place."""
    t, file, lot, planning = 0.0, sorted(demandes, key=lambda d: d.arrivee), [None] * places, []
    while True:
        # 1. QUI SORT ? En continu, une demande finie libère sa place aussitôt. Sinon, elle attend les autres.
        if facon == "continu" or all(d is None or d.finie() for d in lot):
            lot = [None if d is None or d.finie() else d for d in lot]
        # 2. QUI ENTRE ? En continu, dès qu'une place est libre. Sinon, quand le lot précédent est fini.
        pretes = [d for d in file if d.arrivee <= t]
        if facon != "continu" and pretes:
            complet = len(pretes) >= places or len(pretes) == len(file)
            assez_attendu = facon == "dynamique" and t >= pretes[0].arrivee + patience
            if any(lot) or not (complet or assez_attendu):
                pretes = []
        for i in range(places):
            if lot[i] is None and pretes:
                lot[i] = pretes.pop(0)
                file.remove(lot[i])
        if not any(lot):
            if not file:
                return planning
            # rien à faire : on attend la prochaine arrivée, ou la fin de la patience
            suites = [d.arrivee for d in file if d.arrivee > t] + ([file[0].arrivee + patience] if facon == "dynamique" else [])
            t = min(s for s in suites if s > t)
            continue
        # 3. UN PASSAGE. Un token pour chaque demande déjà lue, et au plus « tranche » tokens de question.
        ecrivent, lus, reste = [d for d in lot if d and d.a_lire == 0], 0, tranche
        for d in lot:
            if d and d.a_lire > 0 and reste > 0:
                part = min(d.a_lire, reste)
                d.a_lire, reste, lus = d.a_lire - part, reste - part, lus + part
                if d.a_lire == 0:
                    ecrivent.append(d)                         # la fin de la lecture donne le premier token
        t += duree(len(ecrivent), lus)
        planning.append((t, ["." if d is None else "-" if d.finie() else d.nom for d in lot]))
        for d in ecrivent:
            if not d.finie():
                d.heures.append(t)

def rang(valeurs, p):
    v = sorted(valeurs)
    return v[max(0, math.ceil(p / 100 * len(v)) - 1)]

def huit():
    return [Demande(nom, 0, 0, n) for nom, n in zip("ABCDEFGH", (3, 9, 2, 5, 4, 7, 2, 3))]

def foule(rythme, duree, graine=1):
    hasard, t, demandes = random.Random(graine), 0.0, []
    while (t := t + hasard.expovariate(rythme)) < duree:
        demandes.append(Demande("x", t, hasard.randint(100, 600), hasard.randint(10, 120)))
    return demandes

if __name__ == "__main__":
    if len(sys.argv) == 1:
        for facon in ("statique", "continu"):
            planning = servir(huit(), facon, places=4)
            occupees = sum(nom.isalpha() for _, noms in planning for nom in noms)
            print(f"\n{facon} : {len(planning)} passages, {100 * occupees / len(planning) / 4:.0f} % des places au travail")
            for place in range(4):
                print("  place", place + 1, " ".join(noms[place] for _, noms in planning))
    else:
        rythme, duree = float(sys.argv[1]), float(sys.argv[2])
        print(f"{'façon':>10} {'premier token':>22} {'pause la plus longue':>22} {'tokens/s':>9}")
        for facon, tranche in (("statique", 2048), ("dynamique", 2048), ("continu", 2048), ("continu", 128)):
            demandes = foule(rythme, duree)
            fin = servir(demandes, facon, places=8, tranche=tranche)[-1][0]
            attentes = [d.heures[0] - d.arrivee for d in demandes]
            pauses = [max((b - a for a, b in zip(d.heures, d.heures[1:])), default=0) for d in demandes]
            nom = facon if tranche == 2048 else "+ tranches"
            print(f"{nom:>10} {rang(attentes, 50):8.2f} s, P99 {rang(attentes, 99):5.1f} s {rang(pauses, 50):8.2f} s, P99 {rang(pauses, 99):4.1f} s {sum(len(d.heures) for d in demandes) / fin:9.0f}")
```

</details>

Lisez surtout les trois étapes numérotées : qui sort, qui entre, un passage. Toute la politique d'un moteur tient là. [Téléchargez-le](inference/lots.py), puis changez une règle.

### À vous {#a-vous-partager}

::: {.exercices}

<details class="fiche-question">
<summary><span>Dans `lots.py`, donnez la même longueur aux huit réponses de la fonction `huit()`. Que devient l'avantage du lot continu ? Pourquoi ?</span></summary>

Il disparaît. Avec huit réponses de cinq tokens et quatre places, les deux méthodes font dix passages. Ici, tout le monde arrive en même temps : le lot continu ne récupère que le temps perdu à attendre les plus longs. Si personne n'est plus long, il n'y a rien à gagner. Dans la vraie vie, il évite aussi d'attendre le départ : on monte dès qu'une place se libère. C'est pourquoi un banc d'essai où toutes les réponses ont la même longueur ne montre pas ce que vaut un moteur.

</details>

<details class="fiche-question">
<summary><span>Des tranches plus petites rendent le flux plus régulier. Pourquoi ne pas prendre des tranches d'un seul token ?</span></summary>

Parce que lire redeviendrait écrire. Chaque passage parcourt tous les poids. Une question de 1 400 tokens coûterait 1 400 passages au lieu d'un, et le premier mot n'arriverait qu'après plusieurs minutes. La tranche se règle : assez grande pour occuper le calcul, assez petite pour ne pas geler les autres.

</details>

<details class="fiche-question">
<summary><span>Il reste 55,6 Go pour les caches. Une conversation en prend 0,295, et dure six secondes. Combien de demandes par seconde la carte peut-elle accepter, si la mémoire est la seule limite ?</span></summary>

55,6 ÷ 0,295 = 188 conversations à la fois. Loi de Little à l'envers : 188 ÷ 6 = 31 demandes par seconde. Mais à 188 conversations, chacune avance moins vite, donc dure plus longtemps, et le nombre baisse. C'est ce cercle qui rend une mesure indispensable. Le calcul donne l'ordre de grandeur. Il ne remplace pas l'essai.

</details>

:::

**Dans le guide :** [Static, dynamic and continuous batching](https://handbook.modular.com/inference-optimization/static-dynamic-continuous-batching/), avec son simulateur, puis [PagedAttention](https://handbook.modular.com/inference-optimization/pagedattention/).

[Mille visiteurs, les mêmes consignes](#reutiliser){.fiche-suite}

# Réutiliser {#onglet-reutiliser}

## Le même début, une seule lecture {#reutiliser}

Chaque visiteur pose une question d'une dizaine de tokens. Mais le programme l'envoie avec les mêmes consignes, 1 414 tokens. Mille visiteurs, mille lectures du même texte.

Or la clé et la valeur d'un token ne dépendent que de ceux qui le précèdent. Si deux demandes commencent par exactement les mêmes tokens, le début de leurs caches est le même. Il suffit de le garder.

> **Définition.** Le **cache de préfixe** (*prefix caching*, ou *prompt caching*) réutilise, d'une demande à l'autre, le cache KV de leur début commun.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Ce qui est lu, ce qui est repris</strong> Cinq demandes au même serveur, l’une après l’autre. La longueur d’une barre, c’est le nombre de tokens de la demande.</figcaption>
<div class="skill-carte">
<div class="infe">
<p class="pistes-titre"><span>La demande, du premier token au dernier</span><span>Premier mot après</span></p>
<ol class="pistes">
<li data-pas="1-"><b>Premier visiteur<small>consignes, puis question</small></b><span class="piste" aria-hidden="true"><i class="est-garde" style="--l: 0.00"></i><i class="est-neuf-lu" style="--l: 98.17"></i></span><span class="mesure"><b>18,0&nbsp;s</b><small>1&#8239;445 lus</small></span></li>
<li data-pas="2-"><b>Deuxième visiteur<small>mêmes consignes</small></b><span class="piste" aria-hidden="true"><i class="est-garde" style="--l: 96.60"></i><i class="est-neuf-lu" style="--l: 1.49"></i></span><span class="mesure"><b>0,9&nbsp;s</b><small>22 lus</small></span></li>
<li data-pas="3-"><b>Troisième visiteur<small>mêmes consignes</small></b><span class="piste" aria-hidden="true"><i class="est-garde" style="--l: 96.60"></i><i class="est-neuf-lu" style="--l: 1.43"></i></span><span class="mesure"><b>0,9&nbsp;s</b><small>21 lus</small></span></li>
<li data-pas="4-"><b>L’heure en tête<small>puis les consignes</small></b><span class="piste" aria-hidden="true"><i class="est-garde" style="--l: 1.83"></i><i class="est-neuf-lu" style="--l: 98.17"></i></span><span class="mesure"><b>18,7&nbsp;s</b><small>1&#8239;445 lus</small></span></li>
<li data-pas="5-"><b>L’heure à la fin<small>avec la question</small></b><span class="piste" aria-hidden="true"><i class="est-garde" style="--l: 96.60"></i><i class="est-neuf-lu" style="--l: 3.33"></i></span><span class="mesure"><b>2,1&nbsp;s</b><small>49 lus</small></span></li>
</ol>
<ul class="skill-legende"><li class="est-lu">tokens lus</li><li class="est-su">tokens déjà lus, repris du cache</li></ul>
</div>
<ol class="pas-textes">
<li><b>Le premier visiteur paie pour tous.</b> Le modèle lit 1&#8239;445&nbsp;tokens. Premier mot après 18&nbsp;secondes.</li>
<li><b>Le deuxième en profite.</b> Les 1&#8239;422 premiers tokens sont les mêmes. Le modèle n’en lit que 22 nouveaux. L’attente est divisée par vingt.</li>
<li><b>Le suivant aussi.</b> La question est différente, mais elle vient après les consignes. Le début reste le même.</li>
<li><b>On ajoute l’heure, tout en haut.</b> «&nbsp;Il est 14&nbsp;h 05 min 47&nbsp;s.&nbsp;» Un détail, à la seconde près. Le début change à chaque visiteur, et presque tout est à relire.</li>
<li><b>La même heure, à la fin.</b> Le modèle a la même information. Il ne lit que 49&nbsp;tokens.</li>
</ol>
</div>
<p class="skill-note">Qwen3-4B réduit à 4&nbsp;bits, sur quatre cœurs. Temps de lecture relevés par le serveur, llama.cpp.</p>
</figure>
```

Un détail, à la fin de cet essai. Le deuxième visiteur demandait l'heure de fermeture de la grande serre en juillet. Le modèle a commencé à répondre en moins d'une seconde, et il s'est trompé : 17 heures. Les consignes donnent 19 heures. Un moteur rapide ne rend pas un modèle juste.

On y gagne du temps, et aussi de la place. Dix conversations du jardin, de 1 505 tokens chacune, prennent 2,2 Go de cache avec Qwen3-4B. Si leurs 1 422 premiers tokens ne sont rangés qu'une fois, il n'en faut plus que 0,3. C'est ce que permettent [les pages](#pages) : plusieurs conversations se servent de la même.

### Une règle, cinq conséquences {#regle-prefixe}

> **La règle.** Seul le début compte, et il doit être identique au token près. Un token différent, et tout ce qui le suit est à relire, donc à recalculer.

1. **D'abord ce qui ne change jamais** : les consignes, les fiches, la liste des outils, les exemples.
2. **À la fin ce qui change** : la date, le nom du visiteur, sa question.
3. **Le même ordre, toujours.** Si vos fiches sont en JSON, triez les clés. Deux textes qui disent la même chose dans un autre ordre n'ont pas le même début.
4. **La même liste d'outils du début à la fin.** En ajouter un au milieu d'une conversation fait relire toute la conversation.
5. **Ajouter, ne pas réécrire.** Un agent qui résume ou corrige son passé perd son cache. Parfois cela vaut la peine : la notion [Harness d'agent](/notions/harness-d-agent.md#contexte) montre quand, et [Mémoire d'agent](/notions/memoire-d-agent.md#resumer) ce qu'il y perd.

### C'est aussi la facture {#facture}

Ceux qui vendent des modèles font payer moins cher ce qui est repris du cache. Chez [Anthropic](https://platform.claude.com/docs/en/build-with-claude/prompt-caching), un token repris coûte dix à quarante fois moins qu'un token lu, selon le modèle. Le déposer coûte un quart de plus pour cinq minutes, le double pour une heure. [OpenAI](https://platform.openai.com/docs/guides/prompt-caching) annonce jusqu'à 95 % de moins. Un agent renvoie tout son passé à chaque tour. Pour lui, l'ordre du texte décide de la facture.

### Où le garder, à qui l'envoyer {#ou-garder}

Le cache prend de la place. Quand elle manque, le moteur jette ce qui n'a pas servi depuis le plus longtemps. Deux remèdes.

**Le déposer ailleurs** (*offloading*). La mémoire ordinaire de l'ordinateur, ou un disque, sont plus lents que la mémoire de la carte. Mais y reprendre un cache reste bien plus rapide que de relire le texte. Le guide cite un gain mesuré par [NVIDIA](https://developer.nvidia.com/blog/nvidia-gh200-superchip-accelerates-inference-by-2x-in-multiturn-interactions-with-llama-models/) : un premier token jusqu'à quatorze fois plus tôt.

**Envoyer la question au bon endroit** (*routing*). Avec huit serveurs, il y a huit caches. Si l'on distribue les visiteurs à tour de rôle, une suite de conversation tombe sur le bon serveur une fois sur huit. Un aiguillage attentif l'envoie là où son début a déjà été lu. Sauf si ce serveur est débordé : attendre dans une file coûte parfois plus cher que de relire.

### Un cache partagé est bavard {#fuite}

Une réponse arrive plus vite que d'habitude ? C'est que quelqu'un a déjà envoyé le même début. En chronométrant bien ses essais, on peut [deviner mot à mot](https://arxiv.org/abs/2409.20002) les consignes d'un autre. Si plusieurs clients partagent un serveur, séparez leurs caches. vLLM le permet avec un [sel par client](https://docs.vllm.ai/en/latest/design/prefix_caching/), un mot secret mêlé à l'empreinte du premier bloc, et donc à celle de tous les suivants.

### À vous {#a-vous-reutiliser}

::: {.exercices}

<details class="fiche-question">
<summary><span>Refaites la mesure de l'onglet Mesurer, mais sans l'option `--kv-unified`. Avant de la lancer, pariez : que devient la médiane du premier token ?</span></summary>

Chez nous, elle passe de 0,4 à plus de 15 secondes. C'est la même machine, avec les mêmes questions, posées aux mêmes instants. De 24 visiteurs servis à temps sur 26, il en reste deux.

Sans cette option, chacune des huit places a son propre cache. La première question de chaque place relit donc toutes les consignes, et ces huit lectures se disputent le calcul. Avec l'option, une seule lecture suffit, et toutes les places s'en servent.

Le serveur l'avait écrit au démarrage, une ligne parmi plus de deux cents : `prompt sharing between slots is disabled: it needs --kv-unified`. Nous ne l'avions pas lue. Quand on ne fixe pas `-np`, llama.cpp choisit le nombre de places et active ce partage de lui-même. C'est en fixant ce nombre que nous l'avions perdu, et c'est la mesure qui nous l'a montré.

</details>

<details class="fiche-question">
<summary><span>Un agent commence ses consignes par « Il est 14 h 05 min 12 s », pour être bien informé. Que se passe-t-il ? Que proposez-vous ?</span></summary>

À chaque demande, le premier token qui change est presque au début. Rien n'est jamais réutilisé. La machine relit tout, et vous payez tout. Déplacez l'heure à la fin, avec la question. Mieux : retirez-la, et donnez à l'agent un outil pour la demander quand il en a besoin.

</details>

<details class="fiche-question">
<summary><span>Un agent travaille en vingt tours. Ses consignes font 10 000 tokens, et chaque tour en ajoute 1 000. Combien de tokens lit-il, avec et sans cache de préfixe ? Et combien cela coûte-t-il, si reprendre coûte dix fois moins que lire, et déposer un quart de plus ?</span></summary>

Sans cache, le premier tour lit 11 000 tokens, le deuxième 12 000, le vingtième 30 000. En tout, 410 000. Avec cache, il ne lit que 30 000 tokens nouveaux, et en reprend 380 000. La facture passe de 410 000 à 30 000 × 1,25 + 380 000 × 0,1 = 75 500 : cinq fois moins. Plus l'agent travaille longtemps, plus l'écart se creuse.

</details>

<details class="fiche-question">
<summary><span>vLLM range les tokens par blocs de seize. L'empreinte d'un bloc se calcule sur ses tokens et sur l'empreinte du bloc précédent. Écrivez la fonction qui compte les tokens réutilisables entre deux demandes. Pourquoi l'empreinte précédente est-elle nécessaire ?</span></summary>

```python
def empreintes(tokens, bloc=16):
    suite, avant = [], None
    for i in range(0, len(tokens) - bloc + 1, bloc):     # un bloc incomplet ne se partage pas
        avant = hash((avant, tuple(tokens[i:i + bloc])))
        suite.append(avant)
    return suite

def reutilisables(ancienne, nouvelle, bloc=16):
    connues = set(empreintes(ancienne, bloc))
    n = 0
    for e in empreintes(nouvelle, bloc):
        if e not in connues:
            break
        n += bloc
    return n
```

Sans l'empreinte précédente, un même paragraphe placé à deux endroits aurait la même empreinte. Or ses clés et ses valeurs seraient différentes : elles dépendent de tout ce qui précède. L'enchaînement garantit que deux blocs de même empreinte ont le même passé entier.

</details>

:::

**Dans le guide :** [Prefix caching](https://handbook.modular.com/inference-optimization/prefix-caching/), [KV cache offloading](https://handbook.modular.com/inference-optimization/kv-cache-offloading/), puis [Inference routing](https://handbook.modular.com/inference-optimization/inference-routing/).

[Et si le modèle écrivait plusieurs tokens d'un coup ?](#accelerer){.fiche-suite}

# Accélérer {#onglet-accelerer}

## Deviner, puis vérifier {#accelerer}

Pour écrire un token, le modèle parcourt tous ses poids. Pour en **vérifier** cinq d'un coup, il ne les parcourt qu'une fois, comme lorsqu'il lit une question. Chez nous, vérifier cinq tokens prend 1,6 fois le temps d'en écrire un, pas cinq fois. Encore faut-il avoir cinq tokens à vérifier.

D'où l'idée. Un petit modèle, rapide, propose la suite. Le gros contrôle toute la proposition en un seul passage. Il garde ce qu'il aurait écrit lui-même, corrige la première erreur, et jette le reste. C'est le **décodage spéculatif** (*speculative decoding*).

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Le petit propose, le gros vérifie</strong> «&nbsp;Explique à un enfant pourquoi les feuilles des arbres changent de couleur en automne.&nbsp;» Le petit modèle compte 0,6 milliard de paramètres, le gros 4 milliards.</figcaption>
<div class="skill-carte">
<div class="infe brouillon">
<dl class="trois-chiffres fenetre-chiffres">
<div><dt class="est-corail">Passages du gros</dt><dd data-valeurs="0 1 2 3 4 5 61">61</dd></div>
<div><dt class="est-bleu">Tokens écrits</dt><dd data-valeurs="0 4 9 10 11 13 159">159</dd></div>
<div><dt>Tokens par passage</dt><dd data-pas="2-" data-valeurs="0.0 4.0 4.5 3.3 2.8 2.6 2.6">2,6</dd></div>
</dl>
<p class="brouillon-texte"><span class="est-connu est-question" data-pas="1">La réponse s’écrira ici.</span><span class="est-garde" data-pas="2-">Bien</span><span class="est-garde" data-pas="2-"> sûr</span><span class="est-garde" data-pas="2-">&#8239;!</span><span class="est-corrige" data-pas="2-"> Vo</span><span class="est-garde" data-pas="3-">ici</span><span class="est-garde" data-pas="3-"> une</span><span class="est-garde" data-pas="3-"> exp</span><span class="est-garde" data-pas="3-">lication</span><span class="est-corrige" data-pas="3-"> simple</span><span class="est-corrige" data-pas="4-"> et</span><span class="est-corrige" data-pas="5-"> cl</span><span class="est-garde" data-pas="6-">aire</span><span class="est-corrige" data-pas="6-"> à</span><span class="est-connu" data-pas="7-">…</span></p>
<ol class="brouillon-tours">
<li data-pas="1"><b>Le petit modèle va proposer 4 tokens à la fois.</b></li>
<li data-pas="2"><b>Le petit propose</b><span class="est-garde">Bien</span><span class="est-garde">sûr</span><span class="est-garde">!</span><span class="est-jete">Pour</span><b>le gros écrit</b><span class="est-corrige">Vo</span></li>
<li data-pas="3"><b>Le petit propose</b><span class="est-garde">ici</span><span class="est-garde">une</span><span class="est-garde">exp</span><span class="est-garde">lication</span><b>le gros écrit</b><span class="est-corrige">simple</span></li>
<li data-pas="4"><b>Le petit propose</b><span class="est-jete">pour</span><span class="est-jete">un</span><span class="est-jete">enf</span><span class="est-jete">ant</span><b>le gros écrit</b><span class="est-corrige">et</span></li>
<li data-pas="5"><b>Le petit propose</b><span class="est-jete">engaging</span><span class="est-jete">pour</span><span class="est-jete">un</span><span class="est-jete">enf</span><b>le gros écrit</b><span class="est-corrige">cl</span></li>
<li data-pas="6"><b>Le petit propose</b><span class="est-garde">aire</span><span class="est-jete">pour</span><span class="est-jete">un</span><span class="est-jete">enf</span><b>le gros écrit</b><span class="est-corrige">à</span></li>
<li data-pas="7"><b>61 passages au lieu de 159.</b></li>
</ol>
<ul class="skill-legende"><li class="est-consigne">proposé par le petit, accepté</li><li class="est-lu">écrit par le gros</li></ul>
</div>
<ol class="pas-textes">
<li><b>La règle du jeu.</b> À chaque tour, le petit modèle propose 4&nbsp;tokens. Le gros les contrôle tous en un seul passage.</li>
<li><b>Trois sur quatre.</b> Le petit continuait par «&nbsp;Pour&nbsp;». Le gros préfère «&nbsp;Vo&nbsp;», le début de «&nbsp;Voici&nbsp;». Quatre tokens d’un coup.</li>
<li><b>Tout est bon.</b> Quatre propositions acceptées, et le gros en ajoute une. Cinq tokens pour un passage.</li>
<li><b>Tout est faux.</b> Le petit voulait «&nbsp;pour un enfant&nbsp;». Le gros écrit «&nbsp;et&nbsp;». Un token pour un passage&nbsp;: on n’a rien gagné.</li>
<li><b>Encore raté.</b> «&nbsp;engaging&nbsp;»&nbsp;: le petit s’est mis à l’anglais. Le gros écrit «&nbsp;cl&nbsp;».</li>
<li><b>Une bonne, trois jetées.</b> «&nbsp;aire&nbsp;» termine bien «&nbsp;claire&nbsp;». Mais le petit tient à son «&nbsp;pour un enfant&nbsp;», et le gros n’en veut pas.</li>
<li><b>À la fin.</b> 159&nbsp;tokens en 61&nbsp;passages, au lieu de 159. Et c’est, au token près, le texte que le gros aurait écrit seul.</li>
</ol>
</div>
<p class="skill-note">Qwen3-0.6B propose, Qwen3-4B vérifie, à température 0. Partie rejouée token par token à partir du texte du gros modèle.</p>
</figure>
```

Le texte final est celui du gros modèle. Le petit ne fait que des suggestions. À température 0, le texte est le même, [aux arrondis du calcul](#deux-reponses) près. Avec un tirage au sort, ce sont les *chances* qui sont conservées, pas le texte lui-même : [l'article d'origine](https://arxiv.org/abs/2211.17192) le démontre. Le guide dit la sortie « identique », sans cette précision.

### Combien y gagne-t-on ? {#gain}

Tout dépend de deux nombres. **α** (alpha) est la chance qu'une proposition soit acceptée, quand toutes celles d'avant l'ont été. **γ** (gamma) est le nombre de tokens proposés à chaque tour. En moyenne, un tour produit

> **τ = (1 − α^γ+1^) ÷ (1 − α)** tokens,

y compris celui que le gros modèle écrit toujours lui-même. Le guide appelle τ le nombre de tokens *acceptés* : c'est un de trop.

Attention : α n'est pas la part des propositions gardées, celle que les serveurs affichent. Cette part est plus basse, car après la première erreur, tout le reste est jeté sans être examiné. Dans la figure, le gros modèle garde 98 propositions sur 239, soit 41 %. Et il a corrigé le petit 47 fois. α vaut donc 98 ÷ (98 + 47) = 0,68.

Mais un tour a un prix. Le petit modèle a fait γ passages. Si chacun coûte une fraction *c* d'un passage du gros, alors

> **gain = τ ÷ (1 + γ × c)**

Le 1, c'est la vérification. La formule suppose donc assez de calcul libre pour vérifier cinq tokens aussi vite qu'un seul. Nos quatre cœurs n'en ont pas assez : cela leur prend 1,6 fois le temps d'un seul, et il faut écrire 1,6 à la place du 1.

Voici le gain que nous avons mesuré, avec les deux modèles de la figure. Au-dessus de 1, la réponse sort plus vite qu'avec le gros modèle seul. En dessous, plus lentement. La dernière ligne se passe de petit modèle : c'est l'objet de [la partie suivante](#sans-brouillon).

| Tokens proposés | Texte libre | Code | Recopie |
| :---------------------- | ----------: | ----------: | ----------: |
| 4 | 1,0 | 1,1 | 1,6 |
| 8 | 0,9 | 1,0 | 2,0 |
| 12 | 0,7 | 0,9 | 2,2 |
| 12 au plus, recopiés | 1,0 | 1,3 | 3,0 |

Trois leçons.

- **Proposer peu, ou pas du tout.** Sur un texte libre, quatre propositions ne font rien gagner. Douze ralentissent la réponse d'un tiers : le petit se trompe tôt, et tout ce qui suit l'erreur a été calculé pour rien.
- **Regarder le texte.** Une réponse qui recopie la question est facile à deviner. Là, plus on propose, plus on gagne.
- **Se méfier de la formule.** Pour quatre propositions sur un texte libre, avec un petit modèle six fois plus rapide que le gros, elle promet 1,6. Avec le vrai prix de la vérification, 1,2. Nous mesurons 1,0 : le reste se perd dans tout ce qu'elle ne compte pas.

(Notre ordinateur partage sa mémoire avec d'autres, et sa vitesse change d'une minute à l'autre. Nous avons donc posé chaque question huit fois, en alternant le gros modèle seul et le gros modèle aidé, puis comparé leurs meilleures vitesses.)

### Sans petit modèle tout prêt {#sans-brouillon}

Un second modèle prend de la place, et il faut en trouver un qui devine bien. D'autres façons de deviner évitent cette recherche.

- **Recopier.** Les derniers mots écrits figurent déjà plus haut dans le texte ? On propose ce qui les suivait. Cela ne coûte rien. C'est redoutable quand la réponse reprend la question : corriger un texte, modifier du code, citer un document. C'est la dernière ligne de notre tableau : trois fois plus vite sur une recopie, un quart de mieux sur du code, et rien de perdu ailleurs.
- **Des sorties en plus.** On ajoute au gros modèle de petites sorties qui devinent les tokens d'après : [Medusa](https://arxiv.org/abs/2401.10774), ou celles avec lesquelles [DeepSeek-V3](https://arxiv.org/abs/2412.19437) a été entraîné.
- **Un devin sur mesure.** C'est encore un petit modèle, mais entraîné pour ce gros modèle-là. [EAGLE](https://arxiv.org/abs/2503.01840) devine un token après l'autre. [DFlash](https://arxiv.org/abs/2602.06036), en 2026, devine tout un bloc en un seul passage.

> **Attention.** La spéculation dépense du calcul qui dormait. Avec de grands lots, il en dort bien moins, et elle peut ralentir tout le monde. L'équipe de vLLM [l'a mesuré](https://vllm.ai/blog/2024-10-17-spec-decode) avec un modèle de 70 milliards de paramètres : jusqu'à 1,5 fois plus vite avec une demande par seconde, mais 1,4 fois plus lent quand le serveur est chargé. C'est un remède pour les services peu chargés, ou pour ceux qui veulent une réponse très rapide.

### Séparer ceux qui lisent de ceux qui écrivent {#separer}

Lire demande du calcul. Écrire demande de la mémoire. Pourquoi demander les deux à la même carte ? On peut confier la lecture à certaines, l'écriture à d'autres, et faire voyager les caches entre elles. C'est la *prefill-decode disaggregation*, étudiée par [DistServe](https://arxiv.org/abs/2401.09670) en 2024. Plus personne n'est gelé par la longue question d'un autre, et chaque groupe grandit selon son besoin.

Le prix est réel : des caches de centaines de mégaoctets à déplacer, et un service plus compliqué. Mal réglée, dit le guide, la séparation fait perdre 20 à 30 %. Pour un jardin botanique, les tranches suffisent. Pour des millions d'utilisateurs, elle devient la règle.

### Quand une carte ne suffit plus {#plusieurs-cartes}

| Ce que l'on coupe | Pour quoi faire | Ce que cela coûte |
| :-------------------------------- | :-------------------------------- | :-------------------------------- |
| **Rien : on copie tout** (*data*) | Servir plus de monde | Une copie entière du modèle par carte |
| **Chaque couche, en tranches** (*tensor*) | Loger un gros modèle, et répondre plus vite | Les cartes se parlent à chaque couche : il leur faut un lien très rapide |
| **La pile des couches** (*pipeline*) | Loger un très gros modèle, même sur des machines éloignées | Un token traverse les cartes l'une après l'autre : il n'arrive pas plus tôt |
| **Les experts** (*expert*) | Loger un mélange d'experts | Un expert très demandé fait attendre les autres |

La règle est simple. Le modèle tient sur une carte ? Copiez-le. Il ne tient pas ? Coupez chaque couche entre les cartes d'une même machine. Il ne tient pas dans une machine ? Combinez.

### Dans la carte {#carte-graphique}

Une carte graphique exécute de petits programmes appelés **noyaux** (*kernels*) : multiplier deux matrices, calculer une attention. Elle lance des milliers de fils d'exécution (*threads*) en même temps, groupés par 32. Une H100 compte 132 ateliers de calcul (*streaming multiprocessors*, SM), avec dans chacun des unités faites pour multiplier des matrices.

Tout le reste est une affaire de distance.

| Où sont les nombres | Place, sur une H100 | Attente, en battements d'horloge |
| :-------------------------------- | :------------------------ | -------------------: |
| Les registres, propres à chaque fil | 256 Ko par atelier | 1 |
| La mémoire d'atelier (*L1*, *shared*) | 256 Ko par atelier | 20 à 30 |
| Le cache commun (*L2*) | 50 Mo | 200 |
| La grande mémoire (*HBM*) | 80 Go | plus de 400 |

Ce sont des ordres de grandeur, donnés par [le guide](https://handbook.modular.com/kernel-optimization/gpu-architecture-fundamentals/gpu-memory/). Plus on descend, plus il y a de place, et plus c'est loin. Un bon noyau va chercher un nombre une fois, puis l'utilise le plus longtemps possible avant de le lâcher.

[FlashAttention](https://arxiv.org/abs/2205.14135) en est le plus bel exemple. Pour un texte de 4 096 tokens, l'attention compare chaque token à chaque autre : 16,8 millions de notes par tête, 34 Mo sur 16 bits. La version naïve écrit ce tableau dans la grande mémoire, puis va l'y rechercher. FlashAttention le calcule par petits carrés qui tiennent dans la mémoire d'atelier, et ne garde que le résultat. Le calcul est exactement le même. Seul le trajet a changé. Il va deux à quatre fois plus vite.

Vous n'écrirez sans doute jamais un noyau. Mais c'est la même idée que dans tout ce cours, un étage plus bas : **ce n'est pas le calcul qui coûte, c'est le transport.**

### À vous {#a-vous-accelerer}

::: {.exercices}

<details class="fiche-question">
<summary><span>Le petit modèle propose 4 tokens par tour, et chacun de ses passages coûte un dixième de ceux du gros. Quel gain si α vaut 0,7 ? Et s'il vaut 0,3 ?</span></summary>

Avec 0,7 : τ = (1 − 0,7^5^) ÷ 0,3 = 2,77 tokens par tour. Le tour coûte 1 + 4 × 0,1 = 1,4. Le gain est de 1,98 : deux fois plus vite. Avec 0,3 : τ = 1,43, et le gain tombe à 1,02. Autant ne rien faire.

Tout se joue donc sur α, et il dépend de vos textes. Pour le mesurer sur eux, comptez deux choses : les tokens gardés, et les tours où le gros modèle a corrigé. Puis divisez : α = gardés ÷ (gardés + tours corrigés).

</details>

<details class="fiche-question">
<summary><span>Ajoutez la spéculation par recopie à `moteur.py`. Indice : pour revenir en arrière dans le cache, il suffit de changer `cache.lus`.</span></summary>

```python
def deviner(texte, n=3, combien=8):
    """Les n derniers tokens se suivaient déjà plus haut ? On propose ce qui venait après."""
    for i in range(len(texte) - n - 1, -1, -1):
        if texte[i:i + n] == texte[-n:]:
            return texte[i + n:i + n + combien]
    return []

def ecrire_vite(moteur, tokens, combien, fin=None):
    cache, passages = moteur.cache(), 1
    sortie = [int(moteur.passer(tokens, cache)[-1].argmax())]
    while len(sortie) < combien and fin not in sortie:
        idee, avant = deviner(tokens + sortie), cache.lus
        notes = moteur.passer(sortie[-1:] + idee, cache, toutes=True)     # un seul passage pour tout vérifier
        juste = [int(t) for t in notes.argmax(-1)]                        # ce que le modèle aurait écrit, place par place
        bons = 0
        while bons < len(idee) and idee[bons] == juste[bons]:
            bons += 1
        sortie += juste[:bons + 1]                                        # les tokens acceptés, puis le sien
        cache.lus = avant + 1 + bons                                      # on oublie ce qui suit la première erreur
        passages += 1
    bout = sortie.index(fin) + 1 if fin in sortie else combien
    return sortie[:bout], passages
```

Collez ces deux fonctions dans `moteur.py`, puis appelez `ecrire_vite(moteur, tokens, 100, fin)` à la fin du programme. Demandez-lui : « Recopie ce texte, mot pour mot », suivi de la fiche de l'agave. Chez nous, les 78 tokens de la réponse sortent en 13 passages au lieu de 78. C'est le même texte, deux fois et demie plus tôt. Pas six fois plus tôt : un passage de neuf tokens coûte plus cher qu'un passage d'un seul.

Posez ensuite une question ordinaire. Il n'y a presque rien à recopier : 99 passages pour 100 tokens, et un peu de temps perdu à chercher.

</details>

<details class="fiche-question">
<summary><span>Votre modèle pèse 30 Go. Vous avez quatre cartes de 80 Go, et beaucoup de visiteurs. Faut-il couper le modèle en quatre ?</span></summary>

Non. Il tient sur une carte, avec de la place pour les caches. Copiez-le quatre fois, et placez un aiguillage devant. Vous servez presque quatre fois plus de monde, sans que les cartes aient à se parler, et si l'une tombe, il en reste trois. Couper se justifie dans deux cas. Une réponse doit aller plus vite que ce qu'une carte permet. Ou les conversations sont si longues que la place manque : quatre copies laissent 168 Go aux caches, un modèle coupé en quatre en laisse 258.

</details>

:::

**Dans le guide :** [Speculative decoding](https://handbook.modular.com/inference-optimization/speculative-decoding/), [Prefill-decode disaggregation](https://handbook.modular.com/inference-optimization/prefill-decode-disaggregation/), [les cinq parallélismes](https://handbook.modular.com/inference-optimization/data-tensor-pipeline-expert-hybrid-parallelism/), et le chapitre [Kernel optimization](https://handbook.modular.com/kernel-optimization/), le plus difficile.

[Combien tout cela coûte-t-il ?](#exploiter){.fiche-suite}

# Exploiter {#onglet-exploiter}

## Le prix d'un token utile {#exploiter}

Une carte se loue à l'heure, qu'elle serve ou non. Le prix d'un token se déduit de ce qu'elle traite.

> **prix du million = prix de l'heure × 1 000 000 ÷ (tokens par seconde × 3 600)**

En octobre 2026, une machine de huit H100 se louait 47,76 dollars de l'heure [chez Amazon](https://aws.amazon.com/ec2/capacityblocks/pricing/). Le guide suppose qu'elle traite 10 000 tokens par seconde. Cela fait 1,33 dollar par million de tokens. À une condition : qu'elle n'arrête jamais.

Demandez toujours ce que l'on compte. Lire un token coûte bien moins qu'en écrire un, et une API les facture à part : chez Anthropic, un token écrit coûte [cinq fois plus](https://platform.claude.com/docs/en/about-claude/pricing) qu'un token lu.

Or un jardin ferme le soir. Voici sa journée. Le scénario est inventé, mais sa forme est celle de presque tous les services.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Payer les heures, vendre les tokens</strong> L’assistant sert maintenant tous les jardins du pays. Une carte pleine traite 1&#8239;250&nbsp;tokens par seconde et coûte 5,97&nbsp;dollars de l’heure.</figcaption>
<div class="skill-carte">
<div class="infe journee">
<dl class="trois-chiffres fenetre-chiffres">
<div><dt>Heures de carte</dt><dd data-valeurs="96 96 44 38 44" data-pas="2-">44</dd></div>
<div><dt>Part qui sert</dt><dd data-pas="2-"><span data-valeurs="31 31 68 79 100">100</span><small>&nbsp;%</small></dd></div>
<div><dt>Le million de tokens</dt><dd data-pas="2-"><span data-valeurs="4.23 4.23 1.94 1.67 1.33">1,33</span><small>&nbsp;$</small></dd></div>
</dl>
<div class="journee-cadre" role="img" aria-label="La demande par heure, en nombre de cartes. Presque rien la nuit, un sommet de 3,7&nbsp;cartes à 14&nbsp;heures.">
<ol class="fois-hauteurs" aria-hidden="true"><li style="--v: 0">0</li><li style="--v: 25">1</li><li style="--v: 50">2</li><li style="--v: 75">3</li><li style="--v: 100">4 cartes</li></ol>
<ol class="journee-heures" aria-hidden="true"><li style="--d: 0.0000"><i class="est-paye" data-valeurs="0 1.0 0.25 0.0 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.0000"><i class="est-paye" data-valeurs="0 1.0 0.25 0.0 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.0000"><i class="est-paye" data-valeurs="0 1.0 0.25 0.0 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.0000"><i class="est-paye" data-valeurs="0 1.0 0.25 0.0 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.0000"><i class="est-paye" data-valeurs="0 1.0 0.25 0.0 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.0000"><i class="est-paye" data-valeurs="0 1.0 0.25 0.0 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.0250"><i class="est-paye" data-valeurs="0 1.0 0.25 0.25 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.0750"><i class="est-paye" data-valeurs="0 1.0 0.25 0.25 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.2250"><i class="est-paye" data-valeurs="0 1.0 0.25 0.25 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.4500"><i class="est-paye" data-valeurs="0 1.0 0.5 0.5 0.5"></i><i class="est-lot" data-valeurs="0 0 0 0 0.5"></i><i class="est-utile"></i></li><li style="--d: 0.6750"><i class="est-paye" data-valeurs="0 1.0 0.75 0.75 0.75"></i><i class="est-lot" data-valeurs="0 0 0 0 0.75"></i><i class="est-utile"></i></li><li style="--d: 0.9000"><i class="est-paye" data-valeurs="0 1.0 1.0 1.0 1.0"></i><i class="est-lot" data-valeurs="0 0 0 0 1.0"></i><i class="est-utile"></i></li><li style="--d: 0.8000"><i class="est-paye" data-valeurs="0 1.0 1.0 1.0 1.0"></i><i class="est-lot" data-valeurs="0 0 0 0 1.0"></i><i class="est-utile"></i></li><li style="--d: 0.7250"><i class="est-paye" data-valeurs="0 1.0 0.75 0.75 0.75"></i><i class="est-lot" data-valeurs="0 0 0 0 0.75"></i><i class="est-utile"></i></li><li style="--d: 0.9250"><i class="est-paye" data-valeurs="0 1.0 1.0 1.0 1.0"></i><i class="est-lot" data-valeurs="0 0 0 0 1.0"></i><i class="est-utile"></i></li><li style="--d: 0.8750"><i class="est-paye" data-valeurs="0 1.0 1.0 1.0 1.0"></i><i class="est-lot" data-valeurs="0 0 0 0 1.0"></i><i class="est-utile"></i></li><li style="--d: 0.6500"><i class="est-paye" data-valeurs="0 1.0 0.75 0.75 0.75"></i><i class="est-lot" data-valeurs="0 0 0 0 0.75"></i><i class="est-utile"></i></li><li style="--d: 0.4250"><i class="est-paye" data-valeurs="0 1.0 0.5 0.5 0.5"></i><i class="est-lot" data-valeurs="0 0 0 0 0.5"></i><i class="est-utile"></i></li><li style="--d: 0.2500"><i class="est-paye" data-valeurs="0 1.0 0.25 0.25 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.2000"><i class="est-paye" data-valeurs="0 1.0 0.25 0.25 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.1500"><i class="est-paye" data-valeurs="0 1.0 0.25 0.25 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.1000"><i class="est-paye" data-valeurs="0 1.0 0.25 0.25 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.0500"><i class="est-paye" data-valeurs="0 1.0 0.25 0.25 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li><li style="--d: 0.0250"><i class="est-paye" data-valeurs="0 1.0 0.25 0.25 0.25"></i><i class="est-lot" data-valeurs="0 0 0 0 0.25"></i><i class="est-utile"></i></li></ol>
</div>
<ol class="graduations est-journee" style="--n: 4" aria-hidden="true"><li>0&nbsp;h</li><li>6&nbsp;h</li><li>12&nbsp;h</li><li>18&nbsp;h</li><li>24&nbsp;h</li></ol>
<ul class="skill-legende"><li class="est-lu">demandes des visiteurs</li><li class="est-consigne">travail qui peut attendre</li><li class="est-paye">capacité payée</li></ul>
</div>
<ol class="pas-textes">
<li><b>La demande.</b> Rien la nuit, un premier sommet à 11&nbsp;heures, un autre à 14&nbsp;heures. Il faut alors presque quatre cartes.</li>
<li><b>On loue pour la pointe.</b> Quatre cartes, jour et nuit. Moins d’un tiers de ce que l’on paie sert à quelqu’un. Le token revient trois fois plus cher que si les cartes étaient pleines.</li>
<li><b>On suit la demande.</b> Une carte la nuit, quatre à midi. La facture est divisée par plus de deux. Et personne n’attend davantage, si chaque carte s’allume un peu avant la foule.</li>
<li><b>On éteint la nuit.</b> Un peu mieux encore. Mais le premier visiteur du matin attendra le démarrage.</li>
<li><b>Ou l’on donne du travail à la nuit.</b> Résumer des fiches, traduire des panneaux&nbsp;: personne n’attend la réponse. La carte est toujours pleine, et le token au plus bas.</li>
</ol>
</div>
<p class="skill-note">Scénario inventé, calculs exacts. Prix d’octobre 2026, chez Amazon, réservation de courte durée&nbsp;: 47,76&nbsp;dollars de l’heure les huit H100. Débit supposé par le guide.</p>
</figure>
```

Le prix d'un token dépend donc surtout d'une chose : la part du temps où la machine sert à quelqu'un. Un moteur deux fois plus rapide sur une carte aux trois quarts vide ne fait pas baisser la facture.

Ceux qui vendent des modèles ont le même problème que vous. C'est pourquoi un travail qui peut attendre jusqu'au lendemain coûte moitié moins cher, chez [OpenAI](https://developers.openai.com/api/docs/guides/batch) comme chez [Anthropic](https://platform.claude.com/docs/en/build-with-claude/batch-processing).

### Le démarrage à froid {#demarrage}

Allumer une carte quand la foule arrive, c'est la bonne idée. Mais elle n'est pas prête tout de suite. Il faut trouver une machine, télécharger le programme (10 à 20 Go), charger les poids, puis préparer le moteur. Un modèle de 70 milliards de paramètres pèse 140 Go. À un gigaoctet par seconde, le charger prend déjà plus de deux minutes. En tout, comptez de quelques dizaines de secondes à de longues minutes.

On ne supprime pas ce délai. On le masque : une machine d'avance, des poids gardés tout près, et une montée en puissance déclenchée avant que la file ne s'allonge.

### Le bon signal {#signal}

Quand faut-il ajouter une machine ? Trois signaux trompent.

- **Le nombre de demandes par seconde.** Une demande de cent tokens et une de dix mille comptent pareil. Leur poids n'a rien à voir.
- **L'occupation du processeur central** (*CPU*). Il ne fait presque rien : tout se passe sur la carte.
- **L'occupation de la carte.** `nvidia-smi` affiche souvent 100 %. Ce nombre dit seulement qu'un noyau, au moins, [tournait](https://docs.nvidia.com/deploy/archive/R550/nvml-api/structnvmlUtilization__t.html). Une carte qui attend sa mémoire affiche 100 %, elle aussi.

Trois signaux disent vrai : le **nombre de demandes en cours** et en attente, la **part du cache KV occupée**, et le **temps du premier token**. La plupart des moteurs les publient, à l'adresse `/metrics`. llama.cpp demande l'option `--metrics`, et ne donne que le premier des trois.

### Du symptôme à la cause {#symptomes}

::: {.tableau-empile .est-symptomes}

| Ce que l'on voit | Ce que c'est, le plus souvent | Où regarder | Que faire |
| :-------------------------- | :-------------------------- | :-------------------------- | :-------------------------- |
| Le premier token tarde aux heures de pointe | Une file d'attente | Demandes en attente | Accepter plus de conversations s'il reste de la mémoire. Sinon, une machine de plus |
| Le premier token tarde toujours | De longues consignes relues à chaque fois | Part du préfixe réutilisée | Remettre le texte dans le bon ordre. Vérifier que les conversations partagent leur cache |
| Le texte se fige par à-coups | De longues questions qui passent | P99 entre deux tokens | Des tranches plus petites |
| Les préemptions augmentent | Il n'y a plus de place pour les caches | Cache KV occupé | Moins de conversations à la fois, ou plus de mémoire |
| Carte à 100 %, débit faible | Des lots trop petits | Demandes en cours | Envoyer plus de demandes à la fois |
| Des attentes énormes au premier afflux | Un démarrage à froid | Heure des démarrages | Une machine d'avance |

:::

### La même question, deux réponses {#deux-reponses}

À température 0, le modèle prend toujours le token le mieux noté. La réponse devrait donc être toujours la même. Nous avons posé trente questions à notre plus petit modèle. Puis les trente mêmes, en ne changeant qu'un réglage du moteur : la taille des blocs dans lesquels il lit les consignes. Cinq réponses ont changé, dont celle-ci.

| Lecture par blocs de | « Peut-on cueillir une rose ? » |
| :----------- | :---------------------------------------- |
| 512 tokens | « Peut-on cueillir une rose ? Oui, mais seulement si vous le souhaitez. » |
| 128 tokens | « Non, vous ne pouvez pas cueillir une rose. » |

La bonne réponse est non : c'est écrit dans les consignes. Avec un modèle de 4 milliards de paramètres, six réponses sur trente ont changé. L'une d'elles s'est mise à dire que l'aloès soigne les petites coupures. Les consignes interdisent tout conseil médical.

La raison tient en une ligne : pour un ordinateur, (a + b) + c n'est pas toujours égal à a + (b + c). Il arrondit à chaque étape. Découpez le calcul autrement, et les arrondis changent. D'habitude, cela ne se voit pas. Mais quand deux tokens sont presque à égalité, le dernier chiffre décide. Et la suite du texte part ailleurs.

Sur un serveur, c'est la foule qui découpe le calcul : selon le nombre de conversations dans le lot, il ne se fait pas de la même façon. Sur notre ordinateur, huit conversations menées ensemble n'ont rien changé. Avec un autre modèle, quatre ont suffi : [des réponses ont changé](/notions/agent-de-codage.md#detail-essais). Sur des cartes graphiques, c'est la cause habituelle. L'équipe de Thinking Machines [l'a mesuré](https://thinkingmachines.ai/blog/defeating-nondeterminism-in-llm-inference/) sur un modèle de 235 milliards de paramètres. Mille fois la même question, à température 0 : 80 réponses différentes. Toutes identiques jusqu'au 102^e^ token. Elle a aussi montré que l'on peut l'éviter, en acceptant un service plus lent.

Une réponse juste, une fois, ne prouve donc pas grand-chose. Combien d'essais faut-il ? La notion [Intervalle de Wilson](/notions/intervalle-de-wilson.md) répond.

> **À retenir.** Température 0 veut dire « sans tirage au sort », pas « toujours pareil ». Si vos tests comparent des textes à la lettre, ils échoueront un jour sans que rien n'ait changé.

### Une API, ou sa propre machine ? {#api-ou-machine}

Répondez dans cet ordre.

1. **Les données ont-elles le droit de sortir ?** Si non, la question est réglée : votre machine, ou une machine louée dont vous êtes seul maître.
2. **Avez-vous de quoi l'occuper ?** Une carte louée à l'heure n'est rentable que pleine. Pour quelques centaines de questions par jour, une API coûte bien moins cher.
3. **Qui s'en occupera un dimanche ?** Un service demande des mises à jour, des alertes, quelqu'un. C'est la ligne que l'on oublie dans les comparaisons.

### Quel moteur ? {#moteurs}

| Votre cas | Moteurs à regarder |
| :---------------------------------------- | :---------------------------------------- |
| Un ordinateur, une personne ou une petite équipe | [llama.cpp](https://github.com/ggml-org/llama.cpp), et ses habillages comme [Ollama](https://ollama.com/) |
| Des cartes de NVIDIA ou d'AMD, et beaucoup de monde | [vLLM](https://github.com/vllm-project/vllm), [SGLang](https://github.com/sgl-project/sglang), ou [MAX](https://github.com/modular/modular), le moteur de l'éditeur du guide |
| Uniquement des cartes de NVIDIA | [TensorRT LLM](https://github.com/NVIDIA/TensorRT-LLM) |

Le guide présente Ollama comme incapable de servir plusieurs demandes à la fois. Ce n'est plus vrai : un réglage, [`OLLAMA_NUM_PARALLEL`](https://github.com/ollama/ollama/blob/main/docs/faq.mdx), le permet. Pensez-y : sans lui, Ollama les sert le plus souvent une par une. À l'inverse, évitez de commencer un projet avec TGI, de Hugging Face : [son dépôt](https://github.com/huggingface/text-generation-inference) est archivé depuis mars 2026.

Tous parlent le même format, celui d'OpenAI. Passer de l'un à l'autre se fait donc en changeant une adresse et le nom du modèle. Profitez-en : essayez-en deux, avec *vos* questions et `mesurer.py`.

### Ce qui a changé en 2026 {#en-2026}

- **Des modèles hybrides.** Le cache de [Qwen3.5](https://huggingface.co/Qwen/Qwen3.5-35B-A3B) grandit quatre à cinq fois moins vite que celui de Qwen3.
- **La spéculation par blocs** : [DFlash](https://arxiv.org/abs/2602.06036), puis [DSpark](https://arxiv.org/abs/2607.05147).
- **La lecture et l'écriture dans deux centres de calcul différents.** [Prefill-as-a-Service](https://arxiv.org/abs/2604.15039) y parvient parce que les modèles hybrides ont de petits caches, faciles à envoyer.
- **FlashAttention, quatrième version**, [écrite pour les cartes Blackwell](https://arxiv.org/abs/2603.05451).
- **Zéro copie la nuit** : Kubernetes, le chef d'orchestre des serveurs, sait enfin [arrêter la dernière copie d'un service](https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/). C'est encore une version bêta. Il lui faut un vrai signal, comme la longueur de la file. Et il ne garde pas la première question pendant le démarrage : pour un assistant, une extension doit la mettre en attente.

### À vous {#a-vous-exploiter}

::: {.exercices}

<details class="fiche-question">
<summary><span>Une API facture 0,50 dollar le million de tokens, lus ou écrits. Une carte coûte 6 dollars de l'heure. À partir de quel débit la carte devient-elle rentable ?</span></summary>

6 dollars achètent 12 millions de tokens à l'API. La carte doit donc en traiter 12 millions par heure, soit 3 333 par seconde, **en moyenne sur toute l'heure**, nuit comprise. En dessous, l'API gagne. Et nous n'avons pas compté la personne qui surveille la carte.

</details>

<details class="fiche-question">
<summary><span>Le tableau de bord affiche « carte : 100 % ». Le débit est cinq fois sous ce que vous attendiez. Que regardez-vous ?</span></summary>

D'abord le nombre de conversations en cours. S'il est petit, la carte passe son temps à attendre sa mémoire : elle a l'air occupée, mais son calcul dort. Envoyez plus de demandes à la fois, et voyez si le débit suit. S'il est déjà grand, regardez du côté du processeur central : la découpe en tokens, ou la mise en forme des réponses, peuvent freiner toute la chaîne.

</details>

<details class="fiche-question">
<summary><span>Un test automatique compare la réponse du modèle à une réponse enregistrée, mot pour mot. Il passe depuis un mois, et échoue ce matin. Personne n'a rien changé. Est-ce une panne ?</span></summary>

Pas forcément. Une autre demande a pu partager le lot, ou le moteur a été mis à jour, et un arrondi a basculé. Relancez le test seul, plusieurs fois. S'il repasse, c'est le test qui est mal fait. Vérifiez plutôt ce qui compte : le bon nombre de jours, le bon nom de serre, le format attendu.

</details>

:::

**Dans le guide :** [Inference cost](https://handbook.modular.com/infrastructure-and-operations/build-and-maintenance-cost/), [Autoscaling and cold starts](https://handbook.modular.com/infrastructure-and-operations/fast-scaling/), [Observability](https://handbook.modular.com/infrastructure-and-operations/comprehensive-observability/), et [Deterministic inference](https://handbook.modular.com/model-interaction/deterministic-inference/).

[Et maintenant, à vous de jouer](#s-entrainer){.fiche-suite}

# S'entraîner {#onglet-entrainer}

## Du cours au métier {#s-entrainer}

Lire un cours donne l'impression de savoir. On sait vraiment quand on peut expliquer sans notes, calculer à la main, et reconnaître une panne à ses symptômes. Cet onglet sert à cela.

### Huit séances {#seances}

Une séance, un sujet. Ne passez à la suivante que si vous savez répondre, à voix haute et sans regarder, à la question de droite.

::: {.tableau-empile .est-seances}

| | Ce que vous faites | Vous devez savoir expliquer |
| :-- | :------------------------------------------------------ | :---------------------------------------- |
| **1** | Lisez [L'idée](#idee) et [Écrire](#ecrire). Lancez `moteur.py` avec et sans cache. | Pourquoi le premier mot tarde, puis pourquoi les autres se suivent à un rythme régulier |
| **2** | Lisez `moteur.py` en entier, la figure de l'attention à côté. Ajoutez la température. | Ce que contient le cache, et pourquoi les clés d'hier servent encore demain |
| **3** | Lisez [Mesurer](#mesurer). Lancez un serveur, puis `mesurer.py` à trois rythmes, jusqu'à ce que l'attente explose. | Pourquoi le débit monte encore quand le service est déjà mauvais |
| **4** | Lisez [Loger](#loger). Lancez `combien.py` sur trois modèles, et refaites-en un à la main. | Combien de conversations tiennent sur une carte, avec un crayon |
| **5** | Lisez [Partager](#partager). Dans `lots.py`, faites passer les questions courtes d'abord. | Ce que le lot continu fait gagner, et qui votre règle fait attendre |
| **6** | Lisez [Réutiliser](#reutiliser). Posez deux questions à votre serveur, puis recommencez avec l'heure en tête. | Dans quel ordre écrire une demande, et pourquoi |
| **7** | Lisez [Accélérer](#accelerer). Ajoutez la recopie à `moteur.py`, et mesurez α sur vos textes. | Pourquoi vérifier cinq tokens coûte bien moins que les écrire, et quand deviner fait perdre du temps |
| **8** | Lisez [Exploiter](#exploiter), puis faites le projet ci-dessous. | Ce que coûte une question, et ce qui vous ferait changer d'avis |

:::

Le guide a aussi ses outils à manipuler : [sa page d'accueil](https://handbook.modular.com/) en liste 24. Quatre accompagnent bien ces séances : le [pas-à-pas du décodage](https://handbook.modular.com/llm-inference-basics/how-does-llm-inference-work/) pour la deuxième, le [calculateur de mémoire](https://handbook.modular.com/getting-started/calculating-gpu-memory-for-llms/) pour la quatrième, le [simulateur de lots](https://handbook.modular.com/inference-optimization/static-dynamic-continuous-batching/) pour la cinquième, et le [calculateur de coût](https://handbook.modular.com/infrastructure-and-operations/build-and-maintenance-cost/) pour la dernière.

### Huit calculs à savoir faire à la main {#calculs}

Avec un crayon, sans relire l'onglet. Couvrez la colonne de droite, et recommencez jusqu'à ne plus vous tromper.

::: {.tableau-empile .est-calculs}

| Ce que l'on cherche | La formule | Un exemple du cours |
| :---------------------------- | :---------------------------------------- | :------------------------------ |
| [La durée d'une réponse](#mesurer) | premier token + (tokens − 1) × suivants | 1,2 + 249 × 0,04 = 11,2 secondes |
| [Les conversations en cours](#little) | demandes par seconde × durée moyenne d'une demande | 3 × 6 = 18 |
| [Le poids d'un modèle](#loger) | milliards de paramètres × bits ÷ 8 | 8,2 × 16 ÷ 8 = 16,4 Go |
| [La place d'un token](#loger) dans le cache | 2 × couches × têtes gardées × taille d'une tête × octets | 2 × 36 × 8 × 128 × 2 = 147 456 octets |
| [Les conversations qui tiennent](#loger) | (mémoire − marge − poids) ÷ cache d'une conversation | (80 − 8 − 16,4) ÷ 0,295 = 188 |
| [La vitesse maximale](#plafond), seul | débit de la mémoire ÷ taille du modèle | 3 350 ÷ 16,4 = 204 tokens par seconde |
| [Le gain de la spéculation](#gain) | (1 − α^γ+1^) ÷ (1 − α) ÷ (1 + γ × c) | 2,77 ÷ 1,4 = 1,98 |
| [Le prix du million](#exploiter) | prix de l'heure × 1 000 000 ÷ (tokens par seconde × 3 600) | 47,76 dollars, 10 000 par seconde : 1,33 dollar |

:::

### Le projet : une page pour le jardin {#projet}

Un dimanche de mai, le jardin attend 3 000 visiteurs, entre 10 et 18 heures. Chacun pose deux questions. Un quart des questions tombe dans la même heure. Chaque demande compte 1 445 tokens, dont 1 422 communs à tous : les consignes, et huit tokens de balises. La réponse en fait 60. La direction vous demande une page : quel modèle, sur quelle machine, à quel prix, et ce qu'il faut vérifier avant d'ouvrir.

Écrivez-la avant d'ouvrir la suite. Une page, avec vos calculs.

<details class="fiche-question est-seule">
<summary><span>Notre page, à comparer à la vôtre</span></summary>

**La charge.** 3 000 visiteurs, 6 000 questions. En moyenne, une question toutes les cinq secondes. Mais on dimensionne pour la pointe : 1 500 questions en une heure, soit 0,42 par seconde.

**L'objectif.** Un premier mot en moins de deux secondes, puis au moins cinq tokens par seconde, pour 99 visiteurs sur 100.

**Les conversations en cours.** À ce rythme, une réponse de 60 tokens prend 12 secondes, plus une seconde d'attente. Loi de Little : 0,42 × 13 = 5,4. Les arrivées se groupent : on en prévoit dix.

**La mémoire.** Dix conversations de 1 505 tokens, à 144 Kio par token : 2,2 Go, si elles ne partagent rien. Ajoutez 2,5 Go pour Qwen3-4B sur 4 bits. Une petite carte de 8 Go suffit. Une H100 en a dix fois plus.

**La vitesse.** À la pointe, il faut écrire 0,42 × 60 = 25 tokens par seconde. Dans notre objectif, nos quatre cœurs [n'en écrivent que 20](#partager), avec quatre conversations. Ils sont déjà débordés, avant même d'avoir lu une question. Il faut donc une carte. Une petite, comme la [GeForce RTX 5060](https://www.tomshardware.com/pc-components/gpus/nvidia-announces-geforce-rtx-5060-ti-and-rtx-5060-starting-at-usd379-and-usd299), livre 448 Go par seconde. À chaque passage, elle en parcourt 4,7 : les poids et les dix caches. Au mieux, cela fait 95 passages par seconde, et chacun écrit dix tokens. C'est plus de trente fois ce qu'il faut. Même loin de ce plafond, elle suffit.

**Le prix.** La journée représente 8,7 millions de tokens lus et 0,4 million de tokens écrits. À 0,50 dollar le million pour tous, une API coûte 4,5 dollars. Refaites le calcul avec les prix de la vôtre : un pour lire, un pour reprendre du cache, un pour écrire. Une H100 louée de 10 à 18 heures coûterait 48 dollars, dix fois plus que l'API, et elle s'ennuierait. La petite carte valait 299 dollars à sa sortie, en 2025. C'est le prix de 66 dimanches d'API, sans compter l'ordinateur autour, ni la personne qui s'en occupe.

**La décision.** Une API, avec un petit modèle ouvert. Si les questions n'ont pas le droit de sortir du jardin, le même modèle, sur une petite carte, sur place.

**Avant d'ouvrir.**

- Faites relire trente réponses par quelqu'un du jardin. Notre modèle ferme la grande serre deux heures trop tôt : aucune mesure de vitesse ne l'aurait montré.
- Lancez `mesurer.py` à 0,42 question par seconde, puis au double.
- Vérifiez que les consignes passent avant la question, que rien n'y change d'un visiteur à l'autre, et que les conversations partagent leur cache.
- Prévoyez la panne. Un panneau en papier fait très bien l'affaire.

**Ce qui nous ferait changer d'avis.** Dix fois plus de questions. Des conversations bien plus longues. Ou des données qui ne doivent pas sortir.

</details>

### Le guide, chapitre par chapitre {#chapitres}

Le guide fait 59 pages. Vous n'avez pas à tout lire, et surtout pas dans l'ordre.

::: {.tableau-empile .est-chapitres}

| Chapitre | Lisez d'abord | Le reste |
| :------------------------ | :---------------------------------------- | :---------------------------------------- |
| [Les bases](https://handbook.modular.com/llm-inference-basics/), 6 pages | Tout. C'est le socle de ce cours | |
| [L'optimisation](https://handbook.modular.com/inference-optimization/), 12 pages | Tout, dans l'ordre de nos onglets : les lots, PagedAttention, le préfixe, la spéculation | La séparation et les parallélismes, quand une carte ne suffira plus |
| [L'exploitation](https://handbook.modular.com/infrastructure-and-operations/), 9 pages | Le coût, le démarrage à froid, l'observation | Plusieurs nuages, plusieurs modèles : le jour où cela vous concerne |
| [Pour commencer](https://handbook.modular.com/getting-started/), 8 pages | Le calcul de la mémoire, le choix de la carte | Le choix du modèle et du moteur, quand vous aurez à choisir |
| [Préparer un modèle](https://handbook.modular.com/model-preparation/), 4 pages | La quantification | La distillation et le réglage fin (*fine-tuning*), si aucun modèle existant ne suffit |
| [Parler à un modèle](https://handbook.modular.com/model-interaction/), 10 pages | Les réglages, les réponses au format imposé | Les outils, MCP et les agents : nos notions [Appel d'outils](/notions/appel-d-outils.md), [MCP](/notions/mcp.md) et [Harness d'agent](/notions/harness-d-agent.md) vont plus loin |
| [Les noyaux](https://handbook.modular.com/kernel-optimization/), 9 pages | FlashAttention, puis l'architecture d'une carte | Les outils, si vous écrivez des noyaux un jour |

:::

### Vrai ou faux ? {#vrai-faux}

Répondez, puis justifiez en une phrase. C'est la justification qui compte.

::: {.exercices}

<details class="fiche-question">
<summary><span>Avec le cache KV, écrire un token prend toujours le même temps, quelle que soit la longueur du texte.</span></summary>

**Faux.** Il ne faut plus recalculer les anciens tokens, mais il faut toujours aller les chercher dans la mémoire. Étendez Qwen3-8B à 128 000 tokens : son cache pèse 18,9 Go, plus que ses poids. La mémoire a alors deux fois plus à livrer à chaque token, et la vitesse est divisée par deux.

</details>

<details class="fiche-question">
<summary><span>Réduire les poids de 16 à 4 bits permet de tenir plus de conversations à la fois.</span></summary>

**Vrai**, mais indirectement. Le cache de chaque conversation ne change pas. C'est la place libérée par les poids qui en accueille d'autres.

</details>

<details class="fiche-question">
<summary><span>Deux questions qui veulent dire la même chose partagent leur cache.</span></summary>

**Faux.** Seuls comptent les tokens, dans l'ordre, depuis le début. Le sens n'y est pour rien.

</details>

<details class="fiche-question">
<summary><span>Avec deux fois plus de cartes, chaque réponse arrive deux fois plus vite.</span></summary>

**Faux.** Si vous copiez le modèle, vous servez deux fois plus de monde, chacun à la même vitesse. Si vous coupez ses couches, chaque réponse va plus vite, mais moins de deux fois : les cartes passent du temps à se parler.

</details>

<details class="fiche-question">
<summary><span>Le décodage spéculatif donne un texte un peu moins bon, puisqu'un petit modèle y participe.</span></summary>

**Faux.** Le gros modèle contrôle chaque token. Un mauvais brouillon fait perdre du temps, jamais de la qualité.

</details>

<details class="fiche-question">
<summary><span>Un mélange d'experts de 35 milliards de paramètres, dont 3 milliards actifs, a besoin de la mémoire d'un modèle de 3 milliards.</span></summary>

**Faux.** Il faut loger les 35 milliards, car on ne sait pas à l'avance quels experts serviront. Il n'en *lit* que 3 par token : il a la vitesse d'un petit, et l'encombrement d'un gros.

</details>

:::

### Six pannes à diagnostiquer {#pannes}

Les chiffres sont inventés, les pannes non. Pour chacune, trouvez la cause, puis le premier geste.

::: {.exercices}

<details class="fiche-question">
<summary><span>Aux heures de pointe, le P99 du premier token passe de 0,4 à 14 secondes. Le rythme d'écriture ne bouge pas. 64 demandes en cours, 40 en attente. Cache KV occupé : 35 %.</span></summary>

**Une file d'attente, mais pas faute de place.** Il reste 65 % de la mémoire. Le moteur est réglé pour accepter 64 conversations, pas une de plus. Relevez cette limite, puis surveillez le rythme d'écriture : c'est lui qui vous dira quand s'arrêter. Louer une carte serait ici de l'argent perdu.

</details>

<details class="fiche-question">
<summary><span>Depuis mardi matin, le premier token met six fois plus de temps, à toute heure. Le nombre de visiteurs n'a pas changé. La part du préfixe réutilisée est passée de 85 % à 2 %.</span></summary>

**Quelqu'un a touché au début du texte.** Une date, un nom de version, une liste d'outils dans un autre ordre. Comparez les tokens d'une demande de lundi à ceux d'une demande de mardi, et cherchez le premier qui diffère. Tout ce qui le suit est relu à chaque fois.

</details>

<details class="fiche-question">
<summary><span>Le texte s'affiche bien, sauf par moments : il se fige une ou deux secondes, puis repart. Médiane entre deux tokens : 35 millisecondes. P99 : 1,8 seconde. Certains visiteurs envoient des documents de 30 000 tokens.</span></summary>

**Les longues lectures gèlent les autres.** La médiane ne le montre pas, le P99 si. Coupez la lecture en tranches plus petites, si votre moteur ne le fait pas déjà. Si cela ne suffit pas, envoyez les longs documents vers une machine à part.

</details>

<details class="fiche-question">
<summary><span>Les conversations s'allongent de semaine en semaine. Le débit a baissé de moitié. Cache KV occupé : 100 %. Préemptions : 40 par minute.</span></summary>

**La mémoire déborde.** Le moteur met des conversations de côté, puis les relit en entier. Il travaille beaucoup, pour rien. Acceptez moins de conversations à la fois : le débit *remontera*. Ensuite seulement, réduisez le cache (moins de bits, passé résumé) ou ajoutez de la mémoire.

</details>

<details class="fiche-question">
<summary><span>Vous activez le décodage spéculatif. La nuit, chaque réponse va 1,8 fois plus vite. À midi, le débit total baisse de 20 %.</span></summary>

**À midi, le calcul n'était plus libre.** Les grands lots l'occupaient déjà. Les tokens proposés pour rien prennent la place de tokens utiles. Limitez la spéculation aux moments où le lot est petit. Plusieurs moteurs savent le faire seuls.

</details>

<details class="fiche-question">
<summary><span>Chaque lundi à 9 heures, les premiers visiteurs attendent quatre minutes. À 9 h 10, tout va bien.</span></summary>

**Un démarrage à froid.** Le service s'est éteint pendant le week-end. Au premier visiteur, il faut trouver une carte, charger les poids et préparer le moteur. Vous connaissez l'heure d'ouverture : allumez une machine à 8 h 45.

</details>

:::

### Ce que le guide dit trop vite {#trop-vite}

Le guide est bon, et ces points n'enlèvent rien à sa valeur. Mais ils vous feraient trébucher. Tous ont été vérifiés à la source, le 31 décembre 2026.

- **La puissance d'une H100.** [Une page](https://handbook.modular.com/model-preparation/llm-quantization/) annonce 1 979 TFLOPS sur 16 bits et 3 958 sur 8 bits. Ces nombres supposent que la moitié des poids sont nuls et peuvent être sautés : c'est la note en bas de [la fiche de NVIDIA](https://www.nvidia.com/en-us/data-center/h100/). Pour un modèle ordinaire, divisez par deux. Le guide conseille pourtant, [ailleurs](https://handbook.modular.com/getting-started/choosing-the-right-gpu/), de se méfier des astérisques.
- **Une seule phase à la fois.** [La page sur la séparation](https://handbook.modular.com/inference-optimization/prefill-decode-disaggregation/) dit qu'une carte ne peut pas lire et écrire en même temps. Avec la [lecture par tranches](#tranches), elle le fait, et le guide l'explique lui-même ailleurs.
- **Le cache et la quantification.** [La page sur la quantification](https://handbook.modular.com/model-preparation/llm-quantization/) dit que réduire les poids ne réduit pas le cache, puis que si. [C'est non](#reduire).
- **« 35B-A3B ».** Ce sont des milliards de paramètres, [pas des nombres d'experts](#a-vous-loger).
- **Une sortie « identique ».** Le décodage spéculatif garde le texte à température 0, aux arrondis près. Sinon, il garde [les chances](#accelerer).
- **τ, les tokens « acceptés ».** La formule compte aussi [celui du gros modèle](#gain).
- **Deux formules de mesure.** [La page sur les mesures](https://handbook.modular.com/llm-inference-basics/llm-inference-metrics/) divise par T1 − T2, donc par un nombre négatif si T1 est le début. Elle divise aussi la somme des intervalles par le nombre de tokens. Il y a un intervalle de moins que de tokens.
- **Ollama et GenAI-Perf.** [Le premier](#moteurs) sait servir plusieurs demandes. [Le second](#mesurer-foule) n'est plus développé.
- **Ce qui manque.** [La loi de Little](#little), et trois de [nos cinq pièges](#mesurer-foule) : attendre la réponse avant d'envoyer la question suivante, reposer la même question, oublier les erreurs.

### Le lexique {#lexique}

Vous lirez surtout en anglais. Voici les mots qui reviennent partout.

::: {.tableau-serre}

| En anglais | En français | Ce que c'est |
| :-------------------- | :-------------------- | :------------------------------------------------ |
| *prefill* | lecture | Le passage qui lit toute la question d'un coup |
| *decode* | écriture | Les passages qui écrivent, un token à la fois |
| *chat template* | gabarit | Les balises qui disent qui parle |
| *KV cache* | cache KV | Les clés et valeurs déjà calculées |
| *attention sink* | puits d'attention | Le premier token, où se dépose l'attention qui n'a rien à chercher |
| *GQA*, *MLA* | clés partagées, clés résumées | Deux façons de garder moins de nombres par token |
| *TTFT* | premier token | De l'envoi au premier token |
| *ITL*, *TPOT* | rythme | Une pause entre deux tokens, et la moyenne de ces pauses |
| *throughput* | débit | Les tokens écrits par seconde, tous visiteurs réunis |
| *goodput*, *SLO* | débit utile, objectif | Les demandes servies dans l'objectif fixé |
| *memory-bound* | freiné par la mémoire | Le calcul attend les nombres |
| *compute-bound* | freiné par le calcul | Les nombres attendent le calcul |
| *batch* | lot | Les demandes traitées au même passage |
| *continuous batching* | lot continu | On entre et on sort à chaque passage |
| *chunked prefill* | lecture par tranches | Une longue question coupée en morceaux |
| *paged attention* | attention par pages | Le cache rangé par petits blocs, donnés à la demande |
| *preemption* | préemption | Une conversation mise de côté, faute de mémoire |
| *prefix caching* | cache de préfixe | Le début commun, lu une seule fois |
| *offloading* | dépôt ailleurs | Le cache rangé hors de la carte |
| *constrained decoding* | décodage contraint | Interdire les tokens qui casseraient le format |
| *speculative decoding* | décodage spéculatif | Un petit modèle propose, le gros vérifie |
| *draft*, *target* | brouillon, cible | Le petit modèle, le gros |
| *acceptance rate* | taux d'acceptation, α | La chance qu'une proposition soit gardée, si les précédentes l'ont été |
| *disaggregation* | séparation | Lire et écrire sur des machines différentes |
| *replica* | copie | Un modèle entier de plus, à côté du premier |
| *sharding* | découpe | Un modèle réparti sur plusieurs cartes |
| *kernel* | noyau | Un petit programme exécuté par la carte |
| *HBM* | mémoire de la carte | Grande à côté des autres mémoires de la carte, petite à côté des modèles |
| *cold start* | démarrage à froid | Le délai avant qu'une machine neuve ne réponde |
| *scale to zero* | zéro copie | Plus aucune copie en marche quand personne ne demande rien |
| *quantization* | quantification | Moins de bits par nombre |
| *safetensors*, *GGUF* | formats de fichier | Deux façons de ranger les poids : la première partout, la seconde pour llama.cpp |
| *MoE* | mélange d'experts | Un gros modèle dont une petite part sert à chaque token |

:::

### Pour aller plus loin {#sources}

Quand le cours vous paraîtra simple, lisez les textes d'origine. Dans cet ordre.

1. [How to Scale Your Model](https://jax-ml.github.io/scaling-book/), pour calculer la vitesse d'un modèle sur n'importe quelle machine. Le premier chapitre suffit pour commencer.
2. [Orca](https://www.usenix.org/conference/osdi22/presentation/yu) (2022), puis [PagedAttention](https://arxiv.org/abs/2309.06180) (2023) : les deux idées sur lesquelles reposent tous les moteurs.
3. [SARATHI](https://arxiv.org/abs/2308.16369) (2023), puis [Sarathi-Serve](https://arxiv.org/abs/2403.02310) (2024), sur les tranches.
4. [Le décodage spéculatif](https://arxiv.org/abs/2211.17192) (2022). La démonstration tient en une page.
5. [DistServe](https://arxiv.org/abs/2401.09670) (2024), pour la séparation et le débit utile.
6. [FlashAttention](https://arxiv.org/abs/2205.14135) (2022), pour comprendre une carte graphique.
7. [Pourquoi deux réponses diffèrent](https://thinkingmachines.ai/blog/defeating-nondeterminism-in-llm-inference/) (2025), une enquête qui se lit comme un roman policier.

Et dans ce carnet : [SLM](/notions/slm.md), sur le choix d'un petit modèle, [Harness d'agent](/notions/harness-d-agent.md), sur le programme qui entoure le modèle, et [Appel d'outils](/notions/appel-d-outils.md), sur ce qu'il sait faire.

:::::

::::::

```{=html}
<script src="pas-a-pas.js" defer></script>
```
