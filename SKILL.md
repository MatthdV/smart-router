---
name: smart-router
description: Intelligent multi-LLM router that automatically selects the optimal model based on task complexity, cost constraints, and availability. Features automatic fallback cascade on rate limits or errors. Use when routing tasks to LLMs with criteria like complexity (simple vs complex), speed (fast vs thorough), cost (economical vs premium), or when needing resilient fallback chains. Triggers on model selection, routing decisions, or when explicit model choice is needed.
---

# Smart Router — Multi-LLM Intelligence Layer

Automatically routes tasks to the optimal LLM based on task characteristics, with intelligent fallback on failures.

## Available Models (Tiered)

### Tier 1 — Premium (Complex reasoning, quality priority)
| Model | Provider | Best For | Cost |
|-------|----------|----------|------|
| `anthropic/claude-3.5-sonnet` | Anthropic | Strategy, complex analysis, coding, writing | $$$ |
| `anthropic/claude-3.5-haiku` | Anthropic | Fast premium tasks | $$ |

### Tier 2 — Balanced (Speed + Quality)
| Model | Provider | Best For | Cost |
|-------|----------|----------|------|
| `openai/gpt-4o-mini` | OpenAI | Daily tasks, summaries, research | $ |
| `moonshot/kimi-k2.5` | Moonshot | General tasks, fallback | $ |

### Tier 3 — Economy (High volume, simple tasks)
| Model | Provider | Best For | Cost | Status |
|-------|----------|----------|------|--------|
| `deepseek/deepseek-chat` | DeepSeek | Simple queries, high volume | ¢ | ⏳ En attente d'activation |
| `moonshot/kimi-k2.5` | Moonshot | Fallback général | $ | ✅ Disponible |

## Task Classification

### Simple Tasks → Tier 2/3
- Web searches and summaries
- Daily briefings
- Newsletter processing
- Data extraction
- Quick Q&A

### Complex Tasks → Tier 1
- Business strategy
- Proposal writing
- Complex debugging
- Architecture design
- Multi-step reasoning

### Code Tasks → Tier 1 (Claude)
- Code review
- Architecture decisions
- Debugging complex issues
- Refactoring

## Usage

### Direct Model Selection
```bash
# Complex task - use Claude
--model anthropic/claude-3.5-sonnet

# Daily brief - use GPT-4o-mini
--model openai/gpt-4o-mini

# Fallback - use Kimi
--model moonshot/kimi-k2.5
```

### Using the Router Script
```bash
# Auto-detect and route
bash ~/.openclaw/workspace/skills/smart-router/scripts/route.sh "Your task description here"

# Force complexity level
bash ~/.openclaw/workspace/skills/smart-router/scripts/route.sh --complex "Complex task"
bash ~/.openclaw/workspace/skills/smart-router/scripts/route.sh --simple "Simple task"
```

## Fallback Cascade

Default fallback chain:
1. Primary model (based on task)
2. Same tier alternative
3. Lower tier backup
4. Ultimate fallback (Kimi or DeepSeek)

Example chains:
- Claude Sonnet → Claude Haiku → GPT-4o-mini → Kimi
- GPT-4o-mini → Kimi → DeepSeek
- Kimi → DeepSeek

## Environment Variables

```bash
# Set in ~/.bashrc or session
export SMART_ROUTER_DEFAULT_TIER="balanced"  # premium|balanced|economy
export SMART_ROUTER_FALLBACK_ENABLED="true"
export SMART_ROUTER_MAX_RETRIES="2"
```

## Cron/Automation Usage

For automated tasks (like daily briefs), always use Tier 2 models:
```bash
--model openai/gpt-4o-mini
```

For critical business tasks, use Tier 1:
```bash
--model anthropic/claude-3.5-sonnet
```
