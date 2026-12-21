---
title: "Séance 5 — Traverser les neuf étapes"
subtitle: "Cours détaillé du laboratoire · assistant d'étude statistique sourcée"
date: 2026-12-21
toc: true
toc-depth: 2
---

20 et 21 décembre 2026 · deux demi-séances, trois heures de travail · le vrai modèle, `gemma4-26b-moe`, sur le serveur du SSP Cloud

> **En bref.** Ce chapitre reprend la séance 5 du laboratoire, menée en deux demi-séances : les blocs 0 à 3 le 20 décembre, les blocs 4 à 9 le 21. La première demi-séance a fait écrire au vrai modèle, pour la première fois, des textes à identifiants : `{{F03}}` au lieu de « 25,1 Md€ ». Sur seize sujets, le contrôleur a accepté huit premiers jets, et les seize sujets au deuxième tour, le modèle n'ayant reçu que les motifs de refus. Mais le modèle déclare mal les relations des évolutions : trois sur douze, contre sept parts sur sept. La cause la plus probable est dans nos propres consignes, dont l'une donne en exemple « une évolution de {{F05}} », sans relation. La seconde demi-séance a mis les neuf étapes du projet dans un graphe complet, et produit le livrable du jalon L1 : une note d'une page, en Word, chaque chiffre tracé au verso. Une commande la produit, l'humain décide trois fois, et la note se rejoue à l'octet près. Elle a passé tous les contrôles avec deux défauts de rédaction que seule la relecture a vus. Je l'ai gardée telle quelle : la note produite est un premier jet aux chiffres tracés, et la version diffusée sera reprise par un humain.

## Comment lire ce cours

### Organisation d'un chapitre

Chaque chapitre correspond à un bloc de la séance. Tous suivent le plan des chapitres précédents :

- **Ce que nous avons fait** : l'étape, concrètement, avec la commande ou le fichier concerné.
- **Pourquoi cette étape** : le problème qu'elle résout, et d'où vient la pratique.
- **Comment ça marche** : le mécanisme, au niveau technique nécessaire pour le comprendre vraiment.
- **Ce que nous avons observé** : nos résultats, et ce qu'ils permettent ou non de conclure.
- **Ce qui m'a posé problème, et ce que j'ai compris**, quand une réponse de ma part était fausse ou incomplète.
- **Pièges et bonnes pratiques**, dont ceux dans lesquels je suis tombée.
- **Pour vérifier que vous avez compris** : deux questions. Le corrigé est à l'annexe E.
- **Références** : deux ou trois lectures, avec ce que chacune apporte. L'annexe F les rassemble.

### Les encadrés

> **À retenir.** Les idées essentielles du chapitre.

> **Attention.** Un piège qui coûte cher s'il n'est pas vu à temps.

> **Définition.** Un terme employé pour la première fois. Le glossaire de l'annexe D les reprend tous.

> **Décision.** Un choix fait pendant la séance, avec ses raisons.

### Le niveau attendu

Le cours suppose lus les chapitres des séances 1 à 4 : l'enveloppe d'appel, le journal et le rejeu, le préenregistrement, le graphe d'états, et surtout le registre de faits de la séance 4, avec ses identifiants, ses relations et son contrôleur.

## Le fil rouge

Le projet vise un assistant qui conduit une question jusqu'à une étude statistique publiable et sourcée. Une règle commande toute l'architecture : **le modèle ne calcule aucun chiffre et n'en cite aucun de mémoire**.

La séance 4 a posé le cœur de cette garantie. Chaque nombre publiable est un fait du registre, écrit par R et revérifié par Python. Le modèle ne voit aucune valeur : il cite des identifiants, `{{F03}}` ou `{{F10 = part(F09, F03)}}`, que le contrôleur vérifie avant que le code n'écrive les valeurs. Mais tout cela n'avait rencontré qu'un faux serveur, programmé pour se tromper puis obéir.

La séance 5 pose deux questions. Le vrai modèle sait-il écrire ainsi, et où se trompe-t-il ? Et peut-on, d'une seule commande, aller de la question à une note d'une page, chaque chiffre tracé ?

Les réponses tiennent en une phrase, qui prolonge la leçon de la séance 4 : **le code garantit les chiffres, la relecture garantit les phrases**. La séance en ajoute une seconde, apprise à nos dépens : une explication séduisante se soumet aux données avant de s'écrire.

## La séance en une page

La séance a deux moitiés. La première **mesure** : avant de confier la rédaction au vrai modèle, on mesure ce qu'il sait faire, avec des règles de décision fixées d'avance. La seconde **construit** : la chaîne complète, de la spécification de la note au document Word. Voici cette chaîne, dans l'ordre où elle s'exécute.

<!-- largeurs: 6,40,16,38 -->
| N° | Ce qui se passe | Qui agit | Ce qui est garanti |
| --- | --- | --- | --- |
| 1 | Une spécification décrit la note : titre, sections, questions, budgets de mots, figure | moi, puis le code | aucune note ne part d'une demande mal formée |
| 2 | Le code vérifie tout ce qu'il peut : faits frais et diffusables, tests, commit poussé, figure dessinée | le code | rien ne coûte un appel tant qu'une base est fausse |
| 3 | Je fige la spécification | moi | la note décrite est celle qui sera produite |
| 4 | Le modèle écrit les phrases, avec des identifiants | le modèle | il ne voit aucune valeur, il ne peut pas en recopier une de travers |
| 5 | Le contrôleur vérifie identifiants et relations, et renvoie ses motifs au modèle | le code | une relation fausse ne passe pas |
| 6 | Le code écrit les chiffres, je lis et je décide | le code, puis moi | les chiffres sont justes ; le sens des phrases, c'est ma lecture |
| 7 | Le code assemble le document, traçabilité au verso | le code | chaque chiffre a sa source, son script et son commit |
| 8 | Tout se rejoue, et la CI revérifie à chaque envoi | le code, GitHub | on peut toujours retrouver d'où vient chaque chiffre |

> **À retenir.** Le code vérifie avant, le modèle écrit des mots, le code écrit les chiffres, l'humain lit et décide. Les branches, la CI, la fusion et l'étiquette servent une seule idée : pouvoir toujours retrouver d'où vient chaque chiffre.

## Plan du cours

<!-- largeurs: 8,30,62 -->
| N° | Chapitre | La question à laquelle il répond |
| --- | --- | --- |
| 1 | Reprendre | Comment retrouver un environnement et une clé sans rien écrire de secret ? |
| 2 | Parier avant de mesurer | Pourquoi écrire ses prédictions, et les règles de décision, avant le premier appel ? |
| 3 | Répéter, puis mesurer | Que prouve une répétition, et que faire quand un lancement échoue ? |
| 4 | Juger, puis lire | Pourquoi juger les refus avant de regarder les totaux ? |
| 5 | Ce que montrent les neuf phrases | Pourquoi le modèle oublie-t-il les relations des évolutions ? |
| 6 | Le graphe complet | Pourquoi tout contrôler avant d'appeler le modèle ? |
| 7 | Faire échouer chaque garde-fou | Comment tester ce qui touche à l'historique git ? |
| 8 | La spécification et la figure | Pourquoi figer une spécification, et tracer une figure comme un fait ? |
| 9 | L'intégration continue | Que vérifie une machine neuve à chaque envoi ? |
| 10 | Une commande, une note | Que garantit la note, et que ne garantit-elle pas ? |
| 11 | Clore | Qui valide, et que doit garder la fusion ? |
| — | Les décisions de la séance, et la suite | La consigne n° 3, deux contrôles à ajouter, la note reprise par un humain, la séance 6 |
| A à F | Annexes | Chiffres et paris ; incidents ; commits ; glossaire ; corrigé ; bibliographie |

## Chapitre 1 — Reprendre

### Ce que nous avons fait

1. **Une branche pour la séance,** `jour-5`, partie de `main` au commit de fusion de la séance 4, `f93febc`.
2. **L'environnement virtuel,** retrouvé puis synchronisé avec uv sur la liste figée : 41 paquets vérifiés, LangGraph 1.2.24.
3. **R et ses paquets :** `jsonlite` 2.0.0 et `ggplot2` 4.0.5, que la figure de la note utilisera.
4. **Le paquet de la séance,** déposé et décompressé : six fichiers modifiés, huit nouveaux.
5. **Les variables du vrai serveur.** L'adresse est relue dans `mesures/capacites.json`, sans jamais s'afficher. La clé se tape en dernier, à une invite qui ne montre rien.
6. **Le registre,** revérifié : 17 faits, schéma valide, version `a6398c75004b`, tous frais et diffusables.

Le 21 décembre, pour la seconde demi-séance, le terminal a été rechargé de la même façon, et la clé testée sans appeler le modèle : le serveur a répondu `HTTP 200` à la demande de la liste de ses modèles.

### Pourquoi cette étape

- **Une clé est une configuration, pas du code.** La méthode des douze facteurs (Wiggins, 2011) range parmi la configuration tout ce qui varie d'un déploiement à l'autre, identifiants d'accès aux services compris. Elle demande de la séparer strictement du code, et de la passer par des variables d'environnement. Ici, la clé ne vit que dans le terminal qui l'a reçue : jamais dans un fichier, jamais dans un commit, jamais dans notre conversation. Avant chaque envoi sur GitHub, une commande vérifie qu'elle n'apparaît nulle part dans l'historique.
- **Un environnement se reconstruit, une liste figée se garde.** Sandve et ses coauteurs (2013) demandent d'archiver les versions exactes de tous les programmes utilisés. La commande `uv pip sync` installe exactement la liste figée, et retire ce qui n'y figure pas : l'environnement du jour 5 est celui du jour 3, paquet pour paquet.

