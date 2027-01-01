// Cours à onglets et figures animées.
//
// Sans ce script, rien ne manque : les volets se suivent et chaque figure
// montre toutes ses étapes. Avec lui, chaque onglet a son adresse, et les
// figures avancent au rythme du lecteur : lecture, pause, pas à pas.
//
// Une figure à étapes est une <figure data-film="etapes">. Sa liste .pas-textes
// donne une phrase par étape. Ses pièces disent à quelles étapes, comptées à
// partir de 1, elles changent d'état :
//   data-pas="3"      présente à l'étape 3 ;
//   data-lu="2 4-6"   lue à ce moment-là, aux étapes 2, 4, 5 et 6 ;
//   data-su="4-"      déjà connue, de l'étape 4 à la fin ;
//   data-actif="1"    au travail.
// data-valeurs="505 550 841" donne un nombre par étape : il s'écrit dans la
// pièce et se pose dans sa variable --v.
//
// Une <figure data-film="boucle"> tourne sans fin, comme un GIF.
(() => {
  "use strict";

  const calme = window.matchMedia("(prefers-reduced-motion: reduce)");
  const enFrancais = new Intl.NumberFormat("fr-FR").format;
  const nombre = (x) => enFrancais(x).replace("-", "\u2212"); // un vrai signe moins
  const borner = (x, bas, haut) => Math.min(haut, Math.max(bas, x));

  function creer(balise, attributs = {}, contenu = "") {
    const element = document.createElement(balise);
    for (const nom in attributs) element.setAttribute(nom, attributs[nom]);
    element.innerHTML = contenu;
    return element;
  }

  // « 54 s », « 2 min 19 s »
  function enClair(secondes) {
    const s = Math.round(secondes);
    if (s < 60) return `${s}\u00A0s`;
    return `${Math.floor(s / 60)}\u00A0min\u00A0${String(s % 60).padStart(2, "0")}\u00A0s`;
  }

  // ── Le lecteur ───────────────────────────────────────────────────────────

  // Un film a une fin et sait se dessiner à toute position entre 0 et cette
  // fin. S'il a une vitesse, il défile sans à-coups ; sinon, il avance d'un
  // pas après chaque attente.

  const TRACES = {
    lecture: '<path d="M5 3.2v9.6L13 8z"/>',
    pause: '<path d="M4.4 3.2h2.5v9.6H4.4zM9.1 3.2h2.5v9.6H9.1z"/>',
    rejouer: '<path class="est-trait" d="M12.6 6.2A5 5 0 1 0 13 8.6M12.9 3v3.4H9.5"/>',
    avant: '<path class="est-trait" d="M10 3.6 5.6 8l4.4 4.4"/>',
    apres: '<path class="est-trait" d="M6 3.6 10.4 8 6 12.4"/>',
  };
  const icone = (nom) => `<svg viewBox="0 0 16 16" aria-hidden="true">${TRACES[nom]}</svg>`;

  let enLecture = null; // une seule figure joue à la fois

  function lecteur(figure, film) {
    const commandes = creer("div", { class: "pas-commandes", role: "group", "aria-label": "Lecture de la figure" });
    const jouer = creer("button", { type: "button", class: "pas-jouer" });
    const reculer = creer("button", { type: "button", class: "pas-bouton", "aria-label": "Étape précédente" }, icone("avant"));
    const curseur = creer("input", { type: "range", class: "pas-curseur", min: 0, step: film.vitesse ? "any" : 1, "aria-label": "Avancement" });
    const avancer = creer("button", { type: "button", class: "pas-bouton", "aria-label": "Étape suivante" }, icone("apres"));
    const compte = creer("span", { class: "pas-compte", "aria-hidden": "true" });
    commandes.append(...(film.vitesse ? [jouer, curseur] : [jouer, reculer, curseur, avancer, compte]));
    figure.querySelector(".skill-carte").append(commandes);

    let position = film.depart;
    let annuler = null;

    function etiqueter() {
      const [nom, texte] = annuler ? ["pause", "Pause"] : position >= film.fin ? ["rejouer", "Rejouer"] : ["lecture", "Lecture"];
      if (jouer.dataset.nom === nom) return;
      jouer.dataset.nom = nom;
      jouer.innerHTML = `${icone(nom)}<span>${texte}</span>`;
    }

    function aller(cible) {
      const depart = position;
      position = borner(cible, 0, film.fin);
      film.dessiner(position, position > depart);
      curseur.max = film.fin;
      curseur.value = position;
      curseur.style.setProperty("--avance", film.fin ? position / film.fin : 1);
      curseur.setAttribute("aria-valuetext", film.dire(position));
      compte.textContent = film.compter(position);
      reculer.setAttribute("aria-disabled", position <= 0);
      avancer.setAttribute("aria-disabled", position >= film.fin);
      etiqueter();
    }

    function arreter() {
      if (annuler) annuler();
      annuler = null;
      if (enLecture === arreter) enLecture = null;
      etiqueter();
    }

    function defiler() {
      let dernier = performance.now();
      let image = requestAnimationFrame(function suivre(instant) {
        aller(position + (Math.max(0, instant - dernier) / 1000) * film.vitesse());
        dernier = instant;
        if (position >= film.fin) arreter();
        else image = requestAnimationFrame(suivre);
      });
      annuler = () => cancelAnimationFrame(image);
    }

    function passer(attente) {
      const minuteur = setTimeout(() => {
        aller(position + (film.vitesse ? film.fin / 6 : 1));
        if (position >= film.fin) arreter();
        else passer(film.vitesse ? 900 : film.attendre(position));
      }, attente);
      annuler = () => clearTimeout(minuteur);
    }

    function lancer() {
      if (enLecture) enLecture();
      if (position >= film.fin) aller(0);
      enLecture = arreter;
      if (film.vitesse && !calme.matches) defiler();
      else passer(500);
      etiqueter();
    }

    jouer.addEventListener("click", () => (annuler ? arreter() : lancer()));
    reculer.addEventListener("click", () => { arreter(); aller(position - 1); });
    avancer.addEventListener("click", () => { arreter(); aller(position + 1); });
    curseur.addEventListener("input", () => { arreter(); aller(Number(curseur.value)); });
    // une figure sortie de l'écran, ou dont l'onglet se ferme, se met en pause
    new IntersectionObserver((vues) => { if (!vues[vues.length - 1].isIntersecting) arreter(); }).observe(figure);
    // sur le papier, chaque figure en est à sa fin, sans mouvement en cours
    window.addEventListener("beforeprint", () => { arreter(); aller(film.fin); film.dessiner(film.fin, false); });

    figure.classList.add("est-prete");
    aller(position);
    return { aller, arreter };
  }

  // ── Les figures à étapes ─────────────────────────────────────────────────

  const ETATS = { pas: "est-la", lu: "est-lu", su: "est-su", actif: "est-actif" };

  // « 3 », « 2-5 », « 4- », « 1 6-8 » : les étapes d'un état
  function etapes(texte) {
    const plages = texte.trim().split(/\s+/).map((plage) => {
      const [de, a = de] = plage.split("-");
      return [Number(de), a === "" ? Infinity : Number(a)];
    });
    return (n) => plages.some(([de, a]) => n >= de && n <= a);
  }

  // Le nombre court vers sa nouvelle valeur au lieu de sauter.
  const courses = new WeakMap();
  function ecrireNombre(element, cible, avance) {
    const depart = Number(element.dataset.vu || cible);
    element.dataset.vu = cible;
    cancelAnimationFrame(courses.get(element));
    if (!avance || calme.matches || depart === cible) { element.textContent = nombre(cible); return; }
    const debut = performance.now();
    const fin = 10 ** (String(cible).split(".")[1] || "").length; // autant de décimales qu'à l'arrivée
    (function suivre(instant) {
      const part = borner((instant - debut) / 700, 0, 1);
      element.textContent = nombre(Math.round((depart + (cible - depart) * (1 - (1 - part) ** 3)) * fin) / fin);
      if (part < 1) courses.set(element, requestAnimationFrame(suivre));
    })(debut);
  }

  function filmEtapes(figure) {
    const tous = (selecteur) => [...figure.querySelectorAll(selecteur)];
    const textes = tous(".pas-textes > li");
    const pieces = Object.keys(ETATS).flatMap((etat) =>
      tous(`[data-${etat}]`).map((element) => ({ element, classe: ETATS[etat], quand: etapes(element.dataset[etat]) })));
    const valeurs = tous("[data-valeurs]").map((element) => ({
      element, ecrit: element.textContent.trim() !== "", suite: element.dataset.valeurs.trim().split(/\s+/).map(Number),
    }));
    // un lecteur d'écran dit la phrase de chaque nouvelle étape
    figure.querySelector(".pas-textes").setAttribute("aria-live", "polite");
    const mots = textes.map((texte) => texte.textContent.trim().split(/\s+/).length);

    return {
      fin: textes.length - 1,
      depart: 0,
      dessiner(n, avance) {
        for (const { element, classe, quand } of pieces) {
          const oui = quand(n + 1);
          if (classe === "est-la") element.classList.toggle("est-neuf", oui && avance && !element.classList.contains(classe));
          element.classList.toggle(classe, oui);
        }
        for (const { element, ecrit, suite } of valeurs) {
          const v = suite[Math.min(n, suite.length - 1)];
          element.style.setProperty("--v", v);
          if (ecrit) ecrireNombre(element, v, avance);
        }
        textes.forEach((texte, i) => texte.classList.toggle("est-la", i === n));
      },
      dire: (n) => `Étape ${n + 1} sur ${textes.length}`,
      compter: (n) => `${n + 1}\u202F/\u202F${textes.length}`,
      // le temps de lire la phrase, à quatre mots par seconde, et de regarder
      attendre: (n) => 1600 + 250 * mots[n],
    };
  }

  // ── Les courses ──────────────────────────────────────────────────────────

  // Des barres sur une même échelle, découvertes à la même allure. Elles se
  // mesurent en secondes, ou en tokens si la figure propose des vitesses.
  function filmCourse(figure) {
    const liste = figure.querySelector(".course-pistes");
    const horloge = figure.querySelector(".course-horloge");
    const choix = figure.querySelector(".pas-choix");
    const pistes = [...liste.children].map((piste) => ({
      piste, total: Number(piste.dataset.total), temps: piste.querySelector(".course-temps"),
    }));
    const allure = () => (choix ? Number(choix.querySelector(":checked").value) : 1);
    const fin = Math.max(...pistes.map(({ total }) => total));
    return {
      fin,
      depart: fin,
      choix,
      vitesse: () => allure() * Number(liste.dataset.acceleration),
      dessiner(t) {
        liste.style.setProperty("--t", t / Number(liste.dataset.echelle));
        for (const { piste, total, temps } of pistes) {
          piste.classList.toggle("est-arrivee", t >= total);
          temps.textContent = enClair(total / allure());
        }
        horloge.textContent = enClair(t / allure());
      },
      dire: (t) => enClair(t / allure()),
      compter: () => "", // le grand cadran suffit
    };
  }

  // ── La fenêtre qui se remplit ────────────────────────────────────────────

  // Une barre par tour. L'échange entier repart à chaque tour ; passé le
  // seuil, le harness le résume et n'en garde que la fin.
  function filmFenetre(figure) {
    const cadre = figure.querySelector(".fenetre-tours");
    const choix = figure.querySelector(".pas-choix");
    const [fenetre, tours, ajout, resume] = ["fenetre", "tours", "ajout", "resume"].map((nom) => Number(cadre.dataset[nom]));
    const barres = Array.from({ length: tours }, () => creer("i", {}, "<b></b><b></b><b></b>"));
    cadre.append(...barres);
    const ligne = figure.querySelector(".fenetre-seuil");
    const chiffres = Object.fromEntries([...figure.querySelectorAll("[data-chiffre]")].map((e) => [e.dataset.chiffre, e]));
    const phrase = figure.querySelector(".fenetre-phrase");
    let suite = [];

    // Déroule tous les tours pour le harness choisi.
    function calculer() {
      const { debut, seuil, garde, nom } = choix.querySelector(":checked").dataset;
      const [fixe, plafond, fin] = [debut, seuil || Infinity, garde || 0].map(Number);
      let reste = 0, deja = 0, resumes = 0, envoyes = 0, relus = 0;
      suite = [];
      for (let tour = 1; tour <= tours; tour++) {
        let nouveaux = ajout, coupe = 0;
        if (fixe + deja + reste + ajout > plafond) {
          coupe = fixe + deja + reste;
          reste = fin; deja = resume; resumes += 1;
          nouveaux = resume + fin + ajout;
        }
        if (tour === 1) nouveaux += fixe;
        reste += ajout;
        const total = fixe + deja + reste;
        envoyes += total; relus += nouveaux;
        suite.push({ tour, fixe, deja, reste, total, coupe, resumes, envoyes, relus, garde: fin, nom, deborde: total > fenetre });
        if (total > fenetre) break;
      }
      barres.forEach((barre, i) => {
        const { fixe: a = 0, deja: b = 0, reste: c = 0, deborde = false } = suite[i] || {};
        [a, b, c].forEach((v, k) => barre.children[k].style.setProperty("--v", v / fenetre));
        barre.classList.toggle("est-pleine", deborde);
      });
      ligne.hidden = plafond === Infinity;
      if (plafond !== Infinity) {
        ligne.style.setProperty("--v", plafond / fenetre);
        ligne.firstElementChild.textContent = `résumé à ${nombre(plafond)}`;
      }
      film.fin = suite.length - 1;
    }

    function raconter({ tour, total, coupe, garde, nom, deborde }) {
      if (deborde) return `<b>Tour ${tour}.</b> ${nombre(total)} tokens&nbsp;: la fenêtre déborde. Le moteur refuse la demande, et l’agent s’arrête là.`;
      if (coupe) return `<b>Tour ${tour}.</b> Le seuil est passé&nbsp;: ${nom} résume l’ancien et garde les ${nombre(garde)} derniers tokens. La fenêtre retombe de ${nombre(coupe)} à ${nombre(total)} tokens.`;
      return `<b>Tour ${tour}.</b> L’échange entier repart, ${nombre(total)} tokens, pour ${nombre(ajout)} tokens nouveaux.`;
    }

    const film = {
      fin: tours - 1,
      depart: tours - 1,
      choix,
      calculer,
      dessiner(n) {
        const etat = suite[n];
        barres.forEach((barre, i) => {
          barre.classList.toggle("est-la", i <= n);
          barre.classList.toggle("est-actif", i === n);
        });
        chiffres.fenetre.textContent = nombre(etat.total);
        chiffres.resumes.textContent = nombre(etat.resumes);
        chiffres.envoyes.textContent = nombre(etat.envoyes);
        chiffres.relus.textContent = nombre(etat.relus);
        phrase.innerHTML = raconter(etat);
      },
      dire: (n) => `Tour ${n + 1}, ${nombre(suite[n].total)} tokens`,
      compter: (n) => `tour\u00A0${n + 1}`,
      attendre: (n) => (suite[n].coupe ? 2600 : suite[n + 1] && suite[n + 1].coupe ? 700 : 150),
    };
    calculer();
    film.depart = film.fin;
    return film;
  }

  // ── Les scènes en boucle ─────────────────────────────────────────────────

  // Comme un GIF, une <figure data-film="boucle"> tourne toute seule : son
  // mouvement est écrit en CSS. Ce script ajoute ce qu'un GIF n'a pas : un
  // bouton qui arrête toutes les boucles de la page, une pause hors de l'écran,
  // et la même image fixe sur le papier que pour qui préfère sans mouvement.
  function boucler(figures) {
    let enBoucle = !calme.matches;
    const scenes = figures.map((figure) => {
      const place = figure.querySelector(".pas-commandes");
      const bouton = creer("button", { type: "button", class: place ? "pas-jouer" : "pas-bouton" });
      (place || figure).prepend(bouton);
      return { figure, bouton, entier: Boolean(place), visible: false };
    });
    const mouvements = () => figures.flatMap((figure) => figure.getAnimations({ subtree: true }));

    function mettre() {
      for (const { figure, bouton, entier, visible } of scenes) {
        figure.classList.toggle("est-lancee", enBoucle && visible);
        figure.classList.toggle("est-arretee", !(enBoucle && visible));
        const [nom, texte] = enBoucle ? ["pause", "Pause"] : ["lecture", "Lecture"];
        if (bouton.dataset.nom === nom) continue;
        bouton.dataset.nom = nom;
        bouton.innerHTML = icone(nom) + (entier ? `<span>${texte}</span>` : "");
        bouton.setAttribute("aria-label", enBoucle ? "Arrêter les animations" : "Lancer les animations");
      }
    }

    const vue = new IntersectionObserver((entrees) => {
      for (const { target, isIntersecting } of entrees) scenes.find(({ figure }) => figure === target).visible = isIntersecting;
      mettre();
    });
    for (const { figure, bouton } of scenes) {
      vue.observe(figure);
      bouton.addEventListener("click", () => { enBoucle = !enBoucle; mettre(); });
    }
    window.addEventListener("beforeprint", () => {
      for (const { figure } of scenes) { figure.classList.remove("est-lancee"); figure.classList.add("est-arretee"); }
      // la feuille de styles donne l'image fixe, comptée depuis le début : elle vaut
      // aussi pour les scènes des onglets fermés, qui ne naissent qu'à l'impression
      mouvements().forEach((mouvement) => { mouvement.currentTime = 0; });
    });
    window.addEventListener("afterprint", mettre);
    mettre();
  }

  boucler([...document.querySelectorAll('figure[data-film="boucle"]')]);

  const FILMS = { etapes: filmEtapes, course: filmCourse, fenetre: filmFenetre };

  document.querySelectorAll('figure[data-film]:not([data-film="boucle"])').forEach((figure) => {
    const film = FILMS[figure.dataset.film](figure);
    const { aller, arreter } = lecteur(figure, film);
    // changer de modèle ou de harness redessine la figure entière
    if (film.choix) film.choix.addEventListener("change", () => {
      arreter();
      if (film.calculer) film.calculer();
      aller(film.fin);
    });
  });

  // ── Les onglets ──────────────────────────────────────────────────────────

  const onglets = document.querySelector(".panel-tabset.fiche-onglets");
  const barre = onglets && onglets.querySelector(".nav-tabs");
  if (!barre) return;

  const liens = [...barre.querySelectorAll('[role="tab"]')];
  const volet = (lien) => document.querySelector(lien.dataset.bsTarget);
  const visee = () => document.getElementById(decodeURIComponent(window.location.hash.slice(1)));
  const montrer = (lien) => window.bootstrap.Tab.getOrCreateInstance(lien).show();
  const entete = document.getElementById("quarto-header");
  barre.classList.add("headroom-target"); // Quarto la cale sous l'en-tête, qu'il soit visible ou replié

  // Amène un élément en haut de l'écran, sous une marge. L'en-tête du site se
  // replie quand on descend, et revient quand on remonte : il faut sa place.
  // Tout en bas de la page, on ne descend plus : il faut sa place aussi.
  function defilerVers(element, marge = 0) {
    const haut = element.getBoundingClientRect().top - marge;
    const enBas = window.scrollY + window.innerHeight > document.documentElement.scrollHeight - 2;
    const place = (haut < 0 || enBas) && entete ? entete.offsetHeight : 0;
    window.scrollBy({ top: haut - place, behavior: calme.matches ? "auto" : "smooth" });
  }

  // L'en-tête ne se replie pas toujours comme prévu. Sans animation, par exemple,
  // le navigateur a fini de sauter avant que l'en-tête n'écoute. Une fois la page
  // immobile, on mesure donc ce qu'il reste à parcourir, et on le rattrape.
  let suivi = 0;
  function rattraper(reste, essais = 3) {
    const moi = ++suivi;
    let avant = "";
    let immobile = 0;
    const regarder = () => {
      if (moi !== suivi) return; // la personne a repris la main, ou suit un autre lien
      const ici = `${window.scrollY} ${barre.getBoundingClientRect().bottom}`;
      immobile = ici === avant ? immobile + 1 : 0;
      avant = ici;
      if (immobile < 8) { requestAnimationFrame(regarder); return; }
      const ecart = reste();
      if (!essais || (ecart > -4 && ecart < 40)) return;
      window.scrollBy({ top: ecart, behavior: calme.matches ? "auto" : "smooth" });
      rattraper(reste, essais - 1);
    };
    requestAnimationFrame(regarder);
  }
  for (const geste of ["wheel", "touchstart", "pointerdown", "keydown"]) {
    window.addEventListener(geste, () => { suivi += 1; }, { passive: true });
  }

  // Ouvre l'onglet qui contient cet élément, puis l'amène sous la barre. On vise
  // son titre : à l'arrivée par une adresse, Quarto décale le haut de la partie.
  const MARGE = 24;
  const haut = (element) => element.getBoundingClientRect().top;
  const bas = (element) => (element ? element.getBoundingClientRect().bottom : 0);
  function ouvrir(cible) {
    const lien = liens.find((l) => volet(l).contains(cible));
    montrer(lien);
    if (lien.hash === `#${cible.id}`) {
      defilerVers(onglets);
      rattraper(() => haut(onglets) - Math.max(0, bas(entete)));
      return;
    }
    const titre = cible.querySelector(":scope > :is(h2, h3, h4, h5)") || cible;
    defilerVers(titre, barre.offsetHeight + MARGE);
    rattraper(() => haut(titre) - bas(barre) - MARGE);
  }

  function lireAdresse() {
    const cible = visee();
    // après le défilement du navigateur, et la correction qu'y apporte Quarto
    if (cible && onglets.contains(cible)) requestAnimationFrame(() => ouvrir(cible));
    else if (!window.location.hash) montrer(liens[0]);
  }

  liens.forEach((lien) => {
    lien.href = `#${volet(lien).querySelector("section[id]").id}`; // sans adresse, un onglet échappe au clavier
    lien.addEventListener("shown.bs.tab", () => {
      // l'adresse suit l'onglet, sauf si elle mène déjà à l'une de ses parties
      const ici = window.location.hash ? visee() : volet(liens[0]);
      if (!volet(lien).contains(ici)) window.history.pushState(null, "", lien.hash);
      // sur un téléphone, la barre défile pour montrer l'onglet ouvert
      barre.scrollTo({ left: lien.offsetLeft - (barre.clientWidth - lien.offsetWidth) / 2, behavior: calme.matches ? "auto" : "smooth" });
    });
    // la barre est collée en haut : on ramène le début du nouveau volet
    lien.addEventListener("click", () => { if (onglets.getBoundingClientRect().top < 0) defilerVers(onglets); });
  });

  // En ligne, Quarto complète l'adresse de chaque lien : « #lots » devient
  // « https://…/page.html#lots ». On compare donc les pages, pas le texte du lien.
  const page = (adresse) => adresse.split("#")[0];
  document.addEventListener("click", (clic) => {
    if (clic.ctrlKey || clic.metaKey || clic.shiftKey) return; // ouvrir dans un autre onglet du navigateur reste permis
    const lien = clic.target.closest('main a[href*="#"]:not([role="tab"])');
    if (!lien || page(lien.href) !== page(window.location.href)) return;
    const cible = document.getElementById(decodeURIComponent(lien.hash.slice(1)));
    if (!cible || !onglets.contains(cible)) return;
    clic.preventDefault();
    window.history.pushState(null, "", lien.hash);
    ouvrir(cible);
  });

  window.addEventListener("popstate", lireAdresse);
  window.addEventListener("load", () => { if (window.location.hash) lireAdresse(); });
})();
