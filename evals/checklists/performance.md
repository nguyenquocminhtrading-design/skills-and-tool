# Performance Checklist

> Run before shipping any significant feature. Use Lighthouse + WebPageTest for data.
> Score: ✅ Pass | ⚠️ Warning | ❌ Fail (must fix)

## Core Web Vitals (use Lighthouse or PageSpeed Insights)
- [ ] LCP (Largest Contentful Paint) < 2.5s?
- [ ] INP (Interaction to Next Paint) < 200ms?
- [ ] CLS (Cumulative Layout Shift) < 0.1?
- [ ] FCP (First Contentful Paint) < 1.8s?

## Images
- [ ] All images use next/image or have explicit width/height?
- [ ] Images served in WebP/AVIF format?
- [ ] Hero images preloaded (`<link rel="preload">`)?
- [ ] Off-screen images lazy-loaded?
- [ ] Images appropriately sized (not 2000px wide for 400px display)?

## JavaScript
- [ ] Bundle size analyzed (next-bundle-analyzer or similar)?
- [ ] No large libraries imported for small functionality?
- [ ] Heavy components code-split with dynamic import?
- [ ] Third-party scripts loaded async/defer?
- [ ] No blocking scripts in `<head>`?

## Fonts
- [ ] Google Fonts loaded with `display=swap`?
- [ ] Font files preloaded?
- [ ] Only used weights/subsets loaded?
- [ ] System font stack as fallback?

## Network
- [ ] API responses cached where appropriate?
- [ ] Static assets on CDN?
- [ ] HTTP/2 or HTTP/3 enabled?
- [ ] Gzip/Brotli compression enabled?

## Backend (if applicable)
- [ ] Database queries indexed on filtered/sorted columns?
- [ ] N+1 queries eliminated?
- [ ] Response time p95 < 200ms for read endpoints?
- [ ] Heavy operations moved to background jobs?

## Final Score
- Lighthouse Performance Score: __/100
- LCP: __ s | INP: __ ms | CLS: __
- ✅ Pass: __ | ⚠️ Warning: __ | ❌ Fail: __
- **Status**: ✅ READY / ❌ NEEDS WORK
