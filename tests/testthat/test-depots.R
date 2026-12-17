source(if (file.exists("R/pages.R")) "R/pages.R" else "../../R/pages.R", encoding = "UTF-8")

racine <- if (file.exists("_quarto.yml")) "." else "../.."

# Une collection d'essai, valide : deux dépôts, une source.
collection_essai <- function(id = "essai", titre = "Essai", n = 2) {
  list(
    id = id, titre = titre, sous_titre = "Une collection pour les tests",
    couleur = "vert", icone = "api",
    source = list(
      titre = "10 GitHub Repositories to Master Testing", url = "https://exemple.org/article",
      auteur = "Une autrice", site = "Exemple", date = "2026-05-11"
    ),
    resume = "Ce que la collection apprend.",
    depots = lapply(seq_len(n), function(i) list(
      nom = sprintf("proprio/depot-%d", i), url = sprintf("https://github.com/proprio/depot-%d", i),
      titre = sprintf("Le dépôt %d", i), utile = "Il me sert à apprendre.", retenir = "Une idée à garder.",
      mots_cles = list("test", "essai")
    ))
  )
}

# Un mini projet : data/depots.yml et une page par collection, au titre et au rang donnés.
projet_depots <- function(collections, pages = NULL) {
  projet <- tempfile("depots-")
  dir.create(file.path(projet, "data"), recursive = TRUE)
  dir.create(file.path(projet, "depots"))
  yaml::write_yaml(list(collections = collections), file.path(projet, "data", "depots.yml"))
  if (is.null(pages)) {
    pages <- lapply(seq_along(collections), function(i) list(id = collections[[i]]$id, titre = collections[[i]]$titre, ordre = i))
  }
  for (p in pages) {
    writeLines(c("---", sprintf("title: \"%s\"", p$titre), sprintf("order: %d", p$ordre), "---"),
               file.path(projet, "depots", paste0(p$id, ".qmd")), useBytes = TRUE)
  }
  writeLines(c("---", "title: \"Dépôts\"", "---"), file.path(projet, "depots", "index.qmd"))
  lire_depots(file.path(projet, "data", "depots.yml"), file.path(projet, "depots"))
}

# Une veille d'essai : deux fiches qui mènent chacune à un dépôt, une qui en
# présente deux (dont un déjà dans la collection d'essai), un article sans dépôt.
veille_essai <- function() {
  fiche <- function(url, titre, theme, date, depots = NULL) {
    list(url = url, titre = titre, theme = theme, type = "dépôt", langue = "en", ajoute_le = date,
         resume = "Un résumé.", depots = depots)
  }
  list(
    themes = list(
      list(id = "outils", titre = "Outils", couleur = "orange"),
      list(id = "articles", titre = "Articles"),
      list(id = "bancs", titre = "Bancs d'essai", couleur = "bleu")
    ),
    liens = list(
      fiche("https://github.com/proprio/ancien", "ancien : un outil plus ancien", "outils", "2026-11-01"),
      fiche("https://github.com/proprio/recent", "Recent : un outil récent", "outils", "2026-12-01"),
      fiche("https://example.org/bancs", "Deux bancs : comparer des modèles", "bancs", "2026-11-15", list(
        list(nom = "proprio/banc", quoi = "un banc d'essai"),
        list(nom = "proprio/depot-1", quoi = "un dépôt déjà dans une collection")
      )),
      fiche("https://example.org/article", "Un article", "articles", "2026-11-20")
    )
  )
}

