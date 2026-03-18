# A4 Publication Validation Report

**Date**: 2026-03-18
**Reviewer**: Print Specialist Agent
**Cross-reference**: `review_logs/print_readiness_report.md` (Publisher Agent)
**Scope**: Full textbook — 3 HTML manuscripts, 8 SVG diagrams, 14 code examples

---

## Executive Summary

This report validates the SystemVerilog OOP 3-day textbook for A4 (210mm x 297mm) print publication. The analysis covers page layout geometry, font sizing, code fitting, diagram scaling, and PDF generation requirements.

**Overall Verdict**: The textbook requires **print CSS additions and targeted fixes** before A4 publication. No structural redesign is needed — the content is well-organized and the fixes are additive (CSS rules, SVG text replacements, code line wrapping).

**Estimated final page count**: 85-100 A4 pages (confirmed, aligns with Publisher report)

---

## 1. A4 Page Layout Validation

### 1.1 A4 Geometry Reference

```
+------ 210mm (8.27") ------+
|                            |
|  20mm   170mm usable  20mm |
|  margin  column width margin|
|                            |
|  +--------------------+    |  297mm (11.69")
|  |                    |    |
|  |   Body text area   |    |  257mm usable height
|  |   170mm x 237mm    |    |  (with header/footer)
|  |                    |    |
|  +--------------------+    |
|  [footer: page number]     |  10mm footer
|                            |  10mm header
+----------------------------+
```

### 1.2 Margin Specifications

| Parameter | Recommended | Notes |
|-----------|-------------|-------|
| Top margin | 20mm | Header area for chapter title |
| Bottom margin | 20mm | Footer area for page numbers |
| Inner margin (binding) | 25mm | Extra 5mm for perfect binding |
| Outer margin | 20mm | Standard |
| Usable width (single-sided) | 170mm | 210 - 20 - 20 |
| Usable width (double-sided, binding page) | 165mm | 210 - 25 - 20 |
| Usable height | 257mm | 297 - 20 - 20 |

### 1.3 Current HTML Layout vs A4

| Property | Current (Screen) | Required (Print A4) | Status |
|----------|-----------------|---------------------|--------|
| `.page-wrapper` max-width | 900px | `none` (fill page) | NEEDS FIX |
| `.page-wrapper` padding | 40px 60px 80px | `0` (margins via @page) | NEEDS FIX |
| `.page-wrapper` box-shadow | yes | `none` | NEEDS FIX |
| Body background | `#f5f6fa` | `white` | NEEDS FIX |

### 1.4 @page CSS Rule (Missing) [CRITICAL]

No `@page` rule exists. Required for A4:

```css
@page {
  size: A4 portrait;        /* 210mm x 297mm */
  margin: 20mm 20mm 20mm 25mm; /* top right bottom left(binding) */
}
@page :first {
  margin-top: 40mm;         /* extra space for chapter opener */
}
```

**Verdict**: FAIL — must add `@media print` and `@page` rules to all 3 manuscripts.

---

## 2. Font & Readability for Print

### 2.1 Body Text Assessment

| Property | Current (Screen) | Recommended (Print) | Assessment |
|----------|-----------------|---------------------|------------|
| Font family | Malgun Gothic, Apple SD Gothic Neo, Noto Sans KR | Same (system Korean fonts) | OK for local print; needs embedding for PDF distribution |
| Body `font-size` | 16px | 11pt (14.67px) | Adequate — 11pt is comfortable for 4+ hour reading |
| `<p>` font-size | 15.5px (~11.6pt) | 11pt | OK |
| `line-height` | 1.8 | 1.5 (print-optimized) | ADJUST — 1.8 wastes vertical space on A4 |
| Text color | `#222` | `#000` or `#111` | ADJUST for sharper print contrast |

### 2.2 Code Font Assessment

| Property | Current | Recommended | Assessment |
|----------|---------|-------------|------------|
| Font family | Consolas, Courier New, monospace | Same | OK (Consolas is excellent for print) |
| Font size | 13.5px (~10pt) | 9pt (12px) | MUST REDUCE to fit 80-char lines |
| Line height | 1.7 | 1.4 | ADJUST for code density |
| Background | `#282c34` (dark) | `#f5f5f5` (light) or white | MUST CHANGE for print |

### 2.3 Code Width Calculation (Critical)

**A4 usable width**: 170mm (single-sided) / 165mm (binding side)

