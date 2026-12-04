---
name: factory
description: "Démarrer une mission IA Factory : /factory <idée>. Phase 1 : TU fais le cadrage conversationnel avec l'humain (questions + maquette + F1..Fn + 'cadré'). Phase 2 : tu spawnes l'orchestrateur qui pilote les étapes 2-9."
user-invocable: true
allowed-tools: bash read_file write_file edit agents_spawn
---

# /factory — Démarrer une mission complète

Usage : `/factory <description du logiciel voulu>`

## ⚠️ RÈGLE ABSOLUE : deux phases, ne fais PAS tout toi-même

### Phase 1 — TU (la session principale) fais le CADRAGE conversationnel

Un subagent ne peut PAS parler à l'humain. Donc le cadrage, c'est TOI qui le fais :

1. **Pose des questions** à l'humain pour comprendre le besoin réel
2. **Maquette HTML obligatoire** si l'app a une interface visuelle → `maquette.html`
3. **Numérote** chaque attente : F1, F2, F3...
4. **Section Design** écrite (charte, couleurs, typo) pour tout élément visible neuf
5. **Cibles mesurables** : px, ms, count pour chaque contrainte UI
6. **Hors-scope** explicite
7. **Attends le mot « cadré »** de l'humain → sauvegarde dans `vault/projets/<nom>/cadrage/v1.md`

### Phase 2 — Tu spawnes l'ORCHESTRATEUR (ne fais rien d'autre toi-même)

``` 
spawn profil "orchestrateur" avec le message :
"CDC validé dans vault/projets/<nom>/cadrage/v1.md. Lance les étapes 2-9 :
architecte → codeur → examinateur → vérificateur-ux → goût humain → retoucheur → merge dev → rapport."
```

L'orchestrateur spawne lui-même les autres subagents (architecte, codeur, etc.).

## Workflow Git

```
feature/<nom>  →  dev  →  main (via /factory-release vX.Y.Z uniquement)
```

## Mémoire

- `/lire-memoire <sujet>` avant toute recherche
- `/ecrire-memoire <type> <contenu>` après chaque apprentissage
