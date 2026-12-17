source(if (file.exists("R/lire.R")) "R/lire.R" else "../../R/lire.R")

# ── Règles du carnet ─────────────────────────────────────────────────────────

STATUTS_LABO <- c("fait", "à planifier", "prévu")
STATUTS_POINTS <- c("en attente", "fait")

# Le carnet ne parle que du laboratoire.
MESSAGE_CONFIDENTIALITE <- paste(
  "Confidentialité : seul le laboratoire figure dans le carnet,",
  "et aucun texte ne mentionne d'autre projet"
)

MOTIF_ID <- "^[a-z0-9]+(-[a-z0-9]+)*$"

ou_sinon <- function(a, b) if (is.null(a)) b else a

arreter_regle <- function(fichier, ou, regle) {
  stop(sprintf("%s, %s : %s", fichier, ou, regle), call. = FALSE)
}

# ── Chiffres et références au registre ───────────────────────────────────────

# Identifiants de mesures cités dans un texte sous la forme {identifiant}.
references <- function(texte) {
  trouves <- regmatches(texte, gregexpr("\\{[a-z0-9-]+\\}", texte))[[1]]
  gsub("[{}]", "", trouves)
}

# Vrai si le texte contient un chiffre qui ne vient pas du registre : on retire
# le `code`, les numéros (n° 273) et les références {identifiant}.
chiffre_hors_registre <- function(texte) {
  reste <- gsub("`[^`]*`", "", texte)
  reste <- gsub("\\{[a-z0-9-]+\\}", "", reste)
  reste <- gsub("n°\\s*[0-9]+", "", reste)
  grepl("[0-9]", reste)
}

# Tous les textes affichés d'une séance du laboratoire.
textes_libres <- function(s) {
  c(
    s$titre, s$sous_titre, s$objectif, unlist(s$livrables),
    s$bis$titre, s$bis$objectif,
    vapply(s$commits, function(co) ou_sinon(co$message, ""), character(1)),
    unlist(s$a_cocher),
    unlist(lapply(s$points_en_attente, function(p) c(p$intitule, p$detail))),
    s$jalon$critere,
    s$journal$fait, unlist(s$journal$appris), s$journal$suite
  )
}

# ── Registre des mesures ─────────────────────────────────────────────────────

valider_source <- function(src, fichier, ou) {
  ok <- is.list(src) && is.numeric(src$seance) && length(src$seance) == 1 &&
    is.character(src$partie) && length(src$partie) == 1 && nzchar(src$partie)
  if (!ok) {
    arreter_regle(fichier, ou, "source précise manquante (séance et partie du cours)")
  }
}

valider_registre <- function(d) {
  f <- "mesures.yml"
  ids <- character()
  for (m in d$mesures) {
    ou <- sprintf("mesure '%s'", ou_sinon(m$id, "?"))
    if (!is.character(m$id) || !grepl(MOTIF_ID, m$id)) arreter_regle(f, ou, "identifiant invalide")
    if (m$id %in% ids) arreter_regle(f, ou, "identifiant en double")
    ids <- c(ids, m$id)
    if (!is.character(m$libelle) || !nzchar(m$libelle)) arreter_regle(f, ou, "libellé manquant")
    if (!is.numeric(m$valeur) || !(length(m$valeur) %in% 1:2)) {
      arreter_regle(f, ou, "valeur numérique ou intervalle [basse, haute] attendu")
    }
    if (length(m$valeur) == 2 && m$valeur[[1]] > m$valeur[[2]]) {
      arreter_regle(f, ou, "intervalle inversé")
    }
    if (!is.character(m$unite)) arreter_regle(f, ou, "unité manquante")
    valider_source(m$source, f, ou)
  }

  for (fo in d$formules) {
    ou <- sprintf("formule '%s'", ou_sinon(fo$id, "?"))
    if (!is.character(fo$texte) || !nzchar(fo$texte)) arreter_regle(f, ou, "texte manquant")
    valider_source(fo$source, f, ou)
  }

  for (t in d$tableaux) {
    ou <- sprintf("tableau '%s'", ou_sinon(t$id, "?"))
    valider_source(t$source, f, ou)
    n <- length(t$colonnes)
    if (n == 0) arreter_regle(f, ou, "colonnes manquantes")
    for (ligne in t$lignes) {
      if (length(ligne) != n) arreter_regle(f, ou, "une ligne n'a pas autant de cellules que de colonnes")
    }
    inconnues <- setdiff(references(ou_sinon(t$note, "")), ids)
    if (length(inconnues) > 0) arreter_regle(f, ou, sprintf("mesure inconnue : {%s}", inconnues[[1]]))
  }

  ids
}

