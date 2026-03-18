# Print Readiness Report

**Date**: 2026-03-18
**Reviewer**: Publisher / Print Editor Agent
**Scope**: Full textbook (3 chapters, 14 code examples, 8 SVG diagrams)

---

## Executive Summary

The textbook is **well-structured for web delivery** but requires **moderate modifications** for print readiness. The HTML manuscripts use screen-optimized CSS (dark code backgrounds, gradient effects, colored aside boxes) that need print-specific adaptations. Code examples have line-length issues, and SVG diagrams need font embedding and emoji replacement for reliable print output.

**Estimated page count**: 85-100 pages (A4, single column, 11pt body text)
- Chapter 1: ~28 pages (1,048 lines HTML)
- Chapter 2: ~40 pages (1,393 lines HTML, most content-heavy)
- Chapter 3: ~22 pages (724 lines HTML)

---

## 1. HTML Manuscripts Review

### 1.1 Print CSS Missing [CRITICAL]

**Issue**: No `@media print` stylesheet exists in any of the 3 manuscripts.

**Files affected**: All 3 manuscripts
- `manuscripts/part1/chapter01.html`
- `manuscripts/part2/chapter02.html`
- `manuscripts/part3/chapter03.html`

**Required additions**:
```css
@media print {
  body { background: white; font-size: 11pt; }
  .page-wrapper {
    max-width: none; padding: 0; box-shadow: none;
    margin: 0;
  }
  .section { page-break-before: auto; }
  .section:first-of-type { page-break-before: avoid; }
  .code-block { page-break-inside: avoid; }
  .figure { page-break-inside: avoid; }
  aside { page-break-inside: avoid; }
  table { page-break-inside: avoid; }
  .next-section-banner { page-break-before: always; }
  .chapter-header { page-break-after: avoid; }
}
```

### 1.2 Color Scheme for Print [IMPORTANT]

**Issue**: Extensive use of colors that may not reproduce well in B&W print.

| Element | Current Color | Print Issue |
|---------|--------------|-------------|
| Code background | `#282c34` (dark) | Heavy ink usage, poor contrast when photocopied |
| Code text | `#abb2bf` (light gray) | May be invisible in B&W |
| `.sv-keyword` | `#c678dd` (purple) | Indistinguishable from other highlights in B&W |
| `.sv-comment` | `#7f8c8d` (gray italic) | Very faint in print |
| `.sv-string` | `#98c379` (green) | Merges with `.sv-type` in B&W |
| `.bad` class | `#c0392b` (red) | Distinguishable in B&W as darker |
| `.good` class | `#27ae60` (green) | Similar grayscale to `.bad` |
| Table headers | `#3a86ff` (blue) | OK in color print, needs border in B&W |

**Recommendation**: Add print stylesheet that:
- Changes code blocks to light background (`#f5f5f5`) with dark text (`#333`)
- Uses **bold** for keywords, *italic* for comments, `underline` for strings
- Replaces `.bad`/`.good` colors with symbols or bold/normal distinction

### 1.3 Page Break Control [IMPORTANT]

**Issue**: No `page-break-*` CSS properties exist. This will cause:
- Code blocks split across pages
- Aside boxes split across pages
- Figures separated from their captions
- Tables split mid-row

**Files affected**: All 3 manuscripts (inline `<style>` blocks)

### 1.4 Font Size Consistency [MINOR]

Current font sizes (screen):
- Body: `16px`
- `p`: `15.5px`
- Code: `13.5px`
- Aside: `14.5px`
- Table: `14px`
- Figcaption: `13px`

**Recommendation for print**: Normalize to:
- Body: `11pt`
- Code: `9pt` (to accommodate 80-char lines)
- Aside/Table: `10pt`
- Figcaption: `9pt`

### 1.5 Layout Width [IMPORTANT]

**Issue**: `.page-wrapper` has `max-width: 900px` — appropriate for screen but needs to fill the print page width.

**Recommendation**: In `@media print`, set `max-width: none; width: 100%;`

### 1.6 Hyperlinks [OK]

No external hyperlinks found in any manuscript. No conversion to footnotes needed.

### 1.7 Gradient and Shadow Effects [MINOR]

**Issue**: CSS gradients and box-shadows won't render in all print scenarios.
- `.chapter-header`: `linear-gradient(135deg, #f0f4ff, #e8f4fd)`
- `.next-section-banner`: `linear-gradient(135deg, #667eea, #764ba2)`
- `.highlight`: `linear-gradient(120deg, #ffeaa7, #ffeaa7)`
- `.page-wrapper`: `box-shadow: 0 2px 16px rgba(0,0,0,0.08)`

**Recommendation**: Replace with solid background colors in print CSS.

