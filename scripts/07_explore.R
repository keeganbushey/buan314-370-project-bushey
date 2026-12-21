# =============================================================================
# 07_explore.R — Summary tables for the 12 sub-questions in the EDA plan
#
# Purpose : For each sub-question in documentation/eda_plan.md, compute the
#           summary table that answers it and save it as a CSV whose name
#           starts with the sub-question number (q01_ ... q12_).
#           Numbers only: no charts, no models; the data are not changed.
#           Also writes two worked "hand checks" so one cell of q03 and one
#           cell of q04 can be recomputed by filtering the processed file in
#           a spreadsheet.
# Inputs  : data/processed/scf2025_households.csv
#           documentation/codebook.md (variable labels used in the headings)
# Outputs : output/tables/q01_no_balance_overall.csv
#           output/tables/q02_balance_distribution_holders.csv
#           output/tables/q03_by_age.csv
#           output/tables/q04_by_income.csv
#           output/tables/q05_by_education.csv
#           output/tables/q06_by_work_status.csv
#           output/tables/q07_by_marital_status.csv
#           output/tables/q08_by_homeownership.csv
#           output/tables/q09_dollar_concentration_by_income.csv
#           output/tables/q10_median_balance_age_by_income.csv
#           output/tables/q11_no_balance_age_by_income.csv
#           output/tables/q12_no_balance_age_by_work_status.csv
#           output/tables/hand_check_cells.csv
#           output/tables/correlation_matrix.csv
#           output/tables/correlation_pairs_abs_0.2_or_more.csv
#           output/tables/correlation_matrix_unrounded.csv
#           output/tables/correlation_built_from.csv
#
# Conventions (from the EDA plan):
#   * Every percent, median, percentile and mean is WEIGHTED with WGT, so it
#     describes U.S. households, not the sample.
#   * "No balance" = HRETQLIQ == 0. "Holders" = HRETQLIQ == 1; balance sizes are
#     summarised among holders only.
#   * Every statistic has a count column beside it: "n rows" = the number of
#     sample households (rows of the processed file) the statistic is computed
#     from. These are NOT population counts.
#   * Any statistic computed from fewer than 30 rows is flagged in the
#     "flag" column (rule set by the owner, 2026-12-17).
#   * Estimated U.S. household counts = sum of WGT x 5 (one of the five
#     imputed versions was kept; see the wrangling log), in millions.
#   * Headings use the variable labels from documentation/codebook.md (see
#     the helper `lab` below).
# =============================================================================

library(readr)
library(dplyr)
library(tidyr)

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)
MIN_ROWS <- 30

# --- Variable labels from the codebook -----------------------------------------
# Reads the "Label" column of codebook.md. For headings the label is shortened
# by a fixed rule: take the quoted text, cut it at the first ":" (where the
# dictionary starts listing codes), and drop a trailing ";" and the phrase
# ", and categorical variable". Result: "VAR (label)".
cb <- readLines("documentation/codebook.md", encoding = "UTF-8")
cb <- cb[grepl("^\\| [A-Z]", cb) & !grepl("^\\| Name ", cb)]
cb_label <- setNames(
  vapply(strsplit(cb, " \\| "), function(x) x[2], character(1)),
  vapply(strsplit(cb, " \\| "), function(x) sub("^\\| ", "", x[1]), character(1))
)
lab <- function(v) {
  s <- cb_label[[v]]
  s <- sub('^[^"]*"', "", s)            # text inside the first quotes
  s <- sub('".*$', "", s)
  s <- sub(":.*$", "", s)               # cut at the first colon
  s <- sub(";\\s*$", "", s)
  s <- sub(", and categorical variable$", "", s)
  paste0(v, " (", trimws(s), ")")
}

# Column headings built from the labels
H_RET  <- lab("RETQLIQ")
H_HRET <- lab("HRETQLIQ")
col <- list(
  n_rows      = "n rows (sample households)",
  pct_no      = paste0("% of households with ", H_HRET, " = 0 (weighted)"),
  n_holders   = paste0("n rows with ", H_HRET, " = 1 (holders)"),
  p25         = paste0("25th percentile of ", H_RET, " among holders, US dollars (weighted)"),
  median      = paste0("median of ", H_RET, " among holders, US dollars (weighted)"),
  p75         = paste0("75th percentile of ", H_RET, " among holders, US dollars (weighted)"),
  mean        = paste0("mean of ", H_RET, " among holders, US dollars (weighted)"),
  est_hh      = "estimated U.S. households, millions (sum of WGT x 5)",
  est_no      = paste0("estimated U.S. households with ", H_HRET, " = 0, millions (sum of WGT x 5)"),
  flag        = "flag (statistic based on fewer than 30 rows)"
)

