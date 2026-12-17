# Carnet de bord

Site Quarto **public** qui suit le **laboratoire** : un assistant d'étude statistique sourcée, construit avec le serveur de modèles du SSP Cloud, l'API Albert et des données publiques. C'est un portfolio.

Adresse du site : `https://maryleneh.github.io/carnet-de-bord/`

## Structure du site

| Page | Fichier | Contenu |
| --- | --- | --- |
| Tableau de bord | `index.qmd` | en tête, l'**escalier** du laboratoire : une marche par séance, colorée selon son état, et un drapeau par jalon ; la marche d'une séance faite mène à sa page. Puis quatre onglets : **Vue d'ensemble** (jalons, indicateurs d'avancement, dernière séance, prochaine étape, avancement du cours, points en attente, compétences par semaine du plan, heures par semaine dès que deux semaines sont entamées, derniers liens de la veille), **Laboratoire** (frise des séances et jalons), **Compétences** (niveau de chaque concept), **Journal** (fait, appris, suite) |
| Séances | `seances/` | une carte par séance, une page par séance faite, avec ses résultats sourcés |
| Cours | `cours/` | le fil conducteur du carnet : le **plan du cours** (`cours/index.qmd`), qui grandit séance après séance, puis un chapitre par séance (`cours/seance-NN-cours.md`), avec barre latérale, table des matières et navigation d'un chapitre à l'autre |
| Notions | `notions/` | un cours par notion, à relire sans refaire toute une séance : le sommaire (`notions/index.qmd`) montre une carte par cours, et chaque cours a sa page, avec barre latérale et navigation d'une notion à l'autre |
| Méthode | `methode.qmd` | les principes du laboratoire, cités du cours |
| Veille | `veille/` | les liens de ma veille, rangés par thème, chacun avec un résumé et la raison de le garder ; recherche (sans tenir compte des accents) et filtre par thème |
| Dépôts | `depots/` | des collections de dépôts GitHub pour apprendre un sujet, chacune reprise de la liste d'un article : le sommaire (`depots/index.qmd`) montre une carte par collection, et chaque collection a sa page, avec pour chaque dépôt ce que c'est, en quoi il m'est utile et ce que j'en retiens. Une dernière carte mène à la page **Repérés en veille** (`depots/veille.qmd`) : les dépôts que présentent mes fiches de veille sans qu'une collection les présente déjà, rangés par thème de veille, chacun relié à sa fiche de veille |

- **Données** : `data/seances.yml` (séances et journal), `data/mesures.yml` (résultats et durées des séances, chacun avec sa source dans le cours), `data/concepts.csv` (suivi des compétences : vu, pratiqué, maîtrisé), `data/veille.yml` (thèmes et liens de la veille, avec les dépôts GitHub que présentent ses fiches) et `data/depots.yml` (collections de dépôts).
- **Rendu des pages** : `R/pages.R` lit ces données, calcule les indicateurs et produit le contenu des pages. Les notions n'ont pas de fichier de données : `R/notions.R` lit l'en-tête de chaque cours du dossier `notions/`.
- **Mise en forme** : un seul fichier, `styles/carnet.scss` (variables en tête, thèmes clair et sombre). Le thème, « Ascension », tient en trois couleurs : un indigo pour les titres, un corail pour ce qui est fait, des lilas pour les fonds et les marches. Polices Bricolage Grotesque (titres) et DM Sans (texte), auto-hébergées dans `styles/polices/` avec le texte de leur licence (OFL). Aucun CDN, aucune police distante.
- **Icône du site** : `icones/favicon.svg`, une création originale aux couleurs du thème : un escalier qui monte vers un jalon, comme celui du tableau de bord. Son fond s'éclaircit en thème sombre. La même icône sert de marque devant le titre, dans la barre de navigation. `scripts/icones.sh` en tire deux PNG de repli (nécessite `rsvg-convert`) : `favicon-32.png`, pour les navigateurs qui n'affichent pas une icône SVG, et `apple-touch-icon.png`, pour l'écran d'accueil d'un téléphone. À relancer après toute modification du SVG.
- **Filtres Lua** (`filters/`) : encadrés du cours en callouts, typographie française (espaces insécables), tableaux défilants sur téléphone, icônes de repli dans l'en-tête des pages.

