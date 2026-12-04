---
name: lire-memoire
description: "Lire la mémoire du vault : index d'abord, puis UNIQUEMENT les fiches pertinentes au sujet. Jamais tout le vault. Usage: /lire-memoire <sujet ou question>"
user-invocable: true
allowed-tools: read_file bash
---

# /lire-memoire — Lecture ciblée du vault

Usage : `/lire-memoire <sujet>` ou `/lire-memoire <question>`

## Protocole (OBLIGATOIRE, dans cet ordre)

1. **Lire `vault/index.md` EN PREMIER** (≤ 80 lignes) — repérer les entrées pertinentes pour le sujet
2. **Lire UNIQUEMENT les fiches identifiées** dans l'index (pas tout le dossier connaissances/)
3. **Si le sujet concerne un projet** : lire aussi `vault/projets/<nom>/<nom>.md` (hub) puis les notes du projet citées
4. **Retourner un résumé actionnable** : ce qui existe déjà, ce qui manque, liens vers les fiches lues

## Règles

- **Jamais lire tout le vault** — taxe ④ (13-19× input/output), chaque Ko re-payé à chaque tour
- Index d'abord, notes ciblées ensuite — toujours
- Si aucune fiche ne couvre le sujet → le dire clairement ("pas de fiche sur X dans le vault")
- Ne pas inventer : si la fiche ne répond pas exactement, le signaler

## Exemple

```
/lire-memoire tauri v2 withGlobalTauri
→ lit index.md → trouve [[tauri-v2-withglobaltauri-sous-app]]
→ lit connaissances/tauri-v2-withglobaltauri-sous-app.md
→ retourne le résumé + le lien
```
