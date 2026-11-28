# Figma → Code: Design Token Workflow

> Mục tiêu: Lấy design tokens từ Figma → CSS variables → dùng được ở mọi framework  
> Tools: Tokens Studio (Figma plugin) + sd-transforms + CSS custom properties

---

## 🔄 Workflow Tổng Quan

```
Figma Design
    ↓ (Tokens Studio plugin export)
tokens.json (Design Token Community Group format)
    ↓ (sd-transforms + Style Dictionary)
CSS variables / Tailwind config / SCSS variables
    ↓
React / Vue / Svelte components
```

---

## 1. Figma Tokens Studio Setup

### Cài plugin
1. Figma → Plugins → Tìm "Tokens Studio for Figma" → Install
2. Tạo token sets: `global`, `semantic`, `component`

### Cấu trúc token chuẩn
```json
{
  "color": {
    "brand": {
      "primary": { "$value": "#3B82F6", "$type": "color" },
      "primary-hover": { "$value": "#2563EB", "$type": "color" }
    },
    "neutral": {
      "50": { "$value": "#F8FAFC", "$type": "color" },
      "900": { "$value": "#0F172A", "$type": "color" }
    }
  },
  "spacing": {
    "1": { "$value": "4px", "$type": "dimension" },
    "2": { "$value": "8px", "$type": "dimension" },
    "4": { "$value": "16px", "$type": "dimension" }
  },
  "typography": {
    "heading-xl": {
      "$value": {
        "fontSize": "48px",
        "fontWeight": "700",
        "lineHeight": "1.1",
        "fontFamily": "Inter"
      },
      "$type": "typography"
    }
  },
  "borderRadius": {
    "sm": { "$value": "4px", "$type": "borderRadius" },
    "md": { "$value": "8px", "$type": "borderRadius" },
    "lg": { "$value": "12px", "$type": "borderRadius" }
  }
}
```

---

## 2. sd-transforms + Style Dictionary

> Repo: `web-design-hub/figma-to-code/sd-transforms/`  
> Install: `npm install @tokens-studio/sd-transforms style-dictionary`

### Config file (sd.config.js)
```js
import StyleDictionary from 'style-dictionary'
import { registerTransforms } from '@tokens-studio/sd-transforms'

registerTransforms(StyleDictionary)

const sd = new StyleDictionary({
  source: ['tokens.json'],
  platforms: {
    css: {
      transforms: [
        'ts/resolveMath',
        'ts/size/px',
        'ts/color/css/hexrgba',
        'name/camel',
      ],
      prefix: 'token',
      buildPath: 'dist/css/',
      files: [{ destination: 'variables.css', format: 'css/variables' }],
    },
    js: {
      transforms: ['ts/resolveMath', 'ts/size/px', 'name/camel'],
      buildPath: 'dist/js/',
      files: [{ destination: 'tokens.js', format: 'javascript/es6' }],
    },
  },
})

await sd.buildAllPlatforms()
```

### Output: CSS variables
```css
/* dist/css/variables.css */
:root {
  --token-color-brand-primary: #3B82F6;
  --token-color-brand-primary-hover: #2563EB;
  --token-color-neutral-50: #F8FAFC;
  --token-color-neutral-900: #0F172A;
  --token-spacing-1: 4px;
  --token-spacing-2: 8px;
  --token-border-radius-sm: 4px;
  --token-border-radius-md: 8px;
}
```

### Output: Tailwind config
```js
// tailwind.config.js — extend with tokens
import tokens from './dist/js/tokens.js'

export default {
  theme: {
    extend: {
      colors: {
        brand: {
          primary: tokens.colorBrandPrimary,
          'primary-hover': tokens.colorBrandPrimaryHover,
        }
      },
      borderRadius: {
        sm: tokens.borderRadiusSm,
        md: tokens.borderRadiusMd,
      }
    }
  }
}
```

---

## 3. mitosis — Multi-Framework Code Generation

> GitHub: https://github.com/BuilderIO/mitosis  
> Write once → React, Vue, Svelte, Angular, Solid, Qwik

### Install
```bash
npm install -g @builder.io/mitosis-cli
npm install @builder.io/mitosis
```

### Write component (mitosis syntax)
```tsx
// src/components/Button.lite.tsx
import { useStore } from "@builder.io/mitosis"

export default function Button(props: { label: string; onClick: () => void }) {
  const state = useStore({ hovered: false })

  return (
    <button
      class="btn"
      onMouseEnter={() => (state.hovered = true)}
      onMouseLeave={() => (state.hovered = false)}
      onClick={props.onClick}
    >
      {props.label}
    </button>
  )
}
```

### Compile to any framework
```bash
# React
mitosis compile --to=react src/components/Button.lite.tsx -o dist/react/

# Vue
mitosis compile --to=vue src/components/Button.lite.tsx -o dist/vue/

# Svelte
mitosis compile --to=svelte src/components/Button.lite.tsx -o dist/svelte/

# Angular
mitosis compile --to=angular src/components/Button.lite.tsx -o dist/angular/
```

### Output: React
```tsx
// dist/react/Button.tsx (auto-generated)
import { useState } from "react"

export function Button({ label, onClick }: { label: string; onClick: () => void }) {
  const [hovered, setHovered] = useState(false)
  return (
    <button
      className="btn"
      onMouseEnter={() => setHovered(true)}
      onMouseLeave={() => setHovered(false)}
      onClick={onClick}
    >
      {label}
    </button>
  )
}
```

---

## 4. Quick Token Recipe (Không có Figma)

Nếu không có Figma, tạo thẳng CSS variables:

```css
/* tokens/base.css */
:root {
  /* Brand */
  --color-primary: #3B82F6;
  --color-primary-hover: #2563EB;
  --color-primary-light: #EFF6FF;

  /* Semantic */
  --color-bg: #FFFFFF;
  --color-bg-secondary: #F8FAFC;
  --color-text: #0F172A;
  --color-text-muted: #64748B;
  --color-border: #E2E8F0;

  /* Spacing */
  --space-1: 4px; --space-2: 8px;  --space-3: 12px;
  --space-4: 16px; --space-6: 24px; --space-8: 32px;

  /* Radius */
  --radius-sm: 4px; --radius-md: 8px;
  --radius-lg: 12px; --radius-full: 9999px;
}
```
