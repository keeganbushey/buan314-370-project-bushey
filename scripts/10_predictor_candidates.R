# =============================================================================
# 10_predictor_candidates.R — Evidence for candidate predictors (no model fitted)
#
# Purpose : For each target (RETQLIQ in dollars; HRETQLIQ yes/no), show the
#           evidence for every column of the processed data that could be a
#           predictor: the weighted correlation with the target (numeric and
#           0/1 columns) and the weighted average of the target in each group
#           (categorical columns), each with its row count. Flags:
#             - not known at the moment of prediction (intake form, before
#               the first meeting; see documentation/predictive_problem.md);
#             - another version of the target;
#             - two candidates correlated with each other above 0.8.
#           No model is fitted here; the owner chooses the predictors.
# Inputs  : data/processed/scf2025_households.csv, scripts/style.R
# Outputs : output/tables/predictor_candidates.csv          (one row per column x target)
#           output/tables/predictor_candidate_groups.csv    (group averages behind categorical evidence)
#           output/tables/predictor_candidate_pairs.csv     (correlations between candidates; flag above 0.8)
# =============================================================================

library(readr)
library(dplyr)
library(tidyr)
source("scripts/style.R")

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)
n <- nrow(d)

# Weighted correlation of two columns (WGT), same method as 07_explore.R
wcor <- function(x, y) cov.wt(cbind(x, y), wt = d$WGT, cor = TRUE)$cor[1, 2]
# Ordered categories as numbers (1, 2, ...) for correlation checks
code <- function(x) as.integer(substr(as.character(x), 1, 1))

# --- 1. Every column and its status at the moment of prediction ------------------
# Known at intake = the owner's problem statement lists it (age, income,
# education, work status, marital status, number of children, homeownership).
status <- tibble::tribble(
  ~column,         ~kind,                    ~known_at_intake, ~version_of_target, ~note,
  "AGE",           "numeric (years)",        "yes", "no",  "Intake form: age.",
  "AGECL",         "categorical, ordered",   "yes", "no",  "Age group, computed from AGE.",
  "INCOME",        "numeric (US dollars)",   "yes", "no",  "Intake form: income. The survey records 2024 income, the form records current income.",
  "INCCAT",        "categorical, ordered (1-6)", "yes", "no", "Income percentile group, computed from INCOME; the firm needs the group cut-offs to place a prospect.",
  "EDCL",          "categorical, ordered",   "yes", "no",  "Intake form: education.",
  "OCCAT1",        "categorical",            "yes", "no",  "Intake form: work status. Group 3 also uses age (65 or older).",
  "MARRIED",       "0/1",                    "yes", "no",  "Intake form: marital status.",
  "KIDS",          "numeric (count)",        "yes", "no",  "Intake form: number of children.",
  "HOUSECL",       "0/1",                    "yes", "no",  "Intake form: owns a home.",
  "NETWORTH",      "numeric (US dollars)",   "NO",  "contains it", "Not on the intake form; includes RETQLIQ, so it leaks the answer (owner's statement).",
  "RETQLIQ",       "numeric (US dollars)",   "NO",  "IS the numeric target", "Target of the regression; RETQLIQ > 0 defines HRETQLIQ.",
  "HRETQLIQ",      "0/1",                    "NO",  "IS the yes/no target", "Target of the classification; computed from RETQLIQ.",
  "RETQLIQ_LOG1P", "numeric",                "NO",  "yes (log of RETQLIQ)", "log(1 + RETQLIQ).",
  "WGT",           "survey weight",          "n/a", "no",  "Survey weight, not a household characteristic.",
  "YY1",           "identifier",             "n/a", "no",  "Household identifier.",
  "Y1",            "identifier",             "n/a", "no",  "Household-and-version identifier."
)
stopifnot(setequal(status$column, names(d)))

# --- 2. Evidence for each target ------------------------------------------------------
cand_cols <- c("AGE", "AGECL", "INCOME", "INCCAT", "EDCL", "OCCAT1", "MARRIED", "KIDS", "HOUSECL", "NETWORTH")
categorical <- c("AGECL", "INCCAT", "EDCL", "OCCAT1")
target_value <- list(RETQLIQ = d$RETQLIQ, HRETQLIQ = d$HRETQLIQ)
summ_name <- c(RETQLIQ = "weighted mean balance (US dollars)", HRETQLIQ = "weighted % with a balance")
summ_fun  <- list(RETQLIQ = function(y, w) sum(w * y) / sum(w),
                  HRETQLIQ = function(y, w) 100 * sum(w * y) / sum(w))

