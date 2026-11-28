# Cost Optimizer — SKILL.md
---
name: cost-optimizer
description: Model selection decision tree, token budget guide, and caching strategies for AI agent tasks. Apply before every significant AI call to minimize cost without sacrificing quality.
---

## Model Selection Decision Tree

```
Task complexity?
├── Simple (single fact, format, classify) 
│   └── → gemini-flash-lite / gpt-4o-mini  (~\$0.075/1M tokens)
├── Medium (code generation, summarization, Q&A with context)
│   └── → gemini-flash / gpt-4o-mini       (~\$0.15/1M tokens)
├── Complex (architecture, multi-step reasoning, long code review)
│   └── → gemini-pro / gpt-4o              (~\$2.50/1M tokens)
└── Research / frontier (novel problems, adversarial tasks)
    └── → gemini-ultra / o1                (~\$15+/1M tokens)
```

## Quick Model Comparison

| Model | Cost | Speed | Context | Best For |
|-------|------|-------|---------|----------|
| gemini-flash-lite | \$\$💰 | ⚡⚡⚡ | 1M | Classification, simple rewrites |
| gemini-flash | \$\$ | ⚡⚡ | 1M | Code gen, summaries, Q&A |
| gemini-pro | \$\$\$ | ⚡ | 2M | Architecture, complex review |
| gpt-4o-mini | \$💰 | ⚡⚡⚡ | 128k | Fast UI copy, simple fixes |
| gpt-4o | \$\$\$ | ⚡⚡ | 128k | Reasoning, long code review |
| claude-3.5-sonnet | \$\$\$ | ⚡⚡ | 200k | Nuanced code, long contexts |
| o1-mini | \$\$\$ | 🐢 | 128k | Math, logic, algorithms |

See `model-comparison.md` for full pricing matrix.

## Token Budget Guide (see `token-budget-guide.md`)
- System prompt: keep under 500 tokens
- Context window usage: aim for <60% to leave room for CoT
- Chunk large files: send ≤2000 lines per request
- Summarize conversation history every 10 turns

## Caching Strategies (see `caching-strategies.md`)
- Cache static context (design system, guardrails) in system prompt
- Use semantic caching for repeated Q&A (qdrant/chromadb)
- Reuse embeddings — don't re-embed unchanged documents
- Batch API calls when processing multiple items

## Cost Checklist Before Each AI Call
```
[ ] Right model for complexity? (not using pro for simple tasks)
[ ] System prompt under 500 tokens?
[ ] Context trimmed / summarized?
[ ] Can this be batched with other pending calls?
[ ] Is this response cacheable?
```
