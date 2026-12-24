################################################################################
#
#   Start here: your first R script
#
#   This finds and fixes the same mistakes that you found in Excel.
#
#   Lines that start with a # are notes. R skips over them.
#   To run a step, highlight its lines and click the Run button.
#
################################################################################


# STEP 1. Get R ready ----------------------------------------------------------

# Install a free set of tools called the tidyverse, which makes R easier to use.
# You only need to do this once, and it takes a few minutes. Remove the #, run
# the line, and then put the # back.

# install.packages("tidyverse")

# Open the tools. You need to do this every time you open R.

library(tidyverse)

# Replace the X with the full path to the "00-start-here" folder on your computer.
# It will look something like "/Users/yourname/Downloads/research_tutorials-main/00-start-here"
# On Windows, change every \ in the path to /

setwd("X")


# STEP 2. Open the spreadsheet -------------------------------------------------

# This opens the spreadsheet and names it "people". The arrow (<-) means "save the
# thing on the right under the name on the left".

people <- read_csv("practice_dataset.csv")

# Look at it. This opens a tab that looks a lot like Excel.

View(people)

# Names with spaces, like "First Name", are harder to type in R, so change them.
# The new name goes first. The marks around the old names are backticks, which are
# on the same key as ~ on most US keyboards.
# The %>% means "and then": take people, and then rename these columns.

people <- people %>%
  rename(id = ID,
         first_name = `First Name`,
         last_name = `Last Name`,
         salary = Salary)


# STEP 3. Find the salaries that don't look right ------------------------------

# The smallest, largest, and average salary. The $ picks one column.
# NA means that a value is missing.

summary(people$salary)

# The average by itself. "na.rm = TRUE" skips the missing salaries. Without it,
# the answer is NA, since R can't average a number that it doesn't have.

mean(people$salary, na.rm = TRUE)

# Sort from largest to smallest, and show the first three rows.
# "desc" is short for descending, which means largest first.

people %>%
  arrange(desc(salary)) %>%
  select(id, first_name, last_name, salary) %>%
  head(3)

# Sort from smallest to largest.

people %>%
  arrange(salary) %>%
  select(id, first_name, last_name, salary) %>%
  head(3)


# STEP 4. Remove the rows that were entered twice ------------------------------

# This counts the rows that are an exact copy of an earlier row.

sum(duplicated(people))

# This keeps one copy of each. Nothing changes until you save the result with <-

people <- people %>% distinct()

# Count the rows that are left.

nrow(people)


# STEP 5. Fix the salaries -----------------------------------------------------

# These are probably 48,000 and 65,000, but we can't check, so make them missing.
# "if_else" works like IF in Excel: if the ID is 23, use NA. If not, keep the salary.
# Use == to ask whether two things are equal.

people <- people %>%
  mutate(salary = if_else(id == 23, NA, salary),  # Was 48,000,000. Probably three extra zeros.
         salary = if_else(id == 33, NA, salary))  # Was 65. Probably missing three zeros.

# Look at the average now.

mean(people$salary, na.rm = TRUE)


# STEP 6. Save a clean copy ----------------------------------------------------

# Put the rows back in order, and save them as a new file.
# "na" is what to write for missing values. Here, it leaves the cell empty.
# The original spreadsheet has not changed.

people <- people %>% arrange(id)
write_csv(people, "practice_clean.csv", na = "")
