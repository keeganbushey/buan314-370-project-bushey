# =============================================================================
# 16_report_assets.R — Figures and numbers for the static report (Overleaf)
#
# Purpose : Prepare everything the LaTeX report in report/static/ needs that
#           comes from the analysis, so no number in the report is typed by
#           hand:
#             (1) copy the nine report figures (PDF) into report/static/figures/;
#             (2) write report/static/numbers.tex: one LaTeX command per number
#                 the report quotes (e.g. \NoAcctPct = 45.5\%), each read from
#                 a file in output/tables/ or from documentation/wrangling_log.md
#                 (facts about the source go through output/tables/source_facts.csv);
#             (3) write the report's tables to report/static/tables/, each built
#                 from a file in output/tables/;
#             (4) write Appendices A-C to report/static/appendices/ from the
#                 codebook, the wrangling log and the README's AI-use statement;
#             (5) zip report/static/ into output/report_overleaf.zip, the file
#                 to upload to Overleaf (New Project > Upload Project).
#           Changes no data.
# Inputs  : output/figures/fig01..fig09 *.pdf, output/tables/*.csv,
#           documentation/codebook.md, documentation/wrangling_log.md, README.md,
#           documentation/data_provenance.md (for source_facts.csv),
#           data/processed/scf2025_households.csv
# Outputs : report/static/figures/*.pdf, report/static/numbers.tex,
#           report/static/tables/{key_variables,groups,confusion,cases}.tex,
#           report/static/appendices/{codebook,wrangling,ai_use}.tex,
#           output/tables/key_variables.csv, output/tables/source_facts.csv,
#           output/report_overleaf.zip
# =============================================================================

library(readr)
library(dplyr)

tab <- function(f) read_csv(file.path("output/tables", f), show_col_types = FALSE)
d   <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)

# --- 1. Figures ------------------------------------------------------------------
fig_dir <- "report/static/figures"
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
figs <- sort(list.files("output/figures", pattern = "^fig0[1-9]_.*\\.pdf$", full.names = TRUE))
stopifnot(length(figs) == 9)
invisible(file.copy(figs, fig_dir, overwrite = TRUE, copy.date = FALSE))

# --- 2. Number formatting -------------------------------------------------------
pct   <- function(x, k = 1) paste0(formatC(x, format = "f", digits = k), "\\%")
# {,} keeps a thousands comma from adding a space inside an equation
num   <- function(x, k = 0) gsub(",", "{,}", formatC(x, format = "f", digits = k, big.mark = ","), fixed = TRUE)
usd   <- function(x) paste0(ifelse(x < 0, "\\ensuremath{-}", ""), "\\$", num(abs(round(x))))   # works in text and in equations
macros <- character()
mac <- function(name, value) {
  stopifnot(grepl("^[A-Za-z]+$", name), !name %in% names(macros), length(value) == 1, !is.na(value))
  macros[[name]] <<- value
}
cell <- function(t, row_pattern, col) {
  r <- grep(row_pattern, t[[1]])
  stopifnot(length(r) == 1)
  t[[col]][r]
}

# --- 3. Sample: rows from the wrangling log, savers from q01 -------------------------
# Every number in the report comes from a file in output/tables/ or from the wrangling log.
wl_lines <- readLines("documentation/wrangling_log.md", warn = FALSE)
wl_hdr <- grep("^\\| Step \\|", wl_lines)[1]; stopifnot(!is.na(wl_hdr))
wl_rows <- wl_lines[(wl_hdr + 2):length(wl_lines)]; wl_rows <- wl_rows[seq_len(which(!grepl("^\\|", wl_rows))[1] - 1)]
wl_cells <- lapply(wl_rows, function(r) trimws(strsplit(sub("^\\|", "", sub("\\|$", "", r)), "\\|")[[1]]))
wl_names <- trimws(strsplit(sub("^\\|", "", sub("\\|$", "", wl_lines[wl_hdr])), "\\|")[[1]])
wl_get <- function(step, col) wl_cells[[which(vapply(wl_cells, `[`, "", 1) == as.character(step))]][match(col, wl_names)]
as_n <- function(x) as.numeric(gsub(",", "", x))
raw_rows <- as_n(wl_get(1, "Rows before")); households <- as_n(wl_get(1, "Rows after"))
stopifnot(households == as_n(wl_get(length(wl_cells), "Rows after")))          # no later step changed the rows
mac("Households", num(households))
mac("RawRows", num(raw_rows))
q01 <- tab("q01_no_balance_overall.csv")
stopifnot(sum(q01[[2]]) == households)
mac("Holders", num(q01[[2]][q01[[1]] == 1]))
mac("NonHolders", num(q01[[2]][q01[[1]] == 0]))

# --- 4. Overall (q01, q02) -------------------------------------------------------
mac("NoAcctPct",  pct(q01[[3]][q01[[1]] == 0]))
mac("HasAcctPct", pct(q01[[3]][q01[[1]] == 1]))
mac("NoAcctMillions",  num(q01[[5]][q01[[1]] == 0], 1))
mac("HasAcctMillions", num(q01[[5]][q01[[1]] == 1], 1))
q02 <- tab("q02_balance_distribution_holders.csv")
mac("HolderPTwentyFive", usd(cell(q02, "^25th", 2)))
mac("HolderMedian",      usd(cell(q02, "^median", 2)))
mac("HolderPSeventyFive", usd(cell(q02, "^75th", 2)))
mac("HolderPNinety",     usd(cell(q02, "^90th", 2)))
mac("HolderMean",        usd(cell(q02, "^mean of", 2)))
mac("HolderMeanOverMedian", num(cell(q02, "^mean divided", 2), 1))

