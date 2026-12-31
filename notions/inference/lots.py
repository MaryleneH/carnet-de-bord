"""Servir plusieurs demandes à la fois. Ni modèle ni carte graphique : on simule seulement le temps qui passe.
   python3 lots.py             huit demandes, quatre places : le planning de trois façons de faire
   python3 lots.py 2 300       deux demandes par seconde pendant 300 secondes : les attentes et le débit"""
import math, random, sys

# La durée d'un passage, en secondes : une part fixe, une part par token écrit, une part par token lu.
# Mesurées avec Qwen3-0.6B sur quatre cœurs. Remplacez-les par les vôtres.
FIXE, ECRIT, LU = 0.020, 0.0020, 0.0015

class Demande:
    def __init__(self, nom, arrivee, a_lire, a_ecrire):
        self.nom, self.arrivee, self.a_lire, self.a_ecrire, self.heures = nom, arrivee, a_lire, a_ecrire, []

    def finie(self):
        return len(self.heures) >= self.a_ecrire

def servir(demandes, facon, places, tranche=2048, patience=0.5, duree=lambda ecrits, lus: FIXE + ECRIT * ecrits + LU * lus):
    """Sert toutes les demandes. Rend, pour chaque passage, son heure de fin et le nom posé à chaque place."""
    t, file, lot, planning = 0.0, sorted(demandes, key=lambda d: d.arrivee), [None] * places, []
    while True:
        # 1. QUI SORT ? En continu, une demande finie libère sa place aussitôt. Sinon, elle attend les autres.
        if facon == "continu" or all(d is None or d.finie() for d in lot):
            lot = [None if d is None or d.finie() else d for d in lot]
        # 2. QUI ENTRE ? En continu, dès qu'une place est libre. Sinon, quand le lot précédent est fini.
        pretes = [d for d in file if d.arrivee <= t]
        if facon != "continu" and pretes:
            complet = len(pretes) >= places or len(pretes) == len(file)
            assez_attendu = facon == "dynamique" and t >= pretes[0].arrivee + patience
            if any(lot) or not (complet or assez_attendu):
                pretes = []
        for i in range(places):
            if lot[i] is None and pretes:
                lot[i] = pretes.pop(0)
                file.remove(lot[i])
        if not any(lot):
            if not file:
                return planning
            # rien à faire : on attend la prochaine arrivée, ou la fin de la patience
            suites = [d.arrivee for d in file if d.arrivee > t] + ([file[0].arrivee + patience] if facon == "dynamique" else [])
            t = min(s for s in suites if s > t)
            continue
        # 3. UN PASSAGE. Un token pour chaque demande déjà lue, et au plus « tranche » tokens de question.
        ecrivent, lus, reste = [d for d in lot if d and d.a_lire == 0], 0, tranche
        for d in lot:
            if d and d.a_lire > 0 and reste > 0:
                part = min(d.a_lire, reste)
                d.a_lire, reste, lus = d.a_lire - part, reste - part, lus + part
                if d.a_lire == 0:
                    ecrivent.append(d)                         # la fin de la lecture donne le premier token
        t += duree(len(ecrivent), lus)
        planning.append((t, ["." if d is None else "-" if d.finie() else d.nom for d in lot]))
        for d in ecrivent:
            if not d.finie():
                d.heures.append(t)

def rang(valeurs, p):
    v = sorted(valeurs)
    return v[max(0, math.ceil(p / 100 * len(v)) - 1)]

def huit():
    return [Demande(nom, 0, 0, n) for nom, n in zip("ABCDEFGH", (3, 9, 2, 5, 4, 7, 2, 3))]

def foule(rythme, duree, graine=1):
    hasard, t, demandes = random.Random(graine), 0.0, []
    while (t := t + hasard.expovariate(rythme)) < duree:
        demandes.append(Demande("x", t, hasard.randint(100, 600), hasard.randint(10, 120)))
    return demandes

if __name__ == "__main__":
    if len(sys.argv) == 1:
        for facon in ("statique", "continu"):
            planning = servir(huit(), facon, places=4)
            occupees = sum(nom.isalpha() for _, noms in planning for nom in noms)
            print(f"\n{facon} : {len(planning)} passages, {100 * occupees / len(planning) / 4:.0f} % des places au travail")
            for place in range(4):
                print("  place", place + 1, " ".join(noms[place] for _, noms in planning))
    else:
        rythme, duree = float(sys.argv[1]), float(sys.argv[2])
        print(f"{'façon':>10} {'premier token':>22} {'pause la plus longue':>22} {'tokens/s':>9}")
        for facon, tranche in (("statique", 2048), ("dynamique", 2048), ("continu", 2048), ("continu", 128)):
            demandes = foule(rythme, duree)
            fin = servir(demandes, facon, places=8, tranche=tranche)[-1][0]
            attentes = [d.heures[0] - d.arrivee for d in demandes]
            pauses = [max((b - a for a, b in zip(d.heures, d.heures[1:])), default=0) for d in demandes]
            nom = facon if tranche == 2048 else "+ tranches"
            print(f"{nom:>10} {rang(attentes, 50):8.2f} s, P99 {rang(attentes, 99):5.1f} s {rang(pauses, 50):8.2f} s, P99 {rang(pauses, 99):4.1f} s {sum(len(d.heures) for d in demandes) / fin:9.0f}")
