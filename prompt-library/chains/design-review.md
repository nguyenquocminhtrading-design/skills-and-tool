# Design Review Chain

## Multi-step prompt chain for reviewing UI/UX design

### Step 1 — Visual Analysis (use with frontend-specialist role)
```
Analyze this UI design and evaluate:
1. Visual hierarchy — is the user's eye guided correctly?
2. Spacing consistency — is there a clear spacing system (4px/8px grid)?
3. Typography — heading/body/caption sizes appropriate?
4. Color usage — primary/secondary/neutral used correctly?
5. Contrast — does text meet WCAG AA (4.5:1 for normal, 3:1 for large)?
6. Responsive considerations — will this work on mobile?

Design: [paste screenshot description or Figma link]
```

### Step 2 — Component Breakdown
```
List every UI component visible in the design:
1. Component name
2. Status: [exists in codebase / needs to be built / use shadcn/ui]
3. Props/variants needed
4. Priority: [must-have / nice-to-have]
```

### Step 3 — Implementation Plan
```
Based on the component list from Step 2:
1. What can be built with shadcn/ui out of the box? (list)
2. What needs custom CSS? (list)
3. What animations are needed? (list → Tailwind/Framer Motion)
4. Suggested build order (most independent components first)
5. Estimated time per component [S=30min, M=2h, L=4h]
```

### Step 4 — Accessibility Audit
```
Review the design for accessibility issues:
1. Color contrast for all text
2. Interactive elements size (min 44x44px touch target)
3. Focus states visible for all interactive elements
4. No information conveyed by color alone
5. Form labels associated with inputs
6. Images have alt text

Design: [paste]
Flag any issues with WCAG criteria reference.
```
