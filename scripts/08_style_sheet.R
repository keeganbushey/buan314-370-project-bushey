# =============================================================================
# 08_style_sheet.R — Export the shared figure style and check it
#
# Purpose : Take the labels and colours defined once in scripts/style.R and
#           (1) check that every value stored in the processed data has a
#               label and a colour;
#           (2) write them as a table for the report and as JSON + CSS for the
#               HTML report, so the web page uses exactly the same colours;
#           (3) draw a swatch sheet showing each colour as seen with normal
#               vision and with the three common colour-vision deficiencies
#               (simulated with the colorspace package).
# Inputs  : scripts/style.R, data/processed/scf2025_households.csv
# Outputs : output/tables/category_colors.csv
#           docs/assets/palette.json   (read by the HTML report's JavaScript)
#           docs/assets/palette.css    (CSS variables for the HTML report)
#           output/tables/color_contrast_check.csv
#           output/figures/style_palette.png
# =============================================================================

library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)
source("scripts/style.R")

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)

# --- 1. Every stored value has a label, and every label a colour ---------------
for (v in names(cat_labels)) {
  stored  <- sort(unique(as.character(d[[v]])))
  missing <- setdiff(stored, names(cat_labels[[v]]))
  if (length(missing)) stop(v, ": stored value(s) with no label: ", paste(missing, collapse = ", "))
  no_col  <- setdiff(unname(cat_labels[[v]]), names(cat_colors[[v]]))
  if (length(no_col)) stop(v, ": label(s) with no colour: ", paste(no_col, collapse = ", "))
}

# Ordered groupings must get darker step by step (lightness = L in the HCL
# colour space, 0 = black, 100 = white).
for (v in c("AGECL", "INCCAT", "EDCL")) {
  L <- as(colorspace::hex2RGB(cat_colors[[v]]), "polarLUV")@coords[, "L"]
  if (any(diff(L) >= 0)) stop(v, ": colours do not get darker step by step")
}

# Every pair of colours within one variable must stay clearly different under
# normal vision and the three simulated colour-vision deficiencies.
# Measure: CIE76 colour difference (delta E) in the Lab colour space; about 2 is
# the smallest difference people notice; 9 is this project's minimum.
MIN_DELTA_E <- 9
vision_fns <- list("Normal vision" = identity,
                   "Deuteranopia (green-weak)" = colorspace::deutan,
                   "Protanopia (red-weak)" = colorspace::protan,
                   "Tritanopia (blue-weak)" = colorspace::tritan)
delta_e <- function(hex) {
  lab <- as(colorspace::hex2RGB(hex), "LAB")@coords
  m <- as.matrix(dist(lab)); rownames(m) <- colnames(m) <- names(hex); m
}
contrast <- bind_rows(lapply(names(cat_colors), function(v) bind_rows(lapply(names(vision_fns), function(vn) {
  shown <- setNames(vision_fns[[vn]](cat_colors[[v]]), names(cat_colors[[v]]))
  m <- delta_e(shown); m[lower.tri(m, diag = TRUE)] <- NA
  k <- which(m == min(m, na.rm = TRUE), arr.ind = TRUE)[1, ]
  tibble(variable = v, vision = vn, closest_pair = paste(rownames(m)[k[1]], "vs", colnames(m)[k[2]]),
         min_delta_e = round(min(m, na.rm = TRUE), 1))
}))))
contrast <- contrast %>% mutate(passes = min_delta_e >= MIN_DELTA_E)
write_csv(contrast, "output/tables/color_contrast_check.csv")
message("Saved output/tables/color_contrast_check.csv; smallest delta E: ", min(contrast$min_delta_e))
if (!all(contrast$passes)) {
  print(as.data.frame(filter(contrast, !passes)))
  stop("Some colours are too close (delta E below ", MIN_DELTA_E, ").")
}

# --- 2. The colour table -----------------------------------------------------------
col_tab <- bind_rows(lapply(names(cat_labels), function(v) {
  tibble(variable = v,
         variable_title = cat_titles[[v]],
         order = seq_along(cat_labels[[v]]),
         stored_value = names(cat_labels[[v]]),
         label = unname(cat_labels[[v]]),
         hex = unname(cat_colors[[v]][unname(cat_labels[[v]])]),
         rows_in_processed_file = as.integer(table(factor(as.character(d[[v]]),
                                                          levels = names(cat_labels[[v]])))))
}))
# Derived groupings (colours only; not stored as a column in the processed data)
col_tab <- bind_rows(col_tab, tibble(variable = "DEGREE", variable_title = cat_titles[["DEGREE"]],
  order = 1:2, stored_value = c("EDCL 4", "EDCL 1-3"), label = names(cat_colors$DEGREE),
  hex = unname(cat_colors$DEGREE), rows_in_processed_file = c(sum(d$EDCL == "4 = Bachelors degree or higher"),
                                                             sum(d$EDCL != "4 = Bachelors degree or higher"))))
