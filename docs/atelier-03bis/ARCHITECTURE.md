# Architecture de l’assistant d’étude statistique sourcée

Support de la [séance 3 bis](../../cours/seance-03bis-cours.md). État documenté à la fin de la séance 3 et proposition pour la suite. Cette carte concerne le laboratoire. Le dépôt du carnet héberge les supports pédagogiques.

## Ce qui existe déjà dans le laboratoire

Le banc évalue le modèle sur des épreuves répétées. Le graphe prépare un texte pour une personne. Les deux utilisent la même enveloppe d’appel `llm.py` et le même mécanisme de journalisation et de rejeu.

```mermaid
flowchart TD
    F["Question et fiche vérifiée"] --> R["rediger"]
    R --> V["verifier"]
    V -->|Reprise automatique disponible et nécessaire| R
    V -->|Sinon| H["valider · Pause humaine"]
    H -->|Remarque| R
    H -->|Accord et contrôles sans anomalie| T["Texte validé"]
    R --> L["llm.py"]
    B["Banc de fiabilité"] --> L
    L --> J["Journal et rejeu des réponses"]
    B --> D["Rapport et décisions techniques"]
```

Le moteur sauvegarde l’état du fil dans SQLite. Le journal permet de retrouver une réponse déjà enregistrée si une même demande est relancée. La [panne de Q2](https://maryleneh.github.io/carnet-de-bord/cours/seance-03-cours.html#chapitre-12) illustre la différence.

## Ce que je propose de construire

```mermaid
flowchart TD
    A["Question, champ et méthode approuvés"] --> P["Projet de calcul versionné"]
    S["Version de la source"] --> C["Traitement testé"]
    P --> C
    C --> F["Registre des faits et relations"]
    F --> M["Contexte autorisé pour le modèle"]
    M --> T["Propositions de rédaction"]
    T --> V["Contrôle des relations"]
    F --> V
    V -->|À reprendre| T
    V -->|Conformes| R["Rendu des valeurs et du texte"]
    F --> G["Table de tracé, graphique et tableau"]
    G --> E["Épreuve complète"]
    R --> E
    E --> H["Contrôles et décision humaine"]
    H -->|Version approuvée| D["Diffusion et archive"]
```

Les reprises sont bornées. Si le défaut concerne la méthode ou la source, on remonte au calcul. Si une relation manque, on signale le défaut de couverture avant de demander une reformulation. Aucun remplacement silencieux d’une correction humaine.

## Contrats proposés

| Objet | Contenu minimal | Question de contrôle |
| --- | --- | --- |
| Spécification | Question, champ, période, méthode et révision | Qui a approuvé ce champ ? |
| Fait | Identifiant stable, valeur, unité, champ, période, origine et version | Valeur publiée, calculée ou estimée ? |
| Relation | Opération, identifiants par rôle, justification, version du registre | Quelle base rend cette part interprétable ? |
| Verdict | Entrée examinée, version du contrôleur, décision et motif | Peut-on rejouer le contrôle ? |
| Épreuve | Texte, figures, tableaux, registre utilisé et empreinte du livrable | La figure et la phrase citent-elles la même série ? |
| Accord | Identité habilitée, date, décision, empreintes et contrôles examinés | Cet accord concerne-t-il toujours cette épreuve ? |

**Exercice de lecture.** Pour `F10`, la proposition est `part(F09, F03, F10)`. La relation vient des définitions de la [fiche](https://maryleneh.github.io/carnet-de-bord/cours/seance-03-cours.html#annexe-a). Les montants affichés sont arrondis. Le fait de reconnaître la relation ne reconstitue pas le calcul d’origine.

## Ce qui doit pouvoir changer séparément

- **Modèle.** Conserver les contrats, reprendre le banc sur les questions de référence et examiner les nouvelles sorties.
- **Source ou traitement.** Produire un nouveau registre, identifier les passages touchés et demander un nouvel accord sur l’épreuve.
- **Charte.** Refaire le rendu, vérifier les légendes puis faire relire l’épreuve modifiée.
- **Hébergement.** Isoler le calcul, la journalisation et la diffusion. Seul le service chargé de diffuser reçoit les droits correspondants.

[Proposition de décision](adr-relations.md) · [Exercice Python](../../scripts/atelier_03bis.py)
