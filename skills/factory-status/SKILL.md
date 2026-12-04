---
name: factory-status
description: "Voir l'état de la mission en cours : étape actuelle, livrables, coût estimé, /loop actifs"
user-invocable: true
allowed-tools: bash read_file
---

# /factory-status — État de la mission en cours

Affiche :
- Étape actuelle de la boucle (1-9)
- Fichiers modifiés (git status)
- Derniers commits
- Tests exécutés et résultats
- /loop actifs (vigie, rappel goût)
- Coût estimé de la mission (logs tokens session)
- Prochaines étapes

Lit : git log, git status, vault/projets/<nom>/etat.md, scheduled-loops.json
