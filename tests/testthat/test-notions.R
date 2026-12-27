source(if (file.exists("R/pages.R")) "R/pages.R" else "../../R/pages.R", encoding = "UTF-8")

racine <- if (file.exists("_quarto.yml")) "." else "../.."

# Un dossier notions/ d'essai : chaque fichier reçoit l'en-tête donné, ligne par ligne.
dossier_notions <- function(fichiers) {
  dossier <- file.path(tempfile("notions-"), "notions")
  dir.create(dossier, recursive = TRUE)
  for (nom in names(fichiers)) {
    writeLines(c("---", fichiers[[nom]], "---", "", "Le cours."), file.path(dossier, nom), useBytes = TRUE)
  }
  dossier
}

trois_notions <- function() {
  dossier_notions(list(
    "intervalle-de-wilson.md" = c("title: \"Intervalle de Wilson\"", "subtitle: \"Lire un taux sur peu d'essais\"", "date: 2026-11-23"),
    "ecart-au-plan.md" = c("title: \"Écart au plan\"", "date: 2026-11-22"),
    "adr.qmd" = c("title: \"ADR\"", "subtitle: \"Consigner une décision\"", "date: 2026-11-25"),
    "index.qmd" = c("title: \"Notions\"")
  ))
}

test_that("la rubrique liste les cours de notions, rangés par nom de fichier", {
  notions <- lire_notions(trois_notions())
  expect_silent(valider_notions(notions))
  # le sommaire n'est pas une notion
  expect_identical(vapply(notions, function(n) n$fichier, character(1)), c("adr.qmd", "ecart-au-plan.md", "intervalle-de-wilson.md"))
  # même donnés dans le désordre, les cours reviennent dans l'ordre de la barre latérale
  page <- page_notions(list(notions = rev(notions)))
  expect_lt(regexpr("[ADR]", page, fixed = TRUE), regexpr("[Écart au plan]", page, fixed = TRUE))
  expect_lt(regexpr("[Écart au plan]", page, fixed = TRUE), regexpr("[Intervalle de Wilson]", page, fixed = TRUE))
  # chaque carte mène à son cours et donne sa date ; le sous-titre est facultatif
  expect_match(page, "## [Intervalle de Wilson](/notions/intervalle-de-wilson.md)", fixed = TRUE)
  expect_match(page, "Lire un taux sur peu d'essais", fixed = TRUE)
  expect_match(page, "[Ajouté le 22 novembre 2026]{.carte-surtitre}", fixed = TRUE)
  # le compteur vient du dossier
  expect_match(page, sprintf("[%d notions]", length(notions)), fixed = TRUE)
})

test_that("l'ordre des notions est celui de la barre latérale", {
  # Quarto range la barre latérale par nom de fichier, sans l'extension : le tiret
  # passe avant les chiffres, les chiffres avant les lettres, et un nom court avant sa suite.
  noms <- c("graphe-oriente.md", "graphe.qmd", "a2.md", "graphe-d-etats.md", "ab.md", "a-z.md", "a.md")
  rangees <- notions_triees(lapply(noms, function(f) list(fichier = f)))
  expect_identical(
    vapply(rangees, function(n) n$fichier, character(1)),
    c("a.md", "a-z.md", "a2.md", "ab.md", "graphe.qmd", "graphe-d-etats.md", "graphe-oriente.md")
  )
})

test_that("sans cours de notion, la page le dit", {
  vide <- lire_notions(dossier_notions(list("index.qmd" = "title: \"Notions\"")))
  expect_length(vide, 0)
  page <- page_notions(list(notions = vide))
  expect_match(page, "Aucun cours de notion", fixed = TRUE)
  expect_false(grepl("grille-cartes", page, fixed = TRUE))
  # un dossier absent vaut un dossier vide
  expect_length(lire_notions(file.path(tempfile("absent-"), "notions")), 0)
})