# --- 5. Groups (q03-q08): % with no account, and median among holders --------------
grp <- function(f, prefix, labels) {
  t <- tab(f)
  for (i in seq_along(labels)) {
    mac(paste0(prefix, labels[i], "NoAcct"), pct(t[[4]][i]))
    mac(paste0(prefix, labels[i], "Median"), usd(t[[7]][i]))
    mac(paste0(prefix, labels[i], "Rows"),   num(t[[2]][i]))
  }
}
grp("q03_by_age.csv",          "Age",  c("UnderThirtyFive", "ThirtyFive", "FortyFive", "FiftyFive", "SixtyFive", "SeventyFive"))
grp("q04_by_income.csv",       "Inc",  c("Bottom", "Second", "Middle", "Fourth", "Ninety", "Top"))
grp("q05_by_education.csv",    "Edu",  c("NoDiploma", "HighSchool", "SomeCollege", "Bachelor"))
grp("q06_by_work_status.csv",  "Work", c("Employee", "SelfEmp", "Retired", "NotWorking"))
grp("q07_by_marital_status.csv", "Mar", c("Single", "Married"))
grp("q08_by_homeownership.csv",  "Home", c("Renter", "Owner"))

# Shares WITH an account by education (Figure 3), and the gap
f3 <- tab("fig03_education_retirement_share_data.csv")
mac("EduNoDiplomaHas", pct(f3[[4]][1])); mac("EduHighSchoolHas", pct(f3[[4]][2]))
mac("EduSomeCollegeHas", pct(f3[[4]][3])); mac("EduBachelorHas", pct(f3[[4]][4]))
mac("EduHasGap", num(f3[[4]][4] - f3[[4]][1], 1))

# --- 6. Dollar concentration (q09, Figure 2) ---------------------------------------
q09 <- tab("q09_dollar_concentration_by_income.csv")
mac("TopTenDollarPct",    pct(q09[[4]][6]))
mac("TopTwentyDollarPct", pct(q09[[4]][5] + q09[[4]][6]))
mac("BottomFortyDollarPct", pct(q09[[4]][1] + q09[[4]][2]))
mac("BottomFortyHouseholdPct", pct(q09[[3]][1] + q09[[3]][2]))
mac("TopTenDollarRatio", num(q09[[5]][6], 1))

# --- 7. Figure 4: medians among holders, degree vs no degree (fig04_median_by_degree.csv) ----
f4m <- tab("fig04_median_by_degree.csv"); stopifnot(nrow(f4m) == 2, startsWith(f4m[[1]][1], "Bachelor"))
mac("DegreeMedian", usd(f4m[[3]][1])); mac("NoDegreeMedian", usd(f4m[[3]][2]))
mac("DegreeMedianRatio", num(f4m[[4]][1], 1))
mac("DegreeHolderRows", num(f4m[[2]][1])); mac("NoDegreeHolderRows", num(f4m[[2]][2]))

# --- 8. Figure 5: age x homeownership ------------------------------------------------
f5 <- tab("fig05_age_homeownership_retirement_share_data.csv")
r55o <- f5[f5[[1]] == "55–64" & f5[[2]] == "Owns", ]; r55n <- f5[f5[[1]] == "55–64" & f5[[2]] == "Does not own", ]
mac("FiftyFiveOwnerHas", pct(r55o[[5]])); mac("FiftyFiveOwnerRows", num(r55o[[3]]))
mac("FiftyFiveRenterHas", pct(r55n[[5]])); mac("FiftyFiveRenterRows", num(r55n[[3]]))
mac("OwnerGapMin", num(min(f5[[7]]), 0)); mac("OwnerGapMax", num(max(f5[[7]]), 0))

# Weighted mean age by homeownership (owners are older, so Figure 5 splits by age)
f5a <- tab("fig05_mean_age_by_homeownership.csv")
mac("OwnerMeanAge",  num(f5a[[3]][f5a[[1]] == "Owns"]))
mac("RenterMeanAge", num(f5a[[3]][f5a[[1]] == "Does not own"]))

# --- 9. Figure 6: self-employed vs employees under 65 --------------------------------
f6 <- tab("fig06_no_balance_age_by_work_status_data.csv")
g <- function(a, w) f6[[4]][f6[[1]] == a & f6[[2]] == w]
mac("FiftyFiveSelfEmpNoAcct", pct(g("55–64", "Self-employed/partnership")))
mac("FiftyFiveEmployeeNoAcct", pct(g("55–64", "Works for someone else")))
mac("FiftyFiveSelfEmpRows", num(f6[[3]][f6[[1]] == "55–64" & f6[[2]] == "Self-employed/partnership"]))
mac("FiftyFiveEmployeeRows", num(f6[[3]][f6[[1]] == "55–64" & f6[[2]] == "Works for someone else"]))

# --- 10. Figure 1: correlations ---------------------------------------------------------
cm <- tab("correlation_matrix_unrounded.csv")
mac("IncGroupCorrHas", num(cm$INCCAT[cm$variable == "HRETQLIQ"], 2))
mac("IncGroupCorrBal", num(cm$INCCAT[cm$variable == "RETQLIQ"], 2))

