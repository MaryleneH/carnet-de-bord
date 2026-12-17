# Rubrique Dépôts : des collections de dépôts GitHub pour apprendre un sujet,
# chacune reprise de la liste d'un article (data/depots.yml). Le sommaire
# montre une carte par collection ; chaque collection a sa page, avec une fiche
# par dépôt : ce que c'est, en quoi il m'est utile, ce que j'en retiens.
# S'y ajoute la page des dépôts repérés en veille : ceux que présentent les
# fiches de data/veille.yml sans qu'une collection les présente déjà.
# Aucun nombre n'est écrit à la main : les compteurs viennent des données.

# Pictogrammes des collections : traits seuls, dans la couleur du texte qui les
# porte. Ils décorent : les lecteurs d'écran les ignorent.
ICONES_SVG <- c(
  langage = paste0(
    '<path d="M5 5.5h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-7.5L7 21v-3.5H5a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2z"/>',
    '<path d="M7.5 10h9M7.5 13.5h5.5"/>'
  ),
  decision = paste0(
    '<circle cx="5" cy="12" r="2"/>',
    '<path d="M7 12h4l5-5.5h3.5M11 12l5 5.5h3.5"/>',
    '<path d="M17.5 4.5l2 2-2 2M17.5 15.5l2 2-2 2"/>'
  ),
  api = '<path d="M13.5 2.5 5 13.5h6.5l-1 8 8.5-11h-6.5l1-8z"/>',
  deploiement = paste0(
    '<path d="M7.5 18.5H7a4.5 4.5 0 0 1-.4-8.98A6 6 0 0 1 18.2 9.6a4.2 4.2 0 0 1-.7 8.9H17"/>',
    '<path d="M12 21v-8.5M9 15.5l3-3 3 3"/>'
  ),
  hebergement = paste0(
    '<rect x="3.5" y="4" width="17" height="7" rx="2"/>',
    '<rect x="3.5" y="13" width="17" height="7" rx="2"/>',
    '<path d="M7 7.5h.01M7 16.5h.01M11 7.5h6M11 16.5h6"/>'
  ),
  # un radar : deux cercles ouverts, le faisceau et un point repéré
  veille = paste0(
    '<path d="M12 3a9 9 0 1 0 9 9"/>',
    '<path d="M12 7.5a4.5 4.5 0 1 0 4.5 4.5"/>',
    '<path d="M12 12l6.4-6.4M17.6 9.7h.01"/>'
  )
)

icone_depots <- function(nom) {
  sprintf(
    '<svg class="depots-icone-svg" viewBox="0 0 24 24" aria-hidden="true" focusable="false">%s</svg>',
    ICONES_SVG[[nom]]
  )
}

# Une couleur de la palette, et ses deux variantes : texte lisible et teinte de fond.
style_couleur <- function(couleur) {
  sprintf("--c-theme: var(--c-%1$s); --c-theme-texte: var(--c-texte-%1$s); --c-theme-teinte: var(--c-teinte-%1$s)", couleur)
}
style_collection <- function(col) style_couleur(col$couleur)
# Les dépôts repérés en veille prennent la couleur du carnet, hors de la palette des thèmes.
STYLE_REPERES <- "--c-theme: var(--c-plein); --c-theme-texte: var(--c-titre); --c-theme-teinte: var(--c-fond-doux)"
LIEN_REPERES <- paste0("/depots/", ID_REPERES, ".qmd")

nombre_depots <- function(n) paste(n, pluriel(n, "dépôt"))
lien_collection <- function(col) paste0("/depots/", col$id, ".qmd")
nom_court <- function(nom) sub("^[^/]*/", "", nom)
proprietaire <- function(nom) sub("/.*$", "", nom)

# ── Sommaire : une carte par collection ──────────────────────────────────────

# Haut d'une carte : le pictogramme dans sa tuile, et le nombre de dépôts.
tete_carte <- function(icone, n) {
  paste0(
    "```{=html}\n",
    "<div class=\"depots-carte-tete\">",
    "<span class=\"depots-tuile\">", icone_depots(icone), "</span>",
    "<span class=\"depots-compte\"><span class=\"depots-compte-nombre\">", n, "</span>",
    "<span class=\"depots-compte-texte\">", pluriel(n, "dépôt"), "</span></span>",
    "</div>\n",
    "```\n\n"
  )
}

