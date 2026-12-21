# Who Has Retirement Savings? Describing and Predicting US Households' Retirement Accounts from the 2025 Survey of Consumer Finances

**Interactive report (live):** https://keeganbushey.github.io/buan314-370-project-bushey/

**Static report (PDF):** [report/report_overleaf.pdf](report/report_overleaf.pdf)

**Postmortem (assessment of the AI assistant as a partner):** [documentation/postmortem.md](documentation/postmortem.md), with the counts behind it in [postmortem_evidence.md](documentation/postmortem_evidence.md)

**Author:** Keegan Bushey
**Course:** BUAN 314-370, Descriptive Analytics

A fully reproducible exploratory and predictive analysis in R. Every number, table and figure comes from the scripts in `scripts/`, starting from the untouched files in `data/raw/`. One command rebuilds all of it.

## Problem statements

**1. Descriptive.** "For this project, I'm looking at retirement savings from the point of view of a business development manager at a wealth management firm. Using the Federal Reserve's 2025 Survey of Consumer Finances, where each row is one US household, I want to see how much households have in retirement accounts (in US dollars) and what percent have no retirement account at all. I'll break this down by age, income, education, work status, marital status, and homeownership. This would show the manager which groups already hold retirement balances the firm could manage and which groups have no retirement account yet."

**2. Predictive** (one statement defines both the regression problem and the classification problem). "When a new prospective client fills out the firm's intake form, the business development manager only knows their age, income, education, work status, marital status, number of children, and whether they own a home. Using the 2025 Survey of Consumer Finances, where each row is one US household, I want to use just those variables to predict two things. The regression problem is how much the household has in retirement accounts (in US dollars), and the classification problem is whether the household has a retirement account or not (yes or no). I'm leaving out net worth on purpose, because it already includes retirement savings and would leak the answer into the predictors. This would let the manager rank new prospects by their predicted retirement balance before the first meeting."

Both predictive models are ordinary linear regressions weighted by the survey weight `WGT`, fitted to and judged on all 4,360 households. Details: [predictive_problem.md](documentation/predictive_problem.md).

**3. Prescriptive.** "Each month, the business development manager decides which prospects to meet first. The goal is to bring the most assets under management. The limit is advisor time: there are only so many meetings each advisor can take in a month. To make that choice well, the firm would need information the survey can't give it, mainly whether a prospect would actually move their money to the firm and how much."

The reports take up the first two statements; the prescriptive statement needs data the survey does not have, and the report's Next steps section describes what it would take.

## Reports

| Deliverable | Link |
|---|---|
| Static report (PDF) | [`report/report_overleaf.pdf`](report/report_overleaf.pdf), compiled on Overleaf from the LaTeX source in `report/static/` |
| Interactive report (GitHub Pages) | https://keeganbushey.github.io/buan314-370-project-bushey/ (one self-contained file, `docs/index.html`, written by hand; `scripts/17_page_data.R` writes its data into a marked block. It opens offline by double-clicking. Every figure and table of the static report is drawn by the page itself, plus a segment explorer) |

## Data: source, license and how to obtain it

- **Source.** Board of Governors of the Federal Reserve System, *2025 Survey of Consumer Finances*, Summary Extract Public Data. Landing page: https://www.federalreserve.gov/econres/scfindex.htm
- **Files** (in `data/raw/`, never edited):
  - `scfp2025excel.zip`, the data as published: https://www.federalreserve.gov/econres/files/scfp2025excel.zip
  - `SCFP2025.csv`, the zip's only file, unzipped unchanged. It has 21,800 rows: 4,360 households × 5 imputed versions.
  - `bulletin.macro.txt`, the data dictionary: https://www.federalreserve.gov/econres/files/bulletin.macro.txt
