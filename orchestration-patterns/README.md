# Orchestration Patterns — README

## What This Folder Contains
Multi-agent orchestration patterns for complex tasks. Each pattern defines when to use it, how agents are structured, and a template for implementation.

## Pattern Catalog

| Pattern | File | Use When |
|---------|------|---------|
| Sequential Pipeline | `patterns/sequential-pipeline.md` | Tasks with strict ordering dependencies |
| Parallel Fan-out | `patterns/parallel-fanout.md` | Independent tasks that can run simultaneously |
| Supervisor-Worker | `patterns/supervisor-worker.md` | Large tasks needing delegation + oversight |
| Critic-Reviser | `patterns/critic-reviser.md` | Quality-sensitive outputs needing iteration |
| Human-in-the-Loop | `patterns/human-in-loop.md` | High-stakes decisions requiring human approval |
| RAG-Enhanced | `patterns/rag-enhanced.md` | Tasks needing grounding in a knowledge base |

## Flow Templates
- `templates/feature-build-flow.md` — End-to-end feature implementation
- `templates/design-review-flow.md` — UI/UX design → code review loop
- `templates/bug-hunt-flow.md` — Systematic bug hunting + fix

## Pattern Selection Guide
```
Single LLM call → No orchestration needed
Ordered steps with output dependencies → Sequential Pipeline
Independent subtasks (e.g., 10 files to review) → Parallel Fan-out
Delegate + oversee quality → Supervisor-Worker
Need drafts reviewed and improved → Critic-Reviser
Deploy / payment / production action → Human-in-the-Loop
Answer needs factual grounding → RAG-Enhanced
```
