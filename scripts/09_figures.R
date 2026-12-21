# =============================================================================
# 09_figures.R — The six report figures
#
# Purpose : Draw the report figures from the processed data with the shared
#           style in scripts/style.R. Each figure answers a row of
#           documentation/eda_plan.md (see the "Report figures" table there),
#           is saved as PNG (300 dpi) and PDF, 6.5 inches wide, and has its
#           summary table printed and saved so the picture can be checked
#           against the numbers. Each title states the finding; the script
#           stops if a number in a title does not match the data.
# Inputs  : data/processed/scf2025_households.csv, scripts/style.R,
#           output/tables/correlation_matrix_unrounded.csv and
#           output/tables/correlation_built_from.csv (from 07_explore.R)
# Outputs : output/figures/fig01_correlation_heatmap                .png/.pdf (plan row 14)
#           output/figures/fig02_dollar_concentration_by_income     .png/.pdf (plan row 9)
#           output/figures/fig03_education_retirement_share         .png/.pdf (plan row 5)
#           output/figures/fig04_balance_distribution_by_degree     .png/.pdf (plan rows 5, 2)
#           output/figures/fig05_age_homeownership_retirement_share .png/.pdf (plan row 13)
#           output/tables/fig04_median_by_degree.csv, output/tables/fig05_mean_age_by_homeownership.csv
#           (numbers the report quotes about Figures 4 and 5)
#           output/figures/fig06_no_balance_age_by_work_status      .png/.pdf (plan row 12)
#           output/tables/figNN_..._data.csv, one per figure
# =============================================================================

library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)
source("scripts/style.R")

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)

# --- Helpers ---------------------------------------------------------------------
# PDF device: on a Mac, the Quartz PDF device, which draws hyphens, en dashes
# and apostrophes correctly. (R's built-in pdf() draws a plain hyphen as a long
# minus sign, and cairo_pdf needs XQuartz, which is not installed here.)
# Elsewhere, fall back to pdf() with the WinAnsi character set.
pdf_device <- function(filename, ...) {
  if (capabilities("aqua")) grDevices::quartz(type = "pdf", file = filename, ...)
  else grDevices::pdf(file = filename, ..., encoding = "WinAnsi.enc")
}
# Save one figure as PNG (300 dpi) and PDF, 6.5 inches wide.
save_png_pdf <- function(plot, stem, height = 5) {
  ggsave(file.path("output/figures", paste0(stem, ".png")), plot,
         width = 6.5, height = height, dpi = 300, bg = "white",
         device = ragg::agg_png)   # PNGs drawn with ragg, named so its version is recorded
  ggsave(file.path("output/figures", paste0(stem, ".pdf")), plot,
         width = 6.5, height = height, device = pdf_device, bg = "white")
  message("Saved output/figures/", stem, ".png and .pdf")
}
# Save and print the summary table behind a figure.
save_table <- function(tab, stem) {
  write_csv(tab, file.path("output/tables", paste0(stem, "_data.csv")))
  message("\n--- Summary table behind ", stem, " ---")
  print(as.data.frame(tab), row.names = FALSE)
}
pct_lab <- function(x) paste0(x, "%")
# Weighted median: first value where the cumulative weight share reaches 50%
# (the same rule as 07_explore.R).
wmedian <- function(x, w) { o <- order(x); x[o][which(cumsum(w[o]) / sum(w) >= 0.5)[1]] }
money   <- function(x) paste0("$", scales::comma(x))

# =============================================================================
# Figure 1 — plan row 14: which characteristics are most closely related to
# having a retirement balance and to its size? Weighted correlation heat map.
# =============================================================================
cm <- read_csv("output/tables/correlation_matrix_unrounded.csv", show_col_types = FALSE)
bf <- read_csv("output/tables/correlation_built_from.csv", show_col_types = FALSE)
# Pairs where one variable is computed from the other, in both orders
built_pairs <- c(bf$pair, vapply(strsplit(bf$pair, "|", fixed = TRUE),
                                 function(x) paste(rev(x), collapse = "|"), ""))