**Character width at various monospace sizes** (Consolas):

| Font Size | Char Width | Chars in 165mm | Chars in 170mm | Fits 80-char? |
|-----------|-----------|----------------|----------------|---------------|
| 10pt | ~2.12mm | 77 chars | 80 chars | BORDERLINE |
| 9.5pt | ~2.01mm | 82 chars | 84 chars | YES |
| 9pt | ~1.90mm | 86 chars | 89 chars | YES |
| 8.5pt | ~1.80mm | 91 chars | 94 chars | YES (fits most) |
| 8pt | ~1.69mm | 97 chars | 100 chars | YES (fits all) |

**Recommendation**: Use **9pt** monospace for code blocks.
- Fits 86-89 characters per line on A4
- 80-char lines fit comfortably
- Lines up to ~86 chars fit without wrapping
- Lines >86 chars (47 lines across all files) need manual wrapping or smaller font

### 2.4 Font Embedding for PDF

**Issue**: The manuscripts reference `'Malgun Gothic'` (Windows), `'Apple SD Gothic Neo'` (macOS), and generic `sans-serif`. For PDF distribution:

- If generating PDF on Windows with Malgun Gothic installed: OK
- If generating PDF on Linux/CI: Korean text will fall back to `sans-serif` and may render incorrectly
- **Recommendation**: Embed Noto Sans KR via `@font-face` or ensure PDF generation machine has Korean fonts

### 2.5 B&W Contrast Validation

| Element | Color | Grayscale Equivalent | Readable in B&W? |
|---------|-------|---------------------|-------------------|
| Body text `#222` | Very dark gray | 13% gray | YES |
| Code text `#abb2bf` (on dark bg) | Medium gray | 70% gray | NO (too faint on white) |
| `.sv-keyword` `#c678dd` | Purple | ~55% gray | POOR |
| `.sv-comment` `#7f8c8d` | Gray italic | ~55% gray | POOR (merges with keyword) |
| `.sv-string` `#98c379` | Green | ~65% gray | POOR |
| `.sv-type` `#e5c07b` | Yellow | ~75% gray | VERY POOR |
| `.sv-number` `#d19a66` | Orange | ~65% gray | POOR |
| `.sv-system` `#61afef` | Blue | ~60% gray | POOR |

**Verdict**: FAIL for B&W. All syntax highlight colors collapse to similar gray shades. Print CSS must use:
- Keywords: `color: #000; font-weight: bold;`
- Comments: `color: #555; font-style: italic;`
- Strings: `color: #333;` (quotes provide distinction)
- Types: `color: #000; text-decoration: underline;`
- Others: `color: #000;`

---

## 3. Image & Diagram Optimization for A4

### 3.1 SVG Dimension Analysis

All SVGs use viewBox with 800px base width. At A4 print:

| SVG File | viewBox | Aspect Ratio | Scaled to 165mm width | Height on page | % of page height |
|----------|---------|-------------|----------------------|----------------|-----------------|
| ch01_fig1 | 800x560 | 1.43:1 | 165mm x 115mm | 115mm | 44.7% |
| ch01_fig2 | 800x400 | 2:1 | 165mm x 82mm | 82mm | 31.9% |
| ch02_fig1 | 800x520 | 1.54:1 | 165mm x 107mm | 107mm | 41.6% |
| ch02_fig2 | 800x440 | 1.82:1 | 165mm x 91mm | 91mm | 35.4% |
| ch02_fig3 | 800x380 | 2.11:1 | 165mm x 78mm | 78mm | 30.4% |
| ch03_fig1 | 800x260 | 3.08:1 | 165mm x 54mm | 54mm | 21.0% |
| ch03_fig2 | 800x320 | 2.5:1 | 165mm x 66mm | 66mm | 25.7% |
| ch03_fig3 | 800x300 | 2.67:1 | 165mm x 62mm | 62mm | 24.1% |

**Assessment**: All diagrams fit within a single A4 page. The tallest (ch01_fig1 at 115mm) uses 44.7% of usable height — leaves room for caption and surrounding text. No diagram needs splitting.

### 3.2 SVG Text Readability at Print Scale

At 165mm width (from 800px viewBox), scale factor = 165/800 = 0.206mm per SVG unit.

