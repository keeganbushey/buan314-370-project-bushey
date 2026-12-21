# =============================================================================
# 17_page_data.R — The data file for the interactive report
#
# Purpose : Build, from the processed data, exactly the data each view of the
#           interactive page needs (documentation/interactive_plan.md), and
#           save them together as ONE file: docs/data/page_data.json.
#           It also writes the same data, with the report's numbers, the project
#           colours, the figure titles and report Tables 1-4, into the marked block of the hand-written page docs/index.html
#           (between "BEGIN PAGE DATA" and "END PAGE DATA"), so the page is rebuilt
#           whenever the data change. Nothing else in the page is touched.
#           Rules (owner, 2026-12-20):
#             * only what the views need: no column a view does not draw;
#             * codebook labels: every variable carries its codebook name and
#               label, every category its codebook label (the value stored in
#               the processed file) beside the display label used in the figures;
#             * no identifiers of people: YY1 and Y1 are never written, and the
#               row-level views keep only the values they plot, in a shuffled
#               order (seed 314), so rows cannot be lined up with the processed file;
#             * every summary, sample or rounding step is recorded in
#               documentation/wrangling_log.md (section "Data for the interactive page").
#           Every percentage, median and correlation is weighted with WGT, as in
#           output/tables/. At the end, one total or average per view is compared
#           with the same number in output/tables/ and the run stops if any differs.
# Inputs  : data/processed/scf2025_households.csv
#           data/processed/model_regression.rds, model_lpm.rds (Figures 7-9: predictions)
#           documentation/codebook.md (labels), scripts/style.R (display labels)
#           output/tables/correlation_built_from.csv (which variable is built from which)
#           output/tables/ files named in section 5 (comparison only)
#           report/static/numbers.tex (the report's numbers), docs/assets/palette.css (colours)
#           output/tables/figure_titles.csv (figure titles, as in the PDF figures)
#           report/static/tables/key_variables, groups, confusion, cases .tex (report Tables 1-4,
#           written by 16_report_assets.R from output/tables)
#           docs/index.html (only its marked data block is replaced)
# Outputs : docs/data/page_data.json
#           output/tables/page_data_views.csv   (records and size per view)
#           output/tables/page_data_check.csv   (data file vs output/tables, one number per view)
#           documentation/wrangling_log.md      (adds or replaces its own section at the end)
#           docs/index.html                     (the data block between its two markers)
# =============================================================================

library(readr)
library(dplyr)
library(jsonlite)
source("scripts/style.R")
set.seed(314)

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)
n_all <- nrow(d)
MIN_ROWS <- 30

# --- 1. Labels from the codebook --------------------------------------------------
cb <- readLines("documentation/codebook.md", encoding = "UTF-8")
cb_rows <- cb[grepl("^\\| [A-Z]", cb) & !grepl("^\\| Name ", cb)]
cb_label <- setNames(vapply(strsplit(cb_rows, " \\| "), `[`, "", 2),
                     vapply(strsplit(cb_rows, " \\| "), function(x) sub("^\\| ", "", x[1]), ""))
short_label <- function(v) {          # same rule as 07_explore.R: text in quotes, cut at the first ":"
  s <- cb_label[[v]]; s <- sub('^[^"]*"', "", s); s <- sub('".*$', "", s)
  s <- sub(":.*$", "", s); s <- sub(";\\s*$", "", s); trimws(sub(", and categorical variable$", "", s))
}
var_info <- function(v) list(name = v, codebook_label = short_label(v))
# Codebook label of each 0/1 code, from the codebook's "How the 0/1 variables are coded" list
coded01 <- function(v, code) {
  line <- grep(paste0("^- \\*\\*", v, "\\*\\*:"), cb, value = TRUE)
  sub(" \\(.*$", "", sub(paste0(".*", if (code == 1) ": " else "; ", code, " = "), "", line))
}
# One categorical variable: codebook label of each value + the figures' display label, in display order
categories <- function(v) {
  disp <- cat_labels[[v]]                                     # names = stored value, values = display label
  stored <- names(disp)
  cbl <- if (v %in% c("HOUSECL", "HRETQLIQ")) vapply(as.integer(stored), function(k) coded01(v, k), "") else stored
  list(code = stored, codebook = unname(cbl), label = unname(disp))
}
as_stored <- function(x) as.character(x)                       # processed values as text (INCCAT 1-6, HOUSECL 0/1)

