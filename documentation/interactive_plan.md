# Interactive plan for the HTML report

**Decision-maker.** A business development manager at a wealth management firm who decides which household segments to target for new clients.

**Rules for the page (from the course and the owner).**
- Every figure in the LaTeX report appears in the page, rebuilt in the page's own CSS and JavaScript (no pasted images). At least three are interactive, each for a stated reason; one explorer has at least two controls that change a chart and a summary number or table.
- Colours come from `docs/assets/palette.css` / `palette.json` (written by `scripts/08_style_sheet.R`), so each category has the same colour as in the static figures.
- Every number on the page comes from a data file written by an R script into `docs/data/`; nothing is typed by hand. That export script does not exist yet (see "Data files to be written").
- "Plan row" is the row of `documentation/eda_plan.md`. Static figures: `scripts/09_figures.R`; notes on each: `documentation/figure_notes.md`.
- Built 2026-12-20 (see "Status" at the end).

## Every report figure, plus the explorer

| Figure | Plan row it serves | In the page | What the reader can do | What changes on screen | Rows or summary tables of the processed data it needs |
|---|---|---|---|---|---|
| **1. Correlation heat map** (`fig01_correlation_heatmap`) | 14 | **Interactive** (hover) | Hover over any cell. | A tooltip shows both variables' plain labels, how any 0/1 variable is coded, the weighted r, the rows used (4,360) and, where it applies, which variable is built from which. | All 4,360 rows, 10 variables, weighted by WGT. Summary: `output/tables/correlation_matrix_unrounded.csv` (10 × 10), `output/tables/correlation_built_from.csv`, labels from `var_plain` in `scripts/style.R`, coding from `documentation/codebook.md`. |
| **2. Retirement dollars vs households, by income group** (`fig02_dollar_concentration_by_income`) | 9 | **Static** (drawn in the page's own code) | Read the six dot pairs. | Nothing. | All 4,360 rows; INCCAT, RETQLIQ, WGT. Summary: `output/tables/fig02_dollar_concentration_by_income_data.csv` (6 rows). |
| **3. Share with a retirement account by education** (`fig03_education_retirement_share`) | 5 | **Static** | Read the four bars. | Nothing. | All 4,360 rows; EDCL × HRETQLIQ. Summary: `output/tables/fig03_education_retirement_share_data.csv` (4 rows). |
| **4. Distribution of balances, bachelor's degree or higher vs not, log scale** (`fig04_balance_distribution_by_degree`) | 5 and 2 | **Interactive** (zoom) | Drag across a dollar range to zoom in; double-click to reset; hover over a bar. | The dollar axis narrows to the chosen range and the bars redraw at finer width inside it; the tooltip shows the bin's dollar range, the % of the group's holders in it and its rows. The two weighted medians stay marked. | The 2,624 rows with HRETQLIQ = 1: RETQLIQ, degree group (EDCL 4 vs 1–3), WGT, at row level (no identifiers), so zooming can refine the bins. Plus the two weighted medians. Static bins: `output/tables/fig04_balance_distribution_by_degree_data.csv`. |
| **5. Share with a retirement account by age group and homeownership** (`fig05_age_homeownership_retirement_share`) | 13 | **Interactive** (toggle) | Click "Owns" or "Does not own" in the legend to hide or show that group; hover over an age group. | The hidden group's bars and the gap labels disappear; the remaining bars stay on the same 0–100% scale; the tooltip shows both groups' share and rows. | All 4,360 rows; AGECL × HOUSECL × HRETQLIQ. Summary: `output/tables/fig05_age_homeownership_retirement_share_data.csv` (12 rows). |
| **6. Share without a balance by age group under 65 and work status** (`fig06_no_balance_age_by_work_status`) | 12 | **Static** | Read the dots. | Nothing. | The 3,080 rows with age under 65; AGECL × OCCAT1 × HRETQLIQ, WGT. Summary: `output/tables/fig06_no_balance_age_by_work_status_data.csv` (16 rows). |
| **Explorer: "Which segments hold retirement balances?"** | 3, 4, 5, 6, 8; the problem statement's "which groups already hold retirement balances the firm could manage and which groups have no retirement account yet" | **Interactive** (explorer) | **Control 1, "Group households by"** (dropdown): Age group, Income group by percentile, Education, Work status, Homeownership. **Starting value: Age group.** **Control 2, "Show"** (two buttons): "Share with a retirement balance" / "Median balance among those with one". **Starting value: Share with a retirement balance.** | **Chart:** one bar per category of the chosen grouping, in its display order and project colours, showing the chosen measure. **Summary table** (updates with both controls), one row per category: rows, % with a balance (weighted), median balance among holders (weighted, US dollars), estimated U.S. households (millions), estimated households without a balance (millions), flag under 30 rows. **Summary numbers above the chart:** the category with the highest value of the chosen measure, and the category with the most households without a balance (millions). | All 4,360 rows; HRETQLIQ, RETQLIQ, WGT by AGECL, INCCAT, EDCL, OCCAT1, HOUSECL. Summary tables `output/tables/q03_by_age.csv`, `q04_by_income.csv`, `q05_by_education.csv`, `q06_by_work_status.csv`, `q08_by_homeownership.csv`, plus two columns they lack (% with a balance; households without a balance), computed by the export script, not in the browser. |

## Size of each view, reason for each interaction, and whether it is needed

Limit: at most about 5,000 data points per view. The whole processed file has 4,360 rows, so no view exceeds the limit and **no view needs a sample**.

| View | Data points sent to the page | Summary or sample? What is lost | Reason for the interaction (one sentence) | Could a static figure show the same thing as well? |
|---|---|---|---|---|
| 1. Heat map | 100 cells, from 4,360 rows | Summary. Lost: the row-level scatter behind each r (the static figure does not show it either). | The tooltip carries what does not fit in 100 small cells (each variable's plain label, its 0/1 coding, and which variable is built from which), so the reader does not mistake a built-in correlation (r = 0.97) for a finding. | **Flag, conditional:** the static figure prints every r and marks built pairs with \*; the hover earns its place only if the tooltip carries the extra context above. |
| 2. Dollars vs households | 12 points | Summary; nothing lost. | (static) | — |
| 3. Education | 4 bars | Summary; nothing lost. | (static) | — |
| 4. Balances, zoom | 2,624 rows × 3 values | Row level, under the limit; nothing lost. | Zooming refines the bins inside the $10,000–$1,000,000 range where most holders sit, which the static log axis shows as about ten bars per group. | **Flag:** largely yes; a static second panel zoomed on that range, or the weighted percentiles in `q02`/`q05`, shows the same comparison. |
| 5. Age × homeownership | 12 bars | Summary; nothing lost. | Hiding one group lets the reader follow the other group's age pattern on its own. | **Flag:** yes; with two groups that never overlap, the static figure already shows both patterns and every gap. |
| 6. Age × work status | 16 dots | Summary; nothing lost. | (static) | — |
| Explorer | Up to 22 category rows × 7 columns | Summary. Lost: two groupings at once (e.g. age within income). | Two controls let the manager pick the segmentation and the measure that matter to a targeting decision and see the chart and the segment counts update together, instead of reading ten separate charts. | No: a static version would need ten charts and ten tables. |

**Count against the requirement.** Interactive views: Figures 1, 4 and 5 plus the explorer (four), each with a one-sentence reason. Of those, only the explorer clearly needs interaction; Figure 1 needs it only with the richer tooltip; Figures 4 and 5 are flagged as showable without it.

## Completeness check

**Confirmed: every report figure is in this plan.** The six figures written by `scripts/09_figures.R` (`fig01` to `fig06`) are the six rows above, each tied to a row of `eda_plan.md` (rows 14, 9, 5, 5 and 2, 13, 12). `output/figures/style_palette.png` is the style reference sheet, not a report figure, and is left out on purpose.

## Data files to be written (by a new R script, into `docs/data/`)

| File | Content | Source |
|---|---|---|
| `fig01_correlation.json` | 10 × 10 weighted r (unrounded), plain labels, 0/1 coding, built-from notes, n = 4,360 | `correlation_matrix_unrounded.csv`, `correlation_built_from.csv`, `style.R` |
| `fig02_dollars_income.json` | 6 rows | `fig02_..._data.csv` |
| `fig03_education.json` | 4 rows | `fig03_..._data.csv` |
| `fig04_balances_holders.json` | 2,624 rows: RETQLIQ, degree group, WGT (no YY1/Y1); two weighted medians | processed file |
| `fig05_age_home.json` | 12 rows | `fig05_..._data.csv` |
| `fig06_age_work.json` | 16 rows | `fig06_..._data.csv` |
| `explorer.json` | for each of the 5 groupings, one row per category with the summary-table columns above | `q03`–`q06`, `q08` plus the two added columns |

## Weighting (decided 2026-12-17)

Every figure and the explorer use weighted shares (WGT), so the page and the report show one number per group (e.g. bachelor's degree or higher: 75.2% in Figure 3 and in the explorer). Sample counts are shown as "n" beside each share.

## Status (2026-12-20): page written by hand; every figure and table drawn

- **Page:** `docs/index.html`, one file written by hand: HTML, CSS and JavaScript all in the file, nothing loaded from the web, no page generator or template. (An earlier version was assembled by a generator script from a template; at the owner's request both were retired on 2026-12-20 and kept only in `scratch/`, which Git ignores.)
- **Text:** the static report's own wording, section by section, unshortened (the owner marked nothing to shorten). Numbers in the text are empty slots (`data-n="Name"`, the same names as `report/static/numbers.tex`) filled from the data block, so none is typed in the page.
- **Figures and the explorer:** each has an empty, labelled placeholder in its place in the text (`<figure class="ph">`), with its caption, the PDF's figure number and a note of what it will be (static or interactive). Tables 1–4 have placeholders too. The placeholders show how many records of data the page holds for them.
- **Data block:** `scripts/17_page_data.R` writes, between the markers `BEGIN PAGE DATA` and `END PAGE DATA` in the page, the data for every view (also saved as `docs/data/page_data.json`), the report's numbers and the project colours (`docs/assets/palette.css`). It replaces only that block, so the page is rebuilt with the data on every run of `00_run_all.R`. It stops if the page asks for a number or colour that does not exist.
- **Figure numbers follow the PDF report**, not the file names above: report Figure 1 = `fig02`, 2 = `fig03`, 3 = `fig04`, 4 = `fig06`, 5 = `fig05`, 6 = `fig01`, 7–9 = `fig07`–`fig09`.
- **Drawn (2026-12-20):** Figure 2 (education, static), Figure 3 (balances by degree; interactive: drag to zoom, Reset or double-click to go back, hover or tap a bar) and Figure 5 (age and homeownership; interactive: show or hide owners and non-owners, hover or tap an age group). Each has a finding title whose numbers come from the data block, a legend, labelled axes with units, the prototype's note, and a source line with its row count. Compared side by side with the prototypes in `output/figures/` and checked against values computed directly from the processed data.
- **Explorer built (2026-12-20), redesigned at the owner's request:** two controls, an age group (six groups or All ages) and a range of income groups (From and To, bottom 20% to top 10%); a chart of the share with a retirement account in each income group of the chosen age group, with the chosen range in colour; and a table for the chosen segment (estimated US households and surveyed rows, share with a retirement account, median balance among households with one). Starts at All ages and all income groups. A 'From' above 'To' shows a message instead of the table and chart. Native dropdowns (touch opens the device's picker); Tab moves between them and the arrow keys, Home and End change the choice. Data: 147 segments (7 age choices x 21 income ranges) computed from the rows by `17_page_data.R`, because a median for combined income groups cannot be built from the single groups. This replaces the earlier plan of five groupings with a measure switch (rows 22, 36 and 54 above).
- **Drawn (2026-12-20, second batch):** Figure 1 (income: households vs dollars, static), Figure 4 (age and work status, static, open dots under 30 surveyed), Figure 6 (correlation matrix; interactive: hover or tap a cell, or tab to it and use the arrow keys; numbered axes with a key at phone width), Figures 7 and 8 (regression, one dot per household on the PDF's signed log scale, static) and Figure 9 (two panels of predicted probabilities, static). Their titles are the PDF figures' own titles (`output/tables/figure_titles.csv`, in the data block), because the owner had not chosen new ones for Figures 1, 4 and 6 (prompt log row 69). Tables 1–4 are read by `17_page_data.R` from `report/static/tables/*.tex` (written by `16_report_assets.R` from output/tables) and shown as HTML tables; at phone width Table 2 puts each characteristic on its own heading row. No placeholders remain.