# --- Helper: weighted percentile ----------------------------------------------
# Sort the values; walk up the running share of weight; the p-th weighted
# percentile is the first value at which that running share reaches p.
wq <- function(x, w, p) {
  o  <- order(x)
  x  <- x[o]
  cw <- cumsum(w[o]) / sum(w)
  vapply(p, function(pp) x[which(cw >= pp - 1e-12)[1]], numeric(1))
}

# --- Helper: flag text for counts below 30 ------------------------------------
flag_text <- function(...) {
  counts <- list(...)
  out <- character(length(counts[[1]]))
  for (nm in names(counts)) {
    small <- counts[[nm]] < MIN_ROWS
    out <- ifelse(small, ifelse(out == "", paste0(nm, " < 30"),
                                paste0(out, "; ", nm, " < 30")), out)
  }
  out
}

# --- Readable words for coded groups (display only; codes kept in front) -------
# INCCAT: the codebook's note (from the dictionary's %PCTL call, points
# 0 20 40 60 80 90) says codes 1-6 are income percentile bands.
income_band <- c("1" = "1 = bottom 20%",  "2" = "2 = 20-40th pct",
                 "3" = "3 = 40-60th pct", "4" = "4 = 60-80th pct",
                 "5" = "5 = 80-90th pct", "6" = "6 = top 10%")
d <- d %>% mutate(
  INCCAT_G  = income_band[as.character(INCCAT)],
  MARRIED_G = if_else(MARRIED == 1, "1 = married/living with partner",
                                    "0 = neither married nor living with partner"),
  HOUSECL_G = if_else(HOUSECL == 1, "1 = owns ranch/farm/mobile home/house/condo/coop/etc.",
                                    "0 = otherwise")
)

# --- Helper: the standard measures for any grouping ----------------------------
group_summary <- function(df, var, gvar = var) {
  out <- df %>%
    group_by(group = .data[[gvar]]) %>%
    summarise(
      n_rows    = n(),
      est_hh    = round(sum(WGT) * 5 / 1e6, 2),
      pct_no    = round(100 * sum(WGT * (HRETQLIQ == 0)) / sum(WGT), 1),
      n_holders = sum(HRETQLIQ == 1),
      p25       = round(wq(RETQLIQ[HRETQLIQ == 1], WGT[HRETQLIQ == 1], 0.25)),
      median    = round(wq(RETQLIQ[HRETQLIQ == 1], WGT[HRETQLIQ == 1], 0.50)),
      p75       = round(wq(RETQLIQ[HRETQLIQ == 1], WGT[HRETQLIQ == 1], 0.75)),
      mean      = round(weighted.mean(RETQLIQ[HRETQLIQ == 1], WGT[HRETQLIQ == 1])),
      .groups = "drop"
    ) %>%
    mutate(flag = flag_text(`n rows` = n_rows, `n holder rows` = n_holders))
  names(out) <- c(lab(var), unlist(col[names(out)[-1]]))
  out
}

save <- function(tab, name) {
  write_csv(tab, file.path("output/tables", name), na = "")
  message("\n--- ", name, " ---")
  print(as.data.frame(tab), row.names = FALSE)
}

options(width = 250)

# --- Q1: What percent of U.S. households have no retirement balance? ----------
q01 <- d %>%
  group_by(HRETQLIQ) %>%
  summarise(n_rows = n(), est_hh = round(sum(WGT) * 5 / 1e6, 2),
            w = sum(WGT), .groups = "drop") %>%
  mutate(pct = round(100 * w / sum(w), 1),
         n_total = sum(n_rows),
         flag = flag_text(`n rows` = n_rows)) %>%
  select(HRETQLIQ, n_rows, pct, n_total, est_hh, flag)
names(q01) <- c(H_HRET, col$n_rows, "% of households (weighted)",
                "n rows behind the % (all households)", col$est_hh, col$flag)
