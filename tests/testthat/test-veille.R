source(if (file.exists("R/pages.R")) "R/pages.R" else "../../R/pages.R", encoding = "UTF-8")
source(if (file.exists("R/veille.R")) "R/veille.R" else "../../R/veille.R", encoding = "UTF-8")

racine <- if (file.exists("_quarto.yml")) "." else "../.."
dossier_fixtures <- if (dir.exists("tests/testthat/fixtures")) "tests/testthat/fixtures" else "fixtures"

test_that("chaque lien est rangé sous son thème, du plus récent au plus ancien", {
  d <- lire_tout(dossier_fixtures)
  page <- page_veille(d)
  for (l in d$veille$liens) {
    expect_match(page, sprintf("](%s)", l$url), fixed = TRUE)
    expect_match(page, l$titre, fixed = TRUE)
    expect_match(page, l$resume, fixed = TRUE)
  }
  # un thème sans lien n'apparaît pas
  expect_false(grepl("Thème sans lien", page, fixed = TRUE))
  # thèmes dans l'ordre du fichier, liens les plus récents d'abord
  expect_lt(regexpr("## Thème A", page, fixed = TRUE), regexpr("## Thème B", page, fixed = TRUE))
  expect_lt(regexpr("Lien récent", page, fixed = TRUE), regexpr("Lien ancien", page, fixed = TRUE))
})

test_that("les compteurs de la page viennent des données", {
  d <- lire_tout(dossier_fixtures)
  page <- page_veille(d)
  # la date du dernier ajout est sur sa carte, à la une
  expect_match(page, "[3 liens]{.veille-chiffre} · [2 thèmes]{.veille-chiffre}]{.hero-pastille .veille-chiffres}", fixed = TRUE)
  expect_match(page, "## Thème A [2 liens]{.veille-compte}", fixed = TRUE)
  expect_match(page, "## Thème B [1 lien]{.veille-compte}", fixed = TRUE)
  # filtres : tous les liens, puis chaque thème garni avec son nombre de liens
  expect_match(page, "data-theme=\"tous\" aria-pressed=\"true\"", fixed = TRUE)
  expect_match(page, "Tous les thèmes</span><span class=\"veille-filtre-compte\">3<", fixed = TRUE)
  expect_match(page, "Thème A</span><span class=\"veille-filtre-compte\">2<", fixed = TRUE)
  # format et langue : chaque option porte son nombre de liens, la plus fréquente d'abord
  expect_match(page, "<option value=\"tous\" data-nom=\"Tous les formats\" selected>Tous les formats (3)</option>", fixed = TRUE)
  expect_match(page, "<option value=\"documentation\" data-nom=\"Documentation\">Documentation (1)</option>", fixed = TRUE)
  expect_match(
    page,
    "<option value=\"fr\" data-nom=\"Français\">Français (2)</option><option value=\"en\" data-nom=\"Anglais\">Anglais (1)</option>",
    fixed = TRUE
  )
})

test_that("le dernier ajout est à la une et mène à sa fiche", {
  d <- lire_tout(dossier_fixtures)
  page <- page_veille(d)
  expect_match(page, "<div class=\"veille-une\" style=\"--c-theme: var(--c-vert);", fixed = TRUE)
  expect_match(page, "Dernier ajout · 5\u00a0novembre 2026</span><span class=\"veille-une-theme\">Thème A</span>", fixed = TRUE)
  expect_match(page, "<a class=\"veille-une-lien\" href=\"#lien-example-org-recent\">Lien récent</a>", fixed = TRUE)
  expect_match(page, "<p class=\"veille-une-meta\">Documentation · example.org · en anglais</p>", fixed = TRUE)
  # une seule carte à la une, et un seul titre de premier niveau
  expect_identical(lengths(regmatches(page, gregexpr("class=\"veille-une\"", page, fixed = TRUE))), 1L)
  expect_identical(lengths(regmatches(page, gregexpr("\n# ", page, fixed = TRUE))), 1L)
  # dans le HTML brut, le texte est échappé et l'apostrophe, typographique
  expect_identical(echapper_html("L'outil <b> & \"co\""), "L’outil &lt;b&gt; &amp; &quot;co&quot;")
  # et les espaces suivent les règles de filters/typo-fr.lua, que le HTML brut ne traverse pas
  expect_identical(
    typo_fr("En 90 jours : 20 000 PR, 5,5 % ; « oui » n° 3 !"),
    "En 90\u00a0jours\u00a0: 20\u202f000\u00a0PR, 5,5\u202f%\u202f; «\u00a0oui\u00a0» n°\u00a03\u202f!"
  )
  # sans lien, ni carte à la une ni outils
  vide <- d
  vide$veille$liens <- list()
  page_vide <- page_veille(vide)
  expect_match(page_vide, "Aucun lien pour l'instant.", fixed = TRUE)
  expect_false(grepl("veille-une", page_vide, fixed = TRUE))
  expect_false(grepl("veille-outils", page_vide, fixed = TRUE))
})

