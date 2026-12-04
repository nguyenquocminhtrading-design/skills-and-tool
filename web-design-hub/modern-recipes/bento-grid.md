# Bento Grid Recipes (Xu Hướng Layout SaaS Hiện Đại)

> **Bento Grid** là xu hướng thiết kế giao diện thẻ bài bất đối xứng (phong cách Apple, Linear, Raycast, Vercel). Giúp hiển thị nhiều tính năng sản phẩm một cách trực quan, phân cấp thị giác rõ ràng và thu hút người dùng.

---

## 🎨 1. Code Mẫu Bento Grid 4 Thẻ Đa Năng (React + Tailwind CSS)

```tsx
import React from 'react';
import { ArrowUpRight, ShieldCheck, Zap, Sparkles } from 'lucide-react';

interface BentoItemProps {
  title: string;
  description: string;
  icon: React.ReactNode;
  className?: string;
  children?: React.ReactNode;
}

export function BentoItem({ title, description, icon, className = '', children }: BentoItemProps) {
  return (
    <div
      className={`group relative overflow-hidden rounded-3xl border border-zinc-200/80 bg-gradient-to-b from-white to-zinc-50/50 p-8 shadow-sm transition-all duration-300 hover:-translate-y-1 hover:border-zinc-300 hover:shadow-md dark:border-zinc-800 dark:from-zinc-900 dark:to-zinc-950/50 dark:hover:border-zinc-700 ${className}`}
    >
      <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-zinc-100 text-zinc-900 shadow-inner dark:bg-zinc-800 dark:text-zinc-100">
        {icon}
      </div>

      <div className="mt-6">
        <h3 className="text-xl font-semibold tracking-tight text-zinc-900 dark:text-zinc-50">
          {title}
        </h3>
        <p className="mt-2 text-sm leading-relaxed text-zinc-600 dark:text-zinc-400">
          {description}
        </p>
      </div>

      {children && <div className="mt-6">{children}</div>}

      <div className="absolute top-6 right-6 opacity-0 transition-opacity duration-200 group-hover:opacity-100">
        <ArrowUpRight className="h-5 w-5 text-zinc-400 dark:text-zinc-500" />
      </div>
    </div>
  );
}

export function SaaSFeaturesBento() {
  return (
    <section className="mx-auto max-w-7xl px-6 py-24">
      <div className="mb-16 text-center">
        <h2 className="text-3xl font-extrabold tracking-tight sm:text-5xl">
          Sức Mạnh Đột Phá Cho Đội Ngũ Của Bạn
        </h2>
        <p className="mt-4 text-lg text-zinc-600 dark:text-zinc-400">
          Tất cả công cụ bạn cần trong một nền tảng thống nhất, tinh gọn và thần tốc.
        </p>
      </div>

      {/* Grid Bất Đối Xứng Chuẩn Bento */}
      <div className="grid grid-cols-1 gap-6 md:grid-cols-3">
        {/* Thẻ lớn: Chiếm 2 cột */}
        <BentoItem
          title="Tự Động Hóa AI Đa Tác Vụ"
          description="Hệ thống Agent tự động phân luồng công việc, xử lý tài liệu và tối ưu chi phí token theo thời gian thực."
          icon={<Sparkles className="h-6 w-6 text-purple-600 dark:text-purple-400" />}
          className="md:col-span-2"
        >
          {/* Mockup Demo bên trong thẻ */}
          <div className="h-44 w-full rounded-2xl bg-gradient-to-tr from-purple-500/10 via-zinc-100 to-transparent p-4 dark:from-purple-900/20 dark:via-zinc-800/50">
            <div className="flex h-full items-center justify-center rounded-xl border border-dashed border-zinc-300 dark:border-zinc-700">
              <span className="text-xs font-mono text-zinc-500">Preview: AI Agent Live Orchestration Pipeline</span>
            </div>
          </div>
        </BentoItem>

        {/* Thẻ nhỏ 1 */}
        <BentoItem
          title="Tốc Độ Thần Tốc"
          description="Độ trễ phản hồi < 200ms trên hạ tầng Edge toàn cầu."
          icon={<Zap className="h-6 w-6 text-amber-500" />}
        />

        {/* Thẻ nhỏ 2 */}
        <BentoItem
          title="Bảo Mật Cấp Doanh Nghiệp"
          description="Mã hóa dữ liệu chuẩn SOC2, tuân thủ GDPR và cô lập sandbox hoàn toàn."
          icon={<ShieldCheck className="h-6 w-6 text-emerald-500" />}
        />

        {/* Thẻ lớn 2: Chiếm 2 cột */}
        <BentoItem
          title="Phân Tích & Báo Cáo Chuyên Sâu"
          description="Theo dõi chi phí token, hiệu suất tác vụ và độ chính xác theo chu kỳ hàng ngày."
          icon={<ArrowUpRight className="h-6 w-6 text-blue-500" />}
          className="md:col-span-2"
        >
          <div className="h-44 w-full rounded-2xl bg-gradient-to-tr from-blue-500/10 via-zinc-100 to-transparent p-4 dark:from-blue-900/20 dark:via-zinc-800/50">
            <div className="flex h-full items-center justify-center rounded-xl border border-dashed border-zinc-300 dark:border-zinc-700">
              <span className="text-xs font-mono text-zinc-500">Preview: Real-time Analytics & Cost Metrics</span>
            </div>
          </div>
        </BentoItem>
      </div>
    </section>
  );
}
```
