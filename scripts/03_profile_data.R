# =============================================================================
# 03_profile_data.R — Profile every column and list the problems found
#
# Purpose : Describe each of the data file's columns (type, share missing,
#           number of distinct values; minimum, median, mean and maximum for
#           numeric columns; most common values for categorical ones), then
#           list every problem found, with counts and three example rows each.
#           REPORT ONLY: nothing is fixed, dropped or saved as a data file.
# Inputs  : data/raw/SCFP2025.csv, data/raw/bulletin.macro.txt (the data
#           dictionary), output/tables/unit_checks.csv (from 02_check_unit.R)
# Outputs : documentation/data_audit.md (the whole file is rewritten)
#
# Note: all figures describe the rows of the file as they are: unweighted, and
# counting all five imputed versions (implicates) of each family. They are
# NOT estimates for U.S. families.
# =============================================================================

library(readr)
library(dplyr)

audit_file <- "documentation/data_audit.md"

# --- 1. Read the data and the dictionary --------------------------------------
# guess_max = all rows, so readr looks at every value before choosing a type.
d <- read_csv("data/raw/SCFP2025.csv", guess_max = 30000, show_col_types = FALSE)
dict_lines <- toupper(readLines("data/raw/bulletin.macro.txt", warn = FALSE))
dict <- paste(dict_lines, collapse = "\n")
unit_checks <- read_csv("output/tables/unit_checks.csv", show_col_types = FALSE)

# --- 2. Small helpers ----------------------------------------------------------
# Format a number for a table: thousands separators; whole numbers in full,
# other numbers to 7 significant digits. (format() copes with numbers beyond
# the 2.1-billion limit of R's whole-number type.)
fmt <- function(x) {
  one <- function(v) {
    if (is.na(v)) return("")
    if (abs(v - round(v)) < 1e-9) v <- round(v) else v <- signif(v, 7)
    format(v, big.mark = ",", scientific = FALSE, trim = TRUE, digits = 15)
  }
  vapply(x, one, character(1))
}
# Turn a data frame into a Markdown table.
md_table <- function(df) {
  df[] <- lapply(df, function(col) if (is.numeric(col)) fmt(col) else as.character(col))
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
    apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
}
# Three example rows (the first three in file order) for a problem:
# the row ID Y1, the family ID YY1, and the columns involved.
examples <- function(rows, cols) {
  if (!any(rows)) return("*No rows have this problem, so there are no examples.*")
  md_table(head(d[rows, unique(c("Y1", "YY1", cols)), drop = FALSE], 3))
}
# Regular-expression pieces: a column name as a whole word.
word <- function(v) paste0("(?<![A-Z0-9_])", v, "(?![A-Z0-9_])")

# --- 3. Profile every column ---------------------------------------------------
# A column is treated as CATEGORICAL (a code, not an amount) if it is text, or
# if it holds only whole numbers with at most 15 distinct values. Otherwise it
# is treated as NUMERIC. This is a rule of thumb, stated so it can be checked.
max_codes <- 15
is_whole  <- sapply(d, function(x) is.numeric(x) && all(x == round(x), na.rm = TRUE))
n_distinct_vals <- sapply(d, function(x) n_distinct(x, na.rm = TRUE))
treated_as <- ifelse(sapply(d, is.character) | (is_whole & n_distinct_vals <= max_codes),
                     "categorical", "numeric")
# The two ID columns are labels, not quantities: no statistics for them.
treated_as[c("YY1", "Y1")] <- "identifier"

# How the dictionary explains each column:
#  (a) a direct definition "NAME=..." at the start of a statement;
#  (b) membership of a numbered group declared in an ARRAY statement
#      (e.g. "ARRAY SAVRES {*} SAVRES1-SAVRES9;") and filled in through it;
#  (c) the percentile-category step, %PCTL(...,TAG=XX), which creates XXCAT;
#  (d) the ID settings "%LET ID=Y1;" / "%LET IID=YY1;".
array_members <- unlist(lapply(
  regmatches(dict, gregexpr("ARRAY\\s+[A-Z0-9_]+\\s*\\{\\*\\}\\s*([A-Z_]+)(\\d+)-\\1(\\d+)", dict, perl = TRUE))[[1]],
  function(s) {
    m <- regmatches(s, regexec("\\}\\s*([A-Z_]+)(\\d+)-\\1(\\d+)", s, perl = TRUE))[[1]]
    paste0(m[2], seq(as.integer(m[3]), as.integer(m[4])))
  }))
