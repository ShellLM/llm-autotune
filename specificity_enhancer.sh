#!/usr/bin/env bash
# Specificity Enhancer - Transforms abstract prompts into explicit ones
# v3: Reordered domain detection for better accuracy

detect_domain() {
    local prompt="$1"
    
    # Planning (highest priority - action verbs)
    if echo "$prompt" | grep -qiE '\b(plan|deploy|strategy|roadmap|process|workflow|pipeline|migration|rollout|release|launch)\b'; then
        echo "planning"
        return
    fi
    
    # Analysis (before code to catch "review code", "analyze function")
    if echo "$prompt" | grep -qiE '\b(analyze|analysis|review|examine|compare|evaluate|assess)\b'; then
        echo "analysis"
        return
    fi
    
    # Code generation (creation verbs + technical nouns)
    if echo "$prompt" | grep -qiE '\b(function|code|script|program|module|class|api|handler|validator|parser|implement|create a|error handler)\b'; then
        echo "code"
        return
    fi
    
    # Organic subjects prefer minimalism
    if echo "$prompt" | grep -qiE '\b(pelican|bird|cat|dog|animal|person|human|flower|tree|plant|creature|pet|wildlife|photo|portrait|face)\b'; then
        echo "organic"
        return
    fi
    
    # Architectural subjects benefit from explicit detail
    if echo "$prompt" | grep -qiE '\b(lighthouse|building|house|tower|bridge|castle|church|temple|skyscraper|architecture|interior|room)\b'; then
        echo "architectural"
        return
    fi
    
    # Writing
    if echo "$prompt" | grep -qiE '\b(write|article|blog|essay|report|document|post|content|copy)\b'; then
        echo "writing"
        return
    fi
    
    echo "general"
}

enhance_organic() {
    echo "$1. Style: clean lines, simple shapes, iconic look, minimal detail, recognizable silhouette."
}

enhance_architectural() {
    echo "$1. Include specific details: count all windows, doors, structural elements. Add environmental details."
}

enhance_code() {
    echo "$1. Handle: null/empty input, invalid types, boundary values, errors, timeouts. Include validation."
}

enhance_planning() {
    echo "$1. Phases with sub-steps. Include: prerequisites, verification, rollback, success criteria."
}

enhance_writing() {
    echo "$1. Structure: hook, 3 points with evidence, counterargument, conclusion. Use specific examples."
}

enhance_analysis() {
    echo "$1. Include: metrics, observations, baseline comparison, actionable recommendations."
}

enhance_general() {
    echo "$1. Be specific: enumerate details, requirements, or examples."
}

enhance_prompt() {
    local domain
    domain=$(detect_domain "$1")
    echo "# Domain: $domain" >&2
    "enhance_$domain" "$1"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    [[ -z "$1" ]] && [ -t 0 ] && { echo "Usage: $0 '<prompt>'"; exit 1; }
    enhance_prompt "${*:-$(cat)}"
fi
