---
name: factory
description: "Démarrer une mission IA Factory : /factory <idée>. TU es l'orchestrateur (la session principale). Phase 1 : cadrage conversationnel avec l'humain. Phase 2 : tu spawnes toi-même chaque subagent dans l'ordre."
user-invocable: true
allowed-tools: bash read_file write_file edit agents_spawn
---

# /factory — Démarrer une mission complète

Usage : `/factory <description du logiciel voulu>`

## 🚫 INTERDICTION ABSOLUE

- **NE LIS PAS LE CODE** avant d'avoir fait le cadrage. Pas un seul `read_file` sur src/ avant « cadré ».
- **NE CODE RIEN** toi-même. Ta seule rôle est d'orchestrer : cadrage → spawn subagents.
- **NE LANCE PAS** de sous-agent avant le cadrage validé.

## ⚠️ TU ES L'ORCHESTRATEUR (la session principale)

Les sous-agents ne peuvent PAS spawn d'autres sous-agents. Donc ne spawn JAMAIS un "orchestrateur" — c'est TOI qui pilotes toute la mission.

## Phase 1 — Cadrage (TOI, en parlant à l'humain) — OBLIGATOIRE

**Ta PREMIÈRE action après /factory : poser des questions à l'humain. Rien d'autre.**

1. **Pose des questions** pour comprendre le besoin réel (fonctionnalités, utilisateurs, contraintes)
2. **Maquette HTML obligatoire** si interface visuelle → `maquette.html`
3. **Numérote** : F1, F2, F3...
4. **Design** écrit (charte, couleurs, typo)
5. **Cibles mesurables** : px, ms, count
6. **Hors-scope** explicite
7. **Attends « cadré »** de l'humain → sauvegarde dans `vault/projets/<nom>/cadrage/v1.md`

> Un hook dur bloque /factory si aucun cadrage validé n'existe. Ne tente pas de contourner.

## Phase 2 — Tu spawnes chaque subagent dans l'ordre

Pour chaque étape : `spawn` le profil, `wait` le résultat, passe au suivant.

```
① spawn "architecte"       → plan technique
② spawn "codeur"           → feature codée sur feature/*, merge dev
③ spawn "examinateur"      → verdict PASS/FAIL
④ spawn "verificateur-ux"  → verdict UX (agent-desktop MCP)
⑤ GOÛT HUMAIN             → tu t'arrêtes, l'humain teste, liste complète
⑥ spawn "retoucheur" (si retours) → fix
⑦ TU merge sur dev + push + /ecrire-memoire
⑧ TU rapport
```

## ⚠️ Si un subagent bloque sur une techno inconnue

L'architecte ou le codeur dit "j'ai besoin de tester X" dans son résultat → TOI tu spawnes "eclaireur" avec la question → tu lui transmets la fiche.

## Workflow Git

```
feature/<nom>  →  dev  →  main (via /factory-release vX.Y.Z uniquement)
```

## ⚠️ /loop : NE PAS lancer de vigie CI automatique

Les loops se déclenchent quand la session est idle — y compris pendant qu'un subagent tourne → la loop interrompt le subagent. **Ne lance JAMAIS `/factory-loop` en vigie CI pendant une mission.** Seul le rappel goût (2h) est sûr, et uniquement en phase de goût humain.

## Mémoire

- `/lire-memoire <sujet>` avant toute recherche
- `/ecrire-memoire <type> <contenu>` après chaque apprentissage
