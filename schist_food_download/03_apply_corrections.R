# ==========================================================
# Script:   03_apply_corrections.R
# Purpose:  apply the correction tables from master.R to entries 1 and 2
# Author:   [your name]        Date: 2026-12-03
# Needs:    e1_raw, e2_raw (01); correction tables (master.R)
# Creates:  e1, e2 (corrected entries; raw objects stay untouched)
# Run via:  master.R, from a clean session
#
# Fail loudly: if a KEY in a table is not found, or the record is not the
# child we expect, the script stops instead of changing the wrong child.
# ==========================================================

apply_corrections <- function(data, dataset_name) {

  # 1. drop duplicate records
  drop <- duplicate_records %>% filter(dataset == dataset_name)
  missing <- setdiff(drop$KEY, data$KEY)
  if (length(missing) > 0) stop(dataset_name, ": KEY not found: ", paste(missing, collapse = ", "))
  data <- data %>% filter(!KEY %in% drop$KEY)

  # 2. correct IDs (only if the record still has the old ID)
  fix <- id_corrections %>% filter(dataset == dataset_name)
  for (r in seq_len(nrow(fix))) {
    found <- data$unique_id[data$KEY == fix$KEY[r]]
    if (length(found) != 1 || found != fix$old_id[r])
      stop(dataset_name, " ", fix$KEY[r], ": expected ", fix$old_id[r], ", found ",
           if (length(found) == 0) "nothing" else found)
    data$unique_id[data$KEY == fix$KEY[r]] <- fix$new_id[r]
  }

  # 3. recode whole sheets (community code = first two digits of the ID)
  rec <- sheet_recodes %>% filter(dataset == dataset_name)
  for (r in seq_len(nrow(rec))) {
    on_sheet <- startsWith(data$KEY, paste0(rec$sheet[r], "/"))
    if (!any(on_sheet)) stop(dataset_name, ": sheet not found: ", rec$sheet[r])
    if (!all(startsWith(data$unique_id[on_sheet], rec$old_code[r])))
      stop(dataset_name, " ", rec$sheet[r], ": not all IDs start with ", rec$old_code[r])
    data$unique_id[on_sheet] <- sub(paste0("^", rec$old_code[r]), rec$new_code[r],
                                    data$unique_id[on_sheet])
  }

  cat(sprintf("  %s: %d dropped, %d IDs corrected, %d sheets recoded\n",
              dataset_name, nrow(drop), nrow(fix), nrow(rec)))
  data
}

cat("\n==== 03 corrections ====\n")
e1 <- apply_corrections(e1_raw, "entry1")
e2 <- apply_corrections(e2_raw, "entry2")