# --- 2. Weighted helpers (same definitions as 07_explore.R and 09_figures.R) -------
wq <- function(x, w, p) { o <- order(x); cw <- cumsum(w[o]) / sum(w); x[o][which(cw >= p - 1e-12)[1]] }
wshare <- function(flag, w) 100 * sum(w * flag) / sum(w)

views <- list(); log_rows <- list()
add_log <- function(view, done, why, rows_in, records, rounding)
  log_rows[[length(log_rows) + 1]] <<- tibble(View = view, Script = "17_page_data.R", `What was done` = done,
                                              Why = why, `Rows in` = format(rows_in, big.mark = ","),
                                              `Records out` = format(records, big.mark = ","), Rounding = rounding)
# Rounding check: a stored value must show the same at the page's display precision as the unrounded one
same_shown <- function(raw, stored, digits) stopifnot(all(round(raw, digits) == round(stored, digits)))

# --- 3. One block per view -----------------------------------------------------------

# Figure 6 in the report (fig01): weighted correlation matrix of 10 variables
num_vars <- names(var_plain)
cm <- cov.wt(as.matrix(d[num_vars]), wt = d$WGT / sum(d$WGT), cor = TRUE)$cor
bf <- read_csv("output/tables/correlation_built_from.csv", show_col_types = FALSE)
r4 <- round(cm, 4); same_shown(cm, r4, 2)
views$fig01_correlation <- list(
  title = "Correlation matrix (report Figure 6)", n_records = length(r4), rows_used = n_all,
  variables = lapply(num_vars, function(v) c(var_info(v), display_label = unname(var_plain[v]))),
  r = unname(r4), built_from = as.list(setNames(bf$built_from, bf$pair)))
add_log("fig01_correlation", "Summarised all rows into a 10 x 10 weighted correlation matrix (Pearson, weights WGT).",
        "The heat map needs only the correlations, not the rows.", n_all, length(r4),
        "r rounded to 4 decimals (the page shows 2 in the cells and 3 in the tooltip); checked that rounding to 2 gives the same as the unrounded r.")

# Figure 1 (fig02): share of households and of retirement dollars, by income group
f02 <- d %>% group_by(code = as_stored(INCCAT)) %>%
  summarise(rows = n(), hw = sum(WGT), dw = sum(WGT * RETQLIQ), .groups = "drop") %>%
  mutate(pct_households = 100 * hw / sum(hw), pct_dollars = 100 * dw / sum(dw))
ic <- categories("INCCAT"); f02 <- f02[match(ic$code, f02$code), ]
views$fig02_dollars_by_income <- list(
  title = "Retirement dollars vs households by income group (report Figure 1)", n_records = nrow(f02),
  variable = var_info("INCCAT"), categories = ic, rows = f02$rows,
  pct_households = round(f02$pct_households, 1), pct_dollars = round(f02$pct_dollars, 1))
add_log("fig02_dollars_by_income", "Summarised all rows by INCCAT: rows, weighted % of households, weighted % of all RETQLIQ dollars.",
        "The chart draws one pair of dots per income group.", n_all, nrow(f02), "Percentages rounded to 1 decimal, as shown.")

# Figure 2 (fig03): share with a balance, by education
f03 <- d %>% group_by(code = EDCL) %>%
  summarise(rows = n(), holders = sum(HRETQLIQ == 1), pct = wshare(HRETQLIQ == 1, WGT), .groups = "drop")
ec <- categories("EDCL"); f03 <- f03[match(ec$code, f03$code), ]
views$fig03_education <- list(
  title = "Share with a retirement balance by education (report Figure 2)", n_records = nrow(f03),
  variable = var_info("EDCL"), outcome = var_info("HRETQLIQ"), categories = ec,
  rows = f03$rows, holders = f03$holders, pct_has = round(f03$pct, 1))
add_log("fig03_education", "Summarised all rows by EDCL: rows, rows with HRETQLIQ = 1, weighted % with HRETQLIQ = 1.",
        "One bar per education group.", n_all, nrow(f03), "Percentages rounded to 1 decimal, as shown.")

