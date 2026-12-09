# Data Audit

*Written automatically by `scripts/03_profile_data.R`; do not edit by hand. Report only: nothing was fixed, dropped or saved as a new data file.*

**File:** `data/raw/SCFP2025.csv`, 21,800 rows × 362 columns. Read with `readr`, looking at every row before choosing each column's type.

**Read this first.** All counts and statistics describe the rows of the file as they are: *unweighted*, and counting each family 5 times (once per implicate). They are not estimates for U.S. families. Weighted, implicate-aware figures come later in the analysis.

## Unit of observation

One row is one U.S. family (household) in one of the five imputed versions ("implicates") the Federal Reserve publishes: 4,360 families × 5 = 21,800 rows. `Y1` identifies each row; equivalently, `YY1` (family ID) together with the implicate number (the last digit of `Y1`). Checked by `scripts/02_check_unit.R` (results in `output/tables/unit_checks.csv`):

| check | expected | found | passed |
|---|---|---|---|
| Rows in the file (publisher: 21,800) | 21,800 | 21,800 | TRUE |
| Families, i.e. distinct YY1 (publisher: 4,360) | 4,360 | 4,360 | TRUE |
| Rows with a missing YY1 or Y1 | 0 | 0 | TRUE |
| Y1 values that appear more than once | 0 | 0 | TRUE |
| Families that do not have exactly 5 rows | 0 | 0 | TRUE |
| Rows whose last digit of Y1 is not 1 to 5 | 0 | 0 | TRUE |
| Rows where Y1 is not YY1 x 10 + last digit | 0 | 0 | TRUE |
| Families missing one of the implicates 1-5 | 0 | 0 | TRUE |

## Problems found

Summary (details and three example rows for each below). "Rows affected" counts rows of the file, so a family's problem is usually counted 5 times.

| # | Kind | Problem | Columns affected | Rows affected |
|---|---|---|---|---|
| 1 | Duplicated identifiers | Y1 (row ID) appears more than once | Y1 | 0 |
| 2 | Impossible values | Income amount of exactly -1.027027 | WAGEINC, BUSSEFARMINC, KGINC, SSRETINC, TRANSFOTHINC | 195 |
| 3 | Implausible values | Negative transfer and other income (TRANSFOTHINC) | TRANSFOTHINC, INCOME | 70 |
| 4 | Implausible values | Debt payments larger than income (PIRTOTAL > 1) | PIRTOTAL, TPAY, INCOME | 224 |
| 5 | Values changed by the dictionary | Income of exactly 0 | INCOME, WAGEINC, BUSSEFARMINC | 117 |
| 6 | Implausible values | Windfall shares spend + save + pay debt do not add to 100% | MPSPEND, MPSAVE, MPDEBT | 967 |
| 7 | Codes that look like numbers | Negative codes in categorical columns | EDUC, KNOWL, WHYNOCKG | 360 |
| 8 | Columns with no information | Columns with the same value in every row | BOTHER, IOTHER, WILSH, MORT3, PAYLC2, PAYLCO, PAYORE3, PAYPEN3, PAYPEN6, PLOAN8 | 21,800 |
| 9 | Wrong type | Text column | WILSH | 21,800 |
| 10 | Wrong type | Categories stored as numbers | 202 columns | 21,800 |
| 11 | Inconsistent spelling | Categories spelled more than one way | WILSH | 0 |
| 12 | Dates outside the stated period | Dates or years outside 2024-2025 | none | 0 |
| 13 | Not explained by the dictionary | Columns the data dictionary does not explain | none | 0 |

### 1. Duplicated identifiers: Y1 (row ID) appears more than once

**Rows affected: 0.** Y1 should be unique for every row. (YY1, the family ID, repeats 5 times by design: once per implicate. 02_check_unit.R confirmed every family has exactly 5 rows.)

*No rows have this problem, so there are no examples.*

### 2. Impossible values: Income amount of exactly -1.027027

**Rows affected: 195.** A wage or Social Security income of about -$1 is impossible. The value equals -1 times the dictionary's income inflation factor (CPILAG = 4750/4625 = 1.027027), so it looks like an answer code of -1 that was inflation-adjusted as if it were dollars. Columns and rows: WAGEINC 15, BUSSEFARMINC 125, KGINC 25, SSRETINC 5, TRANSFOTHINC 25.

Three example rows (the first three in the file):

| Y1 | YY1 | WAGEINC | BUSSEFARMINC | KGINC | SSRETINC | TRANSFOTHINC |
|---|---|---|---|---|---|---|
| 1,711 | 171 | 2,670.27 | 0 | 0 | 156,108.1 | -1.027027 |
| 1,712 | 171 | 2,670.27 | 0 | 0 | 156,108.1 | -1.027027 |
| 1,713 | 171 | 2,670.27 | 0 | 0 | 156,108.1 | -1.027027 |

### 3. Implausible values: Negative transfer and other income (TRANSFOTHINC)

**Rows affected: 70.** TRANSFOTHINC adds up welfare, unemployment, child-support and other income (dictionary: TRANSFOTHINC=X5716+X5718+X5720+X5724). Such payments cannot normally be negative. Smallest value: -1,027,027.

Three example rows (the first three in the file):

| Y1 | YY1 | TRANSFOTHINC | INCOME |
|---|---|---|---|
| 2,771 | 277 | -6,162.162 | 2,649,730 |
| 2,772 | 277 | -6,162.162 | 2,331,351 |
| 2,773 | 277 | -6,162.162 | 2,844,865 |

### 4. Implausible values: Debt payments larger than income (PIRTOTAL > 1)

**Rows affected: 224.** PIRTOTAL is monthly debt payments divided by monthly income (dictionary: PIRTOTAL=(TPAY/MAX((INCOME/12),...))). A value above 1 means payments exceed income, which is possible for a while (for example, living on savings) but implausible as a lasting situation. Largest value: 1,086.941.

Three example rows (the first three in the file):

| Y1 | YY1 | PIRTOTAL | TPAY | INCOME |
|---|---|---|---|---|
| 443 | 44 | 1.186415 | 2,538.5 | 25,675.68 |
| 445 | 44 | 1.518246 | 3,248.5 | 25,675.68 |
| 671 | 67 | 1.557895 | 2,400 | 18,486.49 |

### 5. Values changed by the dictionary: Income of exactly 0

**Rows affected: 117.** The dictionary sets INCOME=MAX(0,X5729), so a reported loss becomes 0. A zero here may be a real zero or a hidden loss; the file cannot tell them apart.

Three example rows (the first three in the file):

| Y1 | YY1 | INCOME | WAGEINC | BUSSEFARMINC |
|---|---|---|---|---|
| 1,421 | 142 | 0 | 0 | 0 |
| 1,422 | 142 | 0 | 0 | 0 |
| 1,423 | 142 | 0 | 0 | 0 |

### 6. Implausible values: Windfall shares spend + save + pay debt do not add to 100%

