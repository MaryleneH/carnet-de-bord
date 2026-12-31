"""Les essais du cours « Mémoire d'agent ». Il faut deux moteurs llama.cpp à l'écoute :

    llama-server -m Qwen3-Embedding-0.6B-Q8_0.gguf --embedding --pooling last --port 8090
    llama-server -m Qwen3-4B-Q4_K_M.gguf -c 8192 --jinja --port 8080

    python3 essais.py chercher | relier | graphe | dater | resumer | refaire
"""
import json
import pathlib
import random
import re
import sys
import time
import urllib.request

from memoire import Memoire
from notes import CHAINES, CODES, DETAILS, FAITS, SENS

RESULTATS = pathlib.Path(__file__).parent / "res"
JOUR = "2026-12-31"


def poster(port, chemin, corps):
    requete = urllib.request.Request(f"http://127.0.0.1:{port}{chemin}", json.dumps(corps).encode(), {"Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(requete, timeout=600))


def demander(messages, outils=None, longueur=400, grammaire=None):
    """Une réponse du modèle, sans réflexion préalable et à température 0. Une grammaire limite ce qu'il peut écrire."""
    corps = {"messages": messages, "temperature": 0, "max_tokens": longueur, "chat_template_kwargs": {"enable_thinking": False}}
    if outils:
        corps["tools"] = outils
    if grammaire:
        corps["grammar"] = grammaire
    r = poster(8080, "/v1/chat/completions", corps)
    return r["choices"][0]["message"], r["usage"]


def garder(nom, donnees):
    RESULTATS.mkdir(exist_ok=True)
    (RESULTATS / f"{nom}.json").write_text(json.dumps(donnees, ensure_ascii=False, indent=1), "utf-8")


# ── 1. Chercher : par les mots, par le sens, ou les deux ─────────────────

CONSIGNE = "Instruct: Given a question, retrieve the note that answers it\nQuery:"


def plonger(textes):
    vecteurs = []
    for i in range(0, len(textes), 16):
        vecteurs += [d["embedding"] for d in poster(8090, "/v1/embeddings", {"input": textes[i:i + 16]})["data"]]
    return vecteurs


def classer(notes, questions):
    """Quatre classements des notes pour chaque question : les mots, le sens, et deux fusions."""
    memoire = Memoire()
    for note in notes:
        memoire.noter("episode", note, JOUR)
    places, demandes = plonger(notes), plonger([CONSIGNE + q for q in questions])
    classements = []
    for question, demande in zip(questions, demandes):
        mots = [n["id"] - 1 for n in memoire.chercher(question, JOUR, len(notes))]
        tous = [n["id"] - 1 for n in memoire.chercher(question, JOUR, len(notes), vides=())]  # sans retirer les mots vides
        proche = [sum(a * b for a, b in zip(demande, place)) for place in places]
        sens = sorted(range(len(notes)), key=lambda i: -proche[i])
        def fusion(liste):  # par les rangs : chaque liste donne à une note 1 ÷ (60 + son rang)
            return sorted(range(len(notes)), key=lambda i: -(1 / (61 + sens.index(i)) + (1 / (61 + liste.index(i)) if i in liste else 0)))
        classements.append(dict(mots=mots, tous=tous, sens=sens, deux=fusion(mots), bruit=fusion(tous), proche=proche))
    return classements


def rang(classement, i):
    return classement.index(i) + 1 if i in classement else None


def chercher():
    notes = [n for n, _ in SENS + CODES] + [n for c in CHAINES for n in c["notes"]]
    questions = [q for _, q in SENS + CODES]
    lignes = []
    for i, c in enumerate(classer(notes, questions)):
        lignes.append(dict(question=questions[i], note=notes[i], genre="sens" if i < len(SENS) else "code",
                           **{m: rang(c[m], i) for m in ("mots", "tous", "sens", "deux", "bruit")},
                           premier={m: notes[c[m][0]] if c[m] else None for m in ("mots", "tous", "sens", "deux", "bruit")}))
    garder("chercher", lignes)
    for genre in ("sens", "code"):
        L = [x for x in lignes if x["genre"] == genre]
        for m in ("mots", "tous", "sens", "deux", "bruit"):
            print(genre, m, "| en tête :", sum(x[m] == 1 for x in L),
                  "| dans les trois premières :", sum((x[m] or 99) <= 3 for x in L), "/", len(L))


# ── 2. Relier : une réponse répartie sur trois notes ─────────────────────

OUTIL = [{"type": "function", "function": {
    "name": "chercher",
    "description": "Cherche dans les notes du jardin. Rend les trois notes qui partagent le plus de mots avec la demande.",
    "parameters": {"type": "object", "properties": {"mots": {"type": "string", "description": "quelques mots"}}, "required": ["mots"]}}}]


def nomme(reponse, pompe):
    """Juste si la réponse nomme la bonne pompe, et aucune autre."""
    return set(re.findall(r"\b[Pp]ompe ([A-Z])\b", reponse or "")) == {pompe}


def relier():
    notes = [n for n, _ in SENS + CODES] + [n for c in CHAINES for n in c["notes"]]
    classements = classer(notes, [c["question"] for c in CHAINES])
    memoire = Memoire()
    for note in notes:
        memoire.noter("episode", note, JOUR)
    lignes = []
    for chaine, c in zip(CHAINES, classements):
        ligne = dict(question=chaine["question"], rangs=[rang(c["sens"], notes.index(n)) for n in chaine["notes"]])
        for k in (3, 5, 10, len(notes)):  # la dernière fois, on ne cherche pas : toutes les notes, dans leur ordre
            texte = "\n".join("- " + notes[i] for i in (c["sens"][:k] if k < len(notes) else range(k)))
            m, _ = demander([{"role": "user", "content": f"Voici des notes :\n{texte}\n\n{chaine['question']} "
                              "Si les notes ne permettent pas de répondre, dis « je ne sais pas ». Réponds en une phrase."}])
            ligne[f"une-fois-{k}"] = dict(reponse=m["content"], juste=nomme(m["content"], chaine["pompe"]))
        fil, appels = [{"role": "user", "content": chaine["question"]
                        + " Cherche dans les notes, autant de fois qu'il le faut, puis réponds en une phrase."}], []
        for _ in range(8):
            m, _ = demander(fil, OUTIL)
            fil.append(m)
            if not m.get("tool_calls"):
                break
            for appel in m["tool_calls"]:
                mots = json.loads(appel["function"]["arguments"]).get("mots", "")
                appels.append(mots)
                fil.append({"role": "tool", "tool_call_id": appel["id"],
                            "content": "\n".join("- " + n["texte"] for n in memoire.chercher(mots, JOUR)) or "Aucune note."})
        ligne["plusieurs-fois"] = dict(recherches=appels, reponse=m["content"], juste=nomme(m["content"], chaine["pompe"]))
        lignes.append(ligne)
        print(ligne["rangs"], {k: v["juste"] for k, v in ligne.items() if isinstance(v, dict)}, appels, flush=True)
    garder("relier", lignes)
    for m in ("une-fois-3", "une-fois-5", "une-fois-10", f"une-fois-{len(notes)}", "plusieurs-fois"):
        print(m, sum(x[m]["juste"] for x in lignes), "/", len(lignes))


LIEN = '{"de": …, "lien": …, "vers": …}'
CONSIGNES = {
    "noms libres": f"Tire de cette phrase un seul lien entre deux choses, en JSON : {LIEN}. Noms sans article. Rien d'autre.\n\n",
    "noms exacts": """Tire de cette phrase un seul lien entre deux choses, en JSON. Recopie chaque nom en entier, avec son numéro ou sa lettre, sans article. Rien d'autre.

La vanne 4 alimente le bassin nord.
{"de": "vanne 4", "lien": "alimente", "vers": "bassin nord"}

""",
}


def graphe():
    """Les mêmes questions, avec un graphe : le modèle tire un lien de chaque note, puis un programme suit les liens."""
    resultats = []
    for consigne, texte in CONSIGNES.items():
        liens = {}
        for note in [n for c in CHAINES for n in c["notes"]]:
            m, _ = demander([{"role": "user", "content": texte + note}])
            try:
                t = json.loads(re.search(r"\{.*\}", m["content"], re.S)[0])
                liens[note] = (str(t["de"]).lower().strip(), t["lien"], str(t["vers"]).lower().strip())
            except (TypeError, ValueError, KeyError):
                liens[note] = None
        for articles in ("gardés", "retirés"):
            nom = lambda s: re.sub(r"^(les?|la|des?|du|une?) |^[ld]['’]", "", s) if articles == "retirés" else s
            suivre = {nom(t[0]): nom(t[2]) for t in liens.values() if t}
            chemins = []
            for chaine in CHAINES:
                chemin = [chaine["qui"].lower()]
                while chemin[-1] in suivre and len(chemin) < 6:
                    chemin.append(suivre[chemin[-1]])
                chemins.append(chemin)
            justes = sum(c[-1] == f"pompe {x['pompe']}".lower() for c, x in zip(chemins, CHAINES))
            resultats.append(dict(consigne=consigne, articles=articles, justes=justes, chemins=chemins, liens=liens))
            print(consigne, "| articles", articles, "|", justes, "/", len(CHAINES), flush=True)
    garder("graphe", resultats)


# ── 3. Dater : un fait change, faut-il écraser l'ancien ? ────────────────

def dater():
    hasard, lignes = random.Random(3), []
    autres = [n for n, _ in SENS]
    for numero, (avant, apres, q, q_passe, v1, v2, jour) in enumerate(FAITS):
        fr = "/".join(reversed(jour.split("-")))
        voisines = hasard.sample(autres, 5)
        manieres = {
            "l'ancienne d'abord": [avant, apres],
            "la nouvelle d'abord": [apres, avant],
            "écrasée": [apres],
            "datées": hasard.sample([f"[du 10/01/2026 au {fr}] {avant}", f"[depuis le {fr}] {apres}"], 2),
            "triées": None,  # le programme ne donne que la note vraie ce jour-là
        }
        for maniere, deux in manieres.items():
            for quand, question, bonne, autre in (("aujourd'hui", f"Nous sommes le 31/12/2026. Aujourd'hui, {q} ?", v2, v1),
                                                  ("en mars", f"Nous sommes le 31/12/2026. Le 15/03/2026, {q_passe} ?", v1, v2)):
                texte = "\n".join("- " + n for n in voisines[:3] + (deux or [apres if bonne == v2 else avant]) + voisines[3:])
                m, _ = demander([{"role": "user", "content": f"Voici les notes du jardin :\n{texte}\n\n{question} "
                                  "Si les notes ne permettent pas de le savoir, dis « je ne sais pas ». Réponds en une courte phrase."}], longueur=80)
                r = re.sub(r"\d\d/\d\d/\d{4}", "", m["content"])
                dit = lambda v: bool(re.search(rf"(?<!\d){re.escape(v)}(?!\d)", r, re.I))
                verdict = ("juste" if dit(bonne) and not dit(autre)
                           else "ne sait pas" if "ne sais pas" in r.lower() or "ne permettent pas" in r.lower()
                           else "les deux" if dit(bonne) and dit(autre)
                           else "faux")
                lignes.append(dict(fait=numero, maniere=maniere, quand=quand, reponse=m["content"], verdict=verdict))
        garder("dater", lignes)
    for maniere in manieres:
        for quand in ("aujourd'hui", "en mars"):
            L = [x["verdict"] for x in lignes if x["maniere"] == maniere and x["quand"] == quand]
            print(maniere, "|", quand, "|", {v: L.count(v) for v in ("juste", "les deux", "ne sait pas", "faux")})


# ── 4. Résumer : que reste-t-il de soixante messages ? ───────────────────

PERSONNES = ["Ana", "Luc", "Inès", "Zoé", "Malik", "Tom", "Lina", "Hugo", "Nora", "Sami", "Jade", "Mina"]
VILLES = ["Nantes", "Lorient", "Rennes", "Dijon", "Nancy", "Brest", "Limoges", "Metz"]
MOIS = ["janvier", "février", "mars", "avril", "mai", "juin"]
FACONS = {"cinq phrases": "Résume ces messages en cinq phrases au plus.",
          "quinze phrases": "Résume ces messages en quinze phrases au plus.",
          "liste": "Recopie chaque nom, numéro, date, heure ou mesure, avec ce qu'il désigne. Une ligne par détail, rien d'autre."}


def tirer_messages(graine):
    """Soixante messages sans rapport entre eux. Chacun a un sujet et un détail exact, unique."""
    h = random.Random(graine)
    tirer = lambda choix: iter(h.sample(choix, len(choix)))
    # les nombres de deux chiffres dépassent 31 : ils ne se confondent ni avec un jour, ni avec des minutes
    sacs = {"p": tirer(PERSONNES), "v": tirer(VILLES),
            "d": tirer([f"{j} {m}" for j in range(2, 29) for m in MOIS]),
            "h": tirer([f"{a} h {b:02d}" for a in range(8, 19) for b in range(1, 31)]),
            "2": tirer(range(32, 100)), "3": tirer(range(101, 1000)), "4": tirer(range(2101, 10000))}
    messages = []
    for phrase in h.sample(DETAILS, len(DETAILS)):
        detail = str(next(sacs[re.search(r"\{(.)\}", phrase)[1]]))
        messages.append(dict(texte=re.sub(r"\{.\}", detail, phrase).replace("*", ""),
                             sujet=re.search(r"\*(.+?)\*", phrase)[1], detail=detail))
    return messages


def present(detail, texte):
    nu = lambda s: re.sub(r"\s+", " ", re.sub(r"(\d) ?(?:h|:) ?(\d)", r"\1 h \2", s.lower()))
    return bool(re.search(rf"(?<!\w){re.escape(nu(detail))}(?!\w)", nu(texte)))


def evoque(sujet, texte):
    return bool(re.search(rf"(?<!\w){re.escape(sujet.lower().rstrip('s'))}", texte.lower()))


def noter_resume(messages, texte, lus=0, ecrits=0):
    return dict(texte=texte, mots=len(texte.split()), lus=lus, ecrits=ecrits,
                details=[i for i, m in enumerate(messages) if present(m["detail"], texte)],
                sujets=[i for i, m in enumerate(messages) if evoque(m["sujet"], texte)])


def resumer(combien=3):
    lignes = []
    for graine in range(combien):
        messages = tirer_messages(graine)
        ligne = dict(messages=messages, facons={}, soirs=[])
        lignes.append(ligne)
        fil = "Voici soixante messages reçus par un jardin botanique :\n" + "\n".join("- " + m["texte"] for m in messages) + "\n\n"
        for nom, consigne in FACONS.items():  # tout d'un coup
            m, u = demander([{"role": "user", "content": fil + consigne}], longueur=1800)
            ligne["facons"][nom] = noter_resume(messages, m["content"], u["prompt_tokens"], u["completion_tokens"])
        resume = ""
        for soir in range(5):  # douze messages par jour : chaque soir, le résumé remplace l'ancien
            ancien = f"Ton résumé jusqu'ici :\n{resume}\n\n" if resume else ""
            m, _ = demander([{"role": "user", "content": f"Tu tiens la mémoire d'un jardin botanique. {ancien}Les messages du jour :\n"
                              + "\n".join("- " + x["texte"] for x in messages[12 * soir:12 * soir + 12])
                              + "\n\nMets ton résumé à jour, en cinq phrases au plus. Il remplacera l'ancien et ces messages. "
                                "Donne le résumé, rien d'autre."}])
            resume = m["content"].strip()
            ligne["soirs"].append(noter_resume(messages[:12 * soir + 12], resume))
        garder("resumer", lignes)
        print(graine, {n: (len(f["details"]), len(f["sujets"]), f["mots"], f["lus"], f["ecrits"]) for n, f in ligne["facons"].items()},
              "| soir après soir :", [[sum(12 * j <= i < 12 * j + 12 for i in s["details"]) for j in range(k + 1)]
                                      for k, s in enumerate(ligne["soirs"])], flush=True)
    for nom in FACONS:
        print(nom, "| détails gardés :", sum(len(x["facons"][nom]["details"]) for x in lignes), "sur", 60 * len(lignes),
              "| sujets :", sum(len(x["facons"][nom]["sujets"]) for x in lignes))
    print("soir après soir | détails gardés le dernier soir :",
          sum(len(x["soirs"][-1]["details"]) for x in lignes), "sur", 60 * len(lignes))


# ── 5. Refaire : la première fois, puis les suivantes ────────────────────

ACTIONS = {
    "acquitter l'alarme": "l'alarme n'est pas acquittée",
    "fermer la vanne": "la vanne n'est pas fermée",
    "rincer le filtre": "le filtre n'est pas rincé",
    "ouvrir la vanne": "la vanne n'est pas ouverte",
    "amorcer la pompe": "la pompe n'est pas amorcée",
    "démarrer la pompe": "la pompe est arrêtée",
}


class Automate:
    """Il refuse un geste tant que le précédent n'a pas été fait, et dit seulement ce qui manque."""
    def __init__(self, ordre):
        self.ordre, self.faits = ordre, 0

    def agir(self, geste):
        rang_geste = self.ordre.index(geste)
        if rang_geste > self.faits:
            return f"Refusé : {ACTIONS[self.ordre[rang_geste - 1]]}."
        self.faits += 1
        return "Fait. L'eau coule." if self.faits == len(self.ordre) else "Fait."


def relancer(ordre, souvenir=""):
    """Le modèle écrit son plan, et la machine le suit. À chaque refus, il dit quel geste avancer. On compte les refus."""
    automate, gestes = Automate(ordre), []
    fil = [{"role": "system", "content": f"Tu relances l'arrosage d'un jardin. Il y a six gestes : {', '.join(ACTIONS)}. "
            "Leur ordre compte : l'automate refuse un geste tant que celui d'avant n'est pas fait."},
           {"role": "user", "content": souvenir + "L'arrosage de la serre s'est arrêté. "
            "Écris les six gestes, dans l'ordre où tu les feras. Un par ligne, rien d'autre."}]
    m, u = demander(fil, longueur=120)
    texte, lus = m["content"].lower(), u["prompt_tokens"]
    plan = sorted(ACTIONS, key=lambda g: texte.index(g) if g in texte else len(texte))  # un geste oublié va à la fin
    while plan and len(gestes) < 40:
        reponse = automate.agir(plan[0])
        gestes.append((plan[0], reponse))
        if reponse.startswith("Fait"):
            plan.pop(0)
            continue
        fil += [{"role": "assistant", "content": m["content"]},
                {"role": "user", "content": f"{plan[0]} : {reponse} Quel geste faut-il faire avant ?"}]
        # il répond par un des gestes qui restent, et rien d'autre
        m, u = demander(fil, longueur=20, grammaire="root ::= " + " | ".join(f'"{g}"' for g in plan[1:]))
        lus += u["prompt_tokens"]
        plan.remove(m["content"])
        plan.insert(0, m["content"])
    return dict(gestes=gestes, plan=texte, reussi=not plan, refus=sum(r.startswith("Refusé") for _, r in gestes), lus=lus)


def refaire():
    """La même panne : sans rien savoir, avec le journal, avec la méthode, puis avec une méthode périmée."""
    h, lignes = random.Random(5), []
    # dix ordres tirés au hasard, qui finissent tous par la pompe ; quand la machine change, deux gestes voisins échangent leur place
    ordres = [h.sample(list(ACTIONS)[:5], 5) + ["démarrer la pompe"] for _ in range(10)]
    for numero, ordre in enumerate(ordres):
        premiere = relancer(ordre)
        journal = "\n".join(f"{g} → {r}" for g, r in premiere["gestes"])
        methode = "\n".join(f"{i}. {g}" for i, g in enumerate(ordre, 1))
        change, i = ordre[:], h.randrange(len(ordre) - 2)
        change[i], change[i + 1] = change[i + 1], change[i]
        ligne = dict(ordre=ordre, change=change, premiere=premiere,
                     journal=relancer(ordre, f"La dernière fois, voici ce qui s'est passé :\n{journal}\n\n"),
                     methode=relancer(ordre, f"La méthode qui a marché la dernière fois :\n{methode}\n\n"),
                     perimee=relancer(change, f"La méthode qui a marché la dernière fois :\n{methode}\n\n"))
        lignes.append(ligne)
        garder("refaire", lignes)
        print(numero, {k: (len(v["gestes"]), v["refus"], v["reussi"]) for k, v in ligne.items() if isinstance(v, dict)}, flush=True)
    for k in ("premiere", "journal", "methode", "perimee"):
        print(k, "| gestes :", sum(len(x[k]["gestes"]) for x in lignes), "| refus :", sum(x[k]["refus"] for x in lignes),
              "| réussies :", sum(x[k]["reussi"] for x in lignes), "| tokens lus :", sum(x[k]["lus"] for x in lignes))


if __name__ == "__main__":
    debut = time.time()
    {"chercher": chercher, "relier": relier, "graphe": graphe, "dater": dater, "resumer": resumer, "refaire": refaire}[sys.argv[1]]()
    print(f"{time.time() - debut:.0f} s")
