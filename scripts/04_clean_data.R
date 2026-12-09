# =============================================================================
# 04_clean_data.R — Apply the owner's approved cleaning plan, in order
#
# Purpose : Turn the raw 2025 SCF Summary Extract into one analysis file with
#           one row per household, applying ONLY the 8 steps the owner decided
#           on (2026-12-09), in their order. Before each step the expected
#           change in rows is stated; if the actual change differs, the script
#           stops and writes nothing.
# Inputs  : data/raw/SCFP2025.csv, data/raw/bulletin.macro.txt (for labels)
# Outputs : data/processed/scf2025_households.csv
#           documentation/wrangling_log.md (whole file rewritten: one row per
#           step, plus the row accounting)
#
# The owner's decisions:
#   1 Keep only version 1 of each family (Y1 ends in 1)          APPROVED
#   2 Keep only the project's columns                             APPROVED
#   3 Drop WILSH (covered by step 2)                              APPROVED
#   4 Recode MARRIED and HOUSECL from 1/2 to 1/0                  APPROVED
#   5 Label EDCL, OCCAT1, AGECL codes from the data dictionary    APPROVED
#   6 Add log(1 + RETQLIQ)                                        APPROVED
#   7 Remove extreme balances or incomes as outliers              REJECTED
#   8 Fill in or drop missing values                              NOT NEEDED
# =============================================================================

library(readr)
library(dplyr)

raw_file  <- "data/raw/SCFP2025.csv"
out_file  <- "data/processed/scf2025_households.csv"
log_file  <- "documentation/wrangling_log.md"
script    <- "04_clean_data.R"

# --- Bookkeeping: every step is recorded, and checked against the plan --------
log_rows <- list()
record <- function(step, done, why, before, after, vars) {
  log_rows[[length(log_rows) + 1]] <<- tibble(
    Step = step, Script = script, `What was done` = done, Why = why,
    `Rows before` = before, `Rows after` = after, `Variables affected` = vars)
  message(sprintf("Step %s: rows before %s, after %s (removed %s)", step,
                  format(before, big.mark = ","), format(after, big.mark = ","),
                  format(before - after, big.mark = ",")))
}
# Stop, without writing anything, if a step changed a different number of rows
# than the plan predicted.
expect_rows <- function(step, actual, predicted) {
  if (actual != predicted) {
    stop(sprintf(paste0("STOPPED at step %s: the plan predicted %s rows after this step, ",
                        "but there are %s. Nothing has been written. Tell the owner."),
                 step, format(predicted, big.mark = ","), format(actual, big.mark = ",")),
         call. = FALSE)
  }
}

# --- Read the raw file (never changed) -------------------------------------------
d <- read_csv(raw_file, guess_max = 30000, show_col_types = FALSE)
raw_rows <- nrow(d)
expect_rows("0 (read)", raw_rows, 21800)
message("Read ", raw_file, ": ", format(raw_rows, big.mark = ","), " rows, ", ncol(d), " columns.")

# --- Step 1: keep only version 1 of each family -----------------------------------
# Y1 = family ID x 10 + version number, so version 1 is where Y1 ends in 1.
# Plan: 21,800 -> 4,360 rows (17,440 removed).
before <- nrow(d)
d <- filter(d, Y1 %% 10 == 1)
expect_rows(1, nrow(d), 4360)
record(1, "Kept only version 1 of each family (rows where Y1 ends in 1); removed versions 2-5.",
       "Owner's statements are about households; one row per household. The report must note that this uses one of the five imputed versions.",
       before, nrow(d), "all (rows)")

# --- Step 2: keep only the project's columns ----------------------------------------
# Plan: rows unchanged; 362 -> 15 columns.
keep <- c("YY1", "Y1", "WGT", "RETQLIQ", "HRETQLIQ", "AGE", "AGECL", "INCOME",
          "INCCAT", "EDCL", "OCCAT1", "MARRIED", "KIDS", "HOUSECL", "NETWORTH")
cols_before <- ncol(d)
before <- nrow(d)
d <- select(d, all_of(keep))
expect_rows(2, nrow(d), 4360)
if (ncol(d) != 15) stop("STOPPED at step 2: expected 15 columns, found ", ncol(d), ". Nothing has been written.", call. = FALSE)
record(2, sprintf("Kept the %d project columns (%s); left out the other %d.",
                  ncol(d), paste(keep, collapse = ", "), cols_before - ncol(d)),
       "Smaller file, easier to check. NETWORTH kept for reference.",
       before, nrow(d), sprintf("%d columns left out", cols_before - ncol(d)))