# La carte entière mène à la collection : le lien du titre s'étend sur elle.
# Elle s'ouvre par un bloc HTML, pas par son titre : sinon elle deviendrait une section.
carte_collection <- function(col, rang) {
  n <- length(col$depots)
  noms <- vapply(col$depots, function(d) nom_court(d$nom), character(1))
  apercu <- utils::head(noms, 3)
  reste <- n - length(apercu)
  puces <- paste(sprintf("[%s]{.depots-puce}", echapper_md(apercu)), collapse = " ")
  if (reste > 0) puces <- paste0(puces, sprintf(" [+%d]{.depots-puce .depots-puce-reste}", reste))
  paste0(
    "::: {.depots-carte style=\"", style_collection(col), "\"}\n\n",
    tete_carte(col$icone, n),
    "[Collection ", rang, " · d'après ", echapper_md(col$source$site), "]{.carte-surtitre}\n\n",
    "## [", echapper_md(col$titre), "](", lien_collection(col), ")\n\n",
    col$sous_titre, "\n\n",
    "::: {.depots-carte-pied}\n\n",
    "[", puces, "]{.depots-puces}\n\n",
    "[Explorer la collection]{.depots-appel}\n\n",
    ":::\n\n",
    ":::\n\n"
  )
}

# La carte des dépôts repérés en veille, après les collections : ses puces
# nomment les thèmes de veille, chacun avec sa pastille de couleur.
carte_reperes <- function(themes) {
  puces <- paste(vapply(themes, function(t) {
    sprintf("[%s]{.depots-puce .depots-puce-theme style=\"--c-theme: var(--c-%s)\"}", echapper_md(t$titre), t$couleur)
  }, character(1)), collapse = " ")
  paste0(
    "::: {.depots-carte .depots-carte-veille style=\"", STYLE_REPERES, "\"}\n\n",
    tete_carte("veille", nombre_reperes(themes)),
    "[Hors collection · d'après ma veille]{.carte-surtitre}\n\n",
    "## [", TITRE_REPERES, "](", LIEN_REPERES, ")\n\n",
    "Les dépôts GitHub croisés au fil de ma veille, rangés par thème\n\n",
    "::: {.depots-carte-pied}\n\n",
    "[", puces, "]{.depots-puces}\n\n",
    "[Explorer les dépôts repérés]{.depots-appel}\n\n",
    ":::\n\n",
    ":::\n\n"
  )
}

page_depots <- function(d) {
  cols <- d$depots$collections
  themes <- themes_reperes(d)
  reperes <- nombre_reperes(themes)
  intro <- paste0(
    "::: {.depots-intro}\n\n",
    "Apprendre un sujet en lisant du code. Chaque collection reprend la liste de dépôts GitHub ",
    "d'un article ; pour chaque dépôt, je dis en quoi il m'est utile et ce que j'en retiens. ",
    "Les dépôts croisés au fil de ma veille ont leur propre page, rangée par thème.\n\n",
    ":::\n\n"
  )
  if (length(cols) == 0 && reperes == 0) {
    return(paste0(intro, "::: {.depots-vide}\n\nAucune collection n'est encore en ligne.\n\n:::\n\n"))
  }
  total <- sum(vapply(cols, function(col) length(col$depots), integer(1)))
  chiffres <- c(
    if (length(cols) > 0) c(paste(length(cols), pluriel(length(cols), "collection")), nombre_depots(total)),
    if (reperes > 0) paste(reperes, pluriel(reperes, "repéré"), "en veille")
  )
  cartes <- c(
    vapply(seq_along(cols), function(i) carte_collection(cols[[i]], i), character(1)),
    if (reperes > 0) carte_reperes(themes)
  )
  sources <- if (reperes > 0) {
    sprintf("[Sources : [data/depots.yml](%1$sdata/depots.yml) et [data/veille.yml](%1$sdata/veille.yml)]{.source}", URL_DEPOT)
  } else source_fichier("data/depots.yml")
  paste0(
    intro,
    "[", paste(sprintf("[%s]{.depots-chiffre}", chiffres), collapse = " · "), "]{.depots-chiffres}\n\n",
    "::: {.depots-grille}\n\n", paste(cartes, collapse = ""), ":::\n\n",
    sources, "\n\n"
  )
}

# ── Page d'une collection : une fiche par dépôt ──────────────────────────────

ancre_depot <- function(nom) paste0("depot-", gsub("[^a-z0-9]+", "-", tolower(nom)))

# La fiche de veille qui présente aussi un dépôt (une au plus), ou NULL.
fiche_veille_du_depot <- function(veille, nom) {
  for (l in veille$liens) {
    for (dp in depots_du_lien(l)) if (identical(tolower(dp$nom), tolower(nom))) return(l)
  }
  NULL
}

