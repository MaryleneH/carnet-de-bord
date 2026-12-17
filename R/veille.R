# Page Veille : les liens de data/veille.yml, rangés par thème.
# Produit du Markdown Pandoc (les fiches) et un peu de HTML (recherche et
# filtres). veille/filtre.js rend la recherche et les filtres actifs ; sans
# JavaScript, la page reste une liste complète, rangée par thème.
# Aucun nombre n'est écrit à la main : les compteurs viennent des données.

# Couleur d'un thème sans couleur choisie : la palette du cours, dans l'ordre.
PALETTE_THEMES <- c("bleu", "vert", "violet", "orange", "gris")

domaine <- function(url) sub("^www\\.", "", hote_url(url))

couleur_theme <- function(t, rang) {
  ou_sinon(t$couleur, PALETTE_THEMES[[(rang - 1) %% length(PALETTE_THEMES) + 1]])
}

majuscule <- function(x) paste0(toupper(substring(x, 1, 1)), substring(x, 2))

# Texte sûr dans du Markdown (titres, mots-clés) et dans du HTML (filtres).
echapper_md <- function(x) gsub("([\\\\`*_\\[\\]<>])", "\\\\\\1", x, perl = TRUE)
# Dans le HTML brut, Pandoc ne pose pas l'apostrophe typographique : on la pose ici.
echapper_html <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  x <- gsub("\"", "&quot;", x, fixed = TRUE)
  gsub("'", "’", x, fixed = TRUE)
}

# Liens d'un thème, du plus récent au plus ancien (à date égale, par titre).
liens_du_theme <- function(liens, id) {
  ll <- Filter(function(l) identical(l$theme, id), liens)
  if (length(ll) < 2) return(ll)
  dates <- vapply(ll, function(l) l$ajoute_le, character(1))
  titres <- vapply(ll, function(l) l$titre, character(1))
  ll[order(dates, titres, decreasing = c(TRUE, FALSE), method = "radix")]
}

# Thèmes qui ont au moins un lien, dans l'ordre du fichier, avec leur couleur.
themes_garnis <- function(v) {
  garnis <- list()
  for (i in seq_along(v$themes)) {
    t <- v$themes[[i]]
    t$couleur <- couleur_theme(t, i)
    t$liens <- liens_du_theme(v$liens, t$id)
    if (length(t$liens) > 0) garnis[[length(garnis) + 1]] <- t
  }
  garnis
}

style_theme <- function(t) sprintf("--c-theme: var(--c-%s)", t$couleur)

nombre_liens <- function(n) paste(n, pluriel(n, "lien"))

# Un texte qui finit par un point, sauf s'il porte déjà sa ponctuation finale.
ponctuer <- function(x) if (grepl("[.!?…]$", x)) x else paste0(x, ".")

# ── Dépôts GitHub d'une fiche ────────────────────────────────────────────────

# Ce qu'est un dépôt présenté par une fiche : son texte quoi ; à défaut (la
# fiche mène au dépôt), le titre de la fiche, sans le nom du dépôt en tête
# (« PaperDraw : plusieurs modèles… » donne « plusieurs modèles… »).
quoi_depot <- function(dp, l) {
  if (!is.null(dp$quoi)) return(dp$quoi)
  nom <- sub("^[^/]*/", "", dp$nom)
  titre <- l$titre
  if (startsWith(tolower(titre), tolower(nom))) {
    reste <- substring(titre, nchar(nom) + 1)
    if (grepl("^[\\s\u00a0]*:", reste, perl = TRUE)) titre <- sub("^[\\s\u00a0]*:[\\s\u00a0]*", "", reste, perl = TRUE)
  }
  titre
}

# Une fiche qui présente plusieurs dépôts, ou un autre que celui de son
# adresse, les liste sous son résumé. Un dépôt présent dans une collection
# renvoie à sa fiche détaillée.
liste_depots <- function(l, collections) {
  dd <- depots_du_lien(l)
  propre <- depot_de_url(l$url)
  if (length(dd) == 0) return("")
  if (length(dd) == 1 && !is.null(propre) && identical(tolower(dd[[1]]$nom), tolower(propre))) return("")
  items <- vapply(dd, function(dp) {
    col <- collection_du_depot(collections, dp$nom)
    renvoi <- if (is.null(col)) "" else sprintf(
      " [Fiche détaillée dans la collection [%s](%s#%s).]{.veille-depot-renvoi}",
      echapper_md(col$titre), lien_collection(col), ancre_depot(dp$nom)
    )
    sprintf(
      "- [%s](https://github.com/%s){hreflang=\"en\"} : %s%s",
      echapper_md(dp$nom), dp$nom, ponctuer(quoi_depot(dp, l)), renvoi
    )
  }, character(1))
  paste0("::: {.veille-depots}\n\n", paste(items, collapse = "\n"), "\n\n:::\n\n")
}

