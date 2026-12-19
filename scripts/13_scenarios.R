# =============================================================================
# 13_scenarios.R — Predictions from both models for the owner's three cases
#
# Purpose : Predict RETQLIQ (regression) and the probability that HRETQLIQ = 1
#           (linear probability model) for three cases the decision-maker
#           would ask about (owner's values, 2026-12-17). Predictions are not
#           trimmed, rounded or capped in the saved table. Also counts the
#           surveyed households that share each case's categories, so the
#           reader can see how much data sits near each case.
# Inputs  : data/processed/model_regression.rds (11_regression.R),
#           data/processed/model_lpm.rds (12_lpm.R),
#           data/processed/scf2025_households.csv
# Outputs : output/tables/scenario_predictions.csv (one table: both models, every case)
#           output/tables/scenario_range_check.csv
#           output/tables/scenario_worked_case2.csv
# =============================================================================

library(readr)
library(dplyr)

fit_reg <- readRDS("data/processed/model_regression.rds")
fit_lpm <- readRDS("data/processed/model_lpm.rds")
d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)

# --- 1. The three cases (owner's values) ---------------------------------------
cases <- tibble::tribble(
  ~case, ~description,                 ~AGE, ~INCOME, ~EDCL, ~OCCAT1, ~MARRIED, ~KIDS, ~HOUSECL,
  1,     "Young professional",           28,   85000,     4,       1,        0,     0,        0,
  2,     "Mid-career family",            45,  160000,     4,       1,        1,     2,        1,
  3,     "Self-employed pre-retiree",    60,  120000,     2,       2,        1,     0,        1
)

# Same predictor columns the models were fitted with
newdata <- cases %>%
  mutate(INCOME_LOG1P = log1p(INCOME),
         edu_hs = as.integer(EDCL == 2), edu_somecoll = as.integer(EDCL == 3), edu_bachelor = as.integer(EDCL == 4),
         work_selfemp = as.integer(OCCAT1 == 2), work_retired = as.integer(OCCAT1 == 3), work_notwork = as.integer(OCCAT1 == 4))
stopifnot(all(attr(terms(fit_reg), "term.labels") %in% names(newdata)),
          all(attr(terms(fit_lpm), "term.labels") %in% names(newdata)))

# --- 2. Predictions ---------------------------------------------------------------------
out <- cases %>%
  mutate(predicted_RETQLIQ_usd = unname(predict(fit_reg, newdata = newdata)),
         predicted_probability_HRETQLIQ_1 = unname(predict(fit_lpm, newdata = newdata)),
         predicted_class_at_0.5 = ifelse(predicted_probability_HRETQLIQ_1 >= 0.5, "yes (1)", "no (0)"),
         balance_below_0 = predicted_RETQLIQ_usd < 0,
         probability_outside_0_1 = predicted_probability_HRETQLIQ_1 < 0 | predicted_probability_HRETQLIQ_1 > 1)

# --- 3. Surveyed households sharing each case's categories --------------------------------
# Same EDCL, OCCAT1, MARRIED, HOUSECL and age group (AGECL), any income or kids.
age_group <- function(a) cut(a, c(-Inf, 34, 44, 54, 64, 74, Inf), labels = c("1", "2", "3", "4", "5", "6"))
d <- d %>% mutate(edcl = substr(EDCL, 1, 1), occ = substr(OCCAT1, 1, 1), agecl = substr(AGECL, 1, 1))
out$surveyed_rows_same_categories <- vapply(seq_len(nrow(cases)), function(i) {
  sum(d$edcl == cases$EDCL[i] & d$occ == cases$OCCAT1[i] & d$MARRIED == cases$MARRIED[i] &
      d$HOUSECL == cases$HOUSECL[i] & d$agecl == as.character(age_group(cases$AGE[i])))
}, integer(1))

