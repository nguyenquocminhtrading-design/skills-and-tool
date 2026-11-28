# Model Comparison — Full Pricing Matrix

> Last updated: 2024-Q4. Check official pricing pages for current rates.

## OpenAI Models

| Model | Input ($/1M) | Output ($/1M) | Context | Speed | Best For |
|-------|-------------|--------------|---------|-------|---------|
| gpt-4o | \$2.50 | \$10.00 | 128k | Fast | Complex reasoning, code review |
| gpt-4o-mini | \$0.15 | \$0.60 | 128k | Very fast | Simple tasks, high volume |
| o1-preview | \$15.00 | \$60.00 | 128k | Slow | Deep reasoning, math, algorithms |
| o1-mini | \$3.00 | \$12.00 | 128k | Slow | Faster deep reasoning |
| gpt-3.5-turbo | \$0.50 | \$1.50 | 16k | Very fast | Legacy/simple tasks |

## Google Gemini Models

| Model | Input ($/1M) | Output ($/1M) | Context | Speed | Best For |
|-------|-------------|--------------|---------|-------|---------|
| gemini-1.5-pro | \$3.50 | \$10.50 | 2M | Fast | Long context, complex tasks |
| gemini-1.5-flash | \$0.075 | \$0.30 | 1M | Very fast | High volume, medium complexity |
| gemini-1.5-flash-8b | \$0.0375 | \$0.15 | 1M | Fastest | Simple tasks, classification |
| gemini-ultra | \$18.00 | \$54.00 | 32k | Slow | Frontier tasks |

## Anthropic Claude Models

| Model | Input ($/1M) | Output ($/1M) | Context | Speed | Best For |
|-------|-------------|--------------|---------|-------|---------|
| claude-3.5-sonnet | \$3.00 | \$15.00 | 200k | Fast | Code, nuanced writing |
| claude-3-haiku | \$0.25 | \$1.25 | 200k | Very fast | Simple tasks, high volume |
| claude-3-opus | \$15.00 | \$75.00 | 200k | Slow | Complex reasoning |

## Cost Examples (per 1,000 requests)

| Task | Tokens | Recommended Model | Estimated Cost |
|------|--------|-----------------|---------------|
| Classify sentiment | 100 in / 10 out | gemini-flash-8b | \$0.004 |
| Generate component | 500 in / 300 out | gpt-4o-mini | \$0.33 |
| Code review (medium) | 2k in / 500 out | claude-3.5-sonnet | \$13.50 |
| Architecture review | 5k in / 1k out | gpt-4o | \$22.50 |

## Decision Matrix

```
Cost Priority (cheapest) → gemini-flash-8b → gpt-4o-mini → gemini-flash
Quality Priority (best)  → o1-preview → claude-3.5-sonnet → gpt-4o
Long Context needed      → gemini-1.5-pro (2M) → claude (200k) → gpt-4o (128k)
Fastest response         → gemini-flash-8b → gpt-4o-mini → gemini-flash
```