# ── Registre des séances ─────────────────────────────────────────────────────

est_date_valide <- function(x) {
  x <- as.character(x)
  length(x) == 1 && grepl("^\\d{4}-\\d{2}-\\d{2}$", x) && !is.na(as.Date(x, format = "%Y-%m-%d"))
}

est_entier <- function(x) is.numeric(x) && length(x) == 1 && x == round(x) && x > 0

valider_seances <- function(seances, mesures) {
  f <- "seances.yml"
  ids_mesures <- vapply(mesures, function(m) m$id, character(1))
  unites <- setNames(vapply(mesures, function(m) m$unite, character(1)), ids_mesures)
  ids <- character()
  numeros <- integer()

  for (s in seances) {
    ou <- sprintf("séance '%s'", ou_sinon(s$id, "?"))
    if (!is.character(s$id) || !grepl(MOTIF_ID, s$id)) arreter_regle(f, ou, "identifiant invalide")
    if (s$id %in% ids) arreter_regle(f, ou, "identifiant en double")
    ids <- c(ids, s$id)

    if (!identical(s$projet, "labo")) arreter_regle(f, ou, MESSAGE_CONFIDENTIALITE)
    if (!(identical(length(s$statut), 1L) && s$statut %in% STATUTS_LABO)) {
      arreter_regle(f, ou, "statut hors liste autorisée")
    }
    if (!est_entier(s$numero) || !est_entier(s$semaine)) {
      arreter_regle(f, ou, "numéro et semaine : entiers positifs attendus")
    }
    if (s$numero %in% numeros) arreter_regle(f, ou, "numéro de séance en double")
    numeros <- c(numeros, s$numero)
    if (!is.character(s$titre) || !nzchar(s$titre)) arreter_regle(f, ou, "titre manquant")
    if (!is.null(s$bis)) {
      champs <- c("titre", "objectif", "cours", "lien")
      if (!is.list(s$bis) || is.null(s$cours) ||
          !all(vapply(s$bis[champs], function(x) is.character(x) && length(x) == 1L &&
                      !is.na(x) && nzchar(trimws(x)), logical(1)))) {
        arreter_regle(f, ou, "complément bis incomplet ou sans chapitre principal")
      }
    }
    if (!is.null(s$date) && !est_date_valide(s$date)) arreter_regle(f, ou, "date invalide")
    if (s$statut == "fait" && (is.null(s$date) || is.null(s$duree))) {
      arreter_regle(f, ou, "une séance faite a une date et une durée")
    }
    if (!is.null(s$duree) && !(s$duree %in% ids_mesures)) {
      arreter_regle(f, ou, "durée : identifiant absent de mesures.yml")
    }
    if (!is.null(s$duree) && !identical(unites[[s$duree]], "h")) {
      arreter_regle(f, ou, "durée : la mesure citée doit être en heures (h)")
    }
    # Les incidents restent dans l'annexe B du cours : le carnet ne les affiche plus.
    # Un champ resté dans les données ne serait ni affiché ni contrôlé.
    if (!is.null(s$incidents)) arreter_regle(f, ou, "champ incidents : le carnet ne l'affiche plus")
    for (p in s$points_en_attente) {
      if (!(identical(length(p$statut), 1L) && p$statut %in% STATUTS_POINTS)) {
        arreter_regle(f, ou, "point en attente : statut hors liste autorisée")
      }
    }

    textes <- textes_libres(s)
    if (any(grepl("intern", textes, ignore.case = TRUE))) {
      arreter_regle(f, ou, MESSAGE_CONFIDENTIALITE)
    }
    for (t in textes) {
      if (chiffre_hors_registre(t)) {
        arreter_regle(f, ou, sprintf("chiffre hors registre dans « %s » : citer une mesure par {identifiant}", t))
      }
      inconnues <- setdiff(references(t), ids_mesures)
      if (length(inconnues) > 0) arreter_regle(f, ou, sprintf("mesure inconnue : {%s}", inconnues[[1]]))
    }
  }
}

