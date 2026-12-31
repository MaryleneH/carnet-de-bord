"""Un moteur d'inférence en cent lignes : Qwen3-0.6B, avec numpy pour seul outil de calcul.
   pip install numpy "tokenizers>=1"
   python3 moteur.py qwen3-0.6b "À quoi sert un jardin botanique ?"     (ajoutez « sans » pour couper le cache)"""
import json, sys, time
import numpy as np
from tokenizers import Tokenizer

# 1. LIRE LES POIDS. Un fichier safetensors : la longueur du sommaire, le sommaire en JSON, puis les nombres.
def lire_poids(chemin):
    with open(chemin, "rb") as f:
        n = int.from_bytes(f.read(8), "little")
        sommaire = json.loads(f.read(n))
    octets, poids = np.memmap(chemin, np.uint8, "r", offset=8 + n), {}
    for nom, t in sommaire.items():
        if nom != "__metadata__":
            debut, fin = t["data_offsets"]           # bf16 : les 16 premiers bits d'un nombre écrit sur 32
            bits = octets[debut:fin].view(np.uint16).astype(np.uint32) << 16
            poids[nom] = bits.view(np.float32).reshape(t["shape"])
    return poids

def normer(x, echelle):
    return x / np.sqrt((x * x).mean(-1, keepdims=True) + 1e-6) * echelle

def tourner(x, positions, base=1e6):
    """La position d'un token est écrite dans ses requêtes et ses clés, par une rotation (RoPE)."""
    demi = x.shape[-1] // 2
    angles = positions[:, None, None] * base ** (-np.arange(demi, dtype=np.float32) / demi)
    a, b = x[..., :demi], x[..., demi:]
    return np.concatenate([a * np.cos(angles) - b * np.sin(angles), a * np.sin(angles) + b * np.cos(angles)], -1)

# 2. LE CACHE KV. Pour chaque couche, les clés K et les valeurs V de tous les tokens déjà lus.
class Cache:
    def __init__(self, couches, tetes, taille, places=4096):
        self.K = np.zeros((couches, places, tetes, taille), np.float32)
        self.V = np.zeros_like(self.K)
        self.lus = 0                                 # combien de tokens sont déjà là

class Moteur:
    def __init__(self, dossier):
        c = json.load(open(f"{dossier}/config.json"))
        p = lire_poids(f"{dossier}/model.safetensors")
        self.couches, self.tetes, self.tetes_kv, self.taille = c["num_hidden_layers"], c["num_attention_heads"], c["num_key_value_heads"], c["head_dim"]
        self.table, self.norme = p["model.embed_tokens.weight"], p["model.norm.weight"]
        noms = {"q": "self_attn.q_proj", "k": "self_attn.k_proj", "v": "self_attn.v_proj", "o": "self_attn.o_proj",
                "qn": "self_attn.q_norm", "kn": "self_attn.k_norm", "n1": "input_layernorm", "n2": "post_attention_layernorm",
                "porte": "mlp.gate_proj", "monte": "mlp.up_proj", "descend": "mlp.down_proj"}
        self.w = [{k: p[f"model.layers.{i}.{nom}.weight"] for k, nom in noms.items()} for i in range(self.couches)]

    def cache(self):
        return Cache(self.couches, self.tetes_kv, self.taille)

    # 3. UN PASSAGE. On lit n tokens d'un coup, on range leurs clés et leurs valeurs, on note chaque suite possible.
    def passer(self, tokens, cache, toutes=False):
        n, avant = len(tokens), cache.lus
        apres, positions = avant + n, np.arange(avant, avant + n, dtype=np.float32)
        x = self.table[tokens]
        futur = np.triu(np.full((n, apres), -np.inf, np.float32), avant + 1)    # un token ne voit pas la suite
        for i, w in enumerate(self.w):
            h = normer(x, w["n1"])
            q = normer((h @ w["q"].T).reshape(n, self.tetes, self.taille), w["qn"])
            k = normer((h @ w["k"].T).reshape(n, self.tetes_kv, self.taille), w["kn"])
            v = (h @ w["v"].T).reshape(n, self.tetes_kv, self.taille)
            cache.K[i, avant:apres], cache.V[i, avant:apres] = tourner(k, positions), v
            K, V = cache.K[i, :apres], cache.V[i, :apres]
            groupe = self.tetes // self.tetes_kv                                # GQA : une clé sert à deux requêtes
            K, V = np.repeat(K, groupe, 1).transpose(1, 2, 0), np.repeat(V, groupe, 1).transpose(1, 0, 2)
            notes = tourner(q, positions).transpose(1, 0, 2) @ K / self.taille ** 0.5 + futur
            parts = np.exp(notes - notes.max(-1, keepdims=True))
            parts /= parts.sum(-1, keepdims=True)                               # l'attention : des parts, de somme 1
            x = x + (parts @ V).transpose(1, 0, 2).reshape(n, -1) @ w["o"].T
            h = normer(x, w["n2"])
            porte = h @ w["porte"].T
            x = x + (porte / (1 + np.exp(np.minimum(-porte, 60))) * (h @ w["monte"].T)) @ w["descend"].T
        cache.lus = apres
        return normer(x if toutes else x[-1:], self.norme) @ self.table.T

# 4. ÉCRIRE. Lire la question en un passage (prefill), puis ajouter un token par passage (decode).
GABARIT = "<|im_start|>user\n{}<|im_end|>\n<|im_start|>assistant\n<think>\n\n</think>\n\n"

def ecrire(moteur, tokens, combien, avec_cache=True, fin=None):
    cache, sortie, durees = moteur.cache(), [], []
    while len(sortie) < combien and sortie[-1:] != [fin]:
        depart = time.perf_counter()
        if not avec_cache:
            cache, a_lire = moteur.cache(), tokens + sortie                     # on oublie tout, et on relit tout
        else:
            a_lire = sortie[-1:] or tokens                                      # le premier passage lit la question
        sortie.append(int(moteur.passer(a_lire, cache)[-1].argmax()))           # le token le mieux noté
        durees.append(time.perf_counter() - depart)
    return sortie, durees

if __name__ == "__main__":
    dossier, texte = sys.argv[1], sys.argv[2]
    mots, moteur = Tokenizer.from_file(f"{dossier}/tokenizer.json").compile(), Moteur(dossier)
    tokens, fin = mots.encode(GABARIT.format(texte)).ids, mots.encode("<|im_end|>").ids[0]
    sortie, durees = ecrire(moteur, tokens, 60, "sans" not in sys.argv[3:], fin)
    print(mots.decode(sortie))
    print(f"\n{len(tokens)} tokens lus. Premier token : {durees[0] * 1000:.0f} ms. "
          f"Les suivants : {np.mean(durees[1:]) * 1000:.0f} ms chacun, le dernier {durees[-1] * 1000:.0f} ms.")
