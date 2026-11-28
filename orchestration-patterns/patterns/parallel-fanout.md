# Parallel Fan-out Pattern

## When to Use
- Multiple independent tasks that don't depend on each other
- Same task applied to N items (N files, N endpoints, N test cases)
- Need to maximize speed by running concurrently
- Example: Review 10 components simultaneously

## Diagram
```
                 ┌→ [Agent 1: task A] ─┐
                 ├→ [Agent 2: task B] ─┤
Input → Splitter ├→ [Agent 3: task C] ─┼→ Aggregator → Final Output
                 ├→ [Agent 4: task D] ─┤
                 └→ [Agent 5: task E] ─┘
```

## Pseudocode
```python
import asyncio

async def parallel_fanout(items: list, task_template: str):
    tasks = [
        agent_call_async(prompt=task_template.format(item=item))
        for item in items
    ]
    results = await asyncio.gather(*tasks, return_exceptions=True)
    
    # Aggregate results
    successful = [r for r in results if not isinstance(r, Exception)]
    failed = [r for r in results if isinstance(r, Exception)]
    
    return {
        "results": successful,
        "failures": failed,
        "summary": aggregate(successful)
    }
```

## Implementation in Antigravity (run_workflow)
```python
results = parallel(
    *[agent(role="reviewer", prompt=f"Review component: {comp}") 
      for comp in component_list]
)
```

## Best Practices
- Cap concurrency at 10-20 parallel agents (avoid rate limits)
- Each agent should be stateless (no shared state between workers)
- Handle partial failures gracefully (don't fail all if one fails)
- Aggregate results in a final summarizer agent

## Example Use Cases
1. Code review: 10 files reviewed simultaneously
2. Translation: Same content to 5 languages in parallel
3. Test generation: Generate tests for N functions simultaneously
4. Visual regression: Screenshot N pages at the same time
5. Batch embedding: Embed N documents simultaneously
