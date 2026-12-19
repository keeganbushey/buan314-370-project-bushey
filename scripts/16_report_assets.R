# =============================================================================
# 16_report_assets.R — Figures and numbers for the static report (Overleaf)
#
# Purpose : Prepare everything the LaTeX report in report/static/ needs that
#           comes from the analysis, so no number in the report is typed by
#           hand:
#             (1) copy the nine report figures (PDF) into report/static/figures/;
#             (2) write report/static/numbers.tex: one LaTeX command per number
#                 the report quotes (e.g. \NoAcctPct = 45.5\%), each read from
#                 a saved table or computed from the processed data;
#             (3) zip report/static/ into output/report_overleaf.zip, the file
#                 to upload to Overleaf (New Project > Upload Project).
#           Changes no data.
# Inputs  : output/figures/fig01..fig09 *.pdf, output/tables/*.csv,
#           data/processed/scf2025_households.csv
# Outputs : report/static/figures/*.pdf, report/static/numbers.tex,
#           report/static/appendix_codebook.tex, appendix_wrangling.tex, appendix_ai.tex
#           (appendices A-C, built from documentation/codebook.md, wrangling_log.md, README.md),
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

# --- 3. Sample --------------------------------------------------------------------
mac("Households", num(nrow(d)))
mac("RawRows", num(21800))
mac("Holders", num(sum(d$HRETQLIQ == 1)))
mac("NonHolders", num(sum(d$HRETQLIQ == 0)))

# --- 4. Overall (q01, q02) -------------------------------------------------------
q01 <- tab("q01_no_balance_overall.csv")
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

# --- 7. Figure 4: medians among holders, degree vs no degree ------------------------
wmedian <- function(x, w) { o <- order(x); x[o][which(cumsum(w[o]) / sum(w) >= 0.5)[1]] }
h <- d %>% filter(HRETQLIQ == 1) %>% mutate(degree = substr(EDCL, 1, 1) == "4")
m_deg <- wmedian(h$RETQLIQ[h$degree], h$WGT[h$degree]); m_non <- wmedian(h$RETQLIQ[!h$degree], h$WGT[!h$degree])
mac("DegreeMedian", usd(m_deg)); mac("NoDegreeMedian", usd(m_non))
mac("DegreeMedianRatio", num(m_deg / m_non, 1))
mac("DegreeHolderRows", num(sum(h$degree))); mac("NoDegreeHolderRows", num(sum(!h$degree)))

# --- 8. Figure 5: age x homeownership ------------------------------------------------
f5 <- tab("fig05_age_homeownership_retirement_share_data.csv")
r55o <- f5[f5[[1]] == "55–64" & f5[[2]] == "Owns", ]; r55n <- f5[f5[[1]] == "55–64" & f5[[2]] == "Does not own", ]
mac("FiftyFiveOwnerHas", pct(r55o[[5]])); mac("FiftyFiveOwnerRows", num(r55o[[3]]))
mac("FiftyFiveRenterHas", pct(r55n[[5]])); mac("FiftyFiveRenterRows", num(r55n[[3]]))
mac("OwnerGapMin", num(min(f5[[7]]), 0)); mac("OwnerGapMax", num(max(f5[[7]]), 0))

# Weighted mean age by homeownership (owners are older, so Figure 5 splits by age)
mac("OwnerMeanAge",  num(weighted.mean(d$AGE[d$HOUSECL == 1], d$WGT[d$HOUSECL == 1])))
mac("RenterMeanAge", num(weighted.mean(d$AGE[d$HOUSECL == 0], d$WGT[d$HOUSECL == 0])))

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
mac("RegAge", usd(b[["AGE"]])); mac("RegIncomeTenK", usd(b[["INCOME"]] * 10000))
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
lab_age <- function(x) c("1" = "under 35", "2" = "35--44", "3" = "45--54", "4" = "55--64", "5" = "65--74", "6" = "75 and older")[substr(x, 1, 1)]
lab_inc <- function(x) c("1" = "bottom 20\\%", "2" = "20--40th percentile", "3" = "40--60th percentile",
                         "4" = "60--80th percentile", "5" = "80--90th percentile", "6" = "top 10\\%")[substr(x, 1, 1)]
q10 <- tab("q10_median_balance_age_by_income.csv"); q10 <- q10[is.na(q10[[5]]), ]   # only cells with 30+ holder rows
top <- q10[which.max(q10[[4]]), ]
mac("AgeIncTopMedian", usd(top[[4]])); mac("AgeIncTopAge", lab_age(top[[1]])); mac("AgeIncTopInc", lab_inc(top[[2]]))
mac("AgeIncTopRows", num(top[[3]]))
q11 <- tab("q11_no_balance_age_by_income.csv"); q11 <- q11[is.na(q11[[7]]), ]
big <- q11[which.max(q11[[6]]), ]
mac("NoAcctBiggestMillions", num(big[[6]], 1)); mac("NoAcctBiggestPct", pct(big[[4]]))
mac("NoAcctBiggestAge", lab_age(big[[1]])); mac("NoAcctBiggestInc", lab_inc(big[[2]])); mac("NoAcctBiggestRows", num(big[[3]]))