pctl_vars <- paste0(regmatches(dict, gregexpr("(?<=TAG=)[A-Z0-9_]+(?=\\))", dict, perl = TRUE))[[1]], "CAT")
id_vars   <- regmatches(dict, gregexpr("(?<=%LET I?ID=)[A-Z0-9_]+(?=;)", dict, perl = TRUE))[[1]]

explained_by <- sapply(names(d), function(v) {
  if (grepl(paste0("(^|\\n|;|THEN|ELSE|DO)\\s*", v, "\\s*=(?!=)"), dict, perl = TRUE)) "defined directly"
  else if (v %in% array_members) "defined as part of a numbered group (ARRAY)"
  else if (v %in% pctl_vars)     "created by the percentile step (%PCTL)"
  else if (v %in% id_vars)       "named as the row / family ID"
  else if (grepl(word(v), dict, perl = TRUE)) "NAMED BUT NOT DEFINED"
  else "NOT IN THE DICTIONARY"
})

# Most common values of a categorical column, e.g. "1 (12,345); 2 (9,455)".
top_values <- function(x, k = 5) {
  t <- sort(table(x, useNA = "ifany"), decreasing = TRUE)
  shown <- paste0(names(t)[seq_len(min(k, length(t)))], " (",
                  format(as.integer(t[seq_len(min(k, length(t)))]), big.mark = ",", trim = TRUE), ")",
                  collapse = "; ")
  if (length(t) > k) paste0(shown, "; …") else shown
}

profile <- tibble(
  Column     = names(d),
  `Type as read` = NA_character_,   # filled in just below
  `Treated as`   = treated_as,
  `Missing (%)`  = sapply(d, function(x) round(100 * mean(is.na(x)), 2)),
  Distinct       = n_distinct_vals,
  Min    = sapply(d, function(x) if (is.numeric(x)) min(x, na.rm = TRUE) else NA),
  Median = sapply(d, function(x) if (is.numeric(x)) median(x, na.rm = TRUE) else NA),
  Mean   = sapply(d, function(x) if (is.numeric(x)) mean(x, na.rm = TRUE) else NA),
  Max    = sapply(d, function(x) if (is.numeric(x)) max(x, na.rm = TRUE) else NA),
  `Most common values (count)` = sapply(d, top_values),
  `Dictionary` = explained_by
)
profile$`Type as read` <- ifelse(sapply(d, is.character), "text",
                          ifelse(is_whole, "number (whole)", "number (decimal)"))
# The request: min/median/mean/max for numeric columns, top values for
# categorical ones. Blank out the parts that do not apply.
num <- profile$`Treated as` == "numeric"
profile$Min[!num] <- NA; profile$Median[!num] <- NA
profile$Mean[!num] <- NA; profile$Max[!num] <- NA
profile$`Most common values (count)`[num | profile$`Treated as` == "identifier"] <- ""
ident <- profile$`Treated as` == "identifier"
profile$Min[ident] <- NA; profile$Median[ident] <- NA
profile$Mean[ident] <- NA; profile$Max[ident] <- NA

# --- 4. Look for problems --------------------------------------------------------
# Each problem: a name, its kind, a plain explanation, the rows affected,
# the columns to show in the examples, and the count.
problems <- list()
add_problem <- function(kind, title, why, rows, cols, columns_affected = paste(cols, collapse = ", ")) {
  problems[[length(problems) + 1]] <<- list(kind = kind, title = title, why = why,
    rows = rows, cols = cols, columns_affected = columns_affected, n = sum(rows))
}

# 4a. Duplicated identifiers: Y1 should never repeat.
add_problem("Duplicated identifiers",
  "Y1 (row ID) appears more than once",
  "Y1 should be unique for every row. (YY1, the family ID, repeats 5 times by design: once per implicate. 02_check_unit.R confirmed every family has exactly 5 rows.)",
  duplicated(d$Y1) | duplicated(d$Y1, fromLast = TRUE), "Y1")

# 4b. Income "codes" that were inflation-adjusted. The dictionary multiplies the
# income columns by the factor CPILAG (2024 to 2025 dollars) without skipping
# negative answer codes, so a code of -1 becomes -1 x CPILAG.
cpilag_txt <- tail(regmatches(dict, gregexpr("(?<=%LET CPILAG=)[0-9]+/[0-9]+", dict, perl = TRUE))[[1]], 1)
cpilag <- eval(parse(text = cpilag_txt))
income_cols <- c("INCOME", "WAGEINC", "BUSSEFARMINC", "INTDIVINC", "KGINC",
                 "SSRETINC", "TRANSFOTHINC", "PENACCTWD", "NORMINC")
