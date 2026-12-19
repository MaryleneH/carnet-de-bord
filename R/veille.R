# Page Veille : les liens de data/veille.yml, comme une bibliothèque.
# Vue d'ensemble d'abord, filtres ensuite, détails à la demande : un en-tête
# met le dernier ajout à la une ; la recherche et les thèmes sont à gauche ; les
# formats, les langues, le classement et l'affichage, au-dessus des fiches.
# Produit du Markdown Pandoc (en-tête, fiches) et un peu de HTML (outils).
# veille/filtre.js rend les outils actifs et replie chaque fiche sur son titre
# et le début de son résumé ; sans JavaScript, la page reste une liste
# complète, rangée par thème, toutes fiches ouvertes.
# Aucun nombre n'est écrit à la main : les compteurs viennent des données.

# Couleur d'un thème sans couleur choisie : la palette du cours, dans l'ordre.
PALETTE_THEMES <- c("bleu", "vert", "violet", "orange", "gris")

domaine <- function(url) sub("^www\\.", "", hote_url(url))

couleur_theme <- function(t, rang) {
  ou_sinon(t$couleur, PALETTE_THEMES[[(rang - 1) %% length(PALETTE_THEMES) + 1]])
}

majuscule <- function(x) paste0(toupper(substring(x, 1, 1)), substring(x, 2))

# Texte sûr dans du Markdown (titres, mots-clés) et dans du HTML (outils).
echapper_md <- function(x) gsub("([\\\\`*_\\[\\]<>])", "\\\\\\1", x, perl = TRUE)
# Dans le HTML brut, Pandoc ne pose pas l'apostrophe typographique : on la pose ici.
echapper_html <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  x <- gsub("\"", "&quot;", x, fixed = TRUE)
  gsub("'", "’", x, fixed = TRUE)
}