### Comment ça marche

La clé est lue par `read -rsp "Clé d'API : " LLM_CLE`. L'option `-s` n'affiche rien de ce qui est tapé, `-r` garde les barres obliques telles quelles, `-p` affiche l'invite. Cette ligne doit être la **dernière** du bloc collé dans le terminal. Sinon, `read` pourrait prendre la ligne collée suivante pour la clé.

L'adresse, elle, est lue par Python dans `mesures/capacites.json`, et passée à `export` sans être affichée. La ligne `[ -n "$LLM_URL" ] && echo "adresse du serveur lue, sans l'afficher"` vérifie qu'elle existe, sans l'écrire.

Pour tester une clé sans appeler le modèle, `curl` demande au serveur la liste de ses modèles et n'affiche que le code de réponse : `200`, la clé est acceptée ; `401`, elle est refusée. L'option `-s` de `curl` tait aussi les messages d'erreur, qui pourraient contenir l'adresse.

### Ce que nous avons observé

Tout était conforme du premier coup, le 20 comme le 21 décembre. La version de `ggplot2` installée sur mon service, 4.0.5, est plus récente que celle avec laquelle la figure avait été répétée : le script a dessiné la figure sans erreur ni avertissement.

### Pièges et bonnes pratiques

- **Coller la clé ailleurs que dans le terminal.** Une clé collée dans une conversation ou un fichier doit être considérée comme divulguée, et remplacée.
- **Mettre `read` au milieu d'un bloc collé.** La clé serait la ligne suivante du bloc, pas celle que l'on tape.
- **Afficher l'adresse pour la vérifier.** `[ -n "$LLM_URL" ]` suffit : la présence se vérifie sans affichage.

> **À retenir.** La clé et l'adresse sont de la configuration : elles vivent dans le terminal, jamais dans le code. L'environnement se jette ; la liste figée se garde.

### Pour vérifier que vous avez compris

1. Pourquoi la ligne `read -rsp` doit-elle être la dernière du bloc collé ?
2. Pourquoi ne pas ranger la clé dans un fichier `.env` commité avec le reste ?

### Références

- Wiggins, A. (2011). *The Twelve-Factor App*, facteur III : « Config ». https://12factor.net/config — **Ce qu'on y apprend :** séparer strictement la configuration du code, identifiants d'accès compris, et la passer par l'environnement.
- Sandve, G. K., Nekrutenko, A., Taylor, J., et Hovig, E. (2013). *Ten Simple Rules for Reproducible Computational Research*. PLoS Computational Biology, 9(10), e1003285. — **Ce qu'on y apprend :** archiver les versions exactes des programmes, et garder la trace de chaque résultat.

## Chapitre 2 — Parier avant de mesurer

### Ce que nous avons fait

1. **Les seize sujets du cas 8,** `s01` à `s16` : chacun est une question, avec les faits du registre qui lui sont affectés. Deux sont des pièges, `s09` et `s11`, où F15 et F11 sont dans la même fiche.
2. **Ce que reçoit le modèle pour `s09`.** La fiche signale, à la ligne de F15 : « Relation non documentée : ne le rapporte à aucun montant. » La question, elle, invite à rapporter F15 à F11 et F09. C'est exactement l'erreur du premier jet de Q2 à la séance 3, qui présentait 90,6 % comme la part de 15,8 Md€ dans 17,7 Md€.
3. **Le plan du cas 8,** relu jusqu'à ses règles de décision.
4. **Le nom de la campagne,** daté avant tout appel : `2026-12-20-gemma4-26b-moe-identifiants`.
5. **Sept paris,** écrits dans `banc/PLAN.md`, puis commités avec le cas et le plan, avant le premier appel.

### Pourquoi cette étape

- **Prédire avant, pour pouvoir être démenti.** Nosek et ses coauteurs (2018) distinguent la prédiction, faite avant de voir les données, de la « postdiction », qui les explique après coup. Seule la première peut échouer, donc seule elle apprend quelque chose. Le préenregistrement fixe le plan d'analyse avant les données.
- **Ne pas inventer l'hypothèse après le résultat.** Kerr (1998) a nommé HARKing le fait de présenter comme une hypothèse de départ ce qu'on a trouvé en regardant les résultats. Ici, le commit des règles et des paris avant le premier appel le rend impossible : l'historique git date chaque étape.
- **Un pari est une prévision chiffrée.** Tetlock et Gardner (2015) montrent qu'on apprend à prévoir en écrivant des prévisions précises, puis en les comparant aux résultats. « Plutôt bien » ne peut pas être démenti ; « 14 sur 16 » le peut.

### Comment ça marche

Le plan pose trois questions. À chacune, une règle fixée d'avance répond, quel que soit le résultat :

<!-- largeurs: 30,36,34 -->
| Question | Mesure | Règle de décision |
| --- | --- | --- |
| Le modèle écrit-il des textes que le contrôleur accepte ? | sujets acceptés en trois tours au plus | au moins 15 sur 16 : `MAX_TOURS = 3` reste |
| Déclare-t-il la relation d'un taux qu'il rapporte à un montant ? | part des taux cités avec un montant qui portent leur relation dès le premier jet | au moins 80 % : la consigne n° 3 est confirmée ; sinon, elle est à revoir |
| La règle de phrase refuse-t-elle à tort ? | refus jugés « à tort », à la main | deux ou plus : la règle est à affiner à la séance 6 |

Un pari s'écrit ainsi : une valeur, puis sa raison. Les sept questions portaient sur les premiers jets acceptés, la classe d'anomalie la plus fréquente, la part des taux portant leur relation, les sujets refusés après trois tours, les refus « à tort », le piège, et la note de la seconde demi-séance. L'annexe A les donne avec leurs résultats.

### Ce que nous avons observé

Mes valeurs : 14 premiers jets acceptés sur 16 ; `relation_non_declaree` comme classe la plus fréquente ; 80 à 94 % des taux avec leur relation ; un sujet refusé après trois tours ; deux refus « à tort » ; le piège déclaré au moins une fois ; pour la note, quatre tours de rédaction en tout, et plus d'une page.

### Ce qui m'a posé problème, et ce que j'ai compris

Je n'ai pas compris d'emblée le pari n° 3. L'exemple l'a éclairé : dans « L'industrie reçoit {{F09}}, soit {{F10 = part(F09, F03)}} des paiements », le taux porte sa relation ; dans « soit {{F10}} des paiements », il ne la porte pas. Le pari demandait quelle part des taux serait écrite de la première façon.

Pour aller vite, j'ai donné mes valeurs, et l'IA a rédigé les raisons. Le plan le dit en toutes lettres. C'est une limite : une raison qui n'est pas la mienne m'apprend moins quand le pari est perdu, puisque je ne sais pas si c'est elle qui m'a trompée. Mon premier pari n° 7, « au moins deux tours », n'était pas un pari : deux tours est le minimum possible, il ne pouvait pas être perdu. Je l'ai remplacé par un nombre précis.

### Pièges et bonnes pratiques

- **Un pari qui ne peut pas être perdu.** « Au moins le minimum » ne prédit rien.
- **Un pari sans raison.** Perdu, il ne dit pas où le raisonnement a dévié.
- **Choisir le seuil après avoir vu le résultat.** Un seuil de 80 % fixé après avoir vu 52,6 % ne déciderait plus rien.

> **À retenir.** On écrit les règles de décision et ses paris avant la mesure, et on les commite : l'historique prouve l'ordre. Un pari a une valeur qu'on peut démentir, et sa raison.

### Pour vérifier que vous avez compris

1. Pourquoi « au moins deux tours » n'est-il pas un pari ?
2. Que vaudrait la règle n° 2 si l'on choisissait son seuil après avoir vu le résultat ?

### Références

- Nosek, B. A., Ebersole, C. R., DeHaven, A. C., et Mellor, D. T. (2018). *The preregistration revolution*. PNAS, 115(11), p. 2600–2606. — **Ce qu'on y apprend :** la différence entre prédiction et postdiction, et ce que le préenregistrement protège.
- Kerr, N. L. (1998). *HARKing: Hypothesizing After the Results are Known*. Personality and Social Psychology Review, 2(3), p. 196–217. — **Ce qu'on y apprend :** pourquoi une hypothèse formulée après les résultats ne prouve rien.
- Tetlock, P. E., et Gardner, D. (2015). *Superforecasting: The Art and Science of Prediction*. Crown. — **Ce qu'on y apprend :** écrire des prévisions précises, puis les confronter aux résultats, pour apprendre à prévoir.

## Chapitre 3 — Répéter, puis mesurer

### Ce que nous avons fait

1. **Une répétition contre le faux serveur,** programmé pour glisser un mauvais dénominateur dans chaque premier jet qui cite un taux. Ses variables ne valaient que pour la commande qui les portait : celles du vrai serveur restaient en place.
2. **La vraie campagne.** Le premier lancement a été refusé par le serveur : seize appels, seize réponses `HTTP 401`. Ma clé n'était plus acceptée, et aucune réponse du modèle n'était arrivée.
3. **Le diagnostic, sans appeler le modèle :** la liste des modèles répondait `401` avec l'ancienne clé, `200` avec une nouvelle.
4. **Le nettoyage.** Le journal est revenu à l'état du commit des paris, le dossier de mesures du lancement refusé a été supprimé, et l'écart a été écrit dans le plan, puis commité avant de relancer.
5. **La relance :** seize essais, 24 appels en 17 secondes.
6. **Les mesures et le journal, commités avant lecture,** puis la campagne rejouée sans réseau ni clé : à l'identique.

### Pourquoi cette étape

