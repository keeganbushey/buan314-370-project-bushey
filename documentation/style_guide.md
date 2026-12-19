# Figure style guide

Every figure in the project — LaTeX report, slides and HTML report — follows this guide so they look like one family. The guide describes the rules; the values themselves live in code, in one place:

| What | Where it is defined | Where it is exported |
|---|---|---|
| Category labels and their order | `scripts/style.R` (`cat_labels`, `cat_titles`) | `output/tables/category_colors.csv`, `docs/assets/palette.json` |
| One colour per category | `scripts/style.R` (`cat_colors`) | same, plus CSS variables in `docs/assets/palette.css` |
| Theme, caption, figure sizes | `scripts/style.R` (`theme_project`, `caption_text`, `save_fig`) | — |
| Colour check and swatch sheet | `scripts/08_style_sheet.R` | `output/tables/color_contrast_check.csv`, `output/figures/style_palette.png` |

R figure scripts start with `source("scripts/style.R")`. The HTML report reads `docs/assets/palette.css` (or `palette.json`) and never types a colour by hand. To change a colour or label, change `scripts/style.R` and rerun `scripts/00_run_all.R`; every figure and the web files follow.

## Categories coloured in figures (owner's labels, set 2026-12-17)

| Variable | Title in legends | Categories, in display order |
|---|---|---|
| HRETQLIQ | Has a retirement account | Yes, No |
| EDCL | Education | No high school diploma/GED; High school diploma or GED; Some college or associate degree; Bachelor's degree or higher |
| AGECL | Age group | Under 35; 35–44; 45–54; 55–64; 65–74; 75 and older |
| INCCAT | Income group by percentile | 0–20th; 20–40th; 40–60th; 60–80th; 80–90th; 90–100th |
| OCCAT1 | Work status | Works for someone else; Self-employed/partnership; Retired/disabled or not working and 65+; Other not working, mainly under 65 |
| HOUSECL | Homeownership | Owns, Does not own |
| DEGREE (derived, Figure 4 only: EDCL 4 vs 1–3) | Education | Bachelor's degree or higher (EDCL 4's purple, #54278F); No bachelor's degree (neutral grey #8C8C8C, because it combines three EDCL groups) |
| (Figure 2 measures, not a variable) | — | Share of all households (muted grey #6B6B6B); Share of all retirement dollars (single-series blue #0072B2) |

Numeric variables on the heat map (Figure 1) use plain-word names with units, set in `var_plain` in `scripts/style.R`; the codebook names are listed in its caption.

## Colour rules

- **Ordered groups** (age, income, education) use one hue that darkens as the group goes up: age = blues, income = oranges, education = purples. The order can be read from lightness alone.
- **Unordered groups and yes/no** use the Okabe-Ito palette, designed for colour-vision deficiency.
- **Same category, same colour** in every figure, static or interactive. A colour may be reused by a different variable (e.g. blue = "Yes" and = "Works for someone else"), so two such variables are never coloured in the same figure.
- **Continuous values** (e.g. correlations) use a diverging purple–white–orange scale centred on zero.
- **Check:** within each variable, every pair of colours must differ by at least 9 (CIE76 ΔE; about 2 is barely noticeable) under normal vision and simulated deuteranopia, protanopia and tritanopia. `08_style_sheet.R` stops if any pair fails. Closest pair at last run: 35–44 vs 45–54 under tritanopia, ΔE 9.1.

## Layout rules

- White background, light horizontal grid lines only; no grey panel, no 3-D, no decoration that carries no data.
- Title states the finding (a sentence), not the variable names. Axis titles are plain words with units.
- Categories appear in the display order above; codes stored as numbers (INCCAT) are drawn as ordered categories, never as a continuous scale.
- Caption: data source and the number of rows shown (`caption_text()`).
- PNG, 300 dpi. Report size 6.5 × 4.5 in; slide size 10 × 5.6 in; base text size 11 pt.