## Règles vérifiées à chaque rendu

`R/valider.R` arrête la validation, la CI et le rendu si l'une de ces règles est enfreinte :

- **Confidentialité** : seules les séances du laboratoire sont admises ; toute autre entrée est refusée, ainsi que toute mention d'un autre projet dans les textes.
- **Aucun chiffre sans source** : aucun nombre n'est tapé dans une page. Les indicateurs d'avancement sont calculés depuis `seances.yml` et `concepts.csv`, et le tableau de bord indique de quel fichier ils viennent. Les résultats des séances viennent de `data/mesures.yml`, où chacun a sa source (séance et partie du cours) ; dans `seances.yml`, un chiffre se cite par `{identifiant}`, et un chiffre écrit en dur est refusé. Les identifiants (`404`, numéro de commit, `ADR-001`, n° de publication) s'écrivent en `code` ou après « n° ».
- **Cohérence** : statuts autorisés, dates valides, une séance faite a une date et une durée en heures.
- **Cours** : chaque chapitre du dossier `cours/` est déclaré par sa séance (champ `cours` de `seances.yml`) sous le nom `cours/seance-NN-cours.md`, et chaque chapitre déclaré existe. La barre latérale, qui lit le dossier, et le plan du cours, qui lit `seances.yml`, disent donc toujours la même chose.
- **Notions** : chaque fichier du dossier `notions/`, sauf le sommaire, est le cours d'une notion. Son nom s'écrit en minuscules sans accent, avec chiffres et tirets, et ne sert qu'à une page ; son en-tête donne un titre et une date d'ajout valide ; ni le titre ni le sous-titre ne mentionnent d'autre projet.
- **Dépôts** : chaque collection a un identifiant, un titre, un sous-titre, un résumé, une couleur de la palette, un pictogramme (`langage`, `decision`, `api`, `deploiement`, `hebergement`) et sa source (titre, adresse https publique, auteur, site, date). Chaque dépôt a son nom `propriétaire/dépôt`, l'adresse `https://github.com/propriétaire/dépôt` et trois textes : ce que c'est, en quoi il m'est utile, ce que j'en retiens. Chaque collection a sa page, `depots/<identifiant>.qmd`, au même titre, avec un champ `order` égal à son rang dans le fichier ; aucune page n'existe sans collection, sauf `depots/veille.qmd`. L'identifiant `veille` est réservé à cette page des dépôts repérés en veille : titre « Repérés en veille », `order` supérieur au nombre de collections ; elle est exigée dès qu'un dépôt de la veille n'est dans aucune collection. Aucun texte ne mentionne d'autre projet.
- **Veille** : chaque lien a une adresse https publique (ni adresse IP, ni nom de réseau privé), unique et d'origine (ni redirection, ni lien raccourci, ni paramètre de suivi comme `utm_source`), un titre, un thème déclaré, une date d'ajout, un type, une langue (`fr` ou `en`) et un résumé ; aucun texte ne mentionne d'autre projet. Chaque fiche a son ancre (`#lien-…`), tirée de son adresse, et deux adresses ne donnent pas la même. Un dépôt GitHub n'est présenté qu'une fois dans toute la veille ; une fiche dont l'adresse est un dépôt et qui en liste plusieurs (champ `depots`) compte le sien parmi eux.

## Ajouter une séance

1. Ajouter les chiffres de la séance dans `data/mesures.yml`, chacun avec sa source.
2. Compléter la séance dans `data/seances.yml` (statut, date, durée, livrables, journal, points en attente).
3. Mettre à jour les niveaux des concepts dans `data/concepts.csv` (dates de vu, pratiqué, maîtrisé).
4. Ajouter le chapitre du cours, `cours/seance-NN-cours.md`, et la page `seances/seance-NN.qmd`. Le chapitre entre seul dans la barre latérale du cours.
5. Renseigner `cours: /cours/seance-NN-cours.md` pour la séance dans `data/seances.yml` : elle passe à « rédigé » dans le plan du cours et dans « Où j'en suis ». Si ce champ manque, la validation échoue.

