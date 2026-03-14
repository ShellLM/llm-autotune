#!/bin/bash

# autoprompt.sh - Automated parameter selection for LLM prompts

if [ -z "$1" ]; then
    echo "Usage: $0 \"your prompt\" [model]"
    exit 1
fi

PROMPT="$1"
TARGET_MODEL="${2:-gemini-3.1-pro-zen}" # Default to a strong model

# 1. Get suggested parameters from the judge
JSON_PARAMS=$(python3 /home/thomas/ai/experiments/autoparams.py "$PROMPT")

# 2. Parse parameters (requires jq)
CATEGORY=$(echo "$JSON_PARAMS" | jq -r '.category')
TEMP=$(echo "$JSON_PARAMS" | jq -r '.temperature')
TOP_P=$(echo "$JSON_PARAMS" | jq -r '.top_p')
REASONING=$(echo "$JSON_PARAMS" | jq -r '.reasoning')

if [ "$CATEGORY" == "null" ] || [ -z "$CATEGORY" ]; then
    echo "Error: Failed to get parameters. JSON was:"
    echo "$JSON_PARAMS"
    exit 1
fi

echo "---"
echo "Target Model: $TARGET_MODEL"
echo "Category: $CATEGORY"
echo "Reasoning: $REASONING"
echo "Selected Params: temp=$TEMP, top_p=$TOP_P"
echo "---"

# 3. Execute the target command
llm -m "$TARGET_MODEL" -o temperature "$TEMP" -o top_p "$TOP_P" "$PROMPT"
