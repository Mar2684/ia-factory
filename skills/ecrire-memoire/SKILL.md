---
name: ecrire-memoire
description: "Écrire dans la mémoire du vault avec ingest complet : append ciblé + gabarit de fiche + index si nouvelle + log + liens [[...]] + zéro secret. Usage: /ecrire-memoire <type> <contenu>"
user-invocable: true
allowed-tools: read_file write_file edit bash
---

# /ecrire-memoire — Ingest complet dans le vault

Usage : `/ecrire-memoire <type> <titre> | <contenu>`

Types : `fiche` (connaissance transverse), `projet` (note projet), `log` (entrée log seule), `qr` (question-réponse)

## Protocole d'ingest complet (TOUTES les étapes, toujours)

### 1. Écrire/mettre à jour la note cible

- **Jamais de réécriture en bloc** : append en fin de fichier, ou retouche ciblée (edit sur la section concernée)
- **Fiche connaissance** → `vault/connaissances/<sujet>.md` avec gabarit :

```markdown
# <Sujet>

Date : AAAA-MM-JJ
Source : <projet/session>
Type : fiche | Q&R

## Problème
<une ligne>

## Preuve
```bash
$ <commande exacte>
<sortie exacte>
```

## Solution
<étapes concrètes>

## Pièges
- ...

## Voir aussi
- [[...]]
```

- **Note projet** → `vault/projets/<nom>/<note>.md` (etat.md, attentes.md, etc.)
- **Q&R** → fiche connaissances marquée `(Q&R)` OU section Décisions dans `projets/<nom>/etat.md`

### 2. Mettre à jour `vault/index.md`

- Si nouvelle fiche : ajouter UNE ligne dans la bonne section avec lien `[[...]]` + résumé
- Garder l'index ≤ 80 lignes
- Si projet : UNE ligne par projet vers son hub `[[projets/<nom>/<nom>|<nom>]]`

### 3. Ajouter une entrée dans `vault/log.md`

Format imposé, append en fin :

```markdown
## [AAAA-MM-JJ] <opération> | <titre>
- <fait 1>
- <fait 2>
- Notes : [[lien]]
```

### 4. Mettre à jour les pages liées

- Hub du projet si note projet
- Fiches citées en "Voir aussi"
- Toute page qui référence le concept modifié

### 5. Zéro secret

- Jamais de clé API, token, mot de passe dans le vault
- Le hook secret-scan bloque de toute façon

## Règles absolues

- Append + retouche ciblée, JAMAIS de réécriture en bloc
- Liens `[[...]]` systématiques
- Faits datés et sourcés
- Une page atomique par concept
- Toute écriture = note + index + log + pages liées (ingest COMPLET)
