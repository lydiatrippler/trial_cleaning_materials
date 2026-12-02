# ==========================================================
# Script:   00_setup.R
# Purpose:  everything the steps share: packages, folder paths, functions
# Author:   [your name]        Date: 2026-12-03
# Needs:    the packages in install_packages.R (installed once)
# Creates:  dir_raw, dir_processed, dir_logs, dir_archive;
#           report(), check_entry(), snapshot()
# Run via:  master.R, from a clean session
# ==========================================================

# 01 PACKAGES ----
# Only loading here. Installing is done once, in install_packages.R.
library(dplyr)
library(tidyr)
library(readr)
library(here)
library(ggplot2)

# 02 FOLDERS ----
# Defined once, relative to the project root (the .Rproj file).
dir_raw       <- here("data", "raw")
dir_processed <- here("data", "processed")
dir_logs      <- here("output", "logs")
dir_archive   <- here("archive")

# 03 FUNCTIONS ----
# Print one check: its name, the number of problems and (only) the IDs.
# No names or other personal data are printed.
report <- function(label, ids) {
  ids <- unique(ids)
  cat(sprintf("  %-38s %3d", label, length(ids)))
  if (length(ids) > 0) cat("   ", paste(head(ids, 8), collapse = ", "),
                           if (length(ids) > 8) "...")
  cat("\n")
  length(ids)
}

# Standard checks for one entry of the lab results.
# Returns the total number of problems (0 = this entry is clean).
check_entry <- function(data, label, registration) {
  cat("\nChecks:", label, "(", nrow(data), "records )\n")
  n <- 0
  n <- n + report("KEY not unique",
                  data$KEY[duplicated(data$KEY)])
  n <- n + report("child entered more than once",
                  data$unique_id[duplicated(data$unique_id)])
  n <- n + report("ID not in registration",
                  setdiff(data$unique_id, registration$unique_id))
  n <- n + report("impossible or missing egg count",
                  data$unique_id[is.na(data$sm) | is.na(data$al) | is.na(data$tt) |
                                 data$sm < 0 | data$al < 0 | data$tt < 0])
  invisible(n)
}

# Save a dated copy of the processed data, the shared logs and the papers
# (scripts and their outputs) at a milestone. Run it by hand, never from master.R:
#   snapshot("paper1_v01")
# It refuses to overwrite an existing snapshot.
snapshot <- function(label) {
  dest <- file.path(dir_archive, paste0(Sys.Date(), "_", label))
  if (dir.exists(dest)) stop("Snapshot ", dest, " already exists. Nothing was copied.", call. = FALSE)
  dir.create(dest, recursive = TRUE)
  file.copy(c(dir_processed, here("output"), here("papers")), dest, recursive = TRUE)
  cat("Snapshot saved:", dest, "\n")
  invisible(dest)
}
