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
