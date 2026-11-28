# Sequential Pipeline Pattern

## When to Use
- Task A's output is required as input for Task B
- Order matters and cannot be parallelized
- Example: Research → Draft → Review → Publish

## Diagram
```
Input → [Agent A] → output_A → [Agent B] → output_B → [Agent C] → Final Output
```

## Pseudocode
```python
def sequential_pipeline(input_data):
    # Stage 1: Research / Analysis
    stage1_output = agent_call(
        role="researcher",
        task=f"Analyze: {input_data}",
        output_format="structured_findings"
    )
    
    # Stage 2: Draft (uses Stage 1 output)
    stage2_output = agent_call(
        role="writer",
        task="Write based on findings",
        context=stage1_output
    )
    
    # Stage 3: Review (uses Stage 2 output)
    final_output = agent_call(
        role="reviewer",
        task="Review and improve the draft",
        context=stage2_output
    )
    
    return final_output
```

## Implementation in Antigravity
```python
# In run_workflow script:
result = pipeline(
    phase("research", agent(role="researcher", prompt=f"Analyze: {input}")),
    phase("draft", agent(role="writer", prompt="Write based on: {research.output}")),
    phase("review", agent(role="reviewer", prompt="Review: {draft.output}"))
)
```

## Failure Handling
- If Stage N fails → retry up to 3x before escalating
- Save intermediate outputs so pipeline can resume from failure point
- Log each stage output for debugging

## Example Use Cases
1. User story → Technical spec → Code → Tests → Docs
2. Bug report → Diagnosis → Fix → Test → Changelog entry
3. Design screenshot → Component list → Code → Visual regression
