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

## PATTERN-004: Embed fonts into PPTX via OOXML post-processing
- **Context**: `python-pptx` has no font-embedding API; decks using a non-default font (e.g., Aptos) fall back on machines without it.
- **Pattern**: After saving the PPTX, rewrite the ZIP: add `ppt/fonts/fontN.fntdata`, add `relationships/font` entries in `ppt/_rels/presentation.xml.rels`, set `embedTrueTypeFonts="true"` and `<p:embeddedFontLst>` in `ppt/presentation.xml`, add `<Default Extension="fntdata" ContentType="application/x-fontdata"/>` in `[Content_Types].xml`. On Windows call `os.close(fd)` right after `mkstemp`, then `os.replace`.
- **Example**:
```python
rel.set("Type", f"{ns_r}/font"); rel.set("Target", f"fonts/font{idx}.fntdata")
ef = etree.SubElement(lst, f"{{{ns_p}}}embeddedFont")
etree.SubElement(ef, f"{{{ns_p}}}font").set("typeface", face)
etree.SubElement(ef, f"{{{ns_p}}}regular").set(f"{{{ns_r}}}id", rid)
```
- **Source**: DOAU `src/report/generate_exco_report.py::_embed_pptx_fonts` (verified embedded fonts render in LibreOffice PDF).

## PATTERN-005: Build native editable PPTX from HTML DOM geometry
- **Context**: Need editable slides (text/cards/tables) from an HTML deck without redrawing layout manually.
- **Pattern**: Open HTML in Playwright at fixed viewport; extract per-element rects + computed styles + rich runs via JS; map CSS px → inches with `sx = slide_width_in / canvas_px_width`, `pt = px * sx * 72`; build shapes bottom-up; set zero textbox margins, exact `Pt(pt*1.2)` line spacing, run-level font names; hide `.cover-content` before screenshotting cover background so cover text stays native; use Plotly PNGs only for charts.
- **Example**:
```python
sx = 20.0 / 1280.0
x, y, w, h = (Inches(v["x"] * sx), Inches(v["y"] * sx), Inches(v["w"] * sx), Inches(v["h"] * sx))
p.line_spacing = Pt(pt_value * 1.2)
run.font.name = "Aptos Bold" if bold else "Aptos"
```
- **Source**: DOAU `generate_exco_report.py::export_exco_pptx`, `tests/test_exco_pptx_export.py`.

## PATTERN-006: Verify PPTX rendering with LibreOffice headless + PyMuPDF
- **Context**: PowerPoint COM automation fails (`0x80080005`) and XML inspection does not show real font/wrap behavior.
- **Pattern**: Convert PPTX → PDF with `soffice --headless --norestore -env:UserInstallation=file:///<temp-profile> --convert-to pdf --outdir <out> <pptx>`; render pages with PyMuPDF `get_pixmap(dpi=120)`; check `doc.get_page_fonts(0)` includes the embedded font name (subset prefix like `BAAAAA+Aptos`); compare against reference deck rendered the same way; clean temp files.
- **Example**:
```python
import fitz
doc = fitz.open(pdf_path)
print([f[3] for f in doc.get_page_fonts(0)])
for i, page in enumerate(doc, 1):
    page.get_pixmap(dpi=120).save(f"slide_{i:02d}.png")
```
- **Source**: DOAU verification workflow 2026-12-24.

## PATTERN-007: Measure table column widths from exactly one row
- **Context**: Mapping HTML tables to native PPTX tables; computing column widths from DOM.
- **Pattern**: Use `table.querySelector('tr').querySelectorAll('th,td')` to read one row's cell widths. Avoid `tr:first-child th, tr:first-child td` which matches both the header row and the first body row (double-length list → columns shrunk ~50% after normalization).
- **Example**:
```js
column_widths: [...t.querySelector('tr').querySelectorAll('th,td')].map(c => c.getBoundingClientRect().width)
```
- **Source**: DOAU bug fix in `_EXTRACT_JS` (2026-12-24).

## PATTERN-008: Two-tier visual quality gate with locked defaults
- **Context**: Need objective, repeatable slide layout QA before exporting PPTX.
- **Pattern**: Measure per-slide browser metrics (content fill, visual share, bottom gap, takeaway share, chart height, min fonts, clip/overlap/overflow); use named target constants (WARN band) and fail boundaries at module top; classify cover/control/data/chart slides; write `.md` + `.json`; raise on FAIL; append PPTX structure check to same artifacts; add PASS/FAIL tests; tune thresholds only from an approved reference deck and log changes.
- **Example**:
```python
MIN_CONTENT_FILL = 75.0; WARN_CONTENT_FILL = 65.0
reviews = review_exco_visuals(html, md_path, json_path, expected_slides=13)
```
- **Source**: DOAU `src/report/exco_visual_review.py`, `tests/test_exco_visual_review.py`.

## PATTERN-009: Enforce guardrails in three layers (rule + gate + validator/permission)
- **Context**: When a hub guideline must be reliably followed by every future agent session, a note in memory/README alone is not enough.
- **Pattern**: (1) always-on rule under `agent-runtime/rules/*.md` (auto-loaded via `opencode.jsonc` `instructions` glob) with concrete stop/ask behaviour; (2) workflow/template gate (`contract_confirmed`, `tests_pass`, evidence table, rollback, independent-review section); (3) automated check in `verify-hub.ps1`/`evals/run-evals.ps1`/`hub-doctor.ps1` and host permission (`opencode.jsonc`) where enforceable. Test with a demo ambiguous request and a temp-repo dry-run.
- **Example**:
```text
rules/01-task-contract.md -> workflow feature-build.yaml gate contract_confirmed -> run-evals.ps1 checks rule/plan sections
opencode.jsonc permission deny edit **/DOAU/01_raw_drop/** + rule 02-change-safety pipeline-only
```
- **Source**: Hub guardrail hardening 2026-12-24 (`AI_CODE_RISK_GUARDRAIL_PLAN.md`).

---
*Add new patterns here as they are discovered.*
