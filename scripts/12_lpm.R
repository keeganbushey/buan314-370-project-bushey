# =============================================================================
# 12_lpm.R — Classification problem: linear probability model for HRETQLIQ
#
# Purpose : Create the 0/1 target, fit an ordinary linear regression of it on
#           the owner's chosen predictors using all rows (a linear probability
#           model), weighted by WGT like the numeric model, and report:
#           estimates, fitted equation, R-squared, smallest and largest
#           predicted probability, predictions below 0 or above 1, the share
#           of yes rows next to the average predicted probability, the
#           two-by-two table at a 0.5 cut-off, share classified correctly vs
#           always guessing the more common category, and three rows worked
#           out by hand. Predicted probabilities are not trimmed, rounded or
#           capped. No interpretation is written here.
#           Predictors (owner's choice, 2026-12-17): AGE, INCOME_LOG1P
#           (natural log of 1 + INCOME), EDCL, OCCAT1, MARRIED, KIDS, HOUSECL.
# Inputs  : data/processed/scf2025_households.csv, scripts/style.R
# Outputs : data/processed/model_lpm.rds (fitted model)
#           output/tables/lpm_estimates.csv, lpm_equation.txt, lpm_fit.csv,
#           lpm_two_by_two.csv, lpm_missing_rows.csv, lpm_baselines.csv,
#           lpm_worked_rows.csv
#           output/figures/fig09_lpm_predicted_probability .png/.pdf
# =============================================================================

library(readr)
library(dplyr)
library(ggplot2)
source("scripts/style.R")

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)

# --- 1. The 0/1 target and the predictors -------------------------------------------
# Target: 1 = household has quasi-liquid retirement assets (RETQLIQ above $0),
# 0 = otherwise. Built here from RETQLIQ and checked against the publisher's
# HRETQLIQ, which uses the same rule (codebook: HRETQLIQ = (RETQLIQ > 0)).
m <- d %>%
  mutate(
    target       = as.integer(RETQLIQ > 0),
    INCOME_LOG1P = log1p(INCOME),                             # natural log of (1 + INCOME); INCOME >= 0
    edu_hs       = as.integer(substr(EDCL, 1, 1) == "2"),
    edu_somecoll = as.integer(substr(EDCL, 1, 1) == "3"),
    edu_bachelor = as.integer(substr(EDCL, 1, 1) == "4"),
    work_selfemp = as.integer(substr(OCCAT1, 1, 1) == "2"),
    work_retired = as.integer(substr(OCCAT1, 1, 1) == "3"),
    work_notwork = as.integer(substr(OCCAT1, 1, 1) == "4")
  )
stopifnot(identical(m$target, as.integer(m$HRETQLIQ)), all(m$INCOME >= 0),
          sum(m$target == 1) == 2624, sum(m$target == 0) == 1736)

predictors <- c("AGE", "INCOME_LOG1P", "edu_hs", "edu_somecoll", "edu_bachelor",
                "work_selfemp", "work_retired", "work_notwork", "MARRIED", "KIDS", "HOUSECL")
labels <- c(
  "(Intercept)" = "Intercept",
  AGE          = "AGE (age of reference person, years)",
  INCOME_LOG1P = "INCOME_LOG1P (natural log of 1 + household income in 2024, US dollars)",
  edu_hs       = "EDCL = 2 (high school diploma or GED; base: no diploma)",
  edu_somecoll = "EDCL = 3 (some college or associate degree; base: no diploma)",
  edu_bachelor = "EDCL = 4 (bachelor's degree or higher; base: no diploma)",
  work_selfemp = "OCCAT1 = 2 (self-employed/partnership; base: works for someone else)",
  work_retired = "OCCAT1 = 3 (retired/disabled or not working and 65+; base: works for someone else)",
  work_notwork = "OCCAT1 = 4 (other not working, mainly under 65; base: works for someone else)",
  MARRIED      = "MARRIED (1 = married or living with partner)",
  KIDS         = "KIDS (number of children)",
  HOUSECL      = "HOUSECL (1 = owns home)"
)

# --- 2. Rows left out for missing values and baseline categories --------------------
model_vars <- c("RETQLIQ", "AGE", "INCOME", "EDCL", "OCCAT1", "MARRIED", "KIDS", "HOUSECL", "WGT")
na_by_var  <- colSums(is.na(d[model_vars]))
rows_left_out <- sum(!complete.cases(d[model_vars]))
write_csv(bind_rows(tibble(variable = model_vars, rows_missing = unname(na_by_var)),
                    tibble(variable = "Any of the above (rows left out of the fit)", rows_missing = rows_left_out)),
          "output/tables/lpm_missing_rows.csv")
baselines <- tibble(predictor = c("EDCL", "OCCAT1"),
                    baseline_category = c("1 = no high school diploma/GED", "1 = work for someone else"),
                    baseline_rows = c(sum(substr(d$EDCL, 1, 1) == "1"), sum(substr(d$OCCAT1, 1, 1) == "1")))