test_that("un cours de notion s'annonce par un nom simple, un titre et une date", {
  valide <- c("title: \"Idempotence\"", "date: 2026-11-25")
  expect_silent(valider_notions(lire_notions(dossier_notions(list("idempotence.md" = valide)))))
  expect_error(valider_notions(lire_notions(dossier_notions(list("Idempotence.md" = valide)))), "nom du fichier")
  expect_error(valider_notions(lire_notions(dossier_notions(list("mes notes.md" = valide)))), "nom du fichier")
  expect_error(valider_notions(lire_notions(dossier_notions(list("idempotence.md" = "date: 2026-11-25")))), "titre manquant")
  expect_error(valider_notions(lire_notions(dossier_notions(list("idempotence.md" = "title: \"Idempotence\"")))), "date manquante")
  expect_error(valider_notions(lire_notions(dossier_notions(list("idempotence.md" = c("title: \"Idempotence\"", "date: 2026-13-40"))))), "date manquante ou invalide")
  expect_error(
    valider_notions(lire_notions(dossier_notions(list("outil.md" = c("title: \"Un outil interne\"", "date: 2026-11-25"))))),
    "Confidentialité"
  )
  # deux fichiers de même nom donneraient la même page
  expect_error(
    valider_notions(lire_notions(dossier_notions(list("idempotence.md" = valide, "idempotence.qmd" = valide)))),
    "porte déjà ce nom"
  )
})

test_that("la rubrique publiée est valide et sa page se construit", {
  d <- charger(file.path(racine, "data"))
  page <- page_notions(d)
  expect_match(page, "par notion", fixed = TRUE)
  expect_false(grepl("intern", page, ignore.case = TRUE))
  # une carte par cours du dossier, et une seule
  cours <- setdiff(list.files(file.path(racine, "notions"), "\\.(md|qmd)$"), "index.qmd")
  expect_identical(lengths(regmatches(page, gregexpr("{.carte .carte-notion}", page, fixed = TRUE))), length(cours))
  for (f in cours) expect_match(page, paste0("](/notions/", f, ")"), fixed = TRUE, info = f)
})

test_that("aucun nombre n'est écrit à la main dans le texte de la rubrique", {
  # Le texte fixe de la page n'en contient pas : le titre d'un cours, lui, est libre.
  expect_false(grepl("[0-9]", page_notions(list(notions = list()))))
  avec <- page_notions(list(notions = list(list(fichier = "top-p.md", titre = "Top-p à 0,9", resume = NULL, date = "2026-11-26"))))
  sans_carte <- sub("(?s)::: \\{\\.carte \\.carte-notion\\}.*?\n:::\n", "", avec, perl = TRUE)
  expect_false(grepl("[0-9]", sub("\\[[0-9]+ notions?\\]", "", sans_carte)))
})

# Le texte de chaque cours publié, sous le nom de son fichier.
cours_publies <- function() {
  fichiers <- list.files(file.path(racine, "notions"), "\\.(md|qmd)$", full.names = TRUE)
  setNames(lapply(fichiers, function(f) paste(readLines(f, encoding = "UTF-8"), collapse = "\n")), basename(fichiers))
}
tout_extraire <- function(texte, motif) regmatches(texte, gregexpr(motif, texte, perl = TRUE))[[1]]

test_that("dans un cours animé, les pièces d'une figure suivent ses étapes", {
  figures <- unlist(lapply(cours_publies(), tout_extraire, "(?s)<figure [^>]*data-film=\"etapes\">.*?</figure>"))
  expect_gt(length(figures), 0)
  for (figure in figures) {
    titre <- sub("(?s).*?<strong>(.*?)</strong>.*", "\\1", figure, perl = TRUE)
    phrases <- tout_extraire(figure, "(?s)<ol class=\"pas-textes\">.*?</ol>")
    n <- length(tout_extraire(phrases, "<li>"))
    # une figure qui compte donne un nombre par étape
    suites <- tout_extraire(figure, "(?<=data-valeurs=\")[^\"]*")
    expect_true(all(lengths(strsplit(suites, " ")) == n), info = titre)
    # et aucune pièce n'attend une étape qui n'existe pas
    plages <- tout_extraire(figure, "data-(?:pas|lu|su|actif)=\"[^\"]*")
    etapes <- as.integer(unlist(lapply(plages, tout_extraire, "[0-9]+")))
    expect_true(all(etapes >= 1 & etapes <= n), info = titre)
  }
})

