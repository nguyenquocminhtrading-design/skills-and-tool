# API Design Checklist

> Run before implementing or shipping any API endpoint.
> Score: ✅ Pass | ⚠️ Warning | ❌ Fail (must fix)

## REST Design
- [ ] Resource-based URLs (nouns, not verbs)?
- [ ] Correct HTTP methods used (GET/POST/PUT/PATCH/DELETE)?
- [ ] Consistent URL conventions (kebab-case)?
- [ ] API versioned (/api/v1/)?
- [ ] Collections return arrays, not objects wrapping arrays?

## Request/Response
- [ ] Request body validated (Zod, Joi, or similar)?
- [ ] Response envelope consistent across endpoints?
- [ ] Pagination implemented for list endpoints?
- [ ] Fields use consistent casing (camelCase)?
- [ ] Nullable fields explicitly typed?

## Error Handling
- [ ] Standard error format (code + message + details)?
- [ ] Correct status codes (400 validation, 401 auth, 403 permission, 404 not found, 500 server)?
- [ ] No 200 responses with error bodies?
- [ ] Error messages user-friendly (not internal jargon)?
- [ ] Stack traces NOT returned in production?

## Security
- [ ] Auth required on all protected routes?
- [ ] Rate limiting on public endpoints?
- [ ] Input sanitization (SQL injection, XSS)?
- [ ] Sensitive data excluded from responses (passwords, secrets)?
- [ ] CORS properly configured?

## Documentation
- [ ] OpenAPI/Swagger spec updated?
- [ ] Example request + response provided?
- [ ] Auth requirements documented?
- [ ] Error codes documented?

## Final Score
- Total items: __
- ✅ Pass: __
- ⚠️ Warning: __
- ❌ Fail: __
- **Status**: ✅ READY / ❌ NEEDS WORK