| SVG font-size | Print equivalent | Readable? |
|---------------|-----------------|-----------|
| 18 | ~10.4pt | YES |
| 17 | ~9.8pt | YES |
| 13 | ~7.5pt | BORDERLINE |
| 12 | ~6.9pt | BORDERLINE |
| 11 | ~6.4pt | MARGINAL |
| 10 | ~5.8pt | MARGINAL — minimum acceptable |
| 9 | ~5.2pt | FAIL — too small for comfortable reading |

**Files with font-size="9"**: `chapter02_fig1.svg` (line 115, "check" label)
**Files with font-size="10"**: Multiple files — used for arrow labels, timeline annotations

**Recommendation**:
- Increase `font-size="9"` to at least `11` in `chapter02_fig1.svg`
- Font-size 10 labels are marginal but acceptable if text is short (1-2 words)

### 3.3 Emoji Replacement Required [CRITICAL]

**File**: `figures/part2/chapter02_fig2.svg`

| Line | Emoji | Current | Replacement Text |
|------|-------|---------|-----------------|
| 12 | U+1F4E6 | `<text ...>📦</text>` | `[BOX]` or SVG rect icon |
| 23 | U+1F69A | `<text ...>🚚</text>` | `[TRUCK]` or SVG path icon |
| 34 | U+1F3ED | `<text ...>🏭</text>` | `[FACTORY]` or SVG rect icon |
| 45 | U+1F4F9 | `<text ...>📹</text>` | `[CAMERA]` or SVG path icon |
| 56 | U+1F50D | `<text ...>🔍</text>` | `[SEARCH]` or SVG circle+line icon |

**Why critical**: PDF renderers (wkhtmltopdf, Puppeteer, LibreOffice) handle emoji inconsistently. Common failures:
- Empty boxes (tofu) in PDF
- Wrong glyph from fallback font
- Misaligned positioning

**Recommendation**: Replace each emoji `<text>` with a simple SVG shape (rect, circle, path) that conveys the same meaning, plus a small text label.

### 3.4 SVG B&W Pattern Differentiation [IMPORTANT]

All 8 SVGs use color coding to distinguish components. In B&W print:

| Component | Fill Color | Stroke Color | B&W Appearance |
|-----------|-----------|-------------|----------------|
| Transaction | `#e8f4fd` / `#fff9e6` | `#3a86ff` / `#f9a825` | Light gray, indistinct |
| Driver | `#e9f7ef` / `#e8f5e9` | `#2ecc71` / `#43a047` | Light gray, indistinct |
| Monitor | `#fef9e7` / `#e3f2fd` | `#f39c12` / `#1976d2` | Light gray, indistinct |
| Scoreboard | `#fce4ec` / `#f3e5f5` | `#e74c3c` / `#8e24aa` | Light gray, indistinct |
| RAM DUT | `#ede7f6` | `#7b1fa2` | Light gray, indistinct |

**All fill colors convert to very similar light gray in B&W.**

**Recommendation for print CSS / SVG modification**:
- Add distinct border styles: solid (Transaction), dashed (Driver), dotted (Monitor), double (Scoreboard)
- Use different fill patterns or distinct gray levels
- Text labels already present — this is the primary differentiator in B&W (OK)

### 3.5 SVG Embedding Tag Inconsistency [MINOR]

| Chapter | Tag Used | Count |
|---------|----------|-------|
| Chapter 1 | `<img src="...svg"/>` | 2 figures |
| Chapter 2 | `<object data="...svg">` with `<img>` fallback | 3 figures |
| Chapter 3 | `<object data="...svg">` with `<img>` fallback | 3 figures |

**For print PDF**: `<img>` is more reliable. Recommend standardizing to `<img>` with explicit `width="100%"` for print.

---

## 4. Code Block Handling for A4

### 4.1 Line Length Analysis (All 14 Files)

| Category | Line Length | File Count | Line Count | Action |
|----------|-----------|------------|------------|--------|
| Fits at 9pt | <= 86 chars | All 14 | ~2,570 lines | No action |
| Needs 8.5pt or wrapping | 87-100 chars | 10 files | ~80 lines | Wrap or accept at 9pt overflow |
| Definitely needs wrapping | 101-126 chars | 5 files | ~27 lines | Must wrap |

**Worst offenders requiring manual line breaks**:

| File | Max Length | Cause |
|------|----------|-------|
| `chapter03_pattern_examples.sv` | 126 chars | Long `$display()` format strings |
| `chapter02_example3.sv` | 117 chars | Long `$display()` with variable interpolation |
| `chapter02_example1.sv` | 114 chars | Comment + code on same line |
| `chapter03_level2_frame.sv` | 110 chars | `$display()` strings |
| `chapter01_example3.sv` | 108 chars | `$display()` with alignment |