write_csv(col_tab, "output/tables/category_colors.csv")
message("Saved output/tables/category_colors.csv (", nrow(col_tab), " categories)")

# --- 3. The same colours for the HTML report -----------------------------------------
dir.create("docs/assets", recursive = TRUE, showWarnings = FALSE)
json <- list(
  note = "Written by scripts/08_style_sheet.R from scripts/style.R. Do not edit by hand.",
  variables = lapply(setNames(names(cat_labels), names(cat_labels)), function(v) list(
    title = unname(cat_titles[[v]]),
    categories = lapply(seq_along(cat_labels[[v]]), function(i) list(
      stored_value = names(cat_labels[[v]])[i],
      label = unname(cat_labels[[v]])[i],
      color = unname(cat_colors[[v]][unname(cat_labels[[v]])[i]])))
  )),
  derived = list(DEGREE = list(title = unname(cat_titles[["DEGREE"]]),
    categories = lapply(names(cat_colors$DEGREE), function(l) list(label = l, color = unname(cat_colors$DEGREE[[l]]))))),
  diverging = as.list(div_colors),
  neutral = list(ink = ink, muted = muted, grid = grid, single_series = single_series)
)
jsonlite::write_json(json, "docs/assets/palette.json", auto_unbox = TRUE, pretty = TRUE)

# CSS variable name, e.g. --agecl-under-35
css_name <- function(v, lab) paste0("--", sub("-$", "", gsub("-+", "-", paste0(tolower(v), "-",
                                    gsub("[^a-z0-9]+", "-", tolower(lab))))))
css <- c("/* Written by scripts/08_style_sheet.R from scripts/style.R. Do not edit by hand. */",
         ":root {",
         paste0("  ", css_name(col_tab$variable, col_tab$label), ": ", col_tab$hex, ";"),
         paste0("  --diverging-", names(div_colors), ": ", div_colors, ";"),
         paste0("  --ink: ", ink, ";"), paste0("  --muted: ", muted, ";"),
         paste0("  --grid: ", grid, ";"), paste0("  --single-series: ", single_series, ";"),
         "}")
stopifnot(!anyDuplicated(css_name(col_tab$variable, col_tab$label)))
writeLines(css, "docs/assets/palette.css")
message("Saved docs/assets/palette.json and docs/assets/palette.css")

# --- 4. Swatch sheet, with simulated colour-vision deficiencies -------------------
sw <- bind_rows(lapply(names(vision_fns), function(vn) {
  col_tab %>% mutate(vision = vn, shown = vision_fns[[vn]](hex))
})) %>%
  mutate(vision = factor(vision, levels = names(vision_fns)),
         # dark text on pale tiles, white text on dark tiles
         text_col = ifelse(as(colorspace::hex2RGB(shown), "polarLUV")@coords[, "L"] > 60, ink, "white"),
         row = factor(paste0(variable_title, " (", variable, ")"),
                      levels = rev(unique(paste0(col_tab$variable_title, " (", col_tab$variable, ")")))))
p <- ggplot(sw, aes(x = order, y = row)) +
  geom_tile(aes(fill = shown), colour = "white", linewidth = 1.2, width = 0.95, height = 0.85) +
  geom_text(data = filter(sw, vision == "Normal vision"),
            aes(label = stringr::str_wrap(label, 14), colour = text_col), size = 2.1,
            fontface = "bold", lineheight = 0.85) +
  scale_fill_identity() +
  scale_colour_identity() +
  facet_wrap(~ vision, ncol = 1) +
  scale_x_continuous(breaks = 1:6, labels = paste("Category", 1:6), expand = c(0.01, 0.01)) +
  labs(title = "One colour per category, used in every figure",
       subtitle = "Top panel: normal vision, with labels. Lower panels: the same colours as simulated for the three common colour-vision deficiencies.",
       x = "Category, in display order", y = NULL,
       caption = paste0("Colours from scripts/style.R (Okabe-Ito for unordered and yes/no; ",
                        "ColorBrewer single-hue ramps for ordered groups). Simulation: colorspace package.")) +
  theme_project(10) +
  theme(panel.grid = element_blank(), legend.position = "none")
ggsave("output/figures/style_palette.png", p, width = 10, height = 13, dpi = 300, bg = "white",
       device = ragg::agg_png)   # PNGs drawn with ragg, named so its version is recorded
message("Saved output/figures/style_palette.png")
