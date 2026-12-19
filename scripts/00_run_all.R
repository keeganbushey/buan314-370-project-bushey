# =============================================================================
# 00_run_all.R — Master script
# Purpose : Rebuild the entire analysis from the raw data in one command.
#           Every numbered script (01_, 02_, ...) runs in order, each in its
#           own fresh R session, so no script can depend on anything left in
#           memory by an earlier one. After each step it reports the time
#           taken and the files that step wrote.
# Run     : from the project root folder, either
#             in RStudio (project open):  source("scripts/00_run_all.R")
#             in a terminal:              Rscript scripts/00_run_all.R
# Inputs  : data/raw/*, scripts/[0-9][0-9]_*.R
# Outputs : data/processed/*, output/tables/*, output/figures/*,
#           documentation/ files written by scripts 01, 03, 05,
#           output/run_report.csv (one row per file written: step, file, size),
#           output/session_info.txt (R and package versions used)
# Packages: exact versions in renv.lock, installed by renv into renv/library/
# =============================================================================

# --- 1. Make sure we are in the project root ---------------------------------
if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("Please run this from the project root folder. In RStudio, open the ",
       "project file buan314-370-project-bushey.Rproj first.")
}
run_start <- Sys.time()

# --- 2. Exact package versions (renv.lock) -----------------------------------
# renv.lock lists every package the project uses, with the exact version the
# owner used (the packages the scripts load, plus their dependencies; all from CRAN). renv
# installs those versions into renv/library/ inside this folder, separate from
# the reader's other R work, and the check below stops the run if any loaded
# version differs. To add a package: add it to `packages`, install it, then
# list it under Imports in DESCRIPTION, run renv::snapshot() and commit
# renv.lock.
packages <- c("colorspace", "dplyr", "ggplot2", "jsonlite", "openssl", "ragg", "readr",
              "scales", "stringr", "tibble", "tidyr")   # same list as Imports in DESCRIPTION

if (Sys.getenv("RENV_PROJECT") == "") source(".Rprofile")   # e.g. run with --vanilla
message("Checking package versions against renv.lock (first run installs them; this can take several minutes) ...")
renv::restore(prompt = FALSE)

lock <- jsonlite::fromJSON("renv.lock", simplifyVector = FALSE)
wanted <- vapply(lock$Packages, function(p) p$Version, character(1))
have   <- vapply(names(wanted), function(p)
  tryCatch(as.character(packageVersion(p)), error = function(e) NA_character_),   # the copy R will load
  character(1))
same <- mapply(function(h, w) !is.na(h) && package_version(h) == package_version(w), have, wanted)
bad  <- names(wanted)[!same]
if (length(bad) > 0) {
  stop("These packages are not at the version in renv.lock:\n",
       paste0("  ", bad, ": have ", have[bad], ", need ", wanted[bad], collapse = "\n"))
}
message(sprintf("All %d packages match renv.lock.", length(wanted)))
if (as.character(getRversion()) != lock$R$Version) {
  message("Note: this is R ", getRversion(), "; the results were produced with R ",
          lock$R$Version, ". Package versions match; R itself differs.")
}

# --- 3. Make sure output folders exist ---------------------------------------
for (d in c("data/processed", "output/tables", "output/figures")) {
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
}

# --- 4. Helper: every file's last-change time (to see what a step wrote) ------
watched <- c("data", "output", "documentation", "docs", "report")
snapshot <- function() {
  f <- list.files(watched, recursive = TRUE, full.names = TRUE, all.files = TRUE)
  f <- f[!grepl("(^|/)\\.gitkeep$|(^|/)\\.DS_Store$", f)]
  setNames(file.mtime(f), f)
}

# --- 5. Run every numbered script, each in a fresh R session ------------------
scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.R$", full.names = TRUE))
scripts <- scripts[basename(scripts) != "00_run_all.R"]
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
log_dir <- "output/run_logs"
dir.create(log_dir, showWarnings = FALSE)

report <- list()
for (i in seq_along(scripts)) {
  s <- scripts[i]
  before <- snapshot()
  t0 <- Sys.time()
  log_file <- file.path(log_dir, sub("\\.R$", ".log", basename(s)))
  # A new R process: starts empty (no saved workspace), loads only the
  # project's .Rprofile (which switches on the locked package library),
  # sets the seed, runs the script, ends.
  status <- system2(rscript,
                    c("--no-save", "--no-restore", "-e",
                      shQuote(sprintf("set.seed(314); source('%s', echo = FALSE)", s))),
                    stdout = log_file, stderr = log_file)
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  after <- snapshot()
  written <- names(after)[is.na(before[names(after)]) | after > before[names(after)]]
  written <- setdiff(sort(written), log_file)

  if (status != 0) {
    message(sprintf("[%2d/%d] FAILED  %s after %.1f s. Last lines of %s:",
                    i, length(scripts), basename(s), secs, log_file))
    message(paste(tail(readLines(log_file, warn = FALSE), 20), collapse = "\n"))
    stop("Stopped at ", basename(s), ". Nothing after it was run.")
  }
  message(sprintf("[%2d/%d] done    %-28s %5.1f s   %d file(s) written",
                  i, length(scripts), basename(s), secs, length(written)))
  for (w in written) message("          ", w)
  report[[i]] <- data.frame(step = i, script = basename(s), seconds = round(secs, 1),
                            file = if (length(written)) written else NA_character_,
                            bytes = if (length(written)) file.size(written) else NA_real_)
}

# --- 6. Record the software versions used ------------------------------------
suppressPackageStartupMessages(invisible(lapply(packages, library, character.only = TRUE)))
writeLines(capture.output(sessionInfo()), "output/session_info.txt")

# --- 7. Keep files over 50 MB out of Git -------------------------------------
# Git's ignore file cannot filter by size, so we list every large file by name
# between the marker lines at the bottom of .gitignore.
size_limit <- 50 * 1024^2
all_files  <- list.files(".", recursive = TRUE, all.files = TRUE, no.. = TRUE)
all_files  <- all_files[!grepl("^\\.git/|^renv/(library|root)/", all_files)]
big_files  <- sort(all_files[file.size(all_files) > size_limit])

gi        <- readLines(".gitignore")
start_mk  <- grep("^# >>> large files", gi)
end_mk    <- grep("^# <<< large files", gi)
if (length(start_mk) == 1 && length(end_mk) == 1 && end_mk > start_mk) {
  gi <- c(gi[seq_len(start_mk)], if (length(big_files)) paste0("/", big_files),
          gi[end_mk:length(gi)])
  writeLines(gi, ".gitignore")
  if (length(big_files)) {
    message("Files over 50 MB kept out of Git: ", paste(big_files, collapse = ", "))
  }
} else {
  warning("Could not find the large-file markers in .gitignore; large files not checked.")
}

# --- 8. Summary ----------------------------------------------------------------
report <- do.call(rbind, report)
write.csv(report, "output/run_report.csv", row.names = FALSE)
total <- as.numeric(difftime(Sys.time(), run_start, units = "secs"))
message(sprintf("\nAll done: %d scripts in %.0f seconds; %d files written (list in output/run_report.csv).",
                length(scripts), total, length(unique(na.omit(report$file)))))
message("Software versions saved to output/session_info.txt")