income_cols <- intersect(income_cols, names(d))
coded_income <- sapply(income_cols, function(v) abs(d[[v]] + cpilag) < 1e-4)
add_problem("Impossible values",
  sprintf("Income amount of exactly -%s", format(round(cpilag, 6), nsmall = 6)),
  sprintf(paste0("A wage or Social Security income of about -$1 is impossible. The value equals -1 times the dictionary's ",
                 "income inflation factor (CPILAG = %s = %s), so it looks like an answer code of -1 that was inflation-adjusted ",
                 "as if it were dollars. Columns and rows: %s."),
          cpilag_txt, format(round(cpilag, 6), nsmall = 6),
          paste(sprintf("%s %d", income_cols, colSums(coded_income))[colSums(coded_income) > 0], collapse = ", ")),
  rowSums(coded_income) > 0, income_cols[colSums(coded_income) > 0])

# 4c. Negative transfer and other income (excluding the -1 code above).
neg_transf <- d$TRANSFOTHINC < 0 & !coded_income[, "TRANSFOTHINC"]
add_problem("Implausible values",
  "Negative transfer and other income (TRANSFOTHINC)",
  paste0("TRANSFOTHINC adds up welfare, unemployment, child-support and other income (dictionary: ",
         "TRANSFOTHINC=X5716+X5718+X5720+X5724). Such payments cannot normally be negative. ",
         "Smallest value: ", fmt(min(d$TRANSFOTHINC)), "."),
  neg_transf, c("TRANSFOTHINC", "INCOME"))

# 4d. Payments larger than income.
add_problem("Implausible values",
  "Debt payments larger than income (PIRTOTAL > 1)",
  paste0("PIRTOTAL is monthly debt payments divided by monthly income (dictionary: PIRTOTAL=(TPAY/MAX((INCOME/12),...))). ",
         "A value above 1 means payments exceed income, which is possible for a while (for example, living on savings) ",
         "but implausible as a lasting situation. Largest value: ", fmt(max(d$PIRTOTAL)), "."),
  d$PIRTOTAL > 1, c("PIRTOTAL", "TPAY", "INCOME"))

# 4e. Income set to zero by the dictionary.
add_problem("Values changed by the dictionary",
  "Income of exactly 0",
  paste0("The dictionary sets INCOME=MAX(0,X5729), so a reported loss becomes 0. A zero here may be a real zero or a hidden loss; ",
         "the file cannot tell them apart."),
  d$INCOME == 0, c("INCOME", "WAGEINC", "BUSSEFARMINC"))

# 4f. Shares that do not add to 100.
mp_sum <- d$MPSPEND + d$MPSAVE + d$MPDEBT
add_problem("Implausible values",
  "Windfall shares spend + save + pay debt do not add to 100%",
  paste0("MPSPEND, MPSAVE and MPDEBT are the percent of a windfall a family would spend, save, or use to pay debt; ",
         "the question asks for shares that add to 100. Totals found: ",
         paste(sprintf("%s (%d rows)", fmt(as.numeric(names(table(mp_sum[mp_sum != 100])))),
                       as.integer(table(mp_sum[mp_sum != 100]))), collapse = ", "),
         ". All are just under 100, which suggests rounding (for example 33 + 33 + 33) rather than wrong answers."),
  mp_sum != 100, c("MPSPEND", "MPSAVE", "MPDEBT"))

# 4g. Negative codes in categorical columns.
neg_cat <- names(d)[treated_as == "categorical" & sapply(d, function(x) is.numeric(x) && any(x < 0))]
add_problem("Codes that look like numbers",
  "Negative codes in categorical columns",
  paste0("These columns use -1 as a code, not an amount (e.g. the dictionary sets EDUC=-1 when X5901=-1). ",
         "Averaging them as numbers would be wrong. Rows per column: ",
         paste(sprintf("%s %d", neg_cat, sapply(neg_cat, function(v) sum(d[[v]] < 0))), collapse = ", "), "."),
  rowSums(sapply(neg_cat, function(v) d[[v]] < 0)) > 0, neg_cat)

# 4h. Columns that never vary.
constant <- names(d)[n_distinct_vals == 1]
add_problem("Columns with no information",
  "Columns with the same value in every row",
  paste0(length(constant), " columns hold a single value in all 21,800 rows: ",
         paste(sprintf("%s = %s", constant, sapply(constant, function(v) d[[v]][1])), collapse = ", "),
         ". They carry no information for analysis. (In every row, so all three examples look alike.)"),
  rep(TRUE, nrow(d)), constant)

