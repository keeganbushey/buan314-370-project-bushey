# Prompt Log

| # | Date | What I asked | What came back | What I kept, changed or rejected, and why |
|---|---|---|---|---|
| 1 | 2026-12-09 | Set up the project folder layout for a reproducible R EDA. | All folders, README, CLAUDE.md standing rules, documentation templates, and a master script (`scripts/00_run_all.R`) that ran without errors. | |
| 2 | 2026-12-09 | README with title, name and link placeholders; Git ignore file (temp files, scratch folder, OS clutter, secrets, files over 50 MB); each documentation file as a title plus an empty table. | Rewrote README and documentation files; added `scratch/` and `.gitignore`; the master script now lists any file over 50 MB in `.gitignore`, since Git cannot filter by size. Tested both. | |
| 3 | 2026-12-09 | Create nothing outside this folder; no analysis code yet. | Deleted a test copy Claude had made in a temporary folder; added both rules to CLAUDE.md. | |
| 4 | 2026-12-09 | Show the folder tree and the documentation headings. | Tree and column headings listed. | |
| 5 | 2026-12-09 | Put the folder under Git, make the first commit, create a public GitHub repository and push, walking me through sign-in. | Repository created; first commit pushed after signing Git in with a personal access token (first paste failed because the clipboard did not hold the token; regenerated and retried). Commits use the GitHub no-reply email. | |
| 6 | 2026-12-09 | Turn on GitHub Pages. | Pages publishes `docs/` from `main` at https://keeganbushey.github.io/buan314-370-project-bushey/; confirmed it loads. | |
| 7 | 2026-12-09 | Say what will be created on GitHub and wait for my yes; list and leave out files over 50 MB before committing; explain each step plainly. | Rules added to CLAUDE.md; README link filled in; committed and pushed after approval. Confirmed GitHub and the computer hold the same commit. | |
| 8 | 2026-12-09 | Finishing for today: commit the working tree changes, then push. | Filled in this prompt log (rows 1-7), checked for files over 50 MB (none), committed and pushed; GitHub matched the computer. | |
| 9 | 2026-12-09 | List every file changed since the last commit; check the wrangling log, codebook and prompt log against today's work, fix gaps, then commit and push. | No files had changed since the last commit. Wrangling log and codebook correctly stay empty (no data downloaded or cleaned yet). Prompt log was missing rows 8-9; added them, then committed and pushed. | |
