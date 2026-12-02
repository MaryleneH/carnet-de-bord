# Rubrique Dépôts : des collections de dépôts GitHub pour apprendre un sujet,
# chacune reprise de la liste d'un article (data/depots.yml). Le sommaire
# montre une carte par collection ; chaque collection a sa page, avec une fiche
# par dépôt : ce que c'est, en quoi il m'est utile, ce que j'en retiens.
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
  )
)

icone_depots <- function(nom) {
  sprintf(
    '<svg class="depots-icone-svg" viewBox="0 0 24 24" aria-hidden="true" focusable="false">%s</svg>',
    ICONES_SVG[[nom]]
  )
}

# La couleur d'une collection, et ses deux variantes : texte lisible et teinte de fond.
style_collection <- function(col) {
  sprintf("--c-theme: var(--c-%1$s); --c-theme-texte: var(--c-texte-%1$s); --c-theme-teinte: var(--c-teinte-%1$s)", col$couleur)
}

nombre_depots <- function(n) paste(n, pluriel(n, "dépôt"))
lien_collection <- function(col) paste0("/depots/", col$id, ".qmd")
nom_court <- function(nom) sub("^[^/]*/", "", nom)
proprietaire <- function(nom) sub("/.*$", "", nom)

# ── Sommaire : une carte par collection ──────────────────────────────────────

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
    "```{=html}\n",
    "<div class=\"depots-carte-tete\">",
    "<span class=\"depots-tuile\">", icone_depots(col$icone), "</span>",
    "<span class=\"depots-compte\"><span class=\"depots-compte-nombre\">", n, "</span>",
    "<span class=\"depots-compte-texte\">", pluriel(n, "dépôt"), "</span></span>",
    "</div>\n",
    "```\n\n",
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

page_depots <- function(d) {
  cols <- d$depots$collections
  intro <- paste0(
    "::: {.depots-intro}\n\n",
    "Apprendre un sujet en lisant du code. Chaque collection reprend la liste de dépôts GitHub ",
    "d'un article ; pour chaque dépôt, je dis en quoi il m'est utile et ce que j'en retiens.\n\n",
    ":::\n\n"
  )
  if (length(cols) == 0) {
    return(paste0(intro, "::: {.depots-vide}\n\nAucune collection n'est encore en ligne.\n\n:::\n\n"))
  }
  total <- sum(vapply(cols, function(col) length(col$depots), integer(1)))
  chiffres <- paste(
    sprintf("[%s]{.depots-chiffre}", c(paste(length(cols), pluriel(length(cols), "collection")), nombre_depots(total))),
    collapse = " · "
  )
  cartes <- vapply(seq_along(cols), function(i) carte_collection(cols[[i]], i), character(1))
  paste0(
    intro,
    "[", chiffres, "]{.depots-chiffres}\n\n",
    "::: {.depots-grille}\n\n", paste(cartes, collapse = ""), ":::\n\n",
    source_fichier("data/depots.yml"), "\n\n"
  )
}

# ── Page d'une collection : une fiche par dépôt ──────────────────────────────

ancre_depot <- function(nom) paste0("depot-", gsub("[^a-z0-9]+", "-", tolower(nom)))

fiche_depot <- function(dp, rang) {
  mots <- if (length(dp$mots_cles) > 0) {
    paste0("[", paste(sprintf("[%s]{.depot-mot}", echapper_md(unlist(dp$mots_cles))), collapse = " "), "]{.depot-mots} ")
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
  fiches <- vapply(seq_along(col$depots), function(i) fiche_depot(col$depots[[i]], i), character(1))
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