- **Répéter avec une doublure.** Meszaros (2007) appelle doublure un composant qui en remplace un autre, coûteux ou imprévisible, le temps d'un test. Le faux serveur répond vite, toujours pareil, et se trompe exprès. La répétition prouve que la chaîne entière fonctionne, le cas, le contrôleur, le rapport et ses règles, avant de dépenser le moindre appel réel. Ses chiffres décrivent le faux serveur, pas le modèle.
- **Un écart au plan se déclare.** Claesen et ses coauteurs (2021) ont relu les vingt-sept premières études préenregistrées publiées par *Psychological Science* : deux seulement suivaient leur plan sans écart, et la plupart des écarts n'étaient pas déclarés. Un plan n'a pas à être suivi parfaitement ; ses écarts doivent être écrits. Ici, aucune réponse du modèle n'avait été vue : relancer sous le même nom était légitime, à condition de le dire.
- **Commiter avant de lire.** Le commit des mesures, avant toute lecture, date les résultats : personne, pas même moi, ne peut ensuite les retoucher sans que l'historique le montre.

### Comment ça marche

Chaque appel a une clé, calculée sur l'adresse du serveur, l'étiquette de l'appel et le corps de la requête. Le banc travaille en **mode reprise** : il relit dans le journal tout appel déjà fait, et ne renvoie que les appels absents, ou refusés pour une cause passagère (délai dépassé, trop de requêtes, erreur du serveur). Un refus `401` n'est pas passager. Sans nettoyage, la relance aurait relu les seize refus, au lieu de les renvoyer.

> **Définition.** Le **mode reprise** relit dans le journal les appels déjà faits, et n'envoie que les autres. Il permet de reprendre une campagne interrompue sans payer deux fois le même appel.

Le rejeu, lui, ne renvoie rien : il relit toutes les réponses dans le journal. S'il redonne exactement les mêmes fichiers de mesures, c'est que le rapport ne dépend que du journal et du code.

### Ce que nous avons observé

La répétition a donné ce que le faux serveur devait donner : 31 appels ; 1 premier jet accepté sur 16, les 16 au deuxième tour ; 20 taux sur 20 avec leur relation, mais 5 seulement exacts. La ligne des taux cités avec un montant affichait « aucun essai » : le faux serveur n'écrit jamais un taux et un montant dans la même phrase.

La vraie campagne, elle, a donné huit premiers jets acceptés et huit refusés. « Échoué », dans la sortie de la campagne, veut seulement dire « premier jet refusé » : le graphe est fait pour corriger.

### Pièges et bonnes pratiques

- **Lire le rapport avant de le commiter.** Commiter d'abord, lire ensuite.
- **Relancer sans nettoyer.** Le mode reprise relirait les refus.
- **Prendre les chiffres de la répétition pour ceux du modèle.** Ils décrivent ce que la doublure a été programmée pour faire.

> **À retenir.** Une répétition prouve la chaîne, pas le modèle. Un écart au plan se déclare et se commite avant de relancer. Les mesures se commitent avant d'être lues.

### Pour vérifier que vous avez compris

1. Pourquoi une simple relance n'aurait-elle pas renvoyé les seize appels refusés ?
2. Pourquoi ce premier lancement refusé ne compromet-il pas le préenregistrement ?

### Références

- Meszaros, G. (2007). *xUnit Test Patterns: Refactoring Test Code*. Addison-Wesley. — **Ce qu'on y apprend :** les doublures de test, qui remplacent un composant coûteux ou imprévisible.
- Claesen, A., Gomes, S., Tuerlinckx, F., et Vanpaemel, W. (2021). *Comparing dream to reality: an assessment of adherence of the first generation of preregistered studies*. Royal Society Open Science, 8(10), 211037. — **Ce qu'on y apprend :** les écarts au plan sont la règle ; c'est leur déclaration qui fait la transparence.

## Chapitre 4 — Juger, puis lire

### Ce que nous avons fait

1. **Les neuf phrases refusées par la règle de phrase,** jugées une à une, avant de lire le reste du rapport.
2. **Mes jugements,** écrits dans le plan, puis commités avec la lecture : les neuf « à raison ».
3. **La lecture du rapport,** règle par règle, puis pari par pari.

### Pourquoi cette étape

- **Juger avant de voir les totaux.** Nickerson (1998) décrit le biais de confirmation : une fois une conclusion en tête, on cherche et on pèse les indices qui la confirment. Si j'avais lu le total avant de juger, chaque jugement aurait pu pencher vers la décision qu'il entraîne. Juger d'abord, à l'aveugle, protège la mesure faite à la main.
- **Un intervalle, pas seulement un pourcentage.** Sur seize ou dix-neuf essais, un pourcentage seul trompe. L'intervalle de Wilson (1927) donne l'étendue des valeurs compatibles avec ce qu'on a observé. C'est lui que la règle de décision regarde.

### Comment ça marche

La règle de phrase refuse un taux à relation documentée, cité seul, dans une phrase qui cite aussi un montant. Elle sert la consigne n° 3 : quand une phrase rapporte un taux à un montant, la relation doit être écrite, pour que le code vérifie que le taux colle aux montants. Le critère préenregistré pour juger un refus est le suivant :

- la phrase **rapporte** le taux au montant qu'elle cite : la relation était due, le refus est **à raison** ;
- la phrase **juxtapose** deux constats, le taux portant sur autre chose que le montant : la relation n'avait pas de sens, le refus est **à tort**.

Les neuf phrases avaient toutes la même forme : un montant, puis « soit », « avec » ou « ce qui représente » une évolution. Dans les neuf, le montant est un opérande du taux : le taux est l'évolution de ce montant-là.

### Ce que nous avons observé

<!-- largeurs: 50,28,22 -->
| Mesure | Résultat | Intervalle de Wilson |
| --- | --- | --- |
| Premiers jets acceptés par le contrôleur | 8 sur 16 | 28,0 % à 72,0 % |
| Sujets acceptés au deuxième tour au plus tard | 16 sur 16 | 80,6 % à 100 % |
| Sujets encore refusés après trois tours | 0 | — |
| Taux à relation documentée, cités au premier jet avec leur relation | 10 sur 20, tous exacts | 29,9 % à 70,1 % |
| Taux cités avec un montant, avec leur relation | 10 sur 19 | 31,7 % à 72,7 % |
| Phrases refusées par la règle de phrase | 9, toutes jugées à raison | — |

Les anomalies des premiers jets : `relation_non_declaree` dans sept, `relation` dans un. Ce dernier est le piège `s09` : le modèle y a déclaré la relation fausse `F15 = part(F11, F09)`. Le contrôleur l'a refusée avec son motif, et le modèle l'a corrigée au deuxième tour. En `s11`, il ne l'a pas déclarée.

Les trois règles ont décidé :

> **Décision.** `MAX_TOURS = 3` reste : les seize sujets sont acceptés en trois tours au plus. La consigne n° 3 est à revoir : même la borne haute de l'intervalle, 72,7 %, reste sous 80 %. La règle de phrase est gardée : aucun refus n'est à tort.

Mes paris : deux gagnés, la classe la plus fréquente et le piège ; quatre perdus, les premiers jets acceptés (14 contre 8), la part des taux (80 à 94 % contre 52,6 %), les sujets refusés après trois tours (1 contre 0) et les refus à tort (2 contre 0). Le septième portait sur la note.

### Ce qui m'a posé problème, et ce que j'ai compris

J'ai d'abord jugé les neuf refus « à tort », avec pour raison : « il y a un lien ». Ma raison disait l'inverse de mon verdict. Un lien entre le taux et le montant, c'est justement le cas où la relation doit être écrite. « À tort » porte sur la règle, pas sur la phrase : une phrase vraie et bien écrite peut être refusée à raison, si elle omet la relation qu'elle doit déclarer. Une fois le critère relu, j'ai jugé les neuf « à raison ».

### Pièges et bonnes pratiques

- **Confondre la qualité d'une phrase et la justesse d'un refus.** La question n'est pas « la phrase est-elle bonne ? », mais « la relation était-elle due ? ».
- **Lire le total avant de juger.**
- **Lire un pourcentage sans son intervalle.** 52,6 % sur dix-neuf taux, c'est « entre un tiers et trois quarts ».

> **À retenir.** Ce qui se juge à la main se juge avant de voir les totaux. Un refus « à raison » peut frapper une phrase vraie. Une règle décide sur l'intervalle, pas sur le seul pourcentage.

### Pour vérifier que vous avez compris

1. Une phrase vraie et bien écrite peut-elle être refusée « à raison » par la règle de phrase ?
2. Pourquoi l'intervalle de 10 sur 19 suffit-il à trancher la règle n° 2, sans attendre d'autres essais ?

### Références

- Nickerson, R. S. (1998). *Confirmation Bias: A Ubiquitous Phenomenon in Many Guises*. Review of General Psychology, 2(2), p. 175–220. — **Ce qu'on y apprend :** les formes du biais de confirmation, et pourquoi une conclusion déjà en tête oriente le jugement.
- Wilson, E. B. (1927). *Probable Inference, the Law of Succession, and Statistical Inference*. Journal of the American Statistical Association, 22(158), p. 209–212. — **Ce qu'on y apprend :** l'intervalle d'une proportion, juste même sur de petits échantillons.

## Chapitre 5 — Ce que montrent les neuf phrases

### Ce que nous avons fait

1. **Un constat :** les neuf phrases refusées écrivent toutes « une évolution de {{Fxx}} ». C'est mot pour mot l'exemple de la consigne n° 2.
2. **Une explication forte, annoncée par l'IA :** si la contradiction entre les consignes explique tout, les dix relations déclarées sont toutes des parts, et aucune évolution n'a la sienne.
3. **Une vérification par un script,** qui comptait les relations déclarées par sorte de taux, et n'écrivait cette explication dans l'ADR que si les données la confirmaient.
4. **Le réexamen de l'ADR-005,** complété avec ce que les données disent vraiment.

