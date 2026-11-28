# Bug Fix Chain

## Multi-step prompt chain for systematic bug fixing

### Step 1 — Gather Information
```
Before diagnosing, collect:
1. Exact error message or unexpected behavior
2. Stack trace (if available)
3. Steps to reproduce (numbered)
4. What changed recently (last commit/deploy)
5. Environment (dev/staging/prod, OS, browser version)
6. Is this regression or always broken?

Paste all available info:
[paste here]
```

### Step 2 — Diagnosis (use with bug-diagnosis task prompt)
```
[paste bug-diagnosis.md prompt]
---
[paste Step 1 output]
```

### Step 3 — Minimal Reproduction
```
Based on the diagnosis, write the minimal code to reproduce this bug in isolation.
The reproduction should:
- Be runnable without the full app
- Demonstrate the exact failure
- Be under 50 lines

Diagnosis: [paste Step 2 ROOT CAUSE]
```

### Step 4 — Fix & Test
```
Implement the fix for: [paste Step 2 ROOT CAUSE]

Requirements:
1. Minimal change — only fix what's broken
2. Don't refactor unrelated code
3. Add a failing test first (TDD)
4. Then make the test pass
5. Verify no existing tests break

Code context: [paste relevant files]
```

### Step 5 — Post-mortem (optional, for significant bugs)
```
Write a brief post-mortem:
- What happened? (1 sentence)
- Why did it happen? (root cause)
- How was it detected?
- How was it fixed?
- What prevents recurrence?
```