**Rows affected: 967.** MPSPEND, MPSAVE and MPDEBT are the percent of a windfall a family would spend, save, or use to pay debt; the question asks for shares that add to 100. Totals found: 99 (957 rows), 99.9 (5 rows), 99.99 (5 rows). All are just under 100, which suggests rounding (for example 33 + 33 + 33) rather than wrong answers.

Three example rows (the first three in the file):

| Y1 | YY1 | MPSPEND | MPSAVE | MPDEBT |
|---|---|---|---|---|
| 151 | 15 | 33 | 33 | 33 |
| 152 | 15 | 33 | 33 | 33 |
| 153 | 15 | 33 | 33 | 33 |

### 7. Codes that look like numbers: Negative codes in categorical columns

**Rows affected: 360.** These columns use -1 as a code, not an amount (e.g. the dictionary sets EDUC=-1 when X5901=-1). Averaging them as numbers would be wrong. Rows per column: EDUC 45, KNOWL 295, WHYNOCKG 30.

Three example rows (the first three in the file):

| Y1 | YY1 | EDUC | KNOWL | WHYNOCKG |
|---|---|---|---|---|
| 1,071 | 107 | 6 | -1 | 0 |
| 1,072 | 107 | 6 | -1 | 0 |
| 1,073 | 107 | 6 | -1 | 0 |

### 8. Columns with no information: Columns with the same value in every row

**Rows affected: 21,800.** 10 columns hold a single value in all 21,800 rows: BOTHER = 0, IOTHER = 0, WILSH = B, MORT3 = 0, PAYLC2 = 0, PAYLCO = 0, PAYORE3 = 0, PAYPEN3 = 0, PAYPEN6 = 0, PLOAN8 = 0. They carry no information for analysis. (In every row, so all three examples look alike.)

Three example rows (the first three in the file):

| Y1 | YY1 | BOTHER | IOTHER | WILSH | MORT3 | PAYLC2 | PAYLCO | PAYORE3 | PAYPEN3 | PAYPEN6 | PLOAN8 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 11 | 1 | 0 | 0 | B | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 12 | 1 | 0 | 0 | B | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 13 | 1 | 0 | 0 | B | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

### 9. Wrong type: Text column

**Rows affected: 21,800.** Stored as text: WILSH. The dictionary describes WILSH as the "Wilshire index of stock prices" and, for 2025 only, sets it to .B, a SAS special missing value (WILSH=.B;). The CSV shows this as the letter "B" in every row. So the column is entirely missing, yet the profile reports 0% missing because no cell is blank.

Three example rows (the first three in the file):

| Y1 | YY1 | WILSH |
|---|---|---|
| 11 | 1 | B |
| 12 | 1 | B |
| 13 | 1 | B |

### 10. Wrong type: Categories stored as numbers

**Rows affected: 21,800.** 202 columns hold category codes (whole numbers, at most 15 distinct values) but are stored as numbers, e.g. HHSEX (1, 2), RACECL4, EDCL, and every yes/no (0/1) flag. A mean or a regression slope on these would be meaningless unless they are treated as categories. Full list in the profile below ("Treated as: categorical"). Examples show three of them.

Three example rows (the first three in the file):

| Y1 | YY1 | HHSEX | RACECL4 | EDCL |
|---|---|---|---|---|
| 11 | 1 | 1 | 1 | 4 |
| 12 | 1 | 1 | 1 | 4 |
| 13 | 1 | 1 | 1 | 4 |

### 11. Inconsistent spelling: Categories spelled more than one way

**Rows affected: 0.** Only text columns can have this. Text columns checked: WILSH. Values that differ only in capital letters or spaces: 0.

*No rows have this problem, so there are no examples.*

### 12. Dates outside the stated period: Dates or years outside 2024-2025

**Rows affected: 0.** Columns that could hold a date or year: none. With no date column, nothing can fall outside the period. (Income refers to 2024 and the survey to 2025; see data_provenance.md.)

*No rows have this problem, so there are no examples.*

### 13. Not explained by the dictionary: Columns the data dictionary does not explain

**Rows affected: 0.** Every column was looked up in data/raw/bulletin.macro.txt. Result: created by the percentile step (%PCTL): 10; defined as part of a numbered group (ARRAY): 9; defined directly: 341; named as the row / family ID: 2. Not explained: none. Note: the dictionary is SAS code, so "explained" means the code shows how the column is computed; most columns have no plain-language label, and many are built from survey questions (X numbers) that are described only in the codebook.

*No rows have this problem, so there are no examples.*

### Consistency checks that found no problem

| Check | Rows that fail |
|---|---|
| NETWORTH = ASSET - DEBT (within $1) | 0 |
| AGECL matches AGE (dictionary: AGECL=1+(AGE GE 35)+(AGE GE 45)+...) | 0 |
| 34 "has" flags agree with their amounts (e.g. HSTOCKS=(STOCKS>0)) | 0 |

## Column profile

One row per column (362). The ID columns Y1 and YY1 are **identifiers** (no statistics). Otherwise a column is **treated as categorical** if the column is text, or holds only whole numbers with at most 15 distinct values; otherwise **numeric**. Numeric columns show minimum, median, mean and maximum; categorical columns show their five most common values with counts. **Dictionary** says how `bulletin.macro.txt` explains the column.

