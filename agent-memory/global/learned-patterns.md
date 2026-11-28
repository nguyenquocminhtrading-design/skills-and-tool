# Learned Patterns — Global Agent Memory

> Patterns discovered through experience with this user's projects.
> Add entries when you discover a reusable approach.

## Pattern Format
```
## PATTERN-001: [Name]
- **Context**: When to apply this
- **Pattern**: The approach
- **Example**: Code or command snippet
- **Source**: Where/how this was discovered
```

---

## PATTERN-001: shadcn/ui Component Customization
- **Context**: When a shadcn/ui component needs design adjustments
- **Pattern**: Modify the component file directly (we own it), use `cn()` for variant classes
- **Example**:
```tsx
// components/ui/button.tsx — add a new variant
const buttonVariants = cva("...", {
  variants: {
    variant: {
      // existing variants...
      gradient: "bg-gradient-to-r from-purple-600 to-blue-600 text-white hover:opacity-90",
    }
  }
})
```
- **Source**: web-design-hub/shadcn-reference/components.md

## PATTERN-002: Next.js App Router Layout Pattern
- **Context**: Setting up consistent page layouts with shared nav/footer
- **Pattern**: Root layout wraps everything, nested layouts for specific sections
- **Example**:
```
app/
  layout.tsx          ← Root: html, body, global providers
  (marketing)/
    layout.tsx        ← Marketing layout: Nav + Footer
    page.tsx          ← Landing page
  (dashboard)/
    layout.tsx        ← Dashboard layout: Sidebar + Header
    page.tsx          ← Dashboard home
```
- **Source**: Learned from Next.js App Router migration projects

## PATTERN-003: Tailwind Responsive Design Order
- **Context**: Every responsive design implementation
- **Pattern**: Always mobile-first: base → sm → md → lg → xl → 2xl
- **Example**: `className="text-sm md:text-base lg:text-lg"`
- **Source**: CSS best practices

---
*Add new patterns here as they are discovered.*