long01 <- cm %>% pivot_longer(-variable, names_to = "var2", values_to = "r") %>%
  rename(var1 = variable) %>%
  mutate(built = paste(var1, var2, sep = "|") %in% built_pairs)
stopifnot(setequal(unique(long01$var1), names(var_plain)))

# Strongest correlate of each target, leaving out pairs built by construction
strongest <- function(target) long01 %>%
  filter(var1 == target, var2 != target, !built) %>% slice_max(abs(r), n = 1)
s_h <- strongest("HRETQLIQ"); s_r <- strongest("RETQLIQ")
message("Strongest correlate of HRETQLIQ: ", s_h$var2, " r = ", round(s_h$r, 3),
        "; of RETQLIQ: ", s_r$var2, " r = ", round(s_r$r, 3))
stopifnot(s_h$var2 == "INCCAT", s_r$var2 == "INCCAT")      # the title names income group
title_01 <- sprintf(paste("Income group is the household characteristic most closely related both to",
                          "having a retirement balance (r = %.2f) and to its size (r = %.2f)"),
                    s_h$r, s_r$r)

tab01 <- long01 %>% filter(match(var1, names(var_plain)) < match(var2, names(var_plain))) %>%
  transmute(`Variable 1` = var_plain[var1], `Variable 2` = var_plain[var2],
            `Weighted correlation r` = round(r, 3), `Rows` = nrow(d),
            `One built from the other` = ifelse(built, "yes", "")) %>%
  arrange(desc(abs(`Weighted correlation r`)))
save_table(tab01, "fig01_correlation_heatmap")

plot01 <- long01 %>%
  mutate(x = factor(var_plain[var1], levels = var_plain),
         y = factor(var_plain[var2], levels = rev(var_plain)),
         lab = paste0(sub("^-0\\.00$", "0.00", sprintf("%.2f", r)), ifelse(built & var1 != var2, "*", "")))
p01 <- ggplot(plot01, aes(x, y, fill = r)) +
  geom_tile(colour = "white", linewidth = 0.6) +
  geom_text(aes(label = lab, colour = abs(r) > 0.85), size = 2.4, show.legend = FALSE) +
  scale_colour_manual(values = c(`FALSE` = ink, `TRUE` = "white")) +
  scale_fill_gradient2(low = div_colors[["low"]], mid = div_colors[["mid"]], high = div_colors[["high"]],
                       midpoint = 0, limits = c(-1, 1), oob = scales::squish,
                       breaks = c(-1, -0.5, 0, 0.5, 1), name = "Correlation r (no units)") +
  scale_x_discrete(labels = function(x) stringr::str_wrap(x, 18)) +
  scale_y_discrete(labels = function(x) stringr::str_wrap(x, 26)) +
  labs(title = stringr::str_wrap(title_01, 75), x = NULL, y = NULL,
       caption = caption_text(nrow(d), width = 95, extra = paste(
         "Weighted Pearson correlations, -1 to +1; 0 = no straight-line relationship.",
         "* = one variable is computed from the other, so part of r is there by construction.",
         "Variables (codebook): HRETQLIQ, RETQLIQ, RETQLIQ_LOG1P, INCOME, INCCAT, NETWORTH,",
         "HOUSECL, MARRIED, KIDS, AGE."))) +
  coord_fixed() +
  theme_project(10) +
  theme(panel.grid = element_blank(),
        axis.text.x = element_text(angle = 90, hjust = 1, vjust = 0.5, size = 7.5),
        axis.text.y = element_text(size = 7.5), legend.key.width = unit(1.2, "cm"))
save_png_pdf(p01, "fig01_correlation_heatmap", height = 8)

