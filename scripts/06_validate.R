# =============================================================================
# 06_validate.R — Validate the processed data against the codebook and the
#                 wrangling log
#
# Purpose : Stop with a clear message if any of these is false:
#             1. the identifier is unique (YY1, and Y1)
#             2. the row count equals 4,360
#             3. every numeric variable lies inside its codebook range
#             4. every categorical variable takes only its codebook values
#             5. the row accounting in the wrangling log adds up
#           All checks run first; then every failure is listed together.
#           Changes no data.
# Inputs  : data/processed/scf2025_households.csv, documentation/codebook.md,
#           documentation/wrangling_log.md, data/raw/SCFP2025.csv (row count)
# Outputs : output/tables/validation_results.csv (one row per check)
# =============================================================================

library(readr)
library(dplyr)

d <- read_csv("data/processed/scf2025_households.csv", show_col_types = FALSE)
results <- list()
check <- function(group, what, passed, detail) {
  results[[length(results) + 1]] <<- tibble(group = group, check = what, passed = passed, detail = detail)
}

# --- Read a Markdown table into a data frame -----------------------------------
# Cells are separated by "|"; an escaped "\|" inside a cell is kept as text.
read_md_table <- function(lines) {
  rows <- lines[grepl("^\\|", lines)]
  rows <- rows[!grepl("^\\|\\s*-", rows)]                   # drop the |---| line
  split <- lapply(rows, function(r) {
    r <- gsub("\\\\\\|", "\u0001", r)                        # protect escaped pipes
    cells <- strsplit(sub("^\\|", "", sub("\\|\\s*$", "", r)), "|", fixed = TRUE)[[1]]
    trimws(gsub("\u0001", "|", cells))
  })
  header <- split[[1]]
  as_tibble(setNames(as.data.frame(do.call(rbind, split[-1]), stringsAsFactors = FALSE), header))
}

# =============================================================================
# 1. Identifier is unique
# =============================================================================
check("1 identifier", "YY1 (household ID) is unique",
      !anyDuplicated(d$YY1), sprintf("%d duplicated YY1 values", sum(duplicated(d$YY1))))
check("1 identifier", "Y1 (row ID) is unique",
      !anyDuplicated(d$Y1), sprintf("%d duplicated Y1 values", sum(duplicated(d$Y1))))

# =============================================================================
# 2. Row count
# =============================================================================
check("2 row count", "processed file has 4,360 rows",
      nrow(d) == 4360, sprintf("found %s rows", format(nrow(d), big.mark = ",")))

# =============================================================================
# 3 and 4. Values against the codebook
# =============================================================================
cb <- read_md_table(readLines("documentation/codebook.md", warn = FALSE))
stated_col   <- "Allowed values or range (stated)"
observed_col <- "Observed in processed file"

check("3/4 codebook", "every column in the file has a codebook row",
      all(names(d) %in% cb$Name),
      paste("no codebook row for:", paste(setdiff(names(d), cb$Name), collapse = ", ")))
check("3/4 codebook", "every codebook row is a column in the file",
      all(cb$Name %in% names(d)),
      paste("not in the file:", paste(setdiff(cb$Name, names(d)), collapse = ", ")))

num <- function(s) parse_number(s, locale = locale(grouping_mark = ","))
# Turn the codebook's wording into a test. Returns list(kind, test, text)
# kind = "numeric" (a range) or "categorical" (a list of allowed values).
interpret <- function(name, stated, observed) {
  s <- sub("\\s*\\(.*$", "", stated)                     # drop the "(source...)" part
  if (grepl("^one of:", stated)) {                       # categories with labels
    allowed <- trimws(strsplit(sub("^one of:\\s*", "", stated), ";\\s*(?=\\d+ = )", perl = TRUE)[[1]])
    return(list(kind = "categorical", allowed = allowed, source = "stated"))
  }
  if (grepl("^0 or 1", s)) return(list(kind = "categorical", allowed = c("0", "1"), source = "stated"))
  if (grepl("^-?[0-9,.]+ to -?[0-9,.]+$", s)) {
    lims <- num(strsplit(s, " to ")[[1]])
    # whole-number codes (like INCCAT 1 to 6) are categorical; others a range
    if (name == "INCCAT") return(list(kind = "categorical", allowed = as.character(seq(lims[1], lims[2])), source = "stated"))
    return(list(kind = "numeric", lo = lims[1], hi = lims[2], source = "stated"))
  }
  if (grepl("^(project rule: )?≥ ?0", s))                 return(list(kind = "numeric", lo = 0, hi = Inf, source = "stated"))
  if (grepl("^project rule: Y1 = YY1 × 10 \\+ 1", stated)) return(list(kind = "rule", source = "stated"))
  if (s == "not stated") {
    # No stated range: use the range or values the codebook records as observed.
    if (grepl(" to ", observed) && !grepl("\\(", observed)) {
      lims <- num(strsplit(observed, " to ")[[1]])
      return(list(kind = "numeric", lo = lims[1], hi = lims[2], source = "codebook's observed range"))
    }
  }
  stop("06_validate.R cannot interpret the codebook range for ", name, ": \"", stated,
       "\". Update the codebook or this script.", call. = FALSE)
}