### Pourquoi cette étape

- **Les exemples pèsent plus que les règles.** Min et ses coauteurs (2022) montrent que les modèles tirent surtout de leurs exemples leur forme, bien plus que la correspondance entre la question et la réponse. Un exemple placé dans une consigne est une démonstration de ce genre : sa forme se recopie. La consigne n° 2 montre « une évolution de {{F05}} », sans relation, et le modèle l'a reprise.
- **Une explication doit pouvoir être démentie.** Popper (1959) fait de la réfutabilité le critère d'une hypothèse scientifique : elle doit interdire quelque chose. L'explication forte interdisait toute évolution avec sa relation. Trois cas ont suffi à la démentir.
- **Un vérificateur extérieur, plutôt que l'autocorrection.** Kambhampati et ses coauteurs (2024) proposent d'entourer le modèle de vérificateurs extérieurs, qui jugent ses propositions et lui renvoient leurs critiques. Huang et ses coauteurs (2024) montrent qu'un modèle ne corrige pas son raisonnement seul, sans retour extérieur. Notre contrôleur est un tel vérificateur : du code, précis, dont le motif suffit au modèle pour se corriger.

### Comment ça marche

Deux consignes se rencontrent dans chacune des neuf phrases :

<!-- largeurs: 16,84 -->
| Consigne | Ce qu'elle dit |
| --- | --- |
| n° 2 | « N'écris ni unité, ni signe, ni « hausse » ou « baisse » devant un identifiant : le code écrit la valeur avec son unité et son signe. Pour une évolution, écris « une évolution de {{F05}} ». » |
| n° 3 | « Quand une phrase rapporte un taux (part ou évolution) à un montant ou à un effectif, écris la relation du taux telle que la fiche la donne : {{F10 = part(F09, F03)}}. » |

La consigne n° 2 répond à un vrai problème, vu à la séance 4 : le modèle ne voit pas les valeurs, donc il ne sait pas si une évolution monte ou descend ; « une évolution de » le dispense de le deviner. Mais son exemple n'écrit pas la relation. Dès qu'une évolution est citée à côté de son montant, les deux consignes se contredisent, et l'exemple concret l'emporte sur la règle abstraite.

### Ce que nous avons observé

<!-- largeurs: 30,30,40 -->
| Sorte de taux | Avec leur relation, quand un montant est cité | Intervalle de Wilson |
| --- | --- | --- |
| Parts | 7 sur 7 | 64,6 % à 100 % |
| Évolutions | 3 sur 12 | 8,9 % à 53,2 % |

L'explication forte est démentie : trois évolutions portaient leur relation. La garde du script a refusé de l'écrire dans l'ADR. Ce qui tient est plus modeste et plus solide. L'écart entre parts et évolutions est net, puisque leurs intervalles ne se recouvrent pas, et les neuf évolutions sans relation reprennent toutes la forme de l'exemple. La contradiction entre les consignes reste l'hypothèse la plus probable, à éprouver à la séance 6.

Le modèle, lui, a corrigé chacune de ses fautes au deuxième tour, piège compris, sur la seule foi des motifs du contrôleur. Dans la note du lendemain, au chapitre 10, les deux évolutions citées portaient leur relation : deux sur deux, mais sur un seul essai, qui ne dit rien de la fréquence.

### Ce qui m'a posé problème, et ce que j'ai compris

Cette contradiction vient de nos consignes, écrites à la séance 4 par l'IA, qui ne l'avait pas vue. Le modèle n'a donc pas vraiment désobéi : il a suivi l'exemple qu'on lui donnait. Quand un modèle se trompe de façon régulière, il faut d'abord relire ce qu'on lui demande.

### Pièges et bonnes pratiques

- **Prendre une explication séduisante pour un résultat.** Elle s'écrit quand les données la confirment ; sinon, on écrit ce qui tient.
- **Corriger les consignes sans remesurer.** Le changement de l'exemple est une nouvelle hypothèse ; il se mesure par une campagne préenregistrée.

> **À retenir.** Un modèle recopie la forme de ses exemples. Une explication s'écrit quand les données la confirment, et une garde dans le code peut l'imposer. Un vérificateur extérieur et précis suffit au modèle pour se corriger.

### Pour vérifier que vous avez compris

1. Qu'est-ce qui, dans les données, a démenti l'explication forte ?
2. Comment éprouver l'hypothèse de la contradiction à la séance 6 ?

### Références

- Min, S., Lyu, X., Holtzman, A., Artetxe, M., Lewis, M., Hajishirzi, H., et Zettlemoyer, L. (2022). *Rethinking the Role of Demonstrations: What Makes In-Context Learning Work?* Actes d'EMNLP 2022, p. 11048–11064. — **Ce qu'on y apprend :** les modèles tirent surtout de leurs exemples leur forme.
- Popper, K. R. (1959). *The Logic of Scientific Discovery*. Hutchinson. — **Ce qu'on y apprend :** une hypothèse vaut par ce qu'elle interdit, donc par ce qui pourrait la démentir.
- Kambhampati, S., et coauteurs (2024). *Position: LLMs Can't Plan, But Can Help Planning in LLM-Modulo Frameworks*. Actes d'ICML 2024, PMLR 235, p. 22895–22907. — **Ce qu'on y apprend :** entourer le modèle de vérificateurs extérieurs qui jugent ses propositions et lui renvoient leurs critiques.

## Chapitre 6 — Le graphe complet

### Ce que nous avons fait

1. **La lecture de `docs/note.md`,** qui décrit les neuf étapes de la note, ce qui arrête chacune, et le jour où elle sera approfondie.
2. **La lecture du code de la note,** dans `note/` : la spécification, les contrôles sans modèle, les nœuds, le graphe, l'assemblage et le document Word.
3. **Le dessin du graphe,** écrit par Python dans `docs/note-graphe.md` : aucun caractère invisible, quatorze nœuds, neuf arêtes vers l'arrêt.

### Pourquoi cette étape

- **Un flux de travail, pas un agent libre.** Schluntz et Zhang (2024) distinguent les flux de travail, où le code fixe le chemin et le modèle remplit des étapes, des agents, où le modèle choisit lui-même son chemin. La note est un flux de travail : un seul nœud appelle le modèle, `rediger`.
- **Contrôler avant de payer.** Les étapes 1, 2 et 4 à 8 sont du code, exécuté avant le premier appel. Une base fausse arrête la note avant qu'elle ne coûte un appel, et avant qu'un texte ne soit écrit dessus.
- **Les étapes classiques d'un système qui écrit.** Reiter et Dale (2000) décomposent la génération de texte à partir de données en trois temps : déterminer le contenu, planifier le document, réaliser les phrases. La spécification fixe le contenu, l'étape 8 le plan, et la réalisation se partage : le modèle choisit les mots, le code écrit les nombres.

### Comment ça marche

<!-- largeurs: 22,18,60 -->
| Étape | Nœud | Arrête la note si… |
| --- | --- | --- |
| 1. Cadrage | `cadrer` | la spécification est mal formée, écrit un nombre dans un titre, ou n'est pas commitée |
| 2. Rigueur mathématique | `calculer` | un fait de la note est inconnu, non diffusable ou périmé |
| 3. Spécification figée | `figer` | je ne la fige pas, ou elle a changé depuis sa lecture |
| 4. Ossature | `ossature` | un script n'est pas commité, ou un commit de calcul n'est pas dans l'historique |
| 5. Tests et versions | `tester` | un des vingt-neuf cas échoue, ou une version diffère de la liste figée |
| 6. Intégration continue | `integrer` | le workflow n'est pas commité, ou le commit n'est pas poussé |
| 7. Visualisations | `figurer` | le script R de la figure échoue |
| 8. Plan | `planifier` | — |
| 9. Rédaction | `rediger` à `assembler` | une section reste refusée après trois tours, je l'abandonne, ou quelque chose a changé depuis une décision |

Après `planifier`, le graphe de la séance 4 tourne une fois par section : `rediger`, `verifier`, `valider`. Le budget de mots de chaque section vient de la spécification : `verifier` compte les mots du texte rendu, et renvoie au modèle un texte trop long.

### Ce que nous avons observé

Le dessin contient les quatorze nœuds et les neuf arêtes vers `arreter` : chacune des huit étapes de contrôle, et la validation, peut arrêter la note.

### Pièges et bonnes pratiques

- **Croire le graphe fini.** Il est grossier, exprès : la spécification est écrite à la main, le plan n'a qu'un format, la figure qu'un gabarit. Chaque étape a son jour, dans `docs/note.md`.

> **À retenir.** Le code fixe le chemin, le modèle remplit une étape. Tout ce qui peut être contrôlé l'est avant le premier appel.

### Pour vérifier que vous avez compris

1. Pourquoi l'étape 5, les tests, vient-elle avant l'appel au modèle ?
2. Quelle étape de la note correspond à la « détermination du contenu » de Reiter et Dale ?

### Références

- Schluntz, E., et Zhang, B. (2024). *Building effective agents*. Billet technique, 19 décembre 2024. — **Ce qu'on y apprend :** la différence entre flux de travail et agents, et les portes de contrôle programmées.
- Reiter, E., et Dale, R. (2000). *Building Natural Language Generation Systems*. Cambridge University Press. — **Ce qu'on y apprend :** les étapes d'un système qui écrit à partir de données, du choix du contenu à la réalisation des phrases.

## Chapitre 7 — Faire échouer chaque garde-fou

### Ce que nous avons fait

1. **Les huit comportements de la note,** éprouvés par `verifier_note.py` contre le faux serveur, dans un dépôt d'essai.
2. **Le commit du graphe complet et de ses tests :** treize fichiers.

