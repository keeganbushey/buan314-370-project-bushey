# =============================================================================
# 05_write_codebook.R — Write the codebook for the processed data
#
# Purpose : One row per column of the processed file. Labels are quoted from
#           the publisher's data dictionary, with the line where each quote and
#           each defining line of code is found (the script searches the file;
#           no line number is typed by hand). Where the dictionary is silent,
#           the row says UNDOCUMENTED and the label is left blank for the owner.
#           Types, ranges, observed values and missing shares are computed
#           from the processed file. Two checks follow: codebook rows =
#           columns in the file, and observed values vs. the stated range.
#           Changes no data.
# Inputs  : data/processed/scf2025_households.csv,
#           data/raw/bulletin.macro.txt (the data dictionary)
# Outputs : documentation/codebook.md (whole file rewritten)
# =============================================================================

library(readr)
library(dplyr)

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)
dict_raw <- readLines("data/raw/bulletin.macro.txt", warn = FALSE)

# --- 1. Helpers for searching the dictionary -----------------------------------------
# For matching quotes that run over several lines: drop the comment star at
# the start of each line and squeeze all spacing to single spaces.
flat <- function(lines) gsub("\\s+", " ", paste(sub("^\\s*\\*", "", lines), collapse = " "))
dict_flat <- flat(dict_raw)

# Line number of the first line containing `text` (exact text), optionally only
# after the first line containing `after`. Stops if not found.
find_line <- function(text, after = NULL) {
  start <- 1
  if (!is.null(after)) {
    a <- which(grepl(after, dict_raw, fixed = TRUE))
    if (length(a) == 0) stop("Dictionary anchor not found: ", after, call. = FALSE)
    start <- a[1]
  }
  hits <- which(grepl(text, dict_raw, fixed = TRUE))
  hits <- hits[hits >= start]
  if (length(hits) == 0) stop("Text not found in the dictionary: ", text, call. = FALSE)
  hits[1]
}
# Check a (possibly multi-line) quote really is in the dictionary.
check_quote <- function(q) {
  if (!grepl(q, dict_flat, fixed = TRUE)) stop("Quote not found in the dictionary: ", q, call. = FALSE)
  q
}

# --- 2. What the dictionary says about each column ------------------------------------
# quote  : the dictionary's own words used as the label (NA = dictionary silent)
# anchor : start of that quote on one line, used to find its line number
# code   : the dictionary line that defines the column
# after  : for columns defined differently in different survey years, a line
#          that only occurs in the branch used for 2025, so the right
#          occurrence is cited
# units  : units, with where they come from
# stated : the allowed values or range the codebook states, and its source;
#          rule is the test applied to the observed values (NULL = none stated)
# raw    : raw column(s); transform : what this project did; notes
branch2010 <- "CURRPEN=MAX(0,X6462)+MAX(0,X6467)+MAX(0,X6472)+MAX(0,X6477)+MAX(0,X6957);"
labs_agecl  <- c("1 = <35", "2 = 35-44", "3 = 45-54", "4 = 55-64", "5 = 65-74", "6 = >=75")
labs_edcl   <- c("1 = no high school diploma/GED", "2 = high school diploma or GED",
                 "3 = some college or Assoc. degree", "4 = Bachelors degree or higher")
labs_occat1 <- c("1 = work for someone else", "2 = self-employed/partnership",
                 "3 = retired/disabled + (student/homemaker/misc. not working and age 65 or older)",
                 "4 = other groups not working (mainly those under 65 and out of the labor force)")
dollars <- "US dollars, 2025 dollars (not stated in the dictionary; publisher's landing page, see data_provenance.md section 7)"
step1 <- "Rows: version 1 of each family kept (04_clean_data.R step 1); values unchanged"

