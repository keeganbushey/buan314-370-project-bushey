# =============================================================================
# 15_package_record.R — Record the R and package versions the project uses
#
# Purpose : Find every package the scripts in scripts/ load or call (by reading
#           the scripts: library(), require(), pkg::), compare that list with
#           renv.lock (the reinstallable record of exact versions), and write a
#           plain-text copy for readers: R version, each package the scripts
#           use with its version and the scripts that use it, the dependencies
#           installed with them, any package the scripts use that is missing
#           from the record, how to restore, and renv.lock itself, word for word.
#           Packages that ship with R itself (e.g. grDevices) are listed as
#           part of R. Changes no data.
# Inputs  : scripts/*.R, renv.lock, DESCRIPTION
# Outputs : documentation/package_versions.txt (whole file rewritten)
#           output/tables/package_record.csv (one row per package)
# =============================================================================

library(dplyr)
library(readr)

lock <- jsonlite::fromJSON("renv.lock", simplifyVector = FALSE)
locked <- tibble(
  package = names(lock$Packages),
  version = vapply(lock$Packages, function(p) p$Version, character(1)),
  source  = vapply(lock$Packages, function(p) if (is.null(p$Repository)) p$Source else p$Repository, character(1)))

# --- 1. Every package the scripts load or call (read from the scripts) --------
scan <- renv::dependencies("scripts", quiet = TRUE, progress = FALSE)
used <- scan %>%
  mutate(script = basename(Source)) %>%
  group_by(package = Package) %>%
  summarise(used_by = paste(sort(unique(script)), collapse = ", "), .groups = "drop")

base_pkgs <- rownames(installed.packages(priority = "base"))
used <- used %>% mutate(part_of_R = package %in% base_pkgs)

# --- 2. Which used packages are missing from the record? -----------------------
missing <- used %>% filter(!part_of_R, !package %in% locked$package)

# --- 3. Table: used packages, then dependencies ---------------------------------
record <- bind_rows(
  used %>% filter(!part_of_R) %>% left_join(locked, by = "package") %>%
    mutate(role = "loaded by the scripts"),
  used %>% filter(part_of_R) %>%
    mutate(version = lock$R$Version, source = "part of R", role = "loaded by the scripts (ships with R)"),
  locked %>% filter(!package %in% used$package) %>%
    mutate(used_by = "", role = "dependency (installed with the packages above)")
) %>% select(role, package, version, source, used_by)
write_csv(record, "output/tables/package_record.csv")

# --- 4. Plain-text copy -------------------------------------------------------
fmt <- function(d, cols) {
  w <- vapply(cols, function(c) max(nchar(c), nchar(d[[c]]), na.rm = TRUE), 1)
  line <- function(v) paste(mapply(function(x, n) formatC(x, width = -n), v, w), collapse = "  ")
  c(line(cols), line(strrep("-", w)), apply(d[cols], 1, line))
}
direct <- record %>% filter(role != "dependency (installed with the packages above)")
deps   <- record %>% filter(role == "dependency (installed with the packages above)")

txt <- c(
  "PACKAGE VERSIONS USED BY THIS PROJECT",
  "Written by scripts/15_package_record.R on every run of scripts/00_run_all.R; do not edit by hand.",
  "",
  paste0("R version: ", lock$R$Version, "   (platform of the last run: ", R.version$platform, ")"),
  paste0("Package repository: CRAN (", lock$R$Repositories[[1]]$URL, ")"),
  paste0("Packages recorded: ", nrow(locked), " (", sum(direct$source != "part of R"),
         " loaded by the scripts, ", nrow(deps), " dependencies)"),
  "",
  "HOW TO RESTORE THESE VERSIONS",
  paste("Open the project in RStudio (double-click buan314-370-project-bushey.Rproj) and run",
        "source(\"scripts/00_run_all.R\"): it calls renv::restore(), which installs every version",
        "listed in renv.lock from CRAN into renv/library/ inside the project, and stops if any loaded",
        "version differs."),
  paste("To restore the packages without running the analysis, run renv::restore() in the project",
        "folder; with only this file, save the part under \"renv.lock, word for word\" as a file named",
        "renv.lock in an empty folder, start R there and run renv::restore()."),
  "",
  "PACKAGES THE SCRIPTS LOAD OR CALL (found by reading scripts/*.R)",
  fmt(direct, c("package", "version", "source", "used_by")),
  "",
  "DEPENDENCIES INSTALLED WITH THEM",
  fmt(deps, c("package", "version", "source")),
  "",
  "PACKAGES THE SCRIPTS LOAD THAT ARE MISSING FROM THE RECORD",
  if (nrow(missing) == 0) "None." else paste0(missing$package, " (used by ", missing$used_by, ")"),
  "",
  "renv.lock, WORD FOR WORD",
  readLines("renv.lock")
)
writeLines(txt, "documentation/package_versions.txt")

message("\n--- Packages the scripts load or call ---")
print(as.data.frame(direct), row.names = FALSE, right = FALSE)
message("\nDependencies recorded: ", nrow(deps))
message("Missing from the record: ", if (nrow(missing) == 0) "none" else paste(missing$package, collapse = ", "))
