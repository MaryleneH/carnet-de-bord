"""Combien de mémoire, combien de conversations, à quelle vitesse, à quel prix ?
   python3 combien.py Qwen/Qwen3-8B                                    un modèle publié sur Hugging Face
   python3 combien.py Qwen/Qwen3-8B --bits 8 --carte H200 --tokens 8000 --cout 5"""
import argparse, json, urllib.error, urllib.request

CARTES = {  # mémoire (Go), débit de la mémoire (Go/s), calcul en 16 bits, sans creux (milliards d'opérations/s)
    "H100": (80, 3350, 989e3), "H200": (141, 4800, 989e3), "B200": (180, 8000, 2250e3), "A100": (80, 2039, 312e3)}

def lire(adresse):
    demande = urllib.request.Request("https://huggingface.co/" + adresse, headers={"User-Agent": "Mozilla/5.0"})
    try:
        return json.load(urllib.request.urlopen(demande, timeout=30))
    except urllib.error.HTTPError as e:
        raise SystemExit(f"Hugging Face répond {e.code}. 401 : nom faux, ou licence à accepter avec un compte. 429 : réessayez dans un moment.")

def octets_par_token(config, bits=16):
    """La place d'un token dans le cache : une clé et une valeur, par tête gardée et par couche d'attention."""
    if config.get("kv_lora_rank"):                                        # MLA, chez DeepSeek : un résumé par couche
        return config["num_hidden_layers"] * (config["kv_lora_rank"] + config["qk_rope_head_dim"]) * bits / 8
    tetes = config["num_attention_heads"]
    gardees = config.get("num_key_value_heads") or tetes                  # GQA : moins de têtes gardées que de têtes
    taille = config.get("head_dim") or config["hidden_size"] // tetes
    couches = [c for c in config.get("layer_types") or ["full_attention"] * config["num_hidden_layers"] if "linear" not in c]
    return 2 * len(couches) * gardees * taille * bits / 8

def parametres_lus(config, parametres):
    """Ce qu'un token demande de lire : tout, sauf dans un mélange d'experts, où la plupart des experts dorment."""
    experts = config.get("num_experts") or config.get("n_routed_experts") or config.get("num_local_experts")
    if not experts:
        return parametres
    couches = config["num_hidden_layers"] - config.get("first_k_dense_replace", 0)
    couches += config.get("mtp_num_hidden_layers") or config.get("num_nextn_predict_layers") or 0
    un_expert = 3 * config["hidden_size"] * (config.get("moe_intermediate_size") or config["intermediate_size"])
    return parametres - couches * (experts - config["num_experts_per_tok"]) * un_expert

def compter(parametres, lus, par_token, memoire, debit, calcul, bits=16, tokens=2000, marge=0.10):
    poids, cache = parametres * bits / 8 / 1e9, par_token * tokens / 1e9  # en Go
    place = memoire * (1 - marge) - poids
    n = max(0, int(place // cache))                                       # combien de conversations tiennent
    def par_passage(lot):                                                 # le plus lent des deux : lire la mémoire, ou calculer
        poids_lus = poids * lus / parametres if lot == 1 else poids       # à plusieurs, presque tous les experts servent
        return max((poids_lus + lot * cache) / debit, 2 * lus * lot / 1e9 / calcul)
    return {"poids": poids, "cache": cache, "place": place, "n": n,
            "seule": 1 / par_passage(1), "ensemble": n / par_passage(n) if n else 0, "chacune": 1 / par_passage(n) if n else 0}

if __name__ == "__main__":
    a = argparse.ArgumentParser()
    a.add_argument("modele"); a.add_argument("--carte", default="H100", choices=CARTES)
    a.add_argument("--bits", type=int, default=16, help="précision des poids")
    a.add_argument("--bits-cache", type=int, default=16)
    a.add_argument("--tokens", type=int, default=2000, help="longueur d'une conversation, question et réponse")
    a.add_argument("--cout", type=float, default=5.97, help="prix de la carte, en dollars par heure (une H100 chez Amazon, en octobre 2026)")
    o = a.parse_args()
    config = lire(f"{o.modele}/raw/main/config.json")
    config = config.get("text_config", config)
    parametres = lire(f"api/models/{o.modele}")["safetensors"]["total"]
    lus, par_token = parametres_lus(config, parametres), octets_par_token(config, o.bits_cache)
    r = compter(parametres, lus, par_token, *CARTES[o.carte], o.bits, o.tokens)
    print(f"{o.modele}, {parametres / 1e9:.1f} milliards de paramètres, sur une carte {o.carte}")
    if lus < parametres:
        print(f"  mélange d'experts : au plus {lus / 1e9:.0f} milliards servent à chaque token")
    print(f"  poids          {r['poids']:8.1f} Go en {o.bits} bits")
    print(f"  cache          {r['cache']:8.2f} Go par conversation de {o.tokens} tokens ({par_token / 1024:.0f} Kio par token)")
    if not r["n"]:
        raise SystemExit(f"  Le modèle ne tient pas : il manque {r['cache'] - r['place']:.0f} Go. Moins de bits, ou plusieurs cartes.")
    print(f"  conversations  {r['n']:8d} à la fois, dans les {r['place']:.0f} Go qui restent")
    print(f"  plafond        {r['seule']:8.0f} tokens/s pour une conversation seule, cache compris")
    print(f"                 {r['ensemble']:8.0f} tokens/s en tout, carte pleine : {r['chacune']:.0f} pour chacune")
    print(f"  prix           {o.cout / (3600 * r['ensemble']) * 1e6:8.2f} $ par million de tokens écrits, au mieux")
