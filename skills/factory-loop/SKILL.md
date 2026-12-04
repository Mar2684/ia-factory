---
name: factory-loop
description: "Configurer les boucles /loop de la factory : vigie CI (toutes les 5 min) + rappel goût humain (toutes les 2h)"
user-invocable: true
allowed-tools: bash
---

# /factory-loop — Configurer les boucles récurrentes

Configure deux /loop via l'outil cron :

## 1. Vigie CI (toutes les 5 minutes)
```
Vérifie l'état du chantier : git status, dernière CI, stagnation ?
Si anomalie → escalade. Si nominal → rapport court.
```

## 2. Rappel goût (toutes les 2 heures)
```
Rappelle à l'humain que le goût de l'app est en attente (étape 6 de la boucle).
```

## Commandes

- `/factory-loop` → configure les deux loops
- `/factory-loop vigie` → seulement la vigie
- `/factory-loop rappel` → seulement le rappel
- `/factory-loop stop` → annule tous les loops de la session