groups <- list(); evidence <- list()
for (tg in names(target_value)) {
  y <- target_value[[tg]]
  for (v in cand_cols) {
    if (v %in% categorical) {
      lab_var <- if (v == "INCCAT") "INCCAT" else v
      g <- d %>% mutate(group = as_cat(.data[[v]], lab_var), y = y) %>%
        group_by(group) %>%
        summarise(rows = n(), value = summ_fun[[tg]](y, WGT), .groups = "drop") %>%
        mutate(target = tg, column = v, measure = summ_name[[tg]])
      groups[[length(groups) + 1]] <- g
      hi <- g[which.max(g$value), ]; lo <- g[which.min(g$value), ]
      fmt <- if (tg == "RETQLIQ") function(x) paste0("$", scales::comma(round(x))) else function(x) sprintf("%.1f%%", x)
      evidence[[length(evidence) + 1]] <- tibble(
        target = tg, column = v, evidence_type = "difference in group averages (highest - lowest group)",
        evidence_value = round(hi$value - lo$value, ifelse(tg == "RETQLIQ", 0, 1)),
        evidence_text = sprintf("%s: %s (%s rows) vs %s: %s (%s rows)", hi$group, fmt(hi$value), scales::comma(hi$rows),
                                lo$group, fmt(lo$value), scales::comma(lo$rows)),
        rows = n, smallest_group_rows = min(g$rows))
    } else {
      r <- wcor(d[[v]], y)
      txt <- sprintf("r = %.3f", r)
      if (v %in% c("MARRIED", "HOUSECL")) {           # 0/1: also give the two group averages
        g <- d %>% mutate(group = ifelse(.data[[v]] == 1, paste(v, "= 1"), paste(v, "= 0")), y = y) %>%
          group_by(group) %>% summarise(rows = n(), value = summ_fun[[tg]](y, WGT), .groups = "drop") %>%
          mutate(target = tg, column = v, measure = summ_name[[tg]])
        groups[[length(groups) + 1]] <- g %>% mutate(group = factor(group))
        fmt <- if (tg == "RETQLIQ") function(x) paste0("$", scales::comma(round(x))) else function(x) sprintf("%.1f%%", x)
        txt <- sprintf("r = %.3f; %s: %s (%s rows) vs %s: %s (%s rows)", r,
                       g$group[2], fmt(g$value[2]), scales::comma(g$rows[2]),
                       g$group[1], fmt(g$value[1]), scales::comma(g$rows[1]))
      }
      evidence[[length(evidence) + 1]] <- tibble(
        target = tg, column = v, evidence_type = "weighted correlation with the target",
        evidence_value = round(r, 3), evidence_text = txt, rows = n, smallest_group_rows = NA_integer_)
    }
  }
}
groups_tab <- bind_rows(lapply(groups, function(g) mutate(g, group = as.character(group)))) %>%
  mutate(value = round(value, ifelse(target == "RETQLIQ", 0, 1))) %>%
  select(target, column, group, rows, measure, value)
write_csv(groups_tab, "output/tables/predictor_candidate_groups.csv")

# --- 3. Correlations between candidates (flag above 0.8) ----------------------------
num <- d %>% transmute(AGE, AGECL = code(AGECL), INCOME, INCCAT, EDCL = code(EDCL), MARRIED, KIDS, HOUSECL, NETWORTH,
                       OCCAT1_selfemp = as.integer(code(OCCAT1) == 2), OCCAT1_retired = as.integer(code(OCCAT1) == 3),
                       OCCAT1_notwork = as.integer(code(OCCAT1) == 4))
cm <- cov.wt(as.matrix(num), wt = d$WGT, cor = TRUE)$cor
pairs <- as_tibble(cm, rownames = "a") %>% pivot_longer(-a, names_to = "b", values_to = "r") %>%
  filter(match(a, colnames(cm)) < match(b, colnames(cm))) %>%
  mutate(r = round(r, 3), above_0.8 = abs(r) > 0.8, rows = n) %>% arrange(desc(abs(r)))
write_csv(pairs, "output/tables/predictor_candidate_pairs.csv")
high <- filter(pairs, above_0.8)
high_cols <- unique(sub("_.*", "", c(high$a, high$b)))

# --- 4. One table: evidence plus flags ---------------------------------------------------
cands <- bind_rows(evidence) %>%
  left_join(status, by = "column") %>%
  mutate(flag_not_known_at_prediction = known_at_intake == "NO",
         flag_version_of_target = version_of_target != "no",
         flag_correlated_above_0.8_with = vapply(column, function(v) {
           h <- high %>% filter(sub("_.*", "", a) == v | sub("_.*", "", b) == v)
           if (!nrow(h)) "" else paste(unique(setdiff(sub("_.*", "", c(h$a, h$b)), v)), "(r =", h$r, ")", collapse = "; ")
         }, "")) %>%
  select(target, column, kind, evidence_type, evidence_value, evidence_text, rows, smallest_group_rows,
         flag_not_known_at_prediction, flag_version_of_target, flag_correlated_above_0.8_with, note)
write_csv(cands, "output/tables/predictor_candidates.csv")

message("\n--- Correlations between candidates above 0.8 ---"); print(as.data.frame(high), row.names = FALSE)
for (tg in names(target_value)) {
  message("\n--- Candidates for ", tg, " ---")
  print(as.data.frame(cands %>% filter(target == tg) %>%
                        select(column, evidence_value, evidence_text, flag_not_known_at_prediction,
                               flag_version_of_target, flag_correlated_above_0.8_with)), row.names = FALSE)
}
