"""Mesurer un serveur de modèles comme le ferait une foule.
   python3 mesurer.py http://127.0.0.1:8080 consignes.txt questions.txt 0.5 60
   Les questions partent au hasard, 0,5 par seconde en moyenne, pendant 60 secondes.
   Essayé avec llama.cpp. vLLM, SGLang et MAX parlent le même format : celui d'OpenAI.
   Si le serveur tient plusieurs modèles, ajoutez le nom du vôtre à la fin de la commande."""
import json, math, random, sys, threading, time, urllib.request

SEUIL_PREMIER, SEUIL_SUIVANTS = 2.0, 0.20        # l'objectif : premier token en 2 s, puis 5 tokens par seconde

def premier_modele(adresse):
    """Le nom du premier modèle que le serveur annonce. Beaucoup refusent une demande qui se trompe de nom."""
    return json.load(urllib.request.urlopen(adresse + "/v1/models", timeout=10))["data"][0]["id"]

def demander(adresse, consignes, question, longueur=80, modele="local"):
    """Pose une question et note l'heure de chaque morceau reçu : un token avec llama.cpp, parfois plusieurs avec vLLM."""
    corps = {"messages": [{"role": "system", "content": consignes}, {"role": "user", "content": question}],
             "max_tokens": longueur, "temperature": 0, "stream": True, "model": modele,
             "chat_template_kwargs": {"enable_thinking": False}}     # avec Ollama : "reasoning_effort": "none"
    requete = urllib.request.Request(adresse + "/v1/chat/completions", json.dumps(corps).encode(), {"Content-Type": "application/json"})
    depart, heures = time.perf_counter(), []
    with urllib.request.urlopen(requete, timeout=600) as flux:
        for ligne in flux:
            if ligne.startswith(b"data: {"):
                choix = json.loads(ligne[6:]).get("choices") or [{}]
                if choix[0].get("delta", {}).get("content"):
                    heures.append(time.perf_counter() - depart)
    return heures

def bilan(heures):
    """D'une liste d'heures aux durées qui comptent : premier token, suivants en moyenne, plus longue pause, total."""
    premier, total = heures[0], heures[-1]
    pauses = [b - a for a, b in zip(heures, heures[1:])] or [0]
    return premier, sum(pauses) / len(pauses), max(pauses), total

def rang(valeurs, p):
    """Le centile p : la plus petite valeur que p % des mesures ne dépassent pas."""
    v = sorted(valeurs)
    return v[max(0, math.ceil(p / 100 * len(v)) - 1)]

def essai(adresse, consignes, questions, rythme, duree, graine=1, modele="local"):
    hasard, fils, mesures = random.Random(graine), [], []
    def un_visiteur(question):
        try:
            mesures.append(demander(adresse, consignes, question, modele=modele))
        except OSError:
            mesures.append([])                                       # une erreur est une demande ratée, pas une absence
    debut = time.perf_counter()
    prochain = hasard.expovariate(rythme)                            # des arrivées au hasard, pas un métronome
    while prochain < duree:
        time.sleep(max(0, debut + prochain - time.perf_counter()))
        fils.append(threading.Thread(target=un_visiteur, args=(hasard.choice(questions),)))
        fils[-1].start()
        prochain += hasard.expovariate(rythme)
    for f in fils:
        f.join()
    return mesures, time.perf_counter() - debut

if __name__ == "__main__":
    adresse, consignes, questions = sys.argv[1], open(sys.argv[2], encoding="utf-8").read(), open(sys.argv[3], encoding="utf-8").read().splitlines()
    try:
        modele = sys.argv[6] if len(sys.argv) > 6 else premier_modele(adresse)
    except OSError:
        raise SystemExit("Le serveur ne répond pas. Est-il lancé, à la bonne adresse ?")
    mesures, temps = essai(adresse, consignes, questions, float(sys.argv[4]), float(sys.argv[5]), modele=modele)
    bilans = [bilan(h) for h in mesures if h]
    if not bilans:
        raise SystemExit(f"Aucune réponse. Le serveur connaît-il le modèle « {modele} » ?")
    bons = sum(b[0] <= SEUIL_PREMIER and b[1] <= SEUIL_SUIVANTS for b in bilans)
    print(f"{len(mesures)} demandes, {len(mesures) - len(bilans)} en erreur, {sum(map(len, mesures)) / temps:.1f} tokens par seconde en tout")
    for nom, i in (("premier token", 0), ("suivants", 1), ("plus longue pause", 2), ("total", 3)):
        print(f"{nom:>18} : " + "   ".join(f"{e} {rang([b[i] for b in bilans], p):6.2f} s" for e, p in (("médiane", 50), ("P90", 90), ("P99", 99))))
    print(f"{bons} demandes sur {len(mesures)} dans l'objectif, soit {bons / temps:.2f} par seconde : c'est le débit utile")
