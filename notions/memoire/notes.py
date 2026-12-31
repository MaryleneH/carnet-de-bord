"""Les notes du jardin et les questions qu'on leur pose. Tout est inventé."""

# ── 48 notes : 24 se cherchent par le sens, 24 par un code exact ──────────

SENS = [  # (la note, une question qui dit la même chose avec d'autres mots)
 ("Tirer le store des orchidées dès que le soleil tape, sinon les pétales brûlent.", "Comment éviter les coups de chaud sur les fleurs fragiles ?"),
 ("Ne jamais arroser les cactus en hiver : leurs racines pourrissent.", "Faut-il donner de l'eau aux plantes grasses pendant la saison froide ?"),
 ("La porte du bassin se coince quand il pleut, il faut la soulever un peu.", "L'entrée près du plan d'eau refuse de s'ouvrir par temps humide, que faire ?"),
 ("Les écoliers adorent la plante carnivore, commencer la visite par elle.", "Qu'est-ce qui plaît le plus aux enfants ?"),
 ("Le terreau des fougères doit rester humide, jamais détrempé.", "Quelle quantité d'eau pour la mousse au pied des plantes d'ombre ?"),
 ("Un hérisson dort sous le tas de bois, ne pas y toucher avant avril.", "Peut-on ranger les bûches cet hiver ?"),
 ("Le café du personnel est dans l'armoire bleue.", "Où trouve-t-on de quoi boire chaud pendant la pause ?"),
 ("Les abeilles sortent vers dix heures, tondre plus tôt.", "À quel moment passer la machine sur la pelouse sans déranger les insectes ?"),
 ("Le palmier du hall a grandi de deux mètres, il touche la verrière.", "Quel arbre devient trop haut pour le bâtiment ?"),
 ("Fermer les vasistas avant l'orage, le vent les arrache.", "Que protéger quand une tempête approche ?"),
 ("Les visiteurs malvoyants préfèrent le sentier des plantes à toucher.", "Quel parcours proposer à une personne aveugle ?"),
 ("Les limaces mangent les jeunes pousses la nuit, mettre des coupelles de bière.", "Comment lutter contre les bestioles qui dévorent les semis ?"),
 ("La brouette rouge a un pneu crevé.", "Lequel de nos chariots est en panne ?"),
 ("Le bruit de la souffleuse fait fuir les oiseaux nicheurs.", "Quel engin gêne la faune au printemps ?"),
 ("Garder les graines au sec et dans le noir, sinon elles germent.", "Comment conserver les semences d'une année sur l'autre ?"),
 ("Le jasmin parfume l'allée le soir, y placer le banc.", "Où installer un siège pour profiter des bonnes odeurs ?"),
 ("Les marches de la rocaille glissent quand elles sont mouillées.", "Où risque-t-on de tomber après une averse ?"),
 ("Couper les fleurs fanées du rosier pour qu'il refleurisse.", "Comment obtenir une seconde floraison ?"),
 ("L'eau du robinet laisse des traces blanches sur les feuilles, prendre l'eau de pluie.", "Avec quoi arroser pour éviter le calcaire ?"),
 ("Le laurier-rose est toxique, prévenir les familles.", "Quelle plante est dangereuse si un petit en mange ?"),
 ("Le chat du gardien dort dans la serre des palmiers.", "Où se cache l'animal de la loge ?"),
 ("Poser les échelles à plat, elles sont tombées deux fois.", "Comment ranger le matériel qui sert à monter ?"),
 ("Les bénévoles viennent le samedi, prévoir des gants à leur taille.", "Quand reçoit-on de l'aide non payée ?"),
 ("Le nénuphar géant n'ouvre sa fleur que deux nuits.", "Quelle éclosion ne faut-il pas manquer ?"),
]