# Figure 3 (fig04): balances of households with a balance, row level (for zooming)
h4 <- d %>% filter(HRETQLIQ == 1) %>%
  mutate(group = if_else(EDCL == "4 = Bachelors degree or higher", "Bachelor's degree or higher", "No bachelor's degree"))
h4 <- h4[sample(nrow(h4)), ]                                    # shuffled: row order carries no link to the file
groups4 <- names(cat_colors$DEGREE)
w2 <- round(h4$WGT, 2)
med_raw <- vapply(groups4, function(g) wq(h4$RETQLIQ[h4$group == g], h4$WGT[h4$group == g], 0.5), 0)
med_w2  <- vapply(groups4, function(g) wq(h4$RETQLIQ[h4$group == g], w2[h4$group == g], 0.5), 0)
stopifnot(all(med_raw == med_w2))                               # rounding the weights leaves the medians unchanged
breaks4 <- 10^seq(0, 9, by = 0.2)                               # the static figure's bars, to check the rounding
bins <- function(w) tibble(g = h4$group, b = cut(h4$RETQLIQ, breaks4, right = FALSE, labels = FALSE), w = w) %>%
  group_by(g) %>% mutate(s = w / sum(w)) %>% group_by(g, b) %>% summarise(p = 100 * sum(s), .groups = "drop")
same_shown(bins(h4$WGT)$p, bins(w2)$p, 2)
views$fig04_balances <- list(
  title = "Balances of households with a balance, by degree (report Figure 3)", n_records = nrow(h4),
  variable = var_info("RETQLIQ"), group_variable = c(var_info("EDCL"), list(
    grouping = "EDCL 4 (Bachelors degree or higher) vs EDCL 1-3 combined")),
  groups = groups4, balance = h4$RETQLIQ, group = match(h4$group, groups4) - 1L, weight = w2,
  group_rows = as.integer(table(factor(h4$group, groups4))), medians = unname(med_raw))
add_log("fig04_balances", "Kept the rows with HRETQLIQ = 1 and only three values each: RETQLIQ, degree group (EDCL 4 vs 1-3), WGT. Rows shuffled (seed 314); no YY1 or Y1. Added the two weighted medians.",
        "Zooming redraws the bars inside any dollar range, so the page needs the balances themselves (2,624 rows, under the plan's 5,000 limit; no sample needed).",
        n_all, nrow(h4), "WGT rounded to 2 decimals; checked that the two medians are unchanged and that every bar of the static figure shows the same % to 2 decimals.")

# Figure 5 (fig05): share with a balance by age group and homeownership
f05 <- d %>% group_by(age = AGECL, home = as_stored(HOUSECL)) %>%
  summarise(rows = n(), holders = sum(HRETQLIQ == 1), pct = wshare(HRETQLIQ == 1, WGT), .groups = "drop")
gap5 <- f05 %>% group_by(age) %>% summarise(gap = pct[home == "1"] - pct[home == "0"], .groups = "drop")
ac <- categories("AGECL"); hc <- categories("HOUSECL")
f05 <- f05 %>% left_join(gap5, by = "age") %>% arrange(match(age, ac$code), match(home, hc$code))
views$fig05_age_home <- list(
  title = "Share with a balance by age group and homeownership (report Figure 5)", n_records = nrow(f05),
  variables = list(var_info("AGECL"), var_info("HOUSECL")), outcome = var_info("HRETQLIQ"),
  age_categories = ac, home_categories = hc, age = f05$age, home = f05$home,
  rows = f05$rows, holders = f05$holders, pct_has = round(f05$pct, 1), gap_owners_minus_others = round(f05$gap, 1))
add_log("fig05_age_home", "Summarised all rows by AGECL x HOUSECL: rows, holders, weighted % with HRETQLIQ = 1; gap = owners minus non-owners (percentage points).",
        "Two bars per age group; the gap is computed before rounding.", n_all, nrow(f05), "Percentages and gaps rounded to 1 decimal, as shown.")

# Figure 4 (fig06): share without a balance by age group (under 65) and work status
f06 <- d %>% filter(AGE < 65) %>% group_by(age = AGECL, work = OCCAT1) %>%
  summarise(rows = n(), pct = wshare(HRETQLIQ == 0, WGT), .groups = "drop")