meta <- list(
  YY1 = list(quote = NA, code = "%LET IID=YY1;",
    owner_label = "random identification number for the family",
    owner_source = "publisher's codebook, quoted in data_provenance.md",
    owner_evidence = "each case included in the public version of the data set has been given a random identification number (YY1).",
    units = "none (identifier)",
    stated = "not stated", rule = NULL, raw = "YY1", transform = step1,
    notes = "The dictionary only names YY1 as the family ID (IID) and gives no description. The publisher's codebook calls it a random identification number (see data_provenance.md). Unique in the processed file: one row per household."),
  Y1 = list(quote = NA, code = "%LET ID=Y1;",
    owner_label = "case ID number times 10, plus the number of the implicate",
    owner_source = "publisher's codebook, quoted in data_provenance.md",
    owner_evidence = "The record ID numbers (X1 and Y1) correspond to the case ID number times 10, plus the number of the implicate",
    units = "none (identifier)",
    stated = "project rule: Y1 = YY1 × 10 + 1 (04_clean_data.R step 1)", rule = function(x) all(x == d$YY1 * 10 + 1),
    raw = "Y1", transform = step1,
    notes = "The dictionary only names Y1 as the row ID (ID) and gives no description. The publisher's codebook says Y1 = case ID × 10 + implicate number; only implicate 1 is kept, so every Y1 ends in 1."),
  WGT = list(quote = "divide weight by 5 so totals estimated on the 5 implicates jointly are correct;",
    anchor = "divide weight by 5", code = "WGT=X42001/5;",
    units = "UNDOCUMENTED in the dictionary (households represented; see notes)",
    stated = "not stated", rule = NULL, raw = "WGT (from X42001)", transform = step1,
    notes = "With only implicate 1 kept, use WGT as is for weighted percentages and medians; multiply by 5 for totals such as numbers of households."),
  RETQLIQ = list(quote = "total quasi-liquid: sum of IRAs, thrift accounts, and future pensions; this version includes currently received benefits;",
    anchor = "total quasi-liquid", after = branch2010, code = "RETQLIQ=IRAKH+THRIFT+FUTPEN+CURRPEN;",
    units = dollars, stated = "not stated", rule = NULL,
    raw = "RETQLIQ (= IRAKH + THRIFT + FUTPEN + CURRPEN)", transform = step1,
    notes = "Cited from the dictionary branch for survey years 2010 and later. Very lopsided: see RETQLIQ_LOG1P."),
  HRETQLIQ = list(quote = "have quasi-liquid assets: 1=yes, 0=no;",
    anchor = "have quasi-liquid assets", after = branch2010, code = "HRETQLIQ=(RETQLIQ>0);",
    units = "none (yes/no)", stated = "0 or 1 (dictionary: 1=yes, 0=no)", rule = function(x) all(x %in% c(0, 1)),
    raw = "HRETQLIQ", transform = step1,
    notes = "1 means a balance above $0, not merely holding an account; a household whose only pension pays a set amount, with no account balance, counts as 0."),
  AGE = list(quote = "age of the reference person",
    anchor = "age of the reference person", code = "AGE=X14;",
    units = "years (UNDOCUMENTED: the dictionary says only \"age\")", stated = "not stated", rule = NULL,
    raw = "AGE (from X14)", transform = step1,
    notes = "Age of the reference person (household head), not of every member."),
  AGECL = list(quote = "age of the reference person, and categorical variable: 1:<35, 2:35-44, 3:45-54, 4:55-64, 5:65-74, 6:>=75;",
    anchor = "age of the reference person", code = "AGECL=1+(AGE GE 35)",
    units = "none (category)", stated = paste("one of:", paste(labs_agecl, collapse = "; ")),
    rule = function(x) all(x %in% labs_agecl), raw = "AGECL",
    transform = "Code replaced by \"code = label\" using the dictionary's wording (04_clean_data.R step 5); rows as step 1",
    notes = "Stored as text, ordered by its leading code."),
  INCOME = list(quote = "HH income in previous calendar year;",
    anchor = "HH income in previous calendar year", code = "INCOME=MAX(0,X5729);",
    units = paste0(dollars, "; refers to 2024"),
    stated = "≥ 0 (dictionary: INCOME=MAX(0,X5729), then pension withdrawals added as sums of MAX(0,…) terms)",
    rule = function(x) all(x >= 0), raw = "INCOME (from X5729, plus PENACCTWD)", transform = step1,
    notes = "A reported loss becomes 0 (see data_audit.md)."),
  INCCAT = list(quote = "compute net worth and income quantiles and merge with main dataset;",
    anchor = "compute net worth and income quantiles", code = "%PCTL(VAR=INCOME,PPOINTS=0 20 40 60 80 90,TAG=INC);",
    units = "none (category)", stated = "1 to 6 (six percentile points in the %PCTL call: 0 20 40 60 80 90)",
    rule = function(x) all(x %in% 1:6), raw = "INCCAT", transform = step1,
    notes = "The dictionary gives no label for each code; from the %PCTL call, codes 1-6 are weighted income percentile bands starting at the 0th, 20th, 40th, 60th, 80th and 90th percentiles. Bands were set on all five implicates before step 1, so shares in this file may not be exactly 20/20/20/20/10/10%. Kept as numeric codes (not labelled in the approved plan)."),
  EDCL = list(quote = "education of the reference person, and categorical variable: 1=no high school diploma/GED, 2=high school diploma or GED, 3=some college or Assoc. degree, 4=Bachelors degree or higher;",
    anchor = "education of the reference person, and categorical variable", code = "IF (EDUC GE 12 AND EDUC LE 15) THEN EDCL=4;",
    units = "none (category)", stated = paste("one of:", paste(labs_edcl, collapse = "; ")),
    rule = function(x) all(x %in% labs_edcl), raw = "EDCL (from EDUC = X5931, and X5932)",
    transform = "Code replaced by \"code = label\" (04_clean_data.R step 5); rows as step 1",
    notes = "Cited code line is from the branch for survey years 2016 and later."),
  OCCAT1 = list(quote = "work status categories for reference person: 1=work for someone else, 2=self-employed/partnership, 3=retired/disabled + (student/homemaker/misc. not working and age 65 or older), 4=other groups not working (mainly those under 65 and out of the labor force);",
    anchor = "work status categories for reference person", code = "IF X4106=1 THEN OCCAT1=1;",
    units = "none (category)", stated = paste("one of:", paste(labs_occat1, collapse = "; ")),
    rule = function(x) all(x %in% labs_occat1), raw = "OCCAT1 (from X4106, X4100, AGE)",
    transform = "Code replaced by \"code = label\" (04_clean_data.R step 5); rows as step 1", notes = ""),
  MARRIED = list(quote = "marital status of the reference person: 1=married/living with partner, 2=neither married nor living with partner;",
    anchor = "marital status of the reference person", code = "IF (X8023 IN (1 2)) THEN MARRIED=1;",
    units = "none (yes/no)", stated = "0 or 1 (dictionary 1/2; 2 recoded to 0 by this project)",
    rule = function(x) all(x %in% c(0, 1)), raw = "MARRIED (from X8023)",
    transform = "Raw 2 recoded to 0; 1 unchanged (04_clean_data.R step 4); rows as step 1",
    notes = "Now 1 = married/living with partner, 0 = neither."),
  KIDS = list(quote = "number of children (including natural children/step-children/ foster children of reference person/spouse/partner);",
    anchor = "number of children (including", code = "KIDS=KIDS+(REL{I}=4|REL{I}=13|REL{I}=36);",
    units = "count of children (number)", stated = "0 to 10 (dictionary counts children among 10 household-listing entries: ARRAY REL{*} X108 … X226)",
    rule = function(x) all(x >= 0 & x <= 10 & x == round(x)), raw = "KIDS (from X108, X114, X120, X126, X132, X202, X208, X214, X220, X226)",
    transform = step1, notes = "Not one of the 11 key variables; kept by the owner's step 2."),
  HOUSECL = list(quote = "homeownership class: 1=owns ranch/farm/mobile home/house/condo/ coop/etc., 2=otherwise;",
    anchor = "homeownership class", code = "THEN HOUSECL=1;",
    units = "none (yes/no)", stated = "0 or 1 (dictionary 1/2; 2 recoded to 0 by this project)",
    rule = function(x) all(x %in% c(0, 1)), raw = "HOUSECL (from X508, X601, X701, X7133)",
    transform = "Raw 2 recoded to 0; 1 unchanged (04_clean_data.R step 4); rows as step 1",
    notes = "Now 1 = owns home, 0 = otherwise."),
  NETWORTH = list(quote = "total net worth;", anchor = "total net worth;", code = "NETWORTH=ASSET-DEBT;",
    units = dollars, stated = "not stated", rule = NULL, raw = "NETWORTH (= ASSET - DEBT)", transform = step1,
    notes = "Kept for reference (owner's step 2). Can be negative."),
  RETQLIQ_LOG1P = list(quote = NA, code = NA,
    owner_label = "Retirement balance on a log scale: natural log of (1 + RETQLIQ)",
    owner_source = "this project, 04_clean_data.R step 6",
    units = "natural log of (1 + US dollars)", stated = "project rule: ≥ 0, since RETQLIQ ≥ 0 (checked in 04_clean_data.R step 6)",
    rule = function(x) all(x >= 0), raw = "RETQLIQ",
    transform = "Created: log1p(RETQLIQ) = natural log of (1 + RETQLIQ) (04_clean_data.R step 6)",
    notes = "Not in the publisher's dictionary: created by this project. A $0 balance gives 0.")
)

