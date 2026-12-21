# =============================================================================
# style.R — One shared style for every figure in the project
#
# Purpose : The single place where category labels, category order, colours,
#           the plot theme and the caption are defined, so every figure (in the
#           LaTeX report, the slides and the HTML report) looks like one family.
#           Not a numbered step: figure scripts load it with
#             source("scripts/style.R")
#           08_style_sheet.R exports the same colours for the HTML page.
# Inputs  : none
# Outputs : none (defines objects only)
#
# Rules this file enforces
#   * Each category has ONE colour, used in every figure, static or HTML.
#   * Ordered groupings (age, income, education) use one hue that gets darker
#     as the group goes up, so the order can be read from lightness alone,
#     which also works for readers with colour-vision deficiency.
#   * Unordered groupings and yes/no variables use the Okabe-Ito palette,
#     designed to stay distinguishable for the common colour-vision
#     deficiencies.
#   * Labels and their order are the owner's (set 2026-12-17).
# =============================================================================

library(ggplot2)

# --- 1. Display labels, in their meaningful order, keyed by the stored value ---
# Names = value stored in data/processed/scf2025_households.csv;
# values = the owner's display label. The order here is the order on every
# axis and in every legend.
cat_labels <- list(
  HRETQLIQ = c("1" = "Yes", "0" = "No"),
  EDCL = c("1 = no high school diploma/GED"    = "No high school diploma/GED",
           "2 = high school diploma or GED"    = "High school diploma or GED",
           "3 = some college or Assoc. degree" = "Some college or associate degree",
           "4 = Bachelors degree or higher"    = "Bachelor's degree or higher"),
  AGECL = c("1 = <35"   = "Under 35",
            "2 = 35-44" = "35–44",
            "3 = 45-54" = "45–54",
            "4 = 55-64" = "55–64",
            "5 = 65-74" = "65–74",
            "6 = >=75"  = "75 and older"),
  INCCAT = c("1" = "0–20th",  "2" = "20–40th", "3" = "40–60th",
             "4" = "60–80th", "5" = "80–90th", "6" = "90–100th"),
  OCCAT1 = c("1 = work for someone else" = "Works for someone else",
             "2 = self-employed/partnership" = "Self-employed/partnership",
             "3 = retired/disabled + (student/homemaker/misc. not working and age 65 or older)" =
               "Retired/disabled or not working and 65+",
             "4 = other groups not working (mainly those under 65 and out of the labor force)" =
               "Other not working, mainly under 65"),
  HOUSECL = c("1" = "Owns", "0" = "Does not own")
)

# Legend / axis titles (the owner's plain-word names for each variable)
cat_titles <- c(
  HRETQLIQ = "Has a retirement account",
  EDCL     = "Education",
  AGECL    = "Age group",
  INCCAT   = "Income group by percentile",
  OCCAT1   = "Work status",
  HOUSECL  = "Homeownership"
)

# --- 2. One colour per category ---------------------------------------------------
# Okabe-Ito colours (unordered and yes/no):
#   blue #0072B2, vermillion #D55E00, bluish green #009E73, orange #E69F00,
#   sky blue #56B4E9, reddish purple #CC79A7.
# Sequential single-hue ramps (ordered): ColorBrewer Blues, Oranges, Purples,
# with the palest steps left out so every colour shows on a white page.
cat_colors <- list(
  HRETQLIQ = c("Yes" = "#0072B2", "No" = "#D55E00"),
  HOUSECL  = c("Owns" = "#009E73", "Does not own" = "#E69F00"),
  OCCAT1   = c("Works for someone else"                  = "#0072B2",
               "Self-employed/partnership"               = "#E69F00",
               "Retired/disabled or not working and 65+" = "#009E73",
               "Other not working, mainly under 65"      = "#CC79A7"),
  AGECL    = setNames(c("#9ECAE1", "#6BAED6", "#4292C6", "#2171B5", "#08519C", "#08306B"),
                      unname(cat_labels$AGECL)),
  INCCAT   = setNames(c("#FDAE6B", "#FD8D3C", "#F16913", "#D94801", "#A63603", "#7F2704"),
                      unname(cat_labels$INCCAT)),
  EDCL     = setNames(c("#BCBDDC", "#9E9AC8", "#756BB1", "#54278F"),
                      unname(cat_labels$EDCL))
)

# A derived two-group variable used in Figure 4: EDCL 4 vs EDCL 1-3.
# "Bachelor's degree or higher" keeps EDCL group 4's colour; the combined
# lower groups get a neutral grey (they are not one of EDCL's categories).
cat_colors$DEGREE <- c("Bachelor's degree or higher" = "#54278F",
                       "No bachelor's degree"        = "#8C8C8C")
cat_titles <- c(cat_titles, DEGREE = "Education")

