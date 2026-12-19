# Figure notes: the six report figures

All six figures are drawn by `scripts/09_figures.R` from `data/processed/scf2025_households.csv` with the shared style in `scripts/style.R`, saved as PNG (300 dpi) and PDF, 6.5 inches wide, in `output/figures/`. Each has its summary table in `output/tables/figNN_..._data.csv`.

**Weighting.** All six figures are weighted with WGT, so every share describes U.S. households, as `documentation/eda_plan.md` requires; "n" labels are the sample households behind each share. Figures 3 and 5 were switched from unweighted to weighted on 2026-12-17 at the owner's request, and their titles (the owner's sentences) now carry the weighted numbers; their tables still list the unweighted share of rows, not drawn.

## What each figure shows, and how it was checked against its table

| Fig. | File | Plan row | Chart form | Variables (3+ = three or more) | One sentence the reader should take from it | Checked against its table |
|---|---|---|---|---|---|---|
| 1 | fig01_correlation_heatmap | 14 | Heat map | 10 numeric variables | *Claude's draft:* Leaving out pairs that are built from each other, income group is the characteristic most closely related both to having a retirement balance (r = 0.54) and to its size (r = 0.42). | Script picks the strongest non-built correlate of each target from the unrounded matrix and stops unless it is INCCAT; every printed cell = `fig01_..._data.csv` (45 pairs). |
| 2 | fig02_dollar_concentration_by_income | 9 | Dumbbell (dot pair joined by a line) | INCCAT, RETQLIQ, share measure (3+) | *Claude's draft:* The top 10% of households by income hold 55.7% of all retirement dollars, while the bottom 40% hold 3.5%. | 0.9 + 2.6 = 3.5 and 55.7 match `fig02_..._data.csv`; group rows sum to 4,360. |
| 3 | fig03_education_retirement_share | 5 | Bar chart | EDCL, HRETQLIQ | *Owner's sentence (title), weighted numbers:* 75.2% of college-degree households have a retirement account (2,127 surveyed), compared with 15.3% of households with no diploma (390 surveyed), and the share rises at every level in between. | Script stops unless 390 / 15.3 and 2,127 / 75.2 match and every step rises; bar labels = `fig03_..._data.csv`. |
| 4 | fig04_balance_distribution_by_degree | 5 and 2 | Histogram, two stacked panels on one log-dollar axis | RETQLIQ, degree group (from EDCL) | *Claude's draft:* Among households with a balance, the median is $170,000 with a bachelor's degree or higher, 2.8 times the $60,000 of those without one. | Medians (1,716 and 908 rows) printed by the script; each panel's bars sum to 100%; bins in `fig04_..._data.csv`. |
| 5 | fig05_age_homeownership_retirement_share | 13 | Grouped bar chart | AGECL, HOUSECL, HRETQLIQ (3+) | *Owner's sentence (title), weighted numbers:* In every age group, owners are far more likely than non-owners to have a retirement account; at 55–64, 72.5% of owners (657 surveyed) vs 34.3% of non-owners (184 surveyed); the gap is 19–38 points. | Script stops unless 657 / 72.5, 184 / 34.3, every gap > 0, and the gap range rounds to 19 and 38; labels = `fig05_..._data.csv`. |
| 6 | fig06_no_balance_age_by_work_status | 12 | Dot plot | AGECL, OCCAT1, HRETQLIQ (3+) | *Claude's draft:* In every age group under 65, self-employed households are more often without a retirement balance than employees; at 55–64, 54.0% vs 27.6%. | Script tests "self-employed above employees in all four age groups" before choosing the title; values = `fig06_..._data.csv`. Two cells rest on fewer than 30 rows (open dots). |

Chart forms used: 6 different forms (heat map, dumbbell, bar, histogram, grouped bar, dot plot). Figures with three or more variables: 1, 2, 5, 6.

## The four mapping questions, per figure

| Fig. | 1. What is on each axis | 2. Colour, size, shape | 3. Panels or overlay | 4. Do mappings respect variable types? |
|---|---|---|---|---|
| 1 | Both axes: the 10 variables, targets first (categorical, same order on both). | Fill = r on a diverging purple–white–orange scale centred on 0 (continuous, −1 to +1); text colour only for contrast; no size/shape. | One panel. | Yes: r is continuous and signed, so a diverging scale centred at 0; the variable list is nominal and ordered by role. |
| 2 | x = income group (ordered); y = percent (continuous). | Colour = which share (households vs dollars), 2 colours; no size/shape. | Overlay: both dots on one axis, so the line between them is the comparison. | Yes: ordered groups left to right; both measures are percents on one shared 0–70% scale. |
| 3 | x = education (ordered); y = % with a balance (continuous, from 0). | Fill = education, Purples ramp light→dark in level order (repeats x, for the family look). | One panel. | Yes: bars start at 0 because length encodes a share. |
| 4 | x = balance on a log scale (continuous, positive); y = % of the group's holders (continuous). | Fill = degree group (2 colours); dashed line = median. | Two panels stacked on one shared x axis: overlaid histograms of two groups hide each other. | Yes: balances span $40 to about $190 million, so a log axis; $0 households cannot be drawn and are left out (stated in caption). |
| 5 | x = age group (ordered); y = % with a balance (continuous, from 0). | Fill = homeownership (2 colours); no size/shape. | Overlay (side-by-side bars): the comparison is within each age group. | Yes: ordered ages left to right; owner/non-owner is nominal → hue. |
| 6 | x = age group under 65 (ordered); y = % without a balance (continuous, 0–100). | Colour = work status (4 colours, nominal); shape = open dot if fewer than 30 rows. | Overlay (dots side by side within each age group). | Yes: nominal work status → hue; sample-size warning → shape, not colour, so it does not compete. |

## Think about it: the comparison the eye should make first, and whether it is the easiest

| Fig. | Comparison to make first | Easiest as drawn? |
|---|---|---|
| 1 | Down the first two columns: which characteristics are most closely related to the two targets. | **No.** The darkest cells are the diagonal (always 1.00) and the built-in pair 0.97\*, so the eye goes there first. Marking built pairs with \* and stating the answer in the title helps, but does not move the eye. |
| 2 | Within each income group, households' share against dollars' share. | **Yes.** The line length is the gap; the top group's long line stands out. |
| 3 | Lowest against highest education level. | **Yes.** Bars ordered by level; the bracket labels the 59.9-point gap. |
| 4 | Where the middle of the purple distribution sits against the grey. | **Mostly.** The panels share one x axis and the medians are marked, but the reader must look between panels rather than at one baseline. |
| 5 | Owners against non-owners within each age group. | **Yes, but** a dumbbell (two dots per age joined by a line) would make the gap a length rather than a label (see the earlier review). |
| 6 | Employees (blue) against the self-employed (orange) within each age group. | **Partly.** The two dots are neighbours, but the not-working groups sit highest and draw the eye first. |
