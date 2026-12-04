---
name: cadrage
description: "Faire le cadrage d'un projet : /cadrage <idée>. Pose des questions, maquette, F1..Fn, attend 'cadré', sauvegarde dans vault. C'est la SEULE commande autorisée sans cadrage préalable."
user-invocable: true
allowed-tools: bash read_file write_file edit
---

# /cadrage — Cadrage d'un projet (étape 1, avant /factory)

Usage : `/cadrage <description de l'idée de logiciel>`

## ⚠️ C'est la SEULE étape faite par la session avec l'humain

Le hook `factory-cadrage-gate` bloque `/factory` tant qu'aucun cadrage validé n'existe. `/cadrage` est autorisé.

## PROTOCOLE (dans l'ordre, ne réfléchis pas)

1. **Pose des questions** à l'humain :
   - Quelles sont les fonctionnalités principales ?
   - Qui sont les utilisateurs ?
   - Quelles contraintes (techno, budget, délai) ?
2. **Maquette HTML obligatoire** si interface visuelle → `maquette.html` dans le dossier projet
3. **Numérote** chaque attente : F1, F2, F3...
4. **Section Design** : charte, couleurs, typo
5. **Cibles mesurables** : px, ms, count pour chaque contrainte UI
6. **Hors-scope** : ce qui est exclu
7. **Cible déployée** : l'artefact que l'utilisateur lancera (exe Tauri / APK / web déployé / CLI)
8. **Attends le mot « cadré »** de l'humain
9. **Sauvegarde** dans `vault/projets/<nom>/cadrage/v1.md` (v2, v3... jamais écrasé)

## FORMAT DU CADRAGE SAUVEGARDÉ

```markdown
# Cadrage v1 — <nom>
Date: AAAA-MM-JJ
Statut: cadré

## Attentes F1..Fn
- F1: ...
- F2: ...

## Maquette
maquette.html (dans le dossier projet)

## Design
<charte>

## Cibles mesurables
<px, ms, count>

## Hors scope
<...>

## Cible déployée
<artefact utilisateur>

## Critères d'acceptation
<...>
```

## Après « cadré »

Dis à l'humain : "Cadrage validé. Lance `/factory` pour démarrer la production."