oc <- categories("OCCAT1")
f06 <- f06 %>% arrange(match(age, ac$code), match(work, oc$code))
views$fig06_age_work <- list(
  title = "Share without a balance by age group and work status, under 65 (report Figure 4)", n_records = nrow(f06),
  variables = list(var_info("AGECL"), var_info("OCCAT1")), outcome = var_info("HRETQLIQ"),
  age_categories = ac, work_categories = oc, age = f06$age, work = f06$work,
  rows = f06$rows, pct_no = round(f06$pct, 1), fewer_than_30 = f06$rows < MIN_ROWS)
add_log("fig06_age_work", "Kept rows with AGE under 65; summarised by AGECL x OCCAT1: rows, weighted % with HRETQLIQ = 0, flag for fewer than 30 rows.",
        "One dot per age group and work status.", n_all, nrow(f06), "Percentages rounded to 1 decimal, as shown.")

# Figures 7-8: the regression's prediction for every household (row level)
reg <- readRDS("data/processed/model_regression.rds")
stopifnot(length(fitted(reg)) == n_all, isTRUE(all.equal(unname(model.response(model.frame(reg))), d$RETQLIQ)))
o <- sample(n_all)                                              # shuffled, as above
pred <- round(unname(fitted(reg)))
views$fig07_08_regression <- list(
  title = "Regression: predicted against actual balance, and errors (report Figures 7 and 8)", n_records = n_all,
  variable = var_info("RETQLIQ"), actual = d$RETQLIQ[o], predicted = pred[o])
add_log("fig07_08_regression", "One record per household: actual RETQLIQ and the regression's predicted RETQLIQ (from model_regression.rds). Rows shuffled (seed 314); no YY1, Y1 or predictors.",
        "Both figures draw one dot per household (4,360, under the plan's 5,000 limit; no sample needed). The error is computed in the page as actual minus predicted.",
        n_all, n_all, "Predicted balances rounded to whole dollars (actual balances are whole dollars already).")

# Figure 9: the classification model's predicted probability, in 0.05-wide bars
lpm <- readRDS("data/processed/model_lpm.rds")
stopifnot(length(fitted(lpm)) == n_all, isTRUE(all.equal(unname(model.response(model.frame(lpm))), as.numeric(d$HRETQLIQ))))
b9 <- tibble(p = unname(fitted(lpm)), y = d$HRETQLIQ, w = d$WGT) %>%
  group_by(y) %>% mutate(s = 100 * w / sum(w)) %>%
  mutate(bin = ceiling(p / 0.05)) %>%                           # bars 0.05 wide starting at 0, as in the static figure
  group_by(y, bin) %>% summarise(pct = sum(s), rows = n(), .groups = "drop") %>%
  mutate(lo = round((bin - 1) * 0.05, 2), hi = round(bin * 0.05, 2)) %>% arrange(desc(y), bin)
stopifnot(all(abs(tapply(b9$pct, b9$y, sum) - 100) < 1e-9))
views$fig09_classification <- list(
  title = "Classification: predicted probability by actual outcome (report Figure 9)", n_records = nrow(b9),
  outcome = c(var_info("HRETQLIQ"), list(categories = categories("HRETQLIQ"))), cutoff = 0.5,
  actual = as.character(b9$y), bar_from = b9$lo, bar_to = b9$hi, pct_of_panel = round(b9$pct, 2), rows = b9$rows,
  panel_rows = list(`1` = sum(d$HRETQLIQ == 1), `0` = sum(d$HRETQLIQ == 0)))
add_log("fig09_classification", "Summarised the predicted probabilities (from model_lpm.rds) into bars 0.05 wide, separately for HRETQLIQ = 1 and 0: weighted % of the panel's households and rows per bar.",
        "The figure is a histogram per actual outcome; the page needs only the bars.", n_all, nrow(b9),
        "Bar edges rounded to 2 decimals (exact multiples of 0.05); % rounded to 2 decimals (bar heights only).")