# =============================================================================
# Figure 2 — plan row 9: share of households vs share of retirement dollars,
# by income group. Weighted. Dumbbell chart.
# =============================================================================
f02 <- d %>%
  mutate(income = as_cat(INCCAT, "INCCAT")) %>%
  group_by(income) %>%
  summarise(rows = n(), hw = sum(WGT), dw = sum(WGT * RETQLIQ), .groups = "drop") %>%
  mutate(pct_households = 100 * hw / sum(hw), pct_dollars = 100 * dw / sum(dw))
top10    <- filter(f02, income == "90–100th")
bottom40 <- sum(f02$pct_dollars[f02$income %in% c("0–20th", "20–40th")])
stopifnot(sum(f02$rows) == nrow(d), nrow(top10) == 1)
title_02 <- sprintf(paste("The top 10%% of households by income hold %.1f%% of all retirement dollars,",
                          "while the bottom 40%% hold %.1f%%"), top10$pct_dollars, bottom40)
save_table(f02 %>% transmute(`Income group by percentile (INCCAT)` = income, `Households (rows)` = rows,
                             `% of all households (weighted)` = round(pct_households, 1),
                             `% of all retirement dollars (weighted)` = round(pct_dollars, 1)),
           "fig02_dollar_concentration_by_income")

measure_cols <- c("Share of all households" = muted, "Share of all retirement dollars" = single_series)
long02 <- f02 %>% select(income, rows, pct_households, pct_dollars) %>%
  pivot_longer(c(pct_households, pct_dollars), names_to = "measure", values_to = "pct") %>%
  mutate(measure = factor(ifelse(measure == "pct_households", names(measure_cols)[1], names(measure_cols)[2]),
                          levels = names(measure_cols)),
         # value label on the outer side of each dot, so the two labels never overlap
         above = (measure == names(measure_cols)[2]) == (pct > ave(pct, income)))
p02 <- ggplot(f02, aes(x = income)) +
  geom_segment(aes(xend = income, y = pct_households, yend = pct_dollars), colour = grid, linewidth = 2.5) +
  geom_point(data = long02, aes(y = pct, colour = measure), size = 3.4) +
  geom_text(data = long02, aes(y = pct, colour = measure, label = sprintf("%.1f", pct),
                               vjust = ifelse(pct == ave(pct, income, FUN = max), -1, 2)),
            size = 2.9, show.legend = FALSE) +
  scale_colour_manual(values = measure_cols, name = NULL) +
  scale_x_discrete(labels = paste0(levels(f02$income), "\n(n=", scales::comma(f02$rows), ")")) +
  scale_y_continuous(limits = c(-7, 70), breaks = seq(0, 70, 10), labels = pct_lab, expand = c(0, 0)) +
  labs(title = stringr::str_wrap(title_02, 75),
       x = "Income group by percentile (n = sample households in the group)",
       y = "Share of all U.S. households or of all\nretirement dollars (%, weighted)",
       caption = caption_text(nrow(d), width = 95, extra = "Variables (codebook): INCCAT, RETQLIQ.")) +
  theme_project(11)
save_png_pdf(p02, "fig02_dollar_concentration_by_income", height = 4.8)

# =============================================================================
# Figure 3 — plan row 5 (share with a balance): education. Weighted with WGT,
# like every other figure. Title: the owner's finding sentence with the
# weighted shares (set 2026-12-17); the counts are the sample households
# behind each share.
# =============================================================================
f03 <- d %>%
  mutate(education = as_cat(EDCL, "EDCL")) %>%
  group_by(education) %>%
  summarise(households = n(), with_balance = sum(HRETQLIQ == 1),
            pct_weighted = 100 * sum(WGT * HRETQLIQ) / sum(WGT),
            pct_unweighted = 100 * with_balance / households, .groups = "drop")