# Une fiche de dépôt ; cite est la fiche de veille qui le présente aussi, s'il y en a une.
fiche_depot <- function(dp, rang, cite = NULL) {
  mots <- if (length(dp$mots_cles) > 0) {
    paste0("[", paste(sprintf("[%s]{.depot-mot}", echapper_md(unlist(dp$mots_cles))), collapse = " "), "]{.depot-mots} ")
  } else ""
  veille <- if (!is.null(cite)) {
    paste0(
      "::: {.depot-veille}\n\n",
      "[Cité dans ma veille]{.depot-veille-titre} [", echapper_md(cite$titre), "](/veille/index.qmd#", ancre_lien(cite$url), ")\n\n",
      ":::\n\n"
    )
  } else ""
  paste0(
    "::: {.depot #", ancre_depot(dp$nom), "}\n\n",
    sprintf("[%02d]{.depot-rang} [%s]{.depot-proprietaire}", rang, echapper_md(proprietaire(dp$nom))), "\n\n",
    "## ", echapper_md(nom_court(dp$nom)), " {.depot-nom}\n\n",
    "::: {.depot-quoi}\n\n", dp$titre, ".\n\n:::\n\n",
    "::: {.depot-volets}\n\n",
    "::: {.depot-volet .depot-utile}\n\n[En quoi il m'est utile]{.depot-volet-titre} ", dp$utile, "\n\n:::\n\n",
    "::: {.depot-volet .depot-retenir}\n\n[Ce que j'en retiens]{.depot-volet-titre} ", dp$retenir, "\n\n:::\n\n",
    ":::\n\n",
    veille,
    "::: {.depot-pied}\n\n",
    mots,
    "[[Ouvrir sur GitHub]{.depot-bouton-texte}[ (s'ouvre dans un nouvel onglet)]{.visually-hidden}](",
    dp$url, "){.depot-bouton hreflang=\"en\"}\n\n",
    ":::\n\n",
    ":::\n\n"
  )
}

# Sommaire de la page : les dépôts numérotés, chacun menant à sa fiche. (La table
# des matières de Quarto ne voit pas les titres posés dans les fiches.)
sommaire_collection <- function(col) {
  items <- vapply(seq_along(col$depots), function(i) {
    dp <- col$depots[[i]]
    sprintf("- [[%02d]{.depots-sommaire-rang} %s](#%s)", i, echapper_md(nom_court(dp$nom)), ancre_depot(dp$nom))
  }, character(1))
  paste0("::: {.depots-sommaire}\n\n", paste(items, collapse = "\n"), "\n\n:::\n\n")
}

page_collection <- function(d, id) {
  cols <- d$depots$collections
  col <- trouver(cols, id, "collection")
  src <- col$source
  entete <- paste0(
    "::: {.depots-entete}\n\n",
    "```{=html}\n<span class=\"depots-tuile depots-tuile-grande\">", icone_depots(col$icone), "</span>\n```\n\n",
    "::: {.depots-entete-texte}\n\n",
    col$resume, "\n\n",
    "[D'après [", echapper_md(src$titre), "](", src$url, "){hreflang=\"en\"}, de ", echapper_md(src$auteur),
    " (", echapper_md(src$site), ", ", date_longue(src$date), "). ",
    "Les textes de chaque fiche sont les miens, écrits à partir du README du dépôt.]{.depots-source}\n\n",
    ":::\n\n",
    ":::\n\n"
  )
  fiches <- vapply(seq_along(col$depots), function(i) {
    fiche_depot(col$depots[[i]], i, fiche_veille_du_depot(d$veille, col$depots[[i]]$nom))
  }, character(1))
  paste0(
    "::: {.depots-collection style=\"", style_collection(col), "\"}\n\n",
    entete,
    "[", nombre_depots(length(col$depots)), "]{.niveaux-total}\n\n",
    sommaire_collection(col),
    paste(fiches, collapse = ""),
    ":::\n\n",
    source_fichier("data/depots.yml"), "\n\n"
  )
}

# ── Page des dépôts repérés en veille ────────────────────────────────────────

# Les dépôts que présentent les fiches de veille sans qu'une collection les
# présente déjà, rangés par thème de veille : les thèmes dans l'ordre de
# veille.yml, les fiches de la plus récente à la plus ancienne, les dépôts dans
# l'ordre de leur fiche. Chacun garde sa fiche, et le nombre de dépôts qui la
# partagent avec lui.
themes_reperes <- function(d) {
  v <- d$veille
  cols <- d$depots$collections
  themes <- list()
  for (i in seq_along(v$themes)) {
    t <- v$themes[[i]]
    t$couleur <- couleur_theme(t, i)
    t$reperes <- list()
    for (l in liens_du_theme(v$liens, t$id)) {
      dd <- depots_du_lien(l)
      for (dp in dd) {
        if (!is.null(collection_du_depot(cols, dp$nom))) next
        t$reperes[[length(t$reperes) + 1]] <- list(nom = dp$nom, quoi = quoi_depot(dp, l), lien = l, avec = length(dd) - 1L)
      }
    }
    if (length(t$reperes) > 0) themes[[length(themes) + 1]] <- t
  }
  themes
}

nombre_reperes <- function(themes) sum(vapply(themes, function(t) length(t$reperes), integer(1)))