fmt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
for (i in seq_len(nrow(cb))) {
  v <- cb$Name[i]
  if (!v %in% names(d)) next
  x <- d[[v]]
  rule <- interpret(v, cb[[stated_col]][i], cb[[observed_col]][i])
  if (rule$kind == "numeric") {
    bad <- sum(x < rule$lo | x > rule$hi)
    check("3 numeric range", sprintf("%s within %s to %s (%s)", v, fmt(rule$lo), fmt(rule$hi), rule$source),
          bad == 0, sprintf("%d values outside; observed %s to %s", bad, fmt(min(x)), fmt(max(x))))
  } else if (rule$kind == "categorical") {
    vals <- as.character(x)
    bad_vals <- setdiff(unique(vals), rule$allowed)
    check("4 categorical values", sprintf("%s takes only its %d codebook values", v, length(rule$allowed)),
          length(bad_vals) == 0,
          if (length(bad_vals)) paste("unexpected values:", paste(bad_vals, collapse = "; ")) else "all values allowed")
  } else if (rule$kind == "rule") {
    bad <- sum(d$Y1 != d$YY1 * 10 + 1)
    check("3 numeric range", "Y1 = YY1 × 10 + 1 (codebook project rule)", bad == 0, sprintf("%d rows break the rule", bad))
  }
}

# =============================================================================
# 5. Row accounting in the wrangling log
# =============================================================================
wl_lines <- readLines("documentation/wrangling_log.md", warn = FALSE)
wl <- read_md_table(wl_lines[seq_len(grep("^## ", wl_lines)[1] - 1)])   # the cleaning-step table only (later sections hold other tables)
before <- num(wl$`Rows before`); after <- num(wl$`Rows after`)
raw_rows <- nrow(read_csv("data/raw/SCFP2025.csv", col_select = 1, show_col_types = FALSE))

check("5 row accounting", "first step starts from the raw file's row count",
      before[1] == raw_rows, sprintf("log says %s; raw file has %s", fmt(before[1]), fmt(raw_rows)))
check("5 row accounting", "each step starts where the previous one ended",
      all(before[-1] == after[-length(after)]),
      paste("breaks at step(s):", paste(wl$Step[-1][before[-1] != after[-length(after)]], collapse = ", ")))
check("5 row accounting", "raw rows minus rows removed at each step equals processed rows",
      raw_rows - sum(before - after) == nrow(d),
      sprintf("%s - %s = %s; processed file has %s", fmt(raw_rows), fmt(sum(before - after)),
              fmt(raw_rows - sum(before - after)), fmt(nrow(d))))
# The written accounting block must agree with the step table.
acc_final <- num(sub(".*rows in the processed file: ([0-9,]+).*", "\\1",
                     grep("rows in the processed file:", wl_lines, value = TRUE)[1]))
acc_raw   <- num(sub(".*Rows in the raw file: ([0-9,]+).*", "\\1",
                     grep("Rows in the raw file:", wl_lines, value = TRUE)[1]))
acc_minus <- num(sub(".*: ", "", grep("^\\s+minus step", wl_lines, value = TRUE)))
check("5 row accounting", "the accounting block matches the step table and the files",
      isTRUE(acc_raw == raw_rows && all(acc_minus == before - after) && acc_final == nrow(d)),
      sprintf("block: raw %s, removed %s, final %s", fmt(acc_raw), fmt(sum(acc_minus)), fmt(acc_final)))

# =============================================================================
# Report: save every result, then stop if anything failed
# =============================================================================
res <- bind_rows(results)
write_csv(res, "output/tables/validation_results.csv")
# Every test, with PASS or FAIL beside it.
message(paste(sprintf("%-4s  %-20s  %s", ifelse(res$passed, "PASS", "FAIL"), res$group, res$check),
              collapse = "\n"))
message(sprintf("Validation: %d checks, %d passed, %d failed.", nrow(res), sum(res$passed), sum(!res$passed)))
if (!all(res$passed)) {
  failed <- filter(res, !passed)
  stop("VALIDATION FAILED. Do not use data/processed/scf2025_households.csv until this is fixed:\n",
       paste(sprintf("  - [%s] %s: %s", failed$group, failed$check, failed$detail), collapse = "\n"),
       "\nAll results: output/tables/validation_results.csv", call. = FALSE)
}
message("All validation checks passed. Results: output/tables/validation_results.csv")