# --- 13c. Size and coverage ---------------------------------------------------------------------
mac("WeightedMillions", num(sum(d$WGT) * 5 / 1e6, 1))
prov <- paste(readLines("documentation/data_provenance.md", warn = FALSE), collapse = "\n")
grab <- function(pattern) { m <- regmatches(prov, regexec(pattern, prov))[[1]]; stopifnot(length(m) == 2); m[2] }
mac("PublisherMillions", grab("population defined by the weights for \\*each implicate\\* \\(see above\\) is ([0-9.]+) million"))
mac("Interviewed", num(as.numeric(grab("for the ([0-9,]+) families interviewed") |> gsub(pattern = ",", replacement = ""))))
mac("RowsRemoved", num(21800 - nrow(d)))
mac("ColumnsKept", num(ncol(d)))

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
a_lines <- c("% appendix_codebook.tex -- written by scripts/16_report_assets.R from documentation/codebook.md. Do not edit.",
  "{\\scriptsize\\setlength{\\tabcolsep}{3pt}",
  "\\begin{longtable}{>{\\raggedright\\arraybackslash}p{0.11\\linewidth}>{\\raggedright\\arraybackslash}p{0.33\\linewidth}>{\\raggedright\\arraybackslash}p{0.09\\linewidth}>{\\raggedright\\arraybackslash}p{0.15\\linewidth}>{\\raggedright\\arraybackslash}p{0.19\\linewidth}>{\\raggedright\\arraybackslash}p{0.08\\linewidth}}",
  "\\toprule Variable & Label (Federal Reserve's words) & Type & Units & Values in the analysis file & Missing \\\\ \\midrule \\endhead",
  apply(cb, 1, function(r) paste0(paste(tex_escape(r), collapse = " & "), " \\\\")),
  "\\bottomrule\\end{longtable}}")
L <- readLines("documentation/codebook.md", warn = FALSE)
s <- grep("^## How the 0/1 variables are coded", L); e <- grep("^## Checks", L); stopifnot(length(s) == 1, length(e) == 1)
extra <- L[(s + 1):(e - 1)]; extra <- extra[nzchar(trimws(extra))]
extra <- ifelse(grepl("^## ", extra), paste0("\\paragraph{", tex_escape(sub("^## ", "", extra)), "}"),
         ifelse(grepl("^- ", extra), paste0("\\noindent\\textbullet\\ ", tex_escape(sub("^- ", "", extra)), "\\par"), paste0(tex_escape(extra), "\\par")))
writeLines(c(a_lines, "{\\small", extra, "}"), "report/static/appendix_codebook.tex")

wl <- md_table("documentation/wrangling_log.md", "Step")
wl <- wl[, c("Step", "What was done", "Why", "Rows before", "Rows after")]
writeLines(c("% appendix_wrangling.tex -- written by scripts/16_report_assets.R from documentation/wrangling_log.md. Do not edit.",
  "{\\scriptsize",
  "\\begin{longtable}{>{\\raggedright\\arraybackslash}p{0.04\\linewidth}>{\\raggedright\\arraybackslash}p{0.38\\linewidth}>{\\raggedright\\arraybackslash}p{0.36\\linewidth}rr}",
  "\\toprule Step & What was done & Why & Rows before & Rows after \\\\ \\midrule \\endhead",
  apply(wl, 1, function(r) paste0(paste(tex_escape(r), collapse = " & "), " \\\\")),
  "\\bottomrule\\end{longtable}}"), "report/static/appendix_wrangling.tex")

R <- readLines("README.md", warn = FALSE)
s <- grep("^## AI-use statement", R); stopifnot(length(s) == 1)
ai <- R[(s + 1):length(R)]; nxt <- grep("^## ", ai); if (length(nxt)) ai <- ai[seq_len(nxt[1] - 1)]
ai <- ai[nzchar(trimws(ai))]
ai <- ifelse(grepl("^- ", ai), paste0("\\item ", tex_escape(sub("^- ", "", ai))), paste0(tex_escape(ai), "\\par"))
items <- grepl("^\\\\item", ai)
if (any(items)) { first <- which(items)[1]; last <- max(which(items))
  ai <- c(ai[seq_len(first - 1)], "\\begin{itemize}", ai[first:last], "\\end{itemize}", ai[-seq_len(last)]) }
writeLines(c("% appendix_ai.tex -- written by scripts/16_report_assets.R from the README's AI-use statement. Do not edit.", ai),
           "report/static/appendix_ai.tex")

# --- 14. Write numbers.tex ----------------------------------------------------------------------
out <- c("% numbers.tex -- written by scripts/16_report_assets.R on every run. Do not edit by hand.",
         "% Each command holds one number quoted in the report, read from output/tables/ or",
         "% computed from data/processed/scf2025_households.csv.",
         sprintf("\\newcommand{\\%s}{%s}", names(macros), unname(macros)))
writeLines(out, "report/static/numbers.tex")

# --- 15. Zip for Overleaf ------------------------------------------------------------------------
# All files at the top level of the zip (-j); main.tex looks for figures both
# in figures/ and in the top folder, so it compiles either way.
zip_file <- "output/report_overleaf.zip"
if (file.exists(zip_file)) invisible(file.remove(zip_file))
src <- c(file.path("report/static", c("main.tex", "numbers.tex", "appendix_codebook.tex", "appendix_wrangling.tex", "appendix_ai.tex")),
         list.files(fig_dir, full.names = TRUE))
src <- src[file.exists(src)]
ok <- tryCatch(utils::zip(zip_file, files = src, flags = "-q -X -j") == 0, error = function(e) FALSE)
if (!ok) message("Could not make the zip (no zip program found); upload the files in report/static/ instead.")
message("numbers.tex: ", length(macros), " numbers. Figures copied: ", length(figs),
        ". Overleaf upload file: ", zip_file)