# --- 3. Build one codebook row per column of the processed file ----------------------------
fmtn <- function(x) {
  vapply(x, function(v) {
    if (abs(v - round(v)) < 1e-9) v <- round(v) else v <- signif(v, 7)
    format(v, big.mark = ",", scientific = FALSE, trim = TRUE, digits = 15)
  }, character(1))
}
observed <- function(x) {
  if (is.character(x) || n_distinct(x) <= 10) {
    t <- table(x)
    paste(sprintf("%s (%s)", names(t), format(as.integer(t), big.mark = ",", trim = TRUE)), collapse = "; ")
  } else {
    # Round OUTWARD to 7 significant digits (minimum down, maximum up), so the
    # recorded range always contains every value; whole numbers stay exact.
    round_out <- function(v, up) {
      if (v == 0 || abs(v - round(v)) < 1e-9) return(v)
      k <- 7 - ceiling(log10(abs(v)))          # decimal places for 7 significant digits
      if (up) ceiling(v * 10^k) / 10^k else floor(v * 10^k) / 10^k
    }
    sprintf("%s to %s", fmtn(round_out(min(x), up = FALSE)), fmtn(round_out(max(x), up = TRUE)))
  }
}

missing_meta <- setdiff(names(d), names(meta))
if (length(missing_meta) > 0) stop("No codebook entry for: ", paste(missing_meta, collapse = ", "), call. = FALSE)