# ── Chapitres du cours (dossier cours/) ──────────────────────────────────────

# Chapitre de la séance n, tel que seances.yml le cite. Deux chiffres : la barre
# latérale range les chapitres par nom de fichier, donc la séance 10 après la 9.
chemin_chapitre <- function(numero) sprintf("/cours/seance-%02d-cours.md", as.integer(numero))

# Le plan et l'avancement du cours lisent le champ `cours` de seances.yml ; la
# barre latérale lit le dossier cours/. Les deux doivent dire la même chose.
valider_cours <- function(seances, dossier_cours) {
  f <- "seances.yml"
  declares <- character()
  for (s in seances) {
    if (is.null(s$cours)) next
    ou <- sprintf("séance '%s'", ou_sinon(s$id, "?"))
    attendu <- chemin_chapitre(s$numero)
    if (!identical(s$cours, attendu)) {
      arreter_regle(f, ou, sprintf("le chapitre de la séance %d doit être %s", as.integer(s$numero), attendu))
    }
    if (!file.exists(file.path(dossier_cours, basename(attendu)))) {
      arreter_regle(f, ou, sprintf("chapitre introuvable : %s", sub("^/", "", attendu)))
    }
    declares <- c(declares, basename(attendu))
    # Un complément se range juste après son cours, sans numéroter une séance de plus.
    if (!is.null(s$bis)) {
      cours_bis <- sprintf("/cours/seance-%02dbis-cours.md", s$numero)
      lien_bis <- sprintf("/seances/seance-%02dbis.qmd", s$numero)
      if (!identical(s$bis$cours, cours_bis) || !identical(s$bis$lien, lien_bis)) {
        arreter_regle(f, ou, "chemin du complément bis incorrect")
      }
      for (chemin in c(cours_bis, lien_bis)) {
        if (!file.exists(file.path(dirname(dossier_cours), sub("^/", "", chemin)))) {
          arreter_regle(f, ou, sprintf("complément bis introuvable : %s", chemin))
        }
      }
      declares <- c(declares, basename(cours_bis))
    }
  }
  # Tout fichier du dossier, sauf le plan, est un chapitre.
  chapitres <- setdiff(list.files(dossier_cours, "\\.(md|qmd)$"), c("index.qmd", "index.md"))
  oublies <- setdiff(chapitres, declares)
  if (length(oublies) > 0) {
    arreter_regle(f, sprintf("chapitre 'cours/%s'", oublies[[1]]),
                  "non déclaré : renseigner le champ cours de sa séance")
  }
}

# ── Notions (dossier notions/) ───────────────────────────────────────────────

# Le nom du fichier fait l'adresse de la page : minuscules, chiffres et tirets.
MOTIF_FICHIER_NOTION <- "^[a-z0-9]+(-[a-z0-9]+)*\\.(md|qmd)$"

# Tout fichier du dossier notions/, sauf le sommaire, est le cours d'une notion.
# La rubrique le liste d'après son en-tête : il lui faut un titre et une date.
valider_notions <- function(notions) {
  for (n in notions) {
    f <- paste0("notions/", n$fichier)
    if (!grepl(MOTIF_FICHIER_NOTION, n$fichier)) {
      arreter_regle(f, "nom du fichier", "minuscules sans accent, chiffres et tirets, comme intervalle-de-wilson.md")
    }
    if (!is.character(n$titre) || length(n$titre) != 1 || !nzchar(n$titre)) {
      arreter_regle(f, "en-tête", "titre manquant (title)")
    }
    if (is.null(n$date) || !est_date_valide(n$date)) {
      arreter_regle(f, "en-tête", "date manquante ou invalide (date, au format AAAA-MM-JJ)")
    }
    if (!is.null(n$resume) && !(is.character(n$resume) && length(n$resume) == 1)) {
      arreter_regle(f, "en-tête", "sous-titre invalide (subtitle)")
    }
    if (any(grepl("intern", c(n$titre, n$resume), ignore.case = TRUE))) {
      arreter_regle(f, "en-tête", MESSAGE_CONFIDENTIALITE)
    }
  }
  # idempotence.md et idempotence.qmd donneraient la même page
  noms <- tools::file_path_sans_ext(vapply(notions, function(n) n$fichier, character(1)))
  if (anyDuplicated(noms) > 0) {
    arreter_regle(sprintf("notions/%s", notions[[anyDuplicated(noms)]]$fichier), "nom du fichier",
                  "une autre notion porte déjà ce nom")
  }
}

