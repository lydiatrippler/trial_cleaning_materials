# ==========================================================
# Script:   04_double_entry_check.R
# Purpose:  compare entry 1 and entry 2
# Author:   [your name]        Date: 2026-12-03
# Needs:    e1, e2 (03)
# Creates:  differences, only_one_entry
# Run via:  master.R, from a clean session
# ==========================================================

cat("\n==== 04 entry 1 vs entry 2 ====\n")

to_long <- function(data) {
  data %>%
    select(unique_id, sm, al, tt) %>%
    pivot_longer(c(sm, al, tt), names_to = "variable", values_to = "value")
}

both <- full_join(to_long(e1), to_long(e2),
                  by = c("unique_id", "variable"), suffix = c("_1", "_2"))

only_one_entry <- both %>%
  filter(is.na(value_1) != is.na(value_2)) %>%
  distinct(unique_id, in_entry = if_else(is.na(value_1), "entry2", "entry1"))

differences <- both %>%
  filter(!is.na(value_1), !is.na(value_2), value_1 != value_2)

report("children in one entry only", only_one_entry$unique_id)
report("children with different values", differences$unique_id)
