# =============================================================================
# 01_download_data.R — Download the raw data and record where it came from
#
# Purpose : Put the 2025 Survey of Consumer Finances (SCF) Summary Extract and
#           its data dictionary into data/raw/ under their original names, then
#           write a download record into documentation/data_provenance.md:
#           the addresses, the date and time, each file's size and checksum,
#           and the rows and columns of the data file.
# Inputs  : the Federal Reserve website (only for files missing from data/raw/)
# Outputs : data/raw/scfp2025excel.zip, data/raw/SCFP2025.csv,
#           data/raw/bulletin.macro.txt (only written if missing);
#           the "Download record" section of documentation/data_provenance.md
#
# Rules this script follows:
#   1. A raw file is never edited, overwritten or deleted.
#   2. A file already in data/raw/ with the recorded checksum (a fingerprint
#      that changes if even one character changes) is not downloaded again.
#      If its checksum differs, the script stops and changes nothing.
#   3. Downloads go to a holding folder (data/downloading/) first and move into
#      data/raw/ only if they are the real file. If the site answers with a web
#      page instead (a click-through or sign-in), or refuses, the script stops
#      and prints exactly what to click to download the file by hand.
#   4. No passwords, keys or tokens: these files are public and need no sign-in.
# =============================================================================

library(readr)

raw_dir   <- "data/raw"
hold_dir  <- "data/downloading"   # temporary; ignored by Git; removed at the end
prov_file <- "documentation/data_provenance.md"
landing   <- "https://www.federalreserve.gov/econres/scfindex.htm"
time_fmt  <- "%Y-%m-%d %H:%M:%S %Z"
run_time  <- format(Sys.time(), time_fmt)

# --- 1. What to download -----------------------------------------------------
# expected_sha256 = the fingerprints recorded at first download, 2026-12-09.
# kind            = what the real file must look like ("zip" or "text").
# manual_steps    = what to click if the download cannot be scripted.
files <- data.frame(
  file = c("scfp2025excel.zip", "SCFP2025.csv", "bulletin.macro.txt"),
  url  = c("https://www.federalreserve.gov/econres/files/scfp2025excel.zip",
           NA,  # not downloaded directly: unzipped from scfp2025excel.zip
           "https://www.federalreserve.gov/econres/files/bulletin.macro.txt"),
  kind = c("zip", "text", "text"),
  expected_sha256 = c(
    "183d1ecb39c83bd3c5bd7d69ee28ae2f96a23c2d8311650126c3c3bdbc126fb8",
    "8f6de8f528de484eeca6eb01a19566a0f084ba21452c1198e8eebf03fc43a8f8",
    "c94aa215f1293d84c3c99452dcc587659df1145fa37791fe42fb5931404173e0"),
  manual_steps = c(
    paste0("Open ", landing, ", scroll to the box 'Summary Extract Public Data', ",
           "and in the row 'CSV' click 'CSV extract data (2 MB ZIP)'."),
    "Comes from scfp2025excel.zip; get that file first.",
    paste0("Open ", landing, ", scroll to the box 'Summary Extract Public Data', ",
           "and in the Documentation column click 'SAS macro - Variable ",
           "Definitions (TXT)'. If it opens as a page, use File > Save As.")),
  stringsAsFactors = FALSE
)
files$path <- file.path(raw_dir, files$file)

sha256_of <- function(path) as.character(openssl::sha256(file(path)))

# Does a downloaded file look like the real thing, not a web page?
looks_real <- function(path, kind) {
  if (!file.exists(path) || file.size(path) == 0) return(FALSE)
  first <- readBin(path, "raw", n = 512)
  if (kind == "zip") return(identical(first[1:2], charToRaw("PK")))  # zip signature
  start <- tolower(rawToChar(first[first != as.raw(0)]))
  !grepl("<!doctype html|<html|<head|<form|sign in|log in", start)
}

stop_for_manual <- function(i, why) {
  unlink(hold_dir, recursive = TRUE)
  stop("\n\n", files$file[i], " could not be downloaded by the script (", why, ").\n",
       "Please download it by hand:\n  ", files$manual_steps[i], "\n",
       "Save it into data/raw/ under the name ", files$file[i],
       " without opening or changing it, then run the master script again.\n",
       "Tell Claude, so the manual steps get recorded in ", prov_file, ".",
       call. = FALSE)
}

# --- 2. Read the previous download record, so earlier dates carry forward ----
start_mk <- "<!-- >>> download record (written by scripts/01_download_data.R) >>> -->"
end_mk   <- "<!-- <<< download record <<< -->"
prov     <- readLines(prov_file, warn = FALSE)
s <- match(start_mk, prov); e <- match(end_mk, prov)
old_block <- if (!is.na(s) && !is.na(e) && e > s) prov[s:e] else character()

previous_obtained <- function(f) {
  row <- grep(paste0("^\\| `", f, "` \\|"), old_block, value = TRUE)
  if (length(row) == 0) return(NA_character_)
  trimws(strsplit(row[1], "|", fixed = TRUE)[[1]][4])  # 3rd column of the table
}