save(q01, "q01_no_balance_overall.csv")

# --- Q2: Among holders, how much and how spread out? --------------------------
h <- d %>% filter(HRETQLIQ == 1)
p <- c(0.10, 0.25, 0.50, 0.75, 0.90, 0.99)
q02 <- tibble(
  statistic = c(paste0("10th percentile of ", H_RET),
                paste0("25th percentile of ", H_RET),
                paste0("median of ", H_RET),
                paste0("75th percentile of ", H_RET),
                paste0("90th percentile of ", H_RET),
                paste0("99th percentile of ", H_RET),
                paste0("mean of ", H_RET),
                "mean divided by median"),
  value   = c(round(wq(h$RETQLIQ, h$WGT, p)),
              round(weighted.mean(h$RETQLIQ, h$WGT)),
              # 3 decimals (4.349), so that rounding this cell to 1 decimal gives the
              # same 4.3 as the unrounded ratio (2 decimals gave 4.35, which rounds to 4.4)
              round(weighted.mean(h$RETQLIQ, h$WGT) / wq(h$RETQLIQ, h$WGT, 0.5), 3)),
  units   = c(rep("US dollars (weighted)", 7), "ratio"),
  n_rows  = nrow(h),
  est_hh  = round(sum(h$WGT) * 5 / 1e6, 2)
) %>% mutate(flag = flag_text(`n holder rows` = n_rows))
names(q02) <- c("statistic (among households with HRETQLIQ = 1)", "value", "units",
                col$n_holders, paste0("estimated U.S. households with ", H_HRET,
                                      " = 1, millions (sum of WGT x 5)"), col$flag)
save(q02, "q02_balance_distribution_holders.csv")

# --- Q3-Q8: the measures by each break-down named in the statement ------------
save(group_summary(d, "AGECL"),              "q03_by_age.csv")
save(group_summary(d, "INCCAT", "INCCAT_G"),  "q04_by_income.csv")
save(group_summary(d, "EDCL"),               "q05_by_education.csv")
save(group_summary(d, "OCCAT1"),             "q06_by_work_status.csv")
save(group_summary(d, "MARRIED", "MARRIED_G"), "q07_by_marital_status.csv")
save(group_summary(d, "HOUSECL", "HOUSECL_G"), "q08_by_homeownership.csv")

# --- Q9: share of households vs share of retirement dollars, by income --------
# Both shares use every household in the band (holders and non-holders).
q09 <- d %>%
  group_by(INCCAT_G) %>%
  summarise(n_rows = n(), hw = sum(WGT), dw = sum(WGT * RETQLIQ), .groups = "drop") %>%
  mutate(pct_hh  = round(100 * hw / sum(hw), 1),
         pct_dol = round(100 * dw / sum(dw), 1),
         ratio   = round((dw / sum(dw)) / (hw / sum(hw)), 2),
         flag    = flag_text(`n rows` = n_rows)) %>%
  select(INCCAT_G, n_rows, pct_hh, pct_dol, ratio, flag)
names(q09) <- c(lab("INCCAT"), col$n_rows,
                "% of all households (weighted)",
                paste0("% of all ", H_RET, " dollars (weighted)"),
                "% of dollars divided by % of households", col$flag)
save(q09, "q09_dollar_concentration_by_income.csv")

# --- Q10: median balance among holders, age x income ---------------------------
q10 <- h %>%
  group_by(AGECL, INCCAT_G) %>%
  summarise(n_holders = n(), median = round(wq(RETQLIQ, WGT, 0.5)), .groups = "drop") %>%
  complete(AGECL, INCCAT_G, fill = list(n_holders = 0L)) %>%
  mutate(flag = flag_text(`n holder rows` = n_holders))
names(q10) <- c(lab("AGECL"), lab("INCCAT"), col$n_holders, col$median, col$flag)
save(q10, "q10_median_balance_age_by_income.csv")

# --- Q11: % and number with no balance, age x income ---------------------------
q11 <- d %>%
  group_by(AGECL, INCCAT_G) %>%
  summarise(n_rows = n(),
            pct_no = round(100 * sum(WGT * (HRETQLIQ == 0)) / sum(WGT), 1),
            n_no   = sum(HRETQLIQ == 0),
            est_no = round(sum(WGT * (HRETQLIQ == 0)) * 5 / 1e6, 2), .groups = "drop") %>%
  complete(AGECL, INCCAT_G, fill = list(n_rows = 0L)) %>%
  mutate(flag = flag_text(`n rows` = n_rows))