# Plain-word names for the numeric variables (Figure 1 axes), with units,
# in the order used on the heat map: targets first.
var_plain <- c(
  HRETQLIQ      = "Has a retirement balance (1 = yes)",
  RETQLIQ       = "Retirement balance ($)",
  RETQLIQ_LOG1P = "Retirement balance, log scale",
  INCOME        = "Household income ($)",
  INCCAT        = "Income group (1 = lowest, 6 = highest)",
  NETWORTH      = "Net worth ($)",
  HOUSECL       = "Owns home (1 = yes)",
  MARRIED       = "Married or partnered (1 = yes)",
  KIDS          = "Number of children",
  AGE           = "Age of reference person (years)"
)

# Colours for continuous scales (e.g. the correlation heat map):
# diverging, centred on zero; purple = negative, white = 0, orange = positive.
div_colors <- c(low = "#5E3C99", mid = "#FFFFFF", high = "#E66101")

# Neutral colours for text, grid lines and single-series marks
ink   <- "#222222"
muted <- "#6B6B6B"
grid  <- "#E5E5E5"
single_series <- "#0072B2"

# --- 3. Helpers --------------------------------------------------------------------
# Turn a stored column into an ordered factor with the owner's labels.
as_cat <- function(x, var) {
  lv <- cat_labels[[var]]
  factor(unname(lv[as.character(x)]), levels = unname(lv))
}

# ggplot colour/fill scales that always give the same category the same colour.
scale_fill_cat   <- function(var, ...) scale_fill_manual(values = cat_colors[[var]],
                                                         name = cat_titles[[var]], drop = FALSE, ...)
scale_colour_cat <- function(var, ...) scale_colour_manual(values = cat_colors[[var]],
                                                           name = cat_titles[[var]], drop = FALSE, ...)

# One caption format: data source and the number of rows shown.
# Lines are wrapped so the caption fits a 6.5-inch figure.
caption_text <- function(n_rows, extra = NULL, weighted = TRUE, width = 110) {
  src <- paste0("Source: Federal Reserve Board, 2025 Survey of Consumer Finances ",
                "(version 1 of 5 imputed versions), ",
                if (weighted) "weighted" else "unweighted", ". Rows shown: ",
                format(n_rows, big.mark = ","), " households.")
  paste(stringr::str_wrap(c(extra, src), width = width), collapse = "\n")
}

# --- 4. One theme ---------------------------------------------------------------------
# White background, light horizontal grid only, no box, no 3-D, no decoration.
# base_size 11 is legible at report width (6.5 in) and on a slide.
theme_project <- function(base_size = 11) {
  theme_minimal(base_size = base_size, base_family = "") +
    theme(
      plot.background    = element_rect(fill = "white", colour = NA),
      panel.background   = element_rect(fill = "white", colour = NA),
      panel.grid.major.x = element_blank(),
      panel.grid.minor   = element_blank(),
      panel.grid.major.y = element_line(colour = grid, linewidth = 0.4),
      axis.ticks         = element_blank(),
      axis.title         = element_text(colour = ink),
      axis.text          = element_text(colour = ink),
      plot.title         = element_text(face = "bold", colour = ink, size = rel(1.15)),
      plot.subtitle      = element_text(colour = muted),
      plot.caption       = element_text(colour = muted, hjust = 0, size = rel(0.75)),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      legend.position    = "top",
      legend.justification = "left",
      legend.title       = element_text(colour = ink, face = "bold"),
      strip.text         = element_text(colour = ink, face = "bold", hjust = 0)
    )
}

# Standard sizes (inches) so text is the same size everywhere.
fig_size <- list(report = c(width = 6.5, height = 4.5),
                 slide  = c(width = 10,  height = 5.6))

# Save one figure in the project's standard way: PNG, 300 dpi, white background.
save_fig <- function(plot, name, size = "report") {
  ggsave(file.path("output/figures", name), plot,
         width = fig_size[[size]][["width"]], height = fig_size[[size]][["height"]],
         dpi = 300, bg = "white", device = ragg::agg_png)
  message("Saved output/figures/", name)
}

# --- Figure titles for the HTML report -------------------------------------------
# Each figure script records the title it drew, so the interactive page
# (docs/index.html) shows exactly the same finding sentence.
# One row per figure in output/tables/figure_titles.csv; a rerun replaces the row.
record_title <- function(figure, title) {
  f <- "output/tables/figure_titles.csv"
  old <- if (file.exists(f)) readr::read_csv(f, show_col_types = FALSE, col_types = "cc") else
    tibble::tibble(figure = character(), title = character())
  new <- dplyr::bind_rows(dplyr::filter(old, figure != !!figure), tibble::tibble(figure = figure, title = title))
  readr::write_csv(dplyr::arrange(new, figure), f)
}
