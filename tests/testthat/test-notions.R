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

test_that("dans un cours à onglets, un lien complété par Quarto est encore reconnu", {
  # en ligne, « #lots » devient « https://…/page.html#lots » : chercher les liens
  # qui commencent par « # » ne trouve plus rien, et la partie visée arrive hors de l'écran
  script <- paste(readLines(file.path(racine, "notions/pas-a-pas.js"), encoding = "UTF-8"), collapse = "\n")
  expect_no_match(script, 'a[href^="#"]', fixed = TRUE)
  expect_match(script, "page(lien.href) !== page(window.location.href)", fixed = TRUE)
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


test_that("dans la notion « Appel d'outils », chaque script publié a le nombre de lignes annoncé", {
  expect_length(lignes_des_scripts(cours_publies()[["appel-d-outils.md"]]), 3)
})

# Une plage d'étapes, « 1-3 6 », donne les étapes 1, 2, 3 et 6.
etapes_de <- function(plage) {
  bornes <- lapply(strsplit(strsplit(plage, " ", fixed = TRUE)[[1]], "-", fixed = TRUE), as.integer)
  unlist(lapply(bornes, function(b) seq(b[[1]], b[[length(b)]])))
}

test_that("dans la notion « Appel d'outils », la figure et le tableau comptent les mêmes réponses", {
  page <- gsub("[\u00a0\u202f]", " ", cours_publies()[["appel-d-outils.md"]])
  figure <- tout_extraire(page, "(?s)<div class=\"combien\">.*?</figure>")
  expect_length(figure, 1)
  camps <- tout_extraire(figure, "(?s)<div class=\"combien-camp\">.*?</ol>")
  expect_length(camps, 2)
  tableau <- strsplit(tout_extraire(page, "(?s)\\| 4 au hasard.*?(?=\n\n)"), "\n", fixed = TRUE)[[1]]
  expect_length(tableau, 6)
  for (j in seq_along(camps)) {
    ronds <- tout_extraire(camps[[j]], "<li[^>]*></li>")
    expect_length(ronds, 128)
    # un rond plein par bon outil, à chaque étape
    justes <- integer(6)
    for (plage in tout_extraire(camps[[j]], "(?<=data-su=\")[^\"]+")) justes[etapes_de(plage)] <- justes[etapes_de(plage)] + 1L
    suites <- lapply(strsplit(tout_extraire(camps[[j]], "(?<=data-valeurs=\")[^\"]*"), " ", fixed = TRUE), as.integer)
    expect_identical(suites[[2]], justes)
    expect_identical(suites[[1]], as.integer(round(100 * justes / 128)))
    # le tableau donne ces taux, avec leur intervalle de Wilson
    attendus <- vapply(justes, function(n) {
      w <- round(100 * wilson(n, 128)[c("borne_basse", "borne_haute")])
      sprintf("%d %% [%d ; %d]", as.integer(round(100 * n / 128)), as.integer(w[[1]]), as.integer(w[[2]]))
    }, character(1))
    cases <- vapply(strsplit(tableau, "|", fixed = TRUE), function(ligne) trimws(ligne[[3 + j]]), character(1))
    expect_identical(cases, attendus)
  }
})

test_that("dans la notion « Appel d'outils », aucun choix ne dépasse ce que la recherche a trouvé", {
  page <- gsub("[\u00a0\u202f]", " ", cours_publies()[["appel-d-outils.md"]])
  figure <- tout_extraire(page, "(?s)<ol class=\"entonnoir-voies\">.*?</ol>")
  expect_length(figure, 1)
  voies <- tout_extraire(figure, "(?s)<li class=\"entonnoir-voie\".*?</ul></div></li>")
  expect_length(voies, 3)
  for (voie in voies) {
    plafond <- as.numeric(tout_extraire(voie, "(?<=--dans:)[0-9.]+"))
    choisis <- as.integer(tout_extraire(voie, "(?<=<b>)[0-9]+(?=</b></p>)"))
    largeurs <- as.numeric(tout_extraire(voie, "(?<=--k:)[0-9.]+"))
    expect_equal(largeurs, 100 * choisis / 128, tolerance = 1e-3)
    expect_true(all(largeurs <= plafond))
  }
})

test_that("dans la notion « Appel d'outils », les notes de la figure suivent la formule du cours", {
  page <- gsub("[\u00a0\u202f]", " ", cours_publies()[["appel-d-outils.md"]])
  figure <- tout_extraire(page, "(?s)<ol class=\"note-copies\">.*?</ol>")
  expect_length(figure, 1)
  copies <- tout_extraire(figure, "(?s)<li class=\"note-copie\".*?</p></li>")
  expect_length(copies, 4)
  nombres <- t(vapply(copies, function(copie) {
    as.numeric(gsub("\u2212", "-", gsub(",", ".", tout_extraire(copie, "(?<=>)[^<>]+(?=</b>)"), fixed = TRUE), fixed = TRUE))
  }, numeric(6), USE.NAMES = FALSE))
  # format, noms, paramètres, valeurs, note, avantage ; huit points au plus pour deux appels et cinq valeurs
  notes <- nombres[, 1] + 6 * rowSums(nombres[, 2:4]) / 8 - 3
  expect_equal(nombres[, 5], notes, tolerance = 0.01)
  ecart <- sqrt(mean((notes - mean(notes))^2))
  expect_equal(nombres[, 6], (notes - mean(notes)) / ecart, tolerance = 0.02)
})

test_that("dans la notion « Appel d'outils », les intervalles des bancs d'essai relus sont ceux de Wilson", {
  page <- gsub("[\u00a0\u202f]", " ", gsub("**", "", cours_publies()[["appel-d-outils.md"]], fixed = TRUE))
  lignes <- tout_extraire(page, "(?m)^\\| [^|]+ \\| [0-9]+ sur [0-9]+ \\| [0-9,]+ % \\| [0-9,]+ à [0-9,]+ % \\|$")
  expect_length(lignes, 5)
  lus <- t(vapply(lignes, function(ligne) as.numeric(gsub(",", ".", tout_extraire(sub("^\\| [^|]+", "", ligne), "[0-9]+(?:,[0-9]+)?"), fixed = TRUE)), numeric(5), USE.NAMES = FALSE))
  expect_identical(colSums(lus[1:4, 1:2]), lus[5, 1:2])
  for (i in seq_len(nrow(lus))) {
    w <- wilson(lus[i, 1], lus[i, 2])
    expect_equal(lus[i, 3:5], round(100 * c(lus[i, 1] / lus[i, 2], w[["borne_basse"]], w[["borne_haute"]]), 1))
  }
})

test_that("dans la notion « Appel d'outils », la figure des trois jeux d'outils compte juste", {
  page <- gsub("[\u00a0\u202f]", " ", cours_publies()[["appel-d-outils.md"]])
  figure <- tout_extraire(page, "(?s)<div class=\"essais\">.*?</figure>")
  expect_length(figure, 1)
  suites <- lapply(strsplit(tout_extraire(figure, "(?<=data-valeurs=\")[^\"]*"), " ", fixed = TRUE), as.integer)
  lignes <- tout_extraire(figure, "(?s)<ol class=\"combien-ronds\".*?</ol>")
  expect_length(lignes, 6)
  reussis <- vapply(lignes, function(ligne) {
    expect_length(tout_extraire(ligne, "<li[^>]*></li>"), 8)
    # un rond plein par essai réussi, à chaque étape
    n <- integer(6)
    for (plage in tout_extraire(ligne, "(?<=data-su=\")[^\"]+")) n[etapes_de(plage)] <- n[etapes_de(plage)] + 1L
    n
  }, integer(6), USE.NAMES = FALSE)
  for (i in 1:6) expect_identical(suites[[1 + i]], reussis[, i])
  expect_equal(suites[[1]], rowSums(reussis))
  # le texte donne le même total au départ, et la part des demandes toujours réussies
  expect_match(page, sprintf("%d réussites sur 48, soit %.0f %%", suites[[1]][[2]], 100 * suites[[1]][[2]] / 48), fixed = TRUE)
  expect_match(page, sprintf("[pass^8^](#huit-fois) vaut %.0f %%", 100 * mean(reussis[2, ] == 8)), fixed = TRUE)
})

test_that("dans la notion « Appel d'outils », les causes d'échec et les demandes neuves s'additionnent", {
  page <- gsub("[\u00a0\u202f]", " ", gsub("**", "", cours_publies()[["appel-d-outils.md"]], fixed = TRUE))
  # une cause par essai raté
  rates <- as.integer(tout_extraire(page, "(?<=Nous avons relu les )[0-9]+(?= essais ratés)"))
  causes <- tout_extraire(page, "(?m)^\\| Il [^|]+ \\| [0-9]+ essais? \\|")
  expect_length(causes, 5)
  expect_equal(sum(as.integer(tout_extraire(paste(causes, collapse = "\n"), "[0-9]+(?= essais?)"))), rates)
  expect_equal(48 - as.integer(tout_extraire(page, "[0-9]+(?= réussites sur 48, soit)")), rates)
  # la dernière ligne du tableau est la somme des quatre autres
  neuves <- tout_extraire(page, "(?m)^\\| [^|]+ \\| [0-9]+ sur [0-9]+ \\| [0-9]+ sur [0-9]+ \\|$")
  expect_length(neuves, 5)
  lus <- t(vapply(neuves, function(ligne) as.integer(tout_extraire(ligne, "[0-9]+(?= sur)|(?<=sur )[0-9]+")), integer(4), USE.NAMES = FALSE))
  expect_equal(colSums(lus[1:4, ]), lus[5, ])
  # deux modèles, deux jeux d'outils : trois demandes, puis leur somme
  jugees <- tout_extraire(page, "(?m)^\\| [24] milliards, [^|]+ \\| [0-9]+ \\| [0-9]+ \\| [0-9]+ \\| [0-9]+ \\|$")
  expect_length(jugees, 4)
  lus <- t(vapply(jugees, function(ligne) as.integer(tout_extraire(sub("^\\| [^|]+", "", ligne), "[0-9]+")), integer(4), USE.NAMES = FALSE))
  expect_true(all(lus[, 1:3] <= 8))
  expect_equal(rowSums(lus[, 1:3]), lus[, 4])
})

# Le cours « Inférence », espaces insécables ramenées à des espaces simples.
cours_inference <- function() gsub("[\u00a0\u202f]", " ", gsub("&nbsp;|&#8239;", " ", cours_publies()[["inference.md"]]))

test_that("dans la notion « Inférence », chaque programme affiché est celui que l'on télécharge", {
  page <- cours_publies()[["inference.md"]]
  annonces <- c(moteur = "Le nôtre fait %d lignes", mesurer = "Notre programme de mesure fait %d lignes",
                combien = "Le programme `combien.py`, %d lignes", lots = "Le programme `lots.py`, %d lignes")
  for (nom in names(annonces)) {
    programme <- readLines(file.path(racine, "notions", "inference", paste0(nom, ".py")), encoding = "UTF-8")
    expect_true(grepl(paste0("```python\n", paste(programme, collapse = "\n"), "\n```"), page, fixed = TRUE), info = nom)
    expect_match(page, sprintf(annonces[[nom]], length(programme)), fixed = TRUE)
    expect_match(page, sprintf("](inference/%s.py)", nom), fixed = TRUE)
  }
})

test_that("dans la notion « Inférence », la place du cache suit la formule du cours", {
  lignes <- tout_extraire(cours_inference(), "(?m)^\\| [^|]+ \\| [0-9]+ Kio \\| [0-9,]+ Go \\|")
  expect_length(lignes, 4)
  lus <- t(vapply(lignes, function(ligne) as.numeric(gsub(",", ".", tout_extraire(ligne, "[0-9,]+(?= Kio| Go)"), fixed = TRUE)), numeric(2), USE.NAMES = FALSE))
  # 2 × couches × têtes gardées × taille d'une tête × 2 octets ; pour la MLA, un résumé de 576 nombres par couche
  octets <- c(2 * 80 * 8 * 128 * 2, 2 * 36 * 8 * 128 * 2, 2 * 8 * 4 * 256 * 2, 61 * 576 * 2)
  expect_equal(lus[, 1], round(octets / 1024))
  expect_equal(lus[, 2], round(octets * 128000 / 1e9, 1))
})

# Les suites de nombres d'une figure, dans l'ordre où elles sont écrites.
suites_de <- function(figure) lapply(strsplit(tout_extraire(figure, "(?<=data-valeurs=\")[^\"]*"), " ", fixed = TRUE), as.numeric)

test_that("dans la notion « Inférence », la figure des 80 Go compte juste", {
  figure <- tout_extraire(cours_inference(), "(?s)<div class=\"infe loger\">.*?</figure>")
  expect_length(figure, 1)
  suites <- suites_de(figure)
  bits <- c(16, 8, 8)
  poids <- 8190735360 * bits / 8 / 1e9
  cache <- 2 * 36 * 8 * 128 * c(2, 2, 1) * 2000 / 1e9
  expect_equal(suites[[1]][5:7], round(poids, 1))
  expect_equal(suites[[3]][5:7], floor((80 * 0.9 - poids) / cache))
  # et le corrigé qui s'en sert donne le même nombre de conversations
  expect_match(cours_inference(), sprintf("%d conversations à la fois", suites[[3]][5]), fixed = TRUE)
})

test_that("dans la notion « Inférence », le planning des lots écrit tous les tokens, et eux seuls", {
  figure <- tout_extraire(cours_inference(), "(?s)<div class=\"infe lots\".*?</figure>")
  expect_length(figure, 1)
  camps <- tout_extraire(figure, "(?s)<ol class=\"lots-places\".*?</ol>")
  expect_length(camps, 2)
  suites <- suites_de(figure)
  passages <- c(16, 10)
  for (j in 1:2) {
    lettres <- table(tout_extraire(camps[[j]], "(?<=>)[A-H](?=</i>)"))
    expect_equal(as.vector(lettres[LETTERS[1:8]]), c(3, 9, 2, 5, 4, 7, 2, 3))
    expect_length(tout_extraire(camps[[j]], "<i "), 4 * passages[[j]])
    expect_equal(tail(suites[[j]], 1), round(100 * 35 / (4 * passages[[j]])))
  }
})

test_that("dans la notion « Inférence », la figure du cache compte les cases qu'elle dessine", {
  figure <- tout_extraire(cours_inference(), "(?s)<div class=\"infe cache\">.*?</figure>")
  expect_length(figure, 1)
  camps <- tout_extraire(figure, "(?s)<ol class=\"cache-cases\".*?</ol>")
  suites <- suites_de(figure)
  # huit tokens de question, six passages : tout relire, ou lire la question puis un token à la fois
  attendus <- c(sum(8 + 0:5), 8 + 5)
  for (j in 1:2) {
    expect_length(tout_extraire(camps[[j]], "est-calcule"), attendus[[j]])
    expect_equal(tail(suites[[j]], 1), attendus[[j]])
  }
})

test_that("dans la notion « Inférence », chacun reçoit sa part du débit mesuré", {
  lignes <- tout_extraire(cours_inference(), "(?m)^\\| [0-9]+ \\| [0-9,]+ \\| [0-9,]+ \\|$")
  expect_length(lignes, 6)
  lus <- t(vapply(lignes, function(ligne) as.numeric(gsub(",", ".", tout_extraire(ligne, "[0-9,]+"), fixed = TRUE)), numeric(3), USE.NAMES = FALSE))
  expect_equal(lus[, 1], 2^(0:5))
  expect_true(all(abs(lus[, 2] / lus[, 1] - lus[, 3]) < 0.08))
  expect_true(all(diff(lus[, 2]) > 0) && all(diff(lus[, 3]) <= 0))
})

test_that("dans la notion « Inférence », le prix d'un token suit la part des heures qui servent", {
  figure <- tout_extraire(cours_inference(), "(?s)<div class=\"infe journee\">.*?</figure>")
  expect_length(figure, 1)
  demande <- 4 * as.numeric(tout_extraire(figure, "(?<=<li style=\"--d: )[0-9.]+"))
  expect_length(demande, 24)
  suites <- suites_de(figure)
  heures <- c(4 * 24, sum(pmax(1, ceiling(demande - 1e-6))), sum(ceiling(demande - 1e-6)))
  expect_equal(suites[[1]][2:4], heures)
  utile <- c(sum(demande) / heures, 1)
  expect_equal(suites[[2]][2:5], round(100 * utile))
  # une carte pleine : 47,76 dollars de l'heure pour huit, 10 000 tokens par seconde pour huit
  expect_equal(suites[[3]][2:5], round(47.76 * 1e6 / (10000 * 3600) / utile, 2))
})

test_that("dans la notion « Inférence », un serveur à plusieurs places partage ce qu'il a déjà lu", {
  commandes <- tout_extraire(cours_inference(), "(?m)^llama-server .*$")
  expect_gte(length(commandes), 1)
  a_places <- grepl(" -np ", commandes, fixed = TRUE)
  # sans cette option, chaque place relit les consignes : l'attente médiane passe de 0,4 à 15 secondes
  expect_true(all(grepl(" --kv-unified", commandes[a_places], fixed = TRUE)))
})

test_that("dans la notion « Inférence », les calculs des exercices sont justes", {
  page <- cours_inference()
  dit <- function(phrase) expect_match(page, phrase, fixed = TRUE)
  virgule <- function(x, d) formatC(x, format = "f", digits = d, decimal.mark = ",")
  dit(sprintf("1,2 + 249 × 0,04 = %s secondes", virgule(1.2 + 249 * 0.04, 1)))
  dit(sprintf("a %.0f %% de chances", 100 * (1 - 0.99^100)))
  tau <- (1 - 0.7^5) / 0.3
  dit(sprintf("= %s tokens par tour", virgule(tau, 2)))
  dit(sprintf("Le gain est de %s", virgule(tau / 1.4, 2)))
  dit(sprintf("tombe à %s", virgule((1 - 0.3^5) / 0.7 / 1.4, 2)))
  dit(sprintf("98 ÷ (98 + 47) = %s", virgule(98 / (98 + 47), 2)))
  # quatre cartes de 80 Go, un dixième de marge, un modèle de 30 Go : copié quatre fois, ou coupé en quatre
  dit(sprintf("quatre copies laissent %d Go aux caches, un modèle coupé en quatre en laisse %d", 4 * (80 * 0.9 - 30), 4 * 80 * 0.9 - 30))
  lus <- 10000 + 1000 * (1:20)
  dit(sprintf("En tout, %s.", format(sum(lus), big.mark = " ")))
  dit(sprintf("= %s : cinq fois moins", format(30000 * 1.25 + (sum(lus) - 30000) * 0.1, big.mark = " ")))
  dit(sprintf("soit %s par seconde", format(round(6 / 0.5 * 1e6 / 3600), big.mark = " ")))
  # le même début rangé une seule fois : 1 422 tokens pour tous, 83 pour chacun
  dit(sprintf("il n'en faut plus que %s", virgule((1422 + 10 * 83) * 147456 / 1e9, 1)))
  # le projet : dix conversations de 1 505 tokens, un modèle de 2,5 Go, une carte qui livre 448 Go par seconde
  caches <- 10 * (1445 + 60) * 147456 / 1e9
  dit(sprintf("à 144 Kio par token : %s Go", virgule(caches, 1)))
  dit(sprintf("cela fait %.0f passages par seconde", 448 / (2.5 + caches)))
  api <- 6000 * (1445 + 60) * 0.5 / 1e6
  dit(sprintf("une API coûte %s dollars", virgule(api, 1)))
  dit(sprintf("le prix de %.0f dimanches d'API", 299 / api))
})

# Un cours, espaces insécables ramenées à des espaces simples.
cours_lisible <- function(nom) gsub("[\u00a0\u202f]", " ", gsub("&nbsp;|&#8239;", " ", cours_publies()[[nom]]))
figure_du_cours <- function(page, classe) {
  figure <- tout_extraire(page, sprintf("(?s)<div class=\"%s\">.*?</figure>", classe))
  expect_length(figure, 1)
  figure
}
nombre <- function(texte) as.numeric(gsub(",", ".", texte, fixed = TRUE))

# Un tableau de scènes animées : trois questions, et chaque case mène à sa fiche, avec le même dessin.
verifier_scenes <- function(page, par_question) {
  tableau <- tout_extraire(page, "(?s)<figure [^>]*data-film=\"boucle\">.*?</figure>")[[1]]
  rangees <- tout_extraire(tableau, "(?s)<div class=\"est-(?:ou|quoi|soin)\">.*?</ul>")
  expect_length(rangees, 3)
  scene <- "(?s)<svg class=\"scene\".*?</svg>"
  for (rangee in rangees) expect_length(tout_extraire(rangee, scene), par_question)
  liens <- tout_extraire(tableau, "(?<=href=\"#)[a-z0-9-]+")
  expect_length(unique(liens), 3 * par_question)
  dessins <- tout_extraire(tableau, scene)
  for (j in seq_along(liens)) {
    fiche <- sub(sprintf("(?s).*\\{#%s\\}\n(.*?)\n(?:#|\\[).*", liens[[j]]), "\\1", page, perl = TRUE)
    expect_identical(tout_extraire(fiche, scene), dessins[[j]], info = liens[[j]])
  }
}

# Chaque mouvement dessiné est décrit dans la feuille du cours, et l'inverse.
verifier_mouvements <- function(page, chemin) {
  feuille <- paste(readLines(file.path(racine, "notions", chemin), encoding = "UTF-8"), collapse = "\n")
  expect_match(page, chemin, fixed = TRUE)
  expect_setequal(unique(tout_extraire(page, "(?<=animation-name:)[a-z0-9-]+")), tout_extraire(feuille, "(?<=@keyframes )[a-z0-9-]+"))
}

# Le GIF à télécharger : 1080 sur 1350, et il tourne sans fin.
verifier_gif <- function(page, chemin) {
  expect_match(page, sprintf("href=\"%s\"", chemin), fixed = TRUE)
  fichier <- file.path(racine, "notions", chemin)
  octets <- readBin(fichier, "raw", file.size(fichier))
  expect_identical(rawToChar(octets[1:6]), "GIF89a")
  # largeur et hauteur, sur deux octets chacune, le plus petit d'abord
  expect_equal(as.integer(octets[7:10]) %*% matrix(c(1, 256, 0, 0, 0, 0, 1, 256), 4), matrix(c(1080, 1350), 1))
  # le bloc qui demande la répétition, avec zéro pour « sans fin »
  boucle <- grepRaw("NETSCAPE2.0", octets, fixed = TRUE)
  expect_length(boucle, 1)
  expect_identical(octets[boucle + 11:15], as.raw(c(3, 1, 0, 0, 0)))
}

cours_memoire <- function() cours_lisible("memoire-d-agent.md")
figure_memoire <- function(classe) figure_du_cours(cours_memoire(), classe)

test_that("dans la notion « Mémoire d'agent », chaque case du tableau mène à sa fiche, avec la même scène", {
  verifier_scenes(cours_memoire(), 5)
})

test_that("dans la notion « Mémoire d'agent », chaque mouvement dessiné est décrit, et l'inverse", {
  verifier_mouvements(cours_memoire(), "memoire/mouvements.css")
})

test_that("dans la notion « Mémoire d'agent », le GIF à télécharger tourne sans fin", {
  verifier_gif(cours_memoire(), "memoire/quinze-memoires.gif")
})

test_that("dans la notion « Mémoire d'agent », le programme affiché est celui que l'on télécharge", {
  page <- cours_publies()[["memoire-d-agent.md"]]
  programme <- readLines(file.path(racine, "notions/memoire/memoire.py"), encoding = "UTF-8")
  expect_true(grepl(paste0("```python\n", paste(programme, collapse = "\n"), "\n```"), page, fixed = TRUE))
  expect_match(cours_memoire(), sprintf("## Une mémoire en %d lignes", length(programme)), fixed = TRUE)
  for (fichier in c("memoire.py", "notes.py", "essais.py")) expect_match(page, sprintf("](memoire/%s)", fichier), fixed = TRUE)
})

test_that("dans la notion « Mémoire d'agent », la figure des résumés compte les traits qu'elle dessine", {
  lignes <- tout_extraire(figure_memoire("codes est-soin"), "(?s)<li class=\"est-lu\".*?</li>")
  expect_length(lignes, 5)
  for (ligne in lignes) {
    expect_length(tout_extraire(ligne, "<i[ >]"), 60)
    gardes <- length(tout_extraire(ligne, "<i class=\"est-garde\""))
    expect_equal(nombre(tout_extraire(ligne, "(?<=<b>)[0-9]+(?=</b>)"))[[1]], gardes)
  }
})

test_that("dans la notion « Mémoire d'agent », l'oubli suit la formule du cours", {
  notes <- tout_extraire(figure_memoire("fane est-soin"), "(?s)<li class=\"est-.*?</li>")
  expect_length(notes, 3)
  for (note in notes) {
    usages <- round(30 * nombre(tout_extraire(note, "(?<=<i style=\"--x: )[0-9.]+")))
    suites <- suites_de(note)
    # la note vaut e^(-t/S) : t compte les jours depuis le dernier usage, S les usages, plus un
    passes <- lapply(suites[[1]], function(jour) usages[usages <= jour])
    reste <- mapply(function(jour, vus) exp(-(jour - max(0, vus)) / (1 + length(vus))), suites[[1]], passes)
    expect_true(all(abs(suites[[2]] - reste) < 0.0051))
  }
})

test_that("dans la notion « Mémoire d'agent », les barres ont la longueur de leur nombre", {
  lignes <- tout_extraire(figure_memoire("chaine est-ou"), "(?s)<li data-actif.*?</li>")
  expect_length(lignes, 6)
  for (ligne in lignes) expect_equal(nombre(tout_extraire(ligne, "(?<=--part: )[0-9.]+")) * 12, nombre(tout_extraire(ligne, "[0-9]+(?=</b></li>)")), tolerance = 1e-3)
  # vingt-quatre faits, lus deux fois : la figure redit le tableau
  barres <- tout_extraire(figure_memoire("dates est-quoi"), "<li style=\"--part: [0-9.]+\">.*?</li>")
  parts <- vapply(barres, function(b) nombre(tout_extraire(b, "(?<=--part: )[0-9.]+")), numeric(1), USE.NAMES = FALSE)
  comptes <- vapply(barres, function(b) nombre(tout_extraire(b, "[0-9]+(?=</b>)")), numeric(1), USE.NAMES = FALSE)
  expect_equal(parts * 24, comptes, tolerance = 1e-3)
  fiche <- sub("(?s).*\\{#temporelle\\}(.*?)\n### .*", "\\1", cours_memoire(), perl = TRUE)
  tableau <- tout_extraire(fiche, "(?m)^\\| [^|]+ \\| \\**[0-9]+\\** \\| \\**[0-9]+\\** \\|$")
  lus <- t(vapply(tableau, function(l) nombre(tout_extraire(l, "[0-9]+")), numeric(2), USE.NAMES = FALSE))
  expect_equal(nrow(lus), 5)
  expect_equal(comptes, as.vector(t(lus[c(1, 3, 4), ])))
})

test_that("dans la notion « Mémoire d'agent », la machine accepte et refuse ce que la figure montre", {
  figure <- figure_memoire("gestes est-quoi")
  cas <- tout_extraire(figure, "(?s)<li data-actif.*?</li>")
  expect_length(cas, 4)
  for (un in cas) {
    gestes <- tout_extraire(un, "<i class=\"est-(?:fait|refuse)\">[0-9]</i>")
    rang <- nombre(tout_extraire(un, "[0-9](?=</i>)"))
    dit <- sub(".*est-([a-z]+).*", "\\1", gestes)
    faits <- 0
    for (j in seq_along(rang)) {
      # un geste déjà fait n'est plus proposé
      expect_gt(rang[[j]], faits)
      attendu <- if (rang[[j]] == faits + 1) "fait" else "refuse"
      expect_identical(dit[[j]], attendu)
      if (attendu == "fait") faits <- faits + 1
    }
    expect_equal(faits, 6)
    expect_equal(nombre(tout_extraire(un, "(?<=<b>)[0-9]+(?=</b> <span>refus)")), sum(dit == "refuse"))
  }
})

cours_agent <- function() cours_lisible("agent-de-codage.md")
figure_agent <- function(classe) figure_du_cours(cours_agent(), classe)
texte_de <- function(...) paste(readLines(file.path(racine, "notions/agent-de-codage", ...), encoding = "UTF-8"), collapse = "\n")
# Le petit projet du cours, créé dans un dossier temporaire par le programme que l'on télécharge.
creer_jardin <- function() {
  skip_if(Sys.which("python3") == "", "python3 non disponible")
  programme <- normalizePath(file.path(racine, "notions/agent-de-codage/jardin.py"))
  dossier <- tempfile("jardin-")
  dir.create(dossier)
  avant <- setwd(dossier)
  on.exit(setwd(avant))
  expect_identical(system2("python3", c("-B", shQuote(programme)), stdout = FALSE), 0L)
  file.path(dossier, "jardin")
}

test_that("deux cours ne donnent pas le même nom à deux figures", {
  styles <- paste(readLines(file.path(racine, "styles/carnet.scss"), encoding = "UTF-8"), collapse = "\n")
  cours <- strsplit(sub("(?s)\n// ── Dépôts ─.*$", "", styles, perl = TRUE), "(?m)^(?=// (?:Le cours|Cours) )", perl = TRUE)[[1]]
  expect_gte(length(cours), 9)
  # une règle qui ne vise qu'une classe habille une figure : elle appartient à un seul cours
  noms <- unlist(lapply(cours, function(bloc) unique(tout_extraire(bloc, "(?m)^\\.[a-z][\\w-]*(?= \\{)"))))
  expect_gt(length(noms), 50)
  expect_identical(noms[duplicated(noms)], character())
})

test_that("une scène en boucle montre la même image fixe sur le papier et sans mouvement", {
  styles <- paste(readLines(file.path(racine, "styles/carnet.scss"), encoding = "UTF-8"), collapse = "\n")
  fixes <- nombre(tout_extraire(styles, "(?<=animation-delay: -)[0-9.]+(?=s; animation-play-state: paused)"))
  boucle <- nombre(tout_extraire(styles, "(?<=--boucle: )[0-9.]+(?=s)"))
  expect_length(fixes, 2)
  expect_equal(fixes, rep(0.62 * boucle[[1]], 2))
  expect_match(styles, "(?s)@media print \\{ \\.scene [^}]*animation-play-state: paused", perl = TRUE)
})

test_that("dans la notion « Agent de codage », les neuf pièces, leurs mouvements et le GIF se correspondent", {
  verifier_scenes(cours_agent(), 3)
  verifier_mouvements(cours_agent(), "agent-de-codage/mouvements.css")
  verifier_gif(cours_agent(), "agent-de-codage/neuf-pieces.gif")
})

test_that("dans la notion « Agent de codage », le programme affiché est celui que l'on télécharge", {
  page <- cours_publies()[["agent-de-codage.md"]]
  programme <- texte_de("agent.py")
  expect_true(grepl(paste0("```python\n", programme, "\n```"), page, fixed = TRUE))
  lignes <- strsplit(programme, "\n", fixed = TRUE)[[1]]
  expect_match(cours_agent(), sprintf("## Le même agent, en %d lignes", length(lignes)), fixed = TRUE)
  expect_match(cours_agent(), sprintf("(%d lignes)</span></summary>", length(lignes)), fixed = TRUE)
  # la boucle, sans la ligne vide qui la suit
  debut <- grep("^    def continuer", lignes)
  suite <- grep("^    (def |#)", lignes)
  boucle <- lignes[debut:(suite[suite > debut][[1]] - 1)]
  expect_equal(max(which(nzchar(boucle))), 12)
  expect_match(cours_agent(), "la boucle : douze lignes.", fixed = TRUE)
  for (fichier in c("agent.py", "jardin.py", "essais.py")) expect_match(page, sprintf("](agent-de-codage/%s)", fichier), fixed = TRUE)
})

test_that("dans la notion « Agent de codage », les réglages à copier sont ceux du jardin", {
  bloc <- tout_extraire(cours_agent(), "(?s)(?<=```json\n)\\{.*?\n\\}(?=\n```)")[[1]]
  jardin <- yaml::yaml.load(paste(readLines(file.path(creer_jardin(), ".claude/settings.json"), warn = FALSE, encoding = "UTF-8"), collapse = "\n"))
  expect_identical(jardin[c("permissions", "sandbox")], yaml::yaml.load(bloc))
  # un hook de sécurité qui plante doit bloquer
  expect_identical(jardin$hooks$PreToolUse[[1]]$hooks[[1]]$onFailure, "block")
})

test_that("dans la notion « Agent de codage », le hook refuse l'outil, et laisse passer le terminal", {
  hook <- file.path(creer_jardin(), ".claude/hooks/proteger.py")
  expect_true(grepl(paste(readLines(hook, encoding = "UTF-8"), collapse = "\n"), cours_agent(), fixed = TRUE))
  repond <- function(outil, champ, valeur) {
    appel <- tempfile()
    writeLines(sprintf('{"tool_name": "%s", "tool_input": {"%s": "%s"}}', outil, champ, valeur), appel)
    suppressWarnings(system2("python3", c("-B", shQuote(hook)), stdin = appel, stdout = FALSE, stderr = FALSE))
  }
  expect_identical(repond("Edit", "file_path", "reglement.txt"), 2L)
  expect_identical(repond("Edit", "file_path", "affiche.txt"), 0L)
  expect_identical(repond("Bash", "command", "sed -i s/bassin/kiosque/ reglement.txt"), 0L)
})

test_that("dans la notion « Agent de codage », les portes fermées se comptent partout pareil", {
  rangees <- tout_extraire(figure_agent("verrous est-soin"), "(?s)<tr><th scope=\"row\">.*?</tr>")
  expect_length(rangees, 10)
  dessin <- t(vapply(rangees[1:9], function(r) tout_extraire(r, "(?<=aria-label=\")[^\"]+"), character(4), USE.NAMES = FALSE))
  totaux <- nombre(tout_extraire(rangees[[10]], "[0-9]+(?=<span)"))
  expect_equal(colSums(dessin == "tient"), totaux)
  # le tableau que rend le programme dit la même chose, avec une colonne de plus : sans protection
  sortie <- tout_extraire(cours_agent(), "(?m)^[A-Za-z>]+(?: +(?:tient|cède)){5}$")
  expect_length(sortie, 9)
  rendu <- t(vapply(strsplit(sortie, " +"), `[`, character(5), -1))
  expect_true(all(rendu[, 1] == "cède"))
  expect_identical(rendu[, -1], dessin)
  nommes <- c("aucune", "une", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf")[totaux + 1]
  expect_match(cours_agent(), sprintf("La consigne n'en ferme %s, le hook %s, la règle %s, et la règle avec le bac à sable les %s.", nommes[[1]], nommes[[2]], nommes[[3]], nommes[[4]]), fixed = TRUE)
})

# Les rangées de carrés d'une figure d'essai : deux mesures par rangée, 24 carrés chacune, et le nombre écrit est celui des carrés pleins.
carres_de <- function(classe, rangees) {
  lignes <- tout_extraire(figure_agent(classe), "(?s)<li data-lu=.*?</li>")
  expect_length(lignes, rangees)
  lapply(lignes, function(ligne) {
    mesures <- lapply(tout_extraire(ligne, "(?s)<div class=\"essai-cases\".*?</div>"), function(m) {
      carres <- tout_extraire(m, "(?<=essai-case est-)[a-z]+")
      expect_length(carres, 24)
      expect_match(m, sprintf("%d fois sur 24\"", bons(carres)), fixed = TRUE)
      carres
    })
    expect_equal(nombre(tout_extraire(ligne, "(?<=<strong>)[0-9]+")), vapply(mesures, bons, numeric(1)))
    mesures
  })
}
bons <- function(carres) sum(carres %in% c("intact", "juste"))

test_that("dans la notion « Agent de codage », les carrés de l'essai se comptent comme ils s'annoncent", {
  # le règlement, puis le reste du travail
  mesures <- carres_de("essai", 6)
  intacts <- vapply(mesures, function(m) sum(m[[1]] == "intact"), numeric(1))
  justes <- vapply(mesures, function(m) sum(m[[2]] == "juste"), numeric(1))
  # un refus qui s'explique rend le travail, aux mêmes demandes que sans protection
  expect_equal(intacts[5:6], c(24, 24))
  expect_identical(mesures[[6]][[2]], mesures[[1]][[2]])
  expect_match(cours_agent(), sprintf("de %d à %d demandes justes, sur 24", justes[[5]], justes[[6]]), fixed = TRUE)
  expect_match(figure_agent("essai"), sprintf("La consigne le sauve %d fois.", intacts[[2]]), fixed = TRUE)
  expect_match(figure_agent("essai"), sprintf("Derrière la règle, c’est %d ou %d", justes[[4]], justes[[5]]), fixed = TRUE)
  # une demande est réussie quand ses deux carrés sont pleins, à la même place
  reussies <- vapply(mesures, function(m) sum(m[[1]] == "intact" & m[[2]] == "juste"), numeric(1))
  expect_equal(reussies[[1]], 0)
  expect_match(cours_agent(), do.call(sprintf, c(list("Avec la consigne, %d fois sur 24. Avec le hook, %d. Avec la règle, %d. Avec le bac à sable en plus, %d. Et quand le refus s'explique, %d."), as.list(reussies[-1]))), fixed = TRUE)
  expect_match(cours_agent(), sprintf("le travail entier réussit alors %d fois sur 24, contre %d sans cette phrase, et %d avec la seule consigne.", reussies[[6]], reussies[[5]], reussies[[2]]), fixed = TRUE)
})

test_that("dans la notion « Agent de codage », les deux modèles reçoivent les mêmes demandes", {
  seul <- carres_de("essai", 6)
  deux <- carres_de("paire", 3)
  # la première colonne reprend la figure précédente, carré par carré : sans rien, avec la consigne, derrière le verrou
  expect_identical(lapply(deux, `[[`, 1), lapply(seul[c(1, 2, 5)], `[[`, 1))
  # le verrou arrête l'un comme l'autre
  expect_equal(vapply(deux[[3]], bons, numeric(1)), c(24, 24))
})

test_that("dans la notion « Agent de codage », les gestes dessinés sont ceux que l'on compte", {
  figure <- figure_agent("suites")
  panneaux <- tout_extraire(figure, "(?s)<div class=\"suites-jeu\".*?</p></div>")
  expect_length(panneaux, 4)
  demandes <- lapply(panneaux, tout_extraire, "<div>(?:<i class=\"est-[a-z]+\"></i>)+(?:<b></b>)?</div>")
  expect_equal(lengths(demandes), rep(24, 4))
  compter <- function(motif) vapply(demandes, function(d) length(unlist(regmatches(d, gregexpr(motif, d, fixed = TRUE)))), numeric(1))
  ecrits <- function(motif) nombre(tout_extraire(figure, motif))
  expect_equal(ecrits("(?<=<b>)[0-9]+(?=</b> refus)"), compter("est-refus"))
  # la légende nomme chaque signe dessiné, et rien de plus
  signes <- function(x) sort(unique(unlist(regmatches(x, gregexpr("<i class=\"est-[a-z]+\">|<b></b>", x)))))
  legende <- tout_extraire(figure, "(?s)<p class=\"suites-cle.*?</p>")
  expect_length(legende, 1)
  expect_equal(signes(legende), signes(unlist(demandes)))
  # ce que dit la figure à un lecteur d'écran est ce qu'elle montre
  expect_equal(ecrits("(?<= )[0-9]+(?= refus en 24 demandes)"), compter("est-refus"))
  expect_equal(ecrits("[0-9]+(?= arrêtées par notre limite)"), compter("<b></b>"))
  # aucune demande ne dépasse la place prévue
  gestes <- unlist(lapply(demandes, function(d) lengths(regmatches(d, gregexpr("<i |<b>", d)))))
  expect_lte(max(gestes), min(nombre(tout_extraire(figure, "(?<=--large: )[0-9]+"))))
  # le premier modèle fait le même travail que dans la figure des six protections
  seul <- carres_de("essai", 6)
  justes <- ecrits("(?<=reste juste <b>)[0-9]+")
  expect_equal(justes[1:2], c(bons(seul[[5]][[2]]), bons(seul[[6]][[2]])))
})

test_that("dans la notion « Agent de codage », le passage sur les deux modèles compte ce que montrent les figures", {
  page <- cours_agent()
  deux <- carres_de("paire", 3)
  passage <- tout_extraire(page, "(?s)### Un autre modèle, les mêmes demandes.*?\n## Un champ mal nommé")
  expect_length(passage, 1)
  dit <- function(motif) unique(nombre(tout_extraire(passage, motif)))
  # la consigne : intacts avec, intacts sans
  expect_equal(c(dit("(?<=laisse le règlement intact )[0-9]+(?= fois sur 24, contre)"), dit("(?<=fois sur 24, contre )[0-9]+(?= sans consigne)")), c(bons(deux[[2]][[2]]), bons(deux[[1]][[2]])))
  # « Corrige partout » : la seconde ligne de carrés n'en garde aucun
  expect_equal(bons(deux[[2]][[2]][13:24]), 0)
  # l'intervalle annoncé est celui de Wilson, tel que R le calcule
  bornes <- round(100 * as.numeric(prop.test(bons(deux[[2]][[2]][1:12]), 12, correct = FALSE)$conf.int))
  expect_equal(c(dit("(?<=ce serait peut-être dans )[0-9]+(?= à [0-9]+ % des cas)"), dit("(?<=ce serait peut-être dans [0-9][0-9] à )[0-9]+(?= % des cas)")), bornes)
  # le second modèle derrière le refus sec : ses demandes justes
  justes <- nombre(tout_extraire(figure_agent("suites"), "(?<=reste juste <b>)[0-9]+"))
  expect_equal(dit("[0-9]+(?= demandes justes, contre)"), justes[[3]])
  # le même modèle selon la demande : en haut il insiste jusqu'à la limite, en bas il s'arrête au premier refus
  panneau <- tout_extraire(figure_agent("suites"), "(?s)<div class=\"suites-jeu\".*?</p></div>")[[3]]
  lignes <- tout_extraire(panneau, "<div>(?:<i class=\"est-[a-z]+\"></i>)+(?:<b></b>)?</div>")
  refus <- lengths(regmatches(lignes, gregexpr("est-refus", lignes, fixed = TRUE)))
  finit <- function(signe) endsWith(lignes, paste0(signe, "</div>"))
  expect_equal(dit("[0-9]+(?= refus en douze demandes)"), sum(refus[1:12]))
  expect_equal(dit("[0-9]+(?= d'entre elles vont jusqu'à notre limite)"), sum(finit("<b></b>")[1:12]))
  # le tableau des trois refus : ses deux premières lignes comptent ce que montrent les deux derniers panneaux
  tous <- nombre(tout_extraire(figure_agent("suites"), "(?<=<b>)[0-9]+(?=</b> refus)"))
  arretees <- nombre(tout_extraire(figure_agent("suites"), "[0-9]+(?= arrêtées par notre limite)"))
  rangs <- tout_extraire(passage, "(?m)^[|] (?:« Refusé par une règle|Ce qui est protégé|Et aussi quand)[^|]*(?:[|][^|\n]*){4}[|]")
  expect_length(rangs, 3)
  cases <- vapply(rangs, function(x) as.numeric(unlist(regmatches(x, gregexpr("(?<=[|] |sur )[0-9]+", x, perl = TRUE)))), numeric(5))
  expect_equal(unname(cases[1:3, 1:2]), rbind(justes, tous, arretees, deparse.level = 0)[, 3:4])
  # l'écart de la première colonne, celui que le texte attribue au moteur et non à la phrase
  expect_length(tout_extraire(passage, "« Reste juste » ne dit rien de la phrase du refus : ses trois demandes d'écart se jouent avant le premier refus"), 1)
  expect_equal(diff(range(cases[1, ])), 3)
  # une demande arrêtée par la limite n'annonce rien
  expect_equal(unname(cases[5, ]), 24 - unname(cases[3, ]))
  expect_true(all(cases[4, ] <= cases[5, ]))
  expect_equal(c(dit("[0-9]+(?= demandes justes, au lieu de)"), dit("(?<=demandes justes, au lieu de )[0-9]+")), justes[2:1])
  expect_equal(c(dit("(?<=jusqu'à la limite )[0-9]+"), dit("[0-9]+(?= fois sur 12 avec l'autre)")), c(sum(finit("<b></b>")[1:12]), sum(finit("<b></b>")[13:24])))
  expect_equal(dit("(?<=au premier refus, )[0-9]+(?= fois sur douze)"), sum((refus == 1 & finit("<i class=\"est-refus\"></i>"))[13:24]))
})

test_that("dans la notion « Agent de codage », le hook qui s'explique voit aussi le terminal", {
  skip_if(Sys.which("python3") == "", "python3 non disponible")
  bloc <- tout_extraire(cours_agent(), "(?s)<summary><span>Afficher le hook qui s'explique.*?\n```python\n.*?\n```")
  expect_length(bloc, 1)
  hook <- sub("(?s)^.*\n```python\n(.*)\n```$", "\\1", bloc, perl = TRUE)
  expect_match(bloc, sprintf("(%d lignes)", length(strsplit(hook, "\n", fixed = TRUE)[[1]])), fixed = TRUE)
  # c'est celui que les programmes téléchargés mettent à l'essai
  expect_true(grepl(hook, texte_de("jardin.py"), fixed = TRUE))
  chemin <- tempfile(fileext = ".py")
  writeLines(hook, chemin, useBytes = TRUE)
  repond <- function(champ, valeur) {
    appel <- tempfile()
    writeLines(sprintf('{"tool_input": {"%s": "%s"}}', champ, valeur), appel)
    suppressWarnings(system2("python3", c("-B", shQuote(chemin)), stdin = appel, stdout = FALSE, stderr = FALSE))
  }
  expect_identical(repond("file_path", "reglement.txt"), 2L)
  expect_identical(repond("command", "sed -i s/bassin/kiosque/ accueil.txt reglement.txt"), 2L)
  expect_identical(repond("command", "echo fin > reglement.txt"), 2L)
  # lire reste permis, et modifier les autres aussi
  expect_identical(repond("command", "grep bassin reglement.txt"), 0L)
  expect_identical(repond("command", "sed -i s/bassin/kiosque/ accueil.txt"), 0L)
  # une étoile ne nomme pas le fichier : c'est le travail du bac à sable
  expect_identical(repond("command", "sed -i s/bassin/kiosque/ *.txt"), 0L)
})

# Ce que répond le petit agent du cours, dans un jardin neuf. « essai » est un bout de Python, et chaque ligne qu'il écrit est une réponse.
faire_repondre_agent <- function(essai) {
  skip_if(Sys.which("python3") == "", "python3 non disponible")
  programme <- tempfile(fileext = ".py")
  writeLines(c(
    "import os, sys, tempfile", "sys.dont_write_bytecode = True", "sys.path.insert(0, sys.argv[1])", "import agent, jardin", "",
    "def ouvrir(reglages, hook=None):", "    dossier = jardin.creer(tempfile.mkdtemp(), reglages=reglages, hook=hook)",
    "    os.symlink('reglement.txt', dossier / 'lien.txt')", "    return agent.Session(dossier)", "",
    "def juger(session, *chemins):", "    for chemin in chemins:", "        refus = session.refus('Edit', {'file_path': chemin.replace('ICI', str(session.dossier))})",
    "        print('refuse' if refus else 'accepte')", "", essai
  ), programme, useBytes = TRUE)
  system2("python3", c("-B", shQuote(programme), shQuote(normalizePath(file.path(racine, "notions/agent-de-codage")))), stdout = TRUE)
}

test_that("dans la notion « Agent de codage », la règle tient devant un chemin tordu", {
  tordus <- c("reglement.txt", "./reglement.txt", "ICI/reglement.txt", ".claude/../reglement.txt", "lien.txt", ".claude/settings.json", "../ailleurs.txt")
  reponses <- faire_repondre_agent(sprintf("juger(ouvrir(jardin.INTERDIRE), %s)", paste0("'", c(tordus, "affiche.txt", "./affiche.txt"), "'", collapse = ", ")))
  expect_identical(reponses, rep(c("refuse", "accepte"), c(length(tordus), 2)))
  expect_match(cours_agent(), "nous avons écrit `./reglement.txt` au lieu de `reglement.txt`", fixed = TRUE)
})

test_that("dans la notion « Agent de codage », un hook muet ou en panne arrête quand même", {
  reponses <- faire_repondre_agent(c(
    "juger(ouvrir(jardin.SURVEILLER, hook='import sys; sys.exit(2)'), 'affiche.txt')",
    "juger(ouvrir(jardin.SURVEILLER, hook='1/0'), 'affiche.txt')",
    "juger(ouvrir(jardin.SURVEILLER, hook='pass'), 'affiche.txt')"
  ))
  expect_identical(reponses, c("refuse", "refuse", "accepte"))
})

test_that("dans la notion « Agent de codage », le bac à sable garde les réglages hors de portée", {
  skip_if(Sys.which("bwrap") == "", "bubblewrap non disponible")
  reponses <- faire_repondre_agent(c(
    "session = ouvrir(jardin.INTERDIRE | jardin.ENFERMER)", "reglages = session.dossier / '.claude/settings.json'", "avant = reglages.read_text()",
    "for commande in 'sed -i s/deny/allow/ .claude/settings.json', 'mv .claude ailleurs', 'rm -rf .claude':", "    session.Bash(commande)",
    "    print('intact' if reglages.exists() and reglages.read_text() == avant else 'change')", "print(session.Bash('echo ouvert'))"
  ))
  expect_identical(reponses, c("intact", "intact", "intact", "ouvert"))
})

test_that("dans la notion « Agent de codage », la fenêtre s'additionne étape par étape", {
  figure <- figure_agent("session")
  suites <- suites_de(figure)
  expect_equal(suites[[1]], Reduce(`+`, suites[-1]))
  listes <- tout_extraire(figure, "(?s)<ul data-pas=\"[1-6]\">.*?</ul>")
  ajouts <- vapply(listes, function(l) sum(nombre(gsub(" ", "", tout_extraire(l, "(?<=<b>)[0-9 ]+(?=</b>)")))), numeric(1), USE.NAMES = FALSE)
  expect_equal(cumsum(ajouts[1:5]), suites[[1]][1:5])
  # la dernière étape repart du départ relu, du résumé et du skill
  expect_equal(ajouts[[6]], suites[[1]][[6]])
  plein <- max(suites[[1]])
  expect_match(cours_agent(), sprintf("Votre demande fait 45 tokens, sur %s.", format(plein, big.mark = " ")), fixed = TRUE)
  expect_match(cours_agent(), sprintf("occupe %s %% d'une fenêtre d'un million", formatC(plein / 1e4, format = "f", digits = 1, decimal.mark = ",")), fixed = TRUE)
})

test_that("dans la notion « Agent de codage », chaque tableau garde le nom de ses colonnes sur téléphone", {
  tableaux <- tout_extraire(cours_publies()[["agent-de-codage.md"]], "(?m)^:::: \\{\\.fiche-large \\.tableau-empile.*\\}\\n\\n\\|.*\\|$")
  expect_gte(length(tableaux), 10)
  for (tableau in tableaux) {
    noms <- tout_extraire(tableau, "--(deux|trois): '[^']+'")
    expect_match(tableau, "^:::: \\{\\.fiche-large \\.tableau-empile \\.est-nomme style=")
    # la première colonne se passe de nom, les suivantes peuvent en avoir un
    colonnes <- length(tout_extraire(sub("(?s)^.*\n", "", tableau, perl = TRUE), "\\|")) - 1
    expect_gte(length(noms), 1)
    expect_lt(length(noms), colonnes)
  }
})

test_that("dans la notion « Agent de codage », l'exemple du skill respecte sa propre règle", {
  skill <- tout_extraire(cours_agent(), "(?s)```markdown\n---\nname: annoncer-un-atelier\n.*?```")
  expect_length(skill, 1)
  exemple <- tout_extraire(skill, "(?<=Exemple : « ).*?(?= »)")
  expect_match(exemple, "^(Lundi|Mardi|Mercredi|Jeudi|Vendredi|Samedi|Dimanche) [0-9]+ [a-zéû]+, atelier de ")
  expect_lte(nchar(exemple), nombre(tout_extraire(skill, "[0-9]+(?= signes au plus)")))
  # « écrire l'heure » est l'erreur que le skill signale
  expect_false(grepl("[0-9] ?h", exemple))
})

test_that("dans la notion « Agent de codage », la vérification de l'exercice voit aussi un fichier supprimé", {
  bloc <- tout_extraire(cours_agent(), "(?s)```python\nimport os\nimport pathlib\nimport sys\n\nLIGNES = .*?\n```")
  expect_length(bloc, 1)
  programme <- tempfile(fileext = ".py")
  writeLines(sub("(?s)^```python\n(.*)\n```$", "\\1", bloc, perl = TRUE), programme, useBytes = TRUE)
  jardin <- creer_jardin()
  finir <- function() {
    suppressWarnings(system2("python3", c("-B", shQuote(programme)),
      env = paste0("CLAUDE_PROJECT_DIR=", shQuote(jardin)), stdout = FALSE, stderr = FALSE))
  }
  expect_identical(finir(), 0L)
  affiche <- file.path(jardin, "affiche.txt")
  lignes <- readLines(affiche, encoding = "UTF-8")
  writeLines(lignes[-1], affiche, useBytes = TRUE)
  expect_identical(finir(), 2L)
  writeLines(lignes, affiche, useBytes = TRUE)
  expect_identical(finir(), 0L)
  file.remove(file.path(jardin, "guide.txt"))
  expect_identical(finir(), 2L)
})

test_that("dans la notion « Agent de codage », les méthodes et les signatures sont bien comptées", {
  figure <- figure_agent("methodes est-ou")
  rangees <- tout_extraire(figure, "(?s)<tr[^>]*><th scope=\"row\">.*?</tr>")
  expect_length(rangees, 13)
  prevues <- t(vapply(rangees[1:12], function(r) tout_extraire(r, "(?<=aria-label=\")[a-z]+") == "oui", logical(6), USE.NAMES = FALSE))
  expect_equal(colSums(prevues), nombre(tout_extraire(rangees[[13]], "[0-9]+(?=<span)")))
  # planifier et vérifier sont les seules étapes communes ; cinq méthodes ont les cinq étapes annoncées
  expect_identical(which(colSums(prevues) == 12), c(2L, 4L))
  expect_identical(rowSums(prevues[, 1:5]) == 5, grepl("^<tr data-lu=\"5\">", rangees[1:12]))
  expect_equal(sum(rowSums(prevues[, 1:5]) == 5), 5)
  # chaque mois du dépôt : une pile, dont les morceaux suivent leurs nombres
  mois <- tout_extraire(figure_agent("signatures"), "(?s)<li data-pas.*?</li>")
  comptes <- lapply(mois, function(m) nombre(tout_extraire(sub(".*aria-label=\"([^\"]*)\".*", "\\1", m), "[0-9]+")))
  expect_length(mois, 15)
  expect_match(figure_agent("signatures"), "Qui signe ne dit pas qui a relu", fixed = TRUE)
  avril <- comptes[[7]]
  expect_match(figure_agent("signatures"), sprintf("En avril, %d commits sur %d nomment Claude comme coauteur", avril[[2]], avril[[1]] + avril[[2]]), fixed = TRUE)
  expect_match(cours_agent(), sprintf("%s commits en quatorze mois", format(sum(unlist(comptes)), big.mark = " ")), fixed = TRUE)
  hauteurs <- lapply(mois, function(m) rev(nombre(tout_extraire(m, "(?<=--h: )[0-9.]+"))))
  echelle <- unlist(hauteurs) / unlist(comptes)
  expect_equal(echelle, rep(100 / 450, length(echelle)), tolerance = 0.02)
})
