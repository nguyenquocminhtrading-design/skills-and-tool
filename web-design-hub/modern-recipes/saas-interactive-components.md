# SaaS Interactive Components (Bộ Linh Kiện Tương Tác SaaS)

> **Mục tiêu**: Cung cấp mã nguồn chuẩn cho các thành phần UI phức tạp, có tính tương tác cao mà bất kỳ Landing Page / SaaS nào cũng cần.

---

## 1. Pricing Switcher (Chuyển Đổi Tháng / Năm Có Giảm Giá)

```tsx
'use client';
import React, { useState } from 'react';
import { Check } from 'lucide-react';

export function SaaSInteractivePricing() {
  const [isAnnual, setIsAnnual] = useState(true);

  const plans = [
    {
      name: 'Khởi Nghiệp',
      desc: 'Dành cho cá nhân và nhóm nhỏ bắt đầu tích hợp AI.',
      monthlyPrice: 19,
      annualPrice: 15,
      features: ['50,000 Token AI/tháng', 'Tối đa 3 Agent cùng lúc', 'Hỗ trợ qua cộng đồng'],
    },
    {
      name: 'Chuyên Nghiệp',
      desc: 'Dành cho đội ngũ phát triển sản phẩm cần hiệu suất cao.',
      monthlyPrice: 49,
      annualPrice: 39,
      popular: true,
      features: ['Không giới hạn Token', 'Tối đa 20 Agent song song', 'Hỗ trợ ưu tiên 24/7', 'Tùy chỉnh Persona'],
    },
  ];

  return (
    <div className="mx-auto max-w-5xl px-6 py-20 text-center">
      {/* Switcher Toggle */}
      <div className="inline-flex items-center gap-3 rounded-full border border-zinc-200 bg-zinc-100 p-1.5 dark:border-zinc-800 dark:bg-zinc-900">
        <button
          onClick={() => setIsAnnual(false)}
          className={`rounded-full px-5 py-2 text-sm font-medium transition-all ${
            !isAnnual ? 'bg-white shadow text-zinc-900 dark:bg-zinc-800 dark:text-zinc-100' : 'text-zinc-500'
          }`}
        >
          Thanh toán hàng tháng
        </button>
        <button
          onClick={() => setIsAnnual(true)}
          className={`flex items-center gap-2 rounded-full px-5 py-2 text-sm font-medium transition-all ${
            isAnnual ? 'bg-white shadow text-zinc-900 dark:bg-zinc-800 dark:text-zinc-100' : 'text-zinc-500'
          }`}
        >
          Thanh toán hàng năm
          <span className="rounded-full bg-emerald-500/10 px-2.5 py-0.5 text-xs font-semibold text-emerald-600 dark:text-emerald-400">
            Tiết kiệm 20%
          </span>
        </button>
      </div>

      {/* Cards Matrix */}
      <div className="mt-12 grid grid-cols-1 gap-8 md:grid-cols-2">
        {plans.map((p) => {
          const price = isAnnual ? p.annualPrice : p.monthlyPrice;
          return (
            <div
              key={p.name}
              className={`relative rounded-3xl p-8 text-left transition-all ${
                p.popular
                  ? 'border-2 border-purple-500 bg-white shadow-xl dark:bg-zinc-900'
                  : 'border border-zinc-200 bg-white/70 dark:border-zinc-800 dark:bg-zinc-900/50'
              }`}
            >
              {p.popular && (
                <span className="absolute -top-3.5 right-8 rounded-full bg-purple-600 px-3 py-1 text-xs font-bold uppercase tracking-wider text-white">
                  Khuyên dùng
                </span>
              )}
              <h3 className="text-2xl font-bold">{p.name}</h3>
              <p className="mt-2 text-sm text-zinc-500 dark:text-zinc-400">{p.desc}</p>
              <div className="mt-6 flex items-baseline gap-1">
                <span className="text-5xl font-extrabold tracking-tight">${price}</span>
                <span className="text-zinc-500">/tháng</span>
              </div>
              <ul className="mt-8 space-y-3">
                {p.features.map((f) => (
                  <li key={f} className="flex items-center gap-3 text-sm text-zinc-700 dark:text-zinc-300">
                    <Check className="h-4 w-4 text-purple-600 dark:text-purple-400" />
                    {f}
                  </li>
                ))}
              </ul>
              <button
                className={`mt-8 w-full rounded-2xl py-3.5 text-sm font-semibold transition-all ${
                  p.popular
                    ? 'bg-purple-600 text-white shadow-lg hover:bg-purple-500'
                    : 'bg-zinc-100 text-zinc-900 hover:bg-zinc-200 dark:bg-zinc-800 dark:text-zinc-100 dark:hover:bg-zinc-700'
                }`}
              >
                Bắt đầu ngay
              </button>
            </div>
          );
        })}
      </div>
    </div>
  );
}
```

---

## 2. Infinite Logo Marquee (Băng Chuyền Logo Khách Hàng Vô Tận)

```tsx
export function InfiniteLogoMarquee() {
  const logos = ['OpenAI', 'Google', 'Vercel', 'Stripe', 'Supabase', 'GitHub'];

  return (
    <div className="w-full overflow-hidden py-12">
      <p className="mb-6 text-center text-xs font-semibold uppercase tracking-widest text-zinc-400">
        Được tin dùng bởi các kỹ sư hàng đầu tại
      </p>
      <div className="relative flex w-full overflow-x-hidden [mask-image:linear-gradient(to_right,transparent,white_20%,white_80%,transparent)]">
        <div className="flex shrink-0 animate-marquee items-center gap-16 whitespace-nowrap">
          {logos.concat(logos).map((logo, idx) => (
            <span key={idx} className="text-xl font-bold tracking-tight text-zinc-400 opacity-60 hover:opacity-100 transition-opacity">
              {logo}
            </span>
          ))}
        </div>
      </div>
    </div>
  );
}
```
*(Thêm keyframe marquee vào Tailwind: `keyframes: { marquee: { '0%': { transform: 'translateX(0%)' }, '100%': { transform: 'translateX(-50%)' } } }`)*
