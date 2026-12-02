# ==========================================================
# Script:   02_checks_raw.R
# Purpose:  list what is wrong BEFORE any correction (the to-do list)
# Author:   [your name]        Date: 2026-12-03
# Needs:    registration, e1_raw, e2_raw (01); check_entry() (00)
# Creates:  nothing: prints to the console only
# Run via:  master.R, from a clean session
#
# These numbers are the to-do list. They do not go to 0 by themselves: they
# show what needs a paper check and a row in a correction table.
# ==========================================================

cat("\n==== 02 checks on the raw data ====")
check_entry(e1_raw, "entry 1 (raw)", registration)
check_entry(e2_raw, "entry 2 (raw)", registration)