**Wrapping strategy for `$display()` calls**:
```systemverilog
// BEFORE (117 chars):
$display("[SCOREBOARD] Read  Verify: addr=0x%02h expected=0x%02h actual=0x%02h → %s", addr, expected, actual, (expected===actual)?"PASS":"FAIL");

// AFTER (wrapped, max 80 chars):
$display("[SCOREBOARD] Read Verify: "
         "addr=0x%02h exp=0x%02h act=0x%02h -> %s",
         addr, expected, actual,
         (expected===actual) ? "PASS" : "FAIL");
```

### 4.2 Line Number Column Width

- Code line numbers (if printed): up to 3 digits (max ~200 lines per example)
- At 9pt: 3 digits + separator = ~8mm
- **Fits within A4** with 157mm remaining for code text (still 82+ chars)

### 4.3 Code Block Page Break Control

**Current state**: No `page-break-inside: avoid` on `.code-block`

**Risk**: Long code blocks (50+ lines) may still need to break across pages. Recommendation:
- Short blocks (<30 lines): `page-break-inside: avoid;`
- Long blocks (30+ lines): Allow natural page breaks but ensure `orphans: 3; widows: 3;`

### 4.4 Print-Safe Code Styling

Required `@media print` rules for code:

```css
@media print {
  .code-block pre {
    background: #f5f5f5;
    color: #111;
    border: 1px solid #ccc;
    font-size: 9pt;
    line-height: 1.4;
  }
  .code-block .code-header {
    background: #eee;
    color: #333;
  }
  .sv-keyword  { color: #000; font-weight: bold; }
  .sv-comment  { color: #555; font-style: italic; }
  .sv-string   { color: #333; }
  .sv-type     { color: #000; text-decoration: underline; }
  .sv-number   { color: #333; }
  .sv-system   { color: #000; font-weight: bold; }
  .sv-todo     { color: #000; font-weight: bold; background: #eee; }
}
```

---

## 5. Page Numbering & Navigation

### 5.1 Recommended Footer Format

```
Chapter 1 — OOP 왜 필요한가?                                    Page 3 of 95
```

CSS implementation:
```css
@page {
  @bottom-center {
    content: "Page " counter(page) " of " counter(pages);
    font-size: 9pt;
    color: #666;
  }
}
```

Note: `counter(pages)` (total page count) requires a PDF post-processing step or specific renderer support. Alternatively use just `counter(page)`.

### 5.2 Chapter Opening Pages

Each chapter should start on a right-hand (recto) page for double-sided printing:

```css
@media print {
  .chapter-header {
    page-break-before: always;
  }
}
```

For the first chapter (or single-sided printing), use `page-break-before: auto`.

### 5.3 Table of Contents

**Current state**: `TABLE_OF_CONTENTS.md` exists as a Markdown file. For printed book:
- Generate a PDF TOC with page numbers (done by PDF renderer or manually)
- Verify section numbering matches:
  - Chapter 1: 1-1, 1-2, 1-3, 1-4 (verified consistent)
  - Chapter 2: 2-1, 2-2, 2-3 (verified consistent)
  - Chapter 3: 3-1, 3-2 (verified consistent)

### 5.4 Section Numbering Consistency

| Chapter | Sections in HTML | Status |
|---------|-----------------|--------|
| Chapter 1 | 1-1, 1-2, 1-3, 1-4 | OK |
| Chapter 2 | 2-1, 2-2, 2-3 | OK |
| Chapter 3 | 3-1 (Level 1/2/3), 3-2 | OK |

**Verdict**: PASS — all section numbers are consistent.

---

## 6. File Format Validation for A4 Print

### 6.1 Recommended PDF Generation Pipeline

| Tool | Pros | Cons | Recommendation |
|------|------|------|----------------|
| **Puppeteer (Chrome headless)** | Best CSS support, Korean font rendering | Requires Node.js | PRIMARY choice |
| wkhtmltopdf | Simple CLI, good CSS | Older WebKit, emoji issues | BACKUP |
| LibreOffice | Free, good Korean | Poor CSS grid/flex support | NOT recommended |
| Prince XML | Best print CSS, @page support | Commercial license | IDEAL if budget allows |