rows <- lapply(names(d), function(v) {
  m <- meta[[v]]; x <- d[[v]]
  if (is.na(m$quote)) {
    # Dictionary silent: use the owner's label if one was given (2026-12-09),
    # marked as the owner's, with its source. Evidence quoted from another
    # publisher document is checked against data_provenance.md.
    if (!is.null(m$owner_evidence) &&
        !grepl(m$owner_evidence, paste(readLines("documentation/data_provenance.md", warn = FALSE), collapse = " "), fixed = TRUE)) {
      stop("Evidence for the owner's label of ", v, " not found in data_provenance.md.", call. = FALSE)
    }
    label <- if (is.null(m$owner_label)) "" else
      sprintf("Owner's label: \"%s\" (source: %s)", m$owner_label, m$owner_source)
    where <- if (is.na(m$code)) "UNDOCUMENTED: not in the dictionary" else
      sprintf("UNDOCUMENTED: no description; named at line %d (`%s`)", find_line(m$code), m$code)
  } else {
    label <- paste0("\"", check_quote(m$quote), "\"")
    where <- sprintf("Label: line %d. Definition: line %d (`%s`)",
                     find_line(m$anchor, m$after), find_line(m$code, m$after), m$code)
  }
  ok <- if (is.null(m$rule)) NA else isTRUE(m$rule(x))
  tibble(
    Name = v,
    `Label (dictionary's words)` = if (label == "") "UNDOCUMENTED (label left for owner)" else label,
    `Where in the dictionary` = where,
    Type = if (is.character(x)) "text" else if (all(x == round(x))) "whole number" else "decimal number",
    Units = m$units,
    `Allowed values or range (stated)` = m$stated,
    `Observed in processed file` = observed(x),
    `Missing (%)` = sprintf("%.1f%% (%d of %s)", 100 * mean(is.na(x)), sum(is.na(x)), format(length(x), big.mark = ",")),
    `Raw column(s)` = m$raw,
    Transformation = m$transform,
    Notes = m$notes,
    .ok = ok)
})
cb <- bind_rows(rows)

# --- 4. Checks ------------------------------------------------------------------------------
n_rows_ok <- nrow(cb) == ncol(d)
outside   <- cb$Name[!is.na(cb$.ok) & !cb$.ok]
no_range  <- cb$Name[is.na(cb$.ok)]
if (!n_rows_ok) stop("Codebook has ", nrow(cb), " rows but the file has ", ncol(d), " columns.", call. = FALSE)