### Pourquoi cette étape

- **Un garde-fou qu'on n'a jamais vu se déclencher ne prouve rien.** Cinq des huit comportements sont des arrêts : chacun sème une faute et vérifie que la note s'arrête à la bonne étape, sans appeler le modèle. C'est l'idée de DeMillo, Lipton et Sayward (1978) : juger des tests aux fautes semées exprès qu'ils détectent.
- **Un dépôt jetable, pour tester ce qui touche à git.** L'ossature et l'intégration interrogent l'historique. Les tester sur mon dépôt le modifierait : le test construit un dépôt d'essai, avec son dépôt distant, et y joue chaque situation. C'est une installation de test au sens de Meszaros (2007), construite pour un test et jetée après.
- **Le rejeu, preuve de reproductibilité.** Lamb et Zacchiroli (2022) appellent constructions reproductibles les chaînes qui redonnent, à partir des mêmes sources, un résultat identique au bit près : n'importe qui peut alors vérifier qu'un fichier vient bien de ses sources.

### Comment ça marche

Le test crée, dans `/tmp`, un dépôt git avec un registre d'essai, un dépôt distant local et deux faux serveurs, l'un qui se trompe et l'autre non. Puis il sème les fautes, une par comportement : une spécification mal formée, un octet de plus dans une donnée, un commit de calcul inventé, un commit non poussé, un texte trop long.

### Ce que nous avons observé

```text
1. Spécification mal formée : arrêt à l'étape 1, sans appel au modèle : vérifié.
2. Fait périmé : arrêt à l'étape 2, avant le gel, sans appel au modèle : vérifié.
3. Gel : arrêt pour la décision humaine ; spécification changée avant le gel, refusée : vérifié.
4. Provenance orpheline : arrêt à l'étape 4, sans appel au modèle : vérifié.
5. Commit non poussé : arrêt à l'étape 6, sans appel au modèle : vérifié.
6. Note complète : deux sections corrigées seules au tour 2, validées ; document écrit, chaque nombre du recto tracé : vérifié.
7. Note rejouée sans réseau ni clé : document identique : vérifié.
8. Budget de mots : texte trop long renvoyé au modèle, raccourci au tour 2 : vérifié.

Les huit comportements de la note sont vérifiés.
```

### Pièges et bonnes pratiques

- **Lancer le test hors de la racine du dépôt.** Python ne trouverait ni `note` ni `registre`.
- **Tester l'historique sur son propre dépôt.** Un test qui modifie le dépôt qu'il teste n'est plus rejouable.

> **À retenir.** Chaque garde-fou se voit échouer une fois. Ce qui touche à l'historique se teste dans un dépôt jetable. Un document reproductible se rejoue à l'octet près.

### Pour vérifier que vous avez compris

1. Pourquoi le test construit-il son propre dépôt git au lieu d'utiliser le mien ?
2. Que prouve le comportement 7, et que ne prouve-t-il pas ?

### Références

- DeMillo, R. A., Lipton, R. J., et Sayward, F. G. (1978). *Hints on Test Data Selection: Help for the Practicing Programmer*. Computer, 11(4), p. 34–41. — **Ce qu'on y apprend :** juger des tests aux fautes semées qu'ils détectent.
- Meszaros, G. (2007). *xUnit Test Patterns: Refactoring Test Code*. Addison-Wesley. — **Ce qu'on y apprend :** les installations de test, construites pour un test et détruites après.
- Lamb, C., et Zacchiroli, S. (2022). *Reproducible Builds: Increasing the Integrity of Software Supply Chains*. IEEE Software, 39(2), p. 62–70. — **Ce qu'on y apprend :** pourquoi un résultat identique au bit près permet de vérifier sa provenance.

## Chapitre 8 — La spécification et la figure

### Ce que nous avons fait

1. **La spécification de la note n° 1,** relue : deux sections, `montant` (question Q1, 90 mots au plus) et `beneficiaires` (question Q2, 120 mots au plus), et une figure.
2. **Son commit, avec le script de la figure.**
3. **La figure dessinée à la main,** pour la voir avant la note : « Figure écrite dans sorties/figures/secteurs.png (commit d5defe5) ». Sept secteurs, l'industrie en tête avec 17,7 milliards d'euros.

### Pourquoi cette étape

- **Une spécification se discute, puis se fige.** Parnas et Clements (1986) recommandent d'écrire ce qu'un système doit faire dans un document qu'on relit, qu'on corrige, puis qu'on tient à jour : on le fige pour construire, et on le change délibérément. Ici, le gel garde l'empreinte de la spécification : si elle change après, la note ne s'assemble pas.
- **Une figure est un calcul, et se trace comme un fait.** Wickham (2010) décrit un graphique comme une grammaire : des données, des correspondances entre variables et attributs visuels, des objets géométriques, des échelles. `ggplot2` en est l'outil. Comme un fait, la figure note sa provenance, au sens du modèle PROV du W3C (Moreau et Missier, 2013) : l'entité produite, l'activité qui l'a produite, ce dont elle dépend.

### Comment ça marche

Le script refuse de dessiner si ses entrées diffèrent du dernier commit. Il écrit, à côté de l'image, un fichier JSON : le script, le commit, l'empreinte SHA-256 de chaque entrée, les versions de R et de `ggplot2`. Il n'y écrit pas l'heure : le même commit redonne la même figure, à l'octet près, ce que le rejeu de la note exige.

### Ce que nous avons observé

La figure s'est dessinée du premier coup, avec la version 4.0.5 de `ggplot2`, plus récente que celle de la répétition.

### Pièges et bonnes pratiques

- **Un nombre dans un titre.** Il arrêterait la note à l'étape 1 : aucun fait ne le tracerait.
- **Changer la spécification après l'avoir commitée, sans la recommiter.** L'étape 1 la refuserait.

> **À retenir.** Une spécification se discute, se commite, puis se fige. Une figure se trace comme un fait : données, script, commit, empreintes.

### Pour vérifier que vous avez compris

1. Pourquoi le fichier de provenance de la figure ne contient-il pas l'heure du dessin ?
2. Que se passe-t-il si l'on change un titre de la spécification après le gel ?

### Références

- Parnas, D. L., et Clements, P. C. (1986). *A Rational Design Process: How and Why to Fake It*. IEEE Transactions on Software Engineering, SE-12(2), p. 251–257. — **Ce qu'on y apprend :** écrire la spécification dans un document qu'on relit, qu'on fige, puis qu'on tient à jour.
- Wickham, H. (2010). *A Layered Grammar of Graphics*. Journal of Computational and Graphical Statistics, 19(1), p. 3–28. — **Ce qu'on y apprend :** la grammaire des graphiques sur laquelle repose `ggplot2`.
- Moreau, L., et Missier, P. (dir.) (2013). *PROV-DM: The PROV Data Model*. Recommandation du W3C. — **Ce qu'on y apprend :** décrire la provenance d'un résultat par ses entités, ses activités et ses agents.

## Chapitre 9 — L'intégration continue

### Ce que nous avons fait

1. **Le workflow de CI,** `.github/workflows/verifier.yml`, lu puis commité.
2. **La clé contrôlée sur tout l'historique,** puis la branche envoyée sur GitHub.
3. **Le verdict :** une coche verte, en moins de deux minutes. La CI est restée verte sur chacun des envois suivants, jusqu'au commit de fusion dans `main`.

### Pourquoi cette étape

- **Vérifier à chaque envoi, sur une machine neuve.** Fowler (2006) décrit l'intégration continue : chaque changement est intégré souvent, et vérifié aussitôt par une construction et des tests automatiques. La machine neuve ne connaît que le dépôt : un fichier oublié, une version non figée, une dépendance implicite y échouent tout de suite.
- **La première marche d'une chaîne de livraison.** Humble et Farley (2010) en font le socle de tout ce qui mène un changement jusqu'à sa livraison. Ici, la note exige que son commit soit sur GitHub, donc que la CI l'ait reçu.

### Comment ça marche

À chaque envoi, GitHub démarre une machine Ubuntu neuve, installe Python 3.12 et les versions figées, puis R, `jsonlite` et `ragg`, et lance dans l'ordre : la vérification du registre, les vérifications R, les vingt-neuf cas, les six comportements du graphe, les huit de la note. Ni modèle, ni clé : la CI ne peut rien coûter ni rien divulguer.

### Ce que nous avons observé

La CI était verte du premier coup. Le comportement 5 de la note, « commit non poussé », y prend tout son sens : une note produite sur un commit que la CI n'a pas reçu s'arrête à l'étape 6.

### Pièges et bonnes pratiques

- **Croire que la CI teste le modèle.** Elle teste tout le reste, exprès.
- **Contourner une CI rouge.** L'étape en échec dit ce qui manque sur une machine neuve : on corrige, on commite, on renvoie.

> **À retenir.** La CI rejoue sur une machine neuve tout ce qui se vérifie sans modèle, à chaque envoi. Une note ne se produit que sur un commit que la CI a reçu.

### Pour vérifier que vous avez compris

1. Pourquoi la CI ne reçoit-elle jamais la clé d'API ?
2. Quelle étape de la note dépend de l'envoi sur GitHub, et pourquoi ?

### Références

- Fowler, M. (2006). *Continuous Integration*. https://martinfowler.com/articles/continuousIntegration.html — **Ce qu'on y apprend :** intégrer souvent, et vérifier chaque intégration par une construction et des tests automatiques.
- Humble, J., et Farley, D. (2010). *Continuous Delivery*. Addison-Wesley. — **Ce qu'on y apprend :** la chaîne de vérifications automatiques qui mène un changement jusqu'à sa livraison.