# --- 11. Regression ------------------------------------------------------------------------
rf <- tab("regression_fit.csv"); re <- tab("regression_estimates.csv")
mac("RegRsq", num(cell(rf, "^R-squared", 2), 3))
mac("RegRsqPct", pct(100 * cell(rf, "^R-squared", 2), 0))
mac("RegRMSE", usd(cell(rf, "^Root mean squared error \\(weighted", 2)))
mac("RegMean", usd(cell(rf, "^Mean of", 2)))
mac("RegMedian", usd(cell(rf, "^Median of", 2)))
mac("RegNegative", num(cell(rf, "below \\$0", 2)))
est <- function(t) setNames(t$estimate, t$term)
b <- est(re)
mac("RegIntercept", usd(b[["(Intercept)"]]))
inc_note <- re$note[re$term == "INCOME"]                                  # "Per $10,000 of income: 4,847 dollars of balance"
inc_step <- as_n(sub("^Per \\$([0-9,]+) of income.*", "\\1", inc_note)); stopifnot(!is.na(inc_step))
mac("RegAge", usd(b[["AGE"]])); mac("RegIncomeTenK", usd(as_n(sub(".*: ([0-9,]+) dollars.*", "\\1", inc_note))))
mac("RegIncomePerDollar", num(b[["INCOME"]], 4))
mac("RegHighSchool", usd(b[["edu_hs"]])); mac("RegSomeCollege", usd(b[["edu_somecoll"]]))
mac("RegBachelor", usd(b[["edu_bachelor"]])); mac("RegSelfEmp", usd(b[["work_selfemp"]]))
mac("RegRetired", usd(abs(b[["work_retired"]]))); mac("RegNotWorking", usd(b[["work_notwork"]]))
mac("RegMarried", usd(b[["MARRIED"]])); mac("RegKids", usd(abs(b[["KIDS"]])))
mac("RegHome", usd(b[["HOUSECL"]]))

# --- 12. Linear probability model --------------------------------------------------------
lf <- tab("lpm_fit.csv"); le <- tab("lpm_estimates.csv"); l2 <- tab("lpm_two_by_two.csv")
lw <- function(p) cell(lf, p, 2); lu <- function(p) cell(lf, p, 3)
mac("LpmRsq", num(lw("^R-squared"), 3))
mac("LpmCorrect", pct(100 * lw("^Share classified correctly")))
mac("LpmMajority", pct(100 * lw("^Share correct by always")))
mac("LpmOutsideRows", num(lu("^Predictions below 0 or above 1 \\(rows")))
mac("LpmOutsideRowPct", pct(100 * lu("^Predictions below 0 or above 1 \\(share")))
mac("LpmOutsideWeightedPct", pct(100 * lw("^Predictions below 0 or above 1 \\(share")))
mac("LpmMin", num(lw("^Smallest"), 2)); mac("LpmMax", num(lw("^Largest"), 2))
tt <- function(a, p) l2[grepl(a, l2$Actual) & grepl(p, l2$Predicted), ]
mac("LpmYesYesPct", pct(100 * tt("yes", "yes")$weighted_share_of_households))
mac("LpmYesNoPct",  pct(100 * tt("yes", "no")$weighted_share_of_households))
mac("LpmNoYesPct",  pct(100 * tt("no", "yes")$weighted_share_of_households))
mac("LpmNoNoPct",   pct(100 * tt("no", "no")$weighted_share_of_households))
mac("LpmYesYesRows", num(tt("yes", "yes")$rows)); mac("LpmYesNoRows", num(tt("yes", "no")$rows))
mac("LpmNoYesRows", num(tt("no", "yes")$rows));   mac("LpmNoNoRows", num(tt("no", "no")$rows))
p <- setNames(le$in_percentage_points, le$term); pb <- setNames(le$estimate, le$term)
pp <- function(x) num(abs(x), 1)
mac("LpmAge", num(abs(p[["AGE"]]), 2)); mac("LpmDoubleIncome", pp(p[["INCOME_LOG1P"]] * log(2)))
mac("LpmHighSchool", pp(p[["edu_hs"]])); mac("LpmSomeCollege", pp(p[["edu_somecoll"]]))
mac("LpmBachelor", pp(p[["edu_bachelor"]])); mac("LpmSelfEmp", pp(p[["work_selfemp"]]))
mac("LpmRetired", pp(p[["work_retired"]])); mac("LpmNotWorking", pp(p[["work_notwork"]]))
mac("LpmMarried", pp(p[["MARRIED"]])); mac("LpmKids", pp(p[["KIDS"]])); mac("LpmHome", pp(p[["HOUSECL"]]))
mac("LpmIntercept", sub("^-", "\\\\ensuremath{-}", num(pb[["(Intercept)"]], 4))); mac("LpmLogIncome", num(pb[["INCOME_LOG1P"]], 4))
# Coefficients for the appendix equation (absolute values; the signs are written in the equation and checked here)
coef_names <- c(AGE = "Age", edu_hs = "HighSchool", edu_somecoll = "SomeCollege", edu_bachelor = "Bachelor",
                work_selfemp = "SelfEmp", work_retired = "Retired", work_notwork = "NotWorking",
                MARRIED = "Married", KIDS = "Kids", HOUSECL = "Home")
stopifnot(identical(unname(sign(pb[names(coef_names)])), c(-1, 1, 1, 1, -1, -1, -1, 1, -1, 1)))
for (k in names(coef_names)) mac(paste0("LpmCoef", coef_names[[k]]), num(abs(pb[[k]]), 4))

# --- 13. Scenarios ------------------------------------------------------------------------------
sc <- tab("scenario_predictions.csv")
nm <- c("One", "Two", "Three")
for (i in 1:3) {
  mac(paste0("Case", nm[i], "Balance"), usd(sc$predicted_RETQLIQ_usd[i]))
  mac(paste0("Case", nm[i], "Prob"), pct(100 * sc$predicted_probability_HRETQLIQ_1[i], 0))
  mac(paste0("Case", nm[i], "Rows"), num(sc$surveyed_rows_same_categories[i]))
  mac(paste0("Case", nm[i], "Income"), usd(sc$INCOME[i]))
  mac(paste0("Case", nm[i], "Age"), num(sc$AGE[i]))
}
stopifnot(!any(sc$reaches_beyond_data))