test_that("la page des dépôts repérés range par thème ceux qu'aucune collection ne présente", {
  d <- list(veille = veille_essai(), depots = projet_depots(list(collection_essai("essai", "Essai", 2))))
  page <- page_reperes(d)
  expect_match(page, "[3 dépôts · 2 thèmes]{.niveaux-total}", fixed = TRUE)
  # thèmes dans l'ordre de la veille, fiches de la plus récente à la plus ancienne
  expect_lt(regexpr("## Outils", page, fixed = TRUE), regexpr("## Bancs d'essai", page, fixed = TRUE))
  expect_lt(regexpr("{.repere #depot-proprio-recent}", page, fixed = TRUE), regexpr("{.repere #depot-proprio-ancien}", page, fixed = TRUE))
  expect_false(grepl("## Articles", page, fixed = TRUE))
  # un dépôt qu'une collection présente déjà n'est pas repris
  expect_false(grepl("depot-proprio-depot-1", page, fixed = TRUE))
  # sans texte quoi, le titre de la fiche, sans le nom du dépôt en tête
  expect_match(page, "Un outil plus ancien.", fixed = TRUE)
  expect_match(page, "Un banc d'essai.", fixed = TRUE)
  # chaque dépôt mène à sa fiche de veille, nommée quand elle en présente d'autres
  expect_match(page, "[Lire ma fiche de veille](/veille/index.qmd#lien-github-com-proprio-recent){.repere-fiche}", fixed = TRUE)
  expect_match(page, "[Lire ma fiche « Deux bancs »](/veille/index.qmd#lien-example-org-bancs){.repere-fiche}", fixed = TRUE)
  expect_match(page, "[Repéré le 1er décembre 2026]{.repere-date}", fixed = TRUE)
  expect_match(page, "](https://github.com/proprio/banc){.depot-bouton hreflang=\"en\"}", fixed = TRUE)
  # chaque thème garde sa couleur ; le sommaire mène à chacun
  expect_match(page, "::: {.reperes-theme #reperes-bancs style=\"--c-theme: var(--c-bleu);", fixed = TRUE)
  expect_match(page, "](#reperes-outils){style=\"--c-theme: var(--c-orange)\"}", fixed = TRUE)
  # sans dépôt repéré, la page le dit
  sans <- d
  sans$veille$liens <- sans$veille$liens[4]
  expect_match(page_reperes(sans), "Aucun dépôt repéré", fixed = TRUE)
})

test_that("le sommaire de la rubrique ajoute la carte des dépôts repérés après les collections", {
  d <- list(veille = veille_essai(), depots = projet_depots(list(collection_essai("essai", "Essai", 2))))
  page <- page_depots(d)
  expect_match(page, "[1 collection]{.depots-chiffre} · [2 dépôts]{.depots-chiffre} · [3 repérés en veille]{.depots-chiffre}", fixed = TRUE)
  expect_identical(lengths(regmatches(page, gregexpr(".depots-carte-veille", page, fixed = TRUE))), 1L)
  expect_lt(regexpr("](/depots/essai.qmd)", page, fixed = TRUE), regexpr("](/depots/veille.qmd)", page, fixed = TRUE))
  expect_match(page, "<span class=\"depots-compte-nombre\">3</span>", fixed = TRUE)
  # ses puces nomment les thèmes de veille, dans leur couleur
  expect_match(page, "[Outils]{.depots-puce .depots-puce-theme style=\"--c-theme: var(--c-orange)\"}", fixed = TRUE)
  expect_match(page, "data/veille.yml", fixed = TRUE)
  # sans dépôt repéré, ni carte ni compteur
  d$veille$liens <- d$veille$liens[4]
  page <- page_depots(d)
  expect_false(grepl("depots-carte-veille", page, fixed = TRUE))
  expect_false(grepl("en veille]", page, fixed = TRUE))
})

test_that("la fiche d'un dépôt que la veille présente aussi renvoie à la fiche de veille", {
  d <- list(veille = veille_essai(), depots = projet_depots(list(collection_essai("essai", "Essai", 2))))
  page <- page_collection(d, "essai")
  expect_match(page, "[Cité dans ma veille]{.depot-veille-titre} [Deux bancs : comparer des modèles](/veille/index.qmd#lien-example-org-bancs)", fixed = TRUE)
  # seul proprio/depot-1 est dans la veille : un seul renvoi, dans sa fiche
  expect_identical(lengths(regmatches(page, gregexpr("{.depot-veille}", page, fixed = TRUE))), 1L)
  expect_lt(regexpr("{.depot #depot-proprio-depot-1}", page, fixed = TRUE), regexpr("{.depot-veille}", page, fixed = TRUE))
  expect_lt(regexpr("{.depot-veille}", page, fixed = TRUE), regexpr("{.depot #depot-proprio-depot-2}", page, fixed = TRUE))
})

