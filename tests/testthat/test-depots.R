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