stopifnot(f03$households[1] == 390,  round(f03$pct_weighted[1], 1) == 15.3,
          f03$households[4] == 2127, round(f03$pct_weighted[4], 1) == 75.2,
          all(diff(f03$pct_weighted) > 0), sum(f03$households) == nrow(d))
save_table(f03 %>% transmute(`Education (EDCL)` = education, `Households (rows)` = households,
                             `Households with HRETQLIQ = 1 (rows)` = with_balance,
                             `% with HRETQLIQ = 1, weighted (drawn)` = round(pct_weighted, 1),
                             `% with HRETQLIQ = 1, unweighted share of rows (not drawn)` = round(pct_unweighted, 1)),
           "fig03_education_retirement_share")
gap03 <- f03$pct_weighted[4] - f03$pct_weighted[1]
title_03 <- paste(
  "Households whose head has a bachelor's degree or higher are much more likely to have a",
  "retirement account than households without a high school diploma: 75.2% of college-degree",
  "households have one (2,127 surveyed), compared with 15.3% of households with no diploma",
  "(390 surveyed). The share rises at every education level in between.")
p03 <- ggplot(f03, aes(x = education, y = pct_weighted, fill = education)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = sprintf("%.1f%%\nn=%s", pct_weighted, scales::comma(households))),
            vjust = -0.25, size = 3.3, lineheight = 0.9, colour = ink) +
  annotate("segment", x = 1, xend = 4, y = 100, yend = 100, colour = ink, linewidth = 0.4) +
  annotate("segment", x = c(1, 4), xend = c(1, 4), y = 100, yend = 97, colour = ink, linewidth = 0.4) +
  annotate("text", x = 2.5, y = 103.5, size = 3.3, colour = ink,
           label = sprintf("Highest vs lowest level: %.1f percentage points apart", gap03)) +
  scale_fill_cat("EDCL", guide = "none") +
  scale_x_discrete(labels = function(x) stringr::str_wrap(x, 16)) +
  scale_y_continuous(limits = c(0, 106), breaks = seq(0, 100, 20), labels = pct_lab, expand = c(0, 0)) +
  labs(title = stringr::str_wrap(title_03, 85),
       x = "Education of the household's reference person",
       y = "Households with a retirement\nbalance above $0 (%, weighted)",
       caption = caption_text(nrow(d), width = 95, extra = paste(
         "Bars: weighted share of U.S. households in each education level with a retirement balance",
         "above $0 (\"have a retirement account\" in the title); n = sample households in the level.",
         "Variables (codebook): EDCL, HRETQLIQ."))) +
  theme_project(11) +
  theme(plot.title = element_text(size = rel(0.9)))
save_png_pdf(p03, "fig03_education_retirement_share", height = 5.2)

# =============================================================================
# Figure 4 — plan rows 5 (size of balance) and 2 (spread): distribution of
# balances among households with a balance, bachelor's degree or higher vs
# not, log scale. Weighted. Two stacked panels on one dollar axis.
# =============================================================================
h4 <- d %>% filter(HRETQLIQ == 1) %>%
  mutate(degree = factor(if_else(EDCL == "4 = Bachelors degree or higher",
                                 "Bachelor's degree or higher", "No bachelor's degree"),
                         levels = names(cat_colors$DEGREE)))
breaks4 <- 10^seq(0, 9, by = 0.2)                     # $1 to $1 billion, 5 bins per tenfold step
stopifnot(min(h4$RETQLIQ) >= 1, max(h4$RETQLIQ) < 1e9)
bins4 <- h4 %>%
  mutate(bin = cut(RETQLIQ, breaks4, right = FALSE, labels = FALSE)) %>%
  group_by(degree) %>% mutate(w = WGT / sum(WGT)) %>%
  group_by(degree, bin) %>% summarise(pct = 100 * sum(w), rows = n(), .groups = "drop") %>%
  mutate(lo = breaks4[bin], hi = breaks4[bin + 1])
