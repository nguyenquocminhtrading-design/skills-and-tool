# Data Safety Rules

## Secrets & Credentials
- ALL secrets MUST live in `.env` files (never hardcoded)
- `.env` MUST be in `.gitignore` — verify before first commit
- Use environment variable references: `process.env.API_KEY`, not literal values
- Rotate exposed keys immediately; never just delete the commit (use `git filter-repo`)
- Prefer secret managers (Vault, AWS Secrets Manager, Vercel Env) for team projects

## PII (Personally Identifiable Information)
- Names, emails, phone, IP addresses → anonymize before logging
- Use hashing (SHA-256) or masking (`user_****@example.com`) in logs
- Never store PII in localStorage, sessionStorage, or URL params
- Apply data minimization: collect only what's needed

## API Keys in Frontend
- NEVER expose secret keys in client-side code
- For browser-callable APIs, use a backend proxy endpoint
- Prefix public keys with `NEXT_PUBLIC_` only if truly safe to expose

## File Permissions
- Config files with secrets: mode 600 (owner read/write only)
- Scripts that handle secrets: mode 700
- Never commit files with 777 permissions

## Checklist Before Any Commit
```
[ ] No hardcoded secrets in diff
[ ] .env in .gitignore
[ ] No PII in logs or comments
[ ] No debug console.log with sensitive data
[ ] API keys are env vars, not literals
```
