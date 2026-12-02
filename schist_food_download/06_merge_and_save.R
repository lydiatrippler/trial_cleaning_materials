# ==========================================================
# Script:   06_merge_and_save.R
# Purpose:  final checks, merge with registration, save
# Author:   [your name]        Date: 2026-12-03
# Needs:    kk_final (05), registration (01), check_entry() (00)
# Creates:  data/processed/kk_clean.csv (one row per child)
# Run via:  master.R, from a clean session
#
# The checks run again on the FINAL data: only this count tells you whether
# the cleaning is finished. The file is only written if all checks are 0.
# ==========================================================

cat("\n==== 06 final checks ====")
n_open <- check_entry(kk_final, "final data", registration)
if (n_open > 0) stop(n_open, " open problems. Nothing was saved.", call. = FALSE)

kk_clean <- registration %>%
  select(unique_id, community_code, household, child, sex, age) %>%  # no names
  inner_join(kk_final %>% select(unique_id, sm, al, tt), by = "unique_id")

write_csv(kk_clean, file.path(dir_processed, "kk_clean.csv"))
cat("\n06 saved data/processed/kk_clean.csv:", nrow(kk_clean), "children,",
    nrow(registration) - nrow(kk_clean), "registered without a sample\n")
