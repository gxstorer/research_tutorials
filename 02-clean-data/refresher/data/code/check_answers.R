################################################################################
#
#   Compare your clean data to the answer key
#
#   Run this after cleaning_refresher.R, or after your own version of it.
#   It needs a file called expense_claims_final.csv in data/working_data, with
#   the same column names as data/answer_key/expense_claims_clean.csv.
#   Dates should look like 2025-01-16, and approved should be 0 or 1.
#
################################################################################

library(tidyverse)

setwd("X")    # (Required) Replace "X" with the full path to the "refresher" folder.
              # On Windows, change every \ in the path to /

# Open both files --------------------------------------------------------------

# Everything comes in as text, except for the two columns that are numbers.

column_types <- cols(.default = "c", amount = "d", approved = "d")

mine <- read_csv("data/working_data/expense_claims_final.csv", col_types = column_types)
key  <- read_csv("data/answer_key/expense_claims_clean.csv", col_types = column_types)

# Do you have the right claims? ------------------------------------------------

nrow(mine)                                         # Should be 600
sum(duplicated(mine$claim_id))                     # Should be 0
anti_join(key, mine, by = "claim_id")              # Claims that you are missing
anti_join(mine, key, by = "claim_id")              # Claims that you shouldn't have
setdiff(names(key), names(mine))                   # Columns that you are missing

# Compare each column ----------------------------------------------------------

# Every column shows up twice, once from your data and once from the answer key.

both <- inner_join(mine, key, by = "claim_id", suffix = c("", "_key"))

for (v in setdiff(intersect(names(key), names(mine)), "claim_id")) {
  yours  <- both[[v]]
  answer <- both[[str_c(v, "_key")]]

  # Numbers can be off by a tiny amount, so only count a difference above .001.
  same <- if (is.numeric(answer)) abs(yours - answer) < .001 else yours == answer

  # If both are missing, they match. If only one is missing, they don't.
  same <- coalesce(same, is.na(yours) & is.na(answer))

  cat(str_pad(v, 18, "right"), sum(!same), "different\n")

  if (any(!same)) {
    both %>%
      filter(!same) %>%
      select(claim_id, all_of(c(v, str_c(v, "_key")))) %>%
      print(n = 20)
  }
}