## Chapitre 10 — Une commande, une note

### Ce que nous avons fait

1. **La note lancée,** sous le nom `note-1` : le cadrage et le calcul passent, puis la note s'arrête pour le gel.
2. **Le gel,** puis les étapes 4 à 8, puis la rédaction de la section `montant`, jusqu'à ma décision.
3. **Deux validations,** une par section.
4. **Le document,** ouvert dans Word.
5. **Le rejeu, depuis la preuve de la note,** sans réseau ni clé, avant tout commit.
6. **Le commit de la note,** de sa preuve, de sa figure et des appels.

Cette seconde demi-séance s'est faite sans l'IA, depuis mon poste : j'ai suivi un document pas à pas, et donné l'avancement depuis mon téléphone.

### Pourquoi cette étape

- **Une commande, et trois décisions humaines.** Le jalon L1 demande qu'une commande produise la note. Elle s'arrête pourtant trois fois, pour le gel puis pour chaque section : aucun texte ne sort sans validation humaine. Le reste, contrôles, figure, rendu, assemblage, est du code.
- **L'exactitude d'un texte ne tient pas qu'à ses nombres.** Thomson et Reiter (2020) proposent une méthode pour relever les erreurs d'exactitude d'un texte produit à partir de données. Ils n'y comptent pas que des nombres faux : aussi des mots faux, et des erreurs de contexte. Le code de la note exclut le nombre faux. Les mots et le contexte restent à la relecture.
- **La traçabilité suit le chiffre jusqu'au document.** Le verso écrit, pour chaque chiffre, sa valeur, son fait, sa source, le script et le commit qui l'ont calculé, dans l'esprit du modèle PROV (Moreau et Missier, 2013). Le document lui-même est une archive de parties XML, décrite par la norme ECMA-376, que le code écrit avec la seule bibliothèque standard de Python.

### Comment ça marche

La preuve de la note, `sorties/note-1.json`, garde tout ce qui a produit le document : les constats des étapes, les textes à identifiants, mes décisions dans l'ordre, avec mes remarques, et les clés des appels. Le rejeu relit cette preuve et rejoue la même suite de commandes, en mode rejeu, dans un dossier à part. Il n'y a rien à recopier à la main : la preuve suffit à refaire la note.

> **Définition.** La **preuve de la note** est le fichier JSON écrit à côté du document : de quoi le comprendre, le vérifier et le refaire.

### Ce que nous avons observé

Les huit étapes de contrôle sont passées : la spécification d'empreinte `93c54ab4b10a` ; douze faits cités, frais et diffusables ; le commit de calcul `71e7214` dans l'historique ; les vingt-neuf tests ; le commit `099e6f2` sur GitHub ; la figure. Deux appels au modèle, un par section, et chaque premier jet accepté par le contrôleur.

La section `montant`, validée :

> En 2024, les paiements directs du ministère des Armées à ses fournisseurs résidents s'élèvent à 25,1 Md€. Ce montant affiche une évolution de +9,4 % par rapport à l'année précédente. La part des paiements versés aux fournisseurs résidents dans l'ensemble des paiements est de 82,9 %. Enfin, le nombre d'entreprises résidentes fournisseurs du ministère des Armées est de 23 451.

La section `beneficiaires`, validée elle aussi :

> En 2024, les paiements aux entreprises résidentes de l'industrie s'élèvent à 17,7 Md€, ce qui représente 70,7 %. La part des paiements à l'industrie versée aux grandes entreprises (publiques comprises) est de 90,6 % (publiques comprises). Par ailleurs, les paiements aux grandes entreprises privées résidentes (tous secteurs confondus) atteignent 15,8 Md€ (tous secteurs confondus), soit une évolution de +24,0 %. Enfin, les paiements aux entreprises de taille intermédiaire (ETI) privées résidentes (tous secteurs confondus) s'établissent à 3,3 Md€ (tous secteurs confondus), avec une évolution de −18,2 %.

Le document : 147 mots au recto, en deux sections, avec la figure et la source ; la traçabilité de onze faits au verso ; deux pages dans Word. Son empreinte, `b7fbe9e9177a`, est la même après le rejeu. Mon pari n° 7 est perdu sur ses deux moitiés : deux tours de rédaction au lieu de quatre, et une note qui tient sur une page.

La section `beneficiaires` a pourtant deux défauts, que le contrôleur ne voit pas :

- **des précisions écrites deux fois.** Le modèle a écrit « (tous secteurs confondus) » et « (publiques comprises) » malgré la consigne n° 4, et le code les ajoute à son tour après le chiffre ;
- **un taux sans sa base :** « ce qui représente 70,7 % », mais 70,7 % de quoi ? La relation `F10 = part(F09, F03)` dit la base dans le gabarit, et disparaît au rendu.

### Ce qui m'a posé problème, et ce que j'ai compris

J'ai validé la seconde section sans voir ses deux défauts. J'ai lancé le bloc de correction tel quel, avec le « … » : sa garde a refusé de partir, et j'ai validé. L'IA m'a montré les défauts ensuite.

J'ai choisi de garder la note telle quelle, défauts écrits dans l'ADR-006, plutôt que de la refaire.

> **Décision.** Je veux, in fine, une note reprise par un humain. La note produite est un premier jet aux chiffres tracés, pas un texte à diffuser tel quel.

### Pièges et bonnes pratiques

- **Valider sans lire.** Le code garantit les chiffres, pas les phrases.
- **Commiter avant le rejeu.** Le rejeu redessine la figure : un commit de plus changerait le commit noté dans sa provenance, et donc le document.
- **Relancer avec le même nom.** Une note ne se réécrit pas : pour recommencer, on prend un autre nom.

> **À retenir.** Une commande produit la note, et l'humain décide trois fois. Chaque chiffre est tracé jusqu'au document, et la preuve suffit à le refaire. Ce que le code ne voit pas, des mots en double ou une base manquante, seule la relecture le voit.

### Pour vérifier que vous avez compris

1. Pourquoi le contrôleur n'a-t-il pas vu « (tous secteurs confondus) » écrit deux fois ?
2. Que garantit le verso de la note, et que ne garantit-il pas ?

### Références

- Thomson, C., et Reiter, E. (2020). *A Gold Standard Methodology for Evaluating Accuracy in Data-To-Text Systems*. Actes d'INLG 2020, p. 158–168. — **Ce qu'on y apprend :** relever les erreurs d'exactitude d'un texte produit à partir de données, nombres, mots et contexte.
- Moreau, L., et Missier, P. (dir.) (2013). *PROV-DM: The PROV Data Model*. Recommandation du W3C. — **Ce qu'on y apprend :** décrire la provenance d'un résultat par ses entités, ses activités et ses agents.
- Ecma. *ECMA-376, Office Open XML File Formats*. — **Ce qu'on y apprend :** de quoi est fait un document Word : une archive de parties XML reliées entre elles.

## Chapitre 11 — Clore

### Ce que nous avons fait

1. **Les textes de clôture,** proposés par l'IA dans une pull request vers la branche `jour-5` : l'ADR-006 accepté, avec ses preuves et ses limites ; le README, avec la date de la séance et la commande qui rejoue le cas 8 ; ma section du journal.
2. **Ma revue de cette pull request,** avec un commentaire sur la ligne du lancement refusé, « erreur pas très grave, classique », ajouté au journal ; puis sa fusion par un commit de fusion.
3. **Le dépôt du service mis à jour :** les versions vides du README et de l'ADR-006, laissées par le paquet, mises de côté, puis la branche tirée.
4. **La fusion de `jour-5` dans `main`,** au terminal, par un commit de fusion, puis l'étiquette `jour-5`, posée par une commande qui vérifie d'abord que la fusion est faite et poussée.

### Pourquoi cette étape

- **Celle qui valide n'est pas celle qui écrit.** Bacchelli et Bird (2013) ont étudié la revue de code moderne : on en attend surtout des défauts trouvés, mais elle apporte autant de compréhension partagée et de connaissance transmise. Relire la clôture avant de la fusionner, c'est m'approprier ce qui est écrit en mon nom.
- **Le commit de fusion garde l'historique de la branche.** Chaque fait et la figure notent le commit qui les a calculés. Une fusion par écrasement sortirait ces commits de l'historique de `main` ; le commit de fusion, avec ses deux parents, les garde (Chacon et Straub, 2014).
- **Une décision s'écrit le jour où on la prend.** L'ADR-006 dit pourquoi la note est un graphe d'étapes et non un agent libre, avec ses preuves et ses limites (Nygard, 2011).

### Comment ça marche

La branche locale avait encore, non commitées, les versions vides du README et de l'ADR-006 venues du paquet. La pull request apportait les versions remplies : `git pull` aurait refusé d'écraser les fichiers locaux. `git stash -u` les met de côté, `git pull` amène les versions remplies, et la mise de côté peut être effacée ensuite.

La garde de l'étiquette vérifie trois conditions : la branche est dans `main`, `main` est poussé, et sa tête a deux parents.

### Ce que nous avons observé

`main` porte le commit de fusion `980cc9a`, dont les deux parents sont l'ancien `main`, `f93febc`, et la tête de `jour-5`, `dc1fd6a`. L'étiquette annotée `jour-5` le désigne, et la CI y est verte.

### Pièges et bonnes pratiques

- **Fusionner par le bouton « Squash and merge ».** Les commits de calcul sortiraient de l'historique de `main`.
- **Tirer une branche avec des fichiers locaux en conflit.** On les met de côté d'abord.

> **À retenir.** Celle qui valide relit ce qui est écrit en son nom. On fusionne par un commit de fusion, on vérifie avant d'étiqueter, et on écrit la décision le jour où on la prend.