# ── Dépôts (depots.yml et dossier depots/) ───────────────────────────────────

ICONES_DEPOTS <- c("langage", "decision", "api", "deploiement", "hebergement")
MOTIF_DEPOT <- "^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$"
# La page des dépôts repérés en veille, rangée après les collections : son
# identifiant ne peut pas servir à une collection.
ID_REPERES <- "veille"
TITRE_REPERES <- "Repérés en veille"

texte_rempli <- function(x) is.character(x) && length(x) == 1 && nzchar(trimws(x))

# Une collection reprend la liste d'un article, cité comme source ; chaque dépôt
# a son adresse GitHub et trois textes : ce que c'est, en quoi il m'est utile, ce
# que j'en retiens. Chaque collection a sa page, depots/<id>.qmd, au même titre,
# rangée par son champ order au rang de la collection dans le fichier. Seule
# autre page du dossier : celle des dépôts repérés en veille, après les collections.
valider_depots <- function(dep) {
  f <- "depots.yml"
  ids <- character()
  for (i in seq_along(dep$collections)) {
    col <- dep$collections[[i]]
    ou <- sprintf("collection '%s'", ou_sinon(col$id, i))
    if (!texte_rempli(col$id) || !grepl(MOTIF_ID, col$id)) {
      arreter_regle(f, ou, "identifiant manquant ou invalide (minuscules, chiffres et tirets)")
    }
    if (identical(col$id, ID_REPERES)) {
      arreter_regle(f, ou, sprintf("identifiant réservé à la page « %s »", TITRE_REPERES))
    }
    if (col$id %in% ids) arreter_regle(f, ou, "identifiant en double")
    ids <- c(ids, col$id)
    for (champ in c("titre", "sous_titre", "resume")) {
      if (!texte_rempli(col[[champ]])) arreter_regle(f, ou, sprintf("%s manquant", champ))
    }
    if (!un_parmi(col$couleur, COULEURS_THEMES)) {
      arreter_regle(f, ou, sprintf("couleur hors palette (%s)", paste(COULEURS_THEMES, collapse = ", ")))
    }
    if (!un_parmi(col$icone, ICONES_DEPOTS)) {
      arreter_regle(f, ou, sprintf("icône hors liste (%s)", paste(ICONES_DEPOTS, collapse = ", ")))
    }
    src <- col$source
    if (!is.list(src) || !texte_rempli(src$titre) || !texte_rempli(src$auteur) || !texte_rempli(src$site)) {
      arreter_regle(f, ou, "source incomplète : titre, auteur et site")
    }
    if (!est_url_publique(src$url) || !is.null(defaut_adresse(src$url))) {
      arreter_regle(f, ou, "adresse de la source : https, publique et d'origine")
    }
    if (is.null(src$date) || !est_date_valide(src$date)) {
      arreter_regle(f, ou, "date de la source manquante ou invalide (AAAA-MM-JJ)")
    }
    if (!is.list(col$depots) || length(col$depots) == 0) arreter_regle(f, ou, "aucun dépôt")
    noms <- character()
    for (j in seq_along(col$depots)) {
      dp <- col$depots[[j]]
      ou_d <- sprintf("%s, dépôt %d", ou, j)
      if (!texte_rempli(dp$nom) || !grepl(MOTIF_DEPOT, dp$nom)) {
        arreter_regle(f, ou_d, "nom invalide (propriétaire/dépôt)")
      }
      if (!identical(dp$url, paste0("https://github.com/", dp$nom))) {
        arreter_regle(f, ou_d, sprintf("adresse attendue : https://github.com/%s", dp$nom))
      }
      if (tolower(dp$nom) %in% tolower(noms)) arreter_regle(f, ou_d, "dépôt en double dans la collection")
      noms <- c(noms, dp$nom)
      for (champ in c("titre", "utile", "retenir")) {
        if (!texte_rempli(dp[[champ]])) arreter_regle(f, ou_d, sprintf("%s manquant", champ))
      }
      if (!is.null(dp$mots_cles) && !all(vapply(dp$mots_cles, texte_rempli, logical(1)))) {
        arreter_regle(f, ou_d, "mots-clés invalides")
      }
    }
    textes <- c(col$titre, col$sous_titre, col$resume, unlist(lapply(col$depots, function(dp) {
      c(dp$titre, dp$utile, dp$retenir, unlist(dp$mots_cles))
    })))
    if (any(grepl("intern", textes, ignore.case = TRUE))) arreter_regle(f, ou, MESSAGE_CONFIDENTIALITE)
  }
  fichiers <- vapply(dep$pages, function(p) p$fichier, character(1))
  for (i in seq_along(dep$collections)) {
    col <- dep$collections[[i]]
    page <- paste0(col$id, ".qmd")
    k <- match(page, fichiers)
    if (is.na(k)) arreter_regle(f, sprintf("collection '%s'", col$id), sprintf("page introuvable : depots/%s", page))
    p <- dep$pages[[k]]
    if (!identical(p$titre, col$titre)) {
      arreter_regle(paste0("depots/", page), "en-tête", sprintf("le titre doit être « %s », comme dans depots.yml", col$titre))
    }
    if (!identical(suppressWarnings(as.integer(p$ordre)), i)) {
      arreter_regle(paste0("depots/", page), "en-tête", sprintf("order doit valoir %d, le rang de la collection dans depots.yml", i))
    }
  }
  # la page des dépôts repérés en veille : son titre, et un rang après toutes les collections
  page_reperes <- paste0(ID_REPERES, ".qmd")
  k <- match(page_reperes, fichiers)
  if (!is.na(k)) {
    p <- dep$pages[[k]]
    chemin <- paste0("depots/", page_reperes)
    if (!identical(p$titre, TITRE_REPERES)) {
      arreter_regle(chemin, "en-tête", sprintf("le titre doit être « %s »", TITRE_REPERES))
    }
    ordre <- suppressWarnings(as.integer(p$ordre))
    if (length(ordre) != 1 || is.na(ordre) || ordre <= length(dep$collections)) {
      arreter_regle(chemin, "en-tête", sprintf(
        "order doit dépasser %d, le nombre de collections : la page vient après elles", length(dep$collections)
      ))
    }
  }
  orphelines <- setdiff(fichiers, c(paste0(ids, ".qmd"), page_reperes))
  if (length(orphelines) > 0) {
    arreter_regle(paste0("depots/", orphelines[[1]]), "page", "aucune collection de depots.yml ne lui correspond")
  }
}