names(q11) <- c(lab("AGECL"), lab("INCCAT"), col$n_rows, col$pct_no,
                paste0("n rows with ", H_HRET, " = 0"), col$est_no, col$flag)
save(q11, "q11_no_balance_age_by_income.csv")

# --- Q12: % with no balance by work status, within age groups under 65 --------
q12 <- d %>%
  filter(AGECL %in% c("1 = <35", "2 = 35-44", "3 = 45-54", "4 = 55-64")) %>%
  group_by(AGECL, OCCAT1) %>%
  summarise(n_rows = n(),
            pct_no = round(100 * sum(WGT * (HRETQLIQ == 0)) / sum(WGT), 1),
            n_no   = sum(HRETQLIQ == 0),
            est_no = round(sum(WGT * (HRETQLIQ == 0)) * 5 / 1e6, 2), .groups = "drop") %>%
  mutate(flag = flag_text(`n rows` = n_rows))
names(q12) <- c(lab("AGECL"), lab("OCCAT1"), col$n_rows, col$pct_no,
                paste0("n rows with ", H_HRET, " = 0"), col$est_no, col$flag)
save(q12, "q12_no_balance_age_by_work_status.csv")

# --- Hand checks: the numbers a spreadsheet user should see --------------------
# Check A (q04, row "1 = bottom 20%", % with HRETQLIQ = 0):
#   filter INCCAT = 1; sum WGT where HRETQLIQ = 0, divide by sum WGT of all.
a   <- d %>% filter(INCCAT == 1)
a_n <- nrow(a); a_n0 <- sum(a$HRETQLIQ == 0)
a_w <- sum(a$WGT); a_w0 <- sum(a$WGT[a$HRETQLIQ == 0])
# Check B (q03, row "1 = <35", median RETQLIQ among holders):
#   filter AGECL = "1 = <35" and HRETQLIQ = 1; sort by RETQLIQ (smallest first);
#   running total of WGT; first row where running total >= half of total WGT.
b   <- d %>% filter(AGECL == "1 = <35", HRETQLIQ == 1) %>% arrange(RETQLIQ, Y1)
b$running <- cumsum(b$WGT)
b_half <- sum(b$WGT) / 2
b_row  <- which(b$running >= b_half)[1]
hand <- tibble(
  check = c(rep("A: q04 bottom 20%, % with HRETQLIQ = 0", 6),
            rep("B: q03 age <35, median RETQLIQ among holders", 7)),
  step  = c("rows after filtering INCCAT = 1",
            "of which rows with HRETQLIQ = 0",
            "sum of WGT, all filtered rows",
            "sum of WGT, filtered rows with HRETQLIQ = 0",
            "weighted %: (sum WGT with HRETQLIQ = 0) / (sum WGT all) x 100",
            "for comparison only: unweighted % (rows with 0 / all rows x 100)",
            "rows after filtering AGECL = '1 = <35' and HRETQLIQ = 1",
            "sum of WGT, all filtered rows",
            "half of that sum",
            "position (after sorting RETQLIQ smallest first) of the first row whose running WGT total reaches half",
            "running WGT total at the row before",
            "running WGT total at that row",
            "RETQLIQ at that row = weighted median"),
  value = c(a_n, a_n0, round(a_w, 2), round(a_w0, 2), round(100 * a_w0 / a_w, 1),
            round(100 * a_n0 / a_n, 1),
            nrow(b), round(sum(b$WGT), 2), round(b_half, 2), b_row,
            round(b$running[b_row - 1], 2), round(b$running[b_row], 2), b$RETQLIQ[b_row])
)
save(hand, "hand_check_cells.csv")

# --- Sanity checks: totals must add up and hand checks must match tables -------
stopifnot(sum(q01[[col$n_rows]]) == nrow(d),
          sum(q11[[col$n_rows]]) == nrow(d),
          sum(q10[[col$n_holders]]) == nrow(h),
          round(100 * a_w0 / a_w, 1) ==
            read_csv("output/tables/q04_by_income.csv", show_col_types = FALSE)[[col$pct_no]][1],
          b$RETQLIQ[b_row] ==
            read_csv("output/tables/q03_by_age.csv", show_col_types = FALSE)[[col$median]][1])