# Segment explorer: one record per segment = an age group (or all ages) x a range of income groups.
# A median for a combined range of income groups cannot be built from the single groups' medians,
# so every possible segment is summarised here from the rows: 7 age choices x 21 income ranges.
ac_ex <- categories("AGECL"); ic_ex <- categories("INCCAT")
age_choice <- c(ac_ex$code, "all")
ranges <- expand.grid(from = 1:6, to = 1:6) %>% filter(from <= to) %>% arrange(from, to)
seg <- bind_rows(lapply(age_choice, function(a) bind_rows(lapply(seq_len(nrow(ranges)), function(k) {
  s <- d %>% filter(if (a == "all") TRUE else AGECL == a, INCCAT >= ranges$from[k], INCCAT <= ranges$to[k])
  h <- s$HRETQLIQ == 1
  tibble(age = a, income_from = ranges$from[k], income_to = ranges$to[k], rows = nrow(s), holders = sum(h),
         households_millions = sum(s$WGT) * 5 / 1e6,
         pct_has = if (nrow(s)) wshare(h, s$WGT) else NA_real_,
         median_among_holders = if (any(h)) wq(s$RETQLIQ[h], s$WGT[h], 0.5) else NA_real_)
}))))
stopifnot(nrow(seg) == 147, sum(seg$rows[seg$age == "all" & seg$income_from == 1 & seg$income_to == 6]) == n_all)
views$explorer <- list(
  title = "Segment explorer: an age group and a range of income groups", n_records = nrow(seg),
  variables = list(var_info("AGECL"), var_info("INCCAT"), var_info("HRETQLIQ"), var_info("RETQLIQ")),
  age_categories = list(code = c(ac_ex$code, "all"), codebook = c(ac_ex$codebook, "all age groups"), label = c(ac_ex$label, "All ages")),
  income_categories = c(ic_ex, list(position = 1:6)),
  age = seg$age, income_from = seg$income_from, income_to = seg$income_to, rows = seg$rows, holders = seg$holders,
  households_millions = round(seg$households_millions, 1), pct_has = round(seg$pct_has, 1),
  median_among_holders = round(seg$median_among_holders), fewer_than_30_rows = seg$rows < MIN_ROWS,
  fewer_than_30_holders = seg$holders < MIN_ROWS)
add_log("explorer", "Summarised the rows of every segment the explorer can show: each AGECL group and all ages combined (7), times each range of consecutive INCCAT groups from 'from' to 'to' (21). Per segment: rows, holders, estimated US households (sum of WGT x 5, millions), weighted % with HRETQLIQ = 1, weighted median RETQLIQ among holders, flags for fewer than 30 rows or holders.",
        "The explorer's two controls choose one of these segments; its chart uses the single income groups of the chosen age and its table the chosen segment. A median over several income groups has to come from the rows, so each segment is computed directly.",
        n_all, nrow(seg), "% rounded to 1 decimal; medians to whole dollars; millions to 1 decimal, each computed before rounding.")

# --- 4. Save the one data file --------------------------------------------------------
out <- list(about = list(
  built_by = "scripts/17_page_data.R from data/processed/scf2025_households.csv (and the two saved models for Figures 7-9)",
  source = caption_text(n_all, width = 10000),
  weighting = "Percentages, medians and correlations are weighted with WGT; household counts in millions are sum of WGT x 5.",
  identifiers = "No YY1, Y1 or other identifier; row-level views are shuffled and keep only the plotted values."),
  views = views)
dir.create("docs/data", recursive = TRUE, showWarnings = FALSE)
json <- toJSON(out, auto_unbox = TRUE, digits = NA, na = "null", pretty = FALSE)
writeLines(json, "docs/data/page_data.json", useBytes = TRUE)
stopifnot(!grepl("YY1|\\bY1\\b", toJSON(views, auto_unbox = TRUE)))   # no identifier anywhere in the views

