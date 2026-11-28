# Color Palette & Typography — AI Agent Guide

> Dùng file này khi cần chọn màu, generate palette, check contrast, hay thiết lập typography.  
> Tools: Tailwind colors (zero-dep) → chroma.js (programmatic) → oklch (modern CSS)

---

## 🎨 1. Tailwind Color Scale (Dùng trước tiên — zero dependency)

### Tailwind built-in palettes
```
slate, gray, zinc, neutral, stone      ← Neutral backgrounds
red, orange, amber, yellow             ← Warning/danger
lime, green, emerald, teal             ← Success
cyan, sky, blue, indigo                ← Primary/info  
violet, purple, fuchsia, pink, rose    ← Accent/brand
```

### Cách dùng đúng
```html
<!-- Background: 50-100 (light), 800-950 (dark) -->
<div class="bg-slate-50 dark:bg-slate-900">

<!-- Text: 600-700 (normal), 400-500 (muted) -->
<p class="text-slate-700 dark:text-slate-300">
<p class="text-slate-500">Muted text</p>

<!-- Primary brand: Chọn 1 color, dùng 500 cho default, 600 hover -->
<button class="bg-blue-500 hover:bg-blue-600 text-white">
```

### CSS Variables (shadcn/ui theming)
```css
/* globals.css — thay đổi tại đây để brand toàn bộ app */
:root {
  --primary: 221.2 83.2% 53.3%;        /* HSL của màu chính */
  --primary-foreground: 210 40% 98%;   /* Text trên primary */
  --accent: 210 40% 96.1%;
  --muted: 210 40% 96.1%;
  --muted-foreground: 215.4 16.3% 46.9%;
}
```

---

## 🔬 2. chroma.js — Programmatic Color Manipulation

> Install: `npm install chroma-js`  
> Docs: https://gka.github.io/chroma.js/

### Generate color palette từ 1 brand color
```js
import chroma from 'chroma-js'

const brand = '#3B82F6'  // blue-500

// Tạo scale 10 bước (giống Tailwind)
const scale = chroma.scale(['white', brand, 'black']).mode('lch').colors(10)
// → ['#ffffff', '#e8f1fe', '#c7dcfd', '#93b8fb', '#5e93f9', '#3B82F6', '#2b6fe0', '#1a5bca', '#0d44a6', '#000000']

// Lighter/Darker
const light = chroma(brand).brighten(1).hex()  // '#79adf9'
const dark  = chroma(brand).darken(1).hex()    // '#1a5bca'

// Analogous colors
const warm = chroma(brand).set('hsl.h', '+30').hex()  // Shift hue +30deg
const cool = chroma(brand).set('hsl.h', '-30').hex()  // Shift hue -30deg
```

### Contrast checking (WCAG)
```js
import chroma from 'chroma-js'

function checkContrast(fg: string, bg: string) {
  const ratio = chroma.contrast(fg, bg)
  return {
    ratio: ratio.toFixed(2),
    AA: ratio >= 4.5,       // WCAG AA (normal text)
    AALarge: ratio >= 3,    // WCAG AA (large text, 18px+)
    AAA: ratio >= 7,        // WCAG AAA
  }
}

// Examples
checkContrast('#3B82F6', '#ffffff')  // { ratio: '3.59', AA: false, AALarge: true }
checkContrast('#1D4ED8', '#ffffff')  // { ratio: '7.31', AA: true, AAA: true }

// Find accessible color automatically
function makeAccessible(color: string, background: string, minRatio = 4.5) {
  let c = chroma(color)
  while (chroma.contrast(c, background) < minRatio) {
    c = c.darken(0.1)
  }
  return c.hex()
}
```

### Generate gradient
```js
// Smooth gradient between colors
const gradient = chroma.scale(['#ff6b6b', '#feca57', '#48dbfb'])
  .mode('lch')  // Perceptually uniform
  .colors(5)

// CSS gradient string
const css = `linear-gradient(135deg, ${gradient.join(', ')})`
```

---

## ✍️ 3. Typography Scale

### Tailwind Font Size Scale
```
text-xs    → 12px  (captions, labels)
text-sm    → 14px  (body small, helper text)
text-base  → 16px  (body default)
text-lg    → 18px  (body large)
text-xl    → 20px  (subheading)
text-2xl   → 24px  (heading 4)
text-3xl   → 30px  (heading 3)
text-4xl   → 36px  (heading 2)
text-5xl   → 48px  (heading 1 desktop)
text-6xl   → 60px  (hero heading)
text-7xl   → 72px  (hero heading XL)
```

### Font Pairing Recipes (Google Fonts)
```css
/* Professional SaaS */
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap');
body { font-family: 'Inter', sans-serif; }

/* Modern Tech */
@import url('https://fonts.googleapis.com/css2?family=Geist:wght@400;500;600;700&display=swap');

/* Elegant Portfolio */
@import url('https://fonts.googleapis.com/css2?family=Playfair+Display:wght@700&family=Lato:wght@400;700&display=swap');
h1, h2 { font-family: 'Playfair Display', serif; }
body    { font-family: 'Lato', sans-serif; }

/* Creative Agency */
@import url('https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;700&display=swap');
```

### Line Height & Letter Spacing
```html
<!-- Heading: tight tracking, loose leading -->
<h1 class="text-5xl font-bold leading-tight tracking-tighter">

<!-- Body: normal -->
<p class="text-base leading-relaxed">

<!-- Hero big text -->
<h1 class="text-7xl font-black leading-none tracking-tighter">
```

---

## 🌙 4. Dark Mode Color Strategy

```css
/* Pattern: Flip the scale */
/* Light: bg-slate-50, text-slate-900 */
/* Dark:  bg-slate-900, text-slate-50  */

/* shadcn/ui approach (recommended) */
:root { --background: 0 0% 100%; --foreground: 222.2 84% 4.9%; }
.dark { --background: 222.2 84% 4.9%; --foreground: 210 40% 98%; }
```

### Dark mode Tailwind classes
```html
<div class="bg-white dark:bg-slate-900 text-slate-900 dark:text-slate-50">
  <p class="text-slate-600 dark:text-slate-400">Secondary text</p>
  <div class="border-slate-200 dark:border-slate-800">
</div>
```

---

## 🔗 Resources
- Tailwind colors: https://tailwindcss.com/docs/customizing-colors
- chroma.js docs: https://gka.github.io/chroma.js/
- Contrast checker: https://webaim.org/resources/contrastchecker/
- Color palettes: https://coolors.co / https://palettte.app
- oklch picker: https://oklch.com
