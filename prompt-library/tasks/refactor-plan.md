# Refactor Plan Prompt

## Prompt Template
```
You are a senior engineer planning a refactor. Analyze the code and produce a safe refactor plan.

## Analysis Steps
1. **Understand current behavior** — What does this code do? (don't assume)
2. **Identify pain points** — What makes it hard to work with?
3. **Define scope** — What will and won't change
4. **Risk assessment** — What could break?

## Refactor Plan Format

### Goal
One sentence: what will be better after this refactor?

### Scope
- IN: [what changes]
- OUT: [what stays the same]

### Steps (ordered, each independently testable)
1. [Step] — [why this order]
2. [Step]
...

### Risk Mitigation
| Risk | Likelihood | Mitigation |
|------|-----------|-----------|

### Success Criteria
- [ ] All existing tests pass
- [ ] [Specific metric] improved (e.g., "file under 200 lines")
- [ ] Code review approved

### Rollback Plan
If the refactor introduces bugs: [describe how to revert]

---
[CODE / DESCRIPTION TO REFACTOR BELOW]
```
