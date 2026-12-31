"""Une mémoire d'agent dans un seul fichier SQLite. Rien à installer.

    python3 memoire.py        rejoue l'exemple du cours

Quatre sortes de notes : ce qui s'est passé (episode), ce qui est vrai (fait),
comment faire (methode), ce qu'il faudra faire (rappel).
"""
import datetime
import math
import re
import sqlite3

TABLES = """
create table if not exists notes (
  id integer primary key,
  sorte text,                -- episode, fait, methode ou rappel
  sujet text,                -- de quoi parle un fait : « cactus, nuit »
  texte text,
  source text,               -- qui l'a dit : vous, l'agent, une page web…
  debut text,                -- vrai à partir de ce jour (ou heure du rappel)
  fin text,                  -- jusqu'à ce jour ; vide si c'est encore vrai
  usages integer default 0,  -- combien de fois la note a servi
  servie text                -- la dernière fois
);
create virtual table if not exists mots
  using fts5(texte, tokenize = 'unicode61 remove_diacritics 2');
"""

# Les mots qui ne disent rien du sujet : la liste française de Snowball.
VIDES = set("""
au aux avec ce ces dans de des du elle en et eux il je la le leur lui ma mais
me même mes moi mon ne nos notre nous on ou par pas pour qu que qui sa se ses
son sur ta te tes toi ton tu un une vos votre vous c d j l à m n s t y été étée
étées étés étant suis es est sommes êtes sont serai seras sera serons serez
seront serais serait serions seriez seraient étais était étions étiez étaient
fus fut fûmes fûtes furent sois soit soyons soyez soient fusse fusses fût
fussions fussiez fussent ayant eu eue eues eus ai as avons avez ont aurai auras
aura aurons aurez auront aurais aurait aurions auriez auraient avais avait
avions aviez avaient eut eûmes eûtes eurent aie aies ait ayons ayez aient eusse
eusses eût eussions eussiez eussent ceci cela celà cet cette ici ils les leurs
quel quels quelle quelles sans soi
""".split())


class Memoire:
    def __init__(self, fichier=":memory:"):
        self.base = sqlite3.connect(fichier)
        self.base.row_factory = sqlite3.Row
        self.base.executescript(TABLES)

    def noter(self, sorte, texte, jour, sujet=None, source="vous"):
        """Ajoute une note. Un fait nouveau ferme l'ancien, sans l'effacer."""
        if sorte == "fait" and sujet:
            self.base.execute(
                "update notes set fin = ? where sujet = ? and fin is null",
                (jour, sujet))
        numero = self.base.execute(
            "insert into notes (sorte, sujet, texte, source, debut, servie)"
            " values (?, ?, ?, ?, ?, ?)",
            (sorte, sujet, texte, source, jour, jour)).lastrowid
        self.base.execute(
            "insert into mots (rowid, texte) values (?, ?)", (numero, texte))
        self.base.commit()
        return numero

    def chercher(self, question, jour, combien=3, vides=VIDES):
        """Les notes vraies ce jour-là qui ont des mots de la question."""
        mots = " OR ".join(f'"{mot}"' for mot in
                           re.findall(r"\w+", question.lower())
                           if mot not in vides)
        if not mots:
            return []
        trouvees = self.base.execute(
            """select notes.* from mots join notes on notes.id = mots.rowid
               where mots match ? and debut <= ? and (fin is null or fin > ?)
               order by bm25(mots), notes.id limit ?""",
            (mots, jour, jour, combien)).fetchall()
        for note in trouvees:
            self.base.execute(
                "update notes set usages = usages + 1, servie = ? where id = ?",
                (jour, note["id"]))
        self.base.commit()
        return trouvees

    def a_faire(self, maintenant):
        """Les rappels dont l'heure est passée. À appeler par un programme."""
        dus = self.base.execute(
            "select * from notes"
            " where sorte = 'rappel' and debut <= ? and fin is null",
            (maintenant,)).fetchall()
        self.base.execute(
            "update notes set fin = ?"
            " where sorte = 'rappel' and debut <= ? and fin is null",
            (maintenant, maintenant))
        self.base.commit()
        return dus

    def oublier(self, numero):
        """Efface pour de bon : note, index, et trace dans le fichier."""
        self.base.execute("delete from notes where id = ?", (numero,))
        self.base.execute("delete from mots where rowid = ?", (numero,))
        self.base.execute("insert into mots (mots) values ('optimize')")
        self.base.commit()
        self.base.execute("vacuum")


def fraicheur(note, jour):
    """Ce qui reste d'une note : exp(-jours sans servir / force).
    La force vaut 1, plus 1 par usage."""
    date = datetime.date.fromisoformat
    jours = (date(jour[:10]) - date(note["servie"][:10])).days
    return math.exp(-jours / (1 + note["usages"]))


def contexte(memoire, question, jour):
    """Le texte à donner au modèle avant la question."""
    lignes = []
    for note in memoire.chercher(question, jour):
        quand = f"le {note['debut']}"
        if note["sorte"] == "fait" and note["fin"]:
            quand = f"du {note['debut']} au {note['fin']}"
        elif note["sorte"] == "fait":
            quand = f"depuis le {note['debut']}"
        lignes.append(f"- [{note['sorte']}, {quand}, "
                      f"dit par {note['source']}] {note['texte']}")
    titre = "Ce que tu as noté, et qui peut être faux :\n"
    return titre + "\n".join(lignes)