med4 <- h4 %>% group_by(degree) %>%
  summarise(rows = n(), median = wmedian(RETQLIQ, WGT), .groups = "drop")
ratio4 <- med4$median[1] / med4$median[2]
stopifnot(sum(med4$rows) == sum(d$HRETQLIQ == 1), med4$median[1] > med4$median[2],
          abs(sum(bins4$pct) - 200) < 1e-6)
title_04 <- sprintf(paste("Among households with a retirement balance, the typical (median) balance is %s",
                          "for those with a bachelor's degree or higher, %.1f times the %s of those without one"),
                    money(med4$median[1]), ratio4, money(med4$median[2]))
save_table(bins4 %>% transmute(Education = degree, `Balance from ($)` = round(lo), `Balance to ($)` = round(hi),
                               `Rows in bin` = rows,
                               `% of the group's households with a balance (weighted)` = round(pct, 2)),
           "fig04_balance_distribution_by_degree")
message("Weighted medians among holders:"); print(as.data.frame(med4), row.names = FALSE)
# Medians behind Figure 4's title, saved so the report can quote them from a table
write_csv(med4 %>% transmute(Education = degree, `Households with a balance (rows)` = rows,
                             `Median balance among them, US dollars (weighted)` = median,
                             `Ratio of the first median to the second` = round(ratio4, 2)),
          "output/tables/fig04_median_by_degree.csv")

med4 <- med4 %>% mutate(lab = paste0("median ", money(median), "\n(n=", scales::comma(rows), " households)"))
p04 <- ggplot(bins4) +
  geom_rect(aes(xmin = lo, xmax = hi, ymin = 0, ymax = pct, fill = degree), colour = "white", linewidth = 0.2) +
  geom_vline(data = med4, aes(xintercept = median), colour = ink, linetype = "dashed", linewidth = 0.5) +
  geom_text(data = med4, aes(x = median, y = Inf, label = lab), hjust = -0.06, vjust = 1.3,
            size = 3, colour = ink, lineheight = 0.9) +
  facet_wrap(~ degree, ncol = 1) +
  scale_fill_manual(values = cat_colors$DEGREE, guide = "none") +
  scale_x_log10(breaks = 10^(1:8), labels = c("$10", "$100", "$1K", "$10K", "$100K", "$1M", "$10M", "$100M")) +
  scale_y_continuous(labels = pct_lab, expand = expansion(mult = c(0, 0.3))) +
  labs(title = stringr::str_wrap(title_04, 80),
       x = "Retirement balance (US dollars, log scale: each step is ten times the last)",
       y = "Share of the group's households\nwith a balance (%, weighted)",
       caption = caption_text(sum(d$HRETQLIQ == 1), width = 95, extra = paste(
         "Households with a retirement balance above $0 only (a $0 balance cannot be drawn on a log scale).",
         "Five bars per tenfold step of balance. Variables (codebook): RETQLIQ, HRETQLIQ, EDCL."))) +
  theme_project(11) +
  theme(plot.title = element_text(size = rel(0.95)))
save_png_pdf(p04, "fig04_balance_distribution_by_degree", height = 5.4)

# =============================================================================
# Figure 5 — plan row 13: age group x homeownership. Weighted with WGT. Title:
# the owner's finding sentence with the weighted shares (set 2026-12-17).
# =============================================================================
f05 <- d %>%
  mutate(age = as_cat(AGECL, "AGECL"), home = as_cat(HOUSECL, "HOUSECL")) %>%
  group_by(age, home) %>%
  summarise(households = n(), with_balance = sum(HRETQLIQ == 1),
            pct_weighted = 100 * sum(WGT * HRETQLIQ) / sum(WGT),
            pct_unweighted = 100 * with_balance / households, .groups = "drop")
gaps05 <- f05 %>% group_by(age) %>%
  summarise(gap = pct_weighted[home == "Owns"] - pct_weighted[home == "Does not own"],
            top = max(pct_weighted), .groups = "drop")
