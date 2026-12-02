# ==========================================================
# Script:   master.R
# Purpose:  run the whole cleaning, in a fixed order. The ONLY script you run.
# Author:   [your name]        Date: 2026-12-03
# Needs:    data/raw/ (never edited, never written to)
# Creates:  data/processed/kk_clean.csv (written by R/06 only),
#           output/logs/session_info_<date>.txt
# Run:      1. Session > Restart R (Ctrl/Cmd + Shift + F10)
#           2. Source this file (Ctrl/Cmd + Shift + S)
#
# Workflow: run -> read the checks in the console -> check the paper form ->
# add a row to a correction table below (with a reason) -> run again.
# The data are clean when every check prints 0.
# ==========================================================

# 00 SETUP ----
# Packages, folder paths and shared functions, defined once.
source(here::here("R", "00_setup.R"))

# 01 CORRECTION TABLES ----
# Every change to the data is one row here, with the reason (= evidence).
# Records are found by their KEY (sheet + line), never by row number.
# Rule: only add a row after checking the paper form.

# Records to drop (the same child entered twice)
# WORKED EXAMPLE, already filled in.
duplicate_records <- tribble(
  ~dataset, ~KEY,                      ~reason,
  "entry1", "sheet_03_2/line[128]",    "same child as line 28, identical values",
  "entry1", "sheet_03_2/line[215]",    "same child as line 15, sm 1 vs 6, paper form: 1"
)

# Wrong IDs (old_id is checked, so the wrong record can never be changed)
id_corrections <- tibble(dataset = character(), KEY = character(), old_id = character(),
                         new_id = character(), reason = character())
# YOUR TURN. Replace the line above with a tribble(), for example:
# id_corrections <- tribble(
#   ~dataset, ~KEY,                  ~old_id,     ~new_id,     ~reason,
#   "entry1", "sheet_01_1/line[4]",  "01-004-07", "01-004-01", "paper form: child 01"
# )

# Whole sheets entered with the wrong community code
# WORKED EXAMPLE, already filled in: this one row explains about 30 of the flags in step 02.
sheet_recodes <- tribble(
  ~dataset, ~sheet,       ~old_code, ~new_code, ~reason,
  "entry1", "sheet_03_1", "02",      "03",      "paper form header: community 03 (Village C)"
)

# Values decided from the paper form (entries disagree, no majority)
paper_values <- tibble(unique_id = character(), variable = character(), value = numeric(),
                       reason = character())

# Children accepted with one entry only (checked on paper)
paper_checks <- tibble(unique_id = character(), dataset = character(),
                       paper_finding = character())

# 02 RUN THE STEPS IN ORDER ----

source(here("R", "01_import.R"))              # read raw data with explicit types
source(here("R", "02_checks_raw.R"))          # what is wrong before any correction
source(here("R", "03_apply_corrections.R"))   # apply the tables above
source(here("R", "04_double_entry_check.R"))  # entry 1 vs entry 2
source(here("R", "05_third_entry.R"))         # majority vote of 3 entries + paper values
source(here("R", "06_merge_and_save.R"))      # final checks, merge, write processed data

# 03 RECORD THE ENVIRONMENT ----
# After the full run: R and package versions used for these results.
dir.create(dir_logs, recursive = TRUE, showWarnings = FALSE)
writeLines(capture.output(sessionInfo()),
           file.path(dir_logs, paste0("session_info_", Sys.Date(), ".txt")))

cat("\nDone.", format(Sys.time(), "%Y-%m-%d %H:%M"), "\n")