# --- Step 3: drop WILSH ------------------------------------------------------------
# Plan: already removed by step 2, so no further change.
before <- nrow(d)
if ("WILSH" %in% names(d)) stop("STOPPED at step 3: WILSH is still present after step 2. Nothing has been written.", call. = FALSE)
expect_rows(3, nrow(d), 4360)
record(3, "Confirmed WILSH is not in the file (already left out by step 2); no further change.",
       "WILSH is the letter \"B\" in every row: the dictionary's missing code for 2025.",
       before, nrow(d), "WILSH (already left out)")

# --- Step 4: recode MARRIED and HOUSECL from 1/2 to 1/0 --------------------------------
# Dictionary: MARRIED 1=married/living with partner, 2=neither;
#             HOUSECL 1=owns home, 2=otherwise.  2 becomes 0; 1 stays 1.
before <- nrow(d)
for (v in c("MARRIED", "HOUSECL")) {
  if (!all(d[[v]] %in% c(1, 2))) stop("STOPPED at step 4: ", v, " has values other than 1 and 2. Nothing has been written.", call. = FALSE)
}
n_married_recoded <- sum(d$MARRIED == 2)
n_house_recoded   <- sum(d$HOUSECL == 2)
d <- mutate(d, MARRIED = if_else(MARRIED == 2, 0, MARRIED),
               HOUSECL = if_else(HOUSECL == 2, 0, HOUSECL))
expect_rows(4, nrow(d), 4360)
record(4, sprintf("Recoded 2 to 0 in MARRIED (%s values) and HOUSECL (%s values); 1 unchanged. Now 1 = married/living with partner, 0 = neither; 1 = owns home, 0 = does not.",
                  format(n_married_recoded, big.mark = ","), format(n_house_recoded, big.mark = ",")),
       "Yes/no as 1/0 is needed for the correlation matrix and the regressions.",
       before, nrow(d), "MARRIED, HOUSECL")

# --- Step 5: label EDCL, OCCAT1 and AGECL from the data dictionary ------------------------
# Labels are copied from the dictionary's comments, and the script checks that
# each label's wording really appears in bulletin.macro.txt. Each value becomes
# "code = label", so the code stays visible and the order is kept.
dict_flat <- gsub("\\s+", " ", paste(readLines("data/raw/bulletin.macro.txt", warn = FALSE), collapse = " "))
labels <- list(
  AGECL  = c(`1` = "<35", `2` = "35-44", `3` = "45-54", `4` = "55-64", `5` = "65-74", `6` = ">=75"),
  EDCL   = c(`1` = "no high school diploma/GED", `2` = "high school diploma or GED",
             `3` = "some college or Assoc. degree", `4` = "Bachelors degree or higher"),
  OCCAT1 = c(`1` = "work for someone else", `2` = "self-employed/partnership",
             `3` = "retired/disabled + (student/homemaker/misc. not working and age 65 or older)",
             `4` = "other groups not working (mainly those under 65 and out of the labor force)")
)
# The dictionary writes AGECL as "1:<35" and the others as "1=...".
for (v in names(labels)) {
  sep <- if (v == "AGECL") ":" else "="
  for (code in names(labels[[v]])) {
    if (!grepl(paste0(code, sep, labels[[v]][[code]]), dict_flat, fixed = TRUE)) {
      stop("STOPPED at step 5: label '", code, sep, labels[[v]][[code]],
           "' for ", v, " was not found in the data dictionary. Nothing has been written.", call. = FALSE)
    }
  }
  if (!all(as.character(d[[v]]) %in% names(labels[[v]]))) {
    stop("STOPPED at step 5: ", v, " has a code with no dictionary label. Nothing has been written.", call. = FALSE)
  }
}
before <- nrow(d)
for (v in names(labels)) {
  d[[v]] <- paste0(d[[v]], " = ", labels[[v]][as.character(d[[v]])])
}
expect_rows(5, nrow(d), 4360)
record(5, "Replaced the codes in AGECL, EDCL and OCCAT1 with \"code = label\", using the dictionary's wording (e.g. \"4 = Bachelors degree or higher\").",
       "Readable categories; labels come from bulletin.macro.txt, not guessed (the script checks each label against the file).",
       before, nrow(d), "AGECL, EDCL, OCCAT1")

