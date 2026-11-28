# Bug Log

> Copy to `projects/<your-project>/bugs.md`
> Log non-obvious bugs so the agent doesn't re-diagnose them.

## Format
```
## BUG-001: [Short description]
- **Date found**: YYYY-MM-DD
- **Severity**: Critical / High / Medium / Low
- **Status**: Fixed / Known / Mitigated / Won't fix
- **Symptoms**: What the user/developer sees
- **Root cause**: What actually caused it
- **Fix**: What was done to fix it
- **Prevention**: Test or rule to prevent recurrence
```

---

## BUG-001: [Example — Replace with real bugs]
- **Date found**: 2024-01-01
- **Severity**: Medium
- **Status**: Fixed
- **Symptoms**: Form submission silently fails on mobile Safari
- **Root cause**: `fetch()` not polyfilled for older iOS, plus `Content-Type` header missing
- **Fix**: Added `Content-Type: application/json` header; added polyfill via `whatwg-fetch`
- **Prevention**: Test form submission in BrowserStack on iOS 15 before shipping
