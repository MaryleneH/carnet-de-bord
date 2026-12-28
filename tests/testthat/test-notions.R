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

# Les scripts repliés d'un cours : chacun a la longueur annoncée au-dessus de lui.
lignes_des_scripts <- function(page) {
  blocs <- tout_extraire(page, "(?s)<summary>Afficher <code>[a-z_]+\\.py</code> \\([0-9]+ lignes\\)</summary>\\s*```python\n.*?\n```")
  vapply(blocs, function(bloc) {
    annonce <- as.integer(sub("(?s).*?\\(([0-9]+) lignes\\).*", "\\1", bloc, perl = TRUE))
    script <- sub("(?s).*?```python\n(.*)\n```$", "\\1", bloc, perl = TRUE)
    expect_identical(length(strsplit(script, "\n", fixed = TRUE)[[1]]), annonce, info = substr(bloc, 1, 60))
    annonce
  }, integer(1), USE.NAMES = FALSE)
}
veille_publiee <- function() gsub("\\s+", " ", paste(readLines(file.path(racine, "data", "veille.yml"), encoding = "UTF-8"), collapse = " "))

test_that("dans la notion MCP, chaque script publié a le nombre de lignes annoncé", {
  page <- cours_publies()[["mcp.md"]]
  lignes <- lignes_des_scripts(page)
  expect_length(lignes, 3)
  # le titre de l'onglet et les fiches de veille reprennent ces longueurs
  expect_match(page, sprintf("## Un serveur de %d lignes", lignes[[1]]), fixed = TRUE)
  veille <- veille_publiee()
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
  expect_match(veille_publiee(), sprintf("%d outils et %s tokens", outils[8], total), fixed = TRUE)
})

test_that("dans la notion OR-Tools, chaque script publié a le nombre de lignes annoncé", {
  page <- cours_publies()[["or-tools.md"]]
  lignes <- lignes_des_scripts(page)
  expect_length(lignes, 3)
  # le premier programme est affiché dans le texte, juste après sa longueur
  premier <- tout_extraire(page, "(?s)(?<=```python\n)\"\"\"Le plus petit choix.*?(?=\n```)")
  expect_length(premier, 1)
  expect_match(page, sprintf("Le programme complet tient en %d lignes", length(strsplit(premier, "\n", fixed = TRUE)[[1]])), fixed = TRUE)
  # la fiche de veille annonce la longueur de l'outil donné au modèle de langue
  expect_match(veille_publiee(), sprintf("un outil de %d lignes", lignes[[2]]), fixed = TRUE)
})

test_that("dans la notion OR-Tools, la figure et le programme portent sur les mêmes questions", {
  page <- cours_publies()[["or-tools.md"]]
  morceaux <- function(texte, balise) tout_extraire(texte, sprintf("(?s)<%s[ >].*?</%s>", balise, balise))
  # la grille du premier onglet : une colonne par question, un point par situation couverte
  grille <- tout_extraire(page, "(?s)<div class=\"grille\".*?</div>")[[1]]
  listes <- morceaux(grille, "ol")
  situations <- gsub("<[^>]+>", "", morceaux(listes[[1]], "li"))
  colonnes <- morceaux(listes[[2]], "li")
  figure <- lapply(colonnes, function(colonne) sort(situations[grepl("est-point", morceaux(colonne, "i"), fixed = TRUE)]))
  names(figure) <- sub("(?s).*<b>(Q[0-9])</b>.*", "\\1", colonnes, perl = TRUE)
  expect_length(figure, 8)
  # le tableau en tête du programme
  tableau <- tout_extraire(tout_extraire(page, "(?s)TABLE = \\{.*?\\}")[[1]], "\"Q[0-9]\": \\[[^]]*\\]")
  programme <- lapply(tableau, function(ligne) sort(tout_extraire(sub("^[^[]*", "", ligne), "(?<=\")[^\",]+(?=\")")))
  names(programme) <- substr(tableau, 2, 3)
  expect_identical(programme, figure)
  # les 256 choix, un par un : le plus petit qui couvre tout compte trois questions, et il y en a deux
  choix <- as.matrix(expand.grid(rep(list(c(FALSE, TRUE)), 8)))
  colnames(choix) <- names(figure)
  complets <- choix[apply(choix, 1, function(pris) all(situations %in% unlist(figure[pris]))), ]
  meilleurs <- complets[rowSums(complets) == min(rowSums(complets)), ]
  listes <- apply(meilleurs, 1, function(pris) paste(names(figure)[pris], collapse = " "))
  expect_setequal(listes, c("Q2 Q3 Q4", "Q5 Q6 Q7"))
  expect_match(page, "OPTIMAL ['Q2', 'Q3', 'Q4']", fixed = TRUE)
  expect_match(page, "deux choix de trois questions couvrent tout", fixed = TRUE)
})