# --- Step 6: add log(1 + RETQLIQ) ------------------------------------------------------
# log1p(x) = natural log of (1 + x), so a $0 balance gives 0 instead of an error.
before <- nrow(d)
if (any(d$RETQLIQ < 0)) stop("STOPPED at step 6: RETQLIQ has negative values. Nothing has been written.", call. = FALSE)
d <- mutate(d, RETQLIQ_LOG1P = log1p(RETQLIQ))
expect_rows(6, nrow(d), 4360)
ret_median <- median(d$RETQLIQ); ret_mean <- mean(d$RETQLIQ)
record(6, "Added RETQLIQ_LOG1P = natural log of (1 + RETQLIQ).",
       sprintf("Balances are extremely lopsided: in this file (version 1, unweighted) median $%s, mean $%s. For charts and the regression.",
               format(round(ret_median), big.mark = ","), format(round(ret_mean), big.mark = ",")),
       before, nrow(d), "RETQLIQ_LOG1P (new)")

# --- Step 7: outlier removal: REJECTED by the owner -----------------------------------------
before <- nrow(d)
record(7, "Not done: no extreme balances or incomes removed.",
       "Rejected by the owner: they are real households, not errors; the survey intentionally samples wealthy families. Handled later with medians and log scales.",
       before, nrow(d), "none")

# --- Step 8: missing values: NOT NEEDED (checked) -----------------------------------------------
before <- nrow(d)
n_missing <- sum(is.na(d))
if (n_missing != 0) stop("STOPPED at step 8: the plan expected no missing values, but found ", n_missing, ". Nothing has been written.", call. = FALSE)
record(8, "Not done: checked that the file has no missing values (0 found).",
       "Not needed: the owner's decision, confirmed by this check.",
       before, nrow(d), "none")

# --- Final checks (they change nothing) --------------------------------------------------
final_checks <- c(
  "4,360 rows"                        = nrow(d) == 4360,
  "YY1 unique (one row per household)" = !anyDuplicated(d$YY1),
  "every Y1 ends in 1"                = all(d$Y1 %% 10 == 1),
  "Y1 = YY1 x 10 + 1"                 = all(d$Y1 == d$YY1 * 10 + 1),
  "no missing values"                 = !anyNA(d),
  "MARRIED only 0/1"                  = all(d$MARRIED %in% c(0, 1)),
  "HOUSECL only 0/1"                  = all(d$HOUSECL %in% c(0, 1)),
  "16 columns"                        = ncol(d) == 16
)
if (!all(final_checks)) {
  stop("STOPPED: final check failed: ", paste(names(final_checks)[!final_checks], collapse = "; "),
       ". Nothing has been written.", call. = FALSE)
}

# --- Row accounting: raw rows - rows removed at each step = processed rows ------------------
steps <- bind_rows(log_rows)
removed <- steps$`Rows before` - steps$`Rows after`
accounting_ok <- raw_rows - sum(removed) == nrow(d)
if (!accounting_ok) stop("STOPPED: row accounting does not add up. Nothing has been written.", call. = FALSE)
fmtn <- function(x) format(x, big.mark = ",", trim = TRUE)
accounting <- c(
  sprintf("Rows in the raw file: %s", fmtn(raw_rows)),
  sprintf("  minus step %s: %s", steps$Step, fmtn(removed)),
  sprintf("= rows in the processed file: %s (check: %s - %s = %s)",
          fmtn(nrow(d)), fmtn(raw_rows), fmtn(sum(removed)), fmtn(raw_rows - sum(removed))))
message(paste(accounting, collapse = "\n"))

# --- Write the outputs (only reached if every check passed) -----------------------------------
write_csv(d, out_file)

md_cell <- function(x) gsub("\\|", "\\\\|", as.character(x))
log_md <- c(
  "# Wrangling Log",
  "",
  "*Written automatically by `scripts/04_clean_data.R`; do not edit by hand. One row per step of the owner's approved cleaning plan, in order. The raw file in `data/raw/` is never changed.*",
  "",
  "| Step | Script | What was done | Why | Rows before | Rows after | Variables affected |",
  "|---|---|---|---|---|---|---|",
  sprintf("| %s | %s | %s | %s | %s | %s | %s |", steps$Step, steps$Script,
          md_cell(steps$`What was done`), md_cell(steps$Why),
          fmtn(steps$`Rows before`), fmtn(steps$`Rows after`), md_cell(steps$`Variables affected`)),
  "",
  "## Row accounting",
  "",
  "```",
  accounting,
  "```",
  "",
  sprintf("Output: `%s`, %s rows × %d columns.", out_file, fmtn(nrow(d)), ncol(d)),
  "",
  "**Weights note.** WGT is the full survey weight divided by 5 (so that the five versions together add up). With only version 1 kept, weighted percentages and medians are unaffected, but weighted *totals* (e.g. number of households) are one fifth of the true figure; multiply WGT by 5 for totals."
)
writeLines(log_md, log_file)
message("Wrote ", out_file, " (", fmtn(nrow(d)), " rows, ", ncol(d), " columns) and ", log_file, ".")