CODES = [  # deux familles de codes qui se ressemblent : pannes et étiquettes
 ("Panne E-14 : le capteur d'humidité est débranché.", "Que veut dire E-14 ?"),
 ("Panne E-41 : la cuve d'eau de pluie est vide.", "Que veut dire E-41 ?"),
 ("Panne E-17 : la vanne ne se ferme plus.", "Que veut dire E-17 ?"),
 ("Panne E-71 : le filtre est bouché.", "Que veut dire E-71 ?"),
 ("Panne E-23 : la pompe chauffe trop.", "Que veut dire E-23 ?"),
 ("Panne E-32 : l'horloge a perdu l'heure.", "Que veut dire E-32 ?"),
 ("Panne E-104 : un tuyau fuit.", "Que veut dire E-104 ?"),
 ("Panne E-140 : le courant a été coupé.", "Que veut dire E-140 ?"),
 ("Panne E-401 : le volet est resté ouvert.", "Que veut dire E-401 ?"),
 ("Panne E-410 : la sonde donne une valeur impossible.", "Que veut dire E-410 ?"),
 ("Panne E-26 : le brumisateur est entartré.", "Que veut dire E-26 ?"),
 ("Panne E-62 : la batterie est à plat.", "Que veut dire E-62 ?"),
 ("Étiquette B-0218 : fougère arborescente, plantée en 1987.", "Quelle plante porte l'étiquette B-0218 ?"),
 ("Étiquette B-0281 : agave bleu, planté en 2003.", "Quelle plante porte l'étiquette B-0281 ?"),
 ("Étiquette B-0128 : orchidée papillon, plantée en 2019.", "Quelle plante porte l'étiquette B-0128 ?"),
 ("Étiquette B-0182 : ginkgo, planté en 1954.", "Quelle plante porte l'étiquette B-0182 ?"),
 ("Étiquette B-0821 : bananier nain, planté en 2011.", "Quelle plante porte l'étiquette B-0821 ?"),
 ("Étiquette B-0812 : camélia, planté en 1998.", "Quelle plante porte l'étiquette B-0812 ?"),
 ("Étiquette B-0356 : vanillier, planté en 2015.", "Quelle plante porte l'étiquette B-0356 ?"),
 ("Étiquette B-0365 : aloès, planté en 2008.", "Quelle plante porte l'étiquette B-0365 ?"),
 ("Étiquette B-0536 : caféier, planté en 2021.", "Quelle plante porte l'étiquette B-0536 ?"),
 ("Étiquette B-0563 : papyrus, planté en 1992.", "Quelle plante porte l'étiquette B-0563 ?"),
 ("Étiquette B-0635 : séquoia, planté en 1931.", "Quelle plante porte l'étiquette B-0635 ?"),
 ("Étiquette B-0653 : lotus, planté en 2017.", "Quelle plante porte l'étiquette B-0653 ?"),
]

# ── 12 chaînes de trois notes : une personne, ses plantes, leur serre, sa pompe ──

GENS = ["Ana", "Luc", "Inès", "Paul", "Zoé", "Malik", "Rose", "Tom", "Lina", "Hugo", "Nora", "Sami"]
PLANTES = ["fougères", "cactus", "orchidées", "palmiers", "agaves", "nénuphars", "camélias", "bananiers", "vanilliers", "papyrus", "aloès", "lotus"]
SERRES = [3, 7, 1, 9, 5, 12, 2, 8, 11, 4, 6, 10]
POMPES = ["B", "K", "D", "M", "A", "L", "H", "C", "G", "E", "J", "F"]
CHAINES = [dict(qui=g, quoi=p, serre=s, pompe=o,
    notes=[f"{g} s'occupe des {p}.", f"Les {p} poussent dans la serre {s}.", f"La serre {s} est arrosée par la pompe {o}."],
    question=f"Quelle pompe arrose les plantes dont {g} s'occupe ?") for g, p, s, o in zip(GENS, PLANTES, SERRES, POMPES)]

# ── 24 faits qui ont changé en 2026 ───────────────────────────────────────