# --- 13a. Expected vs fitted slope directions (14_direction_check.R) ------------------------------
sd <- tab("slope_direction_check.csv")
mac("SlopesTotal", num(nrow(sd))); mac("SlopesAsExpected", num(sum(!sd$came_out_other_way)))
mac("SlopesReversed", num(sum(sd$came_out_other_way)))

# --- 13b. Age x income (sub-questions 10 and 11) ----------------------------------------------
# Age and income group names, made from the labels in q03 ("1 = <35") and q04 ("2 = 20-40th pct")
age_codes <- tab("q03_by_age.csv")[[1]]; inc_codes <- tab("q04_by_income.csv")[[1]]
age_name <- function(lbl, cap = FALSE) {
  x <- sub("^[0-9] = ", "", lbl)
  x <- if (startsWith(x, "<")) paste("under", sub("^<", "", x)) else
       if (startsWith(x, ">=")) paste(sub("^>=", "", x), "and older") else gsub("-", "--", x, fixed = TRUE)
  if (cap) paste0(toupper(substr(x, 1, 1)), substring(x, 2)) else x
}
inc_name <- function(lbl, cap = FALSE) {
  x <- sub("^[0-9] = ", "", lbl)
  x <- sub(" pct$", " percentile", gsub("-", "--", gsub("%", "\\\\%", x), fixed = TRUE))
  if (cap) paste0(toupper(substr(x, 1, 1)), substring(x, 2)) else x
}
lab_age <- function(x) age_name(age_codes[match(substr(x, 1, 1), substr(age_codes, 1, 1))])
lab_inc <- function(x) inc_name(inc_codes[match(substr(x, 1, 1), substr(inc_codes, 1, 1))])
q10 <- tab("q10_median_balance_age_by_income.csv"); q10 <- q10[is.na(q10[[5]]), ]   # only cells with 30+ holder rows
top <- q10[which.max(q10[[4]]), ]
mac("AgeIncTopMedian", usd(top[[4]])); mac("AgeIncTopAge", lab_age(top[[1]])); mac("AgeIncTopInc", lab_inc(top[[2]]))
mac("AgeIncTopRows", num(top[[3]]))
q11 <- tab("q11_no_balance_age_by_income.csv"); q11 <- q11[is.na(q11[[7]]), ]
big <- q11[which.max(q11[[6]]), ]
mac("NoAcctBiggestMillions", num(big[[6]], 1)); mac("NoAcctBiggestPct", pct(big[[4]]))
mac("NoAcctBiggestAge", lab_age(big[[1]])); mac("NoAcctBiggestInc", lab_inc(big[[2]])); mac("NoAcctBiggestRows", num(big[[3]]))

# --- 13c. Size and coverage ---------------------------------------------------------------------
mac("WeightedMillions", num(sum(q01[[5]]), 1))
# Facts about the source (survey year, interviews, ...) are not results of the analysis. They are
# copied, with the publisher's words, from documentation/data_provenance.md into
# output/tables/source_facts.csv, and the report reads them from that table.
prov <- paste(readLines("documentation/data_provenance.md", warn = FALSE), collapse = "\n")
grab <- function(pattern) { m <- regmatches(prov, regexec(pattern, prov))[[1]]; stopifnot(length(m) == 2); m[2] }
quote_of <- function(pattern) { m <- regmatches(prov, regexpr(pattern, prov)); stopifnot(length(m) == 1); m }
facts <- tibble::tribble(
  ~fact, ~value, ~publisher_words,
  "survey_year", grab("\"Name ([0-9]{4}) Survey of Consumer Finances\""), quote_of("\"Name [0-9]{4} Survey of Consumer Finances\""),
  "income_year", grab("received in ([0-9]{4}) from all sources"), quote_of("\"How much was the total income[^\"]*\""),
  "years_between_surveys", if (grepl("normally a triennial", prov)) "3" else NA, quote_of("\"The Survey of Consumer Finances \\(SCF\\) is normally a triennial[^\"]*\""),
  "families_interviewed", gsub(",", "", grab("for the ([0-9,]+) families interviewed")), quote_of("\"for the [0-9,]+ families interviewed[^\"]*\""),
  "households_per_implicate_millions", grab("is ([0-9.]+) million households"), quote_of("\"the population defined by the weights[^\"]*\""),
  "forbes_list_excluded", grab("list of the ([0-9]+) wealthiest"), quote_of("\"By design, the SCF sample excludes[^\"]*\""),
  "download_date", grab("\\| `SCFP2025.csv` \\| unzipped from `scfp2025excel.zip` \\| ([0-9]{4}-[0-9]{2}-[0-9]{2}) "), "download record in data_provenance.md section 6")
stopifnot(!anyNA(facts$value))
write_csv(facts, "output/tables/source_facts.csv")
sf <- tab("source_facts.csv"); fact <- function(k) as.character(sf$value[sf$fact == k])
mac("PublisherMillions", fact("households_per_implicate_millions"))
mac("Interviewed", num(as.numeric(fact("families_interviewed"))))
mac("RowsRemoved", num(raw_rows - households))
kept <- as_n(sub(".*Kept the ([0-9]+) project columns.*", "\\1", wl_get(2, "What was done")))
added <- sum(grepl("^Added ", vapply(wl_cells, function(r) r[match("What was done", wl_names)], "")))
mac("ColumnsKept", num(kept + added))                                      # step 2 kept, plus columns added later

