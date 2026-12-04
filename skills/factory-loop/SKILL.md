---
name: factory-loop
description: "Configurer les boucles /loop de la factory. UNE SEULE loop recommandée : le rappel goût humain (toutes les 2h). PAS de vigie CI automatique (risque d'interrompre un subagent en cours — les loops se déclenchent quand la session est idle, y compris pendant qu'un subagent tourne)."
user-invocable: true
allowed-tools: bash
---

# /factory-loop — Boucles de fond (ATTENTION aux interruptions)

## ⚠️ RÈGLE CRITIQUE : ne JAMAIS lancer de loop vigie CI pendant qu'un subagent tourne

Les `/loop` se déclenchent quand la session est **idle** — et la session principale est idle pendant qu'un subagent (codeur, etc.) travaille. Résultat : la loop interrompt le subagent et c'est la session principale qui reprend le job. **C'est une erreur connue, ne pas reproduire.**

La CI finale (GitHub Actions) suffit pour la vérification. Pas besoin de vigie en parallèle.

## ✅ La seule loop recommandée : rappel goût humain

Toutes les 2h, pendant la phase de goût humain (étape 6) :

```
Rappel : le goût humain est en attente. Teste l'app et donne ta liste complète de retours.
```

## Commandes

- `/factory-loop` → configure UNIQUEMENT le rappel goût (2h)
- `/factory-loop stop` → annule tous les loops de la session
- ❌ NE PAS lancer de loop vigie CI automatique

## Si vraiment besoin d'une vigie

Lancer manuellement, jamais en automatique, et uniquement quand aucun subagent n'est actif :
```
/loop every 5m vérifie git status et la dernière CI, rapporte sans agir
```