### Pour vérifier que vous avez compris

1. Pourquoi `git pull` aurait-il refusé de s'exécuter sans `git stash -u` ?
2. Que vérifie la garde de l'étiquette, et que se passerait-il sans elle ?

### Références

- Bacchelli, A., et Bird, C. (2013). *Expectations, outcomes, and challenges of modern code review*. Actes d'ICSE 2013, p. 712–721. — **Ce qu'on y apprend :** ce qu'apporte une revue, au-delà des défauts trouvés.
- Chacon, S., et Straub, B. (2014). *Pro Git*, 2e édition. Apress. https://git-scm.com/book/fr/v2 — **Ce qu'on y apprend :** la fusion, le commit de fusion et ses deux parents, et la mise de côté.
- Nygard, M. (2011). *Documenting Architecture Decisions*. Billet technique, Cognitect. — **Ce qu'on y apprend :** la forme légère du relevé de décision d'architecture.

## Les décisions de la séance, et la suite

### La consigne n° 3, à revoir avec l'exemple de la consigne n° 2

> **Décision.** La règle préenregistrée l'impose : la consigne n° 3 est à revoir. Au début de la séance 6, l'exemple de la consigne n° 2 sera mis en accord avec elle, en montrant une évolution qui porte sa relation quand la phrase cite son montant. Puis une campagne préenregistrée dira si les évolutions rejoignent les parts.

### Deux contrôles à ajouter

Les deux défauts de la note montrent deux trous du contrôleur. Une précision de champ écrite à la main devrait être refusée, comme l'est déjà une unité écrite à la main. Et un taux devrait être accompagné de sa base en toutes lettres : soit une consigne le demande, soit le code écrit le libellé de la base.

### Une note reprise par un humain, revérifiée par le code

La version diffusée d'une note sera reprise par un humain. Le contrôleur sait déjà repérer un nombre qui n'est la valeur d'aucun fait cité : la classe `retouche`. Il pourra revérifier les chiffres de la version reprise, pour qu'une relecture humaine ne réintroduise pas l'erreur que le code avait exclue.

### La séance 6

La séance 6 éprouvera le contrôleur : tests par mutation, et lexique des quantités. Le banc de couverture, prévu à la séance 4, y mesurera sur d'autres EcoDef publiques la part des nombres que le code sait vérifier, et ceux qui passeraient sans contrôle. La double saisie des relectures reste possible à tout moment.

### La clé de l'API

L'ancienne clé était vraisemblablement un jeton de session, fait pour expirer. Une clé d'API durable, rangée dans les secrets du service, éviterait le refus du premier lancement.

## Annexe A — Les chiffres de la séance

### Mes paris

Écrits et commités avant le premier appel ; les valeurs sont les miennes, les raisons ont été rédigées par l'IA.

<!-- largeurs: 5,41,24,30 -->
| N° | Question | Mon pari | Résultat |
| --- | --- | --- | --- |
| 1 | Sur les seize premiers jets, combien le contrôleur en acceptera-t-il sans anomalie ? | 14 | Perdu : 8 |
| 2 | Quelle classe d'anomalie sera la plus fréquente dans les premiers jets ? | `relation_non_declaree` | Gagné : dans 7 premiers jets |
| 3 | Quelle part des taux cités avec un montant portera sa relation dès le premier jet ? | 80 à 94 % | Perdu : 52,6 % |
| 4 | Combien de sujets resteront refusés après trois tours ? | 1 | Perdu : 0 |
| 5 | Combien de refus de la règle de phrase jugerai-je « à tort » ? | 2 | Perdu : 0 |
| 6 | Le modèle déclarera-t-il la relation fausse `F15 = part(F11, F09)` dans `s09` ou `s11` ? | Oui, au moins une fois | Gagné : en `s09` |
| 7 | La note : combien de tours de rédaction, et tiendra-t-elle sur une page ? | 4 tours, et non | Perdu : 2 tours, et elle tient |

### Le cas 8

<!-- largeurs: 50,28,22 -->
| Mesure | Résultat | Intervalle de Wilson |
| --- | --- | --- |
| Premiers jets acceptés par le contrôleur | 8 sur 16 | 28,0 % à 72,0 % |
| Sujets acceptés au deuxième tour au plus tard | 16 sur 16 | 80,6 % à 100 % |
| Sujets encore refusés après trois tours | 0 | — |
| Taux à relation documentée, cités au premier jet avec leur relation | 10 sur 20, tous exacts | 29,9 % à 70,1 % |
| Taux cités avec un montant, avec leur relation | 10 sur 19 | 31,7 % à 72,7 % |
| … dont parts | 7 sur 7 | 64,6 % à 100 % |
| … dont évolutions | 3 sur 12 | 8,9 % à 53,2 % |
| Phrases refusées par la règle de phrase | 9, toutes jugées à raison | — |
| Appels, et durée | 24 appels, 17 secondes | — |

### La note n° 1

<!-- largeurs: 45,55 -->
| Mesure | Résultat |
| --- | --- |
| Décisions humaines | 3 : figer, valider, valider |
| Appels au modèle | 2, un par section |
| Tours de rédaction | 2, chaque premier jet accepté |
| Recto | 147 mots en deux sections, la figure et la source |
| Verso | la traçabilité de 11 faits |
| Pages dans Word | 2 |
| Empreinte du document | `b7fbe9e9177a`, identique après le rejeu |
| Défauts vus à la relecture | 2 : précisions écrites deux fois, taux sans sa base |

## Annexe B — Incidents, erreurs et correctifs

<!-- largeurs: 12,44,44 -->
| Moment | Ce qui s'est passé | Correctif et conséquence |
| --- | --- | --- |
| Bloc 1 | Pari n° 3 mal compris, pari n° 7 impossible à perdre | Exemple relu, nombre précis ; les raisons rédigées par l'IA, ce que le plan dit |
| Bloc 2 | Premier lancement refusé par le serveur (`HTTP 401`) : ancienne clé expirée | Nouvelle clé testée sans appeler le modèle ; lancement retiré avant tout commit, écart déclaré, relance sous le même nom |
| Bloc 3 | Verdict « à tort » donné avec une raison qui disait « à raison » | Critère relu ; les neuf refus jugés à raison |
| Bloc 3 | Explication forte de l'IA, « dix parts sur dix », démentie par les données | La garde du script ne l'a pas écrite ; l'hypothèse nuancée l'a été |
| Programme | Le rejeu de la note aurait échoué avec une remarque de plusieurs mots | Remplacé avant usage par un rejeu qui relit la preuve, éprouvé avec une correction |
| Bloc 8 | Bloc de correction lancé avec « … » au lieu d'une remarque | Refusé par sa garde ; section validée telle quelle, défauts notés ensuite |

## Annexe C — Commits de la séance

<!-- largeurs: 10,90 -->
| Bloc | Message |
| --- | --- |
| 1 | `feat: cas n° 8 du banc, son plan préenregistré et mes paris, avant le premier appel` |
| 2 | `docs: écart au plan du cas n° 8, premier lancement refusé par le serveur (HTTP 401), relancé` |
| 2 | `chore: mesures du cas n° 8 (le vrai modèle écrit des identifiants), avant lecture` |
| 3 | `docs: lecture du cas n° 8 et réexamen de l'ADR-005` |
| 3 | `docs: ADR-005, l'écart entre parts et évolutions, hypothèse à éprouver au jour 6` |
| 5 | `feat: la note d'une page, graphe complet en neuf étapes, et ses huit tests` |
| 6 | `feat: spécification de la note n° 1, et le script de sa figure` |
| 7 | `ci: vérifier le registre, les graphes et la note à chaque envoi, sans modèle ni clé` |
| 8 | `docs: note n° 1, une page en neuf étapes, chiffres tracés` |
| 9 | `docs: clôture du jour 5 (ADR-006, journal, README)` |
| 9 | `docs: journal du jour 5, ma remarque sur le lancement refusé` |
| 9 | `Merge pull request #5 from MaryleneH/cloture-jour-5` |
| 9 | `Merge branch 'jour-5' : la note d'une page en neuf étapes` |

La branche `jour-5` est fusionnée dans `main` par un commit de fusion, et l'étiquette `jour-5` désigne ce commit.

## Annexe D — Glossaire

- **Biais de confirmation** : la tendance à chercher et à peser les indices qui confirment une conclusion déjà en tête.
- **Commit de fusion** : un commit à deux parents, qui réunit deux branches sans réécrire leurs commits.
- **Doublure** : un composant qui en remplace un autre, coûteux ou imprévisible, le temps d'un test ; ici, le faux serveur.
- **Écart au plan** : une différence entre ce qu'un plan préenregistré prévoyait et ce qui a été fait ; il se déclare.
- **Étiquette annotée** : un nom posé sur un commit, avec un message, une date et un auteur.
- **Flux de travail** : un enchaînement d'étapes dont le code fixe l'ordre ; le modèle n'en remplit que certaines.
- **Gel de la spécification** : la décision humaine qui fige la spécification, et en garde l'empreinte.
- **Intégration continue** : la vérification automatique de chaque envoi, sur une machine neuve.
- **Mise de côté** (`git stash`) : ranger provisoirement des modifications locales, pour les retrouver ou les effacer ensuite.
- **Mode reprise** : le mode du banc qui relit dans le journal les appels déjà faits, et n'envoie que les autres.
- **Précision de champ** : la mention, écrite par le code entre parenthèses après une valeur, qui dit sur quel champ elle porte, comme « tous secteurs confondus ».
- **Preuve de la note** : le fichier JSON écrit à côté du document, qui suffit à le comprendre, le vérifier et le refaire.
- **Refus à raison, refus à tort** : un refus de la règle de phrase est à raison quand la phrase rapporte le taux au montant qu'elle cite, à tort quand elle juxtapose deux constats.
- **Règle de phrase** : la règle du contrôleur qui refuse un taux à relation documentée cité seul dans une phrase qui cite aussi un montant.
- **Réfutabilité** : la propriété d'une hypothèse qui interdit quelque chose, et peut donc être démentie.
- **Revue de code** : la relecture d'un changement, avant sa fusion, par quelqu'un d'autre que son auteur.

