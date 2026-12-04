---
name: factory
description: "Lancer la production après cadrage validé : /factory. Le hook bloque si aucun cadrage 'cadré' n'existe — lance /cadrage d'abord. TU spawn les subagents dans l'ordre."
user-invocable: true
allowed-tools: bash read_file write_file edit agents_spawn
---

# /factory — Lancer la production (après /cadrage)

Usage : `/factory` (le cadrage doit exister et être validé)

## ⚠️ PRÉREQUIS : cadrage validé

Le hook `factory-cadrage-gate` bloque cette commande si aucun fichier `vault/projets/<nom>/cadrage/v*.md` ne contient « cadré ». Si bloqué → lance `/cadrage <idée>` d'abord.

## PROTOCOLE (AGENTS.md à la racine fait foi)

Tu es l'orchestrateur. Le cadrage existe. Passe à la production :

```
① spawn "architecte"       → plan technique
② spawn "codeur"           → feature sur feature/<nom>, merge dev, CI verte
③ spawn "examinateur"      → verdict PASS/FAIL
④ spawn "verificateur-ux"  → teste l'artefact utilisateur (version prod)
⑤ GOÛT HUMAIN             → t'arrêter, l'humain teste
⑥ spawn "retoucheur" (si retours)
⑦ TU merge dev + push + /ecrire-memoire
⑧ TU rapport
```

🚫 Ne lis pas le code toi-même. Ne code pas. Spawn les subagents.