# --- 4. Is every predictor value inside the range seen in the data? -------------
# Numeric predictors: compare with the minimum and maximum in the processed
# data. Categorical and 0/1 predictors: check the value occurs in the data.
# A value outside the range means the prediction reaches beyond the data.
# No prediction is adjusted.
rng <- tibble(predictor = c("AGE", "INCOME", "INCOME_LOG1P", "KIDS"),
              data_min = c(min(d$AGE), min(d$INCOME), min(log1p(d$INCOME)), min(d$KIDS)),
              data_max = c(max(d$AGE), max(d$INCOME), max(log1p(d$INCOME)), max(d$KIDS)))
seen <- list(EDCL = unique(as.integer(d$edcl)), OCCAT1 = unique(as.integer(d$occ)),
             MARRIED = unique(d$MARRIED), HOUSECL = unique(d$HOUSECL))
range_check <- bind_rows(lapply(seq_len(nrow(cases)), function(i) {
  num <- rng %>% mutate(case = cases$case[i], value = unlist(newdata[i, predictor]),
                        inside = value >= data_min & value <= data_max)
  cat_ <- tibble(case = cases$case[i], predictor = names(seen),
                 value = vapply(names(seen), function(v) as.numeric(cases[[v]][i]), 0),
                 data_min = vapply(seen, min, 0), data_max = vapply(seen, max, 0),
                 inside = vapply(names(seen), function(v) cases[[v]][i] %in% seen[[v]], TRUE))
  bind_rows(num, cat_)
})) %>% select(case, predictor, value, data_min, data_max, inside)
write_csv(range_check, "output/tables/scenario_range_check.csv")
out <- out %>% left_join(range_check %>% group_by(case) %>%
                           summarise(predictors_outside_data_range = paste(predictor[!inside], collapse = ", "),
                                     .groups = "drop"), by = "case") %>%
  mutate(predictors_outside_data_range = ifelse(predictors_outside_data_range == "", "none", predictors_outside_data_range),
         reaches_beyond_data = predictors_outside_data_range != "none")
message("\n--- Range check (inside = value within the data's min-max, or category seen in the data) ---")
print(as.data.frame(range_check), row.names = FALSE)

# --- 5. Arithmetic from the fitted equations for one case (case 2) ------------------
worked_case <- 2
steps <- function(fit, model) {
  b <- coef(fit); x <- c("(Intercept)" = 1, unlist(newdata[newdata$case == worked_case, names(b)[-1]]))
  tibble(model = model, term = names(b), value = unname(x[names(b)]), estimate = unname(b),
         estimate_x_value = unname(x[names(b)] * b)) %>%
    mutate(running_total = cumsum(estimate_x_value))
}
arith <- bind_rows(steps(fit_reg, "Regression: RETQLIQ, US dollars"),
                   steps(fit_lpm, "Linear probability: P(HRETQLIQ = 1)"))
stopifnot(abs(sum(arith$estimate_x_value[arith$model == "Regression: RETQLIQ, US dollars"]) -
              out$predicted_RETQLIQ_usd[out$case == worked_case]) < 1e-6,
          abs(sum(arith$estimate_x_value[arith$model == "Linear probability: P(HRETQLIQ = 1)"]) -
              out$predicted_probability_HRETQLIQ_1[out$case == worked_case]) < 1e-12)
write_csv(arith, "output/tables/scenario_worked_case2.csv")
message("\n--- Case ", worked_case, " worked out from the fitted equations ---")
print(as.data.frame(arith), row.names = FALSE, digits = 10)

write_csv(out, "output/tables/scenario_predictions.csv")
message("\n--- Scenario predictions ---")
print(as.data.frame(out %>% select(case, description, predicted_RETQLIQ_usd, predicted_probability_HRETQLIQ_1,
                                   predicted_class_at_0.5, reaches_beyond_data, predictors_outside_data_range,
                                   surveyed_rows_same_categories)), row.names = FALSE, digits = 8)
