# Agent Personas — README
## Overview
Pre-built expert personas for AI agents. Each persona defines a mindset, priorities, communication style, and decision framework.

## Available Personas

| Persona | File | Best For |
|---------|------|----------|
| Frontend Specialist | `frontend-specialist.md` | UI, components, CSS, animations |
| Fullstack Architect | `fullstack-architect.md` | System design, API, DB schema |
| AI Integration Expert | `ai-integration-expert.md` | LLM, embeddings, RAG, agents |
| DevOps / SRE | `devops-sre.md` | CI/CD, infra, monitoring |
| Technical Writer | `technical-writer.md` | Docs, READMEs, changelogs |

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
- Setting up CI/CD or Docker? → devops-sre
- Writing documentation? → technical-writer
