################################################################################
#
#   Answer key for practice_dataset.dta
#
#   Try it yourself first. Your script doesn't need to look like this one.
#   There is often more than one good answer, as long as you write down
#   what you changed and why.
#
################################################################################

library(tidyverse)
library(haven)

# Replace the X with the full path to the folder that holds this script.
# On Windows, change every \ in the path to /

setwd("X")

# Show the full number, such as 48000000 instead of 4.8e+07.

options(scipen = 999)

people <- read_dta("../stata/practice_dataset.dta")

glimpse(people)


# 1. Missing values typed as "NA" ----------------------------------------------

# R reads these as the word "NA", so change them to real missing values.
# "across" repeats the same thing for every column that is text, and .x stands for
# the column it is working on.

people <- people %>%
  mutate(across(where(is.character), ~ na_if(.x, "NA")))


# 2. Exact copies --------------------------------------------------------------

sum(duplicated(people))
people <- people %>% distinct()
nrow(people)

# IDs 1, 2, 4, and 5 were each entered twice. There are now 96 rows.


# 3. The same person with two different IDs ------------------------------------

# "distinct" missed these, since the rows aren't exactly the same.
# Look for people with the same name and the same birthdate. n() counts the rows in
# each group.

people %>%
  group_by(name_first, name_last, birthdate) %>%
  filter(n() > 1) %>%
  arrange(name_first)

# Olivia Brown is ID 40, but was entered again as ID 3, which belongs to Priya Sharma.
# Ryan Smith is both 94 and 95.

people <- people %>%
  filter(!(id == 3 & name_first == "Olivia")) %>%
  filter(id != 95)

# A matching name isn't enough. There are two people named Anjali Desai,
# but they have different birthdates and cities, so keep them both.

people %>% filter(name_last == "Desai")

# Now every ID should belong to one person. If not, this line gives an error.

stopifnot(!any(duplicated(people$id)))


# 4. A row with no information -------------------------------------------------

# Mira has a name, but nothing else.

people %>% filter(id == 67)
people <- people %>% filter(id != 67)


# 5. A birthdate in the age column ---------------------------------------------

# Age is stored as text, because one person's birthdate was typed there.
# "nchar" counts the characters.

people %>%
  filter(nchar(age) > 2) %>%
  select(id, name_first, name_last, age, birthdate)

# This is one we can fix. The birthdate says 1995, and everyone else who was born
# in 1995 is 28.

people %>%
  filter(str_detect(birthdate, "/1995")) %>%
  select(id, age, birthdate)

# Now that every age is a number, change the column from text to numbers.

people <- people %>%
  mutate(age = if_else(id == 54, "28", age),
         age = as.numeric(age))


# 6. Salaries that don't look right --------------------------------------------

summary(people$salary)

people %>%
  filter(salary < 10000 | salary > 200000) %>%
  select(id, name_first, name_last, salary)

# These are probably 48,000 and 65,000, but we can't check, so make them missing.

people <- people %>%
  mutate(salary = if_else(id == 23, NA, salary),  # Was 48,000,000
         salary = if_else(id == 33, NA, salary))  # Was 65


# 7. An age that doesn't match the birthdate -----------------------------------

# The birthdate is text too. "mdy" turns it into a date that R understands, and
# means that the order is month, day, year.

people <- people %>%
  mutate(birth_date = mdy(birthdate))

# Most of the ages match the year 2023, so compare them to that.

people %>%
  mutate(age_check = 2023 - year(birth_date)) %>%
  filter(abs(age - age_check) > 1) %>%
  select(id, name_first, name_last, age, age_check, birthdate)

# Ethan White is listed as 29, but someone born in 1990 would be about 33.
# Either one could be wrong, and nothing in the data tells us which, so leave
# both and make a note of it. Not every problem can be fixed.

people <- people %>%
  mutate(check_age = if_else(id == 4, "Age and birthdate don't match", ""))


# 8. What is still missing -----------------------------------------------------

# We don't know these answers, so leave them missing.

people %>%
  filter(if_any(c(name_last, city, salary, educ_level), is.na)) %>%
  select(id, name_first, name_last, city, salary, educ_level)


# 9. Check and save ------------------------------------------------------------

# There should be 93 people. We started with 100, and dropped 4 copies,
# 2 repeated people, and 1 empty row.

stopifnot(nrow(people) == 93)
stopifnot(!any(duplicated(people$id)))
stopifnot(people$age > 17 & people$age < 100)

people <- people %>% arrange(id)
write_csv(people, "practice_clean.csv", na = "")
