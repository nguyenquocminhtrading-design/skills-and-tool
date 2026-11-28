# Human-in-the-Loop Pattern

## When to Use
- High-stakes, irreversible actions (deploy, payment, delete, publish)
- Ambiguous requirements that need clarification
- Agent confidence is low
- Regulatory or compliance requirements
- Any action in the "confirmation-required" list (see guardrails/)

## Diagram
```
Task → [Agent: plan] → plan → [HUMAN REVIEW] → approve/reject/modify
                                     ↓ approve
                              [Agent: execute] → Result
                                     ↓ reject  
                              [Agent: revise plan] → loop back
```

## Checkpoint Types

### Type 1: Pre-execution Approval
Agent generates a plan → human approves → agent executes.
```
Agent: "I'm about to do X, Y, Z. Confirm with 'yes' to proceed."
Human: "yes" / "no, do W instead"
```

### Type 2: Mid-task Checkpoint
Agent works until a decision point, pauses for human input.
```
Agent: "I found 3 options for the database schema. Which do you prefer? [A/B/C]"
Human: "B"
Agent: continues with option B
```

### Type 3: Post-execution Review
Agent does work, presents output, human reviews before it's finalized.
```
Agent: "Here's the generated landing page copy. Reply 'publish' or suggest edits."
Human: "Change the headline to: ..."
Agent: applies change, presents final version
```

## Implementation Rules
1. ALWAYS pause before irreversible actions
2. Show exactly what will happen (diff, file list, endpoint, etc.)
3. Provide a cancel option
4. Log the approval (who, when, what was approved)
5. Timeout: if no response in X minutes, abort (don't proceed)

## Approval Message Template
```
⚠️ Action requires your approval

What: [specific action description]
Affects: [files/services/data affected]
Reversible: [Yes/No/Partially — explain if partially]

[Show the diff/plan/code]

Type 'yes' to proceed or describe changes to make.
```
