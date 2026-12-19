# =============================================================================
# 14_direction_check.R — Expected direction of each slope vs the fitted slope
#
# Purpose : For every slope in both models, compare
#             - the EXPECTED direction, taken only from the one-at-a-time
#               (pre-fitting) evidence: the weighted correlation with the
#               target for numeric predictors, or the weighted average of the
#               target in the category minus that in the baseline category
#               for indicators; with the rows behind it;
#             - the FITTED direction: the sign of the slope, which holds the
#               other predictors fixed.
#           Flags every slope whose fitted sign differs from the expected one.
#           Nothing is refitted.
# Inputs  : data/processed/scf2025_households.csv,
#           data/processed/model_regression.rds, data/processed/model_lpm.rds
# Outputs : output/tables/slope_direction_check.csv
#           output/tables/slope_direction_support.csv
# =============================================================================

library(readr)
library(dplyr)

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE) %>%
  mutate(INCOME_LOG1P = log1p(INCOME), edcl = substr(EDCL, 1, 1), occ = substr(OCCAT1, 1, 1))
fits <- list(RETQLIQ = readRDS("data/processed/model_regression.rds"),
             HRETQLIQ = readRDS("data/processed/model_lpm.rds"))

wmean <- function(y, w) sum(w * y) / sum(w)
wcor  <- function(x, y, w) cov.wt(cbind(x, y), wt = w, cor = TRUE)$cor[1, 2]

# Each slope: how to compute its one-at-a-time evidence
indicator_def <- list(
  edu_hs       = c("edcl", "2", "1"), edu_somecoll = c("edcl", "3", "1"), edu_bachelor = c("edcl", "4", "1"),
  work_selfemp = c("occ", "2", "1"),  work_retired = c("occ", "3", "1"),  work_notwork = c("occ", "4", "1"),
  MARRIED      = c("MARRIED", "1", "0"), HOUSECL = c("HOUSECL", "1", "0"))

rows <- list()
for (tg in names(fits)) {
  y <- d[[tg]]
  b <- coef(fits[[tg]])[-1]
  for (term in names(b)) {
    if (term %in% names(indicator_def)) {
      def <- indicator_def[[term]]
      g1 <- as.character(d[[def[1]]]) == def[2]; g0 <- as.character(d[[def[1]]]) == def[3]
      ev <- wmean(y[g1], d$WGT[g1]) - wmean(y[g0], d$WGT[g0])
      ev_text <- sprintf("category minus baseline, weighted %s: %s (%d rows) vs %s (%d rows)",
                         ifelse(tg == "RETQLIQ", "mean balance", "share with an account"),
                         ifelse(tg == "RETQLIQ", scales::dollar(wmean(y[g1], d$WGT[g1]), accuracy = 1),
                                sprintf("%.1f%%", 100 * wmean(y[g1], d$WGT[g1]))), sum(g1),
                         ifelse(tg == "RETQLIQ", scales::dollar(wmean(y[g0], d$WGT[g0]), accuracy = 1),
                                sprintf("%.1f%%", 100 * wmean(y[g0], d$WGT[g0]))), sum(g0))
    } else {
      ev <- wcor(d[[term]], y, d$WGT)
      ev_text <- sprintf("weighted correlation r = %.3f (%d rows)", ev, nrow(d))
    }
    rows[[length(rows) + 1]] <- tibble(
      model = ifelse(tg == "RETQLIQ", "Regression (RETQLIQ, US dollars)", "Linear probability (HRETQLIQ)"),
      term = term, expected_direction = ifelse(ev > 0, "+", "-"), pre_fit_evidence = ev_text,
      fitted_slope = unname(b[[term]]), fitted_direction = ifelse(b[[term]] > 0, "+", "-"),
      came_out_other_way = sign(ev) != sign(b[[term]]))
  }
}
out <- bind_rows(rows)
write_csv(out, "output/tables/slope_direction_check.csv")
message("\n--- Expected (one-at-a-time) vs fitted (holding the others fixed) ---")
print(as.data.frame(out %>% select(model, term, expected_direction, fitted_direction, came_out_other_way, pre_fit_evidence)),
      row.names = FALSE, right = FALSE)
message("\nSlopes that came out the other way: ", sum(out$came_out_other_way), " of ", nrow(out))

# --- Supporting facts for the slopes that came out the other way ------------------
# Other predictors that differ between the groups being compared, so a reader
# can see what "holding the other predictors fixed" removes. Weighted.
support <- bind_rows(
  d %>% filter(occ %in% c("1", "3", "4")) %>%
    mutate(group = c("1" = "OCCAT1 1: works for someone else", "3" = "OCCAT1 3: retired/disabled or not working and 65+",
                     "4" = "OCCAT1 4: other not working, mainly under 65")[occ]) %>%
    group_by(group) %>%
    summarise(rows = n(), mean_AGE_years = wmean(AGE, WGT), mean_INCOME_usd = wmean(INCOME, WGT),
              share_bachelor_or_higher = wmean(edcl == "4", WGT), share_married = wmean(MARRIED, WGT),
              .groups = "drop"),
  tibble(group = c("KIDS vs MARRIED (weighted r)", "KIDS vs AGE (weighted r)"), rows = nrow(d),
         mean_AGE_years = NA, mean_INCOME_usd = NA, share_bachelor_or_higher = NA, share_married = NA,
         r = c(wcor(d$KIDS, d$MARRIED, d$WGT), wcor(d$KIDS, d$AGE, d$WGT)))
)
write_csv(support, "output/tables/slope_direction_support.csv")
message("\n--- Supporting facts ---"); print(as.data.frame(support), row.names = FALSE)
