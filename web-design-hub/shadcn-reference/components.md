# shadcn/ui Component Reference — AI Agent Cheat Sheet

> Source: https://ui.shadcn.com/docs/components  
> Stack: React + Tailwind CSS + Radix UI  
> Install: `npx shadcn@latest add <component-name>`

---

## 🚀 Cài Đặt Nhanh

```bash
# Init shadcn trong project (chạy 1 lần)
npx shadcn@latest init

# Thêm component
npx shadcn@latest add button
npx shadcn@latest add card
npx shadcn@latest add dialog
```

---

## 📦 Landing Page Components

### Hero Section
```bash
npx shadcn@latest add button badge
```
```tsx
// Pattern chuẩn cho Hero
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"

export function Hero() {
  return (
    <section className="flex flex-col items-center text-center py-20 gap-6">
      <Badge variant="outline">New Release</Badge>
      <h1 className="text-5xl font-bold tracking-tight max-w-3xl">
        Your headline goes here
      </h1>
      <p className="text-muted-foreground text-xl max-w-2xl">
        Subheadline supporting copy
      </p>
      <div className="flex gap-3">
        <Button size="lg">Get Started</Button>
        <Button variant="outline" size="lg">Learn More</Button>
      </div>
    </section>
  )
}
```

### Pricing Cards
```bash
npx shadcn@latest add card badge separator
```
```tsx
// 3-tier pricing pattern
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"

const tiers = [
  { name: "Starter", price: "$9", features: ["5 users", "10GB", "Basic support"] },
  { name: "Pro", price: "$29", featured: true, features: ["25 users", "100GB", "Priority support"] },
  { name: "Enterprise", price: "Custom", features: ["Unlimited", "1TB", "24/7 support"] },
]

export function Pricing() {
  return (
    <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
      {tiers.map((tier) => (
        <Card key={tier.name} className={tier.featured ? "border-primary shadow-lg" : ""}>
          <CardHeader>
            {tier.featured && <Badge className="w-fit">Most Popular</Badge>}
            <CardTitle>{tier.name}</CardTitle>
            <span className="text-3xl font-bold">{tier.price}</span>
          </CardHeader>
          <CardContent className="space-y-4">
            <ul className="space-y-2 text-sm text-muted-foreground">
              {tier.features.map(f => <li key={f}>✓ {f}</li>)}
            </ul>
            <Button className="w-full" variant={tier.featured ? "default" : "outline"}>
              Get {tier.name}
            </Button>
          </CardContent>
        </Card>
      ))}
    </div>
  )
}
```

### Testimonials
```bash
npx shadcn@latest add card avatar
```
```tsx
import { Card, CardContent } from "@/components/ui/card"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"

const testimonials = [
  { name: "Sarah Chen", role: "CEO at TechCorp", quote: "This changed everything for our team.", avatar: "SC" },
  { name: "Marcus Lee", role: "Designer", quote: "The UI is incredibly intuitive.", avatar: "ML" },
]

export function Testimonials() {
  return (
    <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
      {testimonials.map((t) => (
        <Card key={t.name}>
          <CardContent className="pt-6 space-y-4">
            <p className="text-muted-foreground italic">"{t.quote}"</p>
            <div className="flex items-center gap-3">
              <Avatar><AvatarImage src="" /><AvatarFallback>{t.avatar}</AvatarFallback></Avatar>
              <div><p className="font-semibold text-sm">{t.name}</p><p className="text-xs text-muted-foreground">{t.role}</p></div>
            </div>
          </CardContent>
        </Card>
      ))}
    </div>
  )
}
```

### FAQ Accordion
```bash
npx shadcn@latest add accordion
```
```tsx
import { Accordion, AccordionContent, AccordionItem, AccordionTrigger } from "@/components/ui/accordion"

const faqs = [
  { q: "How does it work?", a: "Simply sign up and start using our platform immediately." },
  { q: "Can I cancel anytime?", a: "Yes, no long-term contracts. Cancel with one click." },
]

export function FAQ() {
  return (
    <Accordion type="single" collapsible className="max-w-2xl mx-auto">
      {faqs.map((faq, i) => (
        <AccordionItem key={i} value={`item-${i}`}>
          <AccordionTrigger>{faq.q}</AccordionTrigger>
          <AccordionContent>{faq.a}</AccordionContent>
        </AccordionItem>
      ))}
    </Accordion>
  )
}
```

---

## 📊 Dashboard / Admin Components

### Data Table
```bash
npx shadcn@latest add table badge button
```

### Form
```bash
npx shadcn@latest add form input label select textarea
```

### Sidebar Navigation
```bash
npx shadcn@latest add sidebar sheet
```

### Modal / Dialog
```bash
npx shadcn@latest add dialog
```

### Toast Notifications
```bash
npx shadcn@latest add sonner
```
```tsx
import { toast } from "sonner"
// Usage:
toast.success("Saved successfully!")
toast.error("Something went wrong")
```

---

## 🎨 Theming

### CSS Variables (globals.css)
```css
:root {
  --background: 0 0% 100%;
  --foreground: 222.2 84% 4.9%;
  --primary: 221.2 83.2% 53.3%;  /* Change this for brand color */
  --radius: 0.5rem;               /* Change for rounder/sharper corners */
}
```

### Dark Mode
```bash
# Already included if you used: npx shadcn@latest init
# Just add class="dark" to <html>
```

---

## 🔗 Resources
- Docs: https://ui.shadcn.com/docs
- Components: https://ui.shadcn.com/docs/components
- Themes: https://ui.shadcn.com/themes
- Blocks (full page sections): https://ui.shadcn.com/blocks
