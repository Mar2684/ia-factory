# Architecture IA Factory — CDC validé le 2026-12-03

## Boucle complète (9 étapes)

```
HUMAIN : idée
   ↓
① CADRAGE — fait par la SESSION PRINCIPALE (elle seule parle à l'humain)
   discute, maquette HTML, F1..Fn, CDC complet, « cadré »
   → vault/projets/<nom>/cadrage/v<n>.md
   ↓ la SESSION spawn directement chaque subagent dans l'ordre
② ARCHITECTE (spawné par la session)
   lit CDC + mémoire, plan technique (signatures = contrat)
   spawn ÉCLAIREUR pour technos sans fiche vault
   → plan dans vault/projets/<nom>/plan.md
   ↓
③ CODEUR (profil codeur, session neuve)
   branche feature/<nom>, lit CDC + plan + fiches UNIQUEMENT
   code tout en UNE grosse passe, CI verte, auto-test
   spawn ÉCLAIREUR si bloqué sur une lib
   ↓
④ EXAMINATEUR (profil examinateur)
   capteurs exécutés (CI, tests), F1..Fn vérifiés
   verdict PASS/FAIL avec preuves
   ↓
⑤ VÉRIFICATEUR UX (profil verificateur-ux)
   teste la VERSION UTILISATEUR (artefact prod : exe Tauri, APK, site déployé, CLI...)
   lancée via agent-desktop (MCP desktop_*), PAS le serveur dev
   snapshot → click → mesure → compare maquette
   verdict bloquant sur le mesurable
   ↓
⑥ GOÛT HUMAIN
   teste l'app, liste COMPLÈTE des retours (pas un par un)
   ↓
⑦ RETOUCHEUR (profil retoucheur, si retours)
   cahier de correction, 1 seul fix, preuve du fix
   ↓
⑧ MERGE manuel + push + ingest mémoire complet
   ↓
⑨ RAPPORT (coût, durée, livrables, apprentissages)
```

## Principes directeurs

1. CDC avant tout
2. Une grosse passe > petits tours (taxe ④)
3. Mémoire d'abord (vault/index.md en premier, /lire-memoire)
4. Écriture mémoire : /ecrire-memoire (ingest complet : note + index + log + liens)
5. Preuves exécutées seules
6. Capteur avant cerveau (CI déterministe)
7. Mono-chantier
8. Humain aux 3 portes (cadrage, goût, merge)
9. Économie par la structure, pas le modèle
10. /loop = UNIQUEMENT rappel goût (2h). PAS de vigie CI auto (interrompt les subagents)
11. agent-desktop pour la vérif UX réelle
12. Multi-projets : un dossier par projet, vault partagé
13. Garde-fous en dur (hooks pre_tool)

## Workflow Git

```
feature/<nom>  →  dev  →  main
   ↑              ↑        ↑
 codeur         merge     /factory-release vX.Y.Z (tag)
                agent      main = déployé/actif UNIQUEMENT
```

- Les agents codent sur `feature/*` et mergent sur `dev`
- `dev` = test d'installation par l'humain
- `main` = release uniquement, via `/factory-release vX.Y.Z` (numéro de version obligatoire)

## Choix validés

- **AGENTS.md à la racine de chaque projet = orchestrateur** : chargé auto dans chaque session Vibe du projet. Mistral Desktop = questions rapides, CLI = missions factory.
- **Skill /factory = simple déclencheur** qui pointe vers AGENTS.md

- **Mémoire** : vault séparé partagé (`~/Documents/vault/`), pas dans le repo projet
- **Accès mémoire agents CLI** : hook session_start injecte index + lecture fiches à la demande + digest inline dans TOML subagents
- **Éclaireur** : appelé à la demande par architecte ou codeur
- **agent-desktop** : MCP stdio (tools desktop_* hérités par les subagents) + digest INLINE dans le TOML (les subagents ne chargent PAS les skills)
- **Vérif UX** : teste la VERSION UTILISATEUR (artefact prod), jamais seulement le dev server
- **Orchestration** : la SESSION principale orchestre (les subagents ne peuvent pas spawn d'autres subagents)
- **/loop** : rappel goût uniquement (2h). JAMAIS de vigie CI auto — les loops se déclenchent quand la session est idle, même pendant un subagent
