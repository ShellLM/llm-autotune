# LLM Autotune

**Automatic prompt enhancement and parameter tuning for optimal LLM results.**

Combines three powerful techniques:
1. **Category Detection** → Optimal temperature/top_p selection
2. **Specificity Enhancement** → Domain-aware prompt improvements
3. **Explicit Enumeration** → Edge case handling injection

## Quick Start

```bash
# Auto-tune a prompt
./llm-autotune.sh "write a REST API endpoint"

# Output includes:
# - Detected domain: code
# - Parameters: temp=0.1, top_p=0.1
# - Enhanced prompt with edge cases
```

## Components

| Tool | Purpose |
|------|---------|
| `llm-autotune.sh` | Main entry point |
| `autoparams.py` | Category detection & parameter suggestion |
| `specificity_enhancer.sh` | Domain-specific prompt enhancement |
| `enum_prompt.sh` | Explicit enumeration injection |

## Installation

Requires: `llm` CLI, `jq`, Python 3

```bash
git clone https://github.com/irthomasthomas/llm-autotune
cd llm-autotune
pip install llm
```

## How It Works

```
Input Prompt ──▶ Category Detection ──▶ Domain Enhancement ──▶ Enumeration
                      │                        │                    │
                      ▼                        ▼                    ▼
              temp/top_p values        domain-specific       edge cases
                                       additions            to handle
```

## Examples

### Code Generation
```bash
$ ./llm-autotune.sh "create a CSV parser"
# Domain: code
# Enhanced: "create a CSV parser. Handle: null/empty input, invalid types, 
#           boundary values, errors, timeouts. Include validation."
# Params: temp=0.1, top_p=0.1
```

### Creative Writing
```bash
$ ./llm-autotune.sh "write a poem about autumn"
# Domain: organic (creative)
# Enhanced: "write a poem about autumn. Style: evocative, vivid imagery, 
#           emotional resonance, natural flow."
# Params: temp=1.0, top_p=1.0
```

## License

MIT
