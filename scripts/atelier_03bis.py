"""Atelier du carnet. Python 3, bibliothèque standard, aucun appel réseau.

Les identifiants désignent les faits de l'EcoDef n° 273 repris dans
cours/seance-03-cours.md, annexe A. Les liens sont un exercice de lecture
de leurs libellés, et non une tentative de recalcul sur des montants arrondis.
"""

import argparse

# Les rôles viennent du libellé et du champ, jamais de la proximité des chiffres.
MONTANTS = {"F01", "F03", "F09", "F11"}
# Part publiée -> (numérateur, dénominateur). None = montant absent de la fiche.
PARTS = {"F04": ("F03", "F01"), "F10": ("F09", "F03"), "F15": (None, "F09")}


def verifier(numerateur, denominateur, part):
    """Peut-on présenter ce montant comme le numérateur de cette part ?"""
    if part not in PARTS or not {numerateur, denominateur} <= MONTANTS:
        return "fait inconnu ou rôle incorrect"
    attendu, base = PARTS[part]
    if denominateur != base:
        return "mauvais dénominateur"
    if attendu is None:
        return "numérateur non documenté"
    if numerateur != attendu:
        return "mauvais numérateur"
    return "relation documentée"


def orienter(proposition, version, accord=None):
    """Un accord simulé désigne le couple (proposition, version du registre)."""
    motif = verifier(*proposition)
    if motif != "relation documentée":
        return "à corriger — " + motif
    if accord != (proposition, version):
        return "à relire"
    return "accord valable pour cet exemple"


def atelier():
    temoin = ("F09", "F03", "F10")
    accord = (temoin, "v1")
    cas = [
        ("Témoin", temoin, "v1", None, "à relire"),
        ("Q2", ("F11", "F09", "F15"), "v1", None, "à corriger — numérateur non documenté"),
        ("Autre base", ("F09", "F01", "F10"), "v1", None, "à corriger — mauvais dénominateur"),
        ("Après accord", temoin, "v1", accord, "accord valable pour cet exemple"),
        ("Source révisée", temoin, "v2", accord, "à relire"),
        ("Autre phrase", ("F03", "F01", "F04"), "v1", accord, "à relire"),
    ]
    for nom, proposition, version, decision, attendu in cas:
        resultat = orienter(proposition, version, decision)
        print(f"{nom} → {resultat}")
        if resultat != attendu:
            raise AssertionError(f"{nom} : {attendu!r} attendu, {resultat!r} obtenu")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tester", nargs=3, metavar=("NUMERATEUR", "DENOMINATEUR", "PART"))
    args = parser.parse_args()
    if args.tester:
        print(verifier(*args.tester))
    else:
        atelier()