# --- 5. Compare one total or average per view with output/tables -----------------------
tab <- function(f) read_csv(file.path("output/tables", f), show_col_types = FALSE)
v <- views
cm_tab <- tab("correlation_matrix_unrounded.csv"); cmt <- as.matrix(cm_tab[match(num_vars, cm_tab$variable), num_vars])
off <- upper.tri(cmt)
q01 <- tab("q01_no_balance_overall.csv"); rf <- tab("regression_fit.csv"); l22 <- tab("lpm_two_by_two.csv")
f04csv <- tab("fig04_balance_distribution_by_degree_data.csv")
chk <- tribble(
  ~view, ~quantity, ~in_data_file, ~in_output_tables, ~table_cell, ~digits,
  "fig01_correlation", "average of the 45 correlations between different variables", mean(v$fig01_correlation$r[off]), mean(cmt[off]),
    "correlation_matrix_unrounded.csv, all cells above the diagonal (average)", 3,
  "fig02_dollars_by_income", "total % of retirement dollars over the six income groups", sum(v$fig02_dollars_by_income$pct_dollars),
    sum(tab("fig02_dollar_concentration_by_income_data.csv")[[4]]), "fig02_dollar_concentration_by_income_data.csv, column '% of all retirement dollars (weighted)' (sum)", 1,
  "fig03_education", "total households with a balance (rows)", sum(v$fig03_education$holders),
    sum(tab("fig03_education_retirement_share_data.csv")[[3]]), "fig03_education_retirement_share_data.csv, column 'Households with HRETQLIQ = 1 (rows)' (sum)", 0,
  "fig04_balances", "total households with a balance (rows)", v$fig04_balances$n_records,
    sum(f04csv$`Rows in bin`), "fig04_balance_distribution_by_degree_data.csv, column 'Rows in bin' (sum)", 0,
  "fig05_age_home", "average owner-minus-non-owner gap over the six age groups (points)", mean(v$fig05_age_home$gap_owners_minus_others[v$fig05_age_home$home == "1"]),
    with(tab("fig05_age_homeownership_retirement_share_data.csv"), mean(`Owners minus non-owners, percentage points (weighted)`[`Homeownership (HOUSECL)` == "Owns"])),
    "fig05_age_homeownership_retirement_share_data.csv, column 'Owners minus non-owners', the six 'Owns' rows (average)", 1,
  "fig06_age_work", "total households under 65 (rows)", sum(v$fig06_age_work$rows),
    sum(tab("fig06_no_balance_age_by_work_status_data.csv")[[3]]), "fig06_no_balance_age_by_work_status_data.csv, column 'Households (rows)' (sum)", 0,
  "fig07_08_regression", "total households with a predicted balance below $0", sum(v$fig07_08_regression$predicted < 0),
    rf$value[rf$measure == "Rows with a predicted balance below $0"], "regression_fit.csv, row 'Rows with a predicted balance below $0'", 0,
  "fig09_classification", "total households in the 'actual yes' panel (rows)", sum(v$fig09_classification$rows[v$fig09_classification$actual == "1"]),
    sum(l22$rows[l22$Actual == "Actual yes (1)"]), "lpm_two_by_two.csv, column 'rows', the two 'Actual yes (1)' rows (sum)", 0,
  "explorer", "% of households with a retirement balance, all ages and all income groups", with(v$explorer, pct_has[age == "all" & income_from == 1 & income_to == 6]),
    q01[[3]][q01[[1]] == 1], "q01_no_balance_overall.csv, row HRETQLIQ = 1, column '% of households (weighted)'", 1
) %>% mutate(match = round(in_data_file, digits) == round(in_output_tables, digits))
write_csv(chk, "output/tables/page_data_check.csv")
print(as.data.frame(chk[, c("view", "in_data_file", "in_output_tables", "match")]), row.names = FALSE)
if (!all(chk$match)) stop("The data file differs from output/tables for: ", paste(chk$view[!chk$match], collapse = ", "))

# --- 6. Records and size per view; wrangling log section -----------------------------------
sizes <- tibble(view = names(views), records = vapply(views, function(x) as.integer(x$n_records), 0L),
                bytes = vapply(views, function(x) nchar(toJSON(x, auto_unbox = TRUE, digits = NA), type = "bytes"), 0L))
write_csv(sizes, "output/tables/page_data_views.csv")
print(as.data.frame(sizes), row.names = FALSE)