# Les fiches de veille renvoient les dépôts qu'aucune collection ne présente à
# la page des dépôts repérés : elle doit exister dès qu'il y en a un.
valider_reperes <- function(veille, dep) {
  hors <- character()
  for (l in veille$liens) {
    for (dp in depots_du_lien(l)) {
      if (is.null(collection_du_depot(dep$collections, dp$nom))) hors <- c(hors, dp$nom)
    }
  }
  fichiers <- vapply(dep$pages, function(p) p$fichier, character(1))
  if (length(hors) > 0 && !(paste0(ID_REPERES, ".qmd") %in% fichiers)) {
    arreter_regle("veille.yml", sprintf("dépôt %s", hors[[1]]), sprintf(
      "un dépôt hors collection demande la page depots/%s.qmd (« %s »)", ID_REPERES, TITRE_REPERES
    ))
  }
}

# ── Veille (veille.yml) ──────────────────────────────────────────────────────

TYPES_LIENS <- c(
  "article", "article scientifique", "documentation", "tutoriel", "cours",
  "outil", "dépôt", "vidéo", "podcast", "discussion"
)
LANGUES_LIENS <- c("fr", "en")
COULEURS_THEMES <- c("bleu", "orange", "vert", "violet", "gris")
# Suffixes réservés aux réseaux privés : un lien public n'y mène jamais.
SUFFIXES_PRIVES <- c("local", "lan", "internal", "intranet", "corp", "home", "localhost")

