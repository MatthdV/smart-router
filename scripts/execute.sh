#!/bin/bash
# ──────────────────────────────────────────────────
# Smart Router — Auto-execution with Fallback
# Usage: ./execute.sh "task description" [options]
# ──────────────────────────────────────────────────

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAX_RETRIES="${SMART_ROUTER_MAX_RETRIES:-2}"

# Source the router
source "$SCRIPT_DIR/route.sh" 2>/dev/null || true

# Execute with OpenClaw
execute_with_model() {
    local model="$1"
    local task="$2"
    local timeout="${3:-120}"
    
    echo "🚀 Executing with: $model"
    
    # Try to execute via OpenClaw
    # This is a placeholder - actual implementation depends on OpenClaw's API
    # For now, we output the model recommendation
    echo ""
    echo "Recommended model: $model"
    echo "Task: $task"
    echo ""
    echo "To execute manually, use:"
    echo "  --model $model"
    
    return 0
}

# Main execution with fallback
execute_with_fallback() {
    local task="$1"
    local forced_tier="${2:-}"
    
    # Get routing decision
    local routing
    routing=$(bash "$SCRIPT_DIR/route.sh" "$task" ${forced_tier:+"$forced_tier"})
    
    local primary=$(echo "$routing" | grep "^primary:" | cut -d: -f2 | tr -d ' ')
    local fallback_chain=$(echo "$routing" | grep "^fallback:" | cut -d: -f2-)
    
    local models=("$primary" $fallback_chain)
    local attempt=0
    
    for model in "${models[@]}"; do
        attempt=$((attempt + 1))
        
        if [ $attempt -gt $((MAX_RETRIES + 1)) ]; then
            echo "❌ Max retries exceeded"
            return 1
        fi
        
        echo "Attempt $attempt: Trying $model..."
        
        # Try execution
        if execute_with_model "$model" "$task"; then
            echo "✅ Success with $model"
            return 0
        else
            echo "⚠️  Failed with $model, trying fallback..."
        fi
    done
    
    echo "❌ All models exhausted"
    return 1
}

# ── Main ──

show_help() {
    cat << 'USAGE'
Smart Router Execute — Auto-execution with Fallback

Usage:
  ./execute.sh "task description" [options]

Options:
  --premium, -p      Force premium tier
  --balanced, -b     Force balanced tier
  --economy, -e      Force economy tier
  --max-retries N    Max retry attempts (default: 2)
  --dry-run          Show routing without executing
  --help, -h         Show this help

Examples:
  ./execute.sh "Write a proposal" --premium
  ./execute.sh "Daily briefing" --dry-run
USAGE
}

main() {
    local task=""
    local forced_tier=""
    local dry_run=false
    
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --premium|-p) forced_tier="premium"; shift ;;
            --balanced|-b) forced_tier="balanced"; shift ;;
            --economy|-e) forced_tier="economy"; shift ;;
            --max-retries) MAX_RETRIES="$2"; shift 2 ;;
            --dry-run) dry_run=true; shift ;;
            --help|-h) show_help; exit 0 ;;
            *)
                if [ -z "$task" ]; then task="$1"; else task="$task $1"; fi
                shift
                ;;
        esac
    done
    
    if [ -z "$task" ]; then
        echo "Error: No task provided" >&2
        show_help
        exit 1
    fi
    
    if [ "$dry_run" = true ]; then
        bash "$SCRIPT_DIR/route.sh" "$task" ${forced_tier:+"$forced_tier"}
    else
        execute_with_fallback "$task" "$forced_tier"
    fi
}

main "$@"