---

## 2. Code Examples Review

### 2.1 Line Length [IMPORTANT]

**Recommended max for print**: 80 characters
**Total files with violations**: 14 out of 14 (all files)

| File | Max Line | Lines > 80 |
|------|----------|------------|
| `part1/chapter01_example1.sv` | 91 | 9 |
| `part1/chapter01_example2.sv` | 105 | 10 |
| `part1/chapter01_example2_scaffold.sv` | 96 | 3 |
| `part1/chapter01_example3.sv` | **108** | **31** |
| `part1/chapter01_example4.sv` | 105 | 2 |
| `part2/chapter02_example1.sv` | **114** | 3 |
| `part2/chapter02_example2.sv` | 86 | 1 |
| `part2/chapter02_example3.sv` | **117** | 10 |
| `part2/chapter02_example4.sv` | 100 | 9 |
| `part2/chapter02_example5_tb_top.sv` | 87 | 2 |
| `part3/chapter03_level1_frame.sv` | 89 | 7 |
| `part3/chapter03_level2_frame.sv` | 110 | 10 |
| `part3/chapter03_level3_coverage.sv` | 91 | 4 |
| `part3/chapter03_pattern_examples.sv` | **126** | 6 |

**Total lines over 80 chars**: 107 lines across all files

**Worst offenders** (requiring line wrapping or font reduction):
1. `chapter03_pattern_examples.sv`: 126 chars
2. `chapter02_example3.sv`: 117 chars
3. `chapter02_example1.sv`: 114 chars
4. `chapter03_level2_frame.sv`: 110 chars

