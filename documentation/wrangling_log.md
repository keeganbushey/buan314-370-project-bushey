# Wrangling Log

*Written automatically by `scripts/04_clean_data.R`; do not edit by hand. One row per step of the owner's approved cleaning plan, in order. The raw file in `data/raw/` is never changed.*

| Step | Script | What was done | Why | Rows before | Rows after | Variables affected |
|---|---|---|---|---|---|---|
| 1 | 04_clean_data.R | Kept only version 1 of each family (rows where Y1 ends in 1); removed versions 2-5. | Owner's statements are about households; one row per household. The report must note that this uses one of the five imputed versions. | 21,800 | 4,360 | all (rows) |
| 2 | 04_clean_data.R | Kept the 15 project columns (YY1, Y1, WGT, RETQLIQ, HRETQLIQ, AGE, AGECL, INCOME, INCCAT, EDCL, OCCAT1, MARRIED, KIDS, HOUSECL, NETWORTH); left out the other 347. | Smaller file, easier to check. NETWORTH kept for reference. | 4,360 | 4,360 | 347 columns left out |
| 3 | 04_clean_data.R | Confirmed WILSH is not in the file (already left out by step 2); no further change. | WILSH is the letter "B" in every row: the dictionary's missing code for 2025. | 4,360 | 4,360 | WILSH (already left out) |
| 4 | 04_clean_data.R | Recoded 2 to 0 in MARRIED (1,647 values) and HOUSECL (1,438 values); 1 unchanged. Now 1 = married/living with partner, 0 = neither; 1 = owns home, 0 = does not. | Yes/no as 1/0 is needed for the correlation matrix and the regressions. | 4,360 | 4,360 | MARRIED, HOUSECL |
| 5 | 04_clean_data.R | Replaced the codes in AGECL, EDCL and OCCAT1 with "code = label", using the dictionary's wording (e.g. "4 = Bachelors degree or higher"). | Readable categories; labels come from bulletin.macro.txt, not guessed (the script checks each label against the file). | 4,360 | 4,360 | AGECL, EDCL, OCCAT1 |
| 6 | 04_clean_data.R | Added RETQLIQ_LOG1P = natural log of (1 + RETQLIQ). | Balances are extremely lopsided: in this file (version 1, unweighted) median $21,000, mean $687,505. For charts and the regression. | 4,360 | 4,360 | RETQLIQ_LOG1P (new) |
| 7 | 04_clean_data.R | Not done: no extreme balances or incomes removed. | Rejected by the owner: they are real households, not errors; the survey intentionally samples wealthy families. Handled later with medians and log scales. | 4,360 | 4,360 | none |
| 8 | 04_clean_data.R | Not done: checked that the file has no missing values (0 found). | Not needed: the owner's decision, confirmed by this check. | 4,360 | 4,360 | none |

## Row accounting

```
Rows in the raw file: 21,800
  minus step 1: 17,440
  minus step 2: 0
  minus step 3: 0
  minus step 4: 0
  minus step 5: 0
  minus step 6: 0
  minus step 7: 0
  minus step 8: 0
= rows in the processed file: 4,360 (check: 21,800 - 17,440 = 4,360)
```

Output: `data/processed/scf2025_households.csv`, 4,360 rows × 16 columns.

**Weights note.** WGT is the full survey weight divided by 5 (so that the five versions together add up). With only version 1 kept, weighted percentages and medians are unaffected, but weighted *totals* (e.g. number of households) are one fifth of the true figure; multiply WGT by 5 for totals.

## Data for the interactive page

*Added by `scripts/17_page_data.R` on every run; `04_clean_data.R` writes the table above. These steps do not change the processed file: they build `docs/data/page_data.json`, the one data file the interactive page reads. One row per view.*

| View | Script | What was done | Why | Rows in | Records out | Rounding |
|---|---|---|---|---|---|---|
| fig01_correlation | 17_page_data.R | Summarised all rows into a 10 x 10 weighted correlation matrix (Pearson, weights WGT). | The heat map needs only the correlations, not the rows. | 4,360 | 100 | r rounded to 4 decimals (the page shows 2 in the cells and 3 in the tooltip); checked that rounding to 2 gives the same as the unrounded r. |
| fig02_dollars_by_income | 17_page_data.R | Summarised all rows by INCCAT: rows, weighted % of households, weighted % of all RETQLIQ dollars. | The chart draws one pair of dots per income group. | 4,360 | 6 | Percentages rounded to 1 decimal, as shown. |
| fig03_education | 17_page_data.R | Summarised all rows by EDCL: rows, rows with HRETQLIQ = 1, weighted % with HRETQLIQ = 1. | One bar per education group. | 4,360 | 4 | Percentages rounded to 1 decimal, as shown. |
| fig04_balances | 17_page_data.R | Kept the rows with HRETQLIQ = 1 and only three values each: RETQLIQ, degree group (EDCL 4 vs 1-3), WGT. Rows shuffled (seed 314); no YY1 or Y1. Added the two weighted medians. | Zooming redraws the bars inside any dollar range, so the page needs the balances themselves (2,624 rows, under the plan's 5,000 limit; no sample needed). | 4,360 | 2,624 | WGT rounded to 2 decimals; checked that the two medians are unchanged and that every bar of the static figure shows the same % to 2 decimals. |
| fig05_age_home | 17_page_data.R | Summarised all rows by AGECL x HOUSECL: rows, holders, weighted % with HRETQLIQ = 1; gap = owners minus non-owners (percentage points). | Two bars per age group; the gap is computed before rounding. | 4,360 | 12 | Percentages and gaps rounded to 1 decimal, as shown. |
| fig06_age_work | 17_page_data.R | Kept rows with AGE under 65; summarised by AGECL x OCCAT1: rows, weighted % with HRETQLIQ = 0, flag for fewer than 30 rows. | One dot per age group and work status. | 4,360 | 16 | Percentages rounded to 1 decimal, as shown. |
| fig07_08_regression | 17_page_data.R | One record per household: actual RETQLIQ and the regression's predicted RETQLIQ (from model_regression.rds). Rows shuffled (seed 314); no YY1, Y1 or predictors. | Both figures draw one dot per household (4,360, under the plan's 5,000 limit; no sample needed). The error is computed in the page as actual minus predicted. | 4,360 | 4,360 | Predicted balances rounded to whole dollars (actual balances are whole dollars already). |
| fig09_classification | 17_page_data.R | Summarised the predicted probabilities (from model_lpm.rds) into bars 0.05 wide, separately for HRETQLIQ = 1 and 0: weighted % of the panel's households and rows per bar. | The figure is a histogram per actual outcome; the page needs only the bars. | 4,360 | 87 | Bar edges rounded to 2 decimals (exact multiples of 0.05); % rounded to 2 decimals (bar heights only). |
| explorer | 17_page_data.R | Summarised the rows of every segment the explorer can show: each AGECL group and all ages combined (7), times each range of consecutive INCCAT groups from 'from' to 'to' (21). Per segment: rows, holders, estimated US households (sum of WGT x 5, millions), weighted % with HRETQLIQ = 1, weighted median RETQLIQ among holders, flags for fewer than 30 rows or holders. | The explorer's two controls choose one of these segments; its chart uses the single income groups of the chosen age and its table the chosen segment. A median over several income groups has to come from the rows, so each segment is computed directly. | 4,360 | 147 | % rounded to 1 decimal; medians to whole dollars; millions to 1 decimal, each computed before rounding. |
