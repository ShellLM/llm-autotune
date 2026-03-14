#!/usr/bin/env bash
# LLM Autotune - Automatic prompt enhancement and parameter tuning
# Combines category detection, specificity enhancement, and enumeration

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -z "$1" ] && [ -t 0 ]; then
    echo "Usage: $0 \"your prompt\" [--run]"
    echo "  --run  Execute with suggested parameters immediately"
    exit 1
fi

PROMPT="${*:-$(cat)}"
RUN_MODE=""

# Check for --run flag
if [[ "$PROMPT" == *"--run"* ]]; then
    RUN_MODE=1
    PROMPT="${PROMPT//--run/}"
fi

echo "═══════════════════════════════════════════════════════════════"
echo "LLM AUTOTUNE"
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo "📝 Original Prompt:"
echo "   $PROMPT"
echo ""

# Step 1: Get optimal parameters
echo "⚙️  Step 1: Parameter Detection..."
JSON_PARAMS=$(python3 "$SCRIPT_DIR/autoparams.py" "$PROMPT" 2>/dev/null || echo '{"category":"general","temperature":0.7,"top_p":1.0,"reasoning":"fallback"}')

CATEGORY=$(echo "$JSON_PARAMS" | jq -r '.category')
TEMP=$(echo "$JSON_PARAMS" | jq -r '.temperature')
TOP_P=$(echo "$JSON_PARAMS" | jq -r '.top_p')
REASONING=$(echo "$JSON_PARAMS" | jq -r '.reasoning')

echo "   Category: $CATEGORY"
echo "   Temperature: $TEMP"
echo "   Top-p: $TOP_P"
echo "   Reasoning: $REASONING"
echo ""

# Step 2: Enhance specificity
echo "🎯 Step 2: Specificity Enhancement..."
ENHANCED=$(bash "$SCRIPT_DIR/specificity_enhancer.sh" "$PROMPT" 2>&1)
DOMAIN=$(echo "$ENHANCED" | head -1 | sed 's/# Domain: //')
ENHANCED_PROMPT=$(echo "$ENHANCED" | tail -n +2)

echo "   Domain: $DOMAIN"
echo "   Enhanced: $ENHANCED_PROMPT"
echo ""

# Step 3: Add enumeration for code/technical domains
if [[ "$DOMAIN" == "code" ]] || [[ "$DOMAIN" == "planning" ]] || [[ "$DOMAIN" == "analysis" ]]; then
    echo "📋 Step 3: Enumeration Injection..."
    # Use existing enum_prompt if available
    if [ -f "$SCRIPT_DIR/enum_prompt.sh" ]; then
        FINAL_PROMPT=$(bash "$SCRIPT_DIR/enum_prompt.sh" "$ENHANCED_PROMPT" 2>/dev/null || echo "$ENHANCED_PROMPT")
    else
        # Simple enumeration for common cases
        case "$DOMAIN" in
            code)
                FINAL_PROMPT="$ENHANCED_PROMPT. Handle: empty input, invalid types, edge cases, errors."
                ;;
            planning)
                FINAL_PROMPT="$ENHANCED_PROMPT. Include: phases, prerequisites, verification, rollback."
                ;;
            analysis)
                FINAL_PROMPT="$ENHANCED_PROMPT. Include: metrics, baseline, recommendations."
                ;;
        esac
    fi
    echo "   Final: $FINAL_PROMPT"
else
    FINAL_PROMPT="$ENHANCED_PROMPT"
fi

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "📊 SUMMARY"
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo "Original: $PROMPT"
echo ""
echo "Final:    $FINAL_PROMPT"
echo ""
echo "Params:   temp=$TEMP, top_p=$TOP_P"
echo ""

# Run if requested
if [ "$RUN_MODE" ]; then
    echo "═══════════════════════════════════════════════════════════════"
    echo "🚀 EXECUTING..."
    echo "═══════════════════════════════════════════════════════════════"
    llm -m "${LLM_AUTOTUNE_MODEL:-gemini-3.1-pro-zen}" \
        -o temperature "$TEMP" \
        -o top_p "$TOP_P" \
        "$FINAL_PROMPT"
fi