own55 <- filter(f05, age == "55–64", home == "Owns")
not55 <- filter(f05, age == "55–64", home == "Does not own")
stopifnot(own55$households == 657, round(own55$pct_weighted, 1) == 72.5,
          not55$households == 184, round(not55$pct_weighted, 1) == 34.3,
          all(gaps05$gap > 0), round(min(gaps05$gap)) == 19, round(max(gaps05$gap)) == 38,
          sum(f05$households) == nrow(d), nrow(f05) == 12)
# Average age of owners and non-owners (why Figure 5 compares them within age groups)
age05 <- d %>% mutate(home = as_cat(HOUSECL, "HOUSECL")) %>% group_by(home) %>%
  summarise(rows = n(), mean_age = weighted.mean(AGE, WGT), .groups = "drop")
write_csv(age05 %>% transmute(`Homeownership (HOUSECL)` = home, `Households (rows)` = rows,
                              `Average age of the reference person, years (weighted)` = round(mean_age, 2)),
          "output/tables/fig05_mean_age_by_homeownership.csv")
save_table(f05 %>% left_join(select(gaps05, age, gap), by = "age") %>%
             transmute(`Age group (AGECL)` = age, `Homeownership (HOUSECL)` = home,
                       `Households (rows)` = households, `Households with HRETQLIQ = 1 (rows)` = with_balance,
                       `% with HRETQLIQ = 1, weighted (drawn)` = round(pct_weighted, 1),
                       `% with HRETQLIQ = 1, unweighted share of rows (not drawn)` = round(pct_unweighted, 1),
                       `Owners minus non-owners, percentage points (weighted)` = round(gap, 1),
                       `Flag (fewer than 30 rows)` = ifelse(households < 30, "fewer than 30 rows", "")),
           "fig05_age_homeownership_retirement_share")
title_05 <- paste(
  "In every age group, homeowners are far more likely than non-owners to have a retirement",
  "account: among households aged 55–64, 72.5% of owners have one (657 surveyed) compared with",
  "34.3% of non-owners (184 surveyed), and the gap is between 19 and 38 percentage points in every age group.")
dodge <- position_dodge(width = 0.8)
p05 <- ggplot(f05, aes(x = age, y = pct_weighted, fill = home)) +
  geom_col(position = dodge, width = 0.75) +
  geom_text(aes(y = 2, label = paste0("n=", scales::comma(households))),
            position = dodge, vjust = 0, size = 2.7, colour = ink, fontface = "bold") +
  geom_text(aes(label = sprintf("%.1f", pct_weighted)),
            position = dodge, vjust = -0.35, size = 2.8, colour = ink) +
  # gap, in percentage points, placed just above the taller bar of each pair
  geom_text(data = gaps05, aes(x = age, y = top + 9, label = sprintf("gap %.1f pts", gap)),
            inherit.aes = FALSE, size = 2.7, colour = muted, fontface = "italic") +
  scale_fill_cat("HOUSECL") +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 20), labels = pct_lab, expand = c(0, 0)) +
  labs(title = stringr::str_wrap(title_05, 90),
       x = "Age group of the household's reference person",
       y = "Households with a retirement\nbalance above $0 (%, weighted)",
       caption = caption_text(nrow(d), width = 95, extra = paste(
         "Bars: weighted share of U.S. households with a retirement balance above $0 (\"have a",
         "retirement account\" in the title), number above each bar in %; n = sample households in the bar;",
         "gap = owners minus non-owners, percentage points. Each age group is a different set of",
         "households in one survey year, not the same households followed over time.",
         "Variables (codebook): AGECL, HOUSECL, HRETQLIQ."))) +
  theme_project(11) +
  theme(plot.title = element_text(size = rel(0.85)))
save_png_pdf(p05, "fig05_age_homeownership_retirement_share", height = 5.4)