# --- 13c2. Labels, thresholds and dates the text mentions, so none is typed by hand ----------------
words <- c("one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten")
mac("SurveyYear", fact("survey_year"))
mac("IncomeYear", fact("income_year"))
every <- as.numeric(fact("years_between_surveys"))
mac("SurveyEveryWord", words[every]); mac("NextSurveyYear", as.character(as.numeric(macros[["SurveyYear"]]) + every))
mac("ForbesExcluded", fact("forbes_list_excluded"))
mac("DownloadDate", fact("download_date"))
implicates <- raw_rows / households; stopifnot(implicates == round(implicates))
mac("ImplicatesWord", words[implicates])
sc0 <- tab("scenario_predictions.csv")
intake <- c("AGE", "INCOME", "EDCL", "OCCAT1", "MARRIED", "KIDS", "HOUSECL"); stopifnot(all(intake %in% names(sc0)))
mac("IntakeAnswersWord", words[length(intake)])
min_rows <- as.numeric(sub(".*fewer than ([0-9]+) rows.*", "\\1", names(tab("q03_by_age.csv"))[10])); stopifnot(!is.na(min_rows))
mac("MinRows", num(min_rows))
cut <- as.numeric(sub(".*\\(([0-9.]+) or more\\).*", "\\1", grep("or more", tab("lpm_two_by_two.csv")$Predicted, value = TRUE)[1]))
stopifnot(!is.na(cut)); mac("Cutoff", formatC(cut, format = "fg")); mac("CutoffPct", pct(100 * cut, 0))
mac("IncomeStep", usd(inc_step))                                              # from regression_estimates.csv
# Age bands, from the AGECL labels in q03 ("2 = 35-44" -> 35--44)
ag <- sub("^[0-9] = ", "", age_codes)
mac("AgeBandFortyFive", age_name(age_codes[3])); mac("AgeBandFiftyFive", age_name(age_codes[4]))
mac("AgeYoungCut", sub("^<", "", ag[1])); mac("AgeOldCut", sub("^>=", "", ag[6]))
mac("AgeRecLow", sub("-.*", "", ag[3])); mac("AgeRecHigh", sub(".*-", "", ag[5]))
mac("RetireAge", sub(".*age ([0-9]+) or older.*", "\\1", tab("q06_by_work_status.csv")[[1]][3]))
# Income-group shares, from the INCCAT labels in q04 ("6 = top 10%", "2 = 20-40th pct", "5 = 80-90th pct")
il <- inc_codes
mac("IncTopShare", pct(as.numeric(sub(".*top ([0-9]+)%.*", "\\1", il[6])), 0))
mac("IncBottomTwoShare", pct(as.numeric(sub(".*-([0-9]+)th.*", "\\1", il[2])), 0))
mac("IncTopTwoShare", pct(100 - as.numeric(sub("^[0-9] = ([0-9]+)-.*", "\\1", il[5])), 0))

# --- 13d. Appendices A-C, written from the project's own documentation ----------------------------
tex_escape <- function(x) {
  x <- gsub("\\\\", "\\\\textbackslash{}", x)
  x <- gsub("([&%$#_{}])", "\\\\\\1", x)
  x <- gsub("~", "\\\\textasciitilde{}", x); x <- gsub("\\^", "\\\\textasciicircum{}", x)
  x <- gsub("×", "$\\\\times$", x, fixed = TRUE); x <- gsub("≥", "$\\\\geq$", x, fixed = TRUE)
  x <- gsub("≤", "$\\\\leq$", x, fixed = TRUE); x <- gsub("→", "$\\\\rightarrow$", x, fixed = TRUE)
  x <- gsub("…", "\\\\ldots{}", x, fixed = TRUE); x <- gsub("—", "---", x, fixed = TRUE); x <- gsub("–", "--", x, fixed = TRUE)
  x <- gsub("`([^`]*)`", "\\\\texttt{\\1}", x)                       # `code` -> typewriter
  x <- gsub("\\*\\*([^*]+)\\*\\*", "\\\\textbf{\\1}", x)              # **bold**
  x <- gsub("\\*([^*]+)\\*", "\\\\emph{\\1}", x)                      # *italic*
  x <- gsub("\\[([^]]+)\\]\\([^)]+\\)", "\\1", x)                      # [text](link) -> text
  x <- gsub("\\\\\\|", "|", x)
  bad <- grepl("[^\\x01-\\x7F]", x, perl = TRUE)
  if (any(bad)) stop("Character pdfLaTeX may not handle, in: ", x[bad][1])
  x
}
md_table <- function(file, first_header) {
  L <- readLines(file, warn = FALSE)
  h <- grep(paste0("^\\| ", first_header, " \\|"), L)[1]; stopifnot(!is.na(h))
  rows <- L[(h + 2):length(L)]; rows <- rows[seq_len(which(!grepl("^\\|", rows))[1] - 1)]
  split_row <- function(r) { r <- gsub("\\\\\\|", "\u0001", r); s <- trimws(strsplit(sub("^\\|", "", sub("\\|$", "", r)), "\\|")[[1]]); gsub("\u0001", "|", s) }
  header <- split_row(L[h])
  m <- do.call(rbind, lapply(rows, split_row)); colnames(m) <- header; m
}
cb <- md_table("documentation/codebook.md", "Name")
keep <- c("Name", "Label (dictionary's words)", "Type", "Units", "Observed in processed file", "Missing (%)")
cb <- cb[, keep]
app_dir <- "report/static/appendices"
dir.create(app_dir, recursive = TRUE, showWarnings = FALSE)
cb_head <- "\\toprule Variable & Label (Federal Reserve's words) & Type & Units & Values in the analysis file & Missing \\\\ \\midrule"
a_lines <- c("% appendices/codebook.tex -- written by scripts/16_report_assets.R from documentation/codebook.md. Do not edit.",
  "{\\scriptsize\\setlength{\\tabcolsep}{3pt}",
  "\\begin{longtable}{>{\\raggedright\\arraybackslash}p{0.11\\linewidth}>{\\raggedright\\arraybackslash}p{0.33\\linewidth}>{\\raggedright\\arraybackslash}p{0.09\\linewidth}>{\\raggedright\\arraybackslash}p{0.15\\linewidth}>{\\raggedright\\arraybackslash}p{0.19\\linewidth}>{\\raggedright\\arraybackslash}p{0.08\\linewidth}}",
  "\\caption{Codebook: every variable in the analysis file (from documentation/codebook.md).}\\label{tab:codebook} \\\\",
  cb_head, "\\endfirsthead", cb_head, "\\endhead",
  apply(cb, 1, function(r) paste0(paste(tex_escape(r), collapse = " & "), " \\\\")),
  "\\bottomrule\\end{longtable}}")