FAITS = [  # (avant, après, la question, la même au passé, valeur d'avant, valeur d'après, jour du changement)
 ("La serre des cactus est réglée à 14 °C la nuit.", "La serre des cactus est réglée à 11 °C la nuit.", "à combien la serre des cactus est-elle réglée la nuit", "à combien la serre des cactus était-elle réglée la nuit", "14", "11", "2026-09-01"),
 ("La serre des orchidées est réglée à 21 °C.", "La serre des orchidées est réglée à 24 °C.", "à combien la serre des orchidées est-elle réglée", "à combien la serre des orchidées était-elle réglée", "21", "24", "2026-09-14"),
 ("Ana ferme le jardin le soir.", "Luc ferme le jardin le soir.", "qui ferme le jardin le soir", "qui fermait le jardin le soir", "Ana", "Luc", "2026-07-01"),
 ("Le jardin ouvre à 9 heures.", "Le jardin ouvre à 8 heures.", "à quelle heure le jardin ouvre-t-il", "à quelle heure le jardin ouvrait-il", "9", "8", "2026-05-04"),
 ("Le bananier est dans la serre 5.", "Le bananier est dans la serre 2.", "dans quelle serre est le bananier", "dans quelle serre était le bananier", "5", "2", "2026-10-12"),
 ("La clé de la pompe est chez le gardien.", "La clé de la pompe est dans l'armoire bleue.", "où est la clé de la pompe", "où était la clé de la pompe", "gardien", "armoire", "2026-08-20"),
 ("La visite des écoles a lieu le mardi.", "La visite des écoles a lieu le jeudi.", "quel jour a lieu la visite des écoles", "quel jour avait lieu la visite des écoles", "mardi", "jeudi", "2026-09-01"),
 ("On arrose les fougères tous les 2 jours.", "On arrose les fougères tous les 3 jours.", "tous les combien de jours arrose-t-on les fougères", "tous les combien de jours arrosait-on les fougères", "2", "3", "2026-06-21"),
 ("Inès soigne les palmiers.", "Hugo soigne les palmiers.", "qui soigne les palmiers", "qui soignait les palmiers", "Inès", "Hugo", "2026-11-03"),
 ("Le bassin contient 40 carpes.", "Le bassin contient 52 carpes.", "combien de carpes le bassin contient-il", "combien de carpes le bassin contenait-il", "40", "52", "2026-05-18"),
 ("Le terreau vient de Nantes.", "Le terreau vient d'Angers.", "de quelle ville vient le terreau", "de quelle ville venait le terreau", "Nantes", "Angers", "2026-07-15"),
 ("L'alarme du gel sonne à 3 °C.", "L'alarme du gel sonne à 5 °C.", "à quelle température l'alarme du gel sonne-t-elle", "à quelle température l'alarme du gel sonnait-elle", "3", "5", "2026-10-30"),
 ("Le sentier des mousses est fermé.", "Le sentier des mousses est ouvert.", "le sentier des mousses est-il ouvert ou fermé", "le sentier des mousses était-il ouvert ou fermé", "fermé", "ouvert", "2026-06-11"),
 ("Le brumisateur souffle 10 minutes par heure.", "Le brumisateur souffle 15 minutes par heure.", "combien de minutes par heure le brumisateur souffle-t-il", "combien de minutes par heure le brumisateur soufflait-il", "10", "15", "2026-08-02"),
 ("Le vanillier porte l'étiquette B-0356.", "Le vanillier porte l'étiquette B-0719.", "quelle étiquette le vanillier porte-t-il", "quelle étiquette le vanillier portait-il", "0356", "0719", "2026-05-27"),
 ("Le banc du jasmin est rouge.", "Le banc du jasmin est vert.", "de quelle couleur est le banc du jasmin", "de quelle couleur était le banc du jasmin", "rouge", "vert", "2026-09-22"),
 ("La serre 7 abrite les agaves.", "La serre 7 abrite les camélias.", "quelles plantes la serre 7 abrite-t-elle", "quelles plantes la serre 7 abritait-elle", "agaves", "camélias", "2026-10-05"),
 ("Nora tient le registre des graines.", "Sami tient le registre des graines.", "qui tient le registre des graines", "qui tenait le registre des graines", "Nora", "Sami", "2026-08-31"),
 ("La cuve d'eau de pluie contient 800 litres.", "La cuve d'eau de pluie contient 1200 litres.", "combien de litres la cuve d'eau de pluie contient-elle", "combien de litres la cuve d'eau de pluie contenait-elle", "800", "1200", "2026-07-28"),
 ("Le compost est derrière la rocaille.", "Le compost est derrière le verger.", "derrière quoi le compost se trouve-t-il", "derrière quoi le compost se trouvait-il", "rocaille", "verger", "2026-06-16"),
 ("Le séquoia mesure 31 mètres.", "Le séquoia mesure 32 mètres.", "combien de mètres le séquoia mesure-t-il", "combien de mètres le séquoia mesurait-il", "31", "32", "2026-11-19"),
 ("Les volets des palmiers s'ouvrent à 25 °C.", "Les volets des palmiers s'ouvrent à 28 °C.", "à quelle température les volets des palmiers s'ouvrent-ils", "à quelle température les volets des palmiers s'ouvraient-ils", "25", "28", "2026-05-11"),
 ("Le lotus est en culture dans le bassin nord.", "Le lotus est en culture dans le bassin sud.", "dans quel bassin le lotus est-il en culture", "dans quel bassin le lotus était-il en culture", "nord", "sud", "2026-09-08"),
 ("Zoé guide les visites du dimanche.", "Malik guide les visites du dimanche.", "qui guide les visites du dimanche", "qui guidait les visites du dimanche", "Zoé", "Malik", "2026-10-19"),
]
if __name__ == "__main__":
    print(len(SENS), len(CODES), len(CHAINES), len(FAITS)); print(CHAINES[0])

