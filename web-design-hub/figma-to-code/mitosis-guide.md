# Mitosis — Multi-Framework Component Guide

> Write UI components once, compile to React, Vue, Svelte, Angular, Solid, Qwik  
> Source: https://github.com/BuilderIO/mitosis  
> Phù hợp khi: Multi-stack projects, design system cần chạy nhiều framework

---

## Khi nào dùng Mitosis?

✅ Dùng khi:
- Build design system/component library dùng cho nhiều team (React team + Vue team)
- Muốn migrate từ framework này sang framework khác dần dần
- Build white-label product cho nhiều platform

❌ Không cần khi:
- Chỉ dùng 1 framework duy nhất → Dùng shadcn/ui + Tailwind là đủ
- Project nhỏ, 1 team → Over-engineering

---

## Setup

```bash
npm install -g @builder.io/mitosis-cli
npm install @builder.io/mitosis
```

---

## Quy tắc viết Mitosis component

```tsx
// ✅ Supported
import { useStore, Show, For } from "@builder.io/mitosis"

// ❌ Không dùng: hooks React-specific như useState, useEffect
// ❌ Không dùng: Vue Composition API, Svelte stores trực tiếp
```

### Template chuẩn
```tsx
// src/components/ComponentName.lite.tsx
import { useStore, Show, For } from "@builder.io/mitosis"

interface Props {
  label: string
  variant?: 'primary' | 'secondary'
  disabled?: boolean
  onClick?: () => void
}

export default function ComponentName(props: Props) {
  const state = useStore({
    isHovered: false,
  })

  return (
    <button
      class={`btn btn-${props.variant ?? 'primary'}`}
      disabled={props.disabled}
      onMouseEnter={() => (state.isHovered = true)}
      onMouseLeave={() => (state.isHovered = false)}
      onClick={() => props.onClick?.()}
    >
      <Show when={state.isHovered}>
        <span class="hover-indicator" />
      </Show>
      {props.label}
    </button>
  )
}
```

---

## Compile commands

```bash
# React (TypeScript)
mitosis compile --to=react --typescript src/components/Button.lite.tsx -o dist/react/

# Vue 3
mitosis compile --to=vue src/components/Button.lite.tsx -o dist/vue/

# Svelte
mitosis compile --to=svelte src/components/Button.lite.tsx -o dist/svelte/

# Angular
mitosis compile --to=angular src/components/Button.lite.tsx -o dist/angular/

# Solid
mitosis compile --to=solid src/components/Button.lite.tsx -o dist/solid/

# Compile tất cả cùng lúc (dùng script)
npx mitosis build
```

### mitosis.config.cjs
```js
// mitosis.config.cjs
module.exports = {
  files: 'src/**/*.lite.tsx',
  targets: ['react', 'vue', 'svelte'],
  options: {
    react: { typescript: true },
    vue: { typescript: true },
  },
}
```

---

## Conditional Rendering & Loops

```tsx
import { Show, For } from "@builder.io/mitosis"

export default function List(props: { items: string[]; loading: boolean }) {
  return (
    <div>
      <Show when={props.loading}>
        <div class="skeleton" />
      </Show>
      <Show when={!props.loading}>
        <ul>
          <For each={props.items}>
            {(item) => <li>{item}</li>}
          </For>
        </ul>
      </Show>
    </div>
  )
}
```

---

## Giới hạn cần biết

| Feature | Support |
|---------|---------|
| Props | ✅ Full |
| Local state (useStore) | ✅ Full |
| Show/For | ✅ Full |
| Event handlers | ✅ Full |
| useEffect equivalent | ✅ onMount/onUpdate |
| Context API | ⚠️ Limited |
| Complex hooks (useRef, forwardRef) | ❌ Manual per framework |
| CSS-in-JS | ❌ Use CSS classes |

---

## Alternative: Nếu không dùng Mitosis

Dùng **Web Components** (native browser):
```js
class MyButton extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `<button class="btn">${this.getAttribute('label')}</button>`
  }
}
customElements.define('my-button', MyButton)
```
→ Dùng được trong mọi framework mà không cần build step.
