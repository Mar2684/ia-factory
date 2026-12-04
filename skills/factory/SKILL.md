---
name: factory
description: "Lancer une mission IA Factory dans ce projet. Lis d'abord AGENTS.md à la racine — il contient le protocole complet de l'orchestrateur. Phase 1 : cadrage avec l'humain. Phase 2 : spawn des subagents."
user-invocable: true
allowed-tools: bash read_file write_file edit agents_spawn
---

# /factory — Lancer une mission

Usage : `/factory <idée ou instruction>`

## ⚠️ PROTOCOLE OBLIGATOIRE — tout est dans AGENTS.md à la racine

**Lis AGENTS.md maintenant.** Il définit que tu es l'orchestrateur et le protocole en 9 étapes.

Résumé (mais AGENTS.md fait foi) :

1. **Cadrage d'abord** (hook dur bloque sinon) : questions → maquette → F1..Fn → « cadré » → vault
2. **Puis spawn les subagents toi-même** : architecte → codeur → examinateur → verificateur-ux → (goût humain) → retoucheur
3. **Merge sur dev**, jamais main (`/factory-release vX.Y.Z` pour main)

🚫 Ne lis pas le code, ne code rien toi-même avant le cadrage.
