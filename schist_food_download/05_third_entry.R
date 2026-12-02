# ==========================================================
# Script:   05_third_entry.R
# Purpose:  resolve differences: majority of 3 entries, then paper values
# Author:   [your name]        Date: 2026-12-03
# Needs:    e1, e3_raw, differences, only_one_entry; paper_values, paper_checks (master.R)
# Creates:  kk_final (one row per child, final values)
# Run via:  master.R, from a clean session
#
# Rule (decided before seeing the data):
#   majority of the three entries (2 of 3) -> that value
#   no majority                            -> value from the paper form
#   still nothing                          -> stop: someone must check the paper
# ==========================================================

cat("\n==== 05 third entry ====\n")

third <- e3_raw %>%
  select(unique_id, sm, al, tt) %>%
  pivot_longer(c(sm, al, tt), names_to = "variable", values_to = "value_3")

resolved <- differences %>%
  left_join(third, by = c("unique_id", "variable")) %>%
  left_join(paper_values %>% select(unique_id, variable, value_paper = value),
            by = c("unique_id", "variable")) %>%
  mutate(final = case_when(
    !is.na(value_paper)                  ~ value_paper,
    !is.na(value_3) & value_3 == value_1 ~ value_1,
    !is.na(value_3) & value_3 == value_2 ~ value_2,
    TRUE                                 ~ NA_real_))

open <- resolved %>% filter(is.na(final))
if (nrow(open) > 0) {
  print(open %>% select(unique_id, variable, value_1, value_2, value_3))
  stop(nrow(open), if (nrow(open) == 1) " difference" else " differences",
       " without a majority: check the paper form and add to paper_values", call. = FALSE)
}

# children with one entry only must be confirmed on paper
unchecked <- setdiff(only_one_entry$unique_id, paper_checks$unique_id)
if (length(unchecked) > 0)
  stop("In one entry only, not yet checked on paper: ",
       paste(unchecked, collapse = ", "), call. = FALSE)

# final data = entry 1 with the resolved values put in
kk_final <- e1 %>%
  pivot_longer(c(sm, al, tt), names_to = "variable", values_to = "value") %>%
  left_join(resolved %>% select(unique_id, variable, final),
            by = c("unique_id", "variable")) %>%
  mutate(value = coalesce(final, value)) %>%
  select(-final) %>%
  pivot_wider(names_from = variable, values_from = value)

report("resolved by majority vote", resolved$unique_id[is.na(resolved$value_paper)])
report("resolved from paper form", resolved$unique_id[!is.na(resolved$value_paper)])