write_csv(baselines, "output/tables/lpm_baselines.csv")
message("Rows left out for missing values: ", rows_left_out,
        if (rows_left_out == 0) " (no model variable has a missing value)" else
          paste0(" (caused by: ", paste(model_vars[na_by_var > 0], collapse = ", "), ")"))

# --- 3. Fit: ordinary linear regression of the 0/1 target, weighted by WGT ---------
fit <- lm(reformulate(predictors, response = "target"), data = m, weights = WGT)
stopifnot(nobs(fit) == nrow(m))
saveRDS(fit, "data/processed/model_lpm.rds")          # for 13_scenarios.R
m <- m %>% mutate(p = fitted(fit))          # predicted probability: not trimmed, rounded or capped

# --- 4. Estimates and fitted equation ------------------------------------------------
est <- tibble(term = names(coef(fit)), label = unname(labels[names(coef(fit))]), estimate = unname(coef(fit)),
              in_percentage_points = 100 * unname(coef(fit)))
write_csv(est, "output/tables/lpm_estimates.csv")
b <- coef(fit)
eq <- paste0("Predicted probability that HRETQLIQ = 1 (has a retirement account) =\n    ",
             sprintf("%.4f", b[[1]]), "\n    ",
             paste(vapply(names(b)[-1], function(t) sprintf("%s %.4f x %s", ifelse(b[[t]] < 0, "-", "+"), abs(b[[t]]), labels[[t]]), ""),
                   collapse = "\n    "))
writeLines(c("Fitted equation: linear probability model (linear regression of the 0/1 target), weighted by WGT, all rows. Written by scripts/12_lpm.R.", "", eq),
           "output/tables/lpm_equation.txt")
cat("\n", eq, "\n", sep = "")

# --- 5. Fit measures -----------------------------------------------------------------------
w <- m$WGT / sum(m$WGT)
share_yes_w <- sum(w * m$target); avg_p_w <- sum(w * m$p)
share_yes_u <- mean(m$target);    avg_p_u <- mean(m$p)
stopifnot(abs(share_yes_w - avg_p_w) < 1e-10)   # a weighted linear regression with an intercept makes these equal

m <- m %>% mutate(pred_yes = as.integer(p >= 0.5))
correct_w <- sum(w * (m$pred_yes == m$target)); correct_u <- mean(m$pred_yes == m$target)
base_w <- max(share_yes_w, 1 - share_yes_w);    base_u <- max(share_yes_u, 1 - share_yes_u)
common_w <- ifelse(share_yes_w >= 0.5, "yes", "no"); common_u <- ifelse(share_yes_u >= 0.5, "yes", "no")

fit_tab <- tibble::tribble(
  ~measure, ~weighted_by_WGT, ~unweighted_rows,
  "Rows used", nobs(fit), nobs(fit),
  "Rows left out for missing values", rows_left_out, rows_left_out,
  "R-squared", summary(fit)$r.squared, NA,
  "Smallest predicted probability", min(m$p), min(m$p),
  "Largest predicted probability", max(m$p), max(m$p),
  "Predictions below 0 (rows)", NA, sum(m$p < 0),
  "Predictions above 1 (rows)", NA, sum(m$p > 1),
  "Predictions below 0 or above 1 (rows)", NA, sum(m$p < 0 | m$p > 1),
  "Predictions below 0 or above 1 (share)", sum(w * (m$p < 0 | m$p > 1)), mean(m$p < 0 | m$p > 1),
  "Share of yes rows (HRETQLIQ = 1)", share_yes_w, share_yes_u,
  "Average predicted probability", avg_p_w, avg_p_u,
  "Share classified correctly (cut-off 0.5)", correct_w, correct_u,
  paste0("Share correct by always guessing the more common category (weighted: ", common_w, "; unweighted: ", common_u, ")"), base_w, base_u
)
write_csv(fit_tab, "output/tables/lpm_fit.csv")
message("\n--- Fit ---"); print(as.data.frame(fit_tab), row.names = FALSE, digits = 6)

# Two-by-two table: rows, and weighted share of all households
tbt <- m %>%
  mutate(Actual = ifelse(target == 1, "Actual yes (1)", "Actual no (0)"),
         Predicted = ifelse(pred_yes == 1, "Predicted yes (0.5 or more)", "Predicted no (below 0.5)")) %>%
  group_by(Actual, Predicted) %>%
  summarise(rows = n(), weighted_share_of_households = sum(WGT) / sum(m$WGT), .groups = "drop") %>%
  arrange(desc(Actual), desc(Predicted))
stopifnot(sum(tbt$rows) == nrow(m))
write_csv(tbt, "output/tables/lpm_two_by_two.csv")
message("\n--- Two-by-two ---"); print(as.data.frame(tbt), row.names = FALSE)