test_that("chaque fiche porte de quoi la filtrer, la classer et la reconnaître", {
  d <- lire_tout(dossier_fixtures)
  page <- page_veille(d)
  # thème, format, langue, date, mois, rang du plus récent au plus ancien, couleur du thème
  expect_match(page, paste0(
    "::: {.veille-lien #lien-example-org-recent data-theme=\"theme-a\" data-format=\"documentation\" ",
    "data-langue=\"en\" data-date=\"2026-11-05\" data-mois=\"novembre 2026\" data-rang=\"1\" ",
    "style=\"--c-theme: var(--c-vert); --c-theme-texte: var(--c-texte-vert); --c-theme-teinte: var(--c-teinte-vert)\"}"
  ), fixed = TRUE)
  expect_match(page, paste0(
    "#lien-example-org-ancien data-theme=\"theme-a\" data-format=\"article\" data-langue=\"fr\" ",
    "data-date=\"2026-11-01\" data-mois=\"novembre 2026\" data-rang=\"3\""
  ), fixed = TRUE)
  # un thème sans couleur choisie prend celle de son rang dans la palette
  expect_match(page, "#lien-docs-example-com-guide data-theme=\"theme-b\" data-format=\"tutoriel\"", fixed = TRUE)
  expect_match(page, "data-rang=\"2\" style=\"--c-theme: var(--c-violet);", fixed = TRUE)
  # l'icône du format, décorative
  expect_match(page, "```{=html}\n<span class=\"veille-icone\" aria-hidden=\"true\"><svg viewBox=\"0 0 24 24\" focusable=\"false\">", fixed = TRUE)
  # la ligne de description : le thème (montré dans la liste par date), le format,
  # le site, la langue, la date courte pour l'œil et la date entière pour la lecture
  expect_match(page, paste0(
    "[[Thème A]{.veille-carte-theme} [Documentation]{.veille-type} [example.org]{.veille-domaine} [en anglais]{.veille-langue} ",
    "[[Ajouté le 5 novembre 2026]{.visually-hidden}[5 nov. 2026]{aria-hidden=\"true\"}]{.veille-date}]{.veille-meta}"
  ), fixed = TRUE)
  # le bouton « Filtrer et classer », le classement et l'affichage par défaut
  expect_match(page, "aria-controls=\"veille-barre\" hidden>", fixed = TRUE)
  expect_match(page, "Filtrer et classer<span class=\"veille-affiner-nombre\" hidden></span>", fixed = TRUE)
  expect_match(page, "data-tri=\"theme\" aria-pressed=\"true\">Par thème</button>", fixed = TRUE)
  expect_match(page, "data-tri=\"date\" aria-pressed=\"false\">Par date</button>", fixed = TRUE)
  expect_match(page, "data-affichage=\"apercus\" aria-pressed=\"true\">Aperçus</button>", fixed = TRUE)
  expect_match(page, "<div class=\"veille-actifs\" hidden></div>", fixed = TRUE)
})

test_that("un mot-clé que plusieurs fiches partagent devient un filtre", {
  d <- lire_tout(dossier_fixtures)
  # la clé d'un mot-clé : sans casse ni guillemet, apostrophe droite
  expect_identical(cle_mot(" L’Agent \"x\" "), "l'agent x")
  d$veille$liens[[1]]$mots_cles <- list("Essai", "unique")
  expect_identical(frequences_mots(d$veille$liens)[["essai"]], 2L)
  page <- page_veille(d)
  expect_match(page, "[Essai]{.veille-mot .veille-mot-partage data-mot=\"essai\" data-nombre=\"2\"}", fixed = TRUE)
  expect_match(page, "[essai]{.veille-mot .veille-mot-partage data-mot=\"essai\" data-nombre=\"2\"}", fixed = TRUE)
  # un mot-clé propre à une fiche reste une simple étiquette
  expect_match(page, "[unique]{.veille-mot}", fixed = TRUE)
  expect_match(page, "[ordre]{.veille-mot}", fixed = TRUE)
  # une fiche compte un mot-clé une fois, même répété
  d$veille$liens[[1]]$mots_cles <- list("ordre", "Ordre")
  expect_identical(frequences_mots(d$veille$liens)[["ordre"]], 2L)
})