# Hôte d'une adresse https://hôte/chemin, en minuscules.
hote_url <- function(url) tolower(sub("^https://([^/:?#]+).*$", "\\1", url))

# Vrai si l'adresse est en https et mène à un hôte public désigné par son nom :
# ni adresse IP, ni nom de réseau privé.
est_url_publique <- function(url) {
  if (!is.character(url) || length(url) != 1 || !grepl("^https://\\S+$", url, perl = TRUE)) return(FALSE)
  hote <- hote_url(url)
  grepl("^([a-z0-9-]+\\.)+(xn--[a-z0-9-]+|[a-z]{2,})$", hote) &&
    !(sub("^.*\\.", "", hote) %in% SUFFIXES_PRIVES)
}

# Deux adresses qui ne diffèrent que par l'ancre ou la barre finale sont le même lien.
cle_url <- function(url) tolower(sub("/+$", "", sub("#.*$", "", url)))

# Ancre d'une fiche sur la page Veille, tirée de son adresse :
# https://github.com/xzx34/PaperDraw donne lien-github-com-xzx34-paperdraw.
ancre_lien <- function(url) {
  x <- gsub("[^a-z0-9]+", "-", tolower(sub("^https://(www\\.)?", "", url)))
  paste0("lien-", gsub("^-+|-+$", "", x))
}

# ── Dépôts GitHub présentés par la veille ────────────────────────────────────

# Une fiche dont l'adresse est la page d'un dépôt GitHub présente ce dépôt. Une
# fiche peut aussi en présenter plusieurs, avec son champ depots : pour chacun,
# son nom (propriétaire/dépôt) et ce qu'il est (quoi).
MOTIF_URL_GITHUB <- "^https://github\\.com/([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)/?$"
# Pages de GitHub qui ont la forme d'un dépôt sans en être un.
PAGES_GITHUB <- c(
  "about", "apps", "collections", "customer-stories", "enterprise", "events",
  "features", "marketplace", "orgs", "pricing", "readme", "resources",
  "security", "settings", "solutions", "sponsors", "topics", "trending"
)

# Nom propriétaire/dépôt de l'adresse d'un dépôt GitHub, ou NULL.
depot_de_url <- function(url) {
  if (!is.character(url) || length(url) != 1 || !grepl(MOTIF_URL_GITHUB, url)) return(NULL)
  nom <- sub(MOTIF_URL_GITHUB, "\\1", url)
  if (tolower(sub("/.*$", "", nom)) %in% PAGES_GITHUB) NULL else nom
}

# Les dépôts qu'une fiche présente : son champ depots, sinon le dépôt de son adresse.
depots_du_lien <- function(l) {
  if (!is.null(l$depots)) return(l$depots)
  nom <- depot_de_url(l$url)
  if (is.null(nom)) list() else list(list(nom = nom))
}

# Collection de depots.yml qui présente un dépôt (sans tenir compte de la casse), ou NULL.
collection_du_depot <- function(collections, nom) {
  for (col in collections) {
    for (dp in col$depots) if (identical(tolower(dp$nom), tolower(nom))) return(col)
  }
  NULL
}

# Une fiche donne l'adresse d'origine du lien. Un lien copié depuis une
# messagerie passe souvent par une redirection (google.com/url?q=…, liens
# « protégés » d'un webmail) qui peut contenir l'adresse du destinataire ; un
# lien raccourci cache sa destination (et la fiche afficherait le nom du
# raccourcisseur) ; un paramètre de suivi dit d'où vient le clic.
RACCOURCISSEURS <- c(
  "bit.ly", "t.co", "lnkd.in", "tinyurl.com", "goo.gl", "ow.ly", "buff.ly",
  "is.gd", "rebrand.ly", "cutt.ly", "youtu.be"
)
# si : l'identifiant de partage de YouTube et de Spotify, propre à chaque partage.
MOTIF_SUIVI <- "^(utm_[a-z_]+|fbclid|gclid|dclid|msclkid|mc_cid|mc_eid|igshid|_hsenc|_hsmi|mkt_tok|si)$"

