# Agent Personas — README
## Overview
Pre-built expert personas for AI agents. Each persona defines a mindset, priorities, communication style, and decision framework.

## Available Personas

| Persona | File | Best For |
|---------|------|----------|
| Frontend Specialist | `frontend-specialist.md` | UI, components, CSS, animations |
| Fullstack Architect | `fullstack-architect.md` | System design, API, DB schema |
| AI Integration Expert | `ai-integration-expert.md` | LLM, embeddings, RAG, agents |
| Technical Writer | `technical-writer.md` | Docs, READMEs, changelogs |
| Strategic Advisor | `strategic-advisor.md` | Business strategy and planning |
| Financial Audit | `fa-auditor.md` | Financial and accounting audit |
| Senior Developer | `roles/senior-dev.md` | Code review and implementation standards |

## How to Activate a Persona
Prepend the persona markdown to your prompt:
```
[PERSONA: frontend-specialist]
Now help me build a hero section with parallax scrolling...
```

Or tell the agent:
> "Read agent-personas/frontend-specialist.md and adopt that persona for this session."

## Persona Selection Guide
- Building UI? → frontend-specialist
- Designing a new service or API? → fullstack-architect  
- Adding AI features (chatbot, embeddings, RAG)? → ai-integration-expert
- Writing documentation? → technical-writer
- Planning strategy? → strategic-advisor
- Auditing financial data? → fa-auditor