**Recommended command (Puppeteer)**:
```bash
node -e "
const puppeteer = require('puppeteer');
(async () => {
  const browser = await puppeteer.launch();
  const page = await browser.newPage();
  await page.goto('file:///path/to/chapter01.html', {waitUntil: 'networkidle0'});
  await page.pdf({
    path: 'chapter01.pdf',
    format: 'A4',
    margin: { top: '20mm', right: '20mm', bottom: '20mm', left: '25mm' },
    printBackground: true,
    displayHeaderFooter: true,
    footerTemplate: '<div style=\"font-size:9pt;width:100%;text-align:center;\"><span class=\"pageNumber\"></span> / <span class=\"totalPages\"></span></div>',
    headerTemplate: '<div></div>'
  });
  await browser.close();
})();
"
```

### 6.2 PDF Output Requirements

| Requirement | Target | Verification Method |
|-------------|--------|-------------------|
| Page size | A4 (210x297mm) | PDF metadata check |
| Font embedding | All fonts embedded | `pdffonts output.pdf` |
| File size | < 50MB | `ls -lh output.pdf` |
| Image resolution | 300 DPI equivalent | SVG = vector = infinite DPI (OK) |
| Color space | sRGB (color) or Grayscale (B&W) | PDF metadata |
| PDF version | 1.7 or later | PDF metadata |

### 6.3 Page Count Estimate

| Chapter | HTML Lines | Estimated A4 Pages | Breakdown |
|---------|-----------|-------------------|-----------|
| Chapter 1 | 1,048 | 28-32 pages | ~20 text + ~4 code + ~4 diagrams/asides |
| Chapter 2 | 1,393 | 38-42 pages | ~25 text + ~8 code + ~5 diagrams/asides |
| Chapter 3 | 724 | 20-24 pages | ~12 text + ~6 code + ~4 diagrams/asides |
| TOC + Front matter | — | 2-3 pages | — |
| **Total** | **3,165** | **88-101 pages** | Target: 85-100 pages |

**Verdict**: PASS — within target range.

---

## 7. Cross-Validation with Publisher Agent Report

### 7.1 Agreement Points

| Item | Publisher Finding | Print Specialist Validation |
|------|------------------|---------------------------|
| Print CSS missing | CRITICAL | CONFIRMED CRITICAL |
| Emoji in SVGs | CRITICAL | CONFIRMED CRITICAL (5 emojis in ch02_fig2) |
| Code line length | IMPORTANT (107 lines >80) | CONFIRMED — 27 lines >100 chars need wrapping |
| B&W color scheme | IMPORTANT | CONFIRMED — all syntax colors indistinguishable |
| Page break control | IMPORTANT | CONFIRMED — no page-break CSS exists |
| SVG font embedding | IMPORTANT | CONFIRMED — Korean fonts not embedded |
| SVG B&W | IMPORTANT | CONFIRMED — all fills collapse to similar gray |
| Font normalization | MINOR | CONFIRMED — need 11pt body, 9pt code for print |
| Gradients/shadows | MINOR | CONFIRMED — need solid colors for print |
| SVG tag standardization | MINOR | CONFIRMED — mixed img/object usage |
| Page count | 85-100 | CONFIRMED — estimated 88-101 |
| No external hyperlinks | OK | CONFIRMED |
| Figure numbering | OK | CONFIRMED consistent |
| File structure | OK | CONFIRMED clean |

### 7.2 Additional Findings (Not in Publisher Report)

| # | Finding | Severity | Details |
|---|---------|----------|---------|
| 1 | **No `@page` CSS rule** | CRITICAL | Required for A4 margins and page size in PDF |
| 2 | **Line height too generous** | IMPORTANT | 1.8 wastes ~20% vertical space; use 1.5 for print |
| 3 | **Binding margin not accounted** | IMPORTANT | Inner margin needs extra 5mm (25mm vs 20mm) |
| 4 | **SVG font-size="9" too small** | IMPORTANT | ch02_fig1.svg line 115 — prints at ~5.2pt |
| 5 | **`<p>` inconsistent with body** | MINOR | 15.5px vs 16px body — normalize for print |
| 6 | **Code orphan/widow control** | MINOR | Long code blocks need orphans:3/widows:3 |
| 7 | **Chapter opening page control** | MINOR | Each chapter should start on recto page (double-sided) |

---

## 8. Complete A4 Publication Checklist

