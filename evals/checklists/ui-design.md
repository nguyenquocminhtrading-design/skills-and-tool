# UI Design Checklist

> Run before shipping any UI component or page layout.
> Score: ✅ Pass | ⚠️ Warning | ❌ Fail (must fix)

## Visual Design
- [ ] Consistent spacing (4px/8px grid system)?
- [ ] Clear visual hierarchy (heading sizes distinct)?
- [ ] Color palette limited (3 main colors + neutrals)?
- [ ] No clashing or jarring color combinations?
- [ ] Typography: max 2 font families?
- [ ] Text line length: 60-75 characters for body copy?

## Responsiveness
- [ ] Works on 375px (mobile)?
- [ ] Works on 768px (tablet)?
- [ ] Works on 1280px+ (desktop)?
- [ ] No horizontal scroll on mobile?
- [ ] Images don't overflow containers?
- [ ] Text remains readable at all sizes?

## Accessibility (WCAG 2.1 AA)
- [ ] Text contrast ≥ 4.5:1 (normal), ≥ 3:1 (large text)?
- [ ] All interactive elements keyboard-accessible?
- [ ] Focus indicators visible (not removed with outline:none)?
- [ ] Touch targets ≥ 44x44px?
- [ ] Images have alt text?
- [ ] Form inputs have associated labels?
- [ ] No information conveyed by color alone?

## Interaction
- [ ] Hover states for all interactive elements?
- [ ] Loading states shown for async actions?
- [ ] Error states shown for form validation?
- [ ] Empty states handled (not just blank)?
- [ ] Animations: duration 200-400ms, respects prefers-reduced-motion?

## Performance
- [ ] Images use next/image or have explicit width/height (no CLS)?
- [ ] No layout shift on load (CLS < 0.1)?
- [ ] Fonts preloaded (no FOIT)?
- [ ] Heavy components lazy-loaded?

## Final Score
- Total items: __
- ✅ Pass: __
- ⚠️ Warning: __
- ❌ Fail: __
- **Status**: ✅ READY / ❌ NEEDS WORK