test_that("dans la notion OR-Tools, les chiffres de l'essai se recoupent", {
  page <- gsub("\u00a0", " ", cours_publies()[["or-tools.md"]])
  tableau <- function(debut) {
    texte <- tout_extraire(page, sprintf("(?s)\\| %s.*?(?=\n\n)", debut))
    expect_length(texte, 1)
    cases <- strsplit(strsplit(texte, "\n", fixed = TRUE)[[1]][-2], "|", fixed = TRUE)
    vapply(cases, function(ligne) as.integer(gsub("[^0-9]", "", ligne[-(1:2)])), integer(length(cases[[1]]) - 2))
  }
  # une colonne par façon de répondre : un choix, « impossible », et le total des deux
  essai <- tableau("Réponses justes")
  sur <- essai[, 1]
  justes <- essai[, -1]
  expect_identical(essai[1, ] + essai[2, ], essai[3, ])
  # la figure montre les mêmes : un rond par demande, en pointillé quand elle est impossible
  figure <- tout_extraire(page, "(?s)<ol class=\"issues-rangs\">.*?</figure>")
  ronds <- lapply(tout_extraire(figure, "(?s)<ol class=\"issues-ronds\".*?</ol>"), tout_extraire, "(?s)<li.*?</li>")
  avec <- function(classe) lapply(ronds, grepl, pattern = classe, fixed = TRUE)
  coches <- vapply(avec("est-juste"), sum, integer(1))
  expect_identical(lengths(ronds), rep(c(sur[[3]], 6L), ncol(justes)))
  expect_identical(coches, as.integer(tout_extraire(figure, "[0-9]+(?= sur (?:30|6)</)")))
  impossibles <- mapply(function(juste, vide) sum(juste & vide), avec("est-juste"), avec("est-vide"))
  petites <- c(TRUE, FALSE)
  expect_identical(rbind(coches - impossibles, impossibles, coches, deparse.level = 0)[, petites], justes)
  # les intervalles de Wilson cités dans le texte sont ceux de ces taux
  bornes <- vapply(justes[3, ], function(n) round(100 * wilson(n, sur[[3]])[c("borne_basse", "borne_haute")]), numeric(2))
  phrase <- "va de %d à %d %% du premier coup, de %d à %d %% en raisonnant, de %d à %d %% avec le solveur"
  expect_match(page, do.call(sprintf, c(phrase, as.list(as.integer(bornes[, 1:3])))), fixed = TRUE)
  # demande par demande : deux ronds à la même place portent sur la même demande
  juste <- avec("est-juste")[petites]
  seuls <- c(sum(juste[[3]] & !juste[[2]]), sum(juste[[2]] & !juste[[3]]))
  lettres <- c("une", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix")
  expect_match(page, do.call(sprintf, c("%s ne sont réussies qu'avec le solveur, et %s qu'en raisonnant", as.list(lettres[seuls]))), fixed = TRUE)
  expect_match(page, sprintf("McNemar, *p* = %s)", format(round(binom.test(seuls)$p.value, 2), nsmall = 2, decimal.mark = ",")), fixed = TRUE)
  # la seconde mesure : trente demandes de chaque côté, aucune ne manque
  expect_identical(rowSums(tableau("Trente demandes nouvelles")[, -1]), c(30, 30))
})