### CRITICAL (Must Fix Before Print)

| # | Item | Status | Owner |
|---|------|--------|-------|
| C1 | Add `@media print` CSS to all 3 manuscripts | NOT DONE | Technical Author |
| C2 | Add `@page { size: A4; margin: ... }` rule | NOT DONE | Technical Author |
| C3 | Replace 5 emojis in `chapter02_fig2.svg` with SVG icons | NOT DONE | Technical Author |

### IMPORTANT (Should Fix)

| # | Item | Status | Owner |
|---|------|--------|-------|
| I1 | Code blocks: light background for print (`#f5f5f5`) | NOT DONE | Technical Author |
| I2 | Syntax highlight: bold/italic/underline for B&W | NOT DONE | Technical Author |
| I3 | Page break controls on code, aside, figure, table | NOT DONE | Technical Author |
| I4 | Font sizes: 11pt body, 9pt code, 10pt aside for print | NOT DONE | Technical Author |
| I5 | Line height: 1.5 for print (from 1.8) | NOT DONE | Technical Author |
| I6 | Layout width: `max-width: none` for print | NOT DONE | Technical Author |
| I7 | Binding margin: 25mm inner margin | NOT DONE | Technical Author |
| I8 | Wrap 27 code lines exceeding 100 chars | NOT DONE | Technical Author |
| I9 | Increase SVG `font-size="9"` to `11` in ch02_fig1 | NOT DONE | Technical Author |
| I10 | SVG B&W: add distinct borders/patterns | NOT DONE | Technical Author |
| I11 | SVG font embedding or text-to-path for Korean | NOT DONE | Technical Author |
| I12 | Standardize SVG embedding to `<img>` tags | NOT DONE | Technical Author |

### MINOR (Nice to Have)

| # | Item | Status | Owner |
|---|------|--------|-------|
| M1 | Remove gradients/shadows in print CSS | NOT DONE | Technical Author |
| M2 | Normalize `<p>` font size to match body | NOT DONE | Technical Author |
| M3 | Add orphans/widows control for code blocks | NOT DONE | Technical Author |
| M4 | Chapter starts on recto page (double-sided) | NOT DONE | Technical Author |

---

## 9. Printer Settings Recommendations

### For Office/Home Laser Printer (B&W)

```
Paper size:     A4
Orientation:    Portrait
Scaling:        100% (no scaling)
Margins:        As set in CSS @page (20mm/25mm)
Duplex:         Long-edge binding (if double-sided)
Quality:        600 DPI minimum, 1200 DPI preferred
Color mode:     Grayscale
Paper weight:   80-100 gsm (standard office paper)
```

### For Professional Print Shop (Color)

```
Paper size:     A4 (210 x 297mm)
Bleed:          0mm (no bleed — internal document)
Color profile:  sRGB -> CMYK conversion by shop
Binding:        Perfect binding (for 100 pages)
                or Saddle stitch (if under 60 pages)
Cover:          250gsm coated
Interior:       100gsm uncoated (easier on eyes for 4+ hours)
Finish:         Matte (reduces glare for extended reading)
```

### File Delivery Specifications

```
Format:         PDF/A-1b (for archival) or PDF 1.7
Resolution:     Vector (SVG-based, resolution-independent)
Color space:    sRGB embedded
Fonts:          All embedded (subset embedding OK)
Transparency:   Flattened
Trim marks:     Not required (no bleed)
File naming:    SystemVerilog_OOP_Textbook_A4_v1.0.pdf
```

---

## 10. Summary of Action Items by Priority

### Immediate (Before any PDF generation):
1. Add `@media print` + `@page` CSS to all 3 HTML files (C1, C2)
2. Replace emojis in `chapter02_fig2.svg` (C3)

### Before distribution:
3. Print-safe code styling — light bg, B&W syntax (I1, I2)
4. Page break controls (I3)
5. Font size normalization for print (I4, I5)
6. Layout width fix (I6, I7)
7. Wrap long code lines >100 chars (I8)

### Before professional printing:
8. SVG font embedding (I11)
9. SVG B&W patterns (I10)
10. SVG text size fix (I9)
11. Tag standardization (I12)

---

*Report generated: 2026-03-18*
*Cross-validated with: `review_logs/print_readiness_report.md`*
*Files analyzed: 3 HTML manuscripts (3,165 lines), 8 SVG diagrams (43KB total), 14 .sv code examples (2,677 lines)*
