# buan314-370-project-bushey

**Author:** [First name] Bushey
**Course:** BUAN 314-370, Descriptive Analytics

A fully reproducible exploratory data analysis (EDA) in R. Every number, table and figure is produced by the scripts in `scripts/`, starting from the untouched files in `data/raw/`.

> *Research question and dataset: to be added once the proposal is approved (see [documentation/proposal.md](documentation/proposal.md)).*

## Reports and video

| Deliverable | Link |
|---|---|
| Static report (PDF) | [LINK TO PDF REPORT] |
| Static report (Overleaf project) | [LINK TO OVERLEAF PROJECT] |
| Interactive report (GitHub Pages) | https://keeganbushey.github.io/buan314-370-project-bushey/ |
| Presentation slides | [LINK TO SLIDES] |
| Video recording | [LINK TO VIDEO] |

## Documentation

| Document | Contents |
|---|---|
| [proposal.md](documentation/proposal.md) | Three problem statements and the viability scorecard |
| [data_provenance.md](documentation/data_provenance.md) | Where the data came from |
| [data_audit.md](documentation/data_audit.md) | What the raw data looked like before cleaning |
| [codebook.md](documentation/codebook.md) | One row per variable |
| [wrangling_log.md](documentation/wrangling_log.md) | One row per cleaning step |
| [prompt_log.md](documentation/prompt_log.md) | What was asked of the AI assistant and what came back |
| [postmortem.md](documentation/postmortem.md) | Assessment of the AI assistant as a partner |

## How to run it

1. Install R (version 4.3 or newer; developed on R 4.6.1).
2. Open a terminal in this folder (the one containing this README).
3. Run:

   ```bash
   Rscript scripts/00_run_all.R
   ```

The master script installs any missing R packages, runs every numbered script in `scripts/` in order, writes results to `data/processed/`, `output/tables/` and `output/figures/`, and records the software versions in `output/session_info.txt`.

## Folder layout

```
buan314-370-project-bushey/
├── README.md            this file
├── CLAUDE.md            standing rules for the AI assistant
├── .gitignore           files Git should never track
├── data/
│   ├── raw/             files exactly as downloaded; never edited
│   └── processed/       analysis-ready files written by the scripts
├── documentation/       proposal, provenance, audit, codebook, logs, postmortem
├── scripts/             numbered R scripts, run in order by 00_run_all.R
├── output/
│   ├── tables/          summary tables
│   └── figures/         figures for the reports
├── report/static/       LaTeX source for Overleaf, and the compiled PDF
├── presentation/        slides and the link to the recording
├── docs/index.html      interactive report (served by GitHub Pages)
└── scratch/             quick trials; ignored by Git, not part of the analysis
```
