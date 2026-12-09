# Codebook

| Variable | Description | Type | Units / allowed values | Source variable (raw) | How derived | Missing (n) |
|---|---|---|---|---|---|---|
| | YY1 | Family ID, randomly assigned by the Federal Reserve | ID number | 4,360 distinct values | YY1 | Unchanged from raw | 0 |
| Y1 | Row ID: family ID × 10 + implicate number | ID number | 21,800 distinct values; unique per row | Y1 | Unchanged from raw | 0 |
| implicate | Which of the 5 imputed versions the row is | Whole number | 1, 2, 3, 4, 5 | Y1 | Last digit of Y1 (Y1 modulo 10). Computed in `02_check_unit.R` for the checks only; not saved to a data file. The processed file keeps version 1 only (`04_clean_data.R` step 1), so every Y1 there ends in 1. | 0 |
| MARRIED | Marital status of the reference person | 0/1 | 1 = married/living with partner, 0 = neither | MARRIED (raw 1/2) | `04_clean_data.R` step 4: raw 2 recoded to 0; 1 unchanged | 0 |
| HOUSECL | Homeownership | 0/1 | 1 = owns home (ranch/farm/mobile home/house/condo/coop etc.), 0 = otherwise | HOUSECL (raw 1/2) | `04_clean_data.R` step 4: raw 2 recoded to 0; 1 unchanged | 0 |
| AGECL | Age group of the reference person | Text ("code = label") | 1 = <35, 2 = 35-44, 3 = 45-54, 4 = 55-64, 5 = 65-74, 6 = >=75 | AGECL | `04_clean_data.R` step 5: code replaced by "code = label", wording from the dictionary | 0 |
| EDCL | Education of the reference person | Text ("code = label") | 1 = no high school diploma/GED, 2 = high school diploma or GED, 3 = some college or Assoc. degree, 4 = Bachelors degree or higher | EDCL | `04_clean_data.R` step 5 (as AGECL) | 0 |
| OCCAT1 | Work status of the reference person | Text ("code = label") | 1 = work for someone else, 2 = self-employed/partnership, 3 = retired/disabled + (student/homemaker/misc. not working and age 65 or older), 4 = other groups not working (mainly those under 65 and out of the labor force) | OCCAT1 | `04_clean_data.R` step 5 (as AGECL) | 0 |
| RETQLIQ_LOG1P | Retirement balance on a log scale | Number | ≥ 0 (0 for a $0 balance) | RETQLIQ | `04_clean_data.R` step 6: natural log of (1 + RETQLIQ) | 0 |
| WGT | Survey weight (unchanged) | Number | households represented | WGT | Unchanged. Note: WGT is the full weight divided by 5; with version 1 only, use it as is for percentages and medians, but multiply by 5 for totals | 0 |
