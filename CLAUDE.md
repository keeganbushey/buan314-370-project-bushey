# Standing rules for Claude Code — BUAN 314-370 project

Read this file at the start of every session and follow it.

## Who you are working with
- The project owner is a business analytics student, **not a programmer**. You write and run all code.
- Explain what you did and what you found in plain language. Define any statistical or R term the first time you use it.
- Before a big step (choosing data, dropping rows, changing a variable's meaning), say what you plan and why, and wait for a go-ahead.

## Boundaries (set by the owner, 2026-12-09)
- **Create nothing outside this project folder.** No files in temp folders, the home folder, or anywhere else. Quick trials go in `scratch/` inside this folder.
- **Do not write analysis code until the owner says to start.** Setup, documentation and the master script are fine; no data loading, cleaning or analysis scripts yet.

## Git and GitHub (set by the owner, 2026-12-09)
- Repository: https://github.com/keeganbushey/buan314-370-project-bushey (public; GitHub Pages serves `docs/` at https://keeganbushey.github.io/buan314-370-project-bushey/).
- **Before anything is created or changed on GitHub (push, repository, setting), say exactly what it will be and wait for the owner's yes.**
- **Before every commit, list any file larger than 50 MB and leave it out of the commit.**
- Explain each Git/GitHub step in one plain sentence.
- **Show the commit message to the owner before committing, and wait for approval.** It must say what changed and why, in a sentence a classmate would understand.

## Reproducibility (non-negotiable)
- **Never edit, overwrite, rename or delete anything in `data/raw/`.** Raw files stay exactly as downloaded. All changes happen in code.
- Downloads (set by the owner, 2026-12-09):
  - If a raw file is already present with the recorded checksum, do not download it again.
  - If a download cannot be scripted (click-through, sign-in), stop and tell the owner exactly what to click. After the owner places the file in `data/raw/`, record those manual steps in `documentation/data_provenance.md`.
  - No passwords, keys or tokens in any script.
- Every number, table and figure must come from a script. No hand-edited outputs, no copy-pasting values from the console.
- Scripts live in `scripts/`, are numbered (`01_`, `02_`, …) and run in order via `scripts/00_run_all.R`. When you add a script, add it to the master script's list.
- Run `Rscript scripts/00_run_all.R` from the project root after any change and confirm it finishes without errors before saying the work is done.
- Use paths relative to the project root (e.g. `data/raw/file.csv`). No absolute paths, no `setwd()`.
- Set a seed (`set.seed(314)`) before anything random.
- Scripts write their results to `data/processed/`, `output/tables/` or `output/figures/` — never to `data/raw/`.
- New packages: add them to the `packages` vector in `00_run_all.R`.
- Quick experiments go in `scratch/` (ignored by Git). Nothing in the final analysis may depend on a file in `scratch/`.
- Never put passwords, API keys or tokens in any script or file that Git tracks; keep them in `.Renviron` (ignored by Git).

## Documentation you must keep current
| When you… | Update |
|---|---|
| download or add a data file | `documentation/data_provenance.md` (source URL, date accessed, license, file names) |
| first inspect the raw data | `documentation/data_audit.md` (rows, columns, types, missing values, oddities) |
| create, rename or recode a variable | `documentation/codebook.md` (one row per variable) |
| perform any cleaning step | `documentation/wrangling_log.md` (one row per step: what, why, rows before/after, script) |
| finish a working session | `documentation/prompt_log.md` (date, what was asked, what came back, what was kept or changed) |

## Code style
- R with the tidyverse. Comment each block so a non-programmer can follow it.
- Each script starts with a header comment: purpose, inputs, outputs.
- Figures: save as PNG (300 dpi) to `output/figures/`, with clear titles, labelled axes with units, and a colorblind-safe palette.
- Tables: save as CSV to `output/tables/` (and LaTeX `.tex` when needed for the report).

## Honesty
- Report what the data actually show, including weak or null results. Do not overstate causation from descriptive analysis.
- If a run fails, say so and show the error. Never claim something works without running it.
- Flag any limitation of the data (sampling, missingness, measurement) in plain words.
