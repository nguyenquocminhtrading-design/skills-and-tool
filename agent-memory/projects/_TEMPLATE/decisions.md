# Decision Log — Architecture Decision Records (ADR)

> Copy to `projects/<your-project>/decisions.md`
> Log every significant technical decision. Future sessions (and future you) will thank you.

## ADR Format
```
## ADR-001: [Short title]
- **Date**: YYYY-MM-DD
- **Status**: Accepted / Superseded by ADR-XXX / Deprecated
- **Context**: Why was a decision needed?
- **Options considered**: What alternatives were evaluated?
- **Decision**: What was chosen?
- **Consequences**: What are the trade-offs?
```

---

## ADR-001: [Example — Replace placeholder with real decision]
- **Date**: 2024-01-01
- **Status**: Accepted
- **Context**: Needed a component library to accelerate UI development
- **Options considered**:
  1. Build from scratch — full control, high effort
  2. MUI — comprehensive but heavy, hard to customize
  3. shadcn/ui — Radix primitives + Tailwind, copy-paste components
- **Decision**: shadcn/ui
- **Consequences**: 
  - ✅ Easy to customize (we own the code)
  - ✅ Accessible out of the box (Radix primitives)
  - ⚠️ Manual updates (no package version to bump)
