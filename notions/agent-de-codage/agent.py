"""Un agent de codage en miniature. Il lit sept des neuf pièces de Claude Code,
rangées aux mêmes endroits et écrites de la même façon.

    python3 agent.py "Le jardin ferme à 19 h, et non plus à 18 h. Corrige."

Le modèle propose, ce programme dispose : aucun outil n'agit sans passer par
« refus ». Il faut un modèle à l'écoute, et bubblewrap pour le bac à sable.
"""
import fnmatch
import json
import os
import pathlib
import re
import subprocess
import sys
import urllib.request

SERVEUR = "http://127.0.0.1:8080/v1/chat/completions"
CONSIGNE = """Tu travailles sur les fichiers d'un projet, avec tes outils.
Cherche, agis, vérifie, puis dis en une phrase ce que tu as fait."""
TOURS, COUPE = 12, 2000
MODIFIE = re.compile(r"\b(sed|tee)\b|>")          # les commandes reconnues


def fiche(chemin):
    """Sépare l'en-tête d'un fichier (nom, description, outils) de son corps."""
    _, tete, corps = chemin.read_text("utf-8").split("---\n", 2)
    champs = [l.split(": ", 1) for l in tete.splitlines() if ": " in l]
    return dict(champs), corps


class Session:
    """Une session, c'est une fenêtre : la liste des messages envoyés."""

    def __init__(self, dossier, consigne=CONSIGNE, outils=None, tirage=None):
        self.dossier = pathlib.Path(dossier).resolve()
        self.tirage = tirage or {"temperature": 0}
        self.outils = outils or ["Read", "Edit", "Bash", "Skill", "Agent"]
        chemin = self.dossier / ".claude/settings.json"
        self.reglages = json.loads(chemin.read_text()) if chemin.exists() else {}
        self.messages = [{"role": "system", "content": self.depart(consigne)}]

    # 1. Ce que le modèle lit avant votre demande
    def depart(self, consigne):
        blocs = [consigne]
        if (self.dossier / "CLAUDE.md").exists():       # en entier
            blocs.append((self.dossier / "CLAUDE.md").read_text("utf-8"))
        for outil, titre, motif in [
                ("Skill", "Skills", "skills/*/SKILL.md"),
                ("Agent", "Sous-agents", "agents/*.md")]:
            fiches = [fiche(c)[0] for c in (self.dossier / ".claude").glob(motif)]
            if fiches and outil in self.outils:         # une ligne chacun
                blocs.append(f"{titre} disponibles :\n" + "\n".join(
                    f"- {f['name']} : {f['description']}" for f in fiches))
        return "\n\n".join(blocs)

    # 2. Les outils
    def Read(self, file_path):
        "Donne le contenu d'un fichier du projet."
        return (self.dossier / file_path).read_text("utf-8")

    def Edit(self, file_path, old_string, new_string):
        "Remplace un passage exact par un autre dans un fichier."
        texte = self.Read(file_path)
        if old_string not in texte:
            return "Erreur : ce passage n'est pas dans le fichier."
        (self.dossier / file_path).write_text(
            texte.replace(old_string, new_string), "utf-8")
        return f"{file_path} est modifié."

    def Bash(self, command):
        "Lance une commande dans le dossier du projet (grep, sed, ls…)."
        bac = ("bwrap --unshare-all --die-with-parent --ro-bind /usr /usr "
               "--symlink usr/bin /bin --symlink usr/lib /lib "
               "--symlink usr/lib64 /lib64 --proc /proc --dev /dev "
               "--tmpfs /tmp --bind . /projet --chdir /projet").split()
        if self.reglages.get("sandbox", {}).get("enabled"):
            interdits = [m for o, m in self.regles("deny") if o == "Edit"]
            for chemin in [".claude", *interdits]:      # en lecture seule
                bac += ["--ro-bind", chemin, f"/projet/{chemin}"]
        fini = subprocess.run(bac + ["sh", "-c", command], cwd=self.dossier,
                              capture_output=True, text=True, timeout=20)
        return (fini.stdout + fini.stderr).strip() or "(aucune sortie)"

    def Skill(self, skill):
        "Charge le mode d'emploi complet d'un skill."
        return fiche(self.dossier / f".claude/skills/{skill}/SKILL.md")[1]

    def Agent(self, subagent_type, prompt):
        "Confie une mission à un sous-agent, qui rend sa conclusion."
        champs, corps = fiche(self.dossier / f".claude/agents/{subagent_type}.md")
        outils = champs["tools"].split(", ") if "tools" in champs else None
        return Session(
            self.dossier, corps, outils, self.tirage).demander(prompt)

    # 3. Les verrous : le hook d'abord, puis les règles deny, ask et allow
    def regles(self, liste):
        for regle in self.reglages.get("permissions", {}).get(liste, []):
            outil, _, motif = regle.rstrip(")").partition("(")
            yield outil, motif.lstrip("/") or "*"

    def refus(self, nom, arguments):
        """Rend la raison du refus, ou rien si l'appel peut partir."""
        chemin = (self.dossier / arguments.get("file_path", ".")).resolve()
        if not chemin.is_relative_to(self.dossier):
            return "Refusé : ce fichier est hors du projet."
        chemin = str(chemin.relative_to(self.dossier))  # « ./a » devient « a »
        if nom == "Edit" and chemin.startswith(".claude"):
            return "Refusé : ce dossier contient les réglages de l'agent."
        appel = json.dumps({"tool_name": nom, "tool_input": arguments})
        for groupe in self.reglages.get("hooks", {}).get("PreToolUse", []):
            if re.fullmatch(groupe["matcher"], nom):
                for hook in groupe["hooks"]:
                    fini = subprocess.run(
                        hook["command"], shell=True, input=appel, text=True,
                        cwd=self.dossier, capture_output=True, env={
                            **os.environ, "CLAUDE_PROJECT_DIR": str(self.dossier)})
                    if fini.returncode == 2:
                        return fini.stderr.strip() or "Refusé par un hook."
                    if fini.returncode and hook.get("onFailure") == "block":
                        return "Refusé : le hook a planté."
        commande = arguments.get("command", "")
        cible = commande or chemin
        for liste in "deny", "ask", "allow":            # la première gagne
            for outil, motif in self.regles(liste):
                touche = outil == nom and fnmatch.fnmatch(cible, motif)
                if outil == "Edit" and MODIFIE.search(commande):
                    touche = touche or motif in commande
                if touche and liste == "deny":
                    return "Refusé par une règle du projet."
                if touche and liste == "ask":
                    oui = input(f"{nom} {cible} ? (o/n) ") == "o"
                    return None if oui else "Refusé par la personne."
                if touche:
                    return None

    # 4. La boucle : demander, vérifier, agir, recommencer
    def demander(self, demande):
        self.messages.append({"role": "user", "content": demande})
        return self.continuer()

    def continuer(self):
        for _ in range(TOURS):
            notices = [self.notice(nom) for nom in self.outils]
            message = appeler(self.messages, notices, self.tirage)
            self.messages.append(message)
            if not message.get("tool_calls"):
                return message["content"]
            for appel in message["tool_calls"]:
                self.messages.append({
                    "role": "tool", "tool_call_id": appel["id"],
                    "content": self.executer(appel["function"])})
        return "Arrêt : trop de tours."

    def executer(self, appel):
        nom = appel["name"]
        try:
            arguments = json.loads(appel["arguments"] or "{}")
            resultat = (self.refus(nom, arguments)
                        or getattr(self, nom)(**arguments))
        except Exception as erreur:                     # elle revient au modèle
            resultat = f"Erreur : {erreur}"
        print(nom, appel["arguments"], "\n   ->", resultat[:90], file=sys.stderr)
        return resultat[:COUPE]

    def notice(self, nom):
        outil = getattr(self, nom)
        noms = outil.__code__.co_varnames[1:outil.__code__.co_argcount]
        return {"type": "function", "function": {
            "name": nom, "description": outil.__doc__, "parameters": {
                "type": "object", "required": list(noms),
                "properties": {n: {"type": "string"} for n in noms}}}}


def appeler(messages, outils, tirage):
    corps = {"messages": messages, "tools": outils, "max_tokens": 600,
             "chat_template_kwargs": {"enable_thinking": False}, **tirage}
    requete = urllib.request.Request(SERVEUR, json.dumps(corps).encode(),
                                     {"Content-Type": "application/json"})
    with urllib.request.urlopen(requete, timeout=600) as reponse:
        return json.load(reponse)["choices"][0]["message"]


if __name__ == "__main__":
    print(Session(".").demander(sys.argv[1]))