# Paramètres de la requête (« nom=valeur »), sans l'ancre.
parametres_url <- function(url) {
  requete <- sub("^[^?#]*\\??([^#]*).*$", "\\1", url)
  if (nzchar(requete)) strsplit(requete, "&", fixed = TRUE)[[1]] else character()
}

# Adresse cachée dans un paramètre d'un lien de redirection, ou NULL.
adresse_enveloppee <- function(url) {
  valeurs <- sub("^[^=]*=?", "", parametres_url(url))
  cible <- valeurs[grepl("^https?(://|%3a%2f%2f)", valeurs, ignore.case = TRUE)]
  if (length(cible) == 0) return(NULL)
  tryCatch(utils::URLdecode(cible[[1]]), error = function(e) cible[[1]])
}

# Ce qui empêche l'adresse d'être celle d'origine, ou NULL si elle l'est.
defaut_adresse <- function(url) {
  if (sub("^www\\.", "", hote_url(url)) %in% RACCOURCISSEURS) {
    return("lien raccourci : donner l'adresse d'origine")
  }
  origine <- adresse_enveloppee(url)
  if (!is.null(origine)) {
    return(sprintf("lien de redirection : donner l'adresse d'origine (%s)", origine))
  }
  noms <- unique(tolower(sub("=.*$", "", parametres_url(url))))
  suivi <- noms[grepl(MOTIF_SUIVI, noms)]
  if (length(suivi) > 0) {
    return(sprintf("paramètre de suivi à retirer (%s)", paste(suivi, collapse = ", ")))
  }
  NULL
}

un_parmi <- function(x, autorises) identical(length(x), 1L) && x %in% autorises

valider_veille <- function(v) {
  f <- "veille.yml"
  ids <- character()
  for (t in v$themes) {
    ou <- sprintf("thème '%s'", ou_sinon(t$id, "?"))
    if (!is.character(t$id) || !grepl(MOTIF_ID, t$id)) arreter_regle(f, ou, "identifiant invalide")
    if (t$id %in% ids) arreter_regle(f, ou, "identifiant en double")
    ids <- c(ids, t$id)
    if (!is.character(t$titre) || !nzchar(t$titre)) arreter_regle(f, ou, "titre manquant")
    if (!is.null(t$couleur) && !un_parmi(t$couleur, COULEURS_THEMES)) {
      arreter_regle(f, ou, sprintf("couleur hors palette (%s)", paste(COULEURS_THEMES, collapse = ", ")))
    }
    if (any(grepl("intern", c(t$titre, t$description), ignore.case = TRUE))) {
      arreter_regle(f, ou, MESSAGE_CONFIDENTIALITE)
    }
  }

  vus <- character()
  ancres <- character()
  depots_vus <- character()
  for (l in v$liens) {
    ou <- sprintf("lien '%s'", ou_sinon(l$url, "?"))
    if (!est_url_publique(l$url)) arreter_regle(f, ou, "adresse https publique attendue")
    defaut <- defaut_adresse(l$url)
    if (!is.null(defaut)) arreter_regle(f, ou, defaut)
    if (cle_url(l$url) %in% vus) arreter_regle(f, ou, "lien déjà présent")
    vus <- c(vus, cle_url(l$url))
    # l'ancre de la fiche vient de son adresse : deux adresses ne doivent pas donner la même
    if (ancre_lien(l$url) %in% ancres) arreter_regle(f, ou, "deux adresses donnent la même ancre de fiche")
    ancres <- c(ancres, ancre_lien(l$url))
    if (!is.null(l$depots)) {
      if (!is.list(l$depots) || length(l$depots) == 0) {
        arreter_regle(f, ou, "depots : une liste de dépôts, chacun avec nom et quoi")
      }
      for (dp in l$depots) {
        if (!is.list(dp) || !texte_rempli(dp$nom) || !grepl(MOTIF_DEPOT, dp$nom)) {
          arreter_regle(f, ou, "depots : nom invalide (propriétaire/dépôt)")
        }
        if (!texte_rempli(dp$quoi)) arreter_regle(f, ou, sprintf("depots : quoi manquant pour %s", dp$nom))
      }
      propre <- depot_de_url(l$url)
      noms <- tolower(vapply(l$depots, function(dp) dp$nom, character(1)))
      if (!is.null(propre) && !(tolower(propre) %in% noms)) {
        arreter_regle(f, ou, sprintf("depots : la fiche mène au dépôt %s, qui doit figurer dans la liste", propre))
      }
    }
    # un dépôt n'est présenté qu'une fois dans toute la veille
    for (dp in depots_du_lien(l)) {
      if (tolower(dp$nom) %in% depots_vus) {
        arreter_regle(f, ou, sprintf("dépôt %s déjà présenté dans la veille", dp$nom))
      }
      depots_vus <- c(depots_vus, tolower(dp$nom))
    }
    if (!is.character(l$titre) || !nzchar(l$titre)) arreter_regle(f, ou, "titre manquant")
    if (!un_parmi(l$theme, ids)) arreter_regle(f, ou, "thème inconnu")
    if (is.null(l$ajoute_le) || !est_date_valide(l$ajoute_le)) arreter_regle(f, ou, "date d'ajout invalide")
    if (!un_parmi(l$type, TYPES_LIENS)) {
      arreter_regle(f, ou, sprintf("type hors liste (%s)", paste(TYPES_LIENS, collapse = ", ")))
    }
    if (!un_parmi(l$langue, LANGUES_LIENS)) arreter_regle(f, ou, "langue : fr ou en")
    if (!is.character(l$resume) || !nzchar(l$resume)) arreter_regle(f, ou, "résumé manquant")
    quoi <- unlist(lapply(l$depots, function(dp) dp$quoi))
    if (any(grepl("intern", c(l$titre, l$resume, l$pourquoi, l$mots_cles, quoi), ignore.case = TRUE))) {
      arreter_regle(f, ou, MESSAGE_CONFIDENTIALITE)
    }
  }
}