L <- readLines("documentation/codebook.md", warn = FALSE)
s <- grep("^## How the 0/1 variables are coded", L); e <- grep("^## Checks", L); stopifnot(length(s) == 1, length(e) == 1)
extra <- L[(s + 1):(e - 1)]; extra <- extra[nzchar(trimws(extra))]
# The report has no code: drop inline program code (a `...` span with =, ;, < or >) from these notes
extra <- gsub("`[^`]*[=;<>][^`]*`,? ?", "", extra)
extra <- ifelse(grepl("^## ", extra), paste0("\\paragraph{", tex_escape(sub("^## ", "", extra)), "}"),
         ifelse(grepl("^- ", extra), paste0("\\noindent\\textbullet\\ ", tex_escape(sub("^- ", "", extra)), "\\par"), paste0(tex_escape(extra), "\\par")))
writeLines(c(a_lines, "{\\small", extra, "}"), file.path(app_dir, "codebook.tex"))

wl <- md_table("documentation/wrangling_log.md", "Step")
wl <- wl[, c("Step", "What was done", "Why", "Rows before", "Rows after")]
wl_head <- "\\toprule Step & What was done & Why & Rows before & Rows after \\\\ \\midrule"
writeLines(c("% appendices/wrangling.tex -- written by scripts/16_report_assets.R from documentation/wrangling_log.md. Do not edit.",
  "{\\scriptsize",
  "\\begin{longtable}{>{\\raggedright\\arraybackslash}p{0.04\\linewidth}>{\\raggedright\\arraybackslash}p{0.38\\linewidth}>{\\raggedright\\arraybackslash}p{0.36\\linewidth}rr}",
  "\\caption{Wrangling log: every cleaning step, with the rows before and after (from documentation/wrangling\\_log.md).}\\label{tab:wrangling} \\\\",
  wl_head, "\\endfirsthead", wl_head, "\\endhead",
  apply(wl, 1, function(r) paste0(paste(tex_escape(r), collapse = " & "), " \\\\")),
  "\\bottomrule\\end{longtable}}"), file.path(app_dir, "wrangling.tex"))

R <- readLines("README.md", warn = FALSE)
s <- grep("^## AI-use statement", R); stopifnot(length(s) == 1)
ai <- R[(s + 1):length(R)]; nxt <- grep("^## ", ai); if (length(nxt)) ai <- ai[seq_len(nxt[1] - 1)]
ai <- ai[nzchar(trimws(ai))]
ai <- ifelse(grepl("^- ", ai), paste0("\\item ", tex_escape(sub("^- ", "", ai))), paste0(tex_escape(ai), "\\par"))
items <- grepl("^\\\\item", ai)
if (any(items)) { first <- which(items)[1]; last <- max(which(items))
  ai <- c(ai[seq_len(first - 1)], "\\begin{itemize}", ai[first:last], "\\end{itemize}", ai[-seq_len(last)]) }
writeLines(c("% appendices/ai_use.tex -- written by scripts/16_report_assets.R from the README's AI-use statement. Do not edit.", ai),
           file.path(app_dir, "ai_use.tex"))

# --- 13e. Report tables, each built from a file in output/tables/ -----------------------------------
tab_dir <- "report/static/tables"
dir.create(tab_dir, recursive = TRUE, showWarnings = FALSE)
# One LaTeX table: caption, label, column layout, header row and body rows (already formatted)
write_tab <- function(name, caption, label, spec, header, body, note = NULL, source, wide = FALSE) {
  env <- if (wide) c(paste0("\\begin{tabularx}{\\linewidth}{", spec, "}"), "\\end{tabularx}") else
                   c(paste0("\\begin{tabular}{", spec, "}"), "\\end{tabular}")
  writeLines(c(paste0("% tables/", name, ".tex -- written by scripts/16_report_assets.R from output/tables/", source, ". Do not edit."),
               "\\begin{table}[H]", "\\centering", "\\small",
               paste0("\\caption{", caption, "}"), paste0("\\label{", label, "}"),
               env[1], "\\toprule", paste(header, "\\\\"), "\\midrule", body, "\\bottomrule", env[2],
               if (!is.null(note)) paste0("\\par\\smallskip{\\footnotesize ", note, "}"),
               "\\end{table}"), file.path(tab_dir, paste0(name, ".tex")))
}
code_of <- function(x) sub(" = .*$", "", x)