# --- Correlation matrix of the numeric variables --------------------------------
# A correlation (Pearson's r) runs from -1 to +1: how closely two variables
# move together in a straight-line way (0 = no straight-line relationship).
# Which columns: every numeric column of the processed file, including the
# 0/1 variables HRETQLIQ, MARRIED and HOUSECL, EXCEPT
#   * YY1 and Y1 - identifiers (random ID numbers), not measurements;
#   * WGT        - the survey weight itself, used to weight the correlations.
# The text columns AGECL, EDCL and OCCAT1 are not numeric and are left out.
# Weighted with WGT, like every other statistic in this script.

num_vars <- d %>%
  select(where(is.numeric)) %>%
  select(-YY1, -Y1, -WGT) %>%
  names()
stopifnot(!anyNA(d[num_vars]))
cm <- cov.wt(as.matrix(d[num_vars]), wt = d$WGT / sum(d$WGT), cor = TRUE)$cor

cm_tab <- as_tibble(round(cm, 3), rownames = "variable") %>%
  mutate(n_rows = nrow(d))
save(cm_tab, "correlation_matrix.csv")

# Pairs with |r| >= 0.2, strongest first. "Built from" marks pairs where one
# variable is computed from the other in the dictionary or in this project,
# so part of their correlation is there by construction.
built_from <- c(
  "RETQLIQ|HRETQLIQ"       = "HRETQLIQ = (RETQLIQ > 0), dictionary line 1797",
  "RETQLIQ|RETQLIQ_LOG1P"  = "RETQLIQ_LOG1P = log(1 + RETQLIQ), 04_clean_data.R step 6",
  "HRETQLIQ|RETQLIQ_LOG1P" = "both computed from RETQLIQ",
  "INCOME|INCCAT"          = "INCCAT = percentile band of INCOME, dictionary line 4011",
  "RETQLIQ|NETWORTH"       = "RETQLIQ is part of FIN (line 2246), FIN of ASSET (2525), ASSET of NETWORTH (2790)",
  "NETWORTH|RETQLIQ_LOG1P" = "RETQLIQ_LOG1P is computed from RETQLIQ, which is part of NETWORTH",
  "HRETQLIQ|NETWORTH"      = "HRETQLIQ is computed from RETQLIQ, which is part of NETWORTH"
)
pairs <- as_tibble(as.table(cm), .name_repair = ~ c("var1", "var2", "r")) %>%
  mutate(var1 = as.character(var1), var2 = as.character(var2),
         i = match(var1, num_vars), j = match(var2, num_vars)) %>%
  filter(i < j, abs(r) >= 0.2) %>%
  arrange(desc(abs(r))) %>%
  mutate(r = round(r, 3),
         key1 = paste(var1, var2, sep = "|"), key2 = paste(var2, var1, sep = "|"),
         built_from = coalesce(built_from[key1], built_from[key2], ""),
         n_rows = nrow(d),
         label1 = vapply(var1, function(v) if (v %in% names(cb_label)) lab(v) else v, ""),
         label2 = vapply(var2, function(v) if (v %in% names(cb_label)) lab(v) else v, "")) %>%
  select(rank = i, label1, label2, r, n_rows, built_from) %>%
  mutate(rank = row_number())
names(pairs) <- c("rank", "variable 1", "variable 2",
                  "weighted correlation r", "n rows", "one variable built from the other")
save(pairs, "correlation_pairs_abs_0.2_or_more.csv")

# Unrounded matrix for the report figure (09_figures.R, Figure 1) and the HTML page.
# The heat map itself is drawn in 09_figures.R with the project style.
write_csv(as_tibble(cm, rownames = "variable"), "output/tables/correlation_matrix_unrounded.csv")
message("Saved output/tables/correlation_matrix_unrounded.csv")
# Every pair in which one variable is built from the other (any size of r),
# for Figure 1 and the HTML tooltip.
write_csv(tibble(pair = names(built_from), built_from = unname(built_from)),
          "output/tables/correlation_built_from.csv")

message("\n07_explore.R: 12 tables (q01_ ... q12_), hand checks and correlations written.")
