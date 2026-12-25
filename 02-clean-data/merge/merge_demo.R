################################################################################
#
#   Merge demo: combine two datasets
#
#   households.csv has 8 households. One row is a household.
#   villages.csv has 4 villages. One row is a village.
#   The goal is to add the distance to town to every household.
#
#   The data is made up. Open both files in Excel first to see what they look like.
#
################################################################################

library(tidyverse)

# Replace the X with the full path to the folder that holds this script.
# On Windows, change every \ in the path to /

setwd("X")


# 1. Open both files -----------------------------------------------------------

villages <- read_csv("villages.csv")
households <- read_csv("households.csv")

villages
households

# Is every ID only listed once? If not, you get an error. Stop and fix that first.

stopifnot(!any(duplicated(villages$village_id)))
stopifnot(!any(duplicated(households$household_id)))


# 2. Look for rows that won't match --------------------------------------------

# R calls a merge a "join". "anti_join" shows the rows in the first dataset that
# don't have a match in the second one.

households %>% anti_join(villages, by = "village_id")
villages %>% anti_join(households, by = "village_id")

# Household 107 is in village 33, which doesn't exist. My guess is that someone
# typed 3 twice.
# Lakeside is a real village, but nobody there was in the survey. That isn't a mistake.


# 3. Fix it --------------------------------------------------------------------

# As always, check the source before you change anything. Let's say the paper form
# says village 3.

households <- households %>%
  mutate(village_id = if_else(household_id == 107, 3, village_id))    # Was 33.

# Now every household should have a village. If one doesn't, this gives an error.

stopifnot(nrow(anti_join(households, villages, by = "village_id")) == 0)


# 4. Join ----------------------------------------------------------------------

# "left_join" keeps every row in the first dataset, and adds columns from the second.
# Lakeside is left out, since it doesn't have any households.
#
# "many-to-one" means that many households can be in one village. If a village was
# listed twice, you would get an error instead of extra rows.

combined <- households %>%
  left_join(villages, by = "village_id", relationship = "many-to-one")


# 5. Check and save ------------------------------------------------------------

# There were 8 households at the start, so there should be 8 now.

stopifnot(nrow(combined) == 8)
stopifnot(!any(duplicated(combined$household_id)))

combined

write_csv(combined, "households_with_distance.csv", na = "")