test_that("la page des dépôts repérés vient après les collections, sous son titre", {
  cols <- list(collection_essai("un", "Un"), collection_essai("deux", "Deux"))
  pages <- list(list(id = "un", titre = "Un", ordre = 1), list(id = "deux", titre = "Deux", ordre = 2))
  avec <- function(titre, ordre) c(pages, list(list(id = "veille", titre = titre, ordre = ordre)))
  expect_silent(valider_depots(projet_depots(cols, avec("Repérés en veille", 3))))
  expect_error(valider_depots(projet_depots(cols, avec("Repérés", 3))), "le titre doit être")
  expect_error(valider_depots(projet_depots(cols, avec("Repérés en veille", 2))), "order doit dépasser 2")
  # son identifiant ne peut pas servir à une collection
  expect_error(valider_depots(projet_depots(list(collection_essai("veille", "Veille")))), "identifiant réservé")
})

test_that("le sommaire montre une carte par collection, dans l'ordre du fichier", {
  dep <- projet_depots(list(collection_essai("fastapi", "FastAPI", 3), collection_essai("llm", "Grands modèles de langue", 2)))
  expect_silent(valider_depots(dep))
  page <- page_depots(list(depots = dep))
  expect_lt(regexpr("](/depots/fastapi.qmd)", page, fixed = TRUE), regexpr("](/depots/llm.qmd)", page, fixed = TRUE))
  # le compteur vient des données
  expect_match(page, "[2 collections]{.depots-chiffre} · [5 dépôts]{.depots-chiffre}", fixed = TRUE)
  expect_match(page, "<span class=\"depots-compte-nombre\">3</span>", fixed = TRUE)
  # trois noms en aperçu, puis le nombre des autres ; jamais « +0 »
  expect_false(grepl("+0]", page, fixed = TRUE))
  cinq <- page_depots(list(depots = projet_depots(list(collection_essai("cinq", "Cinq", 5)))))
  expect_match(cinq, "[depot-3]{.depots-puce} [+2]{.depots-puce .depots-puce-reste}", fixed = TRUE)
  expect_match(page, "--c-theme: var(--c-vert)", fixed = TRUE)
})

test_that("une page de collection donne, pour chaque dépôt, son lien et les trois textes", {
  dep <- projet_depots(list(collection_essai("fastapi", "FastAPI", 4)))
  page <- page_collection(list(depots = dep), "fastapi")
  expect_identical(lengths(regmatches(page, gregexpr("::: {.depot #", page, fixed = TRUE))), 4L)
  expect_match(page, "](https://github.com/proprio/depot-2){.depot-bouton", fixed = TRUE)
  expect_match(page, "[En quoi il m'est utile]{.depot-volet-titre}", fixed = TRUE)
  expect_match(page, "[Ce que j'en retiens]{.depot-volet-titre}", fixed = TRUE)
  expect_match(page, "[04]{.depot-rang}", fixed = TRUE)
  # la source est citée, avec sa date
  expect_match(page, "de Une autrice (Exemple, 11 mai 2026)", fixed = TRUE)
  expect_error(page_collection(list(depots = dep), "absente"), "introuvable")
})

test_that("sans collection, le sommaire le dit", {
  vide <- lire_depots(file.path(tempfile(), "depots.yml"), file.path(tempfile(), "depots"))
  expect_length(vide$collections, 0)
  expect_silent(valider_depots(vide))
  expect_match(page_depots(list(depots = vide)), "Aucune collection", fixed = TRUE)
})

