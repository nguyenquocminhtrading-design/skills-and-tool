# Feature Build Chain

## Multi-step prompt chain for building a feature end-to-end

### Step 1 — Requirements Analysis (use with product-manager role)
```
Analyze this feature request and produce:
1. User story: As a [user], I want [goal] so that [benefit]
2. Acceptance criteria (3-5 bullet points)
3. Edge cases to handle
4. Out of scope items
5. Dependencies (APIs, components, permissions needed)

Feature request: [paste here]
```

### Step 2 — Technical Design (use with fullstack-architect role)
```
Given these requirements: [paste Step 1 output]

Design the implementation:
1. Data model changes (new tables/fields)
2. API endpoints needed
3. Frontend components needed
4. State management approach
5. Estimated complexity: [S/M/L/XL]
6. Implementation order (what to build first)
```

### Step 3 — Implementation (use with senior-dev or frontend-specialist role)
```
Implement: [specific component/endpoint from Step 2]
Requirements: [paste relevant acceptance criteria]
Tech stack: [paste stack]
Existing patterns to follow: [paste example code]

Produce working code with:
- TypeScript types
- Error handling
- Basic test cases
```

### Step 4 — Review (use with code-review task prompt)
```
Review the implementation above against these acceptance criteria:
[paste Step 1 output]

Flag any gaps or issues.
```

### Step 5 — Documentation (use with technical-writer role)
```
Write brief documentation for this feature:
- What it does (1 paragraph)
- How to use it (with example)
- Configuration options
- Known limitations
```