# ── Pour « résumer » : soixante messages, un sujet et un détail exact chacun ─
# *…* le sujet. {p} une personne, {v} une ville, {d} une date, {h} une heure,
# {2} {3} {4} un nombre de deux, trois ou quatre chiffres.

DETAILS = """
La sonde de la serre des *cactus* a affiché {2} °C à midi.
L'*agave* rempoté porte l'étiquette B-{4}.
Les *lunettes* oubliées par un visiteur sont dans le tiroir {2}.
La *pompe* a affiché la panne E-{3}, puis elle est repartie.
Le *terreau* sera livré le {d}.
Le *plombier* rappellera à {h}.
Le bassin compte {3} *carpes*.
La *cuve* d'eau de pluie contient {3} litres.
Une école de {v} a réservé la visite des *fougères*.
Les graines de *vanillier* sont dans le sachet {3}.
La serre des *palmiers* reste fermée jusqu'au {d}.
{p} fera la visite du *soir*.
Le *cadenas* du vélo a pour code {4}.
La *tondeuse* affiche {3} heures au compteur.
Le *banc* cassé est près du massif {2}.
{p} garde le double de la clé des *orchidées*.
Le *concours* de photos se termine le {d}.
Le *séquoia* mesure {2} mètres.
Les bulbes de *tulipe* viennent de {v}.
La *balance* du magasin est décalée de {2} grammes.
L'alarme du *gel* a sonné à {h}.
Le prêt du *microscope* finit le {d}.
{p} s'occupe de l'*arrosage* cette semaine.
Le *carton* de pots numéro {3} est ébréché.
La *vanne* du fond s'ouvre en {2} tours.
L'*herbier* compte {4} planches.
La *photographe* de presse vient le {d}.
Le camion de *paille* passe à {h}.
Le bassin des *nénuphars* a perdu {2} centimètres d'eau.
Le nouveau *tuyau* mesure {2} mètres.
Le registre des *semis* s'arrête à la page {3}.
La *brouette* rouge est prêtée au jardin de {v}.
{p} a trouvé un *nid* dans le cèdre.
Le bail du *hangar* court jusqu'au {d}.
Le *lotus* a donné {2} fleurs.
La *serrure* du portail nord porte le numéro {4}.
La conférence sur les *mousses* commence à {h}.
Le *compost* est monté à {2} °C.
Les étiquettes sont *imprimées* à {v}.
{p} est allergique aux piqûres de *guêpe*.
La *ruche* numéro {2} a essaimé.
Le devis des *vitres* est valable jusqu'au {d}.
Le *minibus* des visiteurs part à {h}.
Le *robinet* de la cour coule à {2} litres par minute.
Le stage de *greffe* compte {2} inscrits.
Les *pommes* du verger partent à {v}.
Le *badge* {3} est perdu.
Le *chêne-liège* sera taillé le {d}.
La serre *tropicale* est réglée à {2} % d'humidité.
La réunion du *potager* commence à {h}.
Le voile d'*hivernage* fait {3} mètres.
{p} a réparé l'*horloge* du pavillon.
Le *panneau* d'entrée part chez le peintre le {d}.
Le *sécateur* électrique porte le numéro de série {4}.
Le *train* du botaniste arrive à {h}.
La mare abrite {2} *tritons*.
Le catalogue des *roses* est prêté à {v}.
{p} a noté la première fleur d'*amandier*.
Le *hérisson* pèse {3} grammes.
La *vidange* du grand bassin aura lieu le {d}.
""".strip().splitlines()