test_that("une collection et ses dépôts respectent les règles", {
  refuse <- function(f, motif) {
    col <- f(collection_essai())
    expect_error(valider_depots(projet_depots(list(col), list(list(id = "essai", titre = col$titre, ordre = 1)))), motif)
  }
  refuse(function(x) { x$couleur <- "rose"; x }, "couleur hors palette")
  refuse(function(x) { x$icone <- "fusee"; x }, "icône hors liste")
  refuse(function(x) { x$source$url <- "http://exemple.org"; x }, "adresse de la source")
  refuse(function(x) { x$source$date <- "2026-13-40"; x }, "date de la source")
  refuse(function(x) { x$depots[[1]]$url <- "https://github.com/autre/depot"; x }, "adresse attendue")
  refuse(function(x) { x$depots[[1]]$nom <- "sans-proprietaire"; x }, "nom invalide")
  refuse(function(x) { x$depots[[2]] <- x$depots[[1]]; x }, "en double")
  refuse(function(x) { x$depots[[1]]$utile <- ""; x }, "utile manquant")
  refuse(function(x) { x$depots[[1]]$retenir <- NULL; x }, "retenir manquant")
  refuse(function(x) { x$depots <- list(); x }, "aucun dépôt")
  refuse(function(x) { x$depots[[1]]$utile <- "Un outil interne"; x }, "Confidentialité")
})

test_that("chaque collection a sa page, au même titre et à son rang", {
  cols <- list(collection_essai("un", "Un"), collection_essai("deux", "Deux"))
  expect_error(valider_depots(projet_depots(cols, list(list(id = "un", titre = "Un", ordre = 1)))), "page introuvable")
  expect_error(valider_depots(projet_depots(cols, list(list(id = "un", titre = "Un", ordre = 1), list(id = "deux", titre = "Autre", ordre = 2)))), "le titre doit être")
  expect_error(valider_depots(projet_depots(cols, list(list(id = "un", titre = "Un", ordre = 2), list(id = "deux", titre = "Deux", ordre = 1)))), "order doit valoir")
  expect_error(
    valider_depots(projet_depots(cols, list(list(id = "un", titre = "Un", ordre = 1), list(id = "deux", titre = "Deux", ordre = 2), list(id = "trois", titre = "Trois", ordre = 3)))),
    "aucune collection"
  )
})

test_that("la rubrique publiée est valide, et chaque collection compte ses dépôts", {
  d <- charger(file.path(racine, "data"))
  page <- page_depots(d)
  # une carte par collection du fichier, et une seule
  expect_identical(lengths(regmatches(page, gregexpr("::: {.depots-carte style=", page, fixed = TRUE))), length(d$depots$collections))
  for (col in d$depots$collections) {
    expect_match(page, paste0("](/depots/", col$id, ".qmd)"), fixed = TRUE, info = col$id)
    p <- page_collection(d, col$id)
    expect_identical(lengths(regmatches(p, gregexpr("::: {.depot #", p, fixed = TRUE))), length(col$depots), info = col$id)
  }
  expect_false(grepl("intern", page, ignore.case = TRUE))
})

test_that("chaque dépôt de la veille se retrouve dans la rubrique, et sa fiche de veille avec lui", {
  d <- charger(file.path(racine, "data"))
  veille <- page_veille(d)
  reperes <- page_reperes(d)
  avec_depots <- 0L
  for (l in d$veille$liens) {
    dd <- depots_du_lien(l)
    if (length(dd) > 0) avec_depots <- avec_depots + 1L
    for (dp in dd) {
      col <- collection_du_depot(d$depots$collections, dp$nom)
      if (is.null(col)) {
        # hors collection : une fiche sur la page des dépôts repérés, qui mène à la fiche de veille
        expect_match(reperes, paste0("::: {.repere #", ancre_depot(dp$nom), "}"), fixed = TRUE, info = dp$nom)
        expect_match(reperes, paste0("](/veille/index.qmd#", ancre_lien(l$url), ")"), fixed = TRUE, info = dp$nom)
      } else {
        # dans une collection : la fiche de veille mène à sa fiche détaillée, et celle-ci revient à la veille
        expect_match(veille, paste0("](", lien_collection(col), "#", ancre_depot(dp$nom), ")"), fixed = TRUE, info = dp$nom)
        expect_match(page_collection(d, col$id), paste0("](/veille/index.qmd#", ancre_lien(l$url), ")"), fixed = TRUE, info = dp$nom)
      }
    }
  }
  # chaque fiche qui présente un dépôt mène à la rubrique Dépôts
  expect_identical(lengths(regmatches(veille, gregexpr("{.veille-vers-depots}", veille, fixed = TRUE))), avec_depots)
  expect_false(grepl("intern", reperes, ignore.case = TRUE))
})