log_file <- "documentation/wrangling_log.md"
wl <- readLines(log_file, encoding = "UTF-8")
start <- grep("^## Data for the interactive page", wl)
if (length(start)) wl <- wl[seq_len(start[1] - 1)]                 # replace this script's own section only
while (length(wl) && wl[length(wl)] == "") wl <- wl[-length(wl)]
lg <- bind_rows(log_rows)
md <- c("", "## Data for the interactive page", "",
        "*Added by `scripts/17_page_data.R` on every run; `04_clean_data.R` writes the table above. These steps do not change the processed file: they build `docs/data/page_data.json`, the one data file the interactive page reads. One row per view.*", "",
        paste0("| ", paste(names(lg), collapse = " | "), " |"), paste0("|", strrep("---|", ncol(lg))),
        apply(lg, 1, function(r) paste0("| ", paste(gsub("\\|", "\\\\|", r), collapse = " | "), " |")))
writeLines(c(wl, md), log_file, useBytes = TRUE)

message(sprintf("Saved docs/data/page_data.json (%s KB, %d views, %s records); every view matches output/tables",
                format(round(file.size("docs/data/page_data.json") / 1024, 1), big.mark = ","), length(views),
                format(sum(sizes$records), big.mark = ",")))

# --- 7. Write the data into the page's marked block ----------------------------------------
# docs/index.html is written by hand. Only the lines between its two markers
# "BEGIN PAGE DATA" and "END PAGE DATA" belong to this script: they are replaced on
# every run, so the page always carries the current data. Nothing else in the page is touched.
# The block holds: the figures' data (the views above), the report's numbers (the
# commands in report/static/numbers.tex, as plain text), the project colours
# (docs/assets/palette.css), the figure titles (output/tables/figure_titles.csv) and
# report Tables 1-4 (report/static/tables/*.tex).
nt <- readLines("report/static/numbers.tex", encoding = "UTF-8")
nt <- nt[grepl("^\\\\newcommand\\{\\\\[A-Za-z]+\\}\\{", nt)]
num_name <- sub("^\\\\newcommand\\{\\\\([A-Za-z]+)\\}.*$", "\\1", nt)
num_val  <- sub("^\\\\newcommand\\{\\\\[A-Za-z]+\\}\\{(.*)\\}\\s*$", "\\1", nt)
plain <- function(x) {                                           # LaTeX number -> text as printed in the PDF
  x <- gsub("\\ensuremath{-}", "\u2212", x, fixed = TRUE)
  x <- sub("^-(?=[0-9$\\\\])", "\u2212", x, perl = TRUE)          # a leading minus sign
  x <- gsub("\\$", "$", x, fixed = TRUE); x <- gsub("\\%", "%", x, fixed = TRUE)
  x <- gsub("{,}", ",", x, fixed = TRUE); x <- gsub("--", "\u2013", x, fixed = TRUE)
  if (any(grepl("[\\\\{}]", x))) stop("Number not converted: ", paste(x[grepl("[\\\\{}]", x)], collapse = " | "))
  x
}
numbers <- as.list(setNames(plain(num_val), num_name))
stopifnot(length(numbers) == length(unique(num_name)))

css <- readLines("docs/assets/palette.css", encoding = "UTF-8")
cv <- regmatches(css, regexec("^\\s*--([a-z0-9-]+):\\s*(#[0-9A-Fa-f]{6});", css))
cv <- cv[lengths(cv) == 3]
colours <- as.list(setNames(vapply(cv, `[`, "", 3), vapply(cv, `[`, "", 2)))

# Figure titles: the same titles as the PDF figures, recorded by the figure scripts
# (output/tables/figure_titles.csv), so no number in a title is typed in the page.
ft <- read_csv("output/tables/figure_titles.csv", show_col_types = FALSE)
titles <- as.list(setNames(ft$title, ft$figure))