- **License.** Public domain. The Board's website policy says: "Unless otherwise indicated, information on Board's website is in the public domain and may be copied and distributed without permission. Please cite to the Board as the source of the information." (https://www.federalreserve.gov/disclaimer.htm)
- **Citation.** Board of Governors of the Federal Reserve Board (2026). *2025 Survey of Consumer Finances* [Data set]. Board of Governors of the Federal Reserve System. https://www.federalreserve.gov/econres/scfindex.htm
- **How to obtain it.** You don't need to do anything. The raw files come with this project. `scripts/01_download_data.R` checks each file's SHA-256 fingerprint, and downloads a file from the addresses above only if it is missing. No sign-in or key is needed.

Full record, with the publisher's own wording for every claim: [data_provenance.md](documentation/data_provenance.md).

## Software needed

| Software | Version used | Notes |
|---|---|---|
| R | 4.6.1 | Tested only on 4.6.1; use it if you can. https://cran.r-project.org |
| RStudio Desktop | any recent version | https://posit.co/download/rstudio-desktop/ |
| dplyr | 1.2.1 | locked in `renv.lock` |
| readr | 2.2.0 | locked in `renv.lock` |
| tidyr | 1.3.2 | locked in `renv.lock` |
| stringr | 1.6.0 | locked in `renv.lock` |
| tibble | 3.3.1 | locked in `renv.lock` |
| ggplot2 | 4.0.3 | locked in `renv.lock` |
| ragg | 1.5.2 | locked in `renv.lock` (draws the PNG figures) |
| scales | 1.4.0 | locked in `renv.lock` |
| colorspace | 2.1-4 | locked in `renv.lock` |
| jsonlite | 2.0.0 | locked in `renv.lock` |
| openssl | 2.4.2 | locked in `renv.lock` |
| renv | 1.3.1 | installs itself on first run (needs internet) |

