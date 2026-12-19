# Predictive problem statement (Part 8)

**Owner's statement (verbatim, 2026-12-17).** "When a new prospective client fills out the firm's intake form, the business development manager only knows their age, income, education, work status, marital status, number of children, and whether they own a home. Using the 2025 Survey of Consumer Finances, where each row is one US household, I want to use just those variables to predict two things. The regression problem is how much the household has in retirement accounts (in US dollars), and the classification problem is whether the household has a retirement account or not (yes or no). I'm leaving out net worth on purpose, because it already includes retirement savings and would leak the answer into the predictors. This would let the manager rank new prospects by their predicted retirement balance before the first meeting."

**Moment of prediction.** When a new prospective client completes the intake form, before the first meeting; only age, income, education, work status, marital status, number of children and homeownership are known.

**Targets.** Regression: RETQLIQ (retirement account balance, US dollars). Classification: HRETQLIQ, 1 = yes (household has quasi-liquid retirement assets, i.e. a balance above $0), 0 = no.

## Decisions (owner, 2026-12-17)

| Decision | Choice | Why |
|---|---|---|
| Method | Ordinary linear regression for both; for the 0/1 target this is the linear probability model | Course rule for Part 8 |
| Rows | All 4,360 rows of the processed file; fitted and judged on the same rows | Course rule; no column has missing values, so no row is left out |
| Numeric target | RETQLIQ in dollars (not the log) | Reads directly in dollars for the manager; the poor fit caused by a few very large balances is reported, not hidden |
| Weights | Both models weighted by WGT | So the models describe U.S. households, like every figure; the SCF over-samples wealthy families |
| Predictors (regression) | Owner's choice: AGE (years); INCOME (household income, US dollars); EDCL (3 indicators, base = no high school diploma); OCCAT1 (3 indicators, base = works for someone else); MARRIED (0/1); KIDS (number); HOUSECL (0/1). Fitted in `scripts/11_regression.R`. | The owner's statement. (Classification predictors: see the table at the end.) |
| Left out | NETWORTH, RETQLIQ_LOG1P | Built from the target (leakage) |
| Scenarios | Owner's three cases (2026-12-17): 1 young professional (28, $85,000, bachelor's, employee, single, 0 kids, renter); 2 mid-career family (45, $160,000, bachelor's, employee, married, 2 kids, owner); 3 self-employed pre-retiree (60, $120,000, high school, self-employed, married, 0 kids, owner). Predicted in `scripts/13_scenarios.R`. | Replace Claude's earlier cases A–C |

## Candidate predictors and the evidence for each (no model fitted)

Written from `scripts/10_predictor_candidates.R` (tables: `output/tables/predictor_candidates.csv`, `predictor_candidate_groups.csv`, `predictor_candidate_pairs.csv`). All evidence is weighted with WGT over the 4,360 rows. For numeric and 0/1 columns the evidence is the correlation r with the target; for categorical columns it is the gap between the highest and lowest group's average, with each group's rows. **The choice of predictors is the owner's.** Note: models were already fitted in the previous step (`scripts/11_models.R`); this evidence uses no model result.

**Moment of prediction:** the intake form, before the first meeting. Known then: age, income, education, work status, marital status, number of children, homeownership.

### Proposed candidates (six per target; the same six suit both)

| Candidate | Kind | Evidence for RETQLIQ (balance, $) | Evidence for HRETQLIQ (has a balance) | Known at intake? | Flags |
|---|---|---|---|---|---|
| INCCAT (income group) | categorical, ordered | 90–100th: $1,364,949 mean (1,128 rows) vs 0–20th: $10,252 (735 rows); r = 0.42 | 90–100th: 93.3% (1,128 rows) vs 0–20th: 14.1% (735 rows); r = 0.54 | Yes, if the firm turns stated income into the survey's percentile group | none |
| EDCL (education) | categorical, ordered | Bachelor's or higher: $465,511 (2,127 rows) vs no diploma: $16,206 (390 rows) | Bachelor's or higher: 75.2% (2,127 rows) vs no diploma: 15.3% (390 rows) | Yes | none |
| AGECL (age group) | categorical, ordered | 55–64: $411,430 (841 rows) vs under 35: $22,782 (628 rows) | 45–54: 62.4% (832 rows) vs 75 and older: 44.2% (504 rows) | Yes | **Correlated 0.981 with AGE**: use one of the two |
| OCCAT1 (work status) | categorical | Self-employed: $369,739 (932 rows) vs other not working: $76,176 (198 rows) | Works for someone else: 64.1% (2,160 rows) vs other not working: 29.6% (198 rows) | Yes | none (its "retired" group correlates 0.64 with AGE, below 0.8) |
| HOUSECL (owns home) | 0/1 | r = 0.190; owners $338,966 (2,922 rows) vs non-owners $43,792 (1,438 rows) | r = 0.266; owners 64.1% (2,922 rows) vs non-owners 36.2% (1,438 rows) | Yes | none |
| MARRIED (married/partnered) | 0/1 | r = 0.184; married $360,093 (2,713 rows) vs not $86,423 (1,647 rows) | r = 0.252; married 65.8% (2,713 rows) vs not 40.5% (1,647 rows) | Yes | none |

### Considered but not proposed

| Column | Evidence (RETQLIQ / HRETQLIQ) | Why not proposed |
|---|---|---|
| AGE (years) | r = 0.174 / r = −0.030 (4,360 rows) | **Correlated 0.981 with AGECL.** Its near-zero r with HRETQLIQ hides a rise-then-fall pattern by age group that AGECL shows (62.4% at 45–54 vs 44.2% at 75+). Known at intake. |
| INCOME (dollars) | r = 0.354 / r = 0.156 (4,360 rows) | Weaker than INCCAT for both targets; INCCAT is computed from it (r = 0.326 between them, so not flagged above 0.8). Known at intake (the survey asks 2024 income). |
| KIDS (number) | r = −0.036 / r = 0.023 (4,360 rows) | The weakest link with either target. On the intake form, so the owner may still include it. |
| NETWORTH | r = 0.335 / r = 0.100 | **Not known at intake; contains the target** (RETQLIQ is part of net worth). Excluded by the owner's statement. |
| RETQLIQ, HRETQLIQ, RETQLIQ_LOG1P | — | **Versions of the target.** |
| WGT, YY1, Y1 | — | Survey weight and identifiers, not household characteristics. |

### Owner's choice and expected direction (to be written by the owner before fitting)

| Model | Predictor | Why I expect it to matter, and in which direction |
|---|---|---|
| Regression (RETQLIQ, US dollars, 2025) | AGE (years); INCOME (household income, US dollars); EDCL (education, 4 categories); OCCAT1 (work status, 4 categories); MARRIED (1 = married or living with partner); KIDS (number of children); HOUSECL (1 = owns home) | *Owner's choice, 2026-12-17. Direction sentences: not yet written.* |
| Classification (HRETQLIQ, 1 = yes) | AGE (years); INCOME_LOG1P (natural log of 1 + INCOME); EDCL; OCCAT1; MARRIED; KIDS; HOUSECL. Fitted in `scripts/12_lpm.R`. | *Owner's choice, 2026-12-17. Direction sentences: not yet written.* |

### Claude's draft direction sentences (owner to confirm or rewrite)

**Timing, stated honestly:** these were drafted on 2026-12-19, **after** both models were fitted. The direction in each sentence comes only from the one-at-a-time evidence that existed before fitting (weighted correlation, or category average minus baseline average, from `scripts/14_direction_check.R`, saved in `output/tables/slope_direction_check.csv`). It does not come from the fitted slopes.

| Model | Predictor | Expected direction and why (one-at-a-time evidence, weighted) | Fitted slope | Came out the other way? |
|---|---|---|---|---|
| Regression | AGE | + : older households have had more years to save (r = 0.174, 4,360 rows) | +6,672 per year | No |
| Regression | INCOME | + : more income leaves more to contribute (r = 0.354, 4,360 rows) | +0.4847 per dollar | No |
| Regression | EDCL 2, 3, 4 vs 1 | + : higher education goes with jobs that offer retirement plans (mean $59,975 / $121,892 / $465,511 vs $16,206; 885 / 958 / 2,127 vs 390 rows) | +25,114 / +80,018 / +333,376 | No |
| Regression | OCCAT1 2 (self-employed) | + : self-employed households hold larger balances on average ($369,739, 932 rows vs $188,926, 2,160 rows) | +45,402 | No |
| Regression | OCCAT1 3 (retired or 65+) | + : retired households average more ($304,458, 1,070 rows vs $188,926) | −17,810 | **Yes** |
| Regression | OCCAT1 4 (other not working) | − : they average less ($76,176, 198 rows vs $188,926) | +74,790 | **Yes** |
| Regression | MARRIED | + : two earners can save in two accounts ($360,093, 2,713 rows vs $86,423, 1,647 rows) | +186,548 | No |
| Regression | KIDS | − : children compete with saving (r = −0.036, 4,360 rows) | −19,357 per child | No |
| Regression | HOUSECL | + : owners average more ($338,966, 2,922 rows vs $43,792, 1,438 rows) | +61,174 | No |
| Probability | AGE | − : slightly lower share with an account at older ages (r = −0.030, 4,360 rows) | −0.07 percentage points per year | No |
| Probability | INCOME_LOG1P | + : higher income goes with having an account (r = 0.478, 4,360 rows) | +13.97 percentage points per unit of log income | No |
| Probability | EDCL 2, 3, 4 vs 1 | + : 35.8% / 52.5% / 75.2% vs 15.3% have one | +10.8 / +25.8 / +36.1 percentage points | No |
| Probability | OCCAT1 2, 3, 4 vs 1 | − : 45.9% / 43.5% / 29.6% vs 64.1% have one (no employer plan) | −21.9 / −12.5 / −11.6 percentage points | No |
| Probability | MARRIED | + : 65.8% vs 40.5% | +7.3 percentage points | No |
| Probability | KIDS | + : very slightly (r = 0.023, 4,360 rows) | −2.1 percentage points per child | **Yes** |
| Probability | HOUSECL | + : 64.1% vs 36.2% | +13.4 percentage points | No |

**The three slopes that came out the other way** (figures from `output/tables/slope_direction_support.csv`, weighted). A one-at-a-time comparison mixes in every other difference between the groups; a slope holds the other predictors fixed.

1. **Regression, retired or 65+ (expected +, fitted −$17,810).** Retired households average 71.2 years old against 44.6 for employees. The age slope (+$6,672 a year) already credits them with about 26.6 × 6,672 ≈ $177,000 more. Once age and the other predictors are held fixed, being retired goes with a slightly lower balance than working for someone else.
2. **Regression, other not working (expected −, fitted +$74,790).** This group (198 rows) is younger (39.8 vs 44.6 years), has lower income ($84,516 vs $139,153), fewer bachelor's degrees (20.5% vs 45.2%) and fewer married households (41.1% vs 57.6%). Each of those goes with a lower balance in the model, so once they are held fixed the remaining difference is positive. The dollar model fits poorly (R² 0.214), so this slope is uncertain.
3. **Probability model, children (expected slightly +, fitted −2.1 percentage points per child).** The one-at-a-time link is close to zero (r = 0.023). Households with children are more often married (r = 0.223 between KIDS and MARRIED), and marriage goes with +7.3 percentage points. Holding marriage and the others fixed, each child goes with a lower probability.

## Owner's interpretation of the estimates (verbatim, 2026-12-19)

Estimates: `output/tables/regression_estimates.csv` and `output/tables/lpm_estimates.csv`.

> In the regression for retirement balance (US dollars), holding the other predictors fixed: each additional year of age goes with a $6,672 higher predicted balance; each additional $10,000 of household income goes with $4,847 more; compared with no high school diploma, a high school diploma goes with $25,114 more, some college with $80,018 more, and a bachelor's degree or higher with $333,376 more; compared with working for someone else, self-employment goes with $45,402 more, being retired or not working and 65+ with $17,810 less, and other not working with $74,790 more; being married or living with a partner goes with $186,548 more; each additional child goes with $19,357 less; and owning a home goes with $61,174 more. In the linear probability model for having a retirement account, holding the other predictors fixed: each additional year of age goes with a 0.07-point lower probability; doubling household income goes with a 9.7-point higher probability; compared with no high school diploma, a high school diploma goes with 10.8 points higher, some college with 25.8 points higher, and a bachelor's degree or higher with 36.1 points higher; compared with working for someone else, self-employment goes with 21.9 points lower, being retired or not working and 65+ with 12.5 points lower, and other not working with 11.6 points lower; being married or living with a partner goes with 7.3 points higher; each additional child goes with 2.1 points lower; and owning a home goes with 13.4 points higher. Two cautions: the dollar model explains only 21% of the variation (R² = 0.214) with a typical error of $656,022, so its slopes are rough averages pulled by a few very large balances; and the probability model gives 751 households (17.2%) a predicted probability below 0 or above 1.

### Claude's suggested changes to the interpretation (owner to accept, reject or reword)

The owner's text above is unchanged. Three changes would close the checkpoint item "says that fit was measured on the rows used to fit":

1. In the probability-model part, write "percentage point(s)" wherever it says "point(s)".
2. Add a sentence such as: *"Both R² and the error were measured on the same 4,360 rows the models were fitted to, so they likely overstate how well the models would predict new prospects."*
3. Change "751 households (17.2%)" to "751 of the 4,360 surveyed households (17.2% of rows; 6.3% of US households, weighted)", and cite Figures 7 and 8 for "pulled by a few very large balances".
