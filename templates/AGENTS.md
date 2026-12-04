# AGENTS.md — template pour chaque projet logiciel produit par l'IA Factory

> Ce fichier est chargé automatiquement par Vibe CLI dans chaque session travaillant sur ce projet.

## 🎯 Projet

Nom : `<NOM_DU_PROJET>`
CDC : `vault/projets/<nom>/cadrage/v<n>.md`
Hub mémoire : `vault/projets/<nom>/<nom>.md`

## 📖 Lire d'abord

1. `vault/index.md` — index mémoire global (≤ 80 lignes)
2. `vault/projets/<nom>/cadrage/v<n>.md` — le CDC validé (F1..Fn)
3. Fiches connaissances pertinentes

## 🚫 RÈGLE DURE : pas de code avant cadrage validé

Un hook bloque `/factory` si aucun fichier `vault/projets/<nom>/cadrage/v*.md` contenant « cadré » n'existe. Ne tente pas de contourner.

## ⚡ Règles de la factory

- **Mémoire d'abord** : vault/index.md puis notes ciblées avant toute recherche
- **Session neuve par grosse étape** (taxe ④ : 13-19× input/output)
- **Mono-chantier** : branche feature/, code séquentiel, jamais parallèle
- **Committer avant de lancer** (leçon ㉗)
- **Preuves exécutées** : rien sans sortie observable
- **Humain aux 3 portes** : cadrage → goût → merge (manuel)
- **Modèle fort** : mistral-large-4 partout
- **Éclaireur à la demande** : spawn si bloqué sur une lib

## 🚫 Interdictions

- Clés API dans le code (hook secret-scan bloque)
- rm -rf, force push, reset hard (hook deny-dangerous bloque)
- mistral-medium-3.5 / codestral / medium-latest
- Merge automatique
- Rework un par un (protocole : liste complète + 1 fix)

## 🛠️ Stack

- Vibe CLI + subagents (profils dans ia-factory/agents/)
- agent-desktop (MCP) pour tester l'app réelle
- agent-browser pour le web
- GitHub : feature/* → dev → main

## 📁 Structure

```
<NOM>/
├── AGENTS.md          ← ce fichier
├── src/               ← code source
├── tests/             ← tests (découvrants : cargo test, npm test...)
├── releases/          ← artefacts lançables
├── .vibe/
│   └── hooks.toml     ← garde-fous factory
└── README.md
```
