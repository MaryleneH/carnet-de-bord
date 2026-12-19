// Veille : recherche, filtres, classement et affichage des fiches.
// Sans JavaScript, la page reste une liste complète rangée par thème, toutes
// fiches ouvertes. Ce script affiche les outils et replie chaque fiche sur
// son titre et le début de son résumé ; un clic l'ouvre. L'état de la page
// (recherche, filtres, classement, affichage) vit dans son adresse : une
// recherche se partage et survit au rechargement.
(function () {
  "use strict";

  var racine = document.querySelector(".veille");
  if (!racine) return;
  function un(selecteur, dans) { return (dans || racine).querySelector(selecteur); }
  function tous(selecteur, dans) { return Array.prototype.slice.call((dans || racine).querySelectorAll(selecteur)); }

  var outils = un(".veille-outils");
  var liste = un(".veille-liste");
  var barre = un(".veille-barre");
  var champ = un("#veille-recherche");
  var effacer = un(".veille-effacer");
  var statut = un("#veille-statut");
  var actifs = un(".veille-actifs");
  var choixFormat = un("#veille-format");
  var choixLangue = un("#veille-langue");
  var affiner = un(".veille-affiner");
  var nombreAffiner = un(".veille-affiner-nombre");
  if (!outils || !liste || !barre || !champ || !statut || !actifs || !choixFormat || !choixLangue) return;

  var boutonsTheme = tous(".veille-filtre");
  var segmentsTri = tous(".veille-segment[data-tri]");
  var segmentsAffichage = tous(".veille-segment[data-affichage]");
  var sections = tous(".veille-theme");
  var fiches = tous(".veille-lien");
  var total = fiches.length;
  if (total === 0 || sections.length === 0) return;

  var DEFAUT = { q: "", theme: "tous", format: "tous", langue: "toutes", mot: "", tri: "theme", affichage: "apercus" };
  var CLES = ["q", "theme", "format", "langue", "mot", "tri", "affichage"];
  var AFFICHAGES = ["titres", "apercus", "fiches"];
  var etat = {};
  CLES.forEach(function (cle) { etat[cle] = DEFAUT[cle]; });
  var termes = [];
  var mouvementReduit = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // ── Texte ──────────────────────────────────────────────────────────────

  // Texte comparable : sans accents ni casse, apostrophes droites.
  function normaliser(texte) {
    return texte.normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[\u2018\u2019]/g, "'").toLowerCase();
  }

  // Le texte normalisé et, pour chacun de ses caractères, sa place dans le
  // texte d'origine : de quoi surligner exactement le passage trouvé.
  function indexer(texte) {
    var norme = normaliser(texte);
    if (norme.length === texte.length && !/[\u0300-\u036f]/.test(texte)) return { norme: norme, places: null };
    var places = [];
    norme = "";
    for (var i = 0; i < texte.length; i++) {
      var n = normaliser(texte.charAt(i));
      for (var k = 0; k < n.length; k++) { norme += n.charAt(k); places.push(i); }
    }
    return { norme: norme, places: places };
  }
  function place(index, p) { return index.places ? index.places[p] : p; }

  // Passages où paraît l'un des termes, triés et fusionnés : [début, fin[.
  function passages(index, mots) {
    var trouves = [];
    mots.forEach(function (t) {
      var depart = 0, pos;
      while ((pos = index.norme.indexOf(t, depart)) !== -1) {
        trouves.push([place(index, pos), place(index, pos + t.length - 1) + 1]);
        depart = pos + t.length;
      }
    });
    trouves.sort(function (a, b) { return a[0] - b[0]; });
    var fusion = [];
    trouves.forEach(function (p) {
      var dernier = fusion[fusion.length - 1];
      if (dernier && p[0] <= dernier[1]) dernier[1] = Math.max(dernier[1], p[1]);
      else fusion.push(p.slice());
    });
    return fusion;
  }

  function propre(texte) { return texte.replace(/\s+/g, " ").trim(); }

  // Le texte d'un élément, sans celui des éléments exclus (étiquettes).
  function texteSans(element, exclus) {
    var morceaux = [];
    var marcheur = document.createTreeWalker(element, NodeFilter.SHOW_TEXT);
    while (marcheur.nextNode()) {
      var noeud = marcheur.currentNode;
      if (!noeud.parentNode.closest(exclus)) morceaux.push(noeud.nodeValue);
    }
    return morceaux.join("");
  }

  // Un nombre ne se sépare pas, en fin de ligne, du mot qui le suit (comme le
  // fait filters/typo-fr.lua pour le texte de la page).
  function pluriel(n, mot) { return n + "\u00a0" + mot + (n > 1 ? "s" : ""); }
  function texteCompte(n, m) { return n === m ? pluriel(m, "lien") : n + "\u00a0sur " + m; }

  // ── Ce que l'on sait de chaque fiche ───────────────────────────────────

  var infos = new Map();
  var nomsMots = {};
  fiches.forEach(function (fiche, i) {
    var titre = un(".veille-titre-texte", fiche);
    var resume = un(".veille-resume", fiche);
    var pourquoi = un(".veille-pourquoi", fiche);
    var info = {
      section: fiche.parentNode,
      rang: parseInt(fiche.dataset.rang, 10) || i + 1,
      titre: titre ? propre(titre.textContent) : "",
      resume: resume ? propre(resume.textContent) : "",
      pourquoi: pourquoi ? propre(texteSans(pourquoi, ".veille-pourquoi-titre")) : "",
      mots: tous(".veille-mot", fiche).map(function (m) { return propre(m.textContent); }),
      cles: [],
      titreH3: un(".veille-titre", fiche),
      details: un(".veille-details", fiche),
      bouton: null,
      extrait: null,
      index: null
    };
    tous(".veille-mot-partage", fiche).forEach(function (m) {
      info.cles.push(m.dataset.mot);
      if (!nomsMots[m.dataset.mot]) nomsMots[m.dataset.mot] = propre(m.textContent);
    });
    var meta = [".veille-domaine", ".veille-type"].map(function (s) {
      var e = un(s, fiche);
      return e ? e.textContent : "";
    });
    info.normeTitre = normaliser(info.titre);
    info.texte = normaliser([info.titre].concat(meta, [info.resume, info.pourquoi], info.mots).join(" "));
    infos.set(fiche, info);
  });

  // Nombre de fiches de chaque thème, et du plus fourni (pour les barres).
  var totalSection = new Map();
  sections.forEach(function (s) {
    totalSection.set(s, fiches.filter(function (f) { return infos.get(f).section === s; }).length);
  });
  var plusGrandTheme = Math.max.apply(null, sections.map(function (s) { return totalSection.get(s); }));

  // ── Fiches repliables ──────────────────────────────────────────────────

  var CHEVRON = '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="m6.5 9.5 5.5 5.5 5.5-5.5"/></svg>';

  function ouvrir(fiche, ouverte) {
    var info = infos.get(fiche);
    fiche.classList.toggle("est-ouverte", ouverte);
    if (info.bouton) info.bouton.setAttribute("aria-expanded", String(ouverte));
  }

  fiches.forEach(function (fiche) {
    var info = infos.get(fiche);
    if (!info.details || !info.titreH3) return;
    var bouton = document.createElement("button");
    bouton.type = "button";
    bouton.className = "veille-deplier";
    bouton.setAttribute("aria-expanded", "false");
    bouton.setAttribute("aria-controls", info.details.id);
    bouton.setAttribute("aria-label", "Détails : " + info.titre);
    bouton.innerHTML = CHEVRON;
    info.titreH3.parentNode.insertBefore(bouton, info.titreH3.nextSibling);
    info.bouton = bouton;
    bouton.addEventListener("click", function () { ouvrir(fiche, !fiche.classList.contains("est-ouverte")); });
    // une fiche repliée s'ouvre d'un clic n'importe où, sauf sur un lien ou un bouton
    fiche.addEventListener("click", function (e) {
      if (fiche.classList.contains("est-ouverte")) return;
      if (e.target.closest("a, button, input, select, label")) return;
      if (window.getSelection && String(window.getSelection())) return;
      ouvrir(fiche, true);
    });
  });

  // ── Mots-clés partagés : des filtres ───────────────────────────────────

  tous(".veille-mot-partage").forEach(function (span) {
    var bouton = document.createElement("button");
    bouton.type = "button";
    bouton.className = span.className;
    bouton.dataset.mot = span.dataset.mot;
    bouton.setAttribute("aria-pressed", "false");
    bouton.appendChild(document.createTextNode(span.textContent));
    var cache = document.createElement("span");
    cache.className = "visually-hidden";
    cache.textContent = ", ";
    var nombre = document.createElement("span");
    nombre.className = "veille-mot-nombre";
    nombre.textContent = span.dataset.nombre;
    var unite = document.createElement("span");
    unite.className = "visually-hidden";
    unite.textContent = " liens";
    bouton.appendChild(cache);
    bouton.appendChild(nombre);
    bouton.appendChild(unite);
    bouton.title = "Voir les " + span.dataset.nombre + " liens qui portent ce mot-clé";
    span.parentNode.replaceChild(bouton, span);
    bouton.addEventListener("click", function () {
      etat.mot = etat.mot === bouton.dataset.mot ? "" : bouton.dataset.mot;
      appliquer();
      remonter();
    });
  });
  var boutonsMot = tous("button.veille-mot-partage");

  // ── Classement par date : un groupe par mois ───────────────────────────

  var parDate = document.createElement("div");
  parDate.className = "veille-par-date";
  parDate.hidden = true;
  sections[0].parentNode.insertBefore(parDate, sections[0]);
  var mois = [];
  var moisParCle = {};
  fiches.slice().sort(function (a, b) { return infos.get(a).rang - infos.get(b).rang; }).forEach(function (fiche) {
    var cle = (fiche.dataset.date || "").slice(0, 7);
    var m = moisParCle[cle];
    if (!m) {
      m = moisParCle[cle] = { fiches: [] };
      m.bloc = document.createElement("div");
      m.bloc.className = "veille-mois";
      m.bloc.id = "mois-" + cle;
      var titre = document.createElement("h2");
      titre.className = "veille-mois-titre";
      var nom = fiche.dataset.mois || cle;
      titre.appendChild(document.createTextNode(nom.charAt(0).toUpperCase() + nom.slice(1) + " "));
      m.compte = document.createElement("span");
      m.compte.className = "veille-compte";
      titre.appendChild(m.compte);
      m.bloc.appendChild(titre);
      parDate.appendChild(m.bloc);
      mois.push(m);
    }
    m.fiches.push(fiche);
  });
  var triEnPlace = "theme";

  function ranger() {
    if (etat.tri === triEnPlace) return;
    if (etat.tri === "date") {
      mois.forEach(function (m) { m.fiches.forEach(function (f) { m.bloc.appendChild(f); }); });
    } else {
      fiches.forEach(function (f) { infos.get(f).section.appendChild(f); });
    }
    triEnPlace = etat.tri;
  }

  // ── Aucun résultat ─────────────────────────────────────────────────────

  var vide = document.createElement("div");
  vide.className = "veille-vide";
  vide.hidden = true;
  var videTitre = document.createElement("p");
  videTitre.className = "veille-vide-titre";
  videTitre.textContent = "Aucun lien ne correspond";
  var videTexte = document.createElement("p");
  videTexte.className = "veille-vide-texte";
  videTexte.textContent = "Un autre mot, ou un filtre de moins, en fera peut-être apparaître.";
  var videBouton = document.createElement("button");
  videBouton.type = "button";
  videBouton.className = "veille-vide-bouton";
  videBouton.textContent = "Tout effacer";
  videBouton.addEventListener("click", toutEffacer);
  vide.appendChild(videTitre);
  vide.appendChild(videTexte);
  vide.appendChild(videBouton);
  parDate.parentNode.insertBefore(vide, parDate);

  // ── Filtrer ────────────────────────────────────────────────────────────

  // Une fiche répond-elle à tous les filtres, sauf peut-être à l'un d'eux ?
  // (Le nombre affiché près d'un filtre ignore ce filtre-là.)
  function correspond(fiche, sauf) {
    var info = infos.get(fiche), d = fiche.dataset;
    if (sauf !== "theme" && etat.theme !== "tous" && d.theme !== etat.theme) return false;
    if (sauf !== "format" && etat.format !== "tous" && d.format !== etat.format) return false;
    if (sauf !== "langue" && etat.langue !== "toutes" && d.langue !== etat.langue) return false;
    if (sauf !== "mot" && etat.mot && info.cles.indexOf(etat.mot) === -1) return false;
    for (var i = 0; i < termes.length; i++) if (info.texte.indexOf(termes[i]) === -1) return false;
    return true;
  }

  function filtreActif() {
    return Boolean(termes.length || etat.theme !== "tous" || etat.format !== "tous" || etat.langue !== "toutes" || etat.mot);
  }

  function compter() {
    var parTheme = {}, parFormat = {}, parLangue = {};
    var nTheme = 0, nFormat = 0, nLangue = 0;
    fiches.forEach(function (f) {
      var d = f.dataset;
      if (correspond(f, "theme")) { parTheme[d.theme] = (parTheme[d.theme] || 0) + 1; nTheme++; }
      if (correspond(f, "format")) { parFormat[d.format] = (parFormat[d.format] || 0) + 1; nFormat++; }
      if (correspond(f, "langue")) { parLangue[d.langue] = (parLangue[d.langue] || 0) + 1; nLangue++; }
    });
    boutonsTheme.forEach(function (b) {
      var id = b.dataset.theme;
      var n = id === "tous" ? nTheme : (parTheme[id] || 0);
      var compte = un(".veille-filtre-compte", b);
      if (compte) compte.textContent = n;
      b.classList.toggle("est-vide", n === 0);
      var jauge = un(".veille-filtre-barre > span", b);
      if (jauge) jauge.style.width = (100 * n / plusGrandTheme).toFixed(1) + "%";
    });
    compterOptions(choixFormat, parFormat, nFormat, "tous");
    compterOptions(choixLangue, parLangue, nLangue, "toutes");
  }

  function compterOptions(choix, compte, n, valeurTous) {
    Array.prototype.forEach.call(choix.options, function (o) {
      var k = o.value === valeurTous ? n : (compte[o.value] || 0);
      o.textContent = (o.dataset.nom || o.value) + " (" + k + ")";
      o.disabled = k === 0 && o.value !== choix.value;
    });
  }

  // Titres de groupe : « 8 liens », ou « 3 sur 8 » quand un filtre en masque.
  function grouper() {
    var parDateVisible = etat.tri === "date";
    parDate.hidden = !parDateVisible;
    sections.forEach(function (s) {
      var n = tous(".veille-lien:not([hidden])", s).length;
      s.hidden = parDateVisible || n === 0;
      var compte = un(".veille-theme-titre .veille-compte", s);
      if (compte) compte.textContent = texteCompte(n, totalSection.get(s));
    });
    mois.forEach(function (m) {
      var n = m.fiches.filter(function (f) { return !f.hidden; }).length;
      m.bloc.hidden = n === 0;
      m.compte.textContent = texteCompte(n, m.fiches.length);
    });
  }

  // ── Extraits : pourquoi une fiche repliée répond à la recherche ────────

  var SOURCES = [["resume", "Résumé"], ["pourquoi", "Pourquoi je le garde"], ["mots", "Mots-clés"]];

  function indexDe(info) {
    if (!info.index) {
      info.index = {
        resume: indexer(info.resume),
        pourquoi: indexer(info.pourquoi),
        mots: indexer(info.mots.join(" · "))
      };
      info.textes = { resume: info.resume, pourquoi: info.pourquoi, mots: info.mots.join(" · ") };
    }
    return info.index;
  }

  function extraitDe(info) {
    var absents = termes.filter(function (t) { return info.normeTitre.indexOf(t) === -1; });
    if (absents.length === 0) return null;
    var index = indexDe(info);
    for (var s = 0; s < SOURCES.length; s++) {
      var cle = SOURCES[s][0], idx = index[cle], texte = info.textes[cle];
      var pos = -1, longueur = 0;
      absents.forEach(function (t) {
        var p = idx.norme.indexOf(t);
        if (p !== -1 && (pos === -1 || p < pos)) { pos = p; longueur = t.length; }
      });
      if (pos === -1) continue;
      var debut = place(idx, pos), fin = place(idx, pos + longueur - 1) + 1;
      var a = Math.max(0, debut - 60), b = Math.min(texte.length, fin + 130);
      if (a > 0) { var i = texte.indexOf(" ", a); if (i !== -1 && i < debut) a = i + 1; }
      if (b < texte.length) { var j = texte.lastIndexOf(" ", b); if (j > fin) b = j; }
      return {
        source: SOURCES[s][1],
        texte: (a > 0 ? "… " : "") + texte.slice(a, b) + (b < texte.length ? " …" : "")
      };
    }
    return null;
  }

  function remplirExtrait(p, extrait) {
    p.textContent = "";
    var source = document.createElement("span");
    source.className = "veille-extrait-source";
    source.textContent = extrait.source;
    p.appendChild(source);
    p.appendChild(document.createTextNode(" "));
    var texte = extrait.texte, curseur = 0;
    passages(indexer(texte), termes).forEach(function (iv) {
      if (iv[0] > curseur) p.appendChild(document.createTextNode(texte.slice(curseur, iv[0])));
      var marque = document.createElement("mark");
      marque.className = "veille-marque";
      marque.textContent = texte.slice(iv[0], iv[1]);
      p.appendChild(marque);
      curseur = iv[1];
    });
    if (curseur < texte.length) p.appendChild(document.createTextNode(texte.slice(curseur)));
  }

  function majExtraits() {
    fiches.forEach(function (fiche) {
      var info = infos.get(fiche);
      var extrait = termes.length && !fiche.hidden ? extraitDe(info) : null;
      fiche.classList.toggle("a-extrait", Boolean(extrait));
      if (!extrait) {
        if (info.extrait) info.extrait.hidden = true;
        return;
      }
      if (!info.extrait) {
        info.extrait = document.createElement("p");
        info.extrait.className = "veille-extrait";
        var apres = info.bouton || info.titreH3;
        apres.parentNode.insertBefore(info.extrait, apres.nextSibling);
      }
      remplirExtrait(info.extrait, extrait);
      info.extrait.hidden = false;
    });
  }

  // ── Surlignage des termes cherchés (CSS Custom Highlight API) ──────────

  var surlignage = null;
  if (window.CSS && CSS.highlights && typeof window.Highlight === "function") {
    surlignage = new window.Highlight();
    CSS.highlights.set("veille", surlignage);
  }
  var ZONES = ".veille-titre-texte, .veille-type, .veille-domaine, .veille-resume, .veille-pourquoi, .veille-mot";
  var HORS_ZONES = ".veille-pourquoi-titre, .veille-mot-nombre, .visually-hidden";
  var indexNoeuds = new WeakMap();

  function surligner() {
    if (!surlignage) return;
    surlignage.clear();
    if (termes.length === 0) return;
    fiches.forEach(function (fiche) {
      if (fiche.hidden) return;
      tous(ZONES, fiche).forEach(function (zone) {
        var marcheur = document.createTreeWalker(zone, NodeFilter.SHOW_TEXT);
        while (marcheur.nextNode()) {
          var noeud = marcheur.currentNode;
          if (noeud.parentNode.closest(HORS_ZONES)) continue;
          var connu = indexNoeuds.get(noeud);
          if (!connu || connu.valeur !== noeud.nodeValue) {
            connu = { valeur: noeud.nodeValue, index: indexer(noeud.nodeValue) };
            indexNoeuds.set(noeud, connu);
          }
          passages(connu.index, termes).forEach(function (iv) {
            var r = document.createRange();
            r.setStart(noeud, iv[0]);
            r.setEnd(noeud, iv[1]);
            surlignage.add(r);
          });
        }
      });
    });
  }

  // ── Outils : état des boutons, filtres actifs, nombre de liens ─────────

  var CROIX = '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M7 7l10 10M17 7 7 17"/></svg>';

  function nomTheme(id) {
    var b = boutonsTheme.filter(function (x) { return x.dataset.theme === id; })[0];
    var nom = b && un(".veille-filtre-nom", b);
    return nom ? nom.textContent : id;
  }
  function styleTheme(id) {
    var b = boutonsTheme.filter(function (x) { return x.dataset.theme === id; })[0];
    return b ? b.getAttribute("style") : null;
  }
  function nomOption(choix, valeur) {
    var o = Array.prototype.filter.call(choix.options, function (x) { return x.value === valeur; })[0];
    return o ? (o.dataset.nom || valeur) : valeur;
  }

  function majActifs() {
    var puces = [];
    if (termes.length) puces.push({ cle: "q", type: "Recherche", valeur: "« " + etat.q.trim() + " »" });
    if (etat.theme !== "tous") puces.push({ cle: "theme", type: "Thème", valeur: nomTheme(etat.theme), style: styleTheme(etat.theme) });
    if (etat.format !== "tous") puces.push({ cle: "format", type: "Format", valeur: nomOption(choixFormat, etat.format) });
    if (etat.langue !== "toutes") puces.push({ cle: "langue", type: "Langue", valeur: nomOption(choixLangue, etat.langue) });
    if (etat.mot) puces.push({ cle: "mot", type: "Mot-clé", valeur: nomsMots[etat.mot] || etat.mot });
    actifs.textContent = "";
    puces.forEach(function (p) {
      var b = document.createElement("button");
      b.type = "button";
      b.className = "veille-actif";
      if (p.style) { b.setAttribute("style", p.style); b.classList.add("veille-actif-theme"); }
      b.dataset.cle = p.cle;
      b.setAttribute("aria-label", "Retirer le filtre " + p.type + " : " + p.valeur);
      var type = document.createElement("span");
      type.className = "veille-actif-type";
      type.textContent = p.type;
      b.appendChild(type);
      b.appendChild(document.createTextNode(" " + p.valeur));
      b.insertAdjacentHTML("beforeend", CROIX);
      actifs.appendChild(b);
    });
    if (puces.length) {
      var tout = document.createElement("button");
      tout.type = "button";
      tout.className = "veille-tout-effacer";
      tout.textContent = "Tout effacer";
      actifs.appendChild(tout);
    }
    actifs.hidden = puces.length === 0;
  }

  function majOutils() {
    boutonsTheme.forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.theme === etat.theme)); });
    segmentsTri.forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.tri === etat.tri)); });
    segmentsAffichage.forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.affichage === etat.affichage)); });
    boutonsMot.forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.mot === etat.mot)); });
    if (choixFormat.value !== etat.format) choixFormat.value = etat.format;
    if (choixLangue.value !== etat.langue) choixLangue.value = etat.langue;
    if (champ.value !== etat.q) champ.value = etat.q;
    if (effacer) effacer.hidden = champ.value === "";
    racine.classList.toggle("veille-tri-date", etat.tri === "date");
    AFFICHAGES.forEach(function (a) { racine.classList.toggle("veille-vue-" + a, etat.affichage === a); });
    if (nombreAffiner) {
      var n = (etat.format !== "tous" ? 1 : 0) + (etat.langue !== "toutes" ? 1 : 0);
      nombreAffiner.textContent = n ? String(n) : "";
      nombreAffiner.hidden = n === 0;
    }
    majActifs();
  }

  var minuteurStatut = null;
  function majStatut(n, differe) {
    var texte = !filtreActif() ? pluriel(total, "lien")
      : n === 0 ? "Aucun lien sur " + total
      : pluriel(n, "lien") + " sur " + total;
    clearTimeout(minuteurStatut);
    // pendant la frappe, le nombre attend une courte pause : un lecteur
    // d'écran ne l'annonce qu'une fois
    if (differe) minuteurStatut = setTimeout(function () { statut.textContent = texte; }, 350);
    else statut.textContent = texte;
  }

  // ── Adresse de la page ─────────────────────────────────────────────────

  var minuteurAdresse = null;
  function versAdresse() {
    clearTimeout(minuteurAdresse);
    // Safari limite le nombre de remplacements d'adresse : on attend la fin de la frappe
    minuteurAdresse = setTimeout(function () {
      if (!window.history || !history.replaceState || !window.URLSearchParams) return;
      var p = new URLSearchParams(location.search);
      CLES.forEach(function (cle) {
        var v = cle === "q" ? etat.q.trim() : etat[cle];
        if (v && v !== DEFAUT[cle]) p.set(cle, v); else p.delete(cle);
      });
      var requete = p.toString();
      var adresse = location.pathname + (requete ? "?" + requete : "") + location.hash;
      if (adresse !== location.pathname + location.search + location.hash) history.replaceState(history.state, "", adresse);
    }, 300);
  }

  function optionExiste(choix, valeur) {
    return Array.prototype.some.call(choix.options, function (o) { return o.value === valeur; });
  }

  function depuisAdresse() {
    if (!window.URLSearchParams) return;
    var p = new URLSearchParams(location.search);
    var q = p.get("q");
    if (q) etat.q = q.slice(0, 200);
    var theme = p.get("theme");
    if (theme && boutonsTheme.some(function (b) { return b.dataset.theme === theme; })) etat.theme = theme;
    var format = p.get("format");
    if (format && optionExiste(choixFormat, format)) etat.format = format;
    var langue = p.get("langue");
    if (langue && optionExiste(choixLangue, langue)) etat.langue = langue;
    var mot = p.get("mot");
    if (mot && nomsMots[mot]) etat.mot = mot;
    var tri = p.get("tri");
    if (tri === "date" || tri === "theme") etat.tri = tri;
    var affichage = p.get("affichage");
    if (AFFICHAGES.indexOf(affichage) !== -1) etat.affichage = affichage;
  }

  // ── Tout appliquer ─────────────────────────────────────────────────────

  function appliquer(options) {
    options = options || {};
    termes = normaliser(etat.q).split(/\s+/).filter(Boolean);
    var visibles = 0;
    fiches.forEach(function (fiche) {
      var garde = correspond(fiche);
      fiche.hidden = !garde;
      if (garde) visibles++;
    });
    ranger();
    grouper();
    compter();
    majExtraits();
    surligner();
    majOutils();
    vide.hidden = visibles > 0;
    majStatut(visibles, options.differe);
    if (options.adresse !== false) versAdresse();
  }

  function defiler(element, instantane) {
    element.scrollIntoView({ block: "start", behavior: instantane || mouvementReduit ? "auto" : "smooth" });
  }

  // Après un changement, le haut de la liste revient à l'écran s'il en était sorti.
  function remonter() {
    if (liste.getBoundingClientRect().top < 0) defiler(liste, true);
  }

  function effacerFiltres() {
    etat.q = "";
    etat.theme = "tous";
    etat.format = "tous";
    etat.langue = "toutes";
    etat.mot = "";
  }

  function toutEffacer() {
    effacerFiltres();
    appliquer();
    boutonsTheme[0].focus({ preventScroll: true });
    remonter();
  }

  // Les fiches prennent l'état d'ouverture de l'affichage choisi.
  function ouvrirSelonAffichage() {
    fiches.forEach(function (f) { ouvrir(f, etat.affichage === "fiches"); });
  }

  // ── Écouteurs ──────────────────────────────────────────────────────────

  champ.addEventListener("input", function () {
    etat.q = champ.value;
    appliquer({ differe: true });
    remonter();
  });
  champ.addEventListener("keydown", function (e) {
    if (e.key === "Escape" && champ.value) {
      e.preventDefault();
      etat.q = "";
      appliquer();
    }
  });
  if (effacer) {
    effacer.addEventListener("click", function () {
      etat.q = "";
      appliquer();
      champ.focus();
    });
  }

  boutonsTheme.forEach(function (b) {
    b.addEventListener("click", function () {
      etat.theme = b.dataset.theme;
      appliquer();
      remonter();
    });
  });

  choixFormat.addEventListener("change", function () {
    etat.format = choixFormat.value;
    appliquer();
    remonter();
  });
  choixLangue.addEventListener("change", function () {
    etat.langue = choixLangue.value;
    appliquer();
    remonter();
  });

  segmentsTri.forEach(function (b) {
    b.addEventListener("click", function () {
      if (etat.tri === b.dataset.tri) return;
      etat.tri = b.dataset.tri;
      appliquer();
      remonter();
    });
  });
  segmentsAffichage.forEach(function (b) {
    b.addEventListener("click", function () {
      if (etat.affichage === b.dataset.affichage) return;
      etat.affichage = b.dataset.affichage;
      ouvrirSelonAffichage();
      appliquer();
      remonter();
    });
  });

  // une puce de filtre actif se retire d'un clic ; le focus passe à sa voisine
  actifs.addEventListener("click", function (e) {
    var cible = e.target.closest("button");
    if (!cible) return;
    if (cible.classList.contains("veille-tout-effacer")) { toutEffacer(); return; }
    var cle = cible.dataset.cle;
    if (!cle) return;
    var rang = tous("button", actifs).indexOf(cible);
    etat[cle] = DEFAUT[cle];
    appliquer();
    var restants = tous(".veille-actif", actifs);
    var suivant = restants[Math.min(rang, restants.length - 1)];
    if (suivant) suivant.focus();
    else boutonsTheme[0].focus({ preventScroll: true });
  });

  if (affiner) {
    affiner.addEventListener("click", function () {
      var ouvert = !racine.classList.contains("veille-reglages-ouverts");
      racine.classList.toggle("veille-reglages-ouverts", ouvert);
      affiner.setAttribute("aria-expanded", String(ouvert));
    });
  }

  // « / » mène à la recherche, où que l'on soit dans la page
  document.addEventListener("keydown", function (e) {
    if (e.key !== "/" || e.ctrlKey || e.metaKey || e.altKey || e.defaultPrevented) return;
    var t = e.target;
    if (t && (t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName))) return;
    e.preventDefault();
    champ.focus();
    champ.select();
  });

  // Une ancre vers une fiche (#lien-…) l'ouvre, au besoin en retirant les
  // filtres qui la masquent ; une ancre vers un thème (#theme-…) le choisit.
  function suivreAncre(instantane) {
    var id;
    try { id = decodeURIComponent(location.hash.slice(1)); } catch (err) { return; }
    if (!id) return;
    var cible = document.getElementById(id);
    if (!cible || !racine.contains(cible)) return;
    if (cible.classList.contains("veille-lien")) {
      if (cible.hidden) { effacerFiltres(); appliquer(); }
      ouvrir(cible, true);
      requestAnimationFrame(function () { defiler(cible, instantane); });
    } else if (cible.classList.contains("veille-theme") && cible.dataset.theme) {
      etat.theme = cible.dataset.theme;
      etat.tri = "theme";
      appliquer();
      requestAnimationFrame(function () { defiler(liste, instantane); });
    }
  }
  window.addEventListener("hashchange", function () { suivreAncre(false); });
  // la carte « à la une » ramène à sa fiche même si l'adresse la vise déjà
  // (hash, et non l'attribut href, que Quarto réécrit en adresse complète)
  var une = document.querySelector(".veille-une-lien");
  if (une) {
    une.addEventListener("click", function () {
      if (location.hash === une.hash) setTimeout(function () { suivreAncre(false); }, 0);
    });
  }

  // ── Mise en route ──────────────────────────────────────────────────────

  depuisAdresse();
  ouvrirSelonAffichage();
  outils.hidden = false;
  barre.hidden = false;
  if (affiner) affiner.hidden = false;
  racine.classList.add("veille-active");
  appliquer({ adresse: false });
  if (location.hash) suivreAncre(true);
})();
