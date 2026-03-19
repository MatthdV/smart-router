#!/bin/bash
# ──────────────────────────────────────────────────
# Smart Router — OpenClaw Integration Wrapper
# Usage: source this file or use smart_exec function
# ──────────────────────────────────────────────────

SMART_ROUTER_DIR="${HOME}/.openclaw/workspace/skills/smart-router"

# Main execution function
smart_exec() {
    local task=""
    local model_override=""
    local args=()
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --model)
                model_override="$2"
                shift 2
                ;;
            --premium|--complex)
                model_override="anthropic/claude-3.5-sonnet"
                shift
                ;;
            --balanced)
                model_override="openai/gpt-4o-mini"
                shift
                ;;
            --economy|--simple)
                model_override="deepseek/deepseek-chat"
                shift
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
    
    # If no model override, use router
    if [ -z "$model_override" ]; then
        local routing
        routing=$(bash "${SMART_ROUTER_DIR}/scripts/route.sh" "$task")
        model_override=$(echo "$routing" | grep "^primary:" | cut -d: -f2 | tr -d ' ')
        echo "🧠 Smart Router: Using $model_override"
    fi
    
    # Return the model for use with --model flag
    echo "$model_override"
}

# Quick aliases
alias ai-brain='echo "anthropic/claude-3.5-sonnet"'
alias ai-fast='echo "openai/gpt-4o-mini"'
alias ai-cheap='echo "deepseek/deepseek-chat"'
alias ai-fallback='echo "moonshot/kimi-k2.5"'

# Export functions
export -f smart_exec 2>/dev/null || true
