# Static report

The static report is written in LaTeX and compiled on Overleaf.

| File | What it is | Made by |
|---|---|---|
| `main.tex` | The report text | written by hand; contains no typed-in numbers |
| `numbers.tex` | One LaTeX command per number the report quotes | `scripts/16_report_assets.R` (do not edit) |
| `figures/` | The nine report figures (PDF) | copied from `output/figures/` by `scripts/16_report_assets.R` |
| `appendix_codebook.tex` | Appendix A: codebook | `scripts/16_report_assets.R`, from `documentation/codebook.md` (do not edit) |
| `appendix_wrangling.tex` | Appendix B: wrangling log | `scripts/16_report_assets.R`, from `documentation/wrangling_log.md` (do not edit) |
| `appendix_ai.tex` | Appendix C: AI-use statement | `scripts/16_report_assets.R`, from the AI-use statement in the project `README.md` (do not edit) |

`main.tex` loads `numbers.tex`, so after any change to the analysis, rerun `scripts/00_run_all.R` and upload the new `numbers.tex`, appendix files and figures to Overleaf. To change an appendix, edit the documentation file it comes from, not the `.tex` file.

**To put it on Overleaf:** sign in at https://www.overleaf.com, click **New Project → Upload Project**, and choose `output/report_overleaf.zip` (made by the same script; all files at the top level). Overleaf opens `main.tex`; the compiler is pdfLaTeX (the default). Click **Recompile**.

Yellow boxes titled "Draft by Claude" hold interpretation, reasons, recommendations and the prescriptive problem statement for the author to rewrite in their own words.

Before submitting, replace the red recording placeholder on the title page (`\RecordingURL` near the top of `main.tex`) with the recording's address.
