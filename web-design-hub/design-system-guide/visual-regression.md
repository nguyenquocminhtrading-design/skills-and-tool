# Visual Regression Testing — Playwright Setup

> Xem design-system-guide/storybook-guide.md cho full guide.  
> File này: quick reference cho visual regression workflow.

## Quick Setup
```bash
npm install -D @playwright/test
npx playwright install chromium
npx playwright test --update-snapshots   # Create baseline
npx playwright test                       # Compare vs baseline
npx playwright show-report                # View diff images
```

## Screenshot locations
- Baseline: `tests/__screenshots__/`
- Report: `playwright-report/index.html`

## CI/CD (GitHub Actions)
```yaml
- run: npx playwright test
- uses: actions/upload-artifact@v3
  if: failure()
  with:
    name: playwright-report
    path: playwright-report/
```
