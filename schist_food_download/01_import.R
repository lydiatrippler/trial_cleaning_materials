# ==========================================================
# Script:   01_import.R
# Purpose:  read the raw data exactly as exported, with explicit column types
# Author:   [your name]        Date: 2026-12-03
# Needs:    data/raw/registration.csv, data/raw/entry1-3_kk_results.csv
# Creates:  registration, e1_raw, e2_raw, e3_raw
# Run via:  master.R, from a clean session
# ==========================================================

# Explicit column types: IDs stay text (keeps leading zeros),
# egg counts must be numbers (letters typed by mistake show up in problems())
kk_types <- cols(KEY = col_character(), unique_id = col_character(),
                 sm = col_double(), al = col_double(), tt = col_double())

registration <- read_csv(file.path(dir_raw, "registration.csv"),
                         col_types = cols(.default = col_character()))

e1_raw <- read_csv(file.path(dir_raw, "entry1_kk_results.csv"), col_types = kk_types)
e2_raw <- read_csv(file.path(dir_raw, "entry2_kk_results.csv"), col_types = kk_types)
e3_raw <- read_csv(file.path(dir_raw, "entry3_kk_results.csv"), col_types = kk_types)

cat("01 import: registration", nrow(registration), "| entry 1", nrow(e1_raw),
    "| entry 2", nrow(e2_raw), "| entry 3", nrow(e3_raw), "\n")
cat("   reading problems (e.g. letters in egg counts):",
    nrow(problems(e1_raw)) + nrow(problems(e2_raw)) + nrow(problems(e3_raw)), "\n")
