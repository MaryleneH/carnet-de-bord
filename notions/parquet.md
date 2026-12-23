---
title: "Parquet"
subtitle: "Un tableau rangé par colonnes, que l'on interroge sans le lire en entier"
date: 2026-12-23
toc: true
toc-depth: 3
---

*Ce cours explique ce que contient un fichier Parquet, et comment un moteur répond à une question sans lire tout le fichier. Il est né du [simulateur de Miles Cole](https://milescole.dev/playground/parquet-file-anatomy/), [présenté dans la veille](/veille/index.qmd#lien-milescole-dev-playground-parquet-file-anatomy) : on y change un réglage, et le dessin du fichier suit.*

*L'exemple est un tableau inventé d'un million de logements. Sauf mention contraire, les tailles citées sont mesurées par le [script donné à la fin](#script) ; 1 Ko vaut 1 000 octets.*

> **En bref.** Parquet range un tableau colonne par colonne, par tranches de lignes. À la fin du fichier, il note où se trouve chaque morceau et quelles valeurs il contient. Un moteur commence par lire ces notes, puis seulement les morceaux utiles. C'est donc l'ordre des lignes qui décide de ce qu'il peut sauter : **trier, c'est choisir la question que l'on favorise.**

## Pourquoi ranger par colonnes

Notre tableau a quatre colonnes : `logement` (un numéro), `departement`, `surface` et `loyer`. Une seule question nous suivra : **quel est le loyer moyen dans le 35 ?**

Un CSV range les données **ligne par ligne** : tout le premier logement, puis tout le deuxième. C'est commode pour lire une fiche ou pour ajouter une ligne. Mais rien n'y indique où se trouvent les loyers du 35 : il faut parcourir tout le texte pour répondre.

Parquet range les mêmes données **colonne par colonne** : tous les numéros, puis tous les départements, puis toutes les surfaces, puis tous les loyers. Il y gagne deux fois. On ne lit que les colonnes utiles, quand un tableau en compte souvent des dizaines. Et des valeurs de même nature, mises côte à côte, se compressent mieux : notre tableau pèse 19,7 Mo en CSV, 7,3 Mo une fois ce CSV compressé, et 5,2 Mo en Parquet.

L'idée vient des bases de données en colonnes, dont Abadi *et al.* (2008) ont mesuré l'intérêt, puis de Google, qui l'a étendue aux données imbriquées (Melnik *et al.*, 2010). Créé en 2013 par Cloudera et Twitter, Parquet est aujourd'hui un format ouvert de la fondation Apache, lu par R, Python, DuckDB ou Spark. L'Insee diffuse ainsi le [recensement de la population](https://ssphub.fr/blog/parquetrp/).

## Comment ça marche

### Un fichier, de haut en bas

```{=html}
<figure class="parquet-figure">
<figcaption><strong>Un fichier Parquet, et le trajet d’une question</strong> Le fichier s’écrit de haut en bas. Pour trouver le loyer moyen dans le 35, on le lit en remontant, en trois étapes.</figcaption>
<ol class="parquet-fichier">
<li class="parquet-bande">
<p class="parquet-tete"><strong>Signature</strong> <span>4 octets</span></p>
<p><code>PAR1</code>, quatre lettres qui annoncent un fichier Parquet.</p>
</li>
<li class="parquet-bande">
<p class="parquet-tete"><strong>4 groupes de lignes</strong> <i lang="en">row groups</i> <span>5,2 Mo</span></p>
<div class="parquet-plan" aria-hidden="true">
<span></span><b>logement</b><b>departement</b><b>surface</b><b>loyer</b>
<span><span>groupe </span>1</span><i></i><i></i><i></i><i></i>
<span><span>groupe </span>2</span><i></i><i class="est-lu">837 octets</i><i></i><i class="est-lu">384 Ko</i>
<span><span>groupe </span>3</span><i></i><i></i><i></i><i></i>
<span><span>groupe </span>4</span><i></i><i></i><i></i><i></i>
</div>
<p>Chaque groupe contient 250&#8239;000 lignes, avec un <strong>bloc</strong> par colonne (<i lang="en">column chunk</i>). Chaque bloc est découpé en <strong>pages</strong>, l’unité que l’on encode et que l’on compresse&nbsp;: ici, 13&nbsp;pages de données et une page de dictionnaire.</p>
<p class="parquet-etape est-derniere"><b><span class="visually-hidden">Étape </span>3</b> Lire deux blocs sur seize&nbsp;: <code>departement</code> et <code>loyer</code>, dans le groupe&nbsp;2.</p>
</li>
<li class="parquet-bande parquet-pied">
<p class="parquet-tete"><strong>Pied de page</strong> <i lang="en">footer</i> <span>2&#8239;440 octets</span></p>
<p>Le nom et le type des colonnes&#8239;; puis, pour chaque bloc, sa position, sa taille, son minimum et son maximum. Pour <code>departement</code>&nbsp;:</p>
<ul class="parquet-plages">
<li><span>groupe 1</span> 01 à 25</li>
<li class="est-lu"><span>groupe 2</span> 25 à 48</li>
<li><span>groupe 3</span> 48 à 72</li>
<li><span>groupe 4</span> 72 à 95</li>
</ul>
<p class="parquet-etape"><b><span class="visually-hidden">Étape </span>2</b> Lire ces notes&nbsp;: le 35 ne peut être que dans le groupe&nbsp;2.</p>
</li>
<li class="parquet-bande">
<p class="parquet-tete"><strong>Fin du fichier</strong> <span>8 octets</span></p>
<p>La taille du pied de page, puis de nouveau <code>PAR1</code>.</p>
<p class="parquet-etape est-premiere"><b><span class="visually-hidden">Étape </span>1</b> Commencer ici&nbsp;: la taille du pied de page dit où il débute.</p>
</li>
</ol>
<p class="parquet-note">Le fichier rangé par département. Dessin hors échelle&nbsp;: le pied de page ne pèse que 0,05&#8239;% du fichier.</p>
</figure>
```

Le pied de page vient en dernier parce qu'on ne connaît les positions et les bornes qu'une fois les données écrites. Le fichier s'écrit ainsi d'une seule traite.

Le compte des octets lus tombe juste. Le lecteur utilisé ici, pyarrow, lit d'un coup les 65 536 derniers octets du fichier, étapes 1 et 2 comprises, puis les deux blocs :

> **Exemple.** 65 536 (la fin du fichier) + 837 (`departement`, groupe 2) + 383 796 (`loyer`, groupe 2) = **450 169 octets lus**, sur les 5 204 017 du fichier.

### Écrire court

Avant de compresser, Parquet **encode**. Quand une colonne répète les mêmes valeurs, il en écrit la liste une seule fois, le **dictionnaire**, puis remplace chaque valeur par son rang dans cette liste. Quand un même rang se répète, il note le rang et le nombre de répétitions (*run-length encoding*). Voici un million de codes de département, avant toute compression :

| Écriture | Taille | Pourquoi |
| ------------------ | ------ | ---------------------------- |
| Telle quelle | 6,0 Mo | quatre octets de longueur, puis deux caractères |
| Avec un dictionnaire | 882 Ko | 96 codes : un rang tient sur 7 bits |
| Avec un dictionnaire, lignes rangées par département | 3,5 Ko | un rang n'est plus écrit qu'une fois, avec son nombre de répétitions |

La deuxième ligne touche presque un plancher : l'entropie de 96 codes équiprobables est de log~2~(96) ≈ 6,6 bits par valeur, soit 823 Ko pour un million. Compresser ensuite (*snappy*, *zstd*) n'y gagne donc presque rien.

La troisième passe sous ce plancher, parce qu'une colonne triée ne surprend plus. L'information n'a pas disparu, elle a changé de colonne : les numéros de logement, qui ne se suivent plus, passent de 2,05 à 2,76 Mo.

### Lire sans tout lire

Un moteur dispose de deux leviers : ne lire que **les colonnes demandées**, et sauter **les groupes** dont le minimum et le maximum excluent la valeur cherchée. Le premier marche toujours. Le second dépend de l'ordre des lignes.

```{=html}
<figure class="parquet-figure">
<figcaption><strong>La même question, trois fichiers</strong> Quel est le loyer moyen dans le 35&#8239;? En corail, ce qu’il faut lire pour répondre.</figcaption>
<ul class="parquet-trois">
<li>
<div class="parquet-vignette parquet-vignette-texte" aria-hidden="true"></div>
<div>
<p class="parquet-tete"><strong>CSV</strong></p>
<p>Rien n’indique où sont les loyers du 35&nbsp;: on lit tout.</p>
<p class="parquet-mesure"><span class="parquet-barre" aria-hidden="true"><span style="width: 100%"></span></span> <strong>19,7&nbsp;Mo</strong></p>
</div>
</li>
<li>
<div class="parquet-vignette" aria-hidden="true"><i></i><i class="est-lu"></i><i></i><i class="est-lu"></i><i></i><i class="est-lu"></i><i></i><i class="est-lu"></i><i></i><i class="est-lu"></i><i></i><i class="est-lu"></i><i></i><i class="est-lu"></i><i></i><i class="est-lu"></i></div>
<div>
<p class="parquet-tete"><strong>Parquet, rangé par numéro</strong></p>
<p>Chaque groupe va de 01&nbsp;à&nbsp;95, aucun ne peut être sauté&nbsp;: 8&nbsp;blocs lus sur&nbsp;16.</p>
<p class="parquet-mesure"><span class="parquet-barre" aria-hidden="true"><span style="width: 12.57%"></span></span> <strong>2,48&nbsp;Mo</strong></p>
</div>
</li>
<li>
<div class="parquet-vignette" aria-hidden="true"><i></i><i></i><i></i><i></i><i></i><i class="est-lu"></i><i></i><i class="est-lu"></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i><i></i></div>
<div>
<p class="parquet-tete"><strong>Parquet, rangé par département</strong></p>
<p>Le 35 n’est que dans le groupe&nbsp;2, de 25&nbsp;à&nbsp;48&nbsp;: 2&nbsp;blocs lus sur&nbsp;16.</p>
<p class="parquet-mesure"><span class="parquet-barre" aria-hidden="true"><span style="width: 2.28%"></span></span> <strong>0,45&nbsp;Mo</strong></p>
</div>
</li>
</ul>
<p class="parquet-note">Les barres sont à l’échelle, les vignettes non. Octets lus par pyarrow 27.0.0.</p>
</figure>
```

Le fichier rangé par département n'est pas « meilleur » pour autant : tout dépend de la question. Voici ce que lisent quatre questions différentes. Le CSV, lui, se lit chaque fois en entier.

| Question | Rangé par numéro | Rangé par département |
| --- | --- | --- |
| Combien de logements ? | 66 Ko | 66 Ko |
| Loyer moyen, tous départements | 1,60 Mo | 1,60 Mo |
| Loyer moyen dans le 35 | 2,48 Mo | **0,45 Mo** |
| Loyer du logement 640 000 | **0,96 Mo** | 4,36 Mo |

**Lecture :** ranger par département divise par 5,5 les octets lus pour le 35, et multiplie par 4,5 ceux qu'il faut pour retrouver un logement. La première question ne lit que la fin du fichier, où le nombre de lignes est déjà écrit.

> **Attention.** Un minimum et un maximum ne servent que si les valeurs proches se suivent. Dans le fichier rangé par numéro, les quatre groupes vont de 01 à 95 : chacun peut contenir le 35, aucun ne peut être sauté.

### Deux aides facultatives

L'**index de pages** (*page index*) note le minimum et le maximum de chaque page : on saute alors des morceaux de bloc, et non plus seulement des groupes. Le **filtre de Bloom** (*Bloom filter*) répond, pour une valeur exacte, « sûrement absente » ou « peut-être présente » : il aide à retrouver un numéro dans un fichier rangé autrement.

Encore faut-il que votre moteur s'en serve. Grâce à l'index de pages, DuckDB 2.0.1 ne lit plus que 92 Ko, au lieu de 401, pour la question sur le 35 ; pyarrow 27.0.0 et Polars 2.2.0 en lisent autant qu'avant (mesures faites à part, sur les octets demandés au système). Quant au filtre de Bloom, il se paie : sur nos numéros, tous différents, il pèse 524 Ko par groupe.

Le [tableau de compatibilité d'Apache](https://parquet.apache.org/docs/file-format/implementationstatus/) aide à choisir, mais il peut retarder : en décembre 2026, il ignore encore que DuckDB sait sauter des pages. **Mesurez avec votre moteur, sur votre fichier.**

## En pratique

### Regarder avant de lire

Le pied de page se consulte sans toucher aux données. Avec DuckDB :

```sql
SELECT
  row_group_id AS groupe,
  stats_min_value AS "min",
  stats_max_value AS "max",
  total_compressed_size AS octets
FROM parquet_metadata('par_departement.parquet')
WHERE path_in_schema = 'departement'
ORDER BY groupe;
```

| groupe | min | max | octets |
| --- | --- | --- | --- |
| 0 | 01 | 25 | 822 |
| 1 | 25 | 48 | 837 |
| 2 | 48 | 72 | 814 |
| 3 | 72 | 95 | 809 |

Les plages se suivent (DuckDB compte les groupes à partir de 0) : ce fichier est bien rangé pour les questions par département. Quatre fois « 01 à 95 » annoncerait le contraire.

De même, `DESCRIBE FROM 'par_departement.parquet'` donne le nom et le type de chaque colonne. C'est un bon premier geste pour un assistant qui écrit du SQL : il part du vrai schéma, au lieu de deviner un nom de colonne.

### Écrire un bon fichier

Trois gestes : déclarer en texte les codes qui ressemblent à des nombres, trier sur la colonne que l'on filtre le plus souvent, couper en groupes.

::: {.panel-tabset}

### R

```r
library(arrow)
library(dplyr)

en_texte <- schema(departement = string())

read_csv_arrow("logements.csv", col_types = en_texte) |>
  arrange(departement) |>
  write_parquet(
    "logements.parquet",
    chunk_size = 250000,
    compression = "zstd"
  )
```

### Python

```python
import pyarrow as pa
import pyarrow.csv as csv
import pyarrow.parquet as pq

en_texte = {"departement": pa.string()}
table = csv.read_csv(
    "logements.csv",
    convert_options=csv.ConvertOptions(column_types=en_texte),
)
pq.write_table(
    table.sort_by("departement"),
    "logements.parquet",
    row_group_size=250_000,
    compression="zstd",
    write_page_index=True,
)
```

### SQL (DuckDB)

```sql
COPY (
  FROM read_csv(
    'logements.csv',
    types = {'departement': 'VARCHAR'}
  )
  ORDER BY departement
) TO 'logements.parquet' (
  FORMAT parquet,
  COMPRESSION zstd,
  ROW_GROUP_SIZE 250_000
);
```

:::

## Pièges et bonnes pratiques

- **Un seul groupe : rien à sauter.** En R, `write_parquet()` met toutes les lignes dans un seul groupe tant que le tableau compte moins de 250 millions de cellules ; pyarrow fait de même jusqu'à 1 048 576 lignes. Sur notre fichier rangé par département, la question sur le 35 lit alors 1,66 Mo au lieu de 0,45.
- **Des groupes trop petits.** Avec 100 groupes de 10 000 lignes, la même question ne lit que 105 Ko. Avec 500 groupes de 2 000, elle en lit 367, car le pied de page en pèse déjà 225. Et moins d'octets ne veut pas dire moins de temps : [DuckDB mesure](https://duckdb.org/docs/2.0/guides/performance/file_formats.html) une requête 3,7 fois plus lente avec des groupes de 2 048 lignes qu'avec des groupes bien taillés. La documentation utilitR conseille de 30 000 à 1 million de lignes par groupe.
- **On ne retouche pas un fichier Parquet.** Corriger une valeur ou ajouter une ligne oblige à réécrire le fichier. Il convient à des données figées, pas à une saisie en cours.
- **Le pied de page parle.** Un minimum et un maximum sont de vraies valeurs : ici, on y lit que le loyer le plus élevé est de 6 814 €. Des données confidentielles se protègent jusque dans leurs métadonnées.
- **Le type se fixe à la conversion.** Dans un extrait sans la Corse, « 01 » ressemble à un nombre : pandas, pyarrow et R en font 1, et Parquet conserve fidèlement l'erreur. D'où le premier geste.
- **Un petit tableau n'en a pas besoin.** Pour quelques centaines de lignes que l'on relit à l'œil et que l'on suit dans git, le CSV reste le bon choix. C'est celui de ce carnet pour sa liste de concepts.

> **À retenir.** Un fichier Parquet se lit en commençant par la fin : son pied de page dit où est chaque bloc et quelles valeurs il contient. Le moteur ne lit ensuite que les colonnes demandées, dans les groupes utiles. Avant d'écrire un fichier, demandez-vous quelle question reviendra le plus souvent, triez sur la colonne qu'elle filtre, puis vérifiez dans le pied de page que les plages se suivent.

## Pour vérifier que vous avez compris

1. Pourquoi le pied de page est-il à la fin du fichier, et non au début ? Que devient un fichier dont l'écriture s'est arrêtée en route ?
2. Un tableau compte 20 colonnes de même taille, réparties en 10 groupes. Votre question porte sur 3 colonnes, et le tri ne laisse que 2 groupes à lire. Quelle part des données lit-on ?
3. Dans le fichier rangé par département, vous cherchez les logements de plus de 120 m². Combien de groupes le moteur peut-il sauter ? Et si cette question devenait la plus fréquente ?

Les réponses sont [à la fin de ce cours](#corrige).

## Références

- Cole, M. *Anatomy of a Parquet file*. https://milescole.dev/playground/parquet-file-anatomy/ — **Ce qu'on y apprend :** voir le fichier changer, réglage par réglage, puis compter ce qu'une requête y lit.
- Apache Parquet. *File Format*. https://parquet.apache.org/docs/file-format/ — **Ce qu'on y apprend :** la description officielle du format, du groupe de lignes à la page.
- Dondon, A., Lamarche, P. (2023). *Quels formats pour quelles données ?* Courrier des statistiques, n° 9, Insee. https://www.insee.fr/fr/information/7635827?sommaire=7635842 — **Ce qu'on y apprend :** choisir un format selon l'étape du cycle de vie de la donnée ; il n'en existe pas de meilleur pour tout.
- Mauvière, É. (2022). *Parquet devrait remplacer le format CSV*. icem7. https://www.icem7.fr/cartographie/parquet-devrait-remplacer-le-format-csv/ — **Ce qu'on y apprend :** les gains sur un fichier de l'Insee de 20 millions de lignes.
- utilitR. *Lire et écrire des fichiers Parquet*. https://book.utilitr.org/03_Fiches_thematiques/Fiche_import_fichiers_parquet.html — **Ce qu'on y apprend :** les réglages conseillés en R, et le partitionnement en plusieurs fichiers.
- Abadi, D. J., Madden, S. R., Hachem, N. (2008). *Column-stores vs. row-stores: how different are they really?* SIGMOD 2008, p. 967–980. https://doi.org/10.1145/1376616.1376712 — **Ce qu'on y apprend :** ranger par colonnes ne suffit pas, le moteur doit aussi calculer par colonnes.
- Melnik, S. *et al.* (2010). *Dremel: Interactive Analysis of Web-Scale Datasets*. Proceedings of the VLDB Endowment, 3(1-2), p. 330–339. https://doi.org/10.14778/1920841.1920886 — **Ce qu'on y apprend :** ranger en colonnes des données imbriquées, la méthode que Parquet a reprise.
- Pour aller plus loin : Zeng, X. *et al.* (2023). *An Empirical Evaluation of Columnar Storage Formats*. Proceedings of the VLDB Endowment, 17(2), p. 148–161. https://doi.org/10.14778/3626292.3626298 — **Ce qu'on y apprend :** ce que Parquet a bien choisi, comme le dictionnaire par défaut, et ce qui a vieilli depuis 2013.

## Le script des mesures {#script}

Il invente les logements, écrit les fichiers, puis compte les octets lus pour chaque question. Le tirage est fixé : avec numpy 2.5.5 et pyarrow 27.0.0, il redonne les chiffres de ce cours à l'octet près, en quelques secondes.

<details class="parquet-script">
<summary>Afficher le script Python (95 lignes)</summary>

```python
"""Que lit-on vraiment dans un fichier Parquet pour répondre à une question ?

Un million de logements inventés, écrits en CSV, puis en Parquet dans deux ordres.
On compte des octets, pas des secondes : ils ne dépendent ni de la machine ni du cache.
Lancement : pip install numpy pyarrow, puis python3 mesurer_parquet.py
"""
import gzip
import io
import os

import numpy as np
import pyarrow as pa
import pyarrow.csv as csv
import pyarrow.parquet as pq

N = 1_000_000
hasard = np.random.default_rng(2026)    # le même tirage à chaque exécution
codes = [f"{i:02d}" for i in range(1, 96) if i != 20] + ["2A", "2B"]
surface = hasard.integers(9, 150, N)
par_numero = pa.table({
    "logement": np.arange(1, N + 1),
    "departement": hasard.choice(codes, N),
    "surface": surface,
    "loyer": np.round(surface * hasard.lognormal(2.6, 0.3, N)).astype("int64"),
})
par_departement = par_numero.sort_by("departement")

DANS_LE_35 = [("departement", "=", "35")]
QUESTIONS = {
    "loyer moyen, tous départements": None,
    "loyer moyen dans le 35": DANS_LE_35,
    "loyer du logement 640 000": [("logement", "=", 640_000)],
}


class FichierCompte(io.FileIO):
    """Un fichier ordinaire, qui compte les octets lus."""
    lus = 0

    def read(self, taille=-1):
        octets = super().read(taille)
        self.lus += len(octets)
        return octets


def loyer_moyen(chemin, filtre=None):
    with FichierCompte(chemin) as f:
        loyers = pq.read_table(f, columns=["loyer"], filters=filtre)["loyer"].to_numpy()
        return loyers.mean(), len(loyers), f.lus


def octets_par_colonne(chemin):
    m = pq.read_metadata(chemin)
    total = {}
    for g in range(m.num_row_groups):
        for c in range(m.num_columns):
            bloc = m.row_group(g).column(c)
            total[bloc.path_in_schema] = total.get(bloc.path_in_schema, 0) + bloc.total_compressed_size
    return total


print("1. Trois fichiers, quatre questions")
csv.write_csv(par_numero, "logements.csv")
print("CSV :", os.path.getsize("logements.csv"), "octets, à lire en entier pour chaque question ;",
      len(gzip.compress(open("logements.csv", "rb").read(), 6)), "une fois compressé")
for nom, table in {"par_numero": par_numero, "par_departement": par_departement}.items():
    chemin = f"{nom}.parquet"
    pq.write_table(table, chemin, row_group_size=250_000, compression="zstd")
    with FichierCompte(chemin) as f:
        m = pq.read_metadata(f)
        print(f"{chemin} : {os.path.getsize(chemin)} octets, dont {m.serialized_size} de pied de page")
        print(f"  nombre de logements : {m.num_rows} | {f.lus} octets lus")
    for question, filtre in QUESTIONS.items():
        moyenne, lignes, lus = loyer_moyen(chemin, filtre)
        print(f"  {question} : {moyenne:.2f} ({lignes} lignes) | {lus} octets lus")
    bornes = [m.row_group(g).column(1).statistics for g in range(m.num_row_groups)]
    print("  départements de chaque groupe :", ", ".join(f"{b.min} à {b.max}" for b in bornes))
    print("  octets par colonne :", octets_par_colonne(chemin))

print("2. Un million de codes, trois écritures, sans compression")
for nom, table, dictionnaire in (("telle quelle", par_numero, False),
                                 ("dictionnaire", par_numero, True),
                                 ("dictionnaire, lignes rangées", par_departement, True)):
    pq.write_table(table.select(["departement"]), "essai.parquet", row_group_size=250_000,
                   compression="none", use_dictionary=dictionnaire)
    print(f"  {nom} : {octets_par_colonne('essai.parquet')['departement']} octets")

print("3. La question sur le 35, selon la taille des groupes")
for lignes in (1_000_000, 250_000, 10_000, 2_000):
    pq.write_table(par_departement, "essai.parquet", row_group_size=lignes, compression="zstd")
    m = pq.read_metadata("essai.parquet")
    print(f"  {m.num_row_groups} groupe(s) de {lignes} lignes :",
          loyer_moyen("essai.parquet", DANS_LE_35)[2], "octets lus,",
          f"pied de page de {m.serialized_size}")
os.remove("essai.parquet")
```

</details>

## Corrigé des questions {#corrige}

1. On ne connaît les positions, les tailles et les bornes qu'une fois les données écrites : placé à la fin, le pied de page s'écrit d'une seule traite avec le reste. Un fichier interrompu n'a pas de pied de page. pyarrow et DuckDB refusent alors de l'ouvrir, même si les données déjà écrites sont intactes.
2. 3/20 des colonnes et 2/10 des groupes : 0,15 × 0,20 = 3 % des données, plus le pied de page. Les deux leviers se multiplient.
3. Aucun : chaque groupe contient des surfaces de 9 à 149 m². Le moteur ne lira tout de même que les colonnes demandées. Si cette question devenait la plus fréquente, il faudrait trier par surface, et ce sont les questions sur le 35 qui redeviendraient coûteuses.