# Report tables 1-4: read from the LaTeX tables that 16_report_assets.R writes from
# output/tables, so the page shows exactly what the PDF shows. Each table keeps its header,
# its rows, the breaks between groups of rows (\midrule) and its footnote.
read_tex_table <- function(name) {
  tx <- readLines(file.path("report/static/tables", paste0(name, ".tex")), encoding = "UTF-8")
  top <- grep("^\\\\toprule", tx); bot <- grep("^\\\\bottomrule", tx)
  body <- tx[(top + 1):(bot - 1)]
  cells <- function(line) {
    parts <- strsplit(sub("\\s*\\\\\\\\\\s*$", "", line), " & ", fixed = TRUE)[[1]]
    parts <- trimws(parts)
    lapply(parts, function(p) {
      if (grepl("^\\\\textbf\\{", p)) {                        # "\textbf{1. Young professional:} age 28, ..."
        b <- sub("^\\\\textbf\\{([^}]*)\\}.*$", "\\1", p); t <- sub("^\\\\textbf\\{[^}]*\\}", "", p)
        list(b = plain(b), t = plain(t))
      } else plain(gsub("``|''", "\u201C", p))
    })
  }
  header <- cells(body[1]); rows <- list(); starts <- integer(0); new_group <- TRUE
  for (ln in body[-1]) {
    if (grepl("^\\\\midrule", ln)) { new_group <- TRUE; next }
    if (!grepl("&", ln)) next
    rows[[length(rows) + 1]] <- cells(ln)
    if (new_group) starts <- c(starts, length(rows)); new_group <- FALSE
  }
  note <- grep("\\\\footnotesize", tx, value = TRUE)
  note <- if (length(note)) plain(sub("^.*\\\\footnotesize\\s*(.*)\\}\\s*$", "\\1", note)) else NA
  list(source = paste0("report/static/tables/", name, ".tex"), header = header, rows = rows,
       group_starts = I(starts), note = note)
}
report_tables <- lapply(setNames(nm = c("key_variables", "groups", "confusion", "cases")), read_tex_table)

page_file <- "docs/index.html"
page <- readLines(page_file, encoding = "UTF-8")
b <- grep("<!-- BEGIN PAGE DATA", page, fixed = TRUE); e <- grep("<!-- END PAGE DATA -->", page, fixed = TRUE)
if (length(b) != 1 || length(e) != 1 || e <= b) stop("docs/index.html must contain exactly one BEGIN PAGE DATA and one END PAGE DATA marker")

# Every number slot in the page (data-n="Name") must have a number, and every colour the page uses must exist
used_n <- unique(unlist(regmatches(page, gregexpr('(?<=data-n=")[A-Za-z]+(?=")', page, perl = TRUE))))
if (length(setdiff(used_n, names(numbers)))) stop("Page asks for numbers that numbers.tex lacks: ", paste(setdiff(used_n, names(numbers)), collapse = ", "))
used_c <- unique(unlist(regmatches(page, gregexpr("(?<=var\\(--)[a-z0-9-]+(?=\\))", page, perl = TRUE))))
if (length(setdiff(used_c, names(colours)))) stop("Page uses colours that palette.css lacks: ", paste(setdiff(used_c, names(colours)), collapse = ", "))
used_t <- unique(unlist(regmatches(page, gregexpr('(?<=data-title=")[A-Za-z0-9_]+(?=")', page, perl = TRUE))))
if (length(setdiff(used_t, names(titles)))) stop("Page asks for figure titles that figure_titles.csv lacks: ", paste(setdiff(used_t, names(titles)), collapse = ", "))
used_tb <- unique(unlist(regmatches(page, gregexpr('(?<=data-table=")[a-z_]+(?=")', page, perl = TRUE))))
if (length(setdiff(used_tb, names(report_tables)))) stop("Page asks for tables this script does not export: ", paste(setdiff(used_tb, names(report_tables)), collapse = ", "))

block_data <- toJSON(list(about = out$about, numbers = numbers, palette = list(css = colours), titles = titles,
                          tables = report_tables, views = views),
                     auto_unbox = TRUE, digits = NA, na = "null")
block_data <- gsub("</", "<\\/", block_data, fixed = TRUE)       # the data can never close the <script> early
block <- c(page[b],
           '<script id="page-data" type="application/json">', block_data, "</script>",
           page[e])
page <- c(page[seq_len(b - 1)], block, page[seq.int(e + 1, length(page))])
writeLines(page, page_file, useBytes = TRUE)

message(sprintf("Wrote the data block into docs/index.html: %d numbers, %d colours, %d titles, %d tables, %d views; page now %s KB",
                length(numbers), length(colours), length(titles), length(report_tables), length(views),
                format(round(file.size(page_file) / 1024, 1), big.mark = ",")))