# 4i. Columns stored as the wrong type.
text_cols <- names(d)[sapply(d, is.character)]
add_problem("Wrong type",
  "Text column",
  paste0("Stored as text: ", paste(text_cols, collapse = ", "),
         ". The dictionary describes WILSH as the \"Wilshire index of stock prices\" and, for 2025 only, sets it to .B, ",
         "a SAS special missing value (WILSH=.B;). The CSV shows this as the letter \"B\" in every row. So the column is ",
         "entirely missing, yet the profile reports 0% missing because no cell is blank."),
  rep(TRUE, nrow(d)), text_cols)
coded_numeric <- names(d)[treated_as == "categorical" & !sapply(d, is.character)]
add_problem("Wrong type",
  "Categories stored as numbers",
  paste0(length(coded_numeric), " columns hold category codes (whole numbers, at most ", max_codes,
         " distinct values) but are stored as numbers, e.g. HHSEX (1, 2), RACECL4, EDCL, and every yes/no (0/1) flag. ",
         "A mean or a regression slope on these would be meaningless unless they are treated as categories. ",
         "Full list in the profile below (\"Treated as: categorical\"). Examples show three of them."),
  rep(TRUE, nrow(d)), c("HHSEX", "RACECL4", "EDCL"),
  columns_affected = paste(length(coded_numeric), "columns"))

# 4j. Categories spelled more than one way: only text columns can have this.
spellings <- sapply(text_cols, function(v) {
  x <- d[[v]]; n_distinct(x) - n_distinct(toupper(trimws(x)))
})
add_problem("Inconsistent spelling",
  "Categories spelled more than one way",
  paste0("Only text columns can have this. Text columns checked: ", paste(text_cols, collapse = ", "),
         ". Values that differ only in capital letters or spaces: ", sum(spellings), "."),
  rep(FALSE, nrow(d)), text_cols)

# 4k. Dates outside the stated period. Look for any column that could be a
# date or a year: a text column that parses as a date, or a numeric column
# whose non-zero values all lie between 1900 and 2100.
year_like <- names(d)[sapply(d, function(x) is.numeric(x) && any(x != 0) &&
                               all(x[x != 0] >= 1900 & x[x != 0] <= 2100))]
date_like <- text_cols[sapply(text_cols, function(v) any(!is.na(suppressWarnings(as.Date(d[[v]], optional = TRUE)))))]
add_problem("Dates outside the stated period",
  "Dates or years outside 2024-2025",
  paste0("Columns that could hold a date or year: ",
         if (length(c(year_like, date_like)) == 0) "none" else paste(c(year_like, date_like), collapse = ", "),
         ". With no date column, nothing can fall outside the period. (Income refers to 2024 and the survey to 2025; ",
         "see data_provenance.md.)"),
  rep(FALSE, nrow(d)), "Y1", columns_affected = "none")

# 4l. Columns the dictionary does not explain.
unexplained <- names(d)[explained_by %in% c("NAMED BUT NOT DEFINED", "NOT IN THE DICTIONARY")]
add_problem("Not explained by the dictionary",
  "Columns the data dictionary does not explain",
  paste0("Every column was looked up in data/raw/bulletin.macro.txt. Result: ",
         paste(sprintf("%s: %d", names(table(explained_by)), as.integer(table(explained_by))), collapse = "; "),
         ". Not explained: ", if (length(unexplained)) paste(unexplained, collapse = ", ") else "none",
         ". Note: the dictionary is SAS code, so \"explained\" means the code shows how the column is computed; ",
         "most columns have no plain-language label, and many are built from survey questions (X numbers) ",
         "that are described only in the codebook."),
  rep(FALSE, nrow(d)), "Y1", columns_affected = if (length(unexplained)) paste(unexplained, collapse = ", ") else "none")