# Où retrouver les dépôts d'une fiche dans la rubrique Dépôts : sur la page des
# dépôts repérés en veille, au premier dépôt qu'aucune collection ne présente ;
# sinon, à la fiche détaillée du premier dépôt, dans sa collection.
renvoi_depots <- function(l, collections) {
  dd <- depots_du_lien(l)
  if (length(dd) == 0) return(NULL)
  for (dp in dd) {
    if (is.null(collection_du_depot(collections, dp$nom))) return(paste0(LIEN_REPERES, "#", ancre_depot(dp$nom)))
  }
  paste0(lien_collection(collection_du_depot(collections, dd[[1]]$nom)), "#", ancre_depot(dd[[1]]$nom))
}

# ── Fiche d'un lien ──────────────────────────────────────────────────────────

fiche_lien <- function(l, t, collections = list()) {
  meta <- c(
    sprintf("[%s]{.veille-domaine}", domaine(l$url)),
    sprintf("[%s]{.veille-type}", majuscule(l$type)),
    if (identical(l$langue, "en")) "[en anglais]{.veille-langue}"
  )
  lien <- sprintf(
    # espace insécable dans le texte caché : rien de souligné après le titre
    "[[%s]{.veille-titre-texte}[ (s'ouvre dans un nouvel onglet)]{.visually-hidden}](%s){%s}",
    echapper_md(l$titre), l$url, if (identical(l$langue, "en")) "hreflang=\"en\"" else ""
  )
  mots <- if (length(l$mots_cles) > 0) {
    paste(sprintf("[%s]{.veille-mot}", echapper_md(l$mots_cles)), collapse = " ")
  } else ""
  renvoi <- renvoi_depots(l, collections)
  paste0(
    "::: {.veille-lien #", ancre_lien(l$url), " data-theme=\"", t$id, "\"}\n\n",
    "[", paste(meta, collapse = " "), "]{.veille-meta}\n\n",
    "### ", lien, " {.veille-titre}\n\n",
    "::: {.veille-resume}\n\n", l$resume, "\n\n", liste_depots(l, collections), ":::\n\n",
    if (!is.null(l$pourquoi)) {
      paste0("::: {.veille-pourquoi}\n\n[Pourquoi je le garde]{.veille-pourquoi-titre} ", l$pourquoi, "\n\n:::\n\n")
    } else "",
    "::: {.veille-pied}\n\n",
    if (nzchar(mots)) paste0("[", mots, "]{.veille-mots} ") else "",
    sprintf("[Ajouté le %s]{.veille-date}", date_longue(l$ajoute_le)),
    if (!is.null(renvoi)) sprintf(" [Voir dans Dépôts](%s){.veille-vers-depots}", renvoi) else "",
    "\n\n",
    ":::\n\n",
    ":::\n\n"
  )
}

section_theme <- function(t, collections = list()) {
  paste0(
    "::: {.veille-theme #theme-", t$id, " data-theme=\"", t$id, "\" style=\"", style_theme(t), "\"}\n\n",
    "## ", echapper_md(t$titre), " [", nombre_liens(length(t$liens)), "]{.veille-compte} {#titre-", t$id, " .veille-theme-titre}\n\n",
    if (!is.null(t$description)) paste0("[", t$description, "]{.veille-theme-description}\n\n") else "",
    paste(vapply(t$liens, fiche_lien, character(1), t = t, collections = collections), collapse = ""),
    ":::\n\n"
  )
}

# ── Recherche et filtres (HTML, activés par veille/filtre.js) ────────────────

bouton_filtre <- function(id, nom, n, style = NULL, actif = FALSE) {
  sprintf(
    paste0(
      "<button type=\"button\" class=\"veille-filtre\" data-theme=\"%s\" aria-pressed=\"%s\"%s>",
      "<span class=\"veille-pastille\" aria-hidden=\"true\"></span>",
      "<span class=\"veille-filtre-nom\">%s</span>",
      "<span class=\"veille-filtre-compte\">%d</span></button>"
    ),
    id, if (actif) "true" else "false",
    if (is.null(style)) "" else sprintf(" style=\"%s\"", style),
    echapper_html(nom), as.integer(n)
  )
}

