# Design System Guide — Storybook + Visual Regression

> Khi nào dùng: Khi build component library, design system, hoặc cần kiểm tra UI không bị break sau khi sửa code.

---

## 1. Storybook Setup

> Docs: https://storybook.js.org  
> Stars: 83k+ (chuẩn ngành)

### Khởi tạo Storybook
```bash
npx storybook@latest init
# Tự detect framework (React/Vue/Svelte/Angular)
# Chạy: npm run storybook
```

### Viết Story chuẩn (React)
```tsx
// src/components/Button.stories.tsx
import type { Meta, StoryObj } from '@storybook/react'
import { Button } from './Button'

const meta: Meta<typeof Button> = {
  title: 'UI/Button',
  component: Button,
  tags: ['autodocs'],  // Tự tạo docs từ JSDoc + types
  argTypes: {
    variant: {
      control: 'select',
      options: ['default', 'outline', 'ghost', 'destructive'],
    },
    size: {
      control: 'select',
      options: ['sm', 'default', 'lg'],
    },
  },
}
export default meta
type Story = StoryObj<typeof Button>

// States
export const Default: Story = { args: { children: 'Button' } }
export const Outline: Story = { args: { children: 'Button', variant: 'outline' } }
export const Loading: Story = { args: { children: 'Loading...', disabled: true } }
export const Destructive: Story = { args: { children: 'Delete', variant: 'destructive' } }
```

### AI Agent: Auto-generate stories
```
Khi tạo component mới, luôn tạo file .stories.tsx với:
1. Meta: title, component, tags: ['autodocs']
2. Minimum 3 stories: Default, với các variant chính, với edge cases (empty, loading, error)
3. ArgTypes cho tất cả props có thể thay đổi
```

---

## 2. Visual Regression với Playwright

> Docs: https://playwright.dev/docs/test-snapshots

### Setup
```bash
npm install -D @playwright/test
npx playwright install chromium
```

### Playwright config
```ts
// playwright.config.ts
import { defineConfig } from '@playwright/test'

export default defineConfig({
  testDir: './tests',
  use: {
    baseURL: 'http://localhost:3000',
    screenshot: 'only-on-failure',
  },
  projects: [
    { name: 'chromium', use: { ...devices['Desktop Chrome'] } },
    { name: 'Mobile Safari', use: { ...devices['iPhone 13'] } },
  ],
})
```

### Snapshot test (visual regression)
```ts
// tests/visual.spec.ts
import { test, expect } from '@playwright/test'

test('Hero section visual', async ({ page }) => {
  await page.goto('/')
  await expect(page.locator('.hero')).toHaveScreenshot('hero.png', {
    maxDiffPixelRatio: 0.02,  // Allow 2% pixel difference
  })
})

test('Pricing cards', async ({ page }) => {
  await page.goto('/pricing')
  await expect(page).toHaveScreenshot('pricing-full.png')
})

test('Mobile navigation', async ({ page }) => {
  await page.setViewportSize({ width: 375, height: 812 })
  await page.goto('/')
  await expect(page.locator('nav')).toHaveScreenshot('nav-mobile.png')
})
```

### Chạy visual tests
```bash
# First run: tạo baseline screenshots
npx playwright test --update-snapshots

# Sau khi sửa code: compare với baseline
npx playwright test

# Xem report (HTML với diff images)
npx playwright show-report
```

### Storybook + Playwright (component-level)
```ts
// tests/storybook-visual.spec.ts
test('Button variants', async ({ page }) => {
  await page.goto('http://localhost:6006/?path=/story/ui-button--default')
  await page.waitForSelector('#storybook-preview-iframe')
  const frame = page.frame('storybook-preview-iframe')
  await expect(frame!.locator('#storybook-root')).toHaveScreenshot('button-default.png')
})
```

---

## 3. Component-Driven Development Pattern

### Workflow AI agent nên theo
```
1. Nhận yêu cầu: "Tạo Card component cho pricing"
   ↓
2. Check shadcn-reference/components.md → Có Card sẵn không?
   ↓ (nếu cần custom)
3. Tạo component: src/components/PricingCard.tsx
   ↓
4. Tạo story: src/components/PricingCard.stories.tsx
   (Default, Featured, Enterprise variants)
   ↓
5. Storybook: npm run storybook → verify visual
   ↓
6. Playwright snapshot: npx playwright test --update-snapshots
   ↓
7. Sau mỗi lần sửa: npx playwright test → check không break
```

---

## 4. Chromatic (Cloud Visual Regression)

> Nếu muốn CI/CD visual regression:

```bash
npm install -D chromatic
npx chromatic --project-token=<token>
```

Tích hợp GitHub Actions:
```yaml
# .github/workflows/chromatic.yml
- name: Run Chromatic
  uses: chromaui/action@latest
  with:
    projectToken: ${{ secrets.CHROMATIC_PROJECT_TOKEN }}
```
