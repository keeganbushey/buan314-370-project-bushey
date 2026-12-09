# =============================================================================
# 00_run_all.R — Master script
# Purpose : Rebuild the entire analysis from the raw data in one command.
# Run     : from the project root folder:   Rscript scripts/00_run_all.R
# Inputs  : data/raw/*
# Outputs : data/processed/*, output/tables/*, output/figures/*,
#           output/session_info.txt (R and package versions used)
# =============================================================================

# --- 1. Make sure we are in the project root ---------------------------------
if (!file.exists("CLAUDE.md") || !dir.exists("scripts")) {
  stop("Please run this from the project root folder, e.g.\n",
       "  Rscript scripts/00_run_all.R")
}

# --- 2. Packages the project needs (add new ones here) -----------------------
packages <- c("tidyverse", "janitor", "knitr", "openssl")

missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing) > 0) {
  message("Installing missing packages: ", paste(missing, collapse = ", "))
  install.packages(missing, repos = "https://cloud.r-project.org")
}

# --- 3. Make sure output folders exist ---------------------------------------
for (d in c("data/processed", "output/tables", "output/figures")) {
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
}

# --- 4. Run every numbered script (01_, 02_, ...) in order --------------------
scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.R$", full.names = TRUE))
scripts <- scripts[basename(scripts) != "00_run_all.R"]

if (length(scripts) == 0) {
  message("No analysis scripts yet (scripts/01_*.R, 02_*.R, ...). Nothing to run.")
}

for (s in scripts) {
  message("\n=== Running ", s, " ===")
  set.seed(314)                                   # same random numbers every run
  source(s, local = new.env(), echo = FALSE)      # each script runs in a clean space
}

# --- 5. Record the software versions used ------------------------------------
writeLines(capture.output(sessionInfo()), "output/session_info.txt")

# --- 6. Keep files over 50 MB out of Git -------------------------------------
# Git's ignore file cannot filter by size, so we list every large file by name
# between the marker lines at the bottom of .gitignore.
size_limit <- 50 * 1024^2
all_files  <- list.files(".", recursive = TRUE, all.files = TRUE, no.. = TRUE)
all_files  <- all_files[!grepl("^\\.git/", all_files)]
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

message("\nAll done. Software versions saved to output/session_info.txt")