test_that("dans un cours à onglets, chaque lien vers une partie la trouve", {
  a_onglets <- Filter(function(page) grepl(".panel-tabset", page, fixed = TRUE), cours_publies())
  expect_gt(length(a_onglets), 0)
  for (nom in names(a_onglets)) {
    page <- a_onglets[[nom]]
    parties <- tout_extraire(page, "(?m)(?<=\\{#)[a-z0-9-]+(?=\\}$)")
    liens <- tout_extraire(page, "(?:(?<=\\]\\(#)|(?<=href=\"#))[a-z0-9-]+")
    expect_gt(length(liens), 0)
    expect_identical(setdiff(liens, parties), character(0), info = nom)
  }
})

test_that("le harness publié a le nombre de lignes annoncé", {
  page <- cours_publies()[["harness-d-agent.md"]]
  script <- tout_extraire(page, "(?s)(?<=```python\n)\"\"\".*?(?=\n```)")
  expect_length(script, 1)
  n <- length(strsplit(script, "\n", fixed = TRUE)[[1]])
  expect_match(page, sprintf("## Un harness de %d lignes", n), fixed = TRUE)
  expect_match(page, sprintf("</code> (%d lignes)</summary>", n), fixed = TRUE)
  veille <- paste(readLines(file.path(racine, "data", "veille.yml"), encoding = "UTF-8"), collapse = " ")
  expect_match(gsub("\\s+", " ", veille), sprintf("harness de %d lignes", n), fixed = TRUE)
})

test_that("dans la notion MCP, chaque script publié a le nombre de lignes annoncé", {
  page <- cours_publies()[["mcp.md"]]
  blocs <- tout_extraire(page, "(?s)<summary>Afficher <code>[a-z_]+\\.py</code> \\([0-9]+ lignes\\)</summary>\\s*```python\n.*?\n```")
  expect_length(blocs, 3)
  lignes <- vapply(blocs, function(bloc) {
    annonce <- as.integer(sub("(?s).*?\\(([0-9]+) lignes\\).*", "\\1", bloc, perl = TRUE))
    script <- sub("(?s).*?```python\n(.*)\n```$", "\\1", bloc, perl = TRUE)
    expect_identical(length(strsplit(script, "\n", fixed = TRUE)[[1]]), annonce, info = substr(bloc, 1, 60))
    annonce
  }, integer(1))
  # le titre de l'onglet et les fiches de veille reprennent ces longueurs
  expect_match(page, sprintf("## Un serveur de %d lignes", lignes[[1]]), fixed = TRUE)
  veille <- gsub("\\s+", " ", paste(readLines(file.path(racine, "data", "veille.yml"), encoding = "UTF-8"), collapse = " "))
  expect_match(veille, sprintf("serveur de %d lignes", lignes[[1]]), fixed = TRUE)
  expect_match(veille, sprintf("la notion fait en %d lignes", lignes[[3]]), fixed = TRUE)
})

test_that("dans la notion MCP, le poids des sept serveurs est la somme de ses barres", {
  page <- cours_publies()[["mcp.md"]]
  figure <- tout_extraire(page, "(?s)<div class=\"skill-carte course est-serveurs\">.*?</ul>")
  expect_length(figure, 1)
  tokens <- as.integer(tout_extraire(figure, "(?<=data-total=\")[0-9]+"))
  expect_length(tokens, 8)
  expect_identical(sum(tokens[1:7]), tokens[8])
  outils <- as.integer(tout_extraire(figure, "[0-9]+(?=&nbsp;outils?,)"))
  expect_length(outils, 8)
  expect_identical(sum(outils[1:7]), outils[8])
  # le texte du cours et la veille citent le même total
  total <- format(tokens[8], big.mark = " ")
  expect_match(page, sprintf("font lire %s tokens", total), fixed = TRUE)
  veille <- gsub("\\s+", " ", paste(readLines(file.path(racine, "data", "veille.yml"), encoding = "UTF-8"), collapse = " "))
  expect_match(veille, sprintf("%d outils et %s tokens", outils[8], total), fixed = TRUE)
})