# Table: key variables. Plain-language meanings are written here; the group counts are the
# number of rows in q03-q06. Saved first as output/tables/key_variables.csv, and the LaTeX table
# is built from that file.
ngrp <- function(f) nrow(tab(f))
kv <- tibble::tribble(
  ~Variable,  ~Meaning,                                                                                              ~Units,
  "RETQLIQ",  "Retirement savings: IRAs and Keogh accounts, workplace plans such as 401(k)s, and the value of pensions", "US dollars",
  "HRETQLIQ", "Has any retirement savings (RETQLIQ above $0)",                                                        "1 = yes, 0 = no",
  "AGE",      "Age of the head of household",                                                                        "years",
  "AGECL",    "Age group of the head of household",                                                                  paste(ngrp("q03_by_age.csv"), "groups"),
  "INCOME",   paste("Household income in", fact("income_year")),                                                    "US dollars",
  "INCCAT",   "Income group, by percentile of income",                                                               paste(ngrp("q04_by_income.csv"), "groups"),
  "EDCL",     "Education of the head of household",                                                                  paste(ngrp("q05_by_education.csv"), "levels"),
  "OCCAT1",   "Work status of the head of household",                                                                paste(ngrp("q06_by_work_status.csv"), "groups"),
  "MARRIED",  "Married or living with a partner",                                                                    "1 = yes, 0 = no",
  "KIDS",     "Number of children in the household",                                                                 "count",
  "HOUSECL",  "Owns a home",                                                                                         "1 = yes, 0 = no",
  "WGT",      paste0("Survey weight: how many US households each row stands for (times ", implicates, ")"),         "weight")
stopifnot(all(kv$Variable %in% names(d)))
write_csv(kv, "output/tables/key_variables.csv")
kv <- read_csv("output/tables/key_variables.csv", show_col_types = FALSE, col_types = cols(.default = "c"))
write_tab("key_variables", "Key variables (full definitions in Table~\\ref{tab:codebook}, Appendix~\\ref{app:codebook}).",
          "tab:vars", "l>{\\raggedright\\arraybackslash}Xl",
          "Variable & Meaning & Units",
          apply(kv, 1, function(r) paste0(paste(tex_escape(r), collapse = " & "), " \\\\")),
          source = "key_variables.csv", wide = TRUE)

# Table: groups (q03-q08)
lbl_of <- function(f, fun) { x <- tab(f)[[1]]; setNames(vapply(x, fun, "", cap = TRUE), code_of(x)) }
ra <- macros[["RetireAge"]]
groups <- list(
  list("q03_by_age.csv", "Age", lbl_of("q03_by_age.csv", age_name)),
  list("q04_by_income.csv", "Income", lbl_of("q04_by_income.csv", inc_name)),
  list("q05_by_education.csv", "Education", c("1" = "No high school diploma", "2" = "High school diploma",
                                               "3" = "Some college", "4" = "Bachelor's degree or higher")),
  list("q06_by_work_status.csv", "Work status", c("1" = "Works for someone else", "2" = "Self-employed",
                                                   "3" = paste0("Retired, or not working and ", ra, "+"),
                                                   "4" = paste0("Other not working (mainly under ", ra, ")"))),
  list("q07_by_marital_status.csv", "Marital status", c("0" = "Not married", "1" = "Married or living with partner")),
  list("q08_by_homeownership.csv", "Homeownership", c("0" = "Does not own", "1" = "Owns home")))
any_flag <- FALSE
body <- unlist(lapply(seq_along(groups), function(i) {
  g <- groups[[i]]; t <- tab(g[[1]]); lab <- g[[3]]
  stopifnot(nrow(t) == length(lab), all(code_of(t[[1]]) %in% names(lab)))
  flag <- !is.na(t[[10]]) & nzchar(t[[10]])
  if (any(flag)) any_flag <<- TRUE
  rows <- paste0(ifelse(seq_len(nrow(t)) == 1, g[[2]], ""), " & ", lab[code_of(t[[1]])], ifelse(flag, "$^{\\dagger}$", ""),
                 " & ", pct(t[[4]]), " & ", usd(t[[7]]), " & ", num(t[[2]]), " \\\\")
  if (i < length(groups)) c(rows, "\\midrule") else rows
}))
write_tab("groups", "Share of households with no retirement savings, and median balance among households that have some (weighted).",
          "tab:groups", "llrrr", "Characteristic & Group & No savings & Median (savers) & Surveyed", body,
          note = if (any_flag) paste0("$^{\\dagger}$ Based on fewer than ", num(min_rows), " surveyed households.") else
                 paste0("Surveyed: households in the survey. Every group has ", num(min_rows), " or more surveyed households."),
          source = "q03_by_age.csv to q08_by_homeownership.csv")

# Table: classification table (lpm_two_by_two.csv)
tt <- tab("lpm_two_by_two.csv")
cellc <- function(a, p) { r <- tt[startsWith(tt$Actual, a) & startsWith(tt$Predicted, p), ]; stopifnot(nrow(r) == 1)
  paste0(pct(100 * r$weighted_share_of_households), " (", num(r$rows), ")") }
write_tab("confusion", paste0("Classification table: predicted against actual at ", formatC(cut, format = "fg"), ". Shares of all US households (weighted); surveyed households in brackets."),
          "tab:confusion", "lrr", " & Predicted: has savings & Predicted: no savings",
          c(paste0("Actually has savings & ", cellc("Actual yes", "Predicted yes"), " & ", cellc("Actual yes", "Predicted no"), " \\\\"),
            paste0("Actually has none & ",    cellc("Actual no",  "Predicted yes"), " & ", cellc("Actual no",  "Predicted no"),  " \\\\")),
          source = "lpm_two_by_two.csv")

