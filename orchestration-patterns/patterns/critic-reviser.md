# Critic-Reviser Pattern

## When to Use
- Quality-sensitive outputs (code, writing, design specs)
- First draft is never good enough
- Need iterative improvement with structured feedback
- Example: Draft landing page copy → critique → revise → critique → final

## Diagram
```
Input → [Generator] → draft → [Critic] → feedback
                         ↑                   ↓
                    [Reviser] ←── feedback (loop until pass or max iterations)
                         ↓
                    Final Output (when critic approves)
```

## Pseudocode
```python
def critic_reviser(task: str, max_iterations: int = 3):
    # Initial generation
    draft = agent_call(role="generator", task=task)
    
    for i in range(max_iterations):
        # Critique the draft
        critique = agent_call(
            role="critic",
            task=f"Critique this draft. Rate 1-10. If ≥8, say APPROVED.",
            context=draft
        )
        
        if "APPROVED" in critique:
            return draft  # Quality threshold met
        
        # Revise based on critique
        draft = agent_call(
            role="reviser",
            task="Improve the draft based on this feedback",
            context={"draft": draft, "feedback": critique}
        )
    
    return draft  # Return best version after max iterations
```

## Critic Prompt Template
```
Review the following [output type] and provide structured feedback:

SCORES (1-10):
- Correctness: __
- Clarity: __
- Completeness: __
- [Domain-specific criterion]: __

ISSUES (list each):
- [Critical] ...
- [Major] ...
- [Minor] ...

VERDICT: [APPROVED / NEEDS_REVISION]
If NEEDS_REVISION, list top 3 improvements in priority order.
```

## Example Use Cases
1. Landing page copy: Writer → Copy Critic → Reviser (2-3 rounds)
2. Code generation: Coder → Security Reviewer → Fixer
3. API design: Designer → API Standards Critic → Reviser
4. Technical docs: Writer → Accuracy Reviewer → Editor