### Ajouter un atelier bis

Un atelier de cours peut prolonger une séance existante sans modifier les jalons, les heures ni le nombre de séances du plan. Voir `labo-03` dans `data/seances.yml`. Son bloc `bis` contient `titre`, `objectif`, `lien` (`/seances/seance-NNbis.qmd`) et `cours` (`/cours/seance-NNbis-cours.md`). La validation vérifie les deux fichiers et applique au texte les règles du registre. Le tableau de bord, la fiche de la séance et le plan affichent les liens.

L'[atelier 3 bis](cours/seance-03bis-cours.md) se rejoue avec `python3 scripts/atelier_03bis.py`, sans serveur ni clé.

## Ajouter une notion

Un cours de notion est un fichier Markdown déposé dans `notions/`. Son nom reprend le titre, en minuscules, sans accent, avec des tirets (`intervalle-de-wilson.md`) : il fait l'adresse de la page et sa place dans la liste. Son en-tête le décrit :

```yaml
---
title: "Intervalle de Wilson"
subtitle: "Lire un taux mesuré sur peu d'essais"   # facultatif : le résumé affiché sur sa carte
date: 2026-11-23                                    # date d'ajout
toc: true                                           # table des matières, utile pour un cours long
toc-depth: 2
---
```

Le fichier entre seul dans la rubrique : une carte sur la page **Notions** et une ligne dans la barre latérale, dans le même ordre, celui des noms de fichiers. Aucune autre déclaration n'est nécessaire.

Le texte s'écrit comme un chapitre du cours. Un encadré commence par son libellé en gras, dans une citation : `> **Définition.**`, `> **Formule.**`, `> **Exemple.**`, `> **Attention.**`, `> **À retenir.**` ou `> **En bref.**`.

Le carnet est public : une notion s'illustre avec les exemples du laboratoire, ou avec des exemples inventés pour l'occasion.

## Ajouter un lien de veille

Je confie le lien à Claude, qui lit la page, rédige un titre, un résumé et un « pourquoi je le garde », range le lien dans un thème (ou en crée un), puis l'ajoute à `data/veille.yml` :

```yaml
liens:
  - url: https://exemple.org/article
    titre: "Titre en français"
    theme: protocoles-agents      # identifiant d'un thème de la liste themes
    type: article                 # article, article scientifique, documentation, tutoriel,
                                  # cours, outil, dépôt, vidéo, podcast, discussion
    langue: en                    # langue de la page liée : fr ou en
    ajoute_le: 2026-11-11
    resume: >-
      Ce que contient la page, en deux ou trois phrases.
    pourquoi: >-                  # facultatif
      Ce que ce lien m'apporte.
    mots_cles: [mot, autre mot]   # facultatif, cherchés par la recherche
```

Un lien copié depuis une messagerie passe souvent par une redirection (`https://www.google.com/url?q=…`), qui peut contenir des informations sur le destinataire : la validation la refuse et indique l'adresse d'origine à utiliser. Elle refuse de même les liens raccourcis et les paramètres de suivi.

Un thème se déclare dans `themes` (identifiant, titre, description et, au choix, une couleur de la palette : bleu, orange, vert, violet, gris). Les thèmes s'affichent dans l'ordre du fichier, un thème sans lien n'apparaît pas, et les liens les plus récents viennent en premier. Quand un thème dépasse une douzaine de liens, mieux vaut le scinder.

### Un lien qui présente des dépôts GitHub

Une fiche dont l'adresse est la page d'un dépôt (`https://github.com/propriétaire/dépôt`) présente ce dépôt, sans rien ajouter : sur la page **Repérés en veille**, il est décrit par le titre de la fiche, sans le nom du dépôt en tête. Une fiche qui présente plusieurs dépôts, ou un autre que celui de son adresse, les liste dans le champ `depots`, à la suite de son résumé :