**Recommendation**:
- Long `$display()` strings and comments are the primary cause
- Wrap long lines or use `9pt` monospace font to fit 95+ chars in A4 print column
- For lines > 100 chars, manual line breaks with `\` continuation are recommended

### 2.2 File Count Summary [OK]

- Part 1: 5 files (872 lines total)
- Part 2: 5 files (1,017 lines total)
- Part 3: 4 files (788 lines total)
- **Total**: 14 files, 2,677 lines

### 2.3 Indentation [OK]

All files use consistent 2-space or 4-space indentation. No tabs detected.

### 2.4 Syntax Highlighting for Print [IMPORTANT]

**Issue**: HTML manuscripts use CSS classes for syntax highlighting (`.sv-keyword`, `.sv-type`, etc.) which rely on color. In B&W print, all code will appear as uniform monochrome text.

**Recommendation**: Add print CSS that distinguishes:
- Keywords: **bold**
- Comments: *italic*
- Strings: normal weight (already distinguishable by quotes)

---

## 3. SVG Diagrams Review

### 3.1 File Inventory

| File | Dimensions | Size |
|------|-----------|------|
| `part1/chapter01_fig1.svg` | 800x560 | 7,635 B |
| `part1/chapter01_fig2.svg` | 800x400 | 6,984 B |
| `part2/chapter02_fig1.svg` | 800x520 | 9,386 B |
| `part2/chapter02_fig2.svg` | 800x440 | 6,381 B |
| `part2/chapter02_fig3.svg` | 800x380 | 4,136 B |
| `part3/chapter03_fig1.svg` | 800x260 | 2,253 B |
| `part3/chapter03_fig2.svg` | 800x320 | 3,424 B |
| `part3/chapter03_fig3.svg` | 800x300 | 2,978 B |

### 3.2 Emoji Characters in SVGs [CRITICAL]

**File**: `figures/part2/chapter02_fig2.svg` (line 12, 23, 34, 45, 56)

Contains 5 emoji characters that may not render in print:
- Line 12: `📦` (package)
- Line 23: `🚚` (truck)
- Line 34: `🏭` (factory)
- Line 45: `📹` (camera)
- Line 56: `🔍` (magnifier)

**Issue**: Emoji rendering depends on the OS and PDF renderer. Many print workflows (LaTeX, wkhtmltopdf, Chrome headless) may render emojis as empty boxes or missing glyphs.

**Recommendation**: Replace emojis with simple SVG icons or text labels.

### 3.3 Font Embedding [IMPORTANT]

**Issue**: All 8 SVGs reference `'Malgun Gothic', 'Apple SD Gothic Neo', sans-serif` but do not embed fonts. Korean text will render correctly only on systems with these fonts installed.

**Recommendation for print PDF generation**:
- Convert text to paths (`<text>` -> `<path>`) using Inkscape or a similar tool, OR
- Ensure the PDF generation pipeline has Korean fonts available
- Alternative: embed a web font via `<defs><style>@font-face{...}</style></defs>`

### 3.4 Text Readability at Print Size [MINOR]

Smallest text sizes in SVGs:
- `font-size="10"` — used in labels/annotations (all files)
- `font-size="9"` — used in `chapter02_fig1.svg` (line 115)
- `font-size="11"` — most common for body text

At A4 print size (SVG scaled to ~160mm width), `font-size="10"` in SVG ≈ 7pt in print. This is the **minimum acceptable** for print. Font sizes 9 and below may be hard to read.

**Recommendation**: Increase minimum SVG text to `font-size="11"` or larger.

### 3.5 B&W Compatibility [IMPORTANT]

**Issue**: All diagrams rely heavily on color to distinguish components:
- Blue = Base classes / Transaction
- Green = Driver
- Orange = Monitor
- Red = Scoreboard
- Purple = DUT

In B&W print, these will collapse to similar gray shades.

**Recommendation**: Add distinguishing patterns:
- Use different fill patterns (diagonal lines, dots, crosshatch)
- Add different border styles (solid, dashed, dotted, double)
- Ensure text labels are sufficient to identify components without color

### 3.6 Figure Numbering [OK]

Figures are consistently numbered:
- Chapter 1: Fig 1-1, Fig 1-2
- Chapter 2: Fig 2-1, Fig 2-2, Fig 2-3
- Chapter 3: Fig 3-1, Fig 3-2, Fig 3-3

All figure references in HTML match the SVG files.

### 3.7 SVG vs `<object>` vs `<img>` Tags [MINOR]

**Issue**: Mixed usage of `<img>` and `<object>` tags for SVG embedding.
- Chapter 1: uses `<img src="...svg"/>`
- Chapter 2-3: uses `<object data="...svg" type="image/svg+xml">` with `<img>` fallback

**Recommendation**: For print PDF generation, `<img>` is more reliable. Standardize to `<img>` with explicit `width` attributes.

---

## 4. Overall Assessment

### 4.1 Modification Priority

| Priority | Count | Category |
|----------|-------|----------|
| CRITICAL | 2 | Print CSS missing; Emoji in SVG |
| IMPORTANT | 6 | Color scheme B&W; Page breaks; Layout width; Code line length; SVG fonts; SVG B&W |
| MINOR | 4 | Font normalization; Gradients; SVG text size; SVG tag standardization |

### 4.2 Pre-Print Checklist

| # | Item | Status | Notes |
|---|------|--------|-------|
| 1 | `@media print` CSS in all manuscripts | NO | Must add |
| 2 | Page break controls | NO | Must add |
| 3 | B&W-safe code syntax highlighting | NO | Must add |
| 4 | B&W-safe diagram differentiation | NO | Must add |
| 5 | Code line length <= 80 chars | NO | 107 lines exceed |
| 6 | No emojis in print-rendered SVGs | NO | 5 emojis in fig2-2 |
| 7 | Korean font availability in print pipeline | DEPENDS | Must verify |
| 8 | Figure numbering consistent | YES | All OK |
| 9 | No broken internal references | YES | All OK |
| 10 | No external hyperlinks requiring footnotes | YES | None found |
| 11 | Aside boxes don't split across pages | NO | Needs CSS |
| 12 | Tables don't split across pages | NO | Needs CSS |
| 13 | Code blocks don't split across pages | NO | Needs CSS |
| 14 | Chapter headers on new pages | NO | Needs CSS |
| 15 | Consistent font sizing for print | NO | Needs normalization |

### 4.3 Estimated Effort

| Task | Estimated Time |
|------|---------------|
| Add `@media print` CSS to 3 manuscripts | 2-3 hours |
| Fix code line lengths (107 lines) | 2-3 hours |
| Replace emojis in SVG with icons | 0.5 hours |
| Add B&W patterns to 8 SVGs | 3-4 hours |
| SVG font embedding / text-to-path | 1-2 hours |
| Test print PDF generation | 1-2 hours |
| **Total** | **10-15 hours** |

---

## 5. Positive Findings

1. **Consistent HTML structure**: All 3 chapters follow the same template with identical CSS class naming
2. **No external dependencies**: No CDN links, external fonts, or JavaScript required
3. **Clean figure references**: All `<img>`/`<object>` `src`/`data` paths are correct relative paths
4. **Proper encoding**: All files are UTF-8 with proper Korean text rendering
5. **Logical file organization**: Clear `part1/part2/part3` directory structure
6. **Good content quality**: All review phases completed and approved per review logs
7. **SVG vector diagrams**: Resolution-independent, scale perfectly for any print DPI
8. **Reasonable file sizes**: Largest SVG is only 9.4KB; total codebase is compact

---

*Report generated: 2026-03-18*
*Files reviewed: 3 HTML manuscripts, 14 .sv code examples, 8 SVG diagrams*
