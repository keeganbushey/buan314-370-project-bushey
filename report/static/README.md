# Static report

The static report is written in LaTeX and compiled on Overleaf.

| File or folder | What it is | Made by |
|---|---|---|
| `main.tex` | Layout: title page, order of sections, bibliography, appendices | written by hand; contains no text of the sections and no numbers |
| `sections/` | The report text, one file per section (`00_executive_summary.tex` to `08_next_steps.tex`) | written by hand; contains no typed-in numbers |
| `numbers.tex` | One LaTeX command per number the text quotes | `scripts/16_report_assets.R` (do not edit) |
| `tables/` | The four tables in the body, each built from a file in `output/tables/` | `scripts/16_report_assets.R` (do not edit) |
| `appendices/` | Appendix A codebook, B wrangling log, C AI-use statement | `scripts/16_report_assets.R`, from `documentation/codebook.md`, `documentation/wrangling_log.md` and the AI-use statement in the project `README.md` (do not edit) |
| `figures/` | The nine report figures (PDF) | copied from `output/figures/` by `scripts/16_report_assets.R` |
| `references.bib` | Bibliography, including the data citation | written by hand, from `documentation/data_provenance.md` |

After any change to the analysis, rerun `scripts/00_run_all.R` and upload the new files. To change a table or appendix, change the analysis or the documentation file it comes from, not the `.tex` file.

Figure numbers in the report follow the order the figures appear, so they differ from the file names (for example `fig01_correlation_heatmap.pdf` is Figure 6).

**To put it on Overleaf:** sign in at https://www.overleaf.com, click **New Project → Upload Project**, and choose `output/report_overleaf.zip` (made by the same script; it keeps the folders above). Overleaf opens `main.tex`; the compiler is pdfLaTeX (the default), and it runs BibTeX for the references by itself. Click **Recompile**.

Lines starting `% CLAUDE COMMENT` in `sections/` mark sentences Claude found unclear; they are not printed and the sentences are unchanged.

The executive summary, the prescriptive statement, the reasons for the predictors, the discussion and the data the prescriptive question needs are in the author's own words (written 2026-12-20).

Before submitting, replace the red recording placeholder on the title page (`\RecordingURL` near the top of `main.tex`) with the recording's address.