# =============================================================================
# Figure 6 — plan row 12: within each age group under 65, share with NO
# retirement balance by work status. Weighted. Dot plot; open dots mark
# groups with fewer than 30 rows.
# =============================================================================
f06 <- d %>%
  filter(AGECL %in% c("1 = <35", "2 = 35-44", "3 = 45-54", "4 = 55-64")) %>%
  mutate(age = droplevels(as_cat(AGECL, "AGECL")), work = as_cat(OCCAT1, "OCCAT1")) %>%
  group_by(age, work) %>%
  summarise(rows = n(), pct_no = 100 * sum(WGT * (HRETQLIQ == 0)) / sum(WGT), .groups = "drop") %>%
  mutate(size_flag = factor(ifelse(rows < 30, "Fewer than 30 rows", "30 rows or more"),
                            levels = c("30 rows or more", "Fewer than 30 rows")))
emp <- filter(f06, work == "Works for someone else")
se  <- filter(f06, work == "Self-employed/partnership")
stopifnot(nrow(emp) == 4, nrow(se) == 4, all(se$rows >= 30), all(emp$rows >= 30))
se_higher <- all(se$pct_no > emp$pct_no)
e64 <- filter(emp, age == "55–64"); s64 <- filter(se, age == "55–64")
title_06 <- if (se_higher) {
  sprintf(paste("In every age group under 65, self-employed households are more often without",
                "a retirement balance than employees: at ages 55–64, %.1f%% vs %.1f%%"),
          s64$pct_no, e64$pct_no)
} else {
  sprintf(paste("Under 65, households not working are the most often without a retirement balance;",
                "at ages 55–64, %.1f%% of the self-employed and %.1f%% of employees have none"),
          s64$pct_no, e64$pct_no)
}
save_table(f06 %>% transmute(`Age group (AGECL)` = age, `Work status (OCCAT1)` = work, `Households (rows)` = rows,
                             `% without a retirement balance (weighted)` = round(pct_no, 1),
                             `Flag` = ifelse(rows < 30, "fewer than 30 rows", "")),
           "fig06_no_balance_age_by_work_status")
p06 <- ggplot(f06, aes(x = age, y = pct_no, colour = work)) +
  geom_point(aes(shape = size_flag), position = position_dodge(width = 0.6), size = 3.4, stroke = 1.1) +
  scale_colour_cat("OCCAT1") +
  scale_shape_manual(values = c("30 rows or more" = 16, "Fewer than 30 rows" = 1), name = NULL, drop = FALSE) +
  scale_y_continuous(limits = c(0, 100), breaks = seq(0, 100, 20), labels = pct_lab, expand = c(0, 0)) +
  guides(colour = guide_legend(ncol = 2, order = 1), shape = guide_legend(order = 2)) +
  labs(title = stringr::str_wrap(title_06, 80),
       x = "Age group of the household's reference person",
       y = "Households without a retirement\nbalance (%, weighted)",
       caption = caption_text(sum(f06$rows), width = 95, extra = paste(
         "Households whose reference person is under 65. Open dots: fewer than 30 sample households behind",
         "the figure. Variables (codebook): AGECL, OCCAT1, HRETQLIQ."))) +
  theme_project(11) +
  theme(legend.box = "vertical", legend.text = element_text(size = rel(0.8)),
        plot.title = element_text(size = rel(0.95)))
save_png_pdf(p06, "fig06_no_balance_age_by_work_status", height = 5.4)

message("\n09_figures.R: six figures written to output/figures.")

# Record each figure's title for the interactive page (docs/index.html)
for (i in 1:6) record_title(c("fig01_correlation_heatmap", "fig02_dollar_concentration_by_income",
                              "fig03_education_retirement_share", "fig04_balance_distribution_by_degree",
                              "fig05_age_homeownership_retirement_share", "fig06_no_balance_age_by_work_status")[i],
                            get(sprintf("title_%02d", i)))
