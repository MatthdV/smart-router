#!/bin/bash
# ──────────────────────────────────────────────────
# Smart Router — Multi-LLM Routing with Fallback
# Usage: ./route.sh [options] "task description"
# ──────────────────────────────────────────────────

set -euo pipefail

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_TIER="${SMART_ROUTER_DEFAULT_TIER:-balanced}"
FALLBACK_ENABLED="${SMART_ROUTER_FALLBACK_ENABLED:-true}"
MAX_RETRIES="${SMART_ROUTER_MAX_RETRIES:-2}"

# Model definitions
TIER_PREMIUM=("anthropic/claude-3.5-sonnet" "anthropic/claude-3.5-haiku")
TIER_BALANCED=("openai/gpt-4o-mini" "moonshot/kimi-k2.5")
TIER_ECONOMY=("moonshot/kimi-k2.5")  # DeepSeek ajouté quand activé

# Task keywords for classification
COMPLEX_KEYWORDS="strategy|architecture|design|debug|complex|analyze|review|proposal|proposition|business|reasoning|creative|write.*article|write.*post|essay|rédige|rédiger|stratégie|commercial|vente|offre|devis"
SIMPLE_KEYWORDS="search|summarize|brief|daily|newsletter|extract|list|quick|simple|find|get|check|status|résume|résumé|actualités|news|quotidien"
CODE_KEYWORDS="code|debug|refactor|review|architecture|implement|function|class|module"

# ── Helpers ──

detect_complexity() {
    local task="$1"
    local task_lower=$(echo "$task" | tr '[:upper:]' '[:lower:]')
    
    # Check for code tasks first (always premium)
    if echo "$task_lower" | grep -qiE "$CODE_KEYWORDS"; then
        echo "premium"
        return
    fi
    
    # Check for complex tasks
    if echo "$task_lower" | grep -qiE "$COMPLEX_KEYWORDS"; then
        echo "premium"
        return
    fi
    
    # Check for simple tasks
    if echo "$task_lower" | grep -qiE "$SIMPLE_KEYWORDS"; then
        echo "economy"
        return
    fi
    
    # Default to balanced
    echo "$DEFAULT_TIER"
}

get_models_for_tier() {
    local tier="$1"
    case "$tier" in
        premium) echo "${TIER_PREMIUM[*]}" ;;
        balanced) echo "${TIER_BALANCED[*]}" ;;
        economy) echo "${TIER_ECONOMY[*]}" ;;
        *) echo "${TIER_BALANCED[*]}" ;;
    esac
}

get_fallback_chain() {
    local primary="$1"
    local chain=""
    
    # Build fallback chain based on primary model
    case "$primary" in
        "anthropic/claude-3.5-sonnet")
            chain="anthropic/claude-3.5-haiku openai/gpt-4o-mini moonshot/kimi-k2.5 deepseek/deepseek-chat"
            ;;
        "anthropic/claude-3.5-haiku")
            chain="openai/gpt-4o-mini moonshot/kimi-k2.5 deepseek/deepseek-chat"
            ;;
        "openai/gpt-4o-mini")
            chain="moonshot/kimi-k2.5 deepseek/deepseek-chat"
            ;;
        "moonshot/kimi-k2.5")
            chain="deepseek/deepseek-chat"
            ;;
        "deepseek/deepseek-chat")
            chain="moonshot/kimi-k2.5"
            ;;
        *)
            chain="openai/gpt-4o-mini moonshot/kimi-k2.5"
            ;;
    esac
    
    echo "$chain"
}

route_task() {
    local task="$1"
    local forced_tier="${2:-}"
    
    local tier
    if [ -n "$forced_tier" ]; then
        tier="$forced_tier"
    else
        tier=$(detect_complexity "$task")
    fi
    
    local models=($(get_models_for_tier "$tier"))
    local primary="${models[0]}"
    
    echo "primary:$primary"
    echo "tier:$tier"
    echo "fallback:$(get_fallback_chain "$primary")"
}

# ── Main ──

show_help() {
    cat << 'USAGE'
Smart Router — Multi-LLM Task Router

Usage:
  ./route.sh [options] "task description"

Options:
  --premium, -p      Force premium tier (Claude)
  --balanced, -b     Force balanced tier (GPT-4o-mini)
  --economy, -e      Force economy tier (DeepSeek)
  --simple, -s       Alias for --economy
  --complex, -c      Alias for --premium
  --json, -j         Output as JSON
  --help, -h         Show this help

Examples:
  ./route.sh "Write a business proposal"           # Auto-detects premium
  ./route.sh --simple "Summarize this article"     # Forces economy
  ./route.sh --complex "Debug this code"           # Forces premium
  ./route.sh -j "Daily briefing"                   # JSON output

Environment Variables:
  SMART_ROUTER_DEFAULT_TIER    Default: balanced
  SMART_ROUTER_FALLBACK_ENABLED Default: true
  SMART_ROUTER_MAX_RETRIES     Default: 2
USAGE
}

main() {
    local task=""
    local forced_tier=""
    local json_output=false
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --premium|-p|--complex|-c)
                forced_tier="premium"
                shift
                ;;
            --balanced|-b)
                forced_tier="balanced"
                shift
                ;;
            --economy|-e|--simple|-s)
                forced_tier="economy"
                shift
                ;;
            --json|-j)
                json_output=true
                shift
                ;;
            --help|-h)
                show_help
                exit 0
                ;;
            *)
                if [ -z "$task" ]; then
                    task="$1"
                else
                    task="$task $1"
                fi
                shift
                ;;
        esac
    done
    
    if [ -z "$task" ]; then
        echo "Error: No task description provided" >&2
        show_help
        exit 1
    fi
    
    # Route the task
    local result
    result=$(route_task "$task" "$forced_tier")
    
    if [ "$json_output" = true ]; then
        local primary=$(echo "$result" | grep "^primary:" | cut -d: -f2)
        local tier=$(echo "$result" | grep "^tier:" | cut -d: -f2)
        local fallback=$(echo "$result" | grep "^fallback:" | cut -d: -f2-)
        
        cat << JSON
{
  "task": "$task",
  "primary_model": "$primary",
  "tier": "$tier",
  "fallback_chain": [$(echo "$fallback" | tr ' ' '\n' | sed 's/^/"/' | sed 's/$/"/' | tr '\n' ',' | sed 's/,$//')],
  "routing_reason": "$(case "$tier" in premium) echo "Complex task detected" ;; economy) echo "Simple task detected" ;; *) echo "Default routing" ;; esac)"
}
JSON
    else
        echo "🧠 Smart Router Decision"
        echo "========================"
        echo ""
        echo "Task: $task"
        echo ""
        echo "$result" | while IFS=: read -r key value; do
            case "$key" in
                primary) echo "✅ Primary Model: $value" ;;
                tier) echo "📊 Tier: $(echo "$value" | tr '[:lower:]' '[:upper:]')" ;;
                fallback) 
                    echo "🔄 Fallback Chain:"
                    for model in $value; do
                        echo "   → $model"
                    done
                    ;;
            esac
        done
    fi
}

main "$@"
