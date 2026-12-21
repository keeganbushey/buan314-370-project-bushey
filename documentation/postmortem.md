# Postmortem

*Drafted by Claude (the AI assistant) from the project record at the owner's request on 2026-12-20: the ratings, the evidence and the six answers. Owner to confirm or rewrite before submission. References read [#row date]: the row in `documentation/prompt_log.md` and the date in that row. Counts come from `documentation/postmortem_evidence.md`.*

## 1. Task table

Each task was rated first, before searching the record; the evidence was found afterwards. Where it did not support the first rating, the rating was changed (see the note under the table).

| Task | Rating | Evidence | What I had to supply or catch |
|---|---|---|---|
| Brainstorming research questions | Left more to be desired | I asked for the "What I expect" column to be filled in and, when told it was mine to do, replied "you choose" [#24 2026-12-17]. The assistant wrote all twelve expectations itself before any analysis. Next, I had them relabelled "Owner's draft" [#25 2026-12-17], so predictions meant to be mine were written by the assistant. | The rule that every sub-question must quote the problem statement [#23 2026-12-17]; owning (and being accountable for) the expectations. |
| Refining the problem statements | No record: not rated | The prompt log, wrangling log and commit history contain no request about refining the statements; they appear only as inputs I gave [#38 2026-12-17, #57 2026-12-19]. | The statements themselves. |
| Searching for data | No record: not rated | The first data request [#10 2026-12-09] already names the 2025 SCF Summary Extract; `proposal.md` (candidates and viability scorecard) was never filled in. | The choice of dataset. |
| Checking data viability | Strong partner | I asked for the unit of observation to be stated and checked [#14 2026-12-09]. `02_check_unit.R` ran 8 checks, all passing (21,800 rows = 4,360 families × 5 versions). The audit that followed [#15 2026-12-09] profiled all 362 columns and listed 13 problem checks, fixing nothing as I asked. | "Report only, fix nothing, drop nothing" [#15]; the row count against the publisher's 21,800 [#12 2026-12-09]. |
| Collecting data and recording provenance | Useful with supervision | I asked for every provenance field to be backed by a quote from the publisher [#11 2026-12-09]. Five items came back UNVERIFIED and the row-count checkpoint was unmet. Only after I said "Fix all problems so the course checkpoints are met" [#13 2026-12-09] were all five settled from the publisher's documents. | Pushing for the search to be finished; the download-only-if-missing and checksum rules [#10 2026-12-09]. |
| Cleaning and preprocessing | Strong partner | I asked for a numbered plan with "keep the row, mark missing" beside "drop the row" and a "My decision" column [#16 2026-12-09]. I decided 8 steps; the script carried out exactly those, and every step matched its predicted row count: 21,800 − 17,440 = 4,360 [#17 2026-12-09]. | Every cleaning decision, including keeping the extreme households (wrangling log, step 7); the rule that the script stops if a count differs from the plan. |
| Building the codebook | Useful with supervision | I asked for a validation script that never adjusts a failing test [#19 2026-12-09]. It returned "25 tests, 24 pass, 1 FAIL": WGT's maximum exceeded the codebook's, because the codebook script had rounded it down. I chose to fix the codebook's rounding, not the test [#20 2026-12-09]; then 25 of 25 passed. | Choosing the fix; the three labels the codebook left UNDOCUMENTED [#21 2026-12-09]. |
| Exploratory analysis | Strong partner | I asked to compare the correlations with an earlier matrix [#29 2026-12-17]. The assistant reported that no earlier matrix exists anywhere in the project and asked how to proceed, instead of producing one. | The counts beside every statistic and the flag for groups under 30 rows [#27 2026-12-17]; the hand recomputation of two cells. |
| Prototyping the visualizations | Useful with supervision | The education figure was drawn with unweighted shares so its bars matched the numbers in my title, while the tables were weighted [#31 2026-12-17]. After "fix all things" [#36 2026-12-17] the weighting was still open; I asked which weighting fits the assignment, and the figures were redrawn weighted [#37 2026-12-17]. | Noticing the weighting question; the finding sentences used as titles. |
| The interactive HTML report | Useful with supervision | I asked for "one hand-written HTML file" [#66 2026-12-20]. What came back was a template filled by an R script. I ruled that out ("no page generator, template") [#68 2026-12-20] and it was moved to scratch/. Later, when I called the page complete, the assistant pointed out 10 placeholders were still empty [#71 2026-12-20]. | Hand-written, one file, nothing from the web; the decision on the three figure requests that did not match the data [#69 2026-12-20]. |
| Regression models | Left more to be desired | I asked for the two models [#38 2026-12-17]. The assistant chose the predictors and fitted both models and three scenarios before I had chosen. I asked for candidates with evidence and said the choice was mine [#39 2026-12-17]; the scripts were renumbered and both models refitted on my predictors [#40–#42 2026-12-17]. | The predictors for both models; the scenarios; my interpretation of each slope [#46 2026-12-19]. |
| Version control and GitHub | Useful with supervision | I asked to check the logs against the day's work and fix gaps [#9 2026-12-09]. The assistant found the prompt log was missing rows 8–9, which it had been responsible for keeping. Two early commits (c072a08, acde26b, both 2026-12-09) carry a "Co-Authored-By: Claude" line; no later commit does. | The rules to ask before every GitHub change and to show each commit message [#7 2026-12-09]; removing the co-author line. |
| The replication package | Strong partner | I asked for proof that the GitHub repository reproduces the results by itself [#54 2026-12-19]. A fresh download matched 70 of 71 outputs and showed my latest work, including the package lock, had never been pushed. I said push and retest; the retest matched every output. | Asking for the stranger's test; exact package versions [#52, #53 2026-12-19]; on day one, the rule "create nothing outside this folder", after the assistant had made a copy in a temporary folder [#3 2026-12-09]. |
| The static report in LaTeX | Left more to be desired | I set the rules "use my sentences as written … type no number by hand" [#59 2026-12-19]. The check that followed found one of my sentences edited and 45 numbers still typed into the text. A later audit found "4.3 times the median" against 4.35 in the source table [#63 2026-12-20]. | Restating the rules; asking for every number to be traced [#60 2026-12-19]; compiling on Overleaf; writing the five interpretation sections myself [#64 2026-12-20]. |
| Preparing the presentation | No record: not rated | `presentation/README.md` still has empty slots for slides and recording. | — |

**Ratings changed after looking for evidence**

- **Version control and GitHub:** first rated *strong partner*. The record holds no moment where the assistant did better than asked, and two of my catches (the missing log rows, the co-author line). Changed to *useful with supervision*.
- **The static report in LaTeX:** first rated *useful with supervision*. It has the most errors I caught of any task (4), including a broken explicit rule. Changed to *left more to be desired*. The final report passed every number check, but only because I asked for them.
- **Exploratory analysis:** kept at *strong partner*, though I restated requirements twice [#27, #29]. These added requirements; neither corrected a mistake.
- **Three tasks without any record** are not rated rather than given a rating with nothing behind it.

## 2. Six short answers

**1. Where was the assistant the strongest partner, and what about that task made it so?**

Cleaning and the replication package. In both, I gave it a test that could fail and kept the decisions for myself. For cleaning, I asked for a plan with "keep the row, mark missing" next to every "drop the row" and a column for my decision [#16]. The script then had to stop if any count differed from the plan, and every step matched [#17]. For replication, it downloaded my repository fresh, the way a stranger would, and found that my latest work and the package lock had never been pushed [#54]; after one push, every output matched. Those two tasks had something in common: the right answer could be checked by a rule, and no judgment was left for the assistant to make on my behalf. When both are true, it is fast and careful, and it reports failures instead of hiding them, as it did with the 70 of 71 outputs that matched on the first try.

**2. Where did it leave the most to be desired, and what did that cost you?**

The regression models. I asked for two models [#38], and the assistant chose the predictors and fitted both models and three scenarios before I had chosen anything. I had to ask for a list of candidates with evidence and say plainly that the choice was mine [#39]. That led to four prompts of renumbering scripts, removing the probability model and refitting both models on my predictors [#39–#42]. The cost was time and a wrong turn: for four prompts, the project's model results rested on predictors I had not picked. It never reached the report, but only because I stopped it. The same pattern, the assistant filling in a decision that was mine, also happened with my expectations in the EDA plan [#24].

**3. Describe one mistake by the assistant that you caught, and how you caught it. Then describe one you nearly missed.**

Caught: after I wrote the rule "type no number by hand" into my request [#59], the assistant's check showed it had still typed 45 numbers into the report and had edited one of my sentences. I caught it by stating the rule outright and asking for the printed text to be compared with my draft.

Nearly missed: the report said the average balance was "4.3 times the median" while the source table said 4.35, which rounds to 4.4 [#63]. It sat in a finished draft until I asked for every number to be traced to a file. The true ratio, 4.349, does round to 4.3, so the table was wrong, not the report; without the audit, nobody would have known which one to trust.

**4. Show one prompt from early in the project and one from late, for similar tasks. What changed in how you ask?**

Early, for a data script [#10]: "Download the 2025 SCF Summary Extract and its data dictionary; write the first numbered script that downloads only when files are missing, never edits raw files, and records addresses, times, sizes, checksums, rows and columns."

Late, for a data script [#67]: "Write a numbered R script that builds from the processed data exactly the data each view of the page needs … no identifiers; record summaries, samples and rounding in the wrangling log … for each view show one total or average next to the same number in output/tables."

Early, I said what to do. Late, I also said what to leave out and how the result would prove itself: a number I could hold against one I already trusted. I learned to build the check into the request instead of asking for it afterwards, and to say "report only; fix nothing" when I wanted to see a problem before anything changed.

**5. Which part of this project could you now do without an assistant? Which part could you not?**

I could do the decisions without it: choosing what to clean and what to keep, which predictors to use, how to read each slope, and checking a number against its table by hand, as I did for two cells in a spreadsheet [#27]. I could also write the rules that kept the project honest; the boundaries in CLAUDE.md are marked as set by me. I could not write the R scripts, the package lock, the hand-drawn charts in the web page or the LaTeX build myself; I did not write a line of code in this project, so the parts that are code are the parts I would still need help with.

**6. In three sentences, what would you tell a student starting this project next term?**

Write your rules down on the first day, because several of mine (nothing outside the folder [#3], no typed numbers [#59]) came only after the assistant had already broken them. Make your own decisions before you ask for code: the expectations, the cleaning steps and the predictors should exist before the assistant sees the task. Ask for a check that can fail with every request, because the mistake I nearly missed was the one nobody had asked to verify.

## 3. For the end of the presentation (draft for the owner to choose)

- **Strong partner:** the replication package. A fresh download found that my latest work was never pushed, and after one push every output matched [#54].
- **Left more to be desired:** the regression models. The assistant chose my predictors and fitted the models before I had decided [#38, #39].
- **What I would do differently:** decide before I delegate. I would choose the predictors, write my expectations and set my rules before the first request, instead of correcting the assistant afterwards.
