---
title: "Harness d'agent"
subtitle: "Le programme qui entoure un modèle de langue et en fait un agent"
date: 2026-12-24
page-layout: full
toc: false
tbl-colwidths: true
resources:
  - pas-a-pas.js
---

:::::: {.fiche}

*Ce cours explique ce qu'est un harness d'agent, ce qu'il fait à chaque tour, et comment en choisir un. Il part de [A Visual Guide to Agent Harnesses](https://newsletter.maartengrootendorst.com/p/a-visual-guide-to-agent-harnesses), l'article de Maarten Grootendorst qui compare cinq harness libres, [repéré dans la veille](/veille/index.qmd#lien-newsletter-maartengrootendorst-com-p-a-visual-guide-to-agent-harnesses). Nous avons relu le code des cinq projets pour vérifier les mécanismes qu'il décrit, puis écrit notre propre harness et enregistré ce qu'il fait avec un petit modèle.*

> **En bref.** Un modèle de langue lit un texte et écrit la suite, rien d'autre. Le *harness* fait le reste : il prépare ce texte, exécute les outils, garde l'historique et pose les limites. Dans notre essai, le même modèle répond à côté quand il est seul ; avec un harness, il ouvre les bons fichiers, corrige son erreur et trouve la réponse. Et il suffit de lui donner un meilleur outil pour qu'il aille six fois plus vite.

::::: {.panel-tabset .fiche-onglets}

# L'idée

## Un modèle écrit, un harness agit {#idee}

> **Définition.** Un *harness* (« harnais » en anglais) est le programme qui entoure un modèle de langue. Il prépare ce que le modèle lit, exécute ce qu'il demande, garde la trace de l'échange et fixe les limites. Un modèle et son harness forment un *agent*.

Un modèle de langue n'a ni mains ni mémoire. Il reçoit un texte, écrit la suite, et oublie tout : deux appels qui se suivent ne se connaissent pas. Il ne peut donc ni ouvrir un fichier, ni lancer un calcul, ni se rappeler votre question précédente. Il peut seulement *écrire* qu'il voudrait le faire. À un autre programme de le lire, d'agir, et de lui raconter la suite.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Le même modèle, la même question, deux réponses</strong> Qwen3.5-4B, un petit modèle de quatre milliards de paramètres, seul puis dans un harness. Les phrases citées sont les siennes.</figcaption>
<div class="skill-carte">
<div class="duel">
<p class="duel-question">Quelle serre est la plus chaude en moyenne&#8239;?</p>
<div class="duel-camp">
<p class="duel-nom">Seul <span>la question, rien d’autre</span></p>
<blockquote data-pas="2-">[…] le record mondial est détenu par une serre située en <b>Chine</b>.</blockquote>
<blockquote data-pas="2-">En 2022, une serre expérimentale en Chine a atteint une température de <b>53,8&nbsp;°C</b> […]</blockquote>
<p class="duel-verdict est-faux" data-pas="2-">À côté, et sans source</p>
</div>
<div class="duel-camp">
<p class="duel-nom">Dans un harness <span>la question, une consigne, quatre outils</span></p>
<ul class="duel-appels">
<li data-pas="3-"><code>lister()</code> <span>trois fichiers</span></li>
<li data-pas="3-"><code>lire()</code> <span>trois relevés</span></li>
<li data-pas="4-"><code>calculer()</code> <span>trois moyennes</span></li>
</ul>
<blockquote data-pas="5-">La serre des orchidées est la plus chaude en moyenne, avec une température de <b>29,57°C</b>.</blockquote>
<p class="duel-verdict est-juste" data-pas="5-">Exact</p>
</div>
</div>
<ol class="pas-textes">
<li>Un dossier contient les relevés d’une semaine dans trois serres&nbsp;: cactus, fougères, orchidées. La même question est posée deux fois au même modèle.</li>
<li><b>Seul, il n’a que la question.</b> Il ne voit pas le dossier, et il ne le dit pas. Il parle d’une serre en Chine, avec aplomb et sans rapport.</li>
<li><b>Dans un harness, il apprend aussi quels outils existent.</b> Il demande la liste des fichiers, puis leur contenu. Le harness les lui donne.</li>
<li><b>Il confie les moyennes à un outil</b> au lieu de les faire de tête, ce qu’un modèle de langue réussit mal.</li>
<li><b>Il répond d’après les fichiers.</b> Le modèle n’a pas changé d’un octet. Seul a changé ce qu’on lui a donné à lire, et ce qu’on a fait à sa demande.</li>
</ol>
</div>
<p class="skill-note">Une question, un modèle, un essai à température 0&nbsp;: la figure illustre une différence, elle ne la mesure pas.</p>
</figure>
```

### Quatre rôles autour du modèle

Les harness diffèrent par leur taille et leurs habitudes, mais leur travail se range toujours sous quatre rôles. Chacun a son onglet. Pour les retrouver dans un projet à vous, la [séance 3 bis](/cours/seance-03bis-cours.md#chapitre-2) donne une méthode : prenez une action, et demandez ce qui la déclenche, ce qui peut l'empêcher et ce qu'il en restera.

```{=html}
<figure class="skill-figure">
<figcaption><strong>Ce que le harness fait, et que le modèle ne fait pas</strong> Le modèle lit et écrit. Tout ce qui l’entoure est du code ordinaire.</figcaption>
<nav class="skill-carte anatomie" aria-label="Les quatre rôles du harness">
<p class="anatomie-coeur"><strong>Le modèle</strong> <span>lit un texte, écrit la suite</span></p>
<ul>
<li><a href="#boucle"><strong>La boucle</strong> <span>Appeler le modèle, exécuter ce qu’il demande, recommencer.</span></a></li>
<li><a href="#contexte"><strong>Le contexte</strong> <span>Choisir ce qu’il lit, et résumer quand la place manque.</span></a></li>
<li><a href="#outils"><strong>Les outils</strong> <span>Lui donner des moyens d’agir, et dire non quand il le faut.</span></a></li>
<li><a href="#memoire"><strong>La mémoire</strong> <span>Garder ce qui doit survivre à la conversation.</span></a></li>
</ul>
</nav>
</figure>
```

### À ne pas confondre

| Mot | Ce que c'est | Par exemple |
| :------------ | :------------------------------ | :---------------- |
| modèle | les paramètres qui calculent la suite d'un texte | Qwen3.5-4B |
| moteur | le programme qui fait tourner le modèle sur une machine | llama.cpp |
| harness | le programme qui appelle le modèle en boucle et agit pour lui | Pi, OpenCode |
| bibliothèque d'agents | des briques pour écrire son propre harness | [LangGraph](/notions/langgraph.md) |
| skill | un mode d'emploi que le harness fait lire au bon moment | [wisdom](/notions/skill-d-agent.md) |

L'auteur pense que le harness pèse sans doute autant que le modèle sur ce qu'un agent sait faire. C'est un avis, pas une mesure. Notre essai va dans son sens, sur un cas minuscule : sans toucher au modèle, [un meilleur outil](#trois-jeux) divise la durée par six.

> **À retenir.** Le modèle propose, le harness dispose. Tout ce qu'un agent *fait*, c'est du code ordinaire qui le fait.

[La boucle](#boucle){.fiche-suite}

# La boucle

## Raisonner, agir, observer, recommencer {#boucle}

La boucle vient de ReAct (*reasoning and acting*), une méthode décrite en 2022 par [Yao et ses coauteurs](https://arxiv.org/abs/2210.03629). Le modèle raisonne et écrit une action ; le harness l'exécute ; le modèle lit le résultat et reprend. Il s'arrête quand il répond sans rien demander. En Python, cela tient en neuf lignes :

```python
def boucle(question):
    messages = [CONSIGNE, question]
    for tour in range(TOURS_MAX):
        message = demander(messages)         # il relit tout, puis écrit
        messages.append(message)
        if not message.get("tool_calls"):    # plus rien à demander : fini
            return message["content"]
        for appel in message["tool_calls"]:  # sinon, le harness agit
            messages.append(executer(appel)) # et note le résultat
```

La voici au travail. Rien n'est simulé : c'est l'enregistrement de [notre harness](#essayer), avec le petit modèle de la première figure.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Cinq tours, dix appels d’outils, une erreur corrigée</strong> D’un côté, qui parle à qui. De l’autre, l’échange que garde le harness, avec le poids de chaque message en tokens.</figcaption>
<div class="skill-carte boucle">
<div class="boucle-scene" aria-hidden="true">
<p class="est-actif boucle-qui est-vous" data-actif="1 11"><svg viewBox="0 0 24 24"><circle cx="12" cy="8" r="3.6"/><path d="M5 20c.7-4.200 3.300-6.300 7-6.300s6.300 2.100 7 6.300"/></svg>Vous</p>
<p class="boucle-qui est-modele" data-actif="2 4 6 8 10"><svg viewBox="0 0 24 24"><path d="M4.500 6.500h15M4.500 12h9M4.500 17.500h5.500M14 14.500v6M12.500 14.500h3M12.500 20.500h3"/></svg>Modèle</p>
<p class="boucle-qui est-harness"><svg viewBox="0 0 24 24"><path d="M19.500 12a7.500 7.500 0 1 1-2.300-5.400"/><path d="M20 3.500v4.300h-4.300"/></svg>Harness</p>
<p class="boucle-qui est-outils" data-actif="3 5 7 9"><svg viewBox="0 0 24 24"><rect x="3.500" y="5" width="17" height="14" rx="3"/><path d="m7.500 9.500 3 2.500-3 2.500M13 15h3.500"/></svg>Outils</p>
<p class="boucle-tour" data-pas="2-"><span>Tour</span> <b data-valeurs="1 1 1 2 2 3 3 4 4 5 5">5</b></p>
<ul class="boucle-fleches">
<li class="est-haut" data-pas="1"><span>la question</span></li>
<li class="est-haut est-retour" data-pas="11"><span>la réponse</span></li>
<li class="vers-modele" data-pas="2"><span>505 <i>tokens</i></span></li><li class="du-modele" data-pas="2"><span>1&nbsp;appel</span></li>
<li class="vers-outils" data-pas="3"><span>1&nbsp;appel</span></li><li class="des-outils" data-pas="3"><span>3&nbsp;noms</span></li>
<li class="vers-modele" data-pas="4"><span>550 <i>tokens</i></span></li><li class="du-modele" data-pas="4"><span>3&nbsp;appels</span></li>
<li class="vers-outils" data-pas="5"><span>3&nbsp;appels</span></li><li class="des-outils" data-pas="5"><span>3&nbsp;relevés</span></li>
<li class="vers-modele" data-pas="6"><span>841 <i>tokens</i></span></li><li class="du-modele" data-pas="6"><span>3&nbsp;calculs</span></li>
<li class="vers-outils" data-pas="7"><span>3&nbsp;calculs</span></li><li class="des-outils est-refus" data-pas="7"><span>3&nbsp;erreurs</span></li>
<li class="vers-modele" data-pas="8"><span>1&#8239;138 <i>tokens</i></span></li><li class="du-modele" data-pas="8"><span>3&nbsp;calculs</span></li>
<li class="vers-outils" data-pas="9"><span>3&nbsp;calculs</span></li><li class="des-outils" data-pas="9"><span>3&nbsp;nombres</span></li>
<li class="vers-modele" data-pas="10"><span>1&#8239;394 <i>tokens</i></span></li><li class="du-modele" data-pas="10"><span>1&nbsp;phrase</span></li>
</ul>
</div>
<div class="boucle-jauge">
<p><b data-valeurs="0 505 505 550 550 841 841 1138 1138 1394 1394">1&#8239;394</b> tokens envoyés, dont <b data-valeurs="0 505 505 32 32 205 205 85 85 44 44">44</b> nouveaux</p>
<div class="boucle-barre" aria-hidden="true"><i class="est-su" data-valeurs="0 0 0 518 518 636 636 1053 1053 1350 1350" style="--v: 1350"></i><i class="est-lu" data-valeurs="0 505 505 32 32 205 205 85 85 44 44" style="--v: 44"></i></div>
<ul class="skill-legende"><li class="est-lu">nouveau pour le moteur</li><li class="est-su">repris du cache</li></ul>
</div>
<ol class="boucle-echange">
<li class="de-vous" data-pas="1-" data-lu="2" data-su="4 6 8 10"><span>consigne, quatre outils, question</span> <b>505</b></li>
<li class="du-modele" data-pas="2-" data-su="4 6 8 10"><code>lister()</code> <b>14</b></li>
<li class="des-outils" data-pas="3-" data-lu="4" data-su="6 8 10"><span>cactus, fougères, orchidées</span> <b>31</b></li>
<li class="du-modele" data-pas="4-" data-su="6 8 10"><code>lire("cactus.csv")</code> <i>× 3</i> <b>87</b></li>
<li class="des-outils" data-pas="5-" data-lu="6" data-su="8 10"><span>trois relevés de sept jours</span> <b>204</b></li>
<li class="du-modele" data-pas="6-" data-su="8 10"><code>calculer("(27,5 + 29,0…")</code> <i>× 3</i> <b>213</b></li>
<li class="des-outils est-refus" data-pas="7-" data-lu="8" data-su="10"><span>Erreur&nbsp;: […] avec un point pour les décimales ×&nbsp;3</span> <b>84</b></li>
<li class="du-modele" data-pas="8-" data-su="10"><code>calculer("(27.5 + 29.0…")</code> <i>× 3</i> <b>213</b></li>
<li class="des-outils" data-pas="9-" data-lu="10"><span>29.0, 22.071&nbsp;et 29.571</span> <b>43</b></li>
<li class="du-modele" data-pas="10-"><span>La serre des orchidées est la plus chaude…</span> <b>26</b></li>
</ol>
<ol class="pas-textes">
<li><b>Vous posez la question.</b> Le harness la range après une consigne et la description de quatre outils. C’est tout ce que le modèle saura du dossier.</li>
<li><b>Tour 1.</b> Le modèle lit 505&nbsp;tokens et écrit un appel, <code>lister()</code>. Il n’a rien exécuté&nbsp;: il a écrit le nom d’un outil.</li>
<li><b>Le harness agit.</b> Il liste le dossier, puis ajoute le résultat à l’échange&nbsp;: trois noms de fichiers.</li>
<li><b>Tour 2.</b> Le modèle a tout oublié&nbsp;: le harness lui renvoie l’échange depuis le début. Il demande alors les trois fichiers d’un coup.</li>
<li><b>Les trois lectures partent ensemble.</b> Leurs résultats, 204&nbsp;tokens, s’ajoutent à la suite. L’échange ne fait que grandir.</li>
<li><b>Tour 3.</b> Le modèle confie les trois moyennes à l’outil <code>calculer</code>. Il recopie les virgules des fichiers français.</li>
<li><b>L’outil refuse&nbsp;: il lui faut un point.</b> Son message dit quoi changer. Pour le harness, une erreur est un résultat comme un autre, qu’il ajoute à l’échange.</li>
<li><b>Tour 4.</b> Le modèle lit les trois erreurs et récrit ses trois calculs avec des points. Personne ne l’a aidé.</li>
<li><b>Les calculs passent.</b> 29,0&nbsp;degrés pour les cactus, 22,071&nbsp;pour les fougères, 29,571&nbsp;pour les orchidées.</li>
<li><b>Tour 5.</b> Le modèle répond par une phrase et n’appelle plus d’outil. C’est le signal de fin.</li>
<li><b>Le harness sort de la boucle</b> et vous rend la réponse&nbsp;: «&nbsp;La serre des orchidées est la plus chaude en moyenne, avec une température de 29,57°C.&nbsp;»</li>
</ol>
</div>
<p class="skill-note">Enregistré le 24&nbsp;décembre 2026&nbsp;avec Qwen3.5-4B en 4&nbsp;bits et llama.cpp (version b13636), à température 0&nbsp;et sans raisonnement préalable.</p>
</figure>
```

### Ce qu'il faut y voir

1. **Le modèle n'exécute rien.** Il écrit `lire("cactus.csv")` comme il écrirait une phrase. C'est le harness qui ouvre le fichier, ou qui refuse.
2. **Tout repart à chaque tour.** Le modèle a reçu 4 428 tokens en cinq envois, pour un échange qui n'en compte que 1 420. Le moteur n'en a relu que 871, parce qu'il garde le calcul du début : c'est [le cache](/notions/slm.md#ne-pas-relire-le-cache).
3. **Une erreur est une information.** « Avec un point pour les décimales » suffit au modèle pour se corriger. « Erreur 22 » ne lui aurait rien appris. Soignez vos messages d'erreur : ici, c'est le modèle qui les lit.
4. **Il faut une fin.** La boucle s'arrête quand le modèle n'appelle plus d'outil. S'il n'en finit pas, c'est au harness de couper : douze tours au plus, dans notre script.

> **Attention.** Un petit modèle peut tourner en rond. Quand nous lui avons demandé « Range les serres dans classement.md. », sans dire dans quel ordre, le nôtre a listé le dossier cinq fois de suite, puis a renoncé. Compter les tours ne suffit pas toujours : un bon harness repère aussi l'appel identique au précédent.

### Parler pendant qu'il travaille

Vous voyez l'agent partir dans la mauvaise direction. Faut-il l'interrompre ? Pi propose deux gestes plus doux. Un message d'*orientation* (*steering*) se glisse dans l'échange juste avant le prochain appel au modèle : il corrige la route. Un message de *suite* (*follow-up*) attend la fin du travail : il donne la tâche d'après. Les deux sont possibles parce que l'échange n'est qu'une liste, et que le harness y ajoute ce qu'il veut entre deux tours.

> **À retenir.** Un agent est un modèle appelé en boucle, à qui l'on relit tout l'échange à chaque tour.

[Le contexte](#contexte){.fiche-suite}

# Le contexte

## La place est comptée {#contexte}

> **Définition.** Le *contexte* est tout ce que le modèle lit avant d'écrire : la consigne, la description des outils, puis l'échange. Il doit tenir dans la *fenêtre* du modèle, sa taille maximale, comptée en tokens.

### Avant même votre question

Un harness parle au modèle avant vous. Il lui dit comment travailler et quels outils existent. D'après les relevés de Maarten Grootendorst, ce préambule pèse de 400 à 14 200 tokens selon le programme.

```{=html}
<figure class="skill-figure" data-film="course">
<figcaption><strong>Combien de temps avant le premier mot&#8239;?</strong> Ce que chaque harness fait lire au modèle avant votre question. Toutes les barres avancent à la même vitesse, celle du modèle choisi.</figcaption>
<div class="skill-carte course">
<div class="course-tete">
<fieldset class="pas-choix">
<legend>Taille du modèle</legend>
<label><input type="radio" name="depart" value="530"><span>0.8B</span></label>
<label><input type="radio" name="depart" value="260"><span>2B</span></label>
<label><input type="radio" name="depart" value="100" checked><span>4B</span></label>
<label><input type="radio" name="depart" value="45"><span>9B</span></label>
</fieldset>
<p class="course-cadran"><span>Temps de lecture</span> <strong class="course-horloge">2&nbsp;min 22&nbsp;s</strong></p>
</div>
<ul class="skill-legende"><li class="est-consigne">consigne et fichiers de départ</li><li class="est-outils">description des outils</li></ul>
<ol class="course-pistes" data-echelle="15000" data-acceleration="14" style="--t: 0.9467; --repere: 54.61%">
<li data-total="400"><b>TinyAgent</b> <span class="course-piste"><i class="est-consigne" style="--v: 1.33%"></i><i class="est-outils" style="--v: 1.33%"></i></span> <span class="course-temps">4&nbsp;s</span></li>
<li data-total="1400"><b>Pi</b> <span class="course-piste"><i class="est-consigne" style="--v: 4.67%"></i><i class="est-outils" style="--v: 4.67%"></i></span> <span class="course-temps">14&nbsp;s</span></li>
<li data-total="5400"><b>OpenCode</b> <span class="course-piste"><i class="est-consigne" style="--v: 14%"></i><i class="est-outils" style="--v: 22%"></i></span> <span class="course-temps">54&nbsp;s</span></li>
<li data-total="13900"><b>Hermes</b> <span class="course-piste"><i class="est-consigne" style="--v: 26.67%"></i><i class="est-outils" style="--v: 66%"></i></span> <span class="course-temps">2&nbsp;min 19&nbsp;s</span></li>
<li data-total="14200"><b>OpenClaw</b> <span class="course-piste"><i class="est-consigne" style="--v: 70%"></i><i class="est-outils" style="--v: 24.67%"></i></span> <span class="course-temps">2&nbsp;min 22&nbsp;s</span></li>
</ol>
<ul class="course-axe" aria-hidden="true"><li>0</li><li>5&#8239;000</li><li>10&#8239;000</li><li>15&#8239;000 <i>tokens</i></li></ul>
<p class="course-repere">Trait pointillé&nbsp;: 8&#8239;192&nbsp;tokens, une fenêtre courante sur un ordinateur sans carte graphique. Hermes et OpenClaw n’y entrent même pas.</p>
</div>
<p class="skill-note">Tokens relevés par Maarten Grootendorst&#8239;; pour TinyAgent et Pi, le partage entre consigne et outils est approché. Vitesses de lecture mesurées dans le <a href="slm.html#la-vitesse">cours sur les SLM</a>. La vitesse est supposée constante&#8239;; sur notre machine, elle baisse d’un cinquième entre 350&nbsp;et 11&#8239;700&nbsp;tokens. L’animation est accélérée 14&nbsp;fois.</p>
</figure>
```

Hermes paie surtout ses outils : 21 descriptions, 9 900 tokens, soit 470 par outil. OpenClaw paie surtout ses fichiers de départ, qui décrivent l'agent et la personne qu'il sert. Pi tient en 1 400 tokens parce qu'il n'a que quatre outils, et qu'il laisse le terminal faire le reste.

Avec un grand modèle en ligne, cette lecture se remarque à peine. Avec un petit modèle sur votre ordinateur, elle décide de tout. Heureusement, elle n'a lieu qu'une fois : tant que le début du texte reste le même, le moteur le garde en cache.

> **Attention.** Le cache exige un début identique, au token près. Une heure affichée dans la consigne, des outils listés dans un autre ordre, et tout est à relire. Le cours [Inférence](/notions/inference.md#reutiliser) montre pourquoi.

### Quand la fenêtre se remplit

Un fichier lu, un résultat, une réponse : chaque tour allonge l'échange. Avant qu'il ne déborde, le harness procède à la *compaction* : il demande au modèle de résumer l'ancien, et ne garde tels quels que les derniers messages.

```{=html}
<figure class="skill-figure" data-film="fenetre">
<figcaption><strong>La fenêtre se remplit, puis se vide d’un coup</strong> Soixante tours dans une fenêtre de 200&#8239;000&nbsp;tokens. Une barre par tour, haute comme l’échange envoyé ce tour-là. Choisissez un harness&nbsp;: TinyAgent est le seul à ne jamais résumer.</figcaption>
<div class="skill-carte fenetre">
<fieldset class="pas-choix">
<legend>Harness</legend>
<label><input type="radio" name="fenetre" data-nom="TinyAgent" data-debut="400"><span>TinyAgent</span></label>
<label><input type="radio" name="fenetre" data-nom="Pi" data-debut="1400" data-seuil="183616" data-garde="20000" checked><span>Pi</span></label>
<label><input type="radio" name="fenetre" data-nom="OpenCode" data-debut="5400" data-seuil="180000" data-garde="15000"><span>OpenCode</span></label>
<label><input type="radio" name="fenetre" data-nom="Hermes" data-debut="13900" data-seuil="150000" data-garde="10000"><span>Hermes</span></label>
<label><input type="radio" name="fenetre" data-nom="OpenClaw" data-debut="14200" data-seuil="180000" data-garde="20000"><span>OpenClaw</span></label>
</fieldset>
<dl class="fenetre-chiffres">
<div><dt>dans la fenêtre</dt><dd data-chiffre="fenetre">47&#8239;400</dd></div>
<div><dt>résumés</dt><dd data-chiffre="resumes">2</dd></div>
<div><dt>envoyés en tout</dt><dd data-chiffre="envoyes">5&#8239;700&#8239;000</dd></div>
<div><dt>lus vraiment</dt><dd data-chiffre="relus">405&#8239;400</dd></div>
</dl>
<div class="fenetre-cadre" aria-hidden="true">
<ul class="fenetre-echelle"><li style="--v: 1">200&#8239;000</li><li style="--v: 0.5">100&#8239;000</li><li style="--v: 0">0</li></ul>
<div class="fenetre-tours" data-fenetre="200000" data-tours="60" data-ajout="6000" data-resume="2000"></div>
<p class="fenetre-seuil"><span></span></p>
</div>
<ul class="skill-legende"><li class="est-reste">messages gardés tels quels</li><li class="est-resume">résumé</li><li class="est-fixe">consigne et outils</li></ul>
<p class="fenetre-phrase">Avec Pi, le premier résumé arrive au tour 31, le deuxième au tour 57. En soixante tours, 5,7&nbsp;millions de tokens sont envoyés au modèle, dont 405&#8239;400&nbsp;à lire vraiment.</p>
</div>
<p class="skill-note">Simulation&nbsp;: chaque tour ajoute 6&#8239;000&nbsp;tokens et chaque résumé en compte 2&#8239;000. Les seuils et les parts gardées sont ceux des cinq programmes, vérifiés dans leur code.</p>
</figure>
```

Lancez la figure et regardez deux nombres. Ce qui est *envoyé* explose : si chaque tour ajoute autant que le précédent, le total grandit comme le carré du nombre de tours. Ce qui est *lu vraiment* reste modeste, grâce au cache. Mais un résumé récrit le début de l'échange, et le cache est perdu : ce tour-là, tout ce qui reste est à relire.

| Harness | Résume à | Garde tels quels | À savoir |
| :----------- | ----------: | ----------: | :-------------------------------- |
| TinyAgent | jamais | – | la session finit par déborder |
| Pi | 183 616 | 20 000 | laisse 16 384 tokens pour la réponse et le résumé |
| OpenCode | 180 000 | 15 000 | laisse un dixième de la fenêtre |
| Hermes | 150 000 | 10 000 | s'y prend tôt, aux trois quarts |
| OpenClaw | 180 000 | 20 000 | écrit d'abord ses notes dans un fichier |

Résumer, c'est perdre, et parfois inventer. Dans notre essai, nous avons forcé un résumé dès 1 000 tokens. La session a duré 4 min 12 s au lieu de 1 min 59 s, pour la même réponse :

- **Le premier résumé n'a rien fait gagner.** Prié de garder « tous les noms et tous les nombres utiles », le petit modèle a tout recopié. Son résumé compte autant de tokens que les messages qu'il remplace.
- **Le second s'est trompé.** Il recopie le message de l'outil, qui réclame un point, puis l'explique de travers : « Il semble que la fonction ne tolère pas les espaces […] ». Cette idée fausse est entrée dans l'échange, et le modèle la relira à chaque tour.
- **Chaque résumé a vidé le cache.** Le moteur a lu 3 354 tokens, au lieu de 871.

Un bon résumé dit ce qui est décidé, ce qui reste à faire et où relire les données. Il ne les recopie pas, et il n'arrive pas trop tôt.

### Mettre moins, plutôt que résumer plus

- **Couper les longues sorties.** Pi ne rend au modèle que les 2 000 dernières lignes d'une commande, 50 Ko au plus. Le journal complet reste sur le disque, et le message dit où.
- **Faire lire à la demande.** Hermes a 58 skills, mais n'en montre d'abord que l'index : une trentaine de tokens par skill, au lieu d'un millier. Le mode d'emploi n'est lu que s'il sert : c'est la deuxième des [trois lectures](/notions/skill-d-agent.md#trois-lectures-de-plus-en-plus-précises) d'un skill.
- **Déléguer la lecture.** Un *sous-agent* est un second agent, lancé par le premier, avec sa propre fenêtre. Il lit beaucoup, et rend peu.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Lire vingt-cinq fichiers sans les garder</strong> Deux fenêtres de 100&#8239;000&nbsp;tokens. Un carré vaut 1&#8239;000&nbsp;tokens.</figcaption>
<div class="skill-carte delegue">
<div class="delegue-scene" aria-hidden="true">
<div class="est-actif delegue-agent" data-actif="1-3 5-6">
<p class="duel-nom">L’agent</p>
<div class="delegue-grille"><i class="est-su" data-valeurs="30 30 30 30 30 30" style="--v: 30"></i><i class="est-lu" data-valeurs="0 40 0 0 0 0" style="--v: 0"></i><i class="est-miette" data-pas="5-"></i></div>
<p class="delegue-compte"><b data-valeurs="30000 70000 30000 30000 30200 30200">30&#8239;200</b> tokens</p>
</div>
<div class="delegue-agent" data-pas="3-5" data-actif="4">
<p class="duel-nom">Le sous-agent</p>
<div class="delegue-grille"><i class="est-lu" data-valeurs="0 0 0 40 40 0" style="--v: 0"></i></div>
<p class="delegue-compte"><b data-valeurs="0 0 0 40000 40000 0">0</b> tokens</p>
</div>
<ul class="delegue-messages">
<li data-pas="3">«&nbsp;Où le projet calcule-t-il ses moyennes&#8239;?&nbsp;»</li>
<li data-pas="4">25&nbsp;fichiers lus</li>
<li data-pas="5" class="est-retour">«&nbsp;Dans calculs.py, ligne 42.&nbsp;» <i>200&nbsp;tokens</i></li>
</ul>
</div>
<ol class="pas-textes">
<li><b>L’agent a déjà 30&#8239;000&nbsp;tokens dans sa fenêtre.</b> Il cherche où un projet calcule ses moyennes, parmi 25&nbsp;fichiers.</li>
<li><b>S’il lit tout lui-même</b>, il ajoute 40&#8239;000&nbsp;tokens à sa fenêtre. Ils y resteront, relus à chaque tour, jusqu’au prochain résumé.</li>
<li><b>Il peut aussi déléguer.</b> Revenons en arrière&nbsp;: il écrit une demande à un sous-agent, qui part d’une fenêtre vide.</li>
<li><b>Le sous-agent lit les 25&nbsp;fichiers.</b> C’est sa fenêtre qui se remplit, pas celle de l’agent.</li>
<li><b>Il rend sa conclusion</b>&nbsp;: 200&nbsp;tokens, un cinquième de carré.</li>
<li><b>Puis il disparaît</b>, avec tout ce qu’il a lu. L’agent continue avec 30&#8239;200&nbsp;tokens au lieu de 70&#8239;000.</li>
</ol>
</div>
<p class="skill-note">Exemple de Maarten Grootendorst (25&nbsp;fichiers, 40&#8239;000&nbsp;tokens, une réponse de 200)&#8239;; les 30&#8239;000&nbsp;tokens de départ sont de nous.</p>
</figure>
```

Déléguer économise la place, pas le travail : les 40 000 tokens ont bien été lus, et payés. Et le sous-agent ne sait que ce qu'on lui a écrit. Une demande vague revient avec une réponse vague, sans que l'agent puisse s'en douter.

> **À retenir.** Tout ce qui entre dans le contexte est relu à chaque tour. Avant d'y ajouter quelque chose, demandez-vous si le modèle en aura encore besoin dans dix tours.

[Les outils](#outils){.fiche-suite}

# Les outils

## Ce que l'agent peut faire, et ne peut pas {#outils}

Pour le modèle, un outil n'est qu'un texte : un nom, une phrase, des paramètres. Voici `calculer`, tel que notre petit modèle le reçoit :

```json
{"name": "calculer",
 "description": "Calcule une expression, par exemple (3.5 + 5) / 2.",
 "parameters": {"type": "object",
                "properties": {"expression": {"type": "string"}},
                "required": ["expression"]}}
```

Il ne voit jamais le code. S'il choisit le mauvais outil, ou s'en sert mal, c'est souvent la phrase qu'il faut récrire. Comment il choisit, et comment il l'apprend : c'est le sujet du cours sur l'[appel d'outils](/notions/appel-d-outils.md).

### Trois jeux d'outils, un seul modèle {#trois-jeux}

Dans la session de l'onglet [La boucle](#boucle), un tour entier est parti dans une virgule. Que se passe-t-il si l'on touche aux outils, et à rien d'autre ? Nous avons rejoué la même question trois fois.

```{=html}
<figure class="skill-figure" data-film="course">
<figcaption><strong>La même bonne réponse, six fois plus vite</strong> Durée de chaque session, tour par tour, avec le même modèle et la même question.</figcaption>
<div class="skill-carte course est-durees">
<div class="course-tete">
<ul class="skill-legende"><li class="est-lecture">le modèle lit</li><li class="est-ecriture">le modèle écrit</li></ul>
<p class="course-cadran"><span>Temps écoulé</span> <strong class="course-horloge">1&nbsp;min 59&nbsp;s</strong></p>
</div>
<ol class="course-pistes" data-echelle="125" data-acceleration="12" style="--t: 0.9544">
<li data-total="119.3"><b>L’outil refuse la virgule <small>5&nbsp;tours, 553&nbsp;tokens écrits</small></b> <span class="course-piste"><i class="est-lecture" style="--v: 7.01%"></i><i class="est-ecriture" style="--v: 1.93%"></i><i class="est-lecture" style="--v: 0.71%"></i><i class="est-ecriture" style="--v: 12.58%"></i><i class="est-lecture" style="--v: 2.98%"></i><i class="est-ecriture" style="--v: 30.83%"></i><i class="est-lecture" style="--v: 1.46%"></i><i class="est-ecriture" style="--v: 32.78%"></i><i class="est-lecture" style="--v: 1.16%"></i><i class="est-ecriture" style="--v: 4.00%"></i></span> <span class="course-temps">1&nbsp;min 59&nbsp;s</span></li>
<li data-total="76.8"><b>L’outil accepte la virgule <small>4&nbsp;tours, 340&nbsp;tokens écrits</small></b> <span class="course-piste"><i class="est-lecture" style="--v: 6.89%"></i><i class="est-ecriture" style="--v: 2.03%"></i><i class="est-lecture" style="--v: 0.71%"></i><i class="est-ecriture" style="--v: 12.81%"></i><i class="est-lecture" style="--v: 3.15%"></i><i class="est-ecriture" style="--v: 31.04%"></i><i class="est-lecture" style="--v: 1.14%"></i><i class="est-ecriture" style="--v: 3.65%"></i></span> <span class="course-temps">1&nbsp;min 17&nbsp;s</span></li>
<li data-total="19.6"><b>Une requête SQL <small>2&nbsp;tours, 80&nbsp;tokens écrits</small></b> <span class="course-piste"><i class="est-lecture" style="--v: 4.34%"></i><i class="est-ecriture" style="--v: 7.22%"></i><i class="est-lecture" style="--v: 1.05%"></i><i class="est-ecriture" style="--v: 3.09%"></i></span> <span class="course-temps">20&nbsp;s</span></li>
</ol>
</div>
<p class="skill-note">Mesuré sur un processeur à quatre cœurs, sans carte graphique, moteur redémarré avant chaque essai. Cette machine est deux fois plus lente que celle du cours sur les SLM&nbsp;: retenez les rapports, pas les secondes. L’animation est accélérée 12&nbsp;fois.</p>
</figure>
```

- **Accepter la virgule** tient en un mot de Python, `replace`. L'outil fait un petit effort, le modèle économise un tour.
- **Offrir une requête SQL** change la façon de travailler. Au lieu de lire trois fichiers et de dicter trois calculs, le modèle écrit une seule requête, et la base fait le reste.
- **Presque tout le temps passe à écrire** : 103 secondes sur 119 dans la première session. Un bon outil est donc un outil qui fait écrire peu.

### La consigne commande

Nous avons ensuite donné au modèle les cinq outils à la fois. Il a ignoré la requête SQL et refait ses cinq tours. Il n'y est pour rien : notre consigne disait « confie chaque calcul à l'outil calculer », et il a obéi. Avec une consigne qui parle seulement de « tes outils », il a choisi le SQL de lui-même, et fini en 23 secondes. Quand un agent néglige un outil, relisez la consigne avant d'accuser le modèle.

### Un script plutôt que dix allers-retours

Une requête SQL est un petit programme. L'idée se généralise : au lieu d'appeler les outils un par un, le modèle écrit un script qui les appelle tous, et seul le résultat revient dans l'échange. [Wang et ses coauteurs](https://arxiv.org/abs/2402.01030) l'ont proposé en 2024 sous le nom de CodeAct ; OpenCode l'appelle *Code Mode*, et Pi le propose en option. Les données des étapes du milieu n'entrent jamais dans la fenêtre, et chaque aller-retour évité est un tour de moins.

La contrepartie : il faut un endroit sûr où exécuter ce script. OpenCode a écrit son propre interpréteur, où un programme n'a accès ni au réseau, ni aux fichiers, ni au système, mais seulement aux outils qu'on lui prête.

### Un mode est une permission {#porte}

Beaucoup de harness proposent un mode *Plan*, où l'agent réfléchit sans rien modifier, et un mode *Construction*, où il agit. On pourrait croire à une consigne. C'est d'abord une règle, vérifiée par le code avant chaque outil.

```{=html}
<figure class="skill-figure">
<figcaption><strong>Quatre demandes devant la même barrière</strong> Les règles d’OpenCode dans ses deux modes. Changez de mode, et regardez ce qui passe.</figcaption>
<div class="skill-carte porte">
<fieldset class="pas-choix">
<legend>Mode</legend>
<label><input type="radio" name="mode" value="plan" checked><span>Plan</span></label>
<label><input type="radio" name="mode" value="construction"><span>Construction</span></label>
</fieldset>
<ul class="porte-demandes">
<li><span class="porte-piste"><code>lire cactus.csv</code></span> <span class="porte-avis"><b class="est-permis">permis</b></span></li>
<li><span class="porte-piste"><code>écrire le plan</code></span> <span class="porte-avis"><b class="est-permis">permis, dans le dossier des plans</b></span></li>
<li class="est-gardee"><span class="porte-piste"><code>écrire classement.md</code></span> <span class="porte-avis"><b class="est-refuse">refusé&nbsp;: l’outil d’édition est fermé</b><b class="est-permis">permis</b></span></li>
<li class="est-trou"><span class="porte-piste"><code>terminal : trier &gt; classement.md</code></span> <span class="porte-avis"><b class="est-permis">permis<i>&nbsp;: la règle ne vise que l’outil d’édition</i></b></span></li>
</ul>
</div>
<p class="skill-note">Règles lues dans le code d’OpenCode 2.0.29. Les noms des demandes sont les nôtres.</p>
</figure>
```

Notre petit harness a la même barrière. En mode plan, nous lui avons demandé de ranger les serres, de la plus chaude à la plus fraîche, dans `classement.md`. Le modèle a fait ses calculs, puis essayé d'écrire. Refusé. Il a réessayé, au mot près. Refusé encore. Puis il a expliqué : « Je ne peux pas écrire dans le fichier `classement.md` car en mode plan, seul le fichier `plan.md` est modifiable. » Le dossier était intact. Une consigne aurait compté sur la bonne volonté du modèle ; une permission n'en a pas besoin.

> **Attention.** Une règle ne protège que ce qu'elle nomme. Dans OpenCode, le mode Plan ferme l'outil d'édition, mais laisse le terminal ouvert, et une commande peut écrire un fichier. Pour cette porte-là, il ne reste que la consigne. Si rien ne doit être modifié, fermez aussi le terminal, ou travaillez sur une copie. Le cours [Agent de codage](/notions/agent-de-codage.md#verrous) essaie neuf de ces portes, et montre ce qui les ferme toutes.

Pi, lui, ne demande aucun accord avant d'agir : il peut tout ce que peut la personne qui l'a lancé. C'est un choix assumé, et sa documentation conseille de l'enfermer dans un conteneur ou une machine virtuelle.

> **À retenir.** Un bon outil dit clairement ce qu'il attend, répond à ses erreurs par un conseil, et fait beaucoup en un seul appel. Ce qu'il ne faut pas faire se bloque dans le code, pas dans la consigne.

[La mémoire](#memoire){.fiche-suite}

# La mémoire

## Ce qui reste quand la session se ferme {#memoire}

On dit « mémoire » pour trois choses qui n'ont ni la même place ni la même durée.

| Quoi | Où | Combien de temps | Qui l'écrit |
| :-------------- | :-------------------- | :------------------ | :----------------- |
| le contexte | la fenêtre du modèle | un tour | le harness |
| la session | un fichier ou une base, sur le disque | jusqu'à ce qu'on l'efface | le harness, message après message |
| la mémoire | quelques textes courts, relus à chaque début | d'une session à l'autre | l'agent lui-même |

TinyAgent n'a que le premier : fermez le terminal, tout est perdu. Les quatre autres gardent leurs sessions, et deux d'entre eux, Hermes et OpenClaw, ont une vraie mémoire.

### Une session est un arbre

Pi range chaque message sur une ligne d'un fichier, avec son numéro et celui de son parent. Ce détail change tout : revenir en arrière n'efface rien.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Revenir en arrière sans rien effacer</strong> À gauche, le fichier de la session, où l’on ne fait qu’ajouter des lignes. À droite, l’arbre qu’il décrit.</figcaption>
<div class="skill-carte arbre">
<div class="arbre-scene" aria-hidden="true">
<ol class="arbre-fichier">
<li class="arbre-tete"><i>n°</i> <i>parent</i> <span>message</span></li>
<li class="est-lu" data-pas="1-" data-lu="1-"><i>1</i> <i>–</i> <span>Trace les trois serres.</span></li>
<li class="est-lu" data-pas="1-" data-lu="1-"><i>2</i> <i>1</i> <span>Le script est prêt.</span></li>
<li data-pas="2-" data-lu="2"><i>3</i> <i>2</i> <span>Fais-en un camembert.</span></li>
<li class="est-lu" data-pas="4-" data-lu="4-"><i>4</i> <i>2</i> <span>Fais-en des courbes.</span></li>
<li class="est-lu" data-pas="5-" data-lu="5-"><i>5</i> <i>4</i> <span>Voici les courbes.</span></li>
</ol>
<div class="arbre-dessin">
<svg viewBox="0 0 100 100" preserveAspectRatio="none"><path d="M20 12V50"/><path data-pas="2-" data-lu="2" d="M20 50V88"/><path class="est-lu" data-pas="4-" data-lu="4-" d="M20 50C20 66 70 52 70 70"/><path class="est-lu" data-pas="5-" data-lu="5-" d="M70 70V94"/></svg>
<ol>
<li class="est-lu" style="--x: 20%; --y: 12%" data-pas="1-" data-lu="1-">1</li>
<li class="est-lu" style="--x: 20%; --y: 50%" data-pas="1-" data-lu="1-" data-actif="3">2</li>
<li style="--x: 20%; --y: 88%" data-pas="2-" data-lu="2">3</li>
<li class="est-lu" style="--x: 70%; --y: 70%" data-pas="4-" data-lu="4-">4</li>
<li class="est-lu" style="--x: 70%; --y: 94%" data-pas="5-" data-lu="5-">5</li>
</ol>
</div>
</div>
<ul class="skill-legende"><li class="est-lu">ce que le modèle lira au prochain tour</li><li class="est-su">gardé sur le disque, mais laissé de côté</li></ul>
<ol class="pas-textes">
<li><b>Deux messages, deux lignes.</b> Chacune note son numéro, puis celui de son parent&nbsp;: le message 2&nbsp;répond au message 1.</li>
<li><b>Vous demandez un camembert.</b> Mauvaise idée&nbsp;: trois températures ne sont pas les parts d’un tout.</li>
<li><b>Vous tapez <code>/tree</code> et revenez au message 2.</b> Le message 3&nbsp;reste dans le fichier, mais sa branche n’est plus active.</li>
<li><b>Vous demandez des courbes.</b> La nouvelle ligne a le même parent que l’ancienne&nbsp;: l’arbre se sépare en deux.</li>
<li><b>Le modèle ne reçoit que la branche active</b>&nbsp;: 1, 2, 4, 5. Le camembert existe toujours sur le disque. Dans son contexte, il n’a jamais eu lieu.</li>
</ol>
</div>
<p class="skill-note">D’après le format de session de Pi (champs <code>id</code> et <code>parentId</code>). Les vrais numéros sont des suites de huit caractères.</p>
</figure>
```

C'est l'idée de Git, appliquée à une conversation. Elle sert à essayer deux pistes, et surtout à sortir un échec du contexte : un modèle qui relit ses erreurs risque de les refaire. En quittant une branche, Pi peut aussi en écrire un résumé, pour garder la leçon sans garder le détail.

### Une mémoire qui se trie la nuit

OpenClaw est fait pour rester allumé. Sa mémoire tient dans des fichiers de texte : `MEMORY.md` pour ce qui doit durer, et une page de notes par jour. Reste à décider ce qui passe de l'une à l'autre.

```{=html}
<figure class="skill-figure" data-film="etapes">
<figcaption><strong>Vingt-quatre heures avec OpenClaw</strong> Un réveil toutes les trente minutes, une page de notes par jour, et un grand tri à trois heures du matin.</figcaption>
<div class="skill-carte nuit">
<div class="nuit-scene" aria-hidden="true">
<div class="nuit-ciel">
<div class="nuit-reveils"></div>
<i class="nuit-astre" data-valeurs="0 12.5 25 33.3 75 76.500 78 100" style="--v: 100"></i>
<ul class="nuit-heures"><li>9&nbsp;h</li><li>15&nbsp;h</li><li>21&nbsp;h</li><li>3&nbsp;h</li><li>9&nbsp;h</li></ul>
<ul class="nuit-bulles">
<li style="--x: 12.5%" data-pas="2">rien à dire</li>
<li style="--x: 25%" data-pas="3" class="est-alerte">«&nbsp;Il fait 38&nbsp;°C dans la serre des cactus.&nbsp;»</li>
<li style="--x: 33.3%" data-pas="4">fenêtre presque pleine</li>
<li style="--x: 75%" data-pas="5">sommeil léger</li>
<li style="--x: 76.5%" data-pas="6">sommeil paradoxal</li>
<li style="--x: 78%" data-pas="7">sommeil profond</li>
</ul>
</div>
<ul class="nuit-fichiers">
<li data-actif="4 5"><b>memory/2026-12-24.md</b> <small>les notes du jour</small> <span data-pas="4-">Orchidées&nbsp;: ouvrir à 30&nbsp;°C.</span> <span data-pas="4-">Livraison de terreau à 14&nbsp;h.</span></li>
<li data-actif="6"><b>DREAMS.md</b> <small>le journal de la nuit</small> <span data-pas="6-">Thème&nbsp;: la chaleur des serres.</span></li>
<li class="est-actif" data-actif="1 7 8"><b>MEMORY.md</b> <small>ce qui doit durer</small> <span>Trois serres à surveiller.</span> <span class="est-lu" data-pas="7-" data-lu="7-">Orchidées&nbsp;: ouvrir à 30&nbsp;°C.</span></li>
</ul>
</div>
<ol class="pas-textes">
<li><b>9&nbsp;h. La session commence.</b> OpenClaw charge <code>MEMORY.md</code>&nbsp;: c’est tout ce qu’il sait des jours passés.</li>
<li><b>Toutes les trente minutes, il se réveille.</b> Il relit sa liste de choses à surveiller. Rien à signaler&nbsp;: il répond <code>NO_REPLY</code>, et personne n’est dérangé.</li>
<li><b>15&nbsp;h. Cette fois, il y a quelque chose.</b> Il vous écrit, sans que vous ayez rien demandé.</li>
<li><b>17&nbsp;h. La fenêtre est presque pleine.</b> Avant de résumer l’échange, il note dans la page du jour ce qu’il ne veut pas perdre.</li>
<li><b>3&nbsp;h. Sommeil léger.</b> Il trie les notes récentes et écarte les doublons. Rien n’est encore retenu.</li>
<li><b>Sommeil paradoxal.</b> Il cherche les thèmes qui reviennent, et tient un journal que vous pouvez lire.</li>
<li><b>Sommeil profond.</b> Il note chaque candidat et n’en garde que les meilleurs. C’est la seule phase qui écrit dans <code>MEMORY.md</code>. La livraison de terreau n’y sera pas.</li>
<li><b>9&nbsp;h. Une nouvelle journée.</b> La règle des orchidées est chargée dès le premier mot.</li>
</ol>
</div>
<p class="skill-note">D’après la documentation et le code d’OpenClaw 2026.10.3, avec les réglages par défaut. Les événements et les notes sont inventés.</p>
</figure>
```

Une note ne passe en mémoire durable que si elle franchit trois seuils : un score suffisant, assez de rappels, et des rappels venus de questions différentes. Autrement dit, OpenClaw retient ce qui a *servi* plusieurs fois, pas ce qui a l'air important.

Être toujours allumé a un prix. Un réveil toutes les trente minutes, c'est 48 appels par jour. Si chacun relit toute la conversation, soit 100 000 tokens environ, la journée en coûte 4,8 millions. La documentation conseille de lancer ces réveils dans une session à part, qui n'en lit que 2 000 à 5 000.

### Un agent qui écrit ses propres modes d'emploi

Hermes tient deux carnets : `USER.md`, ce qu'il sait de vous, et `MEMORY.md`, ce qu'il sait de son environnement. Il va plus loin : après une tâche d'une dizaine de tours ou plus, un second agent relit la session en arrière-plan et peut en tirer un skill. La prochaine fois, la méthode sera déjà écrite.

> **Attention.** Ce qu'un agent écrit dans sa mémoire sera relu à chaque session. Une erreur peut donc s'y installer, et une consigne cachée dans une page web aussi. OpenClaw écarte du tri de la nuit ce qui vient d'une source peu sûre. Hermes écrit sans demander, sauf si vous activez `write_approval`. Relisez ces fichiers de temps en temps : ils sont en texte simple, et c'est leur grand avantage.

> **À retenir.** Le modèle ne se souvient de rien. Se souvenir, pour un agent, c'est écrire un fichier au bon moment et le relire au bon moment.

Un fichier est la façon la plus simple, pas la seule. Le cours [Mémoire d'agent](/notions/memoire-d-agent.md) en présente quinze, avec ce que chacune fait gagner et ce qu'elle fait perdre.

[Comparer](#comparer){.fiche-suite}

# Comparer {#onglet-comparer}

## Cinq harness côte à côte {#comparer}

::: {.fiche-large}

| Critère | TinyAgent | Pi | OpenCode | Hermes | OpenClaw |
| :-------------------- | :--------------- | :--------------- | :--------------- | :--------------- | :--------------- |
| **Fait pour** | apprendre | coder au terminal, léger et rapide | coder depuis le terminal, l'éditeur ou le web | un assistant qui apprend de ses tâches | un assistant toujours allumé, dans vos messageries |
| **Lignes de code** | 600 | 116 000 | 115 000 | 344 000 | 1,6 million |
| **Outils au départ** | 7 | 4 | 12 | 21 | 7 |
| **Tokens avant votre question** | 400 | 1 400 | 5 400 | 13 900 | 14 200 |
| **Résumé de l'échange** | aucun | à 92 % de la fenêtre | à 90 % | à 75 % | à 90 %, après avoir pris des notes |
| **Session** | en mémoire vive | un fichier, en arbre | une base SQLite | une base SQLite | une base SQLite |
| **Mémoire durable** | non | non | non | oui, et des skills qu'il écrit | oui, triée chaque nuit |
| **Point faible** | trop petit pour un vrai usage | ne demande aucun accord | plus lourd à lancer que Pi | ses outils coûtent 9 900 tokens | le plus gros code, et le plus gros départ |

:::

Les lignes de code, le nombre d'outils et les tokens sont ceux que l'auteur a relevés. Les pourcentages valent pour une fenêtre de 200 000 tokens.

### Lequel choisir ?

- **Vous voulez comprendre.** Lisez TinyAgent, 600 lignes, ou [le nôtre](#essayer). Rien ne remplace une boucle qu'on a lue en entier.
- **Vous avez un petit modèle sur votre ordinateur.** Pi : c'est le seul, avec TinyAgent, dont le départ se lit vite et laisse de la place dans une petite fenêtre.
- **Vous programmez, et passez d'un écran à l'autre.** OpenCode : la session vit dans un serveur, et n'importe quelle fenêtre peut la reprendre.
- **Vous refaites souvent les mêmes tâches.** Hermes, à condition d'activer l'accord avant écriture et de relire ce qu'il apprend.
- **Vous voulez un assistant qui vous écrit le premier.** OpenClaw, en comptant ses réveils.

Avant de choisir, posez à chacun quatre questions. Que lit le modèle avant ma question ? Que se passe-t-il quand la fenêtre est pleine ? Qu'est-ce qui l'empêche d'écrire où il ne faut pas ? Que restera-t-il demain ?

### Ce que l'article ne dit pas

L'article compare des architectures, pas des résultats. Aucun des cinq harness n'y est évalué sur des tâches, et un code plus gros n'est ni meilleur ni pire. Si vous hésitez entre deux, essayez-les sur vos propres cas, avec le même modèle.

En relisant le code, nous avons trouvé deux écarts, tous deux sur OpenClaw :

- la nuit suit l'ordre léger, paradoxal, profond ; l'article place le sommeil profond avant le paradoxal ;
- la liste relue à chaque réveil n'est plus dans un fichier `HEARTBEAT.md` : une mise à jour l'a rangée dans la base de données.

Ces programmes bougent vite. Nos vérifications portent sur Pi 1.2.0, OpenCode 2.0.29, OpenClaw 2026.10.3, TinyAgent 0.1.1, et sur Hermes au commit `0e427d7`.

[Essayer](#essayer){.fiche-suite}

# Essayer {#onglet-essayer}

## Un harness de 123 lignes {#essayer}

Le meilleur moyen de comprendre un harness est d'en écrire un. Le nôtre n'utilise que Python et un petit modèle à l'écoute sur votre machine. On y retrouve l'essentiel de ce cours en miniature, sauf la mémoire et les sous-agents :

| Partie | Ce qu'elle montre | Lignes |
| :------------ | :------------------------------ | ----: |
| 1. Les outils | quatre fonctions, décrites au modèle à partir de leur propre code | 39 |
| 2. L'exécution | la barrière du mode plan, les erreurs rendues au modèle, la coupe des longs résultats | 17 |
| 3. Le modèle | l'envoi de tout l'échange à chaque tour | 11 |
| 4. La compaction | un résumé de l'ancien, le dernier tour gardé tel quel | 13 |
| 5. La boucle | la boucle de ReAct, et un nombre de tours limité | 24 |

<details class="skill-details">
<summary>Afficher <code>mini_harness.py</code> (123 lignes)</summary>

```python
"""Un harness minuscule, branché sur un petit modèle à l'écoute.
   python3 mini_harness.py "Quelle serre est la plus chaude en moyenne ?"
   Avec --plan avant la question, l'agent n'écrit que dans plan.md."""
import ast, json, operator, pathlib, sys, urllib.request

SERVEUR = "http://127.0.0.1:8080/v1/chat/completions"
DOSSIER = pathlib.Path("serres")   # l'agent ne voit que ce dossier
PLAN = "--plan" in sys.argv
TOURS_MAX = 12                     # au-delà, on arrête
COUPE = 2000                       # caractères gardés par résultat
SEUIL = 6000                       # tokens, avant de résumer
CONSIGNE = ("Tu réponds à des questions sur les fichiers d'un dossier. "
            "Lis les fichiers utiles, confie chaque calcul à l'outil "
            "calculer, puis réponds en une phrase.")

# 1. Les outils : une fonction, et une phrase pour le modèle
def lister():
    "Donne la liste des fichiers du dossier."
    return "\n".join(sorted(f.name for f in DOSSIER.iterdir()))

def lire(fichier):
    "Donne le contenu d'un fichier."
    return (DOSSIER / pathlib.Path(fichier).name).read_text("utf-8")

def ecrire(fichier, texte):
    "Écrit un texte dans un fichier."
    (DOSSIER / pathlib.Path(fichier).name).write_text(texte, "utf-8")
    return f"{fichier} est écrit."

SIGNES = {ast.Add: operator.add, ast.Sub: operator.sub,
          ast.Mult: operator.mul, ast.Div: operator.truediv}

def valeur(n):
    if isinstance(n, ast.BinOp) and type(n.op) in SIGNES:
        return SIGNES[type(n.op)](valeur(n.left), valeur(n.right))
    if isinstance(n, ast.UnaryOp) and isinstance(n.op, ast.USub):
        return -valeur(n.operand)
    if isinstance(n, ast.Constant):
        return float(n.value)
    raise ValueError("des nombres et + - * / seulement, "
                     "avec un point pour les décimales")

def calculer(expression):
    "Calcule une expression, par exemple (3.5 + 5) / 2."
    return str(round(valeur(ast.parse(expression, mode="eval").body), 3))

OUTILS = {f.__name__: f for f in (lister, lire, ecrire, calculer)}

def schema(f):
    noms = f.__code__.co_varnames[:f.__code__.co_argcount]
    return {"type": "function", "function": {
        "name": f.__name__, "description": f.__doc__, "parameters": {
            "type": "object", "required": list(noms),
            "properties": {n: {"type": "string"} for n in noms}}}}

# 2. L'exécution et le garde-fou : c'est le harness qui agit
def permis(nom, arguments):
    return not (PLAN and nom == "ecrire"
                and arguments.get("fichier") != "plan.md")

def executer(appel):
    nom = appel["function"]["name"]
    try:
        arguments = json.loads(appel["function"]["arguments"] or "{}")
        if not permis(nom, arguments):
            return "Refusé : en mode plan, seul plan.md peut s'écrire."
        resultat = OUTILS[nom](**arguments)
    except Exception as e:           # l'erreur revient au modèle
        return f"Erreur : {e}"
    if len(resultat) > COUPE:        # une coupe se signale toujours
        resultat = resultat[:COUPE] + "\n[la suite est coupée]"
    return resultat

# 3. Le modèle : il reçoit tout, à chaque tour
def demander(messages, outils=True):
    corps = {"messages": messages, "temperature": 0,
             "chat_template_kwargs": {"enable_thinking": False}}
    if outils:
        corps["tools"] = [schema(f) for f in OUTILS.values()]
    requete = urllib.request.Request(
        SERVEUR, json.dumps(corps).encode(),
        {"Content-Type": "application/json"})
    reponse = json.load(urllib.request.urlopen(requete))
    return reponse["choices"][0]["message"], reponse["usage"]

# 4. La compaction : résumer l'ancien, garder le dernier tour
def resumer(messages):
    dernier = max(i for i, m in enumerate(messages)
                  if m["role"] == "assistant")
    if dernier == 2:
        return messages
    ancien = json.dumps(messages[2:dernier], ensure_ascii=False)
    resume, _ = demander([{"role": "user", "content":
        "Résume ces échanges en gardant tous les noms et tous les "
        "nombres utiles.\n\n" + ancien}], outils=False)
    question = {"role": "user", "content": messages[1]["content"]
                + "\n\nDéjà fait : " + resume["content"]}
    return [messages[0], question] + messages[dernier:]

# 5. La boucle : raisonner, agir, observer, recommencer
def boucle(question):
    messages = [{"role": "system", "content": CONSIGNE},
                {"role": "user", "content": question}]
    for tour in range(1, TOURS_MAX + 1):
        message, usage = demander(messages)
        messages.append(message)
        print(f"tour {tour} : {usage['prompt_tokens']} tokens envoyés, "
              f"{usage['completion_tokens']} écrits")
        if not message.get("tool_calls"):
            return message["content"]
        for appel in message["tool_calls"]:
            resultat = executer(appel)
            print(f"   {appel['function']['name']} "
                  f"{appel['function']['arguments'][:64]}\n   -> "
                  + " ".join(resultat.split())[:75])
            messages.append({"role": "tool", "content": resultat,
                             "tool_call_id": appel["id"]})
        if usage["total_tokens"] > SEUIL:
            messages = resumer(messages)
    return "Arrêt : trop de tours."

if __name__ == "__main__":
    print(boucle(sys.argv[-1]))
```

</details>

### Le lancer

1. **Un modèle à l'écoute.** Installez llama.cpp et téléchargez Qwen3.5-4B comme dans le [cours sur les SLM](/notions/slm.md#essayer), puis lancez le moteur :

   ```bash
   llama-server -m Qwen3.5-4B-Q4_K_M.gguf -c 8192 --port 8080
   ```

2. **Des données.** Ce script crée les trois relevés de l'exemple, avec leurs virgules :

   ```python
   import pathlib
   RELEVES = {"cactus": "27,5 29,0 31,5 30,0 26,5 28,0 30,5",
              "fougeres": "22,0 21,5 23,0 22,5 21,0 22,0 22,5",
              "orchidees": "29,5 29,0 30,0 29,5 30,0 29,0 30,0"}
   JOURS = "lundi mardi mercredi jeudi vendredi samedi dimanche".split()
   dossier = pathlib.Path("serres"); dossier.mkdir(exist_ok=True)
   for serre, valeurs in RELEVES.items():
       lignes = [f"{j};{v}" for j, v in zip(JOURS, valeurs.split())]
       (dossier / f"{serre}.csv").write_text(
           "\n".join(["jour;temperature"] + lignes) + "\n", "utf-8")
   ```

3. **Une question.**

   ```bash
   python3 mini_harness.py "Quelle serre est la plus chaude en moyenne ?"
   ```

Voici ce qu'affiche notre version :

```text
tour 1 : 505 tokens envoyés, 14 écrits
   lister {}
   -> cactus.csv fougeres.csv orchidees.csv
tour 2 : 550 tokens envoyés, 87 écrits
   lire {"fichier":"cactus.csv"}
   -> jour;temperature lundi;27,5 mardi;29,0 mercredi;31,5 jeudi;30,0 vendredi;26
   lire {"fichier":"fougeres.csv"}
   -> jour;temperature lundi;22,0 mardi;21,5 mercredi;23,0 jeudi;22,5 vendredi;21
   lire {"fichier":"orchidees.csv"}
   -> jour;temperature lundi;29,5 mardi;29,0 mercredi;30,0 jeudi;29,5 vendredi;30
tour 3 : 841 tokens envoyés, 213 écrits
   calculer {"expression":"(27,5 + 29,0 + 31,5 + 30,0 + 26,5 + 28,0 + 30,5) 
   -> Erreur : des nombres et + - * / seulement, avec un point pour les décimales
   calculer {"expression":"(22,0 + 21,5 + 23,0 + 22,5 + 21,0 + 22,0 + 22,5) 
   -> Erreur : des nombres et + - * / seulement, avec un point pour les décimales
   calculer {"expression":"(29,5 + 29,0 + 30,0 + 29,5 + 30,0 + 29,0 + 30,0) 
   -> Erreur : des nombres et + - * / seulement, avec un point pour les décimales
tour 4 : 1138 tokens envoyés, 213 écrits
   calculer {"expression":"(27.5 + 29.0 + 31.5 + 30.0 + 26.5 + 28.0 + 30.5) 
   -> 29.0
   calculer {"expression":"(22.0 + 21.5 + 23.0 + 22.5 + 21.0 + 22.0 + 22.5) 
   -> 22.071
   calculer {"expression":"(29.5 + 29.0 + 30.0 + 29.5 + 30.0 + 29.0 + 30.0) 
   -> 29.571
tour 5 : 1394 tokens envoyés, 26 écrits
La serre des orchidées est la plus chaude en moyenne, avec une température de 29,57°C.
```

### Ce que nous avons mesuré

La même question, posée à six versions du même harness. Seuls changent les outils, la consigne ou le seuil du résumé. Toutes ont donné la bonne réponse.

| Version | Tours | Tokens lus | Tokens écrits | Durée |
| :--------------------------- | ----: | ------: | ------: | -------: |
| quatre outils | 5 | 871 | 553 | 1 min 59 s |
| la virgule acceptée | 4 | 786 | 340 | 1 min 17 s |
| une requête SQL, seule | 2 | 371 | 80 | 20 s |
| cinq outils, la consigne nomme `calculer` | 5 | 940 | 553 | 1 min 54 s |
| cinq outils, consigne neutre | 2 | 607 | 77 | 23 s |
| quatre outils, résumé dès 1 000 tokens | 5 | 3 354 | 1 166 | 4 min 12 s |

Les tokens lus sont ceux que le moteur n'avait pas en cache. C'est un seul essai par version, sur une seule question : les écarts sont grands, mais ce ne sont pas des moyennes.

### À vous de jouer

Dans l'ordre, du plus simple au plus long :

1. **Acceptez la virgule** dans `calculer`, et regardez disparaître un tour.
2. **Passez en mode plan**, et demandez une écriture :

   ```bash
   python3 mini_harness.py --plan "Range les serres de la plus chaude à la plus fraîche, en moyenne, dans le fichier classement.md."
   ```
3. **Baissez `SEUIL` à 1000** pour forcer un résumé, et cherchez ce qu'il a perdu, ou inventé.
4. **Arrêtez les répétitions.** Demandez « Range les serres dans classement.md. », sans rien préciser, et regardez le modèle tourner en rond. Puis repérez l'appel identique au précédent, et répondez-lui qu'il l'a déjà fait.
5. **Remplacez les quatre outils** par celui-ci, qui range les relevés dans une base et répond en SQL. Collez-le juste avant la partie 2 :

   ```python
   import sqlite3

   def interroger(sql):
       "Exécute une requête SQL sur releves(serre, jour, temperature)."
       base = sqlite3.connect(":memory:")
       base.execute("CREATE TABLE releves (serre, jour, temperature REAL)")
       for f in DOSSIER.glob("*.csv"):
           for ligne in f.read_text("utf-8").splitlines()[1:]:
               jour, t = ligne.split(";")
               base.execute("INSERT INTO releves VALUES (?, ?, ?)",
                            (f.stem, jour, float(t.replace(",", "."))))
       return "\n".join(map(str, base.execute(sql).fetchall()))

   OUTILS = {"interroger": interroger}
   ```
6. **Donnez-lui une mémoire** : un outil `noter` qui ajoute une ligne à `MEMOIRE.md`, et une consigne qui commence par relire ce fichier. Demandez-lui ensuite d'où vient ce qu'il croit savoir.

[Vérifier](#verifier){.fiche-suite}

# Vérifier

## Avez-vous compris ? {#verifier}

Répondez à voix haute avant d'ouvrir. Si une réponse vous surprend, l'onglet concerné est en lien.

<details class="fiche-question">
<summary>Un modèle répond « J'ai lu votre fichier ». L'a-t-il lu ?</summary>

Pas forcément. Le modèle ne fait qu'écrire. S'il n'y a pas, dans l'échange, un appel d'outil suivi d'un résultat, rien n'a été ouvert, et la phrase est inventée. C'est le journal du harness qui fait foi, pas ce que dit le modèle. ([La boucle](#boucle))

</details>

<details class="fiche-question">
<summary>Une session de cinq tours a envoyé 4 428 tokens au modèle, alors que l'échange n'en compte que 1 420. Pourquoi ?</summary>

Parce que le modèle oublie tout entre deux appels : le harness lui renvoie l'échange entier à chaque tour. Les premiers messages ont donc été envoyés cinq fois. Le cache évite de les recalculer : le moteur n'en a vraiment lu que 871. ([La boucle](#boucle))

</details>

<details class="fiche-question">
<summary>Vous branchez Hermes sur un modèle local réglé à 8 192 tokens de fenêtre. Que se passe-t-il ?</summary>

Rien de bon : son préambule en compte 13 900. Il ne tient pas, avant même votre première question. Il faut agrandir la fenêtre, ce qui coûte de la mémoire, réduire ses outils, ou choisir un harness plus léger. ([Le contexte](#contexte))

</details>

<details class="fiche-question">
<summary>Pour aider l'agent, quelqu'un ajoute l'heure exacte au début de la consigne. Quel est l'effet ?</summary>

Le début du texte change à chaque appel : le cache ne sert plus à rien, et tout est relu à chaque tour. Placez l'heure à la fin de l'échange, ou donnez un outil qui la lit. ([Le contexte](#contexte))

</details>

<details class="fiche-question">
<summary>Un sous-agent lit 40 000 tokens et en rend 200. Qu'a-t-on économisé ?</summary>

De la place dans la fenêtre de l'agent, donc toutes les relectures des tours suivants. Pas la première lecture : elle a eu lieu, ailleurs. Et l'on a perdu ce que le sous-agent n'a pas jugé utile de dire. ([Le contexte](#contexte))

</details>

<details class="fiche-question">
<summary>« En mode Plan, l'agent ne peut rien modifier. » Vrai ou faux ?</summary>

Cela dépend de la règle. Si elle ne ferme que l'outil d'édition, une commande du terminal peut encore écrire. Vérifiez ce que le mode interdit vraiment, ou travaillez sur une copie. ([Les outils](#porte))

</details>

<details class="fiche-question">
<summary>Votre agent se trompe souvent dans l'usage d'un outil. Que regardez-vous d'abord ?</summary>

Sa description, ses messages d'erreur et ce qu'il accepte, dans cet ordre. Le modèle ne connaît de l'outil que ces textes. Dans notre essai, accepter une virgule a supprimé un tour sur cinq. Changer de modèle vient après. ([Les outils](#trois-jeux))

</details>

<details class="fiche-question">
<summary>Un agent qui a une mémoire vous connaît-il mieux au bout d'un mois ?</summary>

Il relit ce qu'il a écrit sur vous, ni plus ni moins. Si une erreur s'y est glissée, il la relira aussi, chaque jour. Le modèle, lui, est exactement le même qu'au premier jour. ([La mémoire](#memoire))

</details>

### Pièges à éviter

- **Accuser le modèle.** Avant d'en changer, lisez une session en entier, comme dans la figure de la [boucle](#boucle). La panne est souvent dans un outil, une description ou un message d'erreur.
- **Empiler les outils.** Chacun coûte des centaines de tokens et une occasion de se tromper. Quatre bons outils valent mieux que quarante.
- **Mettre une interdiction dans la consigne.** Un modèle peut l'oublier. Un `if` ne l'oublie pas.
- **Couper un résultat sans le dire.** Le modèle croira avoir tout lu. Écrivez toujours que la suite manque, et où la trouver.
- **Oublier de compter.** Tours, tokens écrits, tokens relus : ces trois nombres suffisent à comparer deux harness.

## Références

- Grootendorst, M. (2026). *A Visual Guide to Agent Harnesses*. <https://newsletter.maartengrootendorst.com/p/a-visual-guide-to-agent-harnesses> — **Ce qu'on y apprend :** cinq harness libres démontés pièce par pièce, avec plus de trente schémas. [Traduction française animée](https://lbourdois.github.io/blog/nlp/Harnais_agents/) par Loïck Bourdois.
- Yao, S. *et&nbsp;al.* (2022). *ReAct: Synergizing Reasoning and Acting in Language Models*. <https://arxiv.org/abs/2210.03629> — **Ce qu'on y apprend :** la boucle que suivent tous ces programmes.
- Wang, X. *et&nbsp;al.* (2024). *Executable Code Actions Elicit Better LLM Agents*. <https://arxiv.org/abs/2402.01030> — **Ce qu'on y apprend :** pourquoi laisser le modèle écrire un script plutôt qu'une suite d'appels.
- Pi. *Session File Format*. [docs/session-format.md](https://github.com/earendil-works/pi/blob/381a2d8eb62b9f7e4c710cf66aa516f8a92cb9bd/packages/coding-agent/docs/session-format.md) — **Ce qu'on y apprend :** la session en arbre, ligne par ligne.
- Pi. *Run Pi safely*. [docs/security.md](https://github.com/earendil-works/pi/blob/381a2d8eb62b9f7e4c710cf66aa516f8a92cb9bd/packages/coding-agent/docs/security.md) — **Ce qu'on y apprend :** pourquoi relire ce que fait un agent ne suffit pas à s'en protéger, et comment l'isoler.
- OpenCode. *Code Mode*. [packages/codemode](https://github.com/anomalyco/opencode/blob/34d8ded0c58dd66808c1d60e081e8c66da12a896/packages/codemode/README.md) — **Ce qu'on y apprend :** un interpréteur qui ne laisse passer que les outils prêtés.
- Hermes Agent. *Skills System*. [features/skills.md](https://github.com/NousResearch/hermes-agent/blob/0e427d788d253630d38a3a51cd76849e73cd6925/website/docs/user-guide/features/skills.md) — **Ce qu'on y apprend :** les skills lus à la demande, et l'accord avant écriture.
- OpenClaw. *Dreaming*. [concepts/dreaming.md](https://github.com/openclaw/openclaw/blob/a05ccb5b279d513b3248955fb79265d2dbd55c70/docs/concepts/dreaming.md) — **Ce qu'on y apprend :** les trois phases de la nuit et les six critères du tri.

[Revenir au début](#idee){.fiche-suite .est-retour}

:::::

::::::

```{=html}
<script src="pas-a-pas.js" defer></script>
```