```yaml
    depots:
      - nom: willkelly/jev-evaluation
        quoi: >-
          une contre-expertise indépendante, sous licence MIT.
```

`quoi` dit ce qu'est le dépôt, en commençant par une minuscule : la fiche de veille l'affiche après le nom du dépôt, la page des dépôts repérés en tête de sa fiche, avec une majuscule. Le reste se fait seul :

- un dépôt qu'aucune collection ne présente entre dans la page **Repérés en veille**, sous le thème de sa fiche, avec un lien vers elle ; la fiche de veille y mène par « Voir dans Dépôts » ;
- un dépôt déjà présenté dans une collection n'y est pas repris : la fiche de veille renvoie à sa fiche détaillée, qui signale en retour « Cité dans ma veille ».

## Ajouter une collection de dépôts

1. Ajouter la collection à `data/depots.yml`, à la place voulue :

   ```yaml
   collections:
     - id: fastapi                    # fait l'adresse de la page : depots/fastapi.qmd
       titre: FastAPI
       sous_titre: "Ce que la collection apprend, en une ligne (affiché sur sa carte)"
       couleur: vert                  # bleu, orange, vert, violet ou gris
       icone: api                     # langage, decision, api, deploiement ou hebergement
       source:
         titre: "10 GitHub Repositories to Master FastAPI"
         url: https://www.kdnuggets.com/10-github-repositories-to-master-fastapi
         auteur: Abid Ali Awan
         site: KDnuggets
         date: 2026-05-11
       resume: >-
         De quoi parle le sujet, et pourquoi il compte pour moi.
       depots:
         - nom: fastapi/full-stack-fastapi-template
           url: https://github.com/fastapi/full-stack-fastapi-template
           titre: "Ce que c'est, en une phrase"
           utile: >-
             En quoi il m'est utile.
           retenir: >-
             Ce que j'en retiens.
           mots_cles: [api, gabarit]  # facultatif
   ```

2. Créer sa page, `depots/<id>.qmd`, en copiant celle d'une autre collection : changer son titre, son `order` (le rang de la collection dans le fichier) et l'identifiant passé à `page_collection()`. La page entre seule dans la barre latérale, à son rang ; celle des dépôts repérés en veille reste la dernière (son `order` vaut 100). Un dépôt que la veille présentait déjà quitte d'elle-même la page **Repérés en veille** pour sa collection.

Chaque texte s'écrit à partir du README du dépôt, jamais de mémoire.

## Travailler en local

1. Restaurer les paquets :
   ```r
   renv::restore()
   ```
2. Valider les données et lancer les tests :
   ```r
   source("R/valider.R")
   valider_tout("data")
   testthat::test_dir("tests/testthat")
   ```
3. Rendre le site :
   ```bash
   quarto render
   ```
4. **Avant chaque commit**, contrôler qu'aucun terme confidentiel n'est publié :
   ```bash
   scripts/controle_public.sh
   ```
   Le script lit `~/.liste-rouge-carnet` (un terme par ligne, hors du dépôt), cherche chaque terme dans les sources et dans `_site/`, et échoue au premier terme trouvé sans jamais afficher la liste. Il sert en local seulement, pas dans la CI.

## Publication

La publication se fait automatiquement à chaque push sur `main` (ou à la demande depuis l'onglet **Actions** → *Run workflow*) via `.github/workflows/publish.yml`, en deux jobs :

1. **build** : valide les données, lance les tests, rend le site Quarto dans `_site/` et l'envoie comme artefact GitHub Pages ;
2. **deploy** : publie cet artefact sur GitHub Pages (environnement `github-pages`).

Le site est déployé directement depuis GitHub Actions : il n'y a **pas de branche `gh-pages`** et le site rendu n'est jamais commité dans le dépôt.

Prérequis, à faire une seule fois : dans **Settings → Pages → Build and deployment**, choisir **Source : GitHub Actions**.
