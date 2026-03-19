# 🧠 Smart Router

[![Bash](https://img.shields.io/badge/Bash-5.0+-blue.svg)](https://www.gnu.org/software/bash/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Intelligent multi-LLM router with automatic model selection and fallback cascade.

## 🎯 Features

- **Automatic Task Classification** : Detects complexity (simple/complex/code)
- **Smart Model Selection** : Chooses optimal LLM for each task
- **Fallback Cascade** : Auto-retry on rate limits/errors
- **Cost Optimization** : Tier-based routing (Premium/Balanced/Economy)

## 🏗️ Architecture

```
┌────────────────────────────────────────┐
│  TIER PREMIUM ($$$)                    │
│  ├── Claude 3.5 Sonnet                 │
│  └── Claude 3.5 Haiku                  │
├────────────────────────────────────────┤
│  TIER BALANCED ($$)                    │
│  ├── GPT-4o-mini                       │
│  └── Kimi 2.5                          │
├────────────────────────────────────────┤
│  TIER ECONOMY ($)                      │
│  └── Kimi 2.5 / DeepSeek               │
└────────────────────────────────────────┘
```

## 🚀 Usage

```bash
# Route task automatically
./scripts/route.sh "Write a business proposal"

# Force specific tier
./scripts/route.sh "Summarize this" --simple
./scripts/route.sh "Debug code" --complex

# JSON output
./scripts/route.sh "Task" --json
```

## 📊 Routing Logic

| Task Type | Keywords | Model |
|-----------|----------|-------|
| Complex | strategy, architecture, debug, proposal | Claude Sonnet |
| Code | code, refactor, review, implement | Claude Sonnet |
| Simple | search, summarize, brief, extract | GPT-4o-mini |
| Economy | list, find, get, check | Kimi 2.5 |

## 🔄 Fallback Chains

```
Claude Sonnet → Haiku → GPT-4o-mini → Kimi → DeepSeek
GPT-4o-mini → Kimi → DeepSeek
Kimi → DeepSeek
```

## 👨‍💻 Auteur

**Matthieu de Villele** - Automation & AI Engineer
- Portfolio: [matthieudevillele.com](https://matthieudevillele.com)
- LinkedIn: [linkedin.com/in/matthieu-devillele](https://linkedin.com/in/matthieu-devillele)

---

*Part of the AI Automation Toolkit.*