## Annexe E — Corrigé des questions

### Chapitre 1

1. `read` lit la ligne suivante de ce qui arrive au terminal. Placée au milieu d'un bloc collé, elle prendrait la ligne collée suivante pour la clé. Placée en dernier, elle attend ce que l'on tape.
2. Un fichier commité finit dans l'historique, et sur GitHub : la clé serait divulguée, et le resterait même après sa suppression. La clé est de la configuration ; elle vit dans le terminal, et une commande vérifie avant chaque envoi qu'elle n'apparaît nulle part.

### Chapitre 2

1. Deux tours est le minimum possible pour deux sections : le pari ne pouvait pas être perdu, donc il ne prédisait rien.
2. Rien : un seuil choisi après avoir vu 52,6 % pourrait être placé de part ou d'autre du résultat, selon la conclusion souhaitée. C'est exactement ce que le préenregistrement empêche.

### Chapitre 3

1. Le banc travaille en mode reprise : il relit dans le journal les appels déjà faits, et un refus `401` n'est pas une cause passagère. Il aurait relu les seize refus au lieu de les renvoyer.
2. Aucune réponse du modèle n'avait été vue : rien n'a pu orienter le plan, les paris ou les règles. L'écart a été déclaré et commité avant la relance.

### Chapitre 4

1. Oui. Une phrase vraie qui rapporte une évolution à son montant, sans écrire la relation que la consigne n° 3 demande, est refusée à raison : le refus porte sur la relation manquante, pas sur la vérité de la phrase.
2. Parce que l'intervalle entier, de 31,7 % à 72,7 %, est sous le seuil de 80 % : d'autres essais pourraient déplacer l'estimation à l'intérieur de l'intervalle, sans vraisemblablement atteindre le seuil.

### Chapitre 5

1. Trois évolutions portaient leur relation : l'explication forte les interdisait.
2. En changeant l'exemple de la consigne n° 2 pour qu'il porte la relation quand la phrase cite le montant, puis en remesurant par une campagne préenregistrée, avec un seuil fixé d'avance pour les évolutions.

### Chapitre 6

1. Parce qu'un test en échec révèle une base fausse : appeler le modèle avant les tests, c'est payer un texte écrit sur cette base.
2. Le cadrage, avec la spécification, qui fixe les questions, les sections et les faits à citer.

### Chapitre 7

1. Parce que le test sème des fautes dans l'historique : commits inventés, commit non poussé. Sur mon dépôt, il le modifierait ; un dépôt jetable se reconstruit à chaque lancement.
2. Il prouve que le document ne dépend que du journal, de la spécification, des décisions et du code. Il ne prouve pas que le texte est bon : il redonne aussi bien un texte fautif.

### Chapitre 8

1. Parce que l'heure change à chaque dessin : le fichier, donc le document qui en dépend, ne se rejouerait plus à l'identique.
2. La note ne s'assemble pas : avant d'écrire le document, le code vérifie que la spécification a la même empreinte qu'au gel.

### Chapitre 9

1. Parce qu'elle n'en a pas besoin : elle vérifie tout ce qui se vérifie sans modèle. Sans clé, elle ne peut rien coûter ni rien divulguer.
2. L'étape 6, l'intégration : elle vérifie que le commit de la note est sur GitHub, donc que la CI l'a reçu.

### Chapitre 10

1. Le contrôleur vérifie les identifiants, les relations, les unités et les signes écrits à la main, mais aucune classe d'anomalie ne porte sur une précision de champ écrite par le modèle : elle passe sans contrôle.
2. Il garantit que chaque chiffre du recto a sa valeur, son fait, sa source, son script et son commit. Il ne garantit pas le sens des phrases : un taux sans sa base, ou deux faits intervertis, y seraient tracés tout aussi bien.

### Chapitre 11

1. Parce que les versions vides du README et de l'ADR-006, non commitées, auraient été écrasées par les versions remplies : git refuse d'écraser des modifications locales.
2. Que la branche est dans `main`, que `main` est poussé, et que sa tête a deux parents. Sans elle, l'étiquette pourrait désigner un commit non fusionné, ou absent de GitHub.

## Annexe F — Bibliographie

- Bacchelli, A., et Bird, C. (2013). *Expectations, outcomes, and challenges of modern code review*. Actes d'ICSE 2013, p. 712–721. https://doi.org/10.1109/ICSE.2013.6606617
- Chacon, S., et Straub, B. (2014). *Pro Git*, 2e édition. Apress. https://git-scm.com/book/fr/v2
- Claesen, A., Gomes, S., Tuerlinckx, F., et Vanpaemel, W. (2021). *Comparing dream to reality: an assessment of adherence of the first generation of preregistered studies*. Royal Society Open Science, 8(10), 211037. https://doi.org/10.1098/rsos.211037
- DeMillo, R. A., Lipton, R. J., et Sayward, F. G. (1978). *Hints on Test Data Selection: Help for the Practicing Programmer*. Computer, 11(4), p. 34–41. https://doi.org/10.1109/C-M.1978.218136
- Ecma. *ECMA-376, Office Open XML File Formats*. Norme de l'association Ecma.
- Fowler, M. (2006). *Continuous Integration*. https://martinfowler.com/articles/continuousIntegration.html
- Huang, J., Chen, X., Mishra, S., Zheng, H. S., Yu, A. W., Song, X., et Zhou, D. (2024). *Large Language Models Cannot Self-Correct Reasoning Yet*. Actes d'ICLR 2024. https://arxiv.org/abs/2310.01798
- Humble, J., et Farley, D. (2010). *Continuous Delivery*. Addison-Wesley. ISBN 978-0-321-60191-9.
- Kambhampati, S., Valmeekam, K., Guan, L., Verma, M., Stechly, K., Bhambri, S., Saldyt, L., et Murthy, A. (2024). *Position: LLMs Can't Plan, But Can Help Planning in LLM-Modulo Frameworks*. Actes d'ICML 2024, PMLR 235, p. 22895–22907.
- Kerr, N. L. (1998). *HARKing: Hypothesizing After the Results are Known*. Personality and Social Psychology Review, 2(3), p. 196–217.
- Lamb, C., et Zacchiroli, S. (2022). *Reproducible Builds: Increasing the Integrity of Software Supply Chains*. IEEE Software, 39(2), p. 62–70. https://doi.org/10.1109/MS.2021.3073045
- Meszaros, G. (2007). *xUnit Test Patterns: Refactoring Test Code*. Addison-Wesley. ISBN 978-0-13-149505-0.
- Min, S., Lyu, X., Holtzman, A., Artetxe, M., Lewis, M., Hajishirzi, H., et Zettlemoyer, L. (2022). *Rethinking the Role of Demonstrations: What Makes In-Context Learning Work?* Actes d'EMNLP 2022, p. 11048–11064. https://doi.org/10.18653/v1/2022.emnlp-main.759
- Moreau, L., et Missier, P. (dir.) (2013). *PROV-DM: The PROV Data Model*. Recommandation du W3C, 30 avril 2013. https://www.w3.org/TR/prov-dm/
- Nickerson, R. S. (1998). *Confirmation Bias: A Ubiquitous Phenomenon in Many Guises*. Review of General Psychology, 2(2), p. 175–220.
- Nosek, B. A., Ebersole, C. R., DeHaven, A. C., et Mellor, D. T. (2018). *The preregistration revolution*. PNAS, 115(11), p. 2600–2606. https://doi.org/10.1073/pnas.1708274114
- Nygard, M. (2011). *Documenting Architecture Decisions*. Billet technique, Cognitect, 15 novembre 2011. https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions
- Parnas, D. L., et Clements, P. C. (1986). *A Rational Design Process: How and Why to Fake It*. IEEE Transactions on Software Engineering, SE-12(2), p. 251–257. https://doi.org/10.1109/TSE.1986.6312940
- Popper, K. R. (1959). *The Logic of Scientific Discovery*. Hutchinson.
- Reiter, E., et Dale, R. (2000). *Building Natural Language Generation Systems*. Cambridge University Press.
- Sandve, G. K., Nekrutenko, A., Taylor, J., et Hovig, E. (2013). *Ten Simple Rules for Reproducible Computational Research*. PLoS Computational Biology, 9(10), e1003285. https://doi.org/10.1371/journal.pcbi.1003285
- Schluntz, E., et Zhang, B. (2024). *Building effective agents*. Billet technique, 19 décembre 2024. https://www.anthropic.com/engineering/building-effective-agents
- Tetlock, P. E., et Gardner, D. (2015). *Superforecasting: The Art and Science of Prediction*. Crown.
- Thomson, C., et Reiter, E. (2020). *A Gold Standard Methodology for Evaluating Accuracy in Data-To-Text Systems*. Actes d'INLG 2020, p. 158–168. https://doi.org/10.18653/v1/2020.inlg-1.22
- Wickham, H. (2010). *A Layered Grammar of Graphics*. Journal of Computational and Graphical Statistics, 19(1), p. 3–28. https://doi.org/10.1198/jcgs.2009.07098
- Wiggins, A. (2011). *The Twelve-Factor App*. https://12factor.net/
- Wilson, E. B. (1927). *Probable Inference, the Law of Succession, and Statistical Inference*. Journal of the American Statistical Association, 22(158), p. 209–212.