test_that("dates courtes, mois, rangs, icônes et couleurs", {
  expect_identical(date_courte("2026-12-18"), "18 déc. 2026")
  expect_identical(date_courte("2026-12-01"), "1er déc. 2026")
  expect_identical(date_courte("2026-07-04"), "4 juil. 2026")
  expect_identical(mois_de("2026-12-18"), "décembre 2026")
  d <- lire_tout(dossier_fixtures)
  expect_identical(
    rangs_par_date(d$veille$liens),
    c("lien-example-org-ancien" = 3L, "lien-example-org-recent" = 1L, "lien-docs-example-com-guide" = 2L)
  )
  # à date égale, l'ordre des titres départage
  ll <- list(
    list(url = "https://a.org/b", titre = "B", ajoute_le = "2026-12-01"),
    list(url = "https://a.org/a", titre = "A", ajoute_le = "2026-12-01")
  )
  expect_identical(unname(rangs_par_date(ll)), c(2L, 1L))
  # un format inconnu prend l'icône de l'article ; chaque format a la sienne
  expect_identical(icone_format("inconnu"), icone_format("article"))
  expect_false(identical(icone_format("dépôt"), icone_format("article")))
  expect_match(icone_format("dépôt", "veille-une-icone"), "<span class=\"veille-une-icone\" aria-hidden=\"true\">", fixed = TRUE)
  expect_identical(
    style_theme(list(couleur = "vert")),
    "--c-theme: var(--c-vert); --c-theme-texte: var(--c-texte-vert); --c-theme-teinte: var(--c-teinte-vert)"
  )
  # valeurs de la plus fréquente à la plus rare, puis dans l'ordre alphabétique
  expect_identical(compter_valeurs(c("b", "a", "b", "c")), c(b = 2L, a = 1L, c = 1L))
  expect_identical(nom_langue("en"), "Anglais")
  expect_identical(nom_langue("de"), "de")
})

test_that("une page anglaise est annoncée et la recherche est accessible", {
  d <- lire_tout(dossier_fixtures)
  page <- page_veille(d)
  expect_match(page, "(https://example.org/recent){hreflang=\"en\"}", fixed = TRUE)
  expect_match(page, "[en anglais]{.veille-langue}", fixed = TRUE)
  expect_match(page, "s'ouvre dans un nouvel onglet", fixed = TRUE)
  expect_match(page, "role=\"status\"", fixed = TRUE)
  expect_match(page, "<label class=\"veille-etiquette\" for=\"veille-recherche\">", fixed = TRUE)
})

test_that("le tableau de bord montre les derniers liens ajoutés", {
  d <- lire_tout(dossier_fixtures)
  # les deux plus récents, du plus récent au plus ancien
  apercu <- apercu_veille(d, n = 2)
  expect_match(apercu, "Lien récent", fixed = TRUE)
  expect_match(apercu, "Guide", fixed = TRUE)
  expect_false(grepl("Lien ancien", apercu, fixed = TRUE))
  expect_lt(regexpr("Lien récent", apercu, fixed = TRUE), regexpr("Guide", apercu, fixed = TRUE))
  # chaque carte nomme son thème et mène à la fiche du lien, qui s'ouvre sur la page Veille
  expect_match(apercu, "[Thème B]{.apercu-theme}", fixed = TRUE)
  expect_match(apercu, "](/veille/index.qmd#lien-docs-example-com-guide){.apercu-ancre}", fixed = TRUE)
  expect_match(apercu, "](/veille/index.qmd#lien-example-org-recent){.apercu-ancre}", fixed = TRUE)
  expect_match(apercu, "Ajouté le 5 novembre 2026", fixed = TRUE)
  # les comptes sont ceux de la page Veille
  expect_match(apercu, "3 liens · 2 thèmes", fixed = TRUE)
  # sans lien, pas de section
  vide <- d
  vide$veille$liens <- list()
  expect_identical(apercu_veille(vide), "")
})