# Table: three example prospects (scenario_predictions.csv)
sc <- tab("scenario_predictions.csv")
edu_w  <- c("1" = "no high school diploma", "2" = "high school diploma", "3" = "some college", "4" = "bachelor's degree")
work_w <- c("1" = "employee", "2" = "self-employed", "3" = "retired", "4" = "not working")
kids_w <- function(k) ifelse(k == 0, "no children", ifelse(k == 1, "1 child", paste(k, "children")))
body <- sprintf("\\textbf{%s. %s:} age %s, income %s, %s, %s, %s, %s, %s & %s & %s & %s \\\\",
  sc$case, tex_escape(sc$description), sc$AGE, usd(sc$INCOME), edu_w[as.character(sc$EDCL)], work_w[as.character(sc$OCCAT1)],
  ifelse(sc$MARRIED == 1, "married", "not married"), kids_w(sc$KIDS), ifelse(sc$HOUSECL == 1, "owns home", "does not own a home"),
  usd(sc$predicted_RETQLIQ_usd), pct(100 * sc$predicted_probability_HRETQLIQ_1, 0),
  paste0(num(sc$surveyed_rows_same_categories), ifelse(sc$surveyed_rows_same_categories < min_rows, paste0(" (fewer than ", num(min_rows), ")"), "")))
stopifnot(all(sc$predictors_outside_data_range == "none"))
write_tab("cases", "Predictions for three example prospects. ``Similar surveyed'': surveyed households with the same education, work status, marital status, homeownership and age group.",
          "tab:cases", ">{\\raggedright\\arraybackslash}Xrrr", "Prospect & Predicted balance & Chance of savings & Similar surveyed",
          body, source = "scenario_predictions.csv", wide = TRUE)

# --- 14. Write numbers.tex ----------------------------------------------------------------------
out <- c("% numbers.tex -- written by scripts/16_report_assets.R on every run. Do not edit by hand.",
         "% Each command holds one number quoted in the report, read from output/tables/ or",
         "% computed from data/processed/scf2025_households.csv.",
         sprintf("\\newcommand{\\%s}{%s}", names(macros), unname(macros)))
writeLines(out, "report/static/numbers.tex")

# --- 15. Zip for Overleaf ------------------------------------------------------------------------
# Only what Overleaf needs to compile: main.tex, every file it loads with \input (followed
# through the section files), the bibliography it names, and the figures the text includes.
# Nothing else in report/static/ (e.g. README.md) goes in. Folders are kept so the \input
# paths work. zip stores paths as given, so it runs in a child shell that starts in
# report/static/ (this R session's working folder is not changed).
static <- "report/static"
no_comments <- function(f) sub("(?<!\\\\)%.*$", "", readLines(file.path(static, f), warn = FALSE), perl = TRUE)
args_of <- function(lines, cmd) {
  hits <- unlist(regmatches(lines, gregexpr(paste0("\\\\", cmd, "(\\[[^]]*\\])?\\{[^}]+\\}"), lines)))
  sub(".*\\{([^}]+)\\}$", "\\1", hits)
}
needed <- "main.tex"; queue <- "main.tex"; figs_used <- character(); bibs <- character()
while (length(queue)) {
  lines <- no_comments(queue[1]); queue <- queue[-1]
  inp <- args_of(lines, "input"); inp <- ifelse(grepl("\\.tex$", inp), inp, paste0(inp, ".tex"))
  new <- setdiff(inp, needed); needed <- c(needed, new); queue <- c(queue, new)
  figs_used <- c(figs_used, file.path("figures", args_of(lines, "includegraphics")))
  b <- trimws(unlist(strsplit(args_of(lines, "bibliography"), ",")))
  if (length(b)) bibs <- c(bibs, paste0(b, ".bib"))
}
zip_files <- unique(c(needed, bibs, figs_used))
missing <- zip_files[!file.exists(file.path(static, zip_files))]
if (length(missing)) stop("main.tex needs files that are not in report/static/: ", paste(missing, collapse = ", "))
# Guard: main.tex at the top level; only LaTeX files, the bibliography and figure PDFs; no data,
# scripts, compiled report PDF or leftovers from a compile (.aux, .log, .bbl, .toc, ...).
allowed <- grepl("\\.(tex|bib)$", zip_files) | grepl("^figures/fig[0-9]{2}_[^/]+\\.pdf$", zip_files)
if (!("main.tex" %in% zip_files) || !all(allowed)) stop("Unexpected file for the Overleaf zip: ", paste(zip_files[!allowed], collapse = ", "))
zip_file <- "output/report_overleaf.zip"
if (file.exists(zip_file)) invisible(file.remove(zip_file))
ok <- tryCatch(system2("sh", c("-c", shQuote(paste("cd report/static && zip -q -X -D ../../output/report_overleaf.zip",
                                                   paste(shQuote(zip_files), collapse = " "))))) == 0,
               error = function(e) FALSE, warning = function(w) FALSE)
message("Overleaf zip: ", length(zip_files), " files (", length(needed), " LaTeX, ", length(bibs), " bibliography, ",
        length(unique(figs_used)), " figures)")
if (!ok || !file.exists(zip_file)) message("Could not make the zip; upload the files in report/static/ (keeping its folders) instead.")
message("numbers.tex: ", length(macros), " numbers. Figures copied: ", length(figs),
        ". Overleaf upload file: ", zip_file)
