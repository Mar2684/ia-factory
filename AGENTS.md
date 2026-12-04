# AGENTS.md — IA Factory (le pattern lui-même)

Ce repo contient le pattern installable de l'IA Factory. On y travaille avec les mêmes règles que la factory applique aux projets logiciels.

## Règles

- CDC avant tout changement d'architecture
- Mémoire d'abord : `~/Documents/vault/index.md`
- Preuves exécutées : tout changement doit être testé
- Commit fréquent, messages clairs
- Pas de secret dans le repo
- **Une règle par ligne, explicite** : jamais d'implicite

## Qui fait quoi

| Étape | Qui | Comment |
|---|---|---|
| 1. Cadrage | **La session principale** | Conversation avec l'humain, maquette, F1..Fn, « cadré » |
| 2. Architecte | Subagent `architecte` | Spawné par la session |
| 3. Code | Subagent `codeur` | Spawné par la session |
| Éclaireur | Subagent `eclaireur` | Spawné par la session quand un subagent bloque |
| 4. Examen | Subagent `examinateur` | Spawné par la session |
| 5. Vérif UX | Subagent `verificateur-ux` | Spawné par la session, MCP `desktop_*` |
| 6. Goût | **L'humain** | Liste complète des retours |
| 7. Fix | Subagent `retoucheur` | Spawné par la session si retours |
| 8. Merge dev | **La session** | Jamais main directement |
| Release main | **L'humain** via `/factory-release vX.Y.Z` | main = déployé uniquement |

## ⚠️ RÈGLE FONDAMENTALE

**Les sous-agents ne peuvent pas spawn d'autres sous-agents.** La session principale orchestre tout. Ne spawn jamais un "orchestrateur".


## Structure

```
ia-factory/
├── README.md              ← guide complet
├── AGENTS.md              ← ce fichier
├── install.ps1            ← niveau MACHINE (une fois) : skills + agents + MCP dans ~/.vibe/
├── nouveau-projet.ps1     ← niveau PROJET : crée un logiciel prêt à coder
├── agents/                ← 7 profils TOML subagents actifs
│   ├── architecte.toml
│   ├── codeur.toml
│   ├── eclaireur.toml     ← à la demande
│   ├── examinateur.toml
│   ├── verificateur-ux.toml ← MCP agent-desktop
│   └── retoucheur.toml
├── skills/                ← 6 commandes slash
│   ├── factory/           ← /factory <idée> (cadrage session + spawn orchestrateur)
│   ├── factory-status/
│   ├── factory-loop/
│   ├── factory-release/   ← /factory-release vX.Y.Z (merge dev→main)
│   ├── lire-memoire/
│   └── ecrire-memoire/
├── hooks/hooks.toml       ← garde-fous copiés dans chaque projet
├── templates/AGENTS.md    ← template copié dans chaque projet
└── docs/
    ├── architecture.md    ← CDC détaillé
    └── bilan-complet.md   ← 27 leçons (12/11 → 1/12/2026)
```

## ⚠️ Le profil `cadrage.toml` n'existe plus comme subagent

Le cadrage conversationnel est fait par la **session principale** (seule capable de parler à l'humain). Ne spawn jamais un subagent pour le cadrage.