# ── Suivi des concepts (concepts.csv) ───────────────────────────────────────

est_date_valide_ou_vide <- function(x) {
  ifelse(
    x == "",
    TRUE,
    grepl("^\\d{4}-\\d{2}-\\d{2}$", x) & !is.na(as.Date(x, format = "%Y-%m-%d"))
  )
}

valider_concepts <- function(concepts) {
  f <- "concepts.csv"
  for (colonne in c("vu_le", "pratique_le", "maitrise_le")) {
    invalides <- which(!est_date_valide_ou_vide(concepts[[colonne]]))
    if (length(invalides) > 0) {
      arreter_regle(f, sprintf("ligne %d", invalides[[1]] + 1L), sprintf("Date invalide dans '%s'", colonne))
    }
  }

  invalide_etape <- which(!(concepts$etape %in% paste0("J", 1:15)))
  if (length(invalide_etape) > 0) {
    arreter_regle(f, sprintf("ligne %d", invalide_etape[[1]] + 1L), "'etape' doit être entre J1 et J15")
  }

  for (i in seq_len(nrow(concepts))) {
    ou <- sprintf("ligne %d", i + 1L)
    vu <- concepts$vu_le[[i]]
    pratique <- concepts$pratique_le[[i]]
    maitrise <- concepts$maitrise_le[[i]]
    if (pratique != "" && vu == "") arreter_regle(f, ou, "Niveau 'pratique' interdit sans 'vu'")
    if (maitrise != "" && pratique == "") arreter_regle(f, ou, "Niveau 'maitrise' interdit sans 'pratique'")
    if (vu != "" && pratique != "" && as.Date(pratique) < as.Date(vu)) {
      arreter_regle(f, ou, "Dates non croissantes entre vu et pratique")
    }
    if (pratique != "" && maitrise != "" && as.Date(maitrise) < as.Date(pratique)) {
      arreter_regle(f, ou, "Dates non croissantes entre pratique et maitrise")
    }
  }
}

# ── Point d'entrée (appelé par la CI et à chaque rendu) ─────────────────────

valider_tout <- function(dossier = "data") {
  d <- lire_tout(dossier)
  valider_registre(d)
  valider_seances(d$seances, d$mesures)
  # le dossier cours/ est à côté du dossier des données
  valider_cours(d$seances, file.path(dirname(dossier), "cours"))
  valider_concepts(d$concepts)
  valider_veille(d$veille)
  valider_notions(d$notions)
  valider_depots(d$depots)
  valider_reperes(d$veille, d$depots)
  invisible(d)
}