# --- 3. Get each file --------------------------------------------------------
files$obtained <- NA_character_
for (i in seq_len(nrow(files))) {
  f <- files$file[i]; p <- files$path[i]

  if (file.exists(p)) {
    # Already present: never touch it. Same checksum -> no download needed.
    if (sha256_of(p) != files$expected_sha256[i]) {
      stop(f, " in data/raw/ does not match its recorded checksum. ",
           "The script has changed nothing. Raw files must never be edited: ",
           "find out why it differs before going on.", call. = FALSE)
    }
    message(f, ": already in data/raw/ with the recorded checksum - not downloaded again.")
    prev <- previous_obtained(f)
    # No earlier record: use when the file was created on this computer.
    files$obtained[i] <- if (!is.na(prev)) prev else
      paste(format(file.info(p)$ctime, time_fmt), "(file timestamp)")
    next
  }

  dir.create(hold_dir, showWarnings = FALSE)
  held <- file.path(hold_dir, f)

  if (!is.na(files$url[i])) {
    # Download into the holding folder, then check it is the real file.
    message(f, ": downloading from ", files$url[i])
    ok <- tryCatch({
      download.file(files$url[i], held, mode = "wb", quiet = TRUE)
      TRUE
    }, error = function(err) FALSE, warning = function(w) FALSE)
    if (!ok) stop_for_manual(i, "the site refused or could not be reached")
    if (!looks_real(held, files$kind[i])) {
      stop_for_manual(i, "the site sent a web page, probably a click-through or sign-in")
    }
    how <- "(downloaded)"
  } else {
    # The CSV comes out of the zip, which is already in data/raw/.
    message(f, ": unzipping from scfp2025excel.zip")
    unzip(file.path(raw_dir, "scfp2025excel.zip"), files = f, exdir = hold_dir)
    how <- "(unzipped from scfp2025excel.zip)"
  }

  # A new checksum means the Federal Reserve published a different version.
  if (sha256_of(held) != files$expected_sha256[i]) {
    warning(f, " differs from the version recorded on 2026-12-09; ",
            "the publisher may have updated it. Update the provenance notes.")
  }
  file.rename(held, p)   # move the checked file into data/raw/
  files$obtained[i] <- paste(format(Sys.time(), time_fmt), how)
}
unlink(hold_dir, recursive = TRUE)

# --- 4. Measure each file ----------------------------------------------------
files$size   <- file.size(files$path)
files$sha256 <- vapply(files$path, sha256_of, character(1))

scf <- read_csv(file.path(raw_dir, "SCFP2025.csv"),
                show_col_types = FALSE, progress = FALSE)
n_rows <- nrow(scf)
n_cols <- ncol(scf)
message("SCFP2025.csv: ", n_rows, " rows, ", n_cols, " columns.")

# Compare with the row count the publisher states on the landing page:
# "there are 21,800 records in the public data set for 4,360 families."
# The publisher states no column count, so columns cannot be compared.
publisher_rows <- 21800
rows_match <- n_rows == publisher_rows
if (!rows_match) {
  warning("SCFP2025.csv has ", n_rows, " rows but the publisher states ",
          publisher_rows, ". The difference is noted in the provenance record.")
}

# --- 5. Write the download record into data_provenance.md --------------------
fmt_n <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
address <- ifelse(is.na(files$url), "unzipped from `scfp2025excel.zip`", files$url)

block <- c(
  start_mk,
  "## Download record",
  "",
  "*Written automatically by `scripts/01_download_data.R`; do not edit by hand.*",
  paste0("*Last run: ", run_time, ".*"),
  "",
  "| File (in data/raw/) | Address | Obtained (date and time) | Size (bytes) | SHA-256 checksum |",
  "|---|---|---|---|---|",
  paste0("| `", files$file, "` | ", address, " | ", files$obtained, " | ",
         fmt_n(files$size), " | `", files$sha256, "` |"),
  "",
  paste0("**Data file `SCFP2025.csv`:** ", fmt_n(n_rows), " rows and ",
         fmt_n(n_cols), " columns. Each family appears in five rows ",
         "(five imputations), so the rows represent ", fmt_n(n_rows / 5),
         " families."),
  "",
  "| Count | This file | Publisher's statement | Result |",
  "|---|---|---|---|",
  paste0("| Rows | ", fmt_n(n_rows), " | ", fmt_n(publisher_rows),
         " (landing page: \"there are 21,800 records in the public data set for 4,360 families.\") | ",
         if (rows_match) "Matches" else paste0(
           "**Does not match**: the file has ", fmt_n(abs(n_rows - publisher_rows)),
           if (n_rows > publisher_rows) " more" else " fewer",
           " rows than stated. Check whether the publisher has released a ",
           "new version before using the data."),
         " |"),
  paste0("| Columns | ", fmt_n(n_cols), " | None stated | Cannot be compared; ",
         "recorded as counted by this script (see File facts above) |"),
  "",
  "To check the raw files are untouched, run `shasum -a 256 data/raw/*` and compare with the table above.",
  end_mk
)

if (length(old_block)) {
  prov <- c(prov[seq_len(s - 1)], block, prov[-seq_len(e)])
} else {
  prov <- c(prov, "", block)
}
writeLines(prov, prov_file)
message("Download record written to ", prov_file)
