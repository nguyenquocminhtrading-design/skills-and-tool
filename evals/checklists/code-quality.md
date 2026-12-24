# Code Quality Checklist

> Run after any significant code generation or refactor.
> Score: ✅ Pass | ⚠️ Warning | ❌ Fail (must fix)

## Correctness
- [ ] Does the code do what was asked?
- [ ] Are all edge cases handled (null, empty, boundary values)?
- [ ] Error paths return/throw appropriate errors (not silently fail)?
- [ ] Async operations properly awaited (no floating promises)?
- [ ] No race conditions in concurrent operations?

## TypeScript Quality
- [ ] No `any` types (use `unknown` or proper types)?
- [ ] All function parameters and return types explicitly typed?
- [ ] No type assertions (`as X`) without explanation comment?
- [ ] Enums or union types used for finite string values?

## Code Structure
- [ ] Single responsibility: each function does one thing?
- [ ] Functions under 30 lines (extract if longer)?
- [ ] No deeply nested conditions (max 3 levels)?
- [ ] No magic numbers (use named constants)?
- [ ] No code duplication (DRY applied)?

## Security
- [ ] User input validated/sanitized before use?
- [ ] No secrets hardcoded?
- [ ] SQL: parameterized queries (not string concatenation)?
- [ ] No `eval()` on user-controlled input?
- [ ] Error messages don't leak internals?

## Testing
- [ ] Happy path tested?
- [ ] At least one error/failure case tested?
- [ ] Edge cases tested (empty arrays, null values, boundary, duplicate, wrong type)?
- [ ] Regression test added for any fixed bug (fails without the fix)?
- [ ] Tests are readable and self-documenting?

## Verification Evidence
- [ ] Exact test command + actual output recorded (not only "tests pass")?
- [ ] Lint / typecheck / build / app-run commands recorded with result (or reason not run)?
- [ ] Evidence cites output excerpt and `file:line` / artifact path?
- [ ] Hub static gate (`evals/run-evals.ps1`) run; noted that it does not replace project tests?

## Independent Review
- [ ] Second audit run in fresh context/subagent, given diff/base/spec/acceptance/test results only (no prior audit conclusions)?
- [ ] Reviewer read-only; findings ordered by severity with `file:line` + reproduction and ends with verdict?
- [ ] High-risk change has human sign-off + different model when available?
- [ ] Same-model limitation noted when no different model was available?

## Documentation
- [ ] Non-obvious logic has inline comments?
- [ ] Public functions/components have JSDoc?
- [ ] README updated if public API changed?

## File & Artifact Hygiene
- [ ] No scratch/temp files left in the repository (temp files were under `tmp/` and removed)?
- [ ] New files use kebab-case (PascalCase components) and live in the correct directory?
- [ ] UTF-8 (no BOM), LF, final newline; docs have title, date, purpose, status?
- [ ] Every PASS item records evidence (file/sheet/cell or command output)?

## Final Score
- Total items: __
- ✅ Pass: __
- ⚠️ Warning: __
- ❌ Fail: __
- **Status**: ✅ READY / ❌ NEEDS WORK