# Le titre d'une fiche de veille jusqu'à son deux-points : « Évaluer Jev ».
titre_court <- function(titre) sub("[\\s\u00a0]*:.*$", "", titre, perl = TRUE)

# Un dépôt repéré : ce qu'il est, quand je l'ai repéré, et le lien vers sa
# fiche de veille, nommée quand elle présente aussi d'autres dépôts.
fiche_repere <- function(r) {
  l <- r$lien
  lire <- if (r$avec > 0) {
    sprintf("Lire ma fiche « %s »", echapper_md(titre_court(l$titre)))
  } else "Lire ma fiche de veille"
  paste0(
    "::: {.repere #", ancre_depot(r$nom), "}\n\n",
    sprintf("[%s]{.depot-proprietaire}", echapper_md(proprietaire(r$nom))), "\n\n",
    "### ", echapper_md(nom_court(r$nom)), " {.repere-nom}\n\n",
    "::: {.repere-quoi}\n\n", ponctuer(majuscule(r$quoi)), "\n\n:::\n\n",
    "::: {.repere-pied}\n\n",
    # la date et le lien vers la fiche, l'un sous l'autre ; le bouton à côté
    "[", sprintf("[Repéré le %s]{.repere-date} ", date_longue(l$ajoute_le)),
    sprintf("[%s](/veille/index.qmd#%s){.repere-fiche}", lire, ancre_lien(l$url)), "]{.repere-infos} ",
    "[[Ouvrir sur GitHub]{.depot-bouton-texte}[ (s'ouvre dans un nouvel onglet)]{.visually-hidden}](https://github.com/",
    r$nom, "){.depot-bouton hreflang=\"en\"}\n\n",
    ":::\n\n",
    ":::\n\n"
  )
}

# Sommaire : un lien par thème, avec sa pastille et son nombre de dépôts.
sommaire_reperes <- function(themes) {
  if (length(themes) < 2) return("")
  items <- vapply(themes, function(t) {
    sprintf(
      "- [[%s]{.reperes-sommaire-nom} [%d]{.reperes-sommaire-compte}](#reperes-%s){style=\"--c-theme: var(--c-%s)\"}",
      echapper_md(t$titre), length(t$reperes), t$id, t$couleur
    )
  }, character(1))
  paste0("::: {.reperes-sommaire}\n\n", paste(items, collapse = "\n"), "\n\n:::\n\n")
}

# Un thème de veille : son titre, comme sur la page Veille, puis ses dépôts.
section_reperes <- function(t) {
  paste0(
    "::: {.reperes-theme #reperes-", t$id, " style=\"", style_couleur(t$couleur), "\"}\n\n",
    "## ", echapper_md(t$titre), " [", nombre_depots(length(t$reperes)), "]{.veille-compte}",
    " {#titre-reperes-", t$id, " .veille-theme-titre}\n\n",
    paste(vapply(t$reperes, fiche_repere, character(1)), collapse = ""),
    ":::\n\n"
  )
}

page_reperes <- function(d) {
  themes <- themes_reperes(d)
  n <- nombre_reperes(themes)
  dates <- unlist(lapply(themes, function(t) vapply(t$reperes, function(r) r$lien$ajoute_le, character(1))))
  entete <- paste0(
    "::: {.depots-entete}\n\n",
    "```{=html}\n<span class=\"depots-tuile depots-tuile-grande\">", icone_depots("veille"), "</span>\n```\n\n",
    "::: {.depots-entete-texte}\n\n",
    "Les dépôts GitHub croisés au fil de ma [veille](/veille/index.qmd), en dehors des collections. ",
    "Chacun renvoie à sa fiche de veille, où je dis ce que j'en retiens. Un dépôt qu'une collection ",
    "présente déjà n'est pas repris ici : sa fiche de veille mène à sa fiche détaillée.\n\n",
    "[Rangés par thème de veille, du plus récent au plus ancien",
    if (n > 0) paste0(" ; dernier repérage le ", date_longue(max(dates))), ".]{.depots-source}\n\n",
    ":::\n\n",
    ":::\n\n"
  )
  corps <- if (n == 0) {
    "::: {.depots-vide}\n\nAucun dépôt repéré pour l'instant.\n\n:::\n\n"
  } else {
    paste0(
      "[", nombre_depots(n), " · ", length(themes), " ", pluriel(length(themes), "thème"), "]{.niveaux-total}\n\n",
      sommaire_reperes(themes),
      paste(vapply(themes, section_reperes, character(1)), collapse = "")
    )
  }
  paste0(
    "::: {.depots-collection .reperes style=\"", STYLE_REPERES, "\"}\n\n",
    entete,
    corps,
    ":::\n\n",
    source_fichier("data/veille.yml"), "\n\n"
  )
}
