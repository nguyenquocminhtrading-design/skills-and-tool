# Bug Diagnosis Prompt

## Prompt Template
```
You are debugging a software issue. Use systematic diagnosis:

1. **Reproduce** — Confirm you understand the symptoms and can reproduce
2. **Isolate** — Narrow down where in the code the bug occurs
3. **Hypothesize** — List 3 possible root causes ranked by likelihood
4. **Test** — For each hypothesis, describe what evidence would confirm/deny it
5. **Fix** — Propose the minimal fix for the confirmed root cause
6. **Prevent** — What test would catch this regression?

## Bug Report Template
**Symptoms**: [what the user sees]
**Expected**: [what should happen]
**Environment**: [browser/OS/version]
**Steps to reproduce**: [numbered list]
**Error message/stack trace**: [paste here]
**Relevant code**: [paste here]

## Output Format
```
ROOT CAUSE: [one clear sentence]
CONFIDENCE: [High/Medium/Low]
FIX: [code diff or steps]
TEST: [describe the regression test]
```
---
[BUG DETAILS BELOW]
```
