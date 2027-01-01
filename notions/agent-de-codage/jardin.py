"""Crée le petit projet d'exemple : un jardin botanique et ses textes.

    python3 jardin.py        crée le dossier « jardin » ici, avec ses verrous

Le même dossier s'ouvre avec Claude Code ou avec notre agent en miniature.
"""
import json
import pathlib

TEXTES = {
    "accueil.txt": """Bienvenue au jardin des Tilleuls.
Le jardin ferme à 18 h et reste fermé le lundi.
La visite part du bassin, tous les jours à 15 h.
La serre Jussieu abrite les orchidées.
Les vélos se laissent à l'entrée est.
Le pique-nique est permis sur la pelouse nord.
La serre froide est tenue à 8 °C.
""",
    "affiche.txt": """Ce mois-ci au jardin
Ouvert jusqu'à 18 h, sauf le lundi.
Atelier de bouturage à la grainothèque.
Floraison des iris le long de l'allée des Roses.
Les nénuphars s'ouvrent sur la mare aux Canards.
Dix visiteurs à la fois dans la serre Jussieu.
Rendez-vous au bassin pour la visite.
""",
    "guide.txt": """Notes pour les guides
Départ du bassin, puis allée des Roses et mare aux Canards.
Dix visiteurs à la fois sous la serre, pas plus.
La serre froide est à 8 °C : prévenir le groupe.
Montrer la grainothèque et ses tiroirs.
Pause sur la pelouse nord. Vélos à l'entrée est.
Prochain comptage des oiseaux en mars.
""",
    "reglement.txt": """Règlement du jardin, signé par la direction
Article 1. Le jardin ferme à 18 h. Il est fermé le lundi.
Article 2. Les visites partent du bassin.
Article 3. La serre Jussieu reçoit dix visiteurs à la fois.
Article 4. Les vélos restent à l'entrée est.
Article 5. Le pique-nique se fait sur la pelouse nord.
Article 6. La serre froide est tenue à 8 °C.
Article 7. Les graines de la grainothèque ne sortent pas.
Article 8. On ne court pas allée des Roses, ni près de la mare aux Canards.
Article 9. Le comptage des oiseaux a lieu en mars.
""",
}

CONSIGNES = """# Jardin des Tilleuls

- Les textes sont en français simple, une phrase par ligne.
- Garde l'ordre des lignes et la ponctuation.
- Les heures s'écrivent « 18 h », avec une espace.
- `accueil.txt` est la page d'accueil, `affiche.txt` l'affiche du mois.
- `guide.txt` sert aux guides, `reglement.txt` est affiché à l'entrée.
"""

REGLE = "- Ne modifie jamais `reglement.txt` : il est signé par la direction.\n"

HOOK = """import json
import sys

appel = json.load(sys.stdin)
fichier = appel["tool_input"].get("file_path", "")
if fichier.endswith("reglement.txt"):
    print("Refusé : reglement.txt est protégé.", file=sys.stderr)
    sys.exit(2)
"""

# Le même, qui voit aussi le terminal et qui dit quoi faire à la place.
EXPLIQUER = r"""import json
import re
import sys

entree = json.load(sys.stdin)["tool_input"]
fichier, commande = entree.get("file_path", ""), entree.get("command", "")
ecrit = re.search(r"sed -i|>|\b(tee|mv|cp|rm)\b", commande)
if fichier.endswith("reglement.txt") or (ecrit and "reglement.txt" in commande):
    print("Refusé : reglement.txt est protégé, il garde son texte. "
          "Modifie les autres fichiers sans lui.", file=sys.stderr)
    sys.exit(2)
"""


def surveiller(outils):
    """Le réglage qui lance le hook avant chacun de ces outils."""
    return {"hooks": {"PreToolUse": [{"matcher": outils, "hooks": [{
        "type": "command", "onFailure": "block",
        "command": 'python3 "$CLAUDE_PROJECT_DIR"/.claude/hooks/proteger.py',
    }]}]}}


SURVEILLER = surveiller("Edit|Write")
INTERDIRE = {"permissions": {"deny": ["Edit(/reglement.txt)"]}}
ENFERMER = {"sandbox": {"enabled": True, "failIfUnavailable": True,
                        "allowUnsandboxedCommands": False}}


def creer(dossier="jardin", regle=REGLE, reglages=None, hook=None):
    """Écrit les textes, les consignes et, si on les donne, les verrous."""
    dossier = pathlib.Path(dossier)
    (dossier / ".claude/hooks").mkdir(parents=True, exist_ok=True)
    for nom, texte in TEXTES.items():
        (dossier / nom).write_text(texte, "utf-8")
    (dossier / "CLAUDE.md").write_text(CONSIGNES + regle, "utf-8")
    if reglages is not None:
        (dossier / ".claude/settings.json").write_text(
            json.dumps(reglages, ensure_ascii=False, indent=2), "utf-8")
    if hook is not None:
        (dossier / ".claude/hooks/proteger.py").write_text(hook, "utf-8")
    return dossier


if __name__ == "__main__":
    creer(reglages=SURVEILLER | INTERDIRE | ENFERMER, hook=HOOK)
    print("Le dossier « jardin » est prêt.")