**Exact versions are locked.** Package updates can change results, so `renv.lock` records the exact version of all 49 packages the analysis uses: the 12 above, which the scripts load (found by reading the scripts), plus the 37 they depend on, all from CRAN, for R 4.6.1. A plain-text copy, with the scripts that use each package and a check that none is missing, is in [package_versions.txt](documentation/package_versions.txt). When you run the master script, the [renv](https://rstudio.github.io/renv/) package installs any package that is missing or at a different version, at the locked version, into `renv/library/` inside this folder. Your other R projects are not touched. The script then checks all 49 versions and stops if any differs. The first run needs internet access and can take several minutes. On Windows, a package version that is no longer the newest may need [Rtools](https://cran.r-project.org/bin/windows/Rtools/) to install. If your R version is not 4.6.1, the script says so; package versions are still matched. The versions loaded in the last run are in `output/session_info.txt`.

## How to run everything (R and RStudio only)

1. **Download.** On https://github.com/keeganbushey/buan314-370-project-bushey, click the green **Code** button, choose **Download ZIP**, and unzip it.
2. **Open the project.** In the unzipped folder, double-click `buan314-370-project-bushey.Rproj`. RStudio opens with the project folder as its working folder.
3. **Start clean.** In RStudio's menu choose **Session → Restart R**.
4. **Run.** In the RStudio **Console**, type `source("scripts/00_run_all.R")` and press Enter. On the first run, renv installs the exact package versions in `renv.lock` before the analysis starts, which can take several minutes.
5. **Check.** The run first prints `All 49 packages match renv.lock.` Then each step prints a line like `[ 9/16] done  09_figures.R  2.7 s  18 file(s) written`, followed by the files that step wrote. The run ends with `All done: 16 scripts in … seconds`. Results are in `output/`, and the full list of files written is in `output/run_report.csv`.

The master script runs each numbered script in its own fresh R session, with `set.seed(314)`. No script can depend on anything left in memory by an earlier one. If a step fails, the run stops at that step and prints the last lines of its log (`output/run_logs/`).

**Expected run time:** about 30–35 seconds once packages are installed (including the version check). That was measured on 2026-12-19 on an Apple-silicon Mac, from a fresh copy with every output deleted. The slowest step is `03_profile_data.R` (about 8 s). Add a few minutes on the first run for package installation.

**How to tell it worked.** The run reaches `All done` only if `06_validate.R` passes its 25 data checks; it stops otherwise. These key numbers should match:

| Result | Expected | File |
|---|---|---|
| Households in the analysis file | 4,360 rows, 16 columns | `data/processed/scf2025_households.csv` |
| Regression R² / root mean squared error (weighted) | 0.214 / $656,022 | `output/tables/regression_fit.csv` |
| Linear probability model R² (weighted) | 0.328 | `output/tables/lpm_fit.csv` |
| Share classified correctly vs always guessing "yes" (weighted) | 76.2% vs 54.5% | `output/tables/lpm_fit.csv` |

If you compare your files with the ones in this repository: tables, data files and PNG figures should be identical byte for byte; each PDF figure stores the time it was made, so PDFs differ in that stamp only. On Windows or Linux, the PDF figures are drawn with R's built-in `pdf()` device, so their fonts may differ slightly. The numbers and PNG figures are unaffected.

## Folder map

```
buan314-370-project-bushey/
├── README.md                          this file
├── buan314-370-project-bushey.Rproj   open this in RStudio
├── renv.lock                          exact versions of all 49 R packages used (reinstallable)
├── .Rprofile, renv/                   switch on the locked package library (renv/library/ is not tracked)
├── DESCRIPTION                        list of packages renv locks (not an R package)
├── CLAUDE.md                          standing rules given to the AI assistant
├── .gitignore                         files Git never tracks
├── data/
│   ├── raw/                           files exactly as downloaded; never edited
│   └── processed/                     analysis file and the two fitted models (.rds)
├── scripts/                           00_run_all.R, numbered steps 01–17, and style.R
├── output/
│   ├── tables/                        every summary table (CSV) and model equation (TXT)
│   ├── figures/                       figures 1–9 and the palette sheet (PNG 300 dpi + PDF)
│   ├── run_report.csv                 files written by the last run, by step
│   ├── run_logs/                      one log per step (not tracked by Git)
│   └── session_info.txt               R and package versions of the last run
├── documentation/                     provenance, audit, codebook, wrangling log, plans, prompt log
├── docs/                              index.html (the interactive report, hand-written, served by GitHub Pages), data/page_data.json (its data) and the shared palette
├── report/static/                     LaTeX source of the static report for Overleaf: main.tex, sections/, tables/, appendices/, figures/, numbers.tex, references.bib
├── presentation/                      placeholder only (no slides or recording are required)
└── scratch/                           quick trials; not tracked, not part of the analysis
```

## Scripts

What each script does, what it reads and what it writes. The "Reads" column comes from each script's header. The "Writes" column is what the script actually wrote in the clean test run, as listed in `output/run_report.csv`.

| Script | What it does | Reads | Writes |
|---|---|---|---|
| `00_run_all.R` | Installs and checks the exact package versions in `renv.lock`; runs 01–17 in order, each in a fresh R session; reports time and files per step; records software versions; keeps files over 50 MB out of Git | `scripts/`, `renv.lock` | `output/run_report.csv`, `output/run_logs/`, `output/session_info.txt` |
| `01_download_data.R` | Downloads the raw files only if missing, checks their SHA-256 fingerprints, never overwrites; writes the download record | Federal Reserve website (only for missing files) | `data/raw/*` (only if missing); download record in `documentation/data_provenance.md` |
| `02_check_unit.R` | Tests that one raw row is one family in one of five imputed versions, and that `Y1` identifies each row | `data/raw/SCFP2025.csv` | `output/tables/unit_checks.csv` |
| `03_profile_data.R` | Profiles every raw column and lists the problems found (report only) | `data/raw/SCFP2025.csv`, `bulletin.macro.txt`, `unit_checks.csv` | `documentation/data_audit.md` |
| `04_clean_data.R` | Applies the owner's 8 approved cleaning decisions in order: keeps version 1 (21,800 → 4,360 rows), keeps project columns, recodes and labels, adds log balance; stops if a row count is off | `data/raw/SCFP2025.csv`, `bulletin.macro.txt` | `data/processed/scf2025_households.csv`, `documentation/wrangling_log.md` |
| `05_write_codebook.R` | One row per variable, with labels quoted from the data dictionary and computed ranges | processed file, `bulletin.macro.txt` | `documentation/codebook.md` |
| `06_validate.R` | 25 checks: unique IDs, 4,360 rows, values within codebook ranges and categories, row accounting; stops if any fail | processed file, codebook, wrangling log, raw CSV | `output/tables/validation_results.csv` |
| `07_explore.R` | Weighted summary table for each of the 12 EDA sub-questions, hand-check cells, weighted correlation matrix | processed file, codebook | `output/tables/q01_…`–`q12_…csv`, `hand_check_cells.csv`, `correlation_*.csv` (17 files) |
| `08_style_sheet.R` | Checks every category has a label and colour; exports colours for the HTML report; colour-vision check | `scripts/style.R`, processed file | `output/tables/category_colors.csv`, `color_contrast_check.csv`, `output/figures/style_palette.png`, `docs/assets/palette.json`, `palette.css` |
| `09_figures.R` | Report figures 1–6, each with its data table; stops if a number in a title does not match the data | processed file, `style.R`, correlation tables | `output/figures/fig01`–`fig06` (.png, .pdf), `output/tables/fig01`–`fig06_…_data.csv`, `fig04_median_by_degree.csv`, `fig05_mean_age_by_homeownership.csv`, `figure_titles.csv` (titles of figures 1–6) |
| `10_predictor_candidates.R` | Evidence for each candidate predictor of each target, with flags (not known at intake, version of target, pairs above 0.8); fits nothing | processed file, `style.R` | `output/tables/predictor_candidates.csv`, `predictor_candidate_groups.csv`, `predictor_candidate_pairs.csv` |
| `11_regression.R` | Weighted linear regression of `RETQLIQ` (US dollars) on the owner's 7 predictors, all rows; fit, baselines, missing rows, three worked rows | processed file, `style.R` | `data/processed/model_regression.rds`; `output/tables/regression_estimates.csv`, `_equation.txt`, `_fit.csv`, `_baselines.csv`, `_missing_rows.csv`, `_worked_rows.csv`; figures 7–8; their titles in `figure_titles.csv` |
| `12_lpm.R` | Weighted linear probability model of `HRETQLIQ` (1 = yes); predictions not trimmed; share outside 0–1; two-by-two table at 0.5; share correct vs majority guess | processed file, `style.R` | `data/processed/model_lpm.rds`; `output/tables/lpm_estimates.csv`, `_equation.txt`, `_fit.csv`, `_two_by_two.csv`, `_baselines.csv`, `_missing_rows.csv`, `_worked_rows.csv`; figure 9; its title in `figure_titles.csv` |
| `13_scenarios.R` | Both models' predictions for the owner's three intake-form cases; range check of every predictor value; case 2 worked by hand | both `.rds` models, processed file | `output/tables/scenario_predictions.csv`, `scenario_range_check.csv`, `scenario_worked_case2.csv` |
| `14_direction_check.R` | Expected (one-at-a-time) vs fitted direction of every slope; facts behind the reversals | processed file, both `.rds` models | `output/tables/slope_direction_check.csv`, `slope_direction_support.csv` |
| `15_package_record.R` | Reads the scripts to find every package they load or call; compares with `renv.lock`; lists any missing; writes the plain-text version record | `scripts/*.R`, `renv.lock`, `DESCRIPTION` | `documentation/package_versions.txt`, `output/tables/package_record.csv` |
| `16_report_assets.R` | Copies the nine report figures into the LaTeX report folder; writes every number the report quotes as a LaTeX command, each read from a file in `output/tables/` or from the wrangling log; builds the report's tables from the files in `output/tables/`; writes Appendices A–C (codebook, wrangling log, AI-use statement) from the documentation; zips the report for Overleaf | `output/figures/fig01`–`fig09` (.pdf), `output/tables/*.csv`, processed file (variable names only), `documentation/codebook.md`, `documentation/wrangling_log.md`, `documentation/data_provenance.md`, `README.md` | `report/static/figures/`, `report/static/numbers.tex`, `report/static/tables/`, `report/static/appendices/`, `output/tables/key_variables.csv`, `output/tables/source_facts.csv`, `output/report_overleaf.zip` |
| `17_page_data.R` | Builds, from the processed data, exactly the data each view of the interactive page needs (`documentation/interactive_plan.md`) and saves them as one file, and writes the same data, with the report's numbers (`numbers.tex`) and colours (`palette.css`), into the marked data block of the hand-written `docs/index.html` (nothing else in the page is touched); codebook names and labels on every variable and category; no identifiers (row-level views keep only plotted values, shuffled); records each summary and rounding step in the wrangling log; compares one total or average per view with `output/tables/` and stops if any differs | processed file, both `.rds` models, `documentation/codebook.md`, `style.R`, `correlation_built_from.csv`, and for the comparison `correlation_matrix_unrounded.csv`, `fig02`/`fig03`/`fig04`/`fig05`/`fig06` data, `regression_fit.csv`, `lpm_two_by_two.csv`, `q01_no_balance_overall.csv`; `report/static/numbers.tex`, `docs/assets/palette.css` | `docs/data/page_data.json`, `output/tables/page_data_views.csv`, `page_data_check.csv`, section "Data for the interactive page" in `documentation/wrangling_log.md`, the data block in `docs/index.html` |
| `style.R` | Shared labels, colours, theme and caption (not a numbered step; loaded by figure scripts) | — | — |

## Documentation

| Document | Contents |
|---|---|
| [data_provenance.md](documentation/data_provenance.md) | Where the data came from, license, citation, download record |
| [data_audit.md](documentation/data_audit.md) | What the raw data looked like before cleaning |
| [wrangling_log.md](documentation/wrangling_log.md) | One row per cleaning step, with rows before and after |
| [codebook.md](documentation/codebook.md) | One row per variable, and how model variables are coded |
| [eda_plan.md](documentation/eda_plan.md) | Sub-questions, expectations, and the figure that answers each |
| [figure_notes.md](documentation/figure_notes.md) | What each figure shows and the first comparison to make |
| [style_guide.md](documentation/style_guide.md) | Colours, labels and figure conventions |
| [interactive_plan.md](documentation/interactive_plan.md) | Plan for the interactive report |
| [predictive_problem.md](documentation/predictive_problem.md) | Predictive question, predictor choices, expected directions, interpretation |
| [package_versions.txt](documentation/package_versions.txt) | R version and every package version used, how to restore them, and renv.lock word for word |
| [prompt_log.md](documentation/prompt_log.md) | Every request to the AI assistant and what was kept or changed |
| [postmortem.md](documentation/postmortem.md) | Assessment of the AI assistant as a partner |
| [postmortem_evidence.md](documentation/postmortem_evidence.md) | Counts from the prompt log, wrangling log and commits behind the postmortem |
| [assistant_self_assessment.md](documentation/assistant_self_assessment.md) | The assistant's own earlier 1-5 self-assessment |

## AI-use statement

I used Claude Code (Anthropic's Claude, model Claude Opus 5.5), running in the Claude desktop app, as a coding and documentation assistant throughout this project.

- **What the AI did.** It wrote and ran all of the R code in `scripts/`, drafted the documentation files, drew the figures, and checked its own work with scripted checks (25 validation checks, title-number checks in the figure script, and hand-worked predictions that must equal the models' predictions). It also proposed candidate predictors with evidence, drafted the expected-direction sentences (after the models were fitted, as labelled in `predictive_problem.md`) and drafted the interpretation of the model estimates, which I reviewed and adopted.
- **What I decided.** I wrote the problem statements, chose the data set, approved or rejected each cleaning step, chose to weight all results by the survey weight, chose the predictors for both models and the three scenario cases, set the rules for how results are reported (counts beside every statistic, no causal wording, no interpretation in figure titles), and approved every commit and push.
- **How I checked it.** Every number, table and figure comes from a script that anyone can rerun with one command; nothing was typed in by hand. Every request I made and what came back is recorded in [prompt_log.md](documentation/prompt_log.md), and my assessment of the AI as a partner is in [postmortem.md](documentation/postmortem.md).