# La typographie de filters/typo-fr.lua, pour le texte posé en HTML brut, que le
# filtre ne voit pas : espace insécable avant « : » et « » », après « « », entre
# un nombre et le mot qui le suit ; espace fine insécable avant « ; ! ? % » et
# entre deux groupes de chiffres.
typo_fr <- function(x) {
  x <- gsub(" (?=[:\u00bb])", "\u00a0", x, perl = TRUE)
  x <- gsub(" (?=[;!?%])", "\u202f", x, perl = TRUE)
  x <- gsub("(\u00ab|n\u00b0) ", "\\1\u00a0", x, perl = TRUE)
  x <- gsub("(\\b\\d{1,3}) (?=\\d{3}\\b)", "\\1\u202f", x, perl = TRUE)
  gsub("(?<=\\d) (?=[^\\d\\s[:punct:]])", "\u00a0", x, perl = TRUE)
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

theme_du_lien <- function(themes, l) Filter(function(t) identical(t$id, l$theme), themes)[[1]]

# La couleur d'un thème et ses deux variantes (texte lisible, teinte de fond),
# comme pour les collections de la rubrique Dépôts.
style_theme <- function(t) style_couleur(t$couleur)

nombre_liens <- function(n) paste(n, pluriel(n, "lien"))

# Un texte qui finit par un point, sauf s'il porte déjà sa ponctuation finale.
ponctuer <- function(x) if (grepl("[.!?…]$", x)) x else paste0(x, ".")

# ── Dates ────────────────────────────────────────────────────────────────────

MOIS_COURTS <- c("janv.", "févr.", "mars", "avr.", "mai", "juin", "juil.", "août", "sept.", "oct.", "nov.", "déc.")

# « 18 déc. 2026 », « 1er déc. 2026 »
date_courte <- function(x) {
  d <- as.Date(as.character(x))
  jour <- as.integer(format(d, "%d"))
  paste(if (jour == 1) "1er" else jour, MOIS_COURTS[as.integer(format(d, "%m"))], format(d, "%Y"))
}

# « décembre 2026 » : le mois d'une date, pour le classement par date.
mois_de <- function(x) {
  d <- as.Date(as.character(x))
  paste(MOIS[as.integer(format(d, "%m"))], format(d, "%Y"))
}

# Rang de chaque lien du plus récent au plus ancien (à date égale, par titre),
# nommé par l'ancre de sa fiche : le classement par date suit ce rang.
rangs_par_date <- function(liens) {
  dates <- vapply(liens, function(l) l$ajoute_le, character(1))
  titres <- vapply(liens, function(l) l$titre, character(1))
  ordre <- order(dates, titres, decreasing = c(TRUE, FALSE), method = "radix")
  rang <- integer(length(liens))
  rang[ordre] <- seq_along(ordre)
  stats::setNames(rang, vapply(liens, function(l) ancre_lien(l$url), character(1)))
}

# ── Formats, langues et mots-clés ────────────────────────────────────────────

# Une icône par format, tracée au trait sur 24 × 24 : un repère pour l'œil,
# qui distingue d'un coup un article, un dépôt ou une vidéo.
ICONES_FORMATS <- c(
  "article" = '<path d="M6.5 3.5h7.5l4 4v13h-11.5z"/><path d="M14 3.5v4h4M9.5 12.5h5M9.5 16h5"/>',
  "article scientifique" = paste0(
    '<path d="M9.5 3.5h5M10.5 3.5v5.2l-5.1 8.9a2 2 0 0 0 1.7 2.9h9.8a2 2 0 0 0 1.7-2.9l-5.1-8.9V3.5"/>',
    '<path d="M7.6 14.5h8.8"/>'
  ),
  "documentation" = paste0(
    '<path d="M12 6.5c-1.8-1.6-4.6-2-8-1.5v13c3.4-.5 6.2-.1 8 1.5 1.8-1.6 4.6-2 8-1.5V5c-3.4-.5-6.2-.1-8 1.5z"/>',
    '<path d="M12 6.5v13"/>'
  ),
  # un escalier : on monte une marche après l'autre
  "tutoriel" = '<path d="M4 20h5v-5h5v-5h5V5"/>',
  "cours" = paste0(
    '<path d="M2.5 9.5 12 5l9.5 4.5L12 14z"/>',
    '<path d="M6.5 11.5v4.3c0 1.5 2.5 3.2 5.5 3.2s5.5-1.7 5.5-3.2v-4.3M21.5 9.5v5"/>'
  ),
  "outil" = '<rect x="3" y="4.5" width="18" height="15" rx="2.5"/><path d="m7.5 10 2.5 2-2.5 2M12.5 15h4"/>',
  "dépôt" = paste0(
    '<circle cx="6.5" cy="5.5" r="2"/><circle cx="6.5" cy="18.5" r="2"/><circle cx="17.5" cy="7.5" r="2"/>',
    '<path d="M6.5 7.5v9M17.5 9.5c0 4.5-5 3.5-9.6 7.4"/>'
  ),
  "vidéo" = '<rect x="3" y="5" width="18" height="14" rx="3.5"/><path d="M10.2 9.2v5.6l4.6-2.8z"/>',
  "podcast" = '<rect x="9" y="3.5" width="6" height="10.5" rx="3"/><path d="M5.5 11a6.5 6.5 0 0 0 13 0M12 17.5v3"/>',
  "discussion" = paste0(
    '<path d="M5 4.5h14a1.5 1.5 0 0 1 1.5 1.5v8.5a1.5 1.5 0 0 1-1.5 1.5h-8l-4.5 3.5V16H5',
    'a1.5 1.5 0 0 1-1.5-1.5V6A1.5 1.5 0 0 1 5 4.5z"/>'
  )
)

icone_format <- function(type, classe = "veille-icone") {
  traits <- if (type %in% names(ICONES_FORMATS)) ICONES_FORMATS[[type]] else ICONES_FORMATS[["article"]]
  sprintf(
    '<span class="%s" aria-hidden="true"><svg viewBox="0 0 24 24" focusable="false">%s</svg></span>',
    classe, traits
  )
}

LANGUES_NOMS <- c(fr = "Français", en = "Anglais")
nom_langue <- function(x) if (x %in% names(LANGUES_NOMS)) LANGUES_NOMS[[x]] else x

# Valeurs présentes et leur nombre de liens, de la plus fréquente à la plus rare
# (à nombre égal, dans l'ordre alphabétique).
compter_valeurs <- function(x) {
  n <- table(x)
  valeurs <- names(n)
  ordre <- order(-as.integer(n), valeurs, method = "radix")
  stats::setNames(as.integer(n)[ordre], valeurs[ordre])
}

# Clé d'un mot-clé : sans casse ni guillemet, apostrophe droite.
cle_mot <- function(x) tolower(trimws(gsub("[’‘]", "'", gsub("\"", "", x, fixed = TRUE))))

# Nombre de fiches qui portent chaque mot-clé.
frequences_mots <- function(liens) {
  cles <- unlist(lapply(liens, function(l) unique(cle_mot(unlist(l$mots_cles)))))
  if (length(cles) == 0) return(integer())
  n <- table(cles)
  stats::setNames(as.integer(n), names(n))
}

# Un mot-clé que plusieurs fiches partagent devient un filtre (veille/filtre.js) :
# il porte sa clé et le nombre de fiches qui le partagent.
mot_cle <- function(m, frequences) {
  cle <- cle_mot(m)
  n <- if (cle %in% names(frequences)) frequences[[cle]] else 1L
  if (n < 2) return(sprintf("[%s]{.veille-mot}", echapper_md(m)))
  sprintf("[%s]{.veille-mot .veille-mot-partage data-mot=\"%s\" data-nombre=\"%d\"}", echapper_md(m), cle, n)
}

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

# Une fiche : l'icône de son format, sa ligne de description (thème, format,
# site, langue, date), son titre et son résumé, puis ses détails (pourquoi,
# mots-clés, renvoi vers Dépôts). Ses attributs data-… servent aux filtres et
# au classement par date.
fiche_lien <- function(l, t, collections = list(), frequences = integer(), rang = NA_integer_) {
  ancre <- ancre_lien(l$url)
  en <- identical(l$langue, "en")
  meta <- c(
    sprintf("[%s]{.veille-carte-theme}", echapper_md(t$titre)),
    sprintf("[%s]{.veille-type}", majuscule(l$type)),
    sprintf("[%s]{.veille-domaine}", domaine(l$url)),
    if (en) "[en anglais]{.veille-langue}",
    # la date courte se voit ; la date entière se lit
    sprintf(
      "[[Ajouté le %s]{.visually-hidden}[%s]{aria-hidden=\"true\"}]{.veille-date}",
      date_longue(l$ajoute_le), date_courte(l$ajoute_le)
    )
  )
  lien <- sprintf(
    # espace insécable dans le texte caché : rien de souligné après le titre
    "[[%s]{.veille-titre-texte}[ (s'ouvre dans un nouvel onglet)]{.visually-hidden}](%s){%s}",
    echapper_md(l$titre), l$url, if (en) "hreflang=\"en\"" else ""
  )
  mots <- if (length(l$mots_cles) > 0) {
    paste(vapply(unlist(l$mots_cles), mot_cle, character(1), frequences = frequences), collapse = " ")
  } else ""
  renvoi <- renvoi_depots(l, collections)
  pied <- c(
    if (nzchar(mots)) paste0("[", mots, "]{.veille-mots}"),
    if (!is.null(renvoi)) sprintf("[Voir dans Dépôts](%s){.veille-vers-depots}", renvoi)
  )
  attributs <- sprintf(
    " data-theme=\"%s\" data-format=\"%s\" data-langue=\"%s\" data-date=\"%s\" data-mois=\"%s\"%s style=\"%s\"",
    t$id, l$type, l$langue, l$ajoute_le, mois_de(l$ajoute_le),
    if (is.na(rang)) "" else sprintf(" data-rang=\"%d\"", rang),
    style_theme(t)
  )
  paste0(
    "::: {.veille-lien #", ancre, attributs, "}\n\n",
    "```{=html}\n", icone_format(l$type), "\n```\n\n",
    "[", paste(meta, collapse = " "), "]{.veille-meta}\n\n",
    "### ", lien, " {.veille-titre}\n\n",
    "::: {.veille-resume}\n\n", l$resume, "\n\n", liste_depots(l, collections), ":::\n\n",
    "::: {.veille-details #details-", ancre, "}\n\n",
    if (!is.null(l$pourquoi)) {
      paste0("::: {.veille-pourquoi}\n\n[Pourquoi je le garde]{.veille-pourquoi-titre} ", l$pourquoi, "\n\n:::\n\n")
    } else "",
    if (length(pied) > 0) paste0("::: {.veille-pied}\n\n", paste(pied, collapse = " "), "\n\n:::\n\n") else "",
    ":::\n\n",
    ":::\n\n"
  )
}

section_theme <- function(t, collections = list(), frequences = integer(), rangs = integer()) {
  fiches <- vapply(t$liens, function(l) {
    ancre <- ancre_lien(l$url)
    fiche_lien(l, t, collections, frequences, if (ancre %in% names(rangs)) rangs[[ancre]] else NA_integer_)
  }, character(1))
  paste0(
    "::: {.veille-theme #theme-", t$id, " data-theme=\"", t$id, "\" style=\"", style_theme(t), "\"}\n\n",
    "## ", echapper_md(t$titre), " [", nombre_liens(length(t$liens)), "]{.veille-compte} {#titre-", t$id, " .veille-theme-titre}\n\n",
    if (!is.null(t$description)) paste0("[", t$description, "]{.veille-theme-description}\n\n") else "",
    paste(fiches, collapse = ""),
    ":::\n\n"
  )
}

# ── En-tête : les chiffres de la veille et le dernier ajout, à la une ────────

ICONE_FLECHE <- paste0(
  '<svg class="fleche-icone" viewBox="0 0 16 16" aria-hidden="true" focusable="false">',
  '<path d="M3 8h9.5M8.5 4l4 4-4 4"/></svg>'
)

# Les chiffres de la veille ; la date du dernier ajout est sur sa carte, à côté.
chiffres_veille <- function(v, themes) {
  # chaque morceau reste sur une ligne : la coupure se fait aux points médians
  paste(
    sprintf("[%s]{.veille-chiffre}", c(
      nombre_liens(length(v$liens)),
      paste(length(themes), pluriel(length(themes), "thème"))
    )),
    collapse = " · "
  )
}

# La carte « à la une » mène à la fiche du dernier lien ajouté, sur cette page :
# toute la carte est cliquable. En HTML, pour que chaque ligne porte sa classe.
une_veille <- function(l, t) {
  meta <- c(majuscule(l$type), domaine(l$url), if (identical(l$langue, "en")) "en anglais")
  texte <- function(x) echapper_html(typo_fr(x))
  paste0(
    "```{=html}\n",
    "<div class=\"veille-une\" style=\"", style_theme(t), "\">\n",
    icone_format(l$type, "veille-une-icone"), "\n",
    "<p class=\"veille-une-tete\"><span class=\"veille-une-surtitre\">Dernier ajout · ",
    texte(date_longue(l$ajoute_le)), "</span><span class=\"veille-une-theme\">", texte(t$titre), "</span></p>\n",
    "<p class=\"veille-une-titre\"><a class=\"veille-une-lien\" href=\"#", ancre_lien(l$url), "\">",
    texte(l$titre), "</a></p>\n",
    "<p class=\"veille-une-meta\">", texte(paste(meta, collapse = " · ")), "</p>\n",
    "<p class=\"veille-une-action\" aria-hidden=\"true\">Lire la fiche <span class=\"veille-une-fleche\">",
    ICONE_FLECHE, "</span></p>\n",
    "</div>\n",
    "```\n\n"
  )
}

entete_veille <- function(v, themes) {
  vide <- length(v$liens) == 0
  paste0(
    "::: {.hero .veille-hero}\n\n::: {.hero-texte}\n\n",
    if (vide) "" else paste0("[", chiffres_veille(v, themes), "]{.hero-pastille .veille-chiffres}\n\n"),
    "# Veille {.hero-titre}\n\n",
    "[Les liens que je garde, rangés par thème. Pour chacun : ce qu'il contient, et pourquoi je le garde.]{.intro}\n\n",
    ":::\n\n",
    if (vide) "" else {
      l <- derniers_liens(v, 1)[[1]]
      une_veille(l, theme_du_lien(themes, l))
    },
    ":::\n\n"
  )
}

# ── Outils (HTML, activés par veille/filtre.js) ──────────────────────────────

# Un bouton de thème : sa pastille, son nom, son nombre de liens et une barre
# proportionnelle à ce nombre (part du thème le plus fourni).
bouton_filtre <- function(id, nom, n, style = NULL, actif = FALSE, part = NULL) {
  sprintf(
    paste0(
      "<button type=\"button\" class=\"veille-filtre\" data-theme=\"%s\" aria-pressed=\"%s\"%s>",
      "<span class=\"veille-pastille\" aria-hidden=\"true\"></span>",
      "<span class=\"veille-filtre-nom\">%s</span>",
      "<span class=\"veille-filtre-compte\">%d</span>%s</button>"
    ),
    id, if (actif) "true" else "false",
    if (is.null(style)) "" else sprintf(" style=\"%s\"", style),
    echapper_html(nom), as.integer(n),
    if (is.null(part)) "" else sprintf(
      "<span class=\"veille-filtre-barre\" aria-hidden=\"true\"><span style=\"width: %s%%\"></span></span>",
      format(round(100 * part, 1), nsmall = 1)
    )
  )
}

# Colonne de gauche : la recherche, puis les thèmes.
outils_veille <- function(themes, total) {
  plus_grand <- max(vapply(themes, function(t) length(t$liens), integer(1)))
  boutons <- c(
    bouton_filtre("tous", "Tous les thèmes", total, actif = TRUE),
    vapply(themes, function(t) {
      bouton_filtre(t$id, t$titre, length(t$liens), style_theme(t), part = length(t$liens) / plus_grand)
    }, character(1))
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
    "autocomplete=\"off\" spellcheck=\"false\" aria-describedby=\"veille-statut\" aria-keyshortcuts=\"/\">",
    "<button type=\"button\" class=\"veille-effacer\" aria-label=\"Effacer la recherche\" hidden>",
    "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\"><path d=\"M7 7l10 10M17 7 7 17\"/></svg>",
    "</button>",
    "<kbd class=\"veille-raccourci\" aria-hidden=\"true\">/</kbd>",
    "</div>\n</div>\n",
    "<div class=\"veille-filtres\" role=\"group\" aria-labelledby=\"veille-filtres-titre\">\n",
    "<p class=\"veille-etiquette\" id=\"veille-filtres-titre\">Thèmes</p>\n",
    paste(boutons, collapse = "\n"), "\n",
    "</div>\n</div>\n",
    "```\n\n"
  )
}

option_html <- function(valeur, nom, n, choisie = FALSE) {
  sprintf(
    "<option value=\"%s\" data-nom=\"%s\"%s>%s (%d)</option>",
    echapper_html(valeur), echapper_html(nom), if (choisie) " selected" else "", echapper_html(nom), as.integer(n)
  )
}

choix_liste <- function(id, etiquette, options) {
  paste0(
    "<div class=\"veille-choix veille-choix-liste\">",
    "<label class=\"veille-etiquette\" for=\"", id, "\">", etiquette, "</label>",
    "<span class=\"veille-select-cadre\"><select id=\"", id, "\" class=\"veille-select\">",
    paste(options, collapse = ""),
    "</select></span></div>\n"
  )
}

choix_segments <- function(id, etiquette, attribut, valeurs, noms, defaut) {
  boutons <- sprintf(
    "<button type=\"button\" class=\"veille-segment\" data-%s=\"%s\" aria-pressed=\"%s\">%s</button>",
    attribut, valeurs, ifelse(valeurs == defaut, "true", "false"), noms
  )
  paste0(
    "<div class=\"veille-choix veille-choix-segments veille-choix-", attribut, "\">",
    "<span class=\"veille-etiquette\" id=\"", id, "\">", etiquette, "</span>",
    "<div class=\"veille-segments\" role=\"group\" aria-labelledby=\"", id, "\">",
    paste(boutons, collapse = ""),
    "</div></div>\n"
  )
}

ICONE_REGLAGES <- paste0(
  "<svg class=\"veille-affiner-icone\" viewBox=\"0 0 24 24\" aria-hidden=\"true\" focusable=\"false\">",
  "<path d=\"M4 7h9M17 7h3M4 17h3M11 17h9\"/><circle cx=\"15\" cy=\"7\" r=\"2\"/><circle cx=\"9\" cy=\"17\" r=\"2\"/></svg>"
)

# Au-dessus des fiches : le nombre de liens trouvés ; format, langue,
# classement et affichage (sur téléphone, derrière le bouton « Filtrer et
# classer ») ; puis les filtres actifs, que l'on retire d'un geste.
barre_veille <- function(liens) {
  total <- length(liens)
  formats <- compter_valeurs(vapply(liens, function(l) l$type, character(1)))
  langues <- compter_valeurs(vapply(liens, function(l) l$langue, character(1)))
  paste0(
    "```{=html}\n",
    "<div class=\"veille-tete-liste\">\n",
    "<p class=\"veille-statut\" id=\"veille-statut\" role=\"status\"></p>\n",
    "<button type=\"button\" class=\"veille-affiner\" aria-expanded=\"false\" aria-controls=\"veille-barre\" hidden>",
    ICONE_REGLAGES, "Filtrer et classer<span class=\"veille-affiner-nombre\" hidden></span></button>\n",
    "<div class=\"veille-barre\" id=\"veille-barre\" hidden>\n",
    choix_liste("veille-format", "Format", c(
      option_html("tous", "Tous les formats", total, choisie = TRUE),
      vapply(names(formats), function(f) option_html(f, majuscule(f), formats[[f]]), character(1))
    )),
    choix_liste("veille-langue", "Langue", c(
      option_html("toutes", "Toutes les langues", total, choisie = TRUE),
      vapply(names(langues), function(x) option_html(x, nom_langue(x), langues[[x]]), character(1))
    )),
    choix_segments("veille-tri-titre", "Classer", "tri", c("theme", "date"), c("Par thème", "Par date"), "theme"),
    choix_segments(
      "veille-affichage-titre", "Afficher", "affichage",
      c("titres", "apercus", "fiches"), c("Titres", "Aperçus", "Fiches"), "apercus"
    ),
    "</div>\n",
    "<div class=\"veille-actifs\" hidden></div>\n",
    "</div>\n",
    "```\n\n"
  )
}

# ── Aperçu sur le tableau de bord ────────────────────────────────────────────

# Les derniers liens ajoutés : thème, titre et date. Chaque carte mène à la
# fiche du lien sur la page Veille, qui s'y ouvre.
derniers_liens <- function(v, n = 3) {
  dates <- vapply(v$liens, function(l) l$ajoute_le, character(1))
  titres <- vapply(v$liens, function(l) l$titre, character(1))
  utils::head(v$liens[order(dates, titres, decreasing = c(TRUE, FALSE), method = "radix")], n)
}

apercu_veille <- function(d, n = 3) {
  v <- d$veille
  if (length(v$liens) == 0) return("")
  themes <- themes_garnis(v)
  cartes <- vapply(derniers_liens(v, n), function(l) {
    paste0(
      "::: {.apercu-lien}\n\n",
      "[", theme_du_lien(themes, l)$titre, "]{.apercu-theme}\n\n",
      "[[", echapper_md(l$titre), "]{.apercu-titre}](/veille/index.qmd#", ancre_lien(l$url), "){.apercu-ancre}\n\n",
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
  if (total == 0) return(paste0(entete_veille(v, themes), "[Aucun lien pour l'instant.]{.veille-chiffres}\n\n"))
  frequences <- frequences_mots(v$liens)
  rangs <- rangs_par_date(v$liens)
  paste0(
    entete_veille(v, themes),
    "::: {.veille}\n\n",
    outils_veille(themes, total),
    "::: {.veille-liste}\n\n",
    barre_veille(v$liens),
    paste(vapply(themes, section_theme, character(1),
      collections = d$depots$collections, frequences = frequences, rangs = rangs
    ), collapse = ""),
    source_fichier("data/veille.yml"), "\n\n",
    ":::\n\n",
    ":::\n\n"
  )
}
