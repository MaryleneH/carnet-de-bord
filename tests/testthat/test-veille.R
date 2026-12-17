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
  expect_match(
    page,
    "[3 liens]{.veille-chiffre} · [2 thèmes]{.veille-chiffre} · [dernier ajout le 5 novembre 2026]{.veille-chiffre}",
    fixed = TRUE
  )
  expect_match(page, "## Thème A [2 liens]{.veille-compte}", fixed = TRUE)
  expect_match(page, "## Thème B [1 lien]{.veille-compte}", fixed = TRUE)
  # filtres : tous les liens, puis chaque thème garni avec son nombre de liens
  expect_match(page, "data-theme=\"tous\" aria-pressed=\"true\"", fixed = TRUE)
  expect_match(page, "Tous les thèmes</span><span class=\"veille-filtre-compte\">3<", fixed = TRUE)
  expect_match(page, "Thème A</span><span class=\"veille-filtre-compte\">2<", fixed = TRUE)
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
  # chaque carte nomme son thème et mène à ce thème sur la page Veille
  expect_match(apercu, "[Thème B]{.apercu-theme}", fixed = TRUE)
  expect_match(apercu, "](/veille/index.qmd#theme-theme-b){.apercu-ancre}", fixed = TRUE)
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
  expect_match(page, "::: {.veille-lien #lien-github-com-proprio-outil data-theme=\"theme-a\"}", fixed = TRUE)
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
