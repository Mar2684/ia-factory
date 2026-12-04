---
name: factory-release
description: "Merger dev → main avec un numéro de version obligatoire. Usage: /factory-release v1.2.3 — crée un tag, merge, pousse. main = déployé/actif uniquement."
user-invocable: true
allowed-tools: bash
---

# /factory-release — Release sur main avec version

Usage : `/factory-release v1.2.3`

## Protocole

1. **Vérifier** : être sur `dev`, worktree propre, CI verte sur dev
2. **Vérifier le numéro de version** : format `vMAJOR.MINOR.PATCH` obligatoire
3. **Merger** : `git checkout main && git merge --no-ff dev -m "Release v1.2.3"`
4. **Tagger** : `git tag -a v1.2.3 -m "Release v1.2.3"`
5. **Pousser** : `git push origin main && git push origin v1.2.3`
6. **Retourner sur dev** : `git checkout dev`
7. **Ingest mémoire** : entrée dans vault/log.md + mise à jour etat.md du projet

## Règles

- `main` = déployé et actif UNIQUEMENT
- `dev` = développement, tests d'installation
- Jamais de merge sur main sans numéro de version
- Jamais de force push sur main
- Le merge sur main est TOUJOURS manuel (cette commande)

## Workflow git de la factory

```
feature/<nom>  →  dev  →  main (via /factory-release vX.Y.Z uniquement)
   ↑              ↑        ↑
 codeur         merge     tag + déployé
                agent
```
