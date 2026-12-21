# =============================================================================
# 11_regression.R — Regression problem: predict RETQLIQ (US dollars)
#
# Purpose : Fit a linear regression of RETQLIQ (retirement account balance,
#           US dollars, 2025) on the owner's chosen predictors, using all rows
#           of the processed data, weighted by WGT (owner's decision,
#           2026-12-17; see documentation/predictive_problem.md). The model is
#           judged on the same rows it is fitted to (course rule for Part 8).
#           Predictors (owner's choice): AGE, INCOME, EDCL, OCCAT1, MARRIED,
#           KIDS, HOUSECL. EDCL and OCCAT1 enter as 0/1 indicators; the first
#           category of each is the baseline.
# Inputs  : data/processed/scf2025_households.csv, scripts/style.R
# Outputs : data/processed/model_regression.rds (fitted model)
#           output/tables/regression_estimates.csv
#           output/tables/regression_equation.txt
#           output/tables/regression_fit.csv
#           output/tables/regression_missing_rows.csv, regression_baselines.csv,
#           regression_worked_rows.csv
#           output/figures/fig07_reg_predicted_vs_actual .png/.pdf
#           output/figures/fig08_reg_errors_vs_predicted .png/.pdf
# =============================================================================

library(readr)
library(dplyr)
library(ggplot2)
source("scripts/style.R")

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)

# --- 1. Predictors ------------------------------------------------------------------
# Categorical predictors become 0/1 indicator columns (listed in the codebook).
m <- d %>%
  mutate(
    edu_hs       = as.integer(substr(EDCL, 1, 1) == "2"),   # high school diploma or GED
    edu_somecoll = as.integer(substr(EDCL, 1, 1) == "3"),   # some college or associate degree
    edu_bachelor = as.integer(substr(EDCL, 1, 1) == "4"),   # bachelor's degree or higher
    work_selfemp = as.integer(substr(OCCAT1, 1, 1) == "2"), # self-employed/partnership
    work_retired = as.integer(substr(OCCAT1, 1, 1) == "3"), # retired/disabled, or not working and 65+
    work_notwork = as.integer(substr(OCCAT1, 1, 1) == "4")  # other not working, mainly under 65
  )
stopifnot(sum(m$edu_bachelor) == 2127, sum(m$work_selfemp) == 932,
          all(m$edu_hs + m$edu_somecoll + m$edu_bachelor <= 1),
          all(m$work_selfemp + m$work_retired + m$work_notwork <= 1))

predictors <- c("AGE", "INCOME", "edu_hs", "edu_somecoll", "edu_bachelor",
                "work_selfemp", "work_retired", "work_notwork", "MARRIED", "KIDS", "HOUSECL")