| Column | Type as read | Treated as | Missing (%) | Distinct | Min | Median | Mean | Max | Most common values (count) | Dictionary |
|---|---|---|---|---|---|---|---|---|---|---|
| YY1 | number (whole) | identifier | 0 | 4,360 |  |  |  |  |  | named as the row / family ID |
| Y1 | number (whole) | identifier | 0 | 21,800 |  |  |  |  |  | named as the row / family ID |
| WGT | number (decimal) | numeric | 0 | 20,109 | 3.371323 | 4,067.133 | 6,190.995 | 32,542.97 |  | defined directly |
| HHSEX | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (16,500); 2 (5,300) | defined directly |
| AGE | number (whole) | numeric | 0 | 78 | 18 | 54 | 53.84495 | 95 |  | defined directly |
| AGECL | number (whole) | categorical | 0 | 6 |  |  |  |  | 4 (4,205); 3 (4,160); 2 (3,895); 5 (3,880); 1 (3,140); … | defined directly |
| EDUC | number (whole) | categorical | 0 | 15 |  |  |  |  | 12 (5,468); 8 (4,409); 13 (3,474); 9 (2,535); 14 (1,694); … | defined directly |
| EDCL | number (whole) | categorical | 0 | 4 |  |  |  |  | 4 (10,636); 3 (4,799); 2 (4,409); 1 (1,956) | defined directly |
| MARRIED | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (13,565); 2 (8,235) | defined directly |
| KIDS | number (whole) | categorical | 0 | 10 |  |  |  |  | 0 (12,595); 1 (3,820); 2 (3,280); 3 (1,450); 4 (470); … | defined directly |
| LF | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (16,220); 0 (5,580) | defined directly |
| LIFECL | number (whole) | categorical | 0 | 6 |  |  |  |  | 5 (5,745); 3 (4,950); 6 (4,860); 1 (2,645); 2 (1,800); … | defined directly |
| FAMSTRUCT | number (whole) | categorical | 0 | 5 |  |  |  |  | 5 (6,880); 4 (6,685); 3 (3,070); 2 (2,645); 1 (2,520) | defined directly |
| RACECL | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (11,725); 2 (10,075) | defined directly |
| RACECL4 | number (whole) | categorical | 0 | 4 |  |  |  |  | 1 (11,725); 2 (3,493); 4 (3,440); 3 (3,142) | defined directly |
| RACECL5 | number (whole) | categorical | 0 | 5 |  |  |  |  | 1 (11,725); 2 (3,493); 3 (3,142); 5 (1,865); 4 (1,575) | defined directly |
| RACECL_EX | number (whole) | categorical | 0 | 3 |  |  |  |  | 99 (18,360); 2 (1,865); 1 (1,575) | defined directly |
| RACE | number (whole) | categorical | 0 | 5 |  |  |  |  | 1 (12,501); 2 (3,812); 3 (3,625); 4 (1,696); 5 (166) | defined directly |
| OCCAT1 | number (whole) | categorical | 0 | 4 |  |  |  |  | 1 (10,800); 3 (5,350); 2 (4,660); 4 (990) | defined directly |
| OCCAT2 | number (whole) | categorical | 0 | 4 |  |  |  |  | 1 (8,668); 4 (6,340); 2 (3,500); 3 (3,292) | defined directly |
| INDCAT | number (whole) | categorical | 0 | 3 |  |  |  |  | 2 (12,513); 4 (6,340); 1 (2,947) | defined directly |
| FOODHOME | number (whole) | numeric | 0 | 313 | 0 | 7,200 | 9,535.691 | 109,200 |  | defined directly |
| FOODAWAY | number (whole) | numeric | 0 | 343 | 0 | 2,400 | 5,126.59 | 780,000 |  | defined directly |
| FOODDELV | number (whole) | numeric | 0 | 179 | 0 | 0 | 659.4339 | 60,000 |  | defined directly |
| VACATION | number (whole) | numeric | 0 | 499 | 0 | 2,000 | 14,697.56 | 4,400,000 |  | defined directly |
| TOTSPENDNH | number (whole) | numeric | 0 | 1,052 | 1,800 | 42,000 | 122,576.3 | 8,830,000 |  | defined directly |
| MPSPEND | number (decimal) | numeric | 0 | 46 | 0 | 10 | 22.15469 | 100 |  | defined directly |
| MPSAVE | number (decimal) | numeric | 0 | 45 | 0 | 50 | 50.74847 | 100 |  | defined directly |
| MPDEBT | number (decimal) | numeric | 0 | 49 | 0 | 10 | 27.05292 | 100 |  | defined directly |
| RENT | number (decimal) | numeric | 0 | 162 | 0 | 0 | 516.2751 | 33,000 |  | defined directly |
| INCOME | number (decimal) | numeric | 0 | 2,487 | 0 | 106,810.8 | 1,133,106 | 244,483,800 |  | defined directly |
| WAGEINC | number (decimal) | numeric | 0 | 601 | -1.027027 | 51,351.35 | 208,583.4 | 200,270,300 |  | defined directly |
| BUSSEFARMINC | number (decimal) | numeric | 0 | 1,209 | -1,197,514 | 0 | 432,994.1 | 176,626,100 |  | defined directly |
| INTDIVINC | number (decimal) | numeric | 0 | 2,131 | 0 | 0 | 205,267.5 | 58,365,950 |  | defined directly |
| KGINC | number (decimal) | numeric | 0 | 393 | -1,027,027 | 0 | 300,102.4 | 143,783,800 |  | defined directly |
| SSRETINC | number (decimal) | numeric | 0 | 818 | -1.027027 | 0 | 28,328.36 | 2,186,541 |  | defined directly |
| TRANSFOTHINC | number (decimal) | numeric | 0 | 473 | -1,027,027 | 0 | 6,776.599 | 4,097,838 |  | defined directly |
| PENACCTWD | number (decimal) | numeric | 0 | 484 | 0 | 0 | 10,653.12 | 2,136,216 |  | defined directly |
| NORMINC | number (decimal) | numeric | 0 | 2,422 | 0 | 108,864.9 | 1,094,177 | 244,483,800 |  | defined directly |
| WSAVED | number (whole) | categorical | 0 | 3 |  |  |  |  | 3 (12,811); 2 (5,268); 1 (3,721) | defined directly |
| SAVED | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (12,811); 0 (8,989) | defined directly |
| SAVRES1 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,270); 1 (530) | defined as part of a numbered group (ARRAY) |
| SAVRES2 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,069); 1 (731) | defined as part of a numbered group (ARRAY) |
| SAVRES3 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,197); 1 (1,603) | defined as part of a numbered group (ARRAY) |
| SAVRES4 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,884); 1 (916) | defined as part of a numbered group (ARRAY) |
| SAVRES5 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,727); 1 (2,073) | defined as part of a numbered group (ARRAY) |
| SAVRES6 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (16,195); 1 (5,605) | defined as part of a numbered group (ARRAY) |
| SAVRES7 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (12,323); 1 (9,477) | defined as part of a numbered group (ARRAY) |
| SAVRES8 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,260); 1 (540) | defined as part of a numbered group (ARRAY) |
| SAVRES9 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,475); 1 (325) | defined as part of a numbered group (ARRAY) |
| SPENDMOR | number (whole) | categorical | 0 | 5 |  |  |  |  | 4 (6,065); 5 (5,939); 2 (4,540); 3 (3,010); 1 (2,246) | defined directly |
| SPENDLESS | number (whole) | categorical | 0 | 5 |  |  |  |  | 2 (6,925); 1 (6,132); 4 (3,360); 3 (2,870); 5 (2,513) | defined directly |
| EXPENSHILO | number (whole) | categorical | 0 | 3 |  |  |  |  | 3 (11,884); 1 (9,096); 2 (820) | defined directly |
| LATE | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,900); 1 (3,900) | defined directly |
| LATE60 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,159); 1 (1,641) | defined directly |
| HPAYDAY | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,264); 1 (536) | defined directly |
| BNKRUPLAST5 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,515); 1 (285) | defined directly |
| KNOWL | number (whole) | categorical | 0 | 11 |  |  |  |  | 10 (5,010); 8 (4,483); 7 (3,453); 9 (2,889); 5 (2,101); … | defined directly |
| YESFINRISK | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,753); 1 (1,047) | defined directly |
| NOFINRISK | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (14,823); 1 (6,977) | defined directly |
| CRDAPP | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (11,414); 0 (10,386) | defined directly |
| TURNDOWN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,751); 1 (2,049) | defined directly |
| FEARDENIAL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (18,898); 1 (2,902) | defined directly |
| TURNFEAR | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,904); 1 (3,896) | defined directly |
| FORECLLAST5 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,707); 1 (93) | defined directly |
| EMERGBORR | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,849); 1 (1,951) | defined directly |
| EMERGSAV | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (11,272); 1 (10,528) | defined directly |
| EMERGPSTP | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,045); 1 (755) | defined directly |
| EMERGCUT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,240); 1 (560) | defined directly |
| EMERGWORK | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,515); 1 (4,285) | defined directly |
| HBORRFF | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,473); 1 (1,327) | defined directly |
| HBORRCC | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,381); 1 (419) | defined directly |
| HBORRALT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,608); 1 (192) | defined directly |
| HBORRFIN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,416); 1 (384) | defined directly |
| HSAVFIN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (11,827); 1 (9,973) | defined directly |
| HSAVNFIN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,221); 1 (1,579) | defined directly |
| HPSTPPAY | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,394); 1 (406) | defined directly |
| HPSTPLN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,612); 1 (188) | defined directly |
| HPSTPOTH | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,429); 1 (371) | defined directly |
| HCUTFOOD | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,448); 1 (352) | defined directly |
| HCUTENT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,473); 1 (327) | defined directly |
| HCUTOTH | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,660); 1 (140) | defined directly |
| FINLIT | number (whole) | categorical | 0 | 4 |  |  |  |  | 3 (10,600); 2 (6,820); 1 (3,490); 0 (890) | defined directly |
| BSHOPNONE | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,512); 1 (4,288) | defined directly |
| BSHOPGRDL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (14,453); 1 (7,347) | defined directly |
| BSHOPMODR | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (11,635); 1 (10,165) | defined directly |
| ISHOPNONE | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,386); 1 (4,414) | defined directly |
| ISHOPGRDL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (15,723); 1 (6,077) | defined directly |
| ISHOPMODR | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (11,309); 0 (10,491) | defined directly |
| BCALL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,436); 1 (4,364) | defined directly |
| BMAGZNEWS | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,985); 1 (1,815) | defined directly |
| BMAILADTV | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,604); 1 (4,196) | defined directly |
| BINTERNET | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (12,442); 0 (9,358) | defined directly |
| BFRIENDWORK | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (11,880); 1 (9,920) | defined directly |
| BFINPRO | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (14,627); 1 (7,173) | defined directly |
| BSELF | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,523); 1 (1,277) | defined directly |
| BDONT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,372); 1 (2,428) | defined directly |
| BOTHER | number (whole) | categorical | 0 | 1 |  |  |  |  | 0 (21,800) | defined directly |
| ICALL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,261); 1 (2,539) | defined directly |
| IMAGZNEWS | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,588); 1 (2,212) | defined directly |
| IMAILADTV | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (18,547); 1 (3,253) | defined directly |
| IINTERNET | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (11,391); 0 (10,409) | defined directly |
| IFRIENDWORK | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (12,327); 1 (9,473) | defined directly |
| IFINPRO | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (14,929); 1 (6,871) | defined directly |
| ISELF | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,826); 1 (1,974) | defined directly |
| IDONT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,254); 1 (1,546) | defined directly |
| IOTHER | number (whole) | categorical | 0 | 1 |  |  |  |  | 0 (21,800) | defined directly |
| BFINPLAN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (14,164); 1 (7,636) | defined directly |
| IFINPLAN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (12,865); 1 (8,935) | defined directly |
| INTERNET | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (20,181); 0 (1,619) | defined directly |
| CHECKING | number (whole) | numeric | 0 | 1,862 | 0 | 4,300 | 49,704.16 | 11,114,000 |  | defined directly |
| HCHECK | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (19,611); 0 (2,189) | defined directly |
| NOCHK | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,705); 1 (1,095) | defined directly |
| EHCHKG | number (whole) | categorical | 0 | 3 |  |  |  |  | 0 (20,705); 5 (588); 1 (507) | defined directly |
| WHYNOCKG | number (whole) | categorical | 0 | 15 |  |  |  |  | 0 (20,705); 3 (317); 1 (278); 95 (116); 4 (92); … | defined directly |
| DONTWRIT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,522); 1 (278) | defined directly |
| MINBAL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,748); 1 (52) | defined directly |
| DONTLIKE | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,483); 1 (317) | defined directly |
| SVCCHG | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,708); 1 (92) | defined directly |
| CANTMANG | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,770); 1 (30) | defined directly |
| NOMONEY | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,684); 1 (116) | defined directly |
| CREDIT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,769); 1 (31) | defined directly |
| DONTWANT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,715); 1 (85) | defined directly |
| OTHER | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,706); 1 (94) | defined directly |
| CKLOCATION | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (13,635); 1 (8,165) | defined directly |
| CKLOWFEEBAL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,498); 1 (2,302) | defined directly |
| CKMANYSVCS | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (18,274); 1 (3,526) | defined directly |
| CKRECOMFRND | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,915); 1 (885) | defined directly |
| CKPERSONAL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,047); 1 (753) | defined directly |
| CKCONNECTN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,486); 1 (314) | defined directly |
| CKLONGTIME | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,948); 1 (852) | defined directly |
| CKSAFETY | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,299); 1 (1,501) | defined directly |
| CKCONVPAYRL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,400); 1 (400) | defined directly |
| CKOTHCHOOSE | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,793); 1 (2,007) | defined directly |
| PREPAID | number (whole) | numeric | 0 | 185 | 0 | 0 | 1,404.823 | 3,000,000 |  | defined directly |
| SAVING | number (whole) | numeric | 0 | 1,323 | 0 | 0 | 64,017.21 | 30,380,000 |  | defined directly |
| HSAVING | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (12,160); 1 (9,640) | defined directly |
| MMDA | number (whole) | numeric | 0 | 984 | 0 | 0 | 246,776.8 | 207,241,000 |  | defined directly |
| MMMF | number (whole) | numeric | 0 | 377 | 0 | 0 | 70,996.73 | 58,572,000 |  | defined directly |
| MMA | number (whole) | numeric | 0 | 1,139 | 0 | 0 | 317,773.5 | 207,241,000 |  | defined directly |
| HMMA | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (16,543); 1 (5,257) | defined directly |
| CALL | number (whole) | numeric | 0 | 95 | 0 | 0 | 52,855.29 | 59,000,000 |  | defined directly |
| HCALL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,745); 1 (1,055) | defined directly |
| LIQ | number (whole) | numeric | 0 | 4,836 | 0 | 12,980 | 485,755 | 207,656,000 |  | defined directly |
| HLIQ | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (21,486); 0 (314) | defined directly |
| CDS | number (whole) | numeric | 0 | 166 | 0 | 0 | 102,906.1 | 218,120,000 |  | defined directly |
| HCDS | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,231); 1 (2,569) | defined directly |
| STMUTF | number (whole) | numeric | 0 | 1,130 | 0 | 0 | 1,711,377 | 478,500,000 |  | defined directly |
| TFBMUTF | number (whole) | numeric | 0 | 638 | 0 | 0 | 292,870.6 | 250,000,000 |  | defined directly |
| GBMUTF | number (whole) | numeric | 0 | 518 | 0 | 0 | 245,899.9 | 248,860,000 |  | defined directly |
| OBMUTF | number (whole) | numeric | 0 | 434 | 0 | 0 | 119,584.4 | 209,450,000 |  | defined directly |
| COMUTF | number (whole) | numeric | 0 | 266 | 0 | 0 | 67,703.37 | 95,000,000 |  | defined directly |
| OMUTF | number (whole) | numeric | 0 | 433 | 0 | 0 | 299,128.2 | 213,390,000 |  | defined directly |
| NMMF | number (whole) | numeric | 0 | 1,041 | 0 | 0 | 2,736,563 | 487,510,000 |  | defined directly |
| HNMMF | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,402); 1 (4,398) | defined directly |
| STOCKS | number (whole) | numeric | 0 | 1,470 | 0 | 0 | 1,915,732 | 705,230,000 |  | defined directly |
| HSTOCKS | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (15,990); 1 (5,810) | defined directly |
| NSTOCKS | number (whole) | numeric | 0 | 58 | 0 | 0 | 5.039725 | 150 |  | defined directly |
| WILSH | text | categorical | 0 | 1 |  |  |  |  | B (21,800) | defined directly |
| NOTXBND | number (whole) | numeric | 0 | 403 | 0 | 0 | 170,423.8 | 130,400,000 |  | defined directly |
| MORTBND | number (whole) | numeric | 0 | 68 | 0 | 0 | 3,018.561 | 36,770,000 |  | defined directly |
| GOVTBND | number (whole) | numeric | 0 | 265 | 0 | 0 | 214,935.9 | 333,110,000 |  | defined directly |
| OBND | number (whole) | numeric | 0 | 230 | 0 | 0 | 57,559.99 | 51,110,000 |  | defined directly |
| BOND | number (whole) | numeric | 0 | 577 | 0 | 0 | 445,938.3 | 423,440,000 |  | defined directly |
| HBOND | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,906); 1 (894) | defined directly |
| IRAKH | number (whole) | numeric | 0 | 1,599 | 0 | 0 | 415,813.7 | 190,976,000 |  | defined directly |
| THRIFT | number (whole) | numeric | 0 | 1,377 | 0 | 0 | 188,294.5 | 24,010,000 |  | defined directly |
| FUTPEN | number (whole) | numeric | 0 | 287 | 0 | 0 | 36,984.86 | 9,850,000 |  | defined directly |
| CURRPEN | number (whole) | numeric | 0 | 305 | 0 | 0 | 49,939.26 | 27,970,000 |  | defined directly |
| RETQLIQ | number (whole) | numeric | 0 | 2,817 | 0 | 21,000 | 691,032.3 | 192,176,000 |  | defined directly |
| HRETQLIQ | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (13,119); 0 (8,681) | defined directly |
| ANYPEN | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (12,620); 0 (9,180) | defined directly |
| DBPLANCJ | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (16,519); 1 (5,281) | defined directly |
| DCPLANCJ | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (13,258); 1 (8,542) | defined directly |
| DBPLANT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (15,677); 1 (6,123) | defined directly |
| BPLANCJ | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,673); 1 (2,127) | defined directly |
| SAVBND | number (whole) | numeric | 0 | 81 | 0 | 0 | 7,385.198 | 10,000,000 |  | defined directly |
| HSAVBND | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,460); 1 (1,340) | defined directly |
| CASHLI | number (whole) | numeric | 0 | 222 | 0 | 0 | 117,345 | 85,980,000 |  | defined directly |
| HCASHLI | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,677); 1 (4,123) | defined directly |
| ANNUIT | number (whole) | numeric | 0 | 97 | 0 | 0 | 49,952.31 | 155,700,000 |  | defined directly |
| TRUSTS | number (whole) | numeric | 0 | 94 | 0 | 0 | 1,194,122 | 500,000,000 |  | defined directly |
| OTHMA | number (whole) | numeric | 0 | 205 | 0 | 0 | 1,244,074 | 500,000,000 |  | defined directly |
| HOTHMA | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,633); 1 (2,167) | defined directly |
| OTHFIN | number (whole) | numeric | 0 | 244 | 0 | 0 | 67,875.31 | 40,000,000 |  | defined directly |
| HOTHFIN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,038); 1 (1,762) | defined directly |
| EQUITY | number (decimal) | numeric | 0 | 6,407 | 0 | 18,000 | 5,140,340 | 765,200,000 |  | defined directly |
| HEQUITY | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (13,638); 0 (8,162) | defined directly |
| DEQ | number (whole) | numeric | 0 | 2,291 | 0 | 0 | 3,960,089 | 755,010,000 |  | defined directly |
| RETEQ | number (decimal) | numeric | 0 | 4,375 | 0 | 4,350 | 426,072.3 | 117,194,600 |  | defined directly |
| EQUITINC | number (decimal) | numeric | 0 | 9,791 | 0 | 0.1497976 | 84.25111 | 334,380 |  | defined directly |
| HBROK | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (14,044); 1 (7,756) | defined directly |
| HTRAD | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (16,404); 1 (5,396) | defined directly |
| NTRAD | number (whole) | numeric | 0 | 69 | 0 | 0 | 12.03908 | 7,500 |  | defined directly |
| FIN | number (whole) | numeric | 0 | 9,311 | 0 | 90,000 | 7,814,606 | 1,091,548,000 |  | defined directly |
| HFIN | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (21,538); 0 (262) | defined directly |
| VEHIC | number (whole) | numeric | 0 | 1,841 | 0 | 25,200 | 106,931 | 148,341,000 |  | defined directly |
| HVEHIC | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (18,444); 0 (3,356) | defined directly |
| BUSVEH | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,930); 1 (1,870) | defined directly |
| NBUSVEH | number (whole) | categorical | 0 | 6 |  |  |  |  | 0 (19,930); 1 (1,285); 2 (425); 3 (95); 4 (35); … | defined directly |
| OWN | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (18,369); 0 (3,431) | defined directly |
| NOWN | number (whole) | categorical | 0 | 11 |  |  |  |  | 1 (6,766); 2 (6,561); 0 (3,431); 3 (3,015); 4 (1,109); … | defined directly |
| LEASE | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,275); 1 (1,525) | defined directly |
| NLEASE | number (whole) | categorical | 0 | 4 |  |  |  |  | 0 (20,275); 1 (1,245); 2 (250); 3 (30) | defined directly |
| VLEASE | number (whole) | numeric | 0 | 116 | 0 | 0 | 3,819.725 | 176,000 |  | defined directly |
| NVEHIC | number (whole) | categorical | 0 | 11 |  |  |  |  | 2 (6,936); 1 (6,626); 3 (3,230); 0 (2,861); 4 (1,169); … | defined directly |
| NEWCAR1 | number (whole) | categorical | 0 | 5 |  |  |  |  | 0 (16,228); 1 (4,152); 2 (1,087); 3 (259); 4 (74) | defined directly |
| NEWCAR2 | number (whole) | categorical | 0 | 5 |  |  |  |  | 0 (17,870); 1 (3,111); 2 (691); 3 (101); 4 (27) | defined directly |
| FARMBUS | number (decimal) | numeric | 0 | 101 | 0 | 0 | 32,456.13 | 19,107,084 |  | defined directly |
| HOUSES | number (decimal) | numeric | 0 | 1,607 | 0 | 300,000 | 986,605.5 | 59,980,000 |  | defined directly |
| HHOUSES | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (14,610); 0 (7,190) | defined directly |
| HOUSECL | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (14,610); 2 (7,190) | defined directly |
| ORESRE | number (whole) | numeric | 0 | 866 | 0 | 0 | 707,582.7 | 196,283,000 |  | defined directly |
| HORESRE | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (16,650); 1 (5,150) | defined directly |
| NNRESRE | number (whole) | numeric | 0 | 569 | -1,475,000 | 0 | 470,385.3 | 605,690,000 |  | defined directly |
| HNNRESRE | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,392); 1 (2,408) | defined directly |
| BUS | number (decimal) | numeric | 0 | 2,349 | 0 | 0 | 9,636,121 | 3,035,000,000 |  | defined directly |
| ACTBUS | number (decimal) | numeric | 0 | 1,914 | 0 | 0 | 6,989,720 | 2,162,770,000 |  | defined directly |
| NONACTBUS | number (whole) | numeric | 0 | 935 | 0 | 0 | 2,646,401 | 2,332,630,000 |  | defined directly |
| HBUS | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (15,674); 1 (6,126) | defined directly |
| OTHNFIN | number (whole) | numeric | 0 | 292 | 0 | 0 | 272,045.8 | 539,400,000 |  | defined directly |
| HOTHNFIN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,090); 1 (2,710) | defined directly |
| NFIN | number (whole) | numeric | 0 | 7,856 | 0 | 392,550 | 12,179,670 | 3,077,748,000 |  | defined directly |
| HNFIN | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (19,816); 0 (1,984) | defined directly |
| NHNFIN | number (decimal) | numeric | 0 | 5,766 | 0 | 41,000 | 11,193,070 | 3,070,938,000 |  | defined directly |
| ASSET | number (whole) | numeric | 0 | 14,097 | 0 | 556,000 | 19,994,280 | 3,489,661,000 |  | defined directly |
| HASSET | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (21,658); 0 (142) | defined directly |
| HELOC | number (whole) | numeric | 0 | 156 | 0 | 0 | 3,655.173 | 1,020,000 |  | defined directly |
| MRTHEL | number (whole) | numeric | 0 | 970 | 0 | 0 | 160,425.6 | 19,350,000 |  | defined directly |
| NH_MORT | number (whole) | numeric | 0 | 918 | 0 | 0 | 156,770.4 | 19,350,000 |  | defined directly |
| HOMEEQ | number (decimal) | numeric | 0 | 1,962 | -190,000 | 170,000 | 826,179.9 | 59,980,000 |  | defined directly |
| HMRTHEL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (13,094); 1 (8,706) | defined directly |
| HHELOC | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,022); 1 (778) | defined directly |
| HNH_MORT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (13,332); 1 (8,468) | defined directly |
| HPRIM_MORT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (13,427); 1 (8,373) | defined directly |
| PURCH1 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,429); 1 (4,371) | defined directly |
| REFIN_EVER | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,798); 1 (4,002) | defined directly |
| HEXTRACT_EVER | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,763); 1 (1,037) | defined directly |
| HSEC_MORT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,434); 1 (366) | defined directly |
| PURCH2 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,765); 1 (35) | defined directly |
| HMORT2 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,469); 1 (331) | defined directly |
| HELOC_YN | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,187); 1 (1,613) | defined directly |
| OTHLOC | number (whole) | numeric | 0 | 212 | 0 | 0 | 27,831.55 | 33,440,000 |  | defined directly |
| HOTHLOC | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,217); 1 (583) | defined directly |
| MORT1 | number (decimal) | numeric | 0 | 475 | 0 | 0 | 44,203.87 | 16,140,000 |  | defined directly |
| MORT2 | number (whole) | numeric | 0 | 160 | 0 | 0 | 8,853.878 | 5,950,000 |  | defined directly |
| MORT3 | number (whole) | categorical | 0 | 1 |  |  |  |  | 0 (21,800) | defined directly |
| RESDBT | number (decimal) | numeric | 0 | 555 | 0 | 0 | 57,798.44 | 16,140,000 |  | defined directly |
| HRESDBT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,137); 1 (1,663) | defined directly |
| CCBAL | number (whole) | numeric | 0 | 607 | 0 | 0 | 3,242.553 | 240,000 |  | defined directly |
| NOCCBAL | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (13,422); 0 (8,378) | defined directly |
| HCCBAL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (13,267); 1 (8,533) | defined directly |
| BNPL | number (whole) | numeric | 0 | 102 | 0 | 0 | 159.883 | 37,000 |  | defined directly |
| NOBNPL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,265); 1 (1,535) | defined directly |
| HBNPL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (19,375); 1 (2,425) | defined directly |
| VEH_INST | number (whole) | numeric | 0 | 532 | 0 | 0 | 8,026.65 | 950,000 |  | defined directly |
| EDN_INST | number (whole) | numeric | 0 | 478 | 0 | 0 | 7,583.542 | 560,000 |  | defined directly |
| INSTALL | number (whole) | numeric | 0 | 1,596 | 0 | 0 | 23,766.49 | 12,880,000 |  | defined directly |
| OTH_INST | number (whole) | numeric | 0 | 544 | 0 | 0 | 8,156.302 | 12,880,000 |  | defined directly |
| HVEH_INST | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (15,465); 1 (6,335) | defined directly |
| HEDN_INST | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,970); 1 (3,830) | defined directly |
| HOTH_INST | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (17,289); 1 (4,511) | defined directly |
| HINSTALL | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (11,500); 1 (10,300) | defined directly |
| ODEBT | number (whole) | numeric | 0 | 226 | 0 | 0 | 25,384 | 15,000,000 |  | defined directly |
| HODEBT | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,551); 1 (1,249) | defined directly |
| DEBT | number (decimal) | numeric | 0 | 4,515 | 0 | 32,000 | 298,448.6 | 33,440,000 |  | defined directly |
| HDEBT | number (whole) | categorical | 0 | 2 |  |  |  |  | 1 (16,222); 0 (5,578) | defined directly |
| NETWORTH | number (decimal) | numeric | 0 | 15,133 | -248,420 | 385,600 | 19,695,830 | 3,475,091,000 |  | defined directly |
| LEVRATIO | number (decimal) | numeric | 0 | 13,180 | 0 | 0.08402305 | 16.86684 | 36,340 |  | defined directly |
| DEBT2INC | number (decimal) | numeric | 0 | 9,431 | 0 | 0.3175057 | 1.018095 | 229.6069 |  | defined directly |
| KGHOUSE | number (decimal) | numeric | 0 | 1,704 | -5,760,000 | 55,000 | 364,361.7 | 40,120,000 |  | defined directly |
| KGORE | number (decimal) | numeric | 0 | 1,782 | -2,750,000 | 0 | 571,332.1 | 473,990,000 |  | defined directly |
| KGBUS | number (decimal) | numeric | 0 | 2,591 | -169,210,000 | 0 | 5,877,670 | 1,891,050,000 |  | defined directly |
| FARMBUS_KG | number (decimal) | numeric | 0 | 105 | -99,000 | 0 | 25,717.06 | 18,609,300 |  | defined directly |
| KGSTMF | number (whole) | numeric | 0 | 2,502 | -27,450,000 | 0 | 1,565,031 | 445,060,000 |  | defined directly |
| KGTOTAL | number (decimal) | numeric | 0 | 5,850 | -90,141,000 | 105,000 | 8,378,395 | 1,986,760,000 |  | defined directly |
| PAYMORT1 | number (decimal) | numeric | 0 | 225 | 0 | 0 | 1,080.224 | 50,000 |  | defined directly |
| PAYMORT2 | number (whole) | numeric | 0 | 46 | 0 | 0 | 9.315138 | 5,000 |  | defined directly |
| PAYMORT3 | number (decimal) | numeric | 0 | 49 | 0 | 0 | 16.58861 | 23,000 |  | defined directly |
| PAYMORTO | number (decimal) | numeric | 0 | 45 | 0 | 0 | 13.67064 | 15,000 |  | defined directly |
| PAYLOC1 | number (decimal) | numeric | 0 | 184 | 0 | 0 | 225.352 | 276,000 |  | defined directly |
| PAYLOC2 | number (decimal) | numeric | 0 | 44 | 0 | 0 | 20.90283 | 52,000 |  | defined directly |
| PAYLOC3 | number (whole) | categorical | 0 | 4 |  |  |  |  | 0 (21,790); 168000 (5); 520 (3); 600 (2) | defined directly |
| PAYLOCO | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (21,795); 2528 (5) | defined directly |
| PAYHI1 | number (whole) | numeric | 0 | 52 | 0 | 0 | 6.606881 | 7,000 |  | defined directly |
| PAYHI2 | number (whole) | categorical | 0 | 13 |  |  |  |  | 0 (21,755); 100 (10); 200 (5); 290 (5); 430 (5); … | defined directly |
| PAYLC1 | number (decimal) | numeric | 0 | 3 | 0 | 0 | 0.7083336 | 2,637.952 |  | defined directly |
| PAYLC2 | number (whole) | categorical | 0 | 1 |  |  |  |  | 0 (21,800) | defined directly |
| PAYLCO | number (whole) | categorical | 0 | 1 |  |  |  |  | 0 (21,800) | defined directly |
| PAYORE1 | number (decimal) | numeric | 0 | 189 | 0 | 0 | 264.0631 | 63,000 |  | defined directly |
| PAYORE2 | number (whole) | numeric | 0 | 88 | 0 | 0 | 57.41225 | 21,000 |  | defined directly |
| PAYOREV | number (whole) | numeric | 0 | 33 | 0 | 0 | 32.54128 | 40,000 |  | defined directly |
| PAYORE3 | number (whole) | categorical | 0 | 1 |  |  |  |  | 0 (21,800) | defined directly |
| PAYVEH1 | number (decimal) | numeric | 0 | 131 | 0 | 0 | 155.0833 | 3,500 |  | defined directly |
| PAYVEH2 | number (decimal) | numeric | 0 | 109 | 0 | 0 | 46.74962 | 5,400 |  | defined directly |
| PAYVEH3 | number (whole) | numeric | 0 | 83 | 0 | 0 | 10.73303 | 5,300 |  | defined directly |
| PAYVEH4 | number (whole) | numeric | 0 | 29 | 0 | 0 | 3.475229 | 4,500 |  | defined directly |
| PAYVEHM | number (whole) | categorical | 0 | 5 |  |  |  |  | 0 (21,780); 510 (5); 800 (5); 1200 (5); 1500 (5) | defined directly |
| PAYVEO1 | number (decimal) | numeric | 0 | 79 | 0 | 0 | 14.95742 | 12,000 |  | defined directly |
| PAYVEO2 | number (whole) | numeric | 0 | 25 | 0 | 0 | 1.076606 | 800 |  | defined directly |
| PAYVEOM | number (whole) | categorical | 0 | 7 |  |  |  |  | 0 (21,785); 380 (4); 59000 (4); 310 (3); 320 (2); … | defined directly |
| PAYEDU1 | number (decimal) | numeric | 0 | 105 | 0 | 0 | 28.28287 | 4,500 |  | defined directly |
| PAYEDU2 | number (decimal) | numeric | 0 | 53 | 0 | 0 | 5.525879 | 1,000 |  | defined directly |
| PAYEDU3 | number (decimal) | numeric | 0 | 31 | 0 | 0 | 1.571024 | 2,400 |  | defined directly |
| PAYEDU4 | number (whole) | categorical | 0 | 14 |  |  |  |  | 0 (21,740); 120 (13); 40 (9); 80 (5); 100 (5); … | defined directly |
| PAYEDU5 | number (whole) | categorical | 0 | 7 |  |  |  |  | 0 (21,780); 50 (5); 600 (5); 10 (4); 40 (3); … | defined directly |
| PAYEDU6 | number (whole) | categorical | 0 | 4 |  |  |  |  | 0 (21,785); 10 (5); 20 (5); 120 (5) | defined directly |
| PAYEDU7 | number (whole) | categorical | 0 | 6 |  |  |  |  | 0 (21,790); 30 (5); 370 (2); 60 (1); 200 (1); … | defined directly |
| PAYILN1 | number (decimal) | numeric | 0 | 153 | 0 | 0 | 62.81057 | 167,000 |  | defined directly |
| PAYILN2 | number (decimal) | numeric | 0 | 73 | 0 | 0 | 9.922538 | 26,000 |  | defined directly |
| PAYILN3 | number (decimal) | numeric | 0 | 37 | 0 | 0 | 2.097997 | 2,300 |  | defined directly |
| PAYILN4 | number (whole) | categorical | 0 | 14 |  |  |  |  | 0 (21,760); 50 (6); 30 (5); 150 (5); 190 (5); … | defined directly |
| PAYILN5 | number (decimal) | numeric | 0 | 4 | 0 | 0 | 0.1529052 | 566.6667 |  | defined directly |
| PAYILN6 | number (decimal) | numeric | 0 | 6 | 0 | 0 | 0.2071865 | 850 |  | defined directly |
| PAYILN7 | number (decimal) | numeric | 0 | 2 | 0 | 0 | 0.6116208 | 2,666.667 |  | defined directly |
| PAYMARG | number (decimal) | numeric | 0 | 62 | 0 | 0 | 114.2103 | 96,510.45 |  | defined directly |
| PAYINS | number (decimal) | numeric | 0 | 37 | 0 | 0 | 18.76361 | 15,000 |  | defined directly |
| PAYPEN1 | number (decimal) | numeric | 0 | 88 | 0 | 0 | 7.109381 | 2,500 |  | defined directly |
| PAYPEN2 | number (decimal) | numeric | 0 | 14 | 0 | 0 | 0.6528287 | 2,000 |  | defined directly |
| PAYPEN3 | number (whole) | categorical | 0 | 1 |  |  |  |  | 0 (21,800) | defined directly |
| PAYPEN4 | number (decimal) | numeric | 0 | 55 | 0 | 0 | 3.206185 | 1,430 |  | defined directly |
| PAYPEN5 | number (decimal) | numeric | 0 | 8 | 0 | 0 | 0.5068807 | 1,100 |  | defined directly |
| PAYPEN6 | number (whole) | categorical | 0 | 1 |  |  |  |  | 0 (21,800) | defined directly |
| TPAY | number (decimal) | numeric | 0 | 3,647 | 0 | 727.5 | 2,402.136 | 276,000 |  | defined directly |
| MORTPAY | number (decimal) | numeric | 0 | 597 | 0 | 0 | 1,500.525 | 63,000 |  | defined directly |
| CONSPAY | number (decimal) | numeric | 0 | 697 | 0 | 0 | 521.9644 | 171,200 |  | defined directly |
| REVPAY | number (decimal) | numeric | 0 | 1,241 | 0 | 0 | 379.6467 | 276,000 |  | defined directly |
| PIRTOTAL | number (decimal) | numeric | 0 | 8,816 | 0 | 0.07010526 | 0.5174389 | 1,086.941 |  | defined directly |
| PIRMORT | number (decimal) | numeric | 0 | 4,007 | 0 | 0 | 0.1854902 | 232.3533 |  | defined directly |
| PIRCONS | number (decimal) | numeric | 0 | 4,165 | 0 | 0 | 0.0687997 | 73.64418 |  | defined directly |
| PIRREV | number (decimal) | numeric | 0 | 4,018 | 0 | 0 | 0.263149 | 1,086.941 |  | defined directly |
| PIR40 | number (whole) | categorical | 0 | 2 |  |  |  |  | 0 (20,138); 1 (1,662) | defined directly |
| PLOAN1 | number (decimal) | numeric | 0 | 1,226 | 0 | 0 | 219,950.8 | 20,970,000 |  | defined directly |
| PLOAN2 | number (whole) | numeric | 0 | 185 | 0 | 0 | 2,267.729 | 750,000 |  | defined directly |
| PLOAN3 | number (whole) | numeric | 0 | 541 | 0 | 0 | 8,238.935 | 1,049,000 |  | defined directly |
| PLOAN4 | number (whole) | numeric | 0 | 1,062 | 0 | 0 | 13,372.96 | 33,440,000 |  | defined directly |
| PLOAN5 | number (whole) | numeric | 0 | 241 | 0 | 0 | 39,346.46 | 20,060,000 |  | defined directly |
| PLOAN6 | number (whole) | numeric | 0 | 571 | 0 | 0 | 7,948.139 | 560,000 |  | defined directly |
| PLOAN7 | number (whole) | numeric | 0 | 80 | 0 | 0 | 7,323.591 | 10,820,000 |  | defined directly |
| PLOAN8 | number (whole) | categorical | 0 | 1 |  |  |  |  | 0 (21,800) | defined directly |
| LLOAN1 | number (whole) | numeric | 0 | 943 | 0 | 0 | 134,408.5 | 20,970,000 |  | defined directly |
| LLOAN2 | number (whole) | numeric | 0 | 126 | 0 | 0 | 4,954.656 | 1,900,000 |  | defined directly |
| LLOAN3 | number (whole) | numeric | 0 | 280 | 0 | 0 | 10,504.69 | 16,140,000 |  | defined directly |
| LLOAN4 | number (whole) | numeric | 0 | 180 | 0 | 0 | 506.5083 | 199,000 |  | defined directly |
| LLOAN5 | number (whole) | numeric | 0 | 204 | 0 | 0 | 44,691.71 | 33,440,000 |  | defined directly |
| LLOAN6 | number (decimal) | numeric | 0 | 679 | 0 | 0 | 74,608.39 | 14,990,000 |  | defined directly |
| LLOAN7 | number (whole) | numeric | 0 | 124 | 0 | 0 | 1,057.705 | 1,570,000 |  | defined directly |
| LLOAN8 | number (whole) | numeric | 0 | 203 | 0 | 0 | 319.2578 | 200,000 |  | defined directly |
| LLOAN9 | number (whole) | numeric | 0 | 60 | 0 | 0 | 300.178 | 374,000 |  | defined directly |
| LLOAN10 | number (whole) | numeric | 0 | 751 | 0 | 0 | 3,407.471 | 240,000 |  | defined directly |
| LLOAN11 | number (whole) | numeric | 0 | 137 | 0 | 0 | 542.039 | 400,000 |  | defined directly |
| LLOAN12 | number (whole) | numeric | 0 | 1,025 | 0 | 0 | 23,147.55 | 8,910,000 |  | defined directly |
| NWCAT | number (whole) | categorical | 0 | 5 |  |  |  |  | 5 (5,699); 1 (5,143); 3 (4,108); 2 (3,943); 4 (2,907) | created by the percentile step (%PCTL) |
| INCCAT | number (whole) | categorical | 0 | 6 |  |  |  |  | 6 (5,642); 2 (3,679); 1 (3,661); 4 (3,513); 3 (3,372); … | created by the percentile step (%PCTL) |
| ASSETCAT | number (whole) | categorical | 0 | 6 |  |  |  |  | 6 (5,755); 1 (4,146); 2 (3,567); 4 (3,504); 3 (2,873); … | created by the percentile step (%PCTL) |
| NINCCAT | number (whole) | categorical | 0 | 6 |  |  |  |  | 6 (5,694); 1 (3,605); 2 (3,605); 4 (3,520); 3 (3,401); … | created by the percentile step (%PCTL) |
| NINC2CAT | number (whole) | categorical | 0 | 3 |  |  |  |  | 1 (8,946); 2 (7,160); 3 (5,694) | created by the percentile step (%PCTL) |
| NWPCTLECAT | number (whole) | categorical | 0 | 12 |  |  |  |  | 12 (2,596); 1 (2,060); 2 (2,059); 3 (1,989); 9 (1,980); … | created by the percentile step (%PCTL) |
| INCPCTLECAT | number (whole) | categorical | 0 | 12 |  |  |  |  | 12 (2,473); 9 (1,933); 3 (1,875); 2 (1,852); 1 (1,809); … | created by the percentile step (%PCTL) |
| NINCPCTLECAT | number (whole) | categorical | 0 | 12 |  |  |  |  | 12 (2,459); 9 (1,975); 2 (1,880); 11 (1,820); 8 (1,806); … | created by the percentile step (%PCTL) |
| INCQRTCAT | number (whole) | categorical | 0 | 4 |  |  |  |  | 4 (8,476); 1 (4,595); 2 (4,463); 3 (4,266) | created by the percentile step (%PCTL) |
| NINCQRTCAT | number (whole) | categorical | 0 | 4 |  |  |  |  | 4 (8,554); 1 (4,484); 2 (4,462); 3 (4,300) | created by the percentile step (%PCTL) |

