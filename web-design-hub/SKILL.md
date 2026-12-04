---
name: web-design-hub
description: Entry point cho web design tasks — Landing page, SaaS UI, Portfolio. AI agent tra cứu tại đây TRƯỚC KHI generate bất kỳ UI/CSS/component nào. Covers: shadcn/ui recipes, Figma→Code tokens, animation, color palette, design system, visual regression.
---

# Web Design Hub — AI Agent Entry Point

> **Dành cho**: Landing page · SaaS UI · Portfolio · Multi-stack (React/Next.js/Vue/Svelte)  
> **Mục tiêu**: Agent generate đúng ngay lần đầu — không hallucinate component, không over-engineer CSS.

---

## 🔴 BƯỚC 1: Ponytail Check (BẮT BUỘC)
Trước khi generate bất kỳ UI component nào:
1. Component này đã có trong **shadcn/ui** chưa? → Dùng recipe sẵn có
2. Style này có thể dùng **Tailwind utility class** không? → Không viết custom CSS
3. Animation này có trong **animate.css** không? → Không import anime.js nếu chỉ cần 1 effect đơn giản

---

## 📋 BƯỚC 2: Component Lookup (theo task type)

### Landing Page / Marketing Site
```
Thứ tự tra cứu:
1. shadcn-reference/components.md → Hero, CTA, Pricing, FAQ, Testimonial recipes
2. awesome-design-skills/skills/ → Chọn design style (glassmorphism, minimal, vibrant...)
3. animation-cheatsheet/README.md → Scroll animations, hover effects
4. color-tools/palette-guide.md → Color palette + contrast check
```

### SaaS Dashboard / Admin UI
```
1. shadcn-reference/components.md → Table, Form, Card, Dialog, Sidebar recipes
2. installed-codex-skills/design-system-codex/SKILL.md → Design system rules
3. design-system-guide/storybook-guide.md → Component documentation pattern
```

### Multi-stack (React/Vue/Svelte từ 1 source)
```
1. figma-to-code/mitosis-guide.md → Write once, compile to any framework
2. figma-to-code/token-guide.md → Design tokens → CSS variables
```

---

## 🎨 BƯỚC 3: Design Reference Quick Links

| Cần gì | File trong Hub |
|--------|---------------|
| Bóc tách ảnh/mockup sang code chuẩn | `vision-to-code/workflow.md` |
| Bento Grid layout (chuẩn SaaS hiện đại) | `modern-recipes/bento-grid.md` |
| Pricing Switcher & Logo Marquee | `modern-recipes/saas-interactive-components.md` |
| shadcn/ui component recipes | `shadcn-reference/components.md` |
| Figma token → CSS | `figma-to-code/token-guide.md` |
| Animation / micro-interaction | `animation-cheatsheet/README.md` |
| Color palette AI | `color-tools/palette-guide.md` |
| Design system setup | `design-system-guide/storybook-guide.md` |
| Visual regression testing | `design-system-guide/visual-regression.md` |
| Multi-framework codegen | `figma-to-code/mitosis-guide.md` |
| 3D Product Canvas Scrub (Blender→WebP) | `canvas-3d-scrub/SKILL.md` |

---

## ⚙️ BƯỚC 4: MCP Tools cho Web Design

| Task | MCP Server |
|------|-----------|
| Crawl design inspiration site | `browser_automation/playwright` hoặc `browser_automation/firecrawl` |
| Screenshot & compare UI before/after | `browser_automation/playwright` |
| Lấy CSS từ competitor site | `browser_automation/firecrawl` |

---

## 🚫 Quy tắc không được vi phạm

1. **Không tự generate component** nếu shadcn/ui đã có recipe — dùng `npx shadcn@latest add <component>`
2. **Không viết animation từ đầu** — kiểm tra animate.css trước, rồi mới anime.js, rồi mới Framer Motion
3. **Không tự đặt màu** — dùng chroma.js hoặc Tailwind color scale; kiểm tra contrast ratio WCAG AA
4. **Không generate 1 component cho 3 frameworks** — dùng mitosis để compile
5. **Luôn kiểm tra** `awesome-design-skills/skills/` trước khi chọn design style

---

## 📁 Cấu trúc Hub này

```
web-design-hub/
├── SKILL.md                     ← File này
├── shadcn-reference/
│   └── components.md            ← Component recipes + CLI commands
├── figma-to-code/
│   ├── token-guide.md           ← Design token workflow
│   ├── mitosis-guide.md         ← Multi-framework codegen
│   └── sd-transforms/           ← tokens-studio/sd-transforms repo
├── animation-cheatsheet/
│   └── README.md                ← anime.js + CSS + Framer Motion guide
├── color-tools/
│   └── palette-guide.md         ← chroma.js + Tailwind color reference
└── design-system-guide/
    ├── storybook-guide.md        ← Component docs & stories pattern
    └── visual-regression.md     ← Playwright screenshot compare setup
```