# Codebook name and label for each term, for the table and the equation
labels <- c(
  "(Intercept)" = "Intercept",
  AGE          = "AGE (age of reference person, years)",
  INCOME       = "INCOME (household income in 2024, US dollars)",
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
units <- c("(Intercept)" = "US dollars", AGE = "US dollars per year of age",
           INCOME = "US dollars of balance per US dollar of income", KIDS = "US dollars per child")

# --- 1b. Rows left out for missing values --------------------------------------
# lm() drops any row with a missing value in the target, a predictor or the
# weight. Count them per variable before fitting.
model_vars <- c("RETQLIQ", "AGE", "INCOME", "EDCL", "OCCAT1", "MARRIED", "KIDS", "HOUSECL", "WGT")
na_by_var  <- colSums(is.na(d[model_vars]))
rows_left_out <- sum(!complete.cases(d[model_vars]))
missing_tab <- tibble(variable = model_vars, rows_missing = unname(na_by_var))
write_csv(bind_rows(missing_tab, tibble(variable = "Any of the above (rows left out of the fit)", rows_missing = rows_left_out)),
          "output/tables/regression_missing_rows.csv")
message("Rows left out for missing values: ", rows_left_out,
        if (rows_left_out == 0) " (no model variable has a missing value)" else
          paste0(" (caused by: ", paste(model_vars[na_by_var > 0], collapse = ", "), ")"))

# Baseline (comparison) category of each categorical predictor
baselines <- tibble(predictor = c("EDCL", "OCCAT1"),
                    baseline_category = c("1 = no high school diploma/GED", "1 = work for someone else"),
                    baseline_rows = c(sum(substr(d$EDCL, 1, 1) == "1"), sum(substr(d$OCCAT1, 1, 1) == "1")))
write_csv(baselines, "output/tables/regression_baselines.csv")

# --- 2. Fit (weighted least squares: ordinary linear regression with WGT) --------
fit <- lm(reformulate(predictors, response = "RETQLIQ"), data = m, weights = WGT)
stopifnot(nobs(fit) == nrow(m))                     # every row used; none dropped
saveRDS(fit, "data/processed/model_regression.rds")   # for 13_scenarios.R
m <- m %>% mutate(predicted = fitted(fit), error = RETQLIQ - predicted)

# --- 3. Table of estimates ------------------------------------------------------------
# Standard errors are not reported: lm() with survey weights does not give
# correct survey standard errors, and the task does not ask for them.
est <- tibble(term = names(coef(fit)), label = unname(labels[names(coef(fit))]),
              estimate = unname(coef(fit))) %>%
  mutate(unit = ifelse(term %in% names(units), units[term], "US dollars versus the base group"),
         estimate_rounded = ifelse(term == "INCOME", round(estimate, 4), round(estimate)),
         note = ifelse(term == "INCOME",
                       sprintf("Per $10,000 of income: %s dollars of balance", scales::comma(round(estimate * 1e4))), ""))
write_csv(est %>% select(term, label, estimate, estimate_rounded, unit, note), "output/tables/regression_estimates.csv")
message("\n--- Estimates ---"); print(as.data.frame(est %>% select(term, estimate_rounded, unit, note)), row.names = FALSE)

# --- 4. Fitted equation ------------------------------------------------------------------
b <- coef(fit)
fmt_b <- function(t, x) if (t == "INCOME") sprintf("%.4f", abs(x)) else scales::comma(abs(x), accuracy = 1)
eq <- paste0("Predicted RETQLIQ (retirement account balance, US dollars) =\n    ",
             ifelse(b[[1]] < 0, "-", ""), fmt_b("(Intercept)", b[[1]]), "\n    ",
             paste(vapply(names(b)[-1], function(t)
               sprintf("%s %s x %s", ifelse(b[[t]] < 0, "-", "+"), fmt_b(t, b[[t]]), labels[[t]]), ""),
               collapse = "\n    "))
writeLines(c("Fitted equation: linear regression weighted by WGT, all 4,360 rows. Written by scripts/11_regression.R.", "", eq),
             "output/tables/regression_equation.txt")
cat("\n", eq, "\n", sep = "")

# --- 5. Fit: R-squared, root mean squared error, rows ------------------------------------
w <- m$WGT / sum(m$WGT)
r2        <- summary(fit)$r.squared                 # weighted R-squared
rmse_w    <- sqrt(sum(w * m$error^2))               # weighted: typical error for U.S. households
rmse_u    <- sqrt(mean(m$error^2))                  # unweighted: typical error over sample rows
fit_tab <- tibble::tribble(
  ~measure, ~value, ~unit,
  "Rows used", nobs(fit), "households",
  "Rows left out for missing values", rows_left_out, if (rows_left_out == 0) "none: no model variable has a missing value" else paste("caused by", paste(model_vars[na_by_var > 0], collapse = ", ")),
  "R-squared (weighted)", round(r2, 3), "share of the variation in RETQLIQ explained, 0 to 1",
  "Root mean squared error (weighted)", round(rmse_w), "US dollars",
  "Root mean squared error (unweighted, sample rows)", round(rmse_u), "US dollars",
  "Mean of RETQLIQ (weighted), for scale", round(sum(w * m$RETQLIQ)), "US dollars",
  "Median of RETQLIQ (weighted), for scale", m$RETQLIQ[order(m$RETQLIQ)][which(cumsum(w[order(m$RETQLIQ)]) >= 0.5)[1]], "US dollars",
  "Rows with a predicted balance below $0", sum(m$predicted < 0), "households (impossible predictions)"
)
write_csv(fit_tab, "output/tables/regression_fit.csv")
message("\n--- Fit ---"); print(as.data.frame(fit_tab), row.names = FALSE)

# --- 5b. Three rows worked out step by step -----------------------------------------
# Three rows chosen at random (seed 314) from the processed data. Each
# prediction is rebuilt by hand: intercept + sum of (estimate x value).
set.seed(314)
pick <- sort(sample(nrow(m), 3))
X <- model.matrix(fit)[pick, , drop = FALSE]
worked <- bind_rows(lapply(seq_along(pick), function(i) {
  steps <- tibble(row_in_processed_file = pick[i], YY1 = m$YY1[pick[i]], term = colnames(X),
                  label = unname(labels[colnames(X)]), value = unname(X[i, ]), estimate = unname(coef(fit)),
                  estimate_x_value = unname(X[i, ] * coef(fit))) %>%
    mutate(running_total = cumsum(estimate_x_value))
  stopifnot(abs(sum(steps$estimate_x_value) - m$predicted[pick[i]]) < 1e-6)
  bind_rows(steps, tibble(row_in_processed_file = pick[i], YY1 = m$YY1[pick[i]],
                          term = c("PREDICTED", "ACTUAL", "ERROR (actual - predicted)"),
                          running_total = c(m$predicted[pick[i]], m$RETQLIQ[pick[i]], m$error[pick[i]])))
}))
write_csv(worked, "output/tables/regression_worked_rows.csv")
for (r in pick) {
  w_r <- filter(worked, row_in_processed_file == r)
  message("\n--- Row ", r, " of the processed file (YY1 = ", m$YY1[r], "): EDCL = ", m$EDCL[r],
          "; OCCAT1 = ", m$OCCAT1[r], " ---")
  print(as.data.frame(w_r %>% select(term, value, estimate, estimate_x_value, running_total)), row.names = FALSE)
}

# --- 6. Figures ----------------------------------------------------------------------------
pdf_device <- function(filename, ...) {
  if (capabilities("aqua")) grDevices::quartz(type = "pdf", file = filename, ...)
  else grDevices::pdf(file = filename, ..., encoding = "WinAnsi.enc")
}
save_png_pdf <- function(plot, stem, height = 5) {
  ggsave(file.path("output/figures", paste0(stem, ".png")), plot, width = 6.5, height = height, dpi = 300, bg = "white",
         device = ragg::agg_png)   # PNGs drawn with ragg, named so its version is recorded
  ggsave(file.path("output/figures", paste0(stem, ".pdf")), plot, width = 6.5, height = height, device = pdf_device, bg = "white")
  message("Saved output/figures/", stem, ".png and .pdf")
}
money_signed <- function(x) paste0(ifelse(x < 0, "-$", "$"), scales::comma(abs(round(x, -3))))
# Balances run from $0 to $192 million and predictions can be negative, so both
# dollar axes use a "signed log" scale: close to straight-line below $10,000
# (so $0 and negative values can be drawn) and logarithmic above.
slog <- scales::pseudo_log_trans(sigma = 10000, base = 10)
brk  <- c(-1e8, -1e7, -1e6, -1e5, 0, 1e5, 1e6, 1e7, 1e8)
brk_lab <- c("-$100M", "-$10M", "-$1M", "-$100K", "$0", "$100K", "$1M", "$10M", "$100M")
lims <- range(c(m$RETQLIQ, m$predicted))
cap  <- function(extra) caption_text(nrow(m), width = 95, extra = paste(extra,
  "Model: linear regression of RETQLIQ on AGE, INCOME, EDCL, OCCAT1, MARRIED, KIDS and HOUSECL, weighted by WGT."))

title_07 <- sprintf("Predicted against actual retirement balance: R-squared = %.3f, %s households",
                    r2, scales::comma(nobs(fit)))
title_08 <- sprintf("Prediction errors against predicted retirement balance: root mean squared error = %s, %s households",
                    paste0("$", scales::comma(round(rmse_w))), scales::comma(nobs(fit)))
record_title("fig07_reg_predicted_vs_actual", title_07)   # for the HTML report
record_title("fig08_reg_errors_vs_predicted", title_08)

# Predicted against actual, same scale on both axes so the 45-degree line is at 45 degrees
p07 <- ggplot(m, aes(x = RETQLIQ, y = predicted)) +
  geom_abline(slope = 1, intercept = 0, colour = ink, linetype = "dashed", linewidth = 0.5) +
  geom_point(alpha = 0.25, size = 0.8, colour = single_series) +
  scale_x_continuous(trans = slog, breaks = brk, labels = brk_lab) +
  scale_y_continuous(trans = slog, breaks = brk, labels = brk_lab) +
  coord_equal(xlim = lims, ylim = lims) +
  labs(title = stringr::str_wrap(title_07, 70),
       x = "Actual retirement balance (RETQLIQ, US dollars, signed log scale)",
       y = "Predicted retirement balance\n(US dollars, signed log scale)",
       caption = cap("One dot per household. Dashed 45-degree line = perfect prediction; below it, the model predicts too little.")) +
  theme_project(11)
save_png_pdf(p07, "fig07_reg_predicted_vs_actual", height = 7.2)

# Prediction errors against predicted values
p08 <- ggplot(m, aes(x = predicted, y = error)) +
  geom_hline(yintercept = 0, colour = ink, linetype = "dashed", linewidth = 0.5) +
  geom_point(alpha = 0.25, size = 0.8, colour = single_series) +
  scale_x_continuous(trans = slog, breaks = brk, labels = brk_lab) +
  scale_y_continuous(trans = slog, breaks = brk, labels = brk_lab) +
  labs(title = stringr::str_wrap(title_08, 70),
       x = "Predicted retirement balance (US dollars, signed log scale)",
       y = "Prediction error: actual minus predicted\n(US dollars, signed log scale)",
       caption = cap("One dot per household. Above the dashed line: holds more than predicted. The straight diagonal edge is the households with $0 (error = minus the prediction).")) +
  theme_project(11)
save_png_pdf(p08, "fig08_reg_errors_vs_predicted", height = 5.4)

message("\n11_regression.R: fitted on ", nrow(m), " rows.")