# --- 5. Consistency checks that found nothing wrong (reported for completeness)
# (i) NETWORTH should equal ASSET - DEBT.
nw_gap <- abs(d$NETWORTH - (d$ASSET - d$DEBT)) > 1
# (ii) AGECL should follow the dictionary's rule from AGE.
agecl_rule <- 1 + (d$AGE >= 35) + (d$AGE >= 45) + (d$AGE >= 55) + (d$AGE >= 65) + (d$AGE >= 75)
agecl_bad <- d$AGECL != agecl_rule
# (iii) "Has" flags defined in the dictionary as HX=(X>0) or HX=(X^=0) should
#       agree with the amount X.
flag_defs <- regmatches(dict, gregexpr("(?<![A-Z0-9_])H([A-Z0-9_]+)\\s*=\\s*\\(\\s*\\1\\s*(>0|\\^=\\s*0)\\s*\\)\\s*;", dict, perl = TRUE))[[1]]
flag_pairs <- unique(sub("^H([A-Z0-9_]+)\\s*=.*$", "\\1", flag_defs, perl = TRUE))
flag_pairs <- flag_pairs[flag_pairs %in% names(d) & paste0("H", flag_pairs) %in% names(d)]
flag_bad <- sapply(flag_pairs, function(b) {
  rule <- if (grepl(paste0("H", b, "\\s*=\\s*\\(\\s*", b, "\\s*>0"), dict, perl = TRUE)) d[[b]] > 0 else d[[b]] != 0
  sum(d[[paste0("H", b)]] != as.numeric(rule))
})
consistency <- tibble(
  Check = c("NETWORTH = ASSET - DEBT (within $1)",
            "AGECL matches AGE (dictionary: AGECL=1+(AGE GE 35)+(AGE GE 45)+...)",
            sprintf("%d \"has\" flags agree with their amounts (e.g. HSTOCKS=(STOCKS>0))", length(flag_pairs))),
  `Rows that fail` = c(sum(nw_gap), sum(agecl_bad), sum(flag_bad)))

# --- 6. Write the audit file -------------------------------------------------------
summary_tbl <- tibble(
  `#`      = seq_along(problems),
  Kind     = sapply(problems, `[[`, "kind"),
  Problem  = sapply(problems, `[[`, "title"),
  `Columns affected` = sapply(problems, `[[`, "columns_affected"),
  `Rows affected`    = sapply(problems, `[[`, "n"))

out <- c(
  "# Data Audit",
  "",
  "*Written automatically by `scripts/03_profile_data.R`; do not edit by hand. Report only: nothing was fixed, dropped or saved as a new data file.*",
  "",
  sprintf("**File:** `data/raw/SCFP2025.csv`, %s rows × %d columns. Read with `readr`, looking at every row before choosing each column's type.",
          format(nrow(d), big.mark = ","), ncol(d)),
  "",
  "**Read this first.** All counts and statistics describe the rows of the file as they are: *unweighted*, and counting each family 5 times (once per implicate). They are not estimates for U.S. families. Weighted, implicate-aware figures come later in the analysis.",
  "",
  "## Unit of observation",
  "",
  "One row is one U.S. family (household) in one of the five imputed versions (\"implicates\") the Federal Reserve publishes: 4,360 families × 5 = 21,800 rows. `Y1` identifies each row; equivalently, `YY1` (family ID) together with the implicate number (the last digit of `Y1`). Checked by `scripts/02_check_unit.R` (results in `output/tables/unit_checks.csv`):",
  "",
  md_table(unit_checks),
  "",
  "## Problems found",
  "",
  "Summary (details and three example rows for each below). \"Rows affected\" counts rows of the file, so a family's problem is usually counted 5 times.",
  "",
  md_table(summary_tbl),
  ""
)
for (i in seq_along(problems)) {
  p <- problems[[i]]
  out <- c(out,
    sprintf("### %d. %s: %s", i, p$kind, p$title),
    "",
    sprintf("**Rows affected: %s.** %s", format(p$n, big.mark = ","), p$why),
    "",
    if (p$n > 0) "Three example rows (the first three in the file):" else NULL,
    if (p$n > 0) "" else NULL,
    examples(p$rows, p$cols),
    "")
}
out <- c(out,
  "### Consistency checks that found no problem",
  "",
  md_table(consistency),
  "",
  "## Column profile",
  "",
  sprintf("One row per column (%d). The ID columns Y1 and YY1 are **identifiers** (no statistics). Otherwise a column is **treated as categorical** if the column is text, or holds only whole numbers with at most %d distinct values; otherwise **numeric**. Numeric columns show minimum, median, mean and maximum; categorical columns show their five most common values with counts. **Dictionary** says how `bulletin.macro.txt` explains the column.",
          ncol(d), max_codes),
  "",
  md_table(profile),
  "")

writeLines(out, audit_file)
message("Profiled ", ncol(d), " columns; ", sum(summary_tbl$`Rows affected` > 0),
        " of ", nrow(summary_tbl), " problem checks found rows. Written to ", audit_file)