test_that("une fiche porte son ancre et liste les dépôts GitHub qu'elle présente", {
  d <- lire_tout(dossier_fixtures)
  d$veille$liens[[1]]$url <- "https://github.com/proprio/outil"
  d$veille$liens[[1]]$depots <- list(
    list(nom = "proprio/outil", quoi = "un outil d'essai"),
    list(nom = "proprio/banc", quoi = "un banc d'essai.")
  )
  d$depots$collections <- list(list(id = "essais", titre = "Essais", depots = list(list(nom = "Proprio/Banc"))))
  page <- page_veille(d)
  # chaque fiche a son ancre, tirée de son adresse
  expect_match(page, "::: {.veille-lien #lien-github-com-proprio-outil data-theme=\"theme-a\" ", fixed = TRUE)
  expect_match(page, "::: {.veille-lien #lien-docs-example-com-guide ", fixed = TRUE)
  # un point final, et un seul
  expect_match(page, "- [proprio/outil](https://github.com/proprio/outil){hreflang=\"en\"} : un outil d'essai.\n", fixed = TRUE)
  expect_match(page, "- [proprio/banc](https://github.com/proprio/banc){hreflang=\"en\"} : un banc d'essai. ", fixed = TRUE)
  # un dépôt présent dans une collection renvoie à sa fiche détaillée
  expect_match(page, "[Fiche détaillée dans la collection [Essais](/depots/essais.qmd#depot-proprio-banc).]", fixed = TRUE)
  # le pied de la fiche mène au premier dépôt hors collection, sur la page des dépôts repérés
  expect_match(page, "[Voir dans Dépôts](/depots/veille.qmd#depot-proprio-outil){.veille-vers-depots}", fixed = TRUE)
  expect_identical(lengths(regmatches(page, gregexpr("veille-vers-depots", page, fixed = TRUE))), 1L)
  # la fiche qui ne présente que le dépôt de son adresse n'a pas de liste
  d$veille$liens[[1]]$depots <- NULL
  page <- page_veille(d)
  expect_false(grepl("veille-depots", page, fixed = TRUE))
  expect_match(page, "[Voir dans Dépôts](/depots/veille.qmd#depot-proprio-outil)", fixed = TRUE)
  # quand une collection présente tous ses dépôts, la fiche mène à la fiche détaillée du premier
  d$depots$collections[[1]]$depots <- list(list(nom = "proprio/outil"))
  expect_match(page_veille(d), "[Voir dans Dépôts](/depots/essais.qmd#depot-proprio-outil)", fixed = TRUE)
})

test_that("on reconnaît le dépôt d'une adresse GitHub, et ce qu'il est", {
  expect_identical(depot_de_url("https://github.com/xzx34/PaperDraw"), "xzx34/PaperDraw")
  expect_identical(depot_de_url("https://github.com/xzx34/PaperDraw/"), "xzx34/PaperDraw")
  expect_null(depot_de_url("https://github.com/xzx34/PaperDraw/blob/main/README.md"))
  expect_null(depot_de_url("https://github.com/features/copilot"))
  expect_null(depot_de_url("https://e-means.github.io"))
  l <- list(url = "https://github.com/xzx34/PaperDraw", titre = "PaperDraw : des agents dessinent")
  expect_identical(depots_du_lien(l), list(list(nom = "xzx34/PaperDraw")))
  # le titre de la fiche, sans le nom du dépôt en tête ; un texte quoi l'emporte
  expect_identical(quoi_depot(list(nom = "xzx34/PaperDraw"), l), "des agents dessinent")
  expect_identical(quoi_depot(list(nom = "xzx34/PaperDraw"), list(titre = "Dessiner avec des agents")), "Dessiner avec des agents")
  expect_identical(quoi_depot(list(nom = "xzx34/PaperDraw", quoi = "un harness"), l), "un harness")
  expect_identical(ancre_lien("https://www.Example.org/A_b/?x=1"), "lien-example-org-a-b-x-1")
})

test_that("la vraie veille est valide et sa page se construit", {
  d <- charger(file.path(racine, "data"))
  page <- page_veille(d)
  expect_match(page, "a2ui.org", fixed = TRUE)
  expect_false(grepl("intern", page, ignore.case = TRUE))
  expect_identical(domaine("https://www.example.org/a"), "example.org")
  # une ancre par fiche
  expect_identical(lengths(regmatches(page, gregexpr("::: {.veille-lien #lien-", page, fixed = TRUE))), length(d$veille$liens))
})
