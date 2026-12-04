# 🏭 IA Factory

> Une software factory dans **Vibe CLI** — boucle de 9 étapes, 7 subagents spécialisés Mistral + cadrage par la session, mémoire LLM Wiki partagée, vérification UX réelle via agent-desktop.

[![GitHub](https://img.shields.io/badge/GitHub-Mar2684%2Fia--factory-black?logo=github)](https://github.com/Mar2684/ia-factory)
[![Branches](https://img.shields.io/badge/branches-main%20%7C%20dev-blue)]()

---

## 🎯 Le concept

Une idée → **AGENTS.md à la racine du projet** fait de chaque session Vibe un **orchestrateur** → boucle de 9 étapes → livrable testé, goûté, mergé manuellement.

Mistral Desktop = questions rapides. Vibe CLI dans le projet = missions factory (AGENTS.md guide automatiquement).

```
idée → ①cadrage (TOI, la session) → spawn ②orchestrateur → ③codeur → ④examinateur → ⑤vérif UX → ⑥goût humain → ⑦fix → ⑧merge dev → ⑨rapport
                                          ↓ éclaireur (à la demande)
                              mémoire vault (apprend de chaque mission)
```

## 🚀 Installation rapide

### 1. Machine (une seule fois)

```powershell
git clone https://github.com/Mar2684/ia-factory.git $env:USERPROFILE\ia-factory
cd $env:USERPROFILE\ia-factory
.\install.ps1          # installe skills + agents + MCP agent-desktop dans ~/.vibe/
# puis dans Vibe CLI : /reload
```

**Prérequis** : `npm install -g agent-desktop` (binaire Windows pour la vérif UX).

### 2. Nouveau projet (à chaque logiciel)

```powershell
cd $env:USERPROFILE\ia-factory
.\nouveau-projet.ps1 -Nom "mon-app" -GitHub "Mar2684/mon-app"
```

Ça crée automatiquement : dossier + structure, `AGENTS.md`, `.vibe/hooks.toml`, git (main+dev), hub dans le vault mémoire, premier commit.

### 3. Lancer une mission

```bash
cd $env:USERPROFILE\Documents\Projets\mon-app
# dans Vibe CLI :
/factory Je veux une app qui fait X
```

---

## 📋 Commandes disponibles

| Commande | Rôle |
|---|---|
| `/cadrage <idée>` | Cadrage (questions + maquette + F1..Fn + « cadré ») |
| `/factory` | Production après cadrage validé (spawn subagents) |
| `/factory-status` | État de la mission en cours |
| `/factory-loop` | Configure vigie CI (5 min) + rappel goût (2h) |
| `/factory-release v1.2.3` | Merge dev → main avec tag (main = déployé uniquement) |
| `/lire-memoire <sujet>` | Lit le vault : index d'abord, fiches ciblées uniquement |
| `/ecrire-memoire <type> <contenu>` | Écrit dans le vault (ingest complet : note + index + log + liens) |

## 🌿 Workflow Git

```
feature/<nom>  →  dev  →  main
   codeur         merge    /factory-release vX.Y.Z (tag + push)
                  ↑        main = déployé/actif UNIQUEMENT
              test install
```

## 🤖 Les 6 subagents (la session principale EST l'orchestrateur)

> Les sous-agents ne peuvent pas spawn d'autres sous-agents. La session orchestre tout.

| Profil | Rôle | Spawné par |
|---|---|---|
| `architecte` | Plan technique | la session |
| `codeur` | Grosse passe sur `feature/*` | la session |
| `eclaireur` | Teste une techno, fiche vault | la session (à la demande) |
| `examinateur` | Revue PASS/FAIL | la session |
| `verificateur-ux` | agent-desktop teste l'app | la session |
| `retoucheur` | 1 fix avec preuve | la session |


## 🧠 Mémoire (vault LLM Wiki)

Vault partagé dans `~/Documents/vault/` :

```
vault/
├── index.md              ← ≤ 80 lignes, lu EN PREMIER (injecté auto par hook)
├── log.md                ← append-only, format ## [date] op | titre
├── connaissances/        ← fiches à preuve (problème/preuve/solution)
├── projets/<nom>/        ← hub par projet + cadrage/ + etat.md
└── _gabarits/            ← templates
```

Règles : liens `[[...]]` systématiques, jamais de réécriture en bloc, zéro secret, ingest complet à chaque écriture.

## 🔁 Les /loop

> ⚠️ **Ne JAMAIS lancer de vigie CI en loop automatique** : les loops se déclenchent quand la session est idle, y compris pendant qu'un subagent code → la loop interrompt le codeur. La CI GitHub Actions finale suffit.

- **Rappel goût** (seul recommandé) : toutes les 2h, notifie que le goût humain est en attente — uniquement en phase de goût


## 🔒 Garde-fous (hooks durs dans `.vibe/hooks.toml`)

- `deny-dangerous-bash` : bloque `rm -rf`, `git push --force`, `git reset --hard`
- `secret-scan` : bloque les clés API dans le code
- `commit-before-mission` : worktree propre obligatoire avant mission
- `inject-vault-index` : injecte `vault/index.md` dans le contexte au démarrage

## 📁 Structure du repo

```
ia-factory/
├── install.ps1            ← niveau machine (skills + agents + MCP)
├── nouveau-projet.ps1     ← niveau projet (crée un logiciel prêt à coder)
├── agents/                ← 8 profils TOML subagents
├── skills/                ← 6 commandes slash Vibe
├── hooks/hooks.toml       ← garde-fous copiés dans chaque projet
├── templates/AGENTS.md    ← template copié dans chaque projet
└── docs/
    ├── architecture.md    ← CDC de la factory
    └── bilan-complet.md   ← 27 leçons apprises (12/11 → 1/12/2026)
```

## 📚 Docs

- [Architecture détaillée](docs/architecture.md) — la boucle en 9 étapes, les choix validés
- [Bilan complet](docs/bilan-complet.md) — 3 ères, 27 leçons, tous les échecs et succès

## 🤝 Contribuer

Fork, clone, expérimente, PR sur `dev`. `main` = releases uniquement.

---

*Construit avec Mistral Vibe CLI + agents Mistral Large 4 + agent-desktop MCP*