outils_veille <- function(themes, total) {
  boutons <- c(
    bouton_filtre("tous", "Tous les thèmes", total, actif = TRUE),
    vapply(themes, function(t) bouton_filtre(t$id, t$titre, length(t$liens), style_theme(t)), character(1))
  )
  paste0(
    "```{=html}\n",
    "<div class=\"veille-outils\" hidden>\n",
    "<div class=\"veille-recherche\">\n",
    "<label class=\"veille-etiquette\" for=\"veille-recherche\">Rechercher</label>\n",
    "<div class=\"veille-champ\">",
    "<svg class=\"veille-loupe\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\">",
    "<circle cx=\"10.5\" cy=\"10.5\" r=\"6.5\"/><path d=\"M15.5 15.5 20 20\"/></svg>",
    "<input id=\"veille-recherche\" type=\"search\" placeholder=\"Titre, mot-clé, site…\" ",
    "autocomplete=\"off\" spellcheck=\"false\" aria-describedby=\"veille-statut\">",
    "</div>\n</div>\n",
    "<div class=\"veille-filtres\" role=\"group\" aria-labelledby=\"veille-filtres-titre\">\n",
    "<p class=\"veille-etiquette\" id=\"veille-filtres-titre\">Thèmes</p>\n",
    paste(boutons, collapse = "\n"), "\n",
    "</div>\n</div>\n",
    "```\n\n"
  )
}

# ── Aperçu sur le tableau de bord ────────────────────────────────────────────

# Les derniers liens ajoutés : thème, titre et date. Chaque carte mène au thème
# du lien sur la page Veille, où un lien récent figure en tête.
ICONE_FLECHE <- paste0(
  '<svg class="fleche-icone" viewBox="0 0 16 16" aria-hidden="true" focusable="false">',
  '<path d="M3 8h9.5M8.5 4l4 4-4 4"/></svg>'
)

derniers_liens <- function(v, n = 3) {
  dates <- vapply(v$liens, function(l) l$ajoute_le, character(1))
  titres <- vapply(v$liens, function(l) l$titre, character(1))
  utils::head(v$liens[order(dates, titres, decreasing = c(TRUE, FALSE), method = "radix")], n)
}

apercu_veille <- function(d, n = 3) {
  v <- d$veille
  if (length(v$liens) == 0) return("")
  themes <- themes_garnis(v)
  titre_theme <- function(id) Filter(function(t) identical(t$id, id), themes)[[1]]$titre
  cartes <- vapply(derniers_liens(v, n), function(l) {
    paste0(
      "::: {.apercu-lien}\n\n",
      "[", titre_theme(l$theme), "]{.apercu-theme}\n\n",
      "[[", echapper_md(l$titre), "]{.apercu-titre}](/veille/index.qmd#theme-", l$theme, "){.apercu-ancre}\n\n",
      "[Ajouté le ", date_longue(l$ajoute_le), "]{.apercu-date} [", ICONE_FLECHE, "]{.apercu-fleche}\n\n",
      ":::\n\n"
    )
  }, character(1))
  paste0(
    titre_section(
      "Dans la veille",
      paste0(nombre_liens(length(v$liens)), " · ", length(themes), " ", pluriel(length(themes), "thème"))
    ),
    "::: {.apercu-veille}\n\n", paste(cartes, collapse = ""), ":::\n\n",
    "::: {.boutons}\n\n[Toute la veille](/veille/index.qmd){.bouton .bouton-second}\n\n:::\n\n"
  )
}

# ── Page ─────────────────────────────────────────────────────────────────────

page_veille <- function(d) {
  v <- d$veille
  themes <- themes_garnis(v)
  total <- length(v$liens)
  if (total == 0) return("[Aucun lien pour l'instant.]{.veille-chiffres}\n\n")
  dernier <- max(vapply(v$liens, function(l) l$ajoute_le, character(1)))
  # chaque morceau reste sur une ligne : la coupure se fait aux points médians
  chiffres <- paste(
    sprintf("[%s]{.veille-chiffre}", c(
      nombre_liens(total),
      paste(length(themes), pluriel(length(themes), "thème")),
      paste("dernier ajout le", date_longue(dernier))
    )),
    collapse = " · "
  )
  paste0(
    "[", chiffres, "]{.veille-chiffres}\n\n",
    "::: {.veille}\n\n",
    outils_veille(themes, total),
    "::: {.veille-liste}\n\n",
    "```{=html}\n<p class=\"veille-statut\" id=\"veille-statut\" role=\"status\"></p>\n```\n\n",
    paste(vapply(themes, section_theme, character(1), collections = d$depots$collections), collapse = ""),
    source_fichier("data/veille.yml"), "\n\n",
    ":::\n\n",
    ":::\n\n"
  )
}