# --- 6. Three rows worked out step by step (same rows as 11_regression.R) ---------
set.seed(314)
pick <- sort(sample(nrow(m), 3))
X <- model.matrix(fit)[pick, , drop = FALSE]
worked <- bind_rows(lapply(seq_along(pick), function(i) {
  steps <- tibble(row_in_processed_file = pick[i], YY1 = m$YY1[pick[i]], term = colnames(X),
                  label = unname(labels[colnames(X)]), value = unname(X[i, ]), estimate = unname(coef(fit)),
                  estimate_x_value = unname(X[i, ] * coef(fit))) %>%
    mutate(running_total = cumsum(estimate_x_value))
  stopifnot(abs(sum(steps$estimate_x_value) - m$p[pick[i]]) < 1e-10)
  bind_rows(steps, tibble(row_in_processed_file = pick[i], YY1 = m$YY1[pick[i]],
                          term = c("PREDICTED PROBABILITY", "PREDICTED CLASS (1 if 0.5 or more)", "ACTUAL"),
                          running_total = c(m$p[pick[i]], m$pred_yes[pick[i]], m$target[pick[i]])))
}))
write_csv(worked, "output/tables/lpm_worked_rows.csv")
for (r in pick) {
  message("\n--- Row ", r, " (YY1 = ", m$YY1[r], "): INCOME = ", scales::comma(m$INCOME[r]), " ---")
  print(as.data.frame(worked %>% filter(row_in_processed_file == r) %>%
                        select(term, value, estimate, estimate_x_value, running_total)), row.names = FALSE, digits = 6)
}

# --- 7. Figure: predicted probability for actual yes rows and actual no rows -------
pdf_device <- function(filename, ...) {
  if (capabilities("aqua")) grDevices::quartz(type = "pdf", file = filename, ...)
  else grDevices::pdf(file = filename, ..., encoding = "WinAnsi.enc")
}
pl <- m %>%
  mutate(actual = factor(ifelse(target == 1, "Actual yes: has a retirement account (HRETQLIQ = 1)",
                                "Actual no: no retirement account (HRETQLIQ = 0)"),
                         levels = c("Actual yes: has a retirement account (HRETQLIQ = 1)",
                                    "Actual no: no retirement account (HRETQLIQ = 0)")),
         hret = as_cat(target, "HRETQLIQ")) %>%
  group_by(actual) %>% mutate(w_panel = 100 * WGT / sum(WGT)) %>% ungroup()     # each panel sums to 100%
n_panel <- table(pl$actual)
title_09 <- sprintf(paste(
  "Predicted probability of having a retirement account, by actual outcome: %.1f%% classified",
  "correctly at the 0.5 cut-off vs %.1f%% by always guessing \"%s\" (weighted)"),
  100 * correct_w, 100 * base_w, common_w)
record_title("fig09_lpm_predicted_probability", title_09)   # for the HTML report
p09 <- ggplot(pl, aes(x = p, weight = w_panel, fill = hret)) +
  geom_histogram(binwidth = 0.05, boundary = 0, colour = "white", linewidth = 0.2) +
  geom_vline(xintercept = 0.5, colour = ink, linetype = "dashed") +
  geom_vline(xintercept = c(0, 1), colour = muted, linewidth = 0.3) +
  facet_wrap(~ actual, ncol = 1,
             labeller = as_labeller(setNames(paste0(names(n_panel), " (n=", scales::comma(as.integer(n_panel)), ")"),
                                             names(n_panel)))) +
  scale_fill_cat("HRETQLIQ", guide = "none") +
  scale_x_continuous(breaks = c(-1.2, -0.8, -0.4, 0, 0.5, 1, 1.4, 1.8), labels = function(x) sprintf("%.1f", x)) +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(title = stringr::str_wrap(title_09, 70),
       x = "Predicted probability (not trimmed or capped)",
       y = "Share of the panel's households\n(%, weighted)",
       caption = caption_text(nrow(m), width = 95, extra = paste(
         "Dashed line = 0.5 cut-off (0.5 or more = predicted yes); grey lines mark 0 and 1. Each panel sums to 100%; bars 0.05 wide.",
         "Model: linear regression of HRETQLIQ (1 = yes) on AGE, log(1 + INCOME), EDCL, OCCAT1, MARRIED, KIDS and HOUSECL, weighted by WGT."))) +
  theme_project(11)
for (ext in c("png", "pdf")) {
  f <- file.path("output/figures", paste0("fig09_lpm_predicted_probability.", ext))
  if (ext == "png") ggsave(f, p09, width = 6.5, height = 5.6, dpi = 300, bg = "white",
                          device = ragg::agg_png)   # PNGs drawn with ragg, named so its version is recorded
  else ggsave(f, p09, width = 6.5, height = 5.6, device = pdf_device, bg = "white")
}
message("Saved output/figures/fig09_lpm_predicted_probability.png and .pdf")
message("\n12_lpm.R: fitted on ", nobs(fit), " rows.")