# --- 5. Write the codebook --------------------------------------------------------------------
md_cell <- function(x) gsub("\\|", "\\\\|", as.character(x))
tbl <- select(cb, -.ok)
out <- c(
  "# Codebook",
  "",
  "*Written automatically by `scripts/05_write_codebook.R`; do not edit by hand. Describes `data/processed/scf2025_households.csv`.*",
  "",
  "**How to read this.** Labels are the publisher's own words from the data dictionary `data/raw/bulletin.macro.txt`, with the line numbers where the label and the defining code are found (located by the script). Where the dictionary gives no description, the \"Where\" column says **UNDOCUMENTED** and the label is the owner's own, marked **Owner's label** with its source. Types, observed values, ranges and missing shares are computed from the processed file, not copied from the dictionary. \"Stated\" ranges come from the dictionary's definitions or, where marked, from this project's own cleaning rules.",
  "",
  paste0("| ", paste(names(tbl), collapse = " | "), " |"),
  paste0("|", paste(rep("---", ncol(tbl)), collapse = "|"), "|"),
  apply(tbl, 1, function(r) paste0("| ", paste(md_cell(r), collapse = " | "), " |")),
  "",
  "## How the 0/1 variables are coded",
  "",
  sprintf("Counts are rows of the processed file (%s rows in all). Written as a list, not a table, because `06_validate.R` reads the one table above.",
          format(nrow(d), big.mark = ",")),
  "",
  sprintf("- **HRETQLIQ**: 1 = RETQLIQ above $0 (dictionary: `HRETQLIQ=(RETQLIQ>0);`, \"1=yes\"); 0 = RETQLIQ equal to $0 (\"0=no\"). Coding unchanged from the dictionary. Rows: 0 = %s, 1 = %s.",
          format(sum(d$HRETQLIQ == 0), big.mark = ","), format(sum(d$HRETQLIQ == 1), big.mark = ",")),
  sprintf("- **MARRIED**: 1 = married/living with partner (dictionary code 1, unchanged); 0 = neither married nor living with partner (dictionary code 2, recoded to 0 by `04_clean_data.R` step 4). Rows: 0 = %s, 1 = %s.",
          format(sum(d$MARRIED == 0), big.mark = ","), format(sum(d$MARRIED == 1), big.mark = ",")),
  sprintf("- **HOUSECL**: 1 = owns ranch/farm/mobile home/house/condo/coop/etc. (dictionary code 1, unchanged); 0 = otherwise (dictionary code 2, recoded to 0 by `04_clean_data.R` step 4). Rows: 0 = %s, 1 = %s.",
          format(sum(d$HOUSECL == 0), big.mark = ","), format(sum(d$HOUSECL == 1), big.mark = ",")),
  "",
  "## Indicator variables made inside the regression (11_regression.R)",
  "",
  "Built in memory by `scripts/11_regression.R` for the Part 8 regression and not saved to the processed file. Each is 1 when the condition holds and 0 otherwise; the category with no indicator is the baseline the slopes are compared with.",
  "",
  "- **edu_hs**: 1 = EDCL is 2 (high school diploma or GED). **edu_somecoll**: 1 = EDCL is 3 (some college or associate degree). **edu_bachelor**: 1 = EDCL is 4 (bachelor's degree or higher). Baseline: EDCL 1 (no high school diploma/GED).",
  "- **work_selfemp**: 1 = OCCAT1 is 2 (self-employed/partnership). **work_retired**: 1 = OCCAT1 is 3 (retired/disabled or not working and 65+). **work_notwork**: 1 = OCCAT1 is 4 (other not working, mainly under 65). Baseline: OCCAT1 1 (works for someone else).",
  "- INCOME and AGE enter the regression as numbers (US dollars; years); INCCAT is not used in it.",
  "",
  "## Variables made inside the linear probability model (12_lpm.R)",
  "",
  "- **target** (the 0/1 outcome of the linear probability model): 1 = RETQLIQ above $0, i.e. the household has quasi-liquid retirement assets (any retirement account); 0 = RETQLIQ equal to $0. Built in `scripts/12_lpm.R` from RETQLIQ; the script stops unless it equals HRETQLIQ in every row (1 = yes: 2,624 rows; 0 = no: 1,736 rows).",
  "- **INCOME_LOG1P**: natural log of (1 + INCOME), INCOME in US dollars; owner's choice of predictor (2026-12-17). 1 is added so that an income of $0 gives 0.",
  "- EDCL and OCCAT1 use the same indicators and baselines as the regression (above).",
  "",
  "## Checks",
  "",
  sprintf("- Rows in this codebook: **%d**; columns in the processed file: **%d**. %s",
          nrow(cb), ncol(d), if (n_rows_ok) "They match." else "They do NOT match."),
  sprintf("- Variables whose observed values fall outside the stated allowed values or range: **%s**.",
          if (length(outside)) paste(outside, collapse = ", ") else "none"),
  sprintf("- Variables with no stated range, so nothing to check against (observed values shown above): %s.",
          paste(no_range, collapse = ", "))
)
writeLines(out, "documentation/codebook.md")
message(sprintf("Codebook: %d rows for %d columns (%s). Outside stated range: %s. No stated range: %s.",
                nrow(cb), ncol(d), if (n_rows_ok) "match" else "MISMATCH",
                if (length(outside)) paste(outside, collapse = ", ") else "none",
                paste(no_range, collapse = ", ")))
