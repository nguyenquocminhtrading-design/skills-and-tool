# Animation & Micro-interaction Cheat Sheet

> Cho AI agent: Tra file này trước khi implement bất kỳ animation nào.  
> Ponytail rule: animate.css → Tailwind animate → anime.js → Framer Motion (theo thứ tự phức tạp tăng dần)

---

## 🎯 Chọn Tool Nào?

```
Cần animation?
├── Chỉ cần 1-2 effect đơn giản (fade, slide, bounce)
│   └── → Tailwind CSS classes (animate-*, transition-*) ← LUÔN THỬ TRƯỚC
├── Nhiều effect phổ biến, không cần custom
│   └── → animate.css  (CDN: https://animate.style)
├── Animation phức tạp, timing control, sequence, path
│   └── → anime.js  (4KB gzipped)
├── Component-level animation trong React
│   └── → Framer Motion (motion/react)
└── Scroll-triggered, parallax, complex timeline
    └── → GSAP (nếu đã có license)
```

---

## 1. Tailwind CSS Animations (Zero dependency — dùng trước tiên)

### Utilities sẵn có
```html
<!-- Fade -->
<div class="animate-pulse">Loading skeleton</div>
<div class="animate-ping">Notification dot</div>

<!-- Spin -->
<div class="animate-spin">⟳ Loading</div>

<!-- Bounce -->
<div class="animate-bounce">↓ Scroll</div>
```

### Custom keyframes trong tailwind.config
```js
// tailwind.config.js
module.exports = {
  theme: {
    extend: {
      keyframes: {
        'fade-in': { from: { opacity: '0', transform: 'translateY(10px)' }, to: { opacity: '1', transform: 'translateY(0)' } },
        'slide-in': { from: { transform: 'translateX(-100%)' }, to: { transform: 'translateX(0)' } },
      },
      animation: {
        'fade-in': 'fade-in 0.3s ease-out',
        'slide-in': 'slide-in 0.4s ease-out',
      },
    },
  },
}
```
```html
<div class="animate-fade-in">Fades in on mount</div>
```

### Transitions (hover effects)
```html
<!-- Hover scale -->
<button class="transition-transform hover:scale-105 duration-200">Hover me</button>

<!-- Hover color -->
<a class="transition-colors hover:text-primary duration-150">Link</a>

<!-- Card lift -->
<div class="transition-shadow hover:shadow-xl duration-300">Card</div>
```

---

## 2. anime.js — Complex Animations

> Install: `npm install animejs`  
> Docs: https://animejs.com/documentation/

### Basic usage
```js
import anime from 'animejs'

// Fade in elements
anime({
  targets: '.hero-text',
  opacity: [0, 1],
  translateY: [20, 0],
  duration: 600,
  easing: 'easeOutQuad',
})
```

### Staggered entrance (cards, list items)
```js
anime({
  targets: '.card',
  opacity: [0, 1],
  translateY: [30, 0],
  delay: anime.stagger(100),  // 100ms between each card
  duration: 500,
  easing: 'easeOutExpo',
})
```

### Scroll-triggered (intersection observer + anime)
```js
const observer = new IntersectionObserver((entries) => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      anime({
        targets: entry.target,
        opacity: [0, 1],
        translateY: [40, 0],
        duration: 800,
        easing: 'easeOutQuart',
      })
      observer.unobserve(entry.target)
    }
  })
}, { threshold: 0.1 })

document.querySelectorAll('.animate-on-scroll').forEach(el => observer.observe(el))
```

### Number counter (stats section)
```js
anime({
  targets: { value: 0 },
  value: 10000,
  round: 1,
  duration: 2000,
  easing: 'easeOutExpo',
  update: (anim) => {
    document.querySelector('.counter').textContent = anim.animations[0].currentValue.toLocaleString()
  }
})
```

### SVG path drawing (logos, icons)
```js
anime({
  targets: 'path',
  strokeDashoffset: [anime.setDashoffset, 0],
  duration: 1500,
  easing: 'easeInOutSine',
})
```

---

## 3. Framer Motion (React components)

> Install: `npm install motion`  
> Docs: https://motion.dev

### Basic fade-in component
```tsx
import { motion } from "motion/react"

export function FadeIn({ children }: { children: React.ReactNode }) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.4, ease: "easeOut" }}
    >
      {children}
    </motion.div>
  )
}
```

### Scroll-triggered reveal
```tsx
import { motion } from "motion/react"
import { useInView } from "motion/react"
import { useRef } from "react"

export function ScrollReveal({ children }: { children: React.ReactNode }) {
  const ref = useRef(null)
  const isInView = useInView(ref, { once: true, margin: "-50px" })

  return (
    <motion.div
      ref={ref}
      initial={{ opacity: 0, y: 40 }}
      animate={isInView ? { opacity: 1, y: 0 } : {}}
      transition={{ duration: 0.6, ease: "easeOut" }}
    >
      {children}
    </motion.div>
  )
}
```

### Staggered list
```tsx
import { motion } from "motion/react"

const container = {
  hidden: { opacity: 0 },
  show: { opacity: 1, transition: { staggerChildren: 0.1 } },
}
const item = {
  hidden: { opacity: 0, y: 20 },
  show: { opacity: 1, y: 0 },
}

export function StaggerList({ items }: { items: string[] }) {
  return (
    <motion.ul variants={container} initial="hidden" animate="show">
      {items.map((i) => (
        <motion.li key={i} variants={item}>{i}</motion.li>
      ))}
    </motion.ul>
  )
}
```

### Page transition (Next.js)
```tsx
// layout.tsx
import { AnimatePresence } from "motion/react"

export default function Layout({ children }: { children: React.ReactNode }) {
  return (
    <AnimatePresence mode="wait">
      <motion.main
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        exit={{ opacity: 0 }}
        transition={{ duration: 0.2 }}
      >
        {children}
      </motion.main>
    </AnimatePresence>
  )
}
```

---

## 4. Common UI Patterns

### Hover card lift
```tsx
<motion.div whileHover={{ y: -4, shadow: "lg" }} transition={{ duration: 0.2 }}>
  <Card>...</Card>
</motion.div>
```

### Button press effect
```tsx
<motion.button whileTap={{ scale: 0.97 }} transition={{ duration: 0.1 }}>
  Click me
</motion.button>
```

### Shimmer loading skeleton
```css
@keyframes shimmer {
  0% { background-position: -200% 0; }
  100% { background-position: 200% 0; }
}
.skeleton {
  background: linear-gradient(90deg, #f0f0f0 25%, #e0e0e0 50%, #f0f0f0 75%);
  background-size: 200% 100%;
  animation: shimmer 1.5s infinite;
}
```
