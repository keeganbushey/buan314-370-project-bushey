# =============================================================================
# 02_check_unit.R — Check what one row of the data stands for
#
# Purpose : Test that one row is one U.S. family in one of the five imputed
#           versions ("implicates") the Federal Reserve publishes, and that the
#           column Y1 identifies each row. Nothing in the data is changed.
#           The script stops with a clear message if any check fails.
# Inputs  : data/raw/SCFP2025.csv
# Outputs : output/tables/unit_checks.csv (one row per check: expected,
#           found, passed)
#
# The publisher's definition (codebook, quoted in data_provenance.md):
#   Y1 = family ID (YY1) x 10 + implicate number (1 to 5),
#   and the public file has 21,800 rows for 4,360 families.
# =============================================================================

library(readr)
library(dplyr)

# --- 1. Read only the two ID columns (the rest are not needed here) -----------
ids <- read_csv("data/raw/SCFP2025.csv",
                col_select = c(YY1, Y1),
                col_types  = cols(.default = col_double()),
                show_col_types = FALSE)

# --- 2. Work out each row's implicate number and its expected Y1 -------------
# The implicate is the last digit of Y1 (Y1 modulo 10, i.e. the remainder
# after dividing by 10).
ids <- ids |>
  mutate(implicate   = Y1 %% 10,
         y1_expected = YY1 * 10 + implicate)

# Rows per family: every family should appear exactly 5 times.
per_family <- count(ids, YY1, name = "rows")

# --- 3. Run the checks --------------------------------------------------------
publisher_rows     <- 21800
publisher_families <- 4360

checks <- tibble::tribble(
  ~check, ~expected, ~found,
  "Rows in the file (publisher: 21,800)",
    publisher_rows, nrow(ids),
  "Families, i.e. distinct YY1 (publisher: 4,360)",
    publisher_families, n_distinct(ids$YY1),
  "Rows with a missing YY1 or Y1",
    0, sum(is.na(ids$YY1) | is.na(ids$Y1)),
  "Y1 values that appear more than once",
    0, sum(duplicated(ids$Y1)),
  "Families that do not have exactly 5 rows",
    0, sum(per_family$rows != 5),
  "Rows whose last digit of Y1 is not 1 to 5",
    0, sum(!ids$implicate %in% 1:5),
  "Rows where Y1 is not YY1 x 10 + last digit",
    0, sum(ids$Y1 != ids$y1_expected),
  "Families missing one of the implicates 1-5",
    0, ids |> distinct(YY1, implicate) |> count(YY1) |> filter(n != 5) |> nrow()
) |>
  mutate(passed = expected == found)

# --- 4. Save and show the results ---------------------------------------------
write_csv(checks, "output/tables/unit_checks.csv")
print(as.data.frame(checks), right = FALSE)

# --- 5. Stop loudly if anything failed ----------------------------------------
if (!all(checks$passed)) {
  stop("The unit-of-observation checks failed for:\n  ",
       paste(checks$check[!checks$passed], collapse = "\n  "),
       "\nSee output/tables/unit_checks.csv. Do not analyse the data until ",
       "this is explained.", call. = FALSE)
}
message("All unit checks passed: one row = one family in one implicate; ",
        "Y1 identifies every row.")
