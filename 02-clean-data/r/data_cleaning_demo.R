################################################################################
#
#   Data cleaning demo
#
#   This script starts with a dataset that has mistakes in it, and ends with a
#   clean copy saved as a new file.
#
#   Run one section at a time: highlight the lines and click the Run button.
#
################################################################################


# Get data ---------------------------------------------------------------------

# If you don't have these tools yet, run this once: install.packages("tidyverse")

library(tidyverse)
library(haven)      # Opens Stata files. It was installed with the tidyverse.

# Replace the X with the full path to the folder that holds this script.
# On Windows, change every \ in the path to /

setwd("X")

# Show the full number, such as 145000 instead of 1.45e+05.

options(scipen = 999)

# This is the car dataset that comes with Stata, with mistakes added on purpose.
# The ".." means "go up one folder", since the data is in the "stata" folder.

autos <- read_dta("../stata/auto_practice.dta")


# View data --------------------------------------------------------------------

# "glimpse" lists every column, what type it is, and the first few values.
# <dbl> is a number, and <chr> is text. Notice that rep78 is text.

glimpse(autos)

# "summary" shows the smallest, largest, and average of each column.
# It's a good way to find values that don't make sense. Look at price. No car costs
# 6 dollars, and the most expensive one is more than 9 times the next highest.

summary(autos)

# A picture makes it easier to see. The box is the middle half of the data.
# It's squeezed to one side because one price is far away from the rest.
# R also warns you that it left out one row, since that row has no price.

ggplot(autos, aes(x = price)) +
  geom_boxplot()

# "filter" keeps the rows that match, and "select" keeps the columns you name.
# This only shows them, and doesn't change the data, because there is no <-

autos %>%
  filter(price > 11385) %>%
  select(make, price, mpg, foreign)

autos %>%
  filter(price < 1000) %>%
  select(make, price, mpg, foreign)

# For anything longer, open it in a tab instead.

autos %>%
  filter(price > 11385) %>%
  View()

# In R, a missing value is NA. Use is.na() to find them, since price == NA
# doesn't work. There is only one, a car named "AAAAAAAAAA". Every other number is
# missing too, so it's probably a test row that someone forgot to delete.

autos %>% filter(is.na(price))

# Now look for missing repair records. It shows nothing, so it looks like there
# aren't any. But that isn't true.

autos %>% filter(is.na(rep78))

# "count" lists every value and how often it appears. Seven of them say "NA".
# Someone typed the letters "NA" for "not available", so R treats it as a word.
# That also turned the whole column into text. When text is really missing, R shows
# it as <NA> instead.

autos %>% count(rep78)


# Duplicates -------------------------------------------------------------------

# How many rows are an exact copy of an earlier row?

sum(duplicated(autos))

# Show the copies.

autos %>% filter(duplicated(autos))

# Keep one copy of each.

autos <- autos %>% distinct()


# Fix errors -------------------------------------------------------------------

# Remove the test row. != means "is not equal to".
# Be careful: filter also removes rows where it can't tell, so if a car had no
# name, this would remove it too.

autos <- autos %>% filter(make != "AAAAAAAAAA")

# We found three prices that don't look right: 145000, 9.69, and 6.295. My guess is
# an extra zero in the first one, and a decimal point where the comma should be in
# the other two. But a guess isn't enough to change data, so check the source.
# For a survey, that might be the paper form. Here, it's Stata's original dataset,
# which you can open from their website.

original <- read_dta("https://www.stata-press.com/data/r17/auto.dta")

original %>%
  filter(make %in% c("Audi 5000", "Audi Fox", "Cad. Eldorado")) %>%
  select(make, price)

# The source confirms all three. "case_when" checks each line in order, and
# .default is what to do with everything else. Each fix gets its own line, so
# anyone can see what was changed.

autos <- autos %>%
  mutate(price = case_when(
    make == "Cad. Eldorado" ~ 14500,    # Was 145000. Extra zero.
    make == "Audi 5000"     ~ 9690,     # Was 9.69. Decimal point in the wrong place.
    make == "Audi Fox"      ~ 6295,     # Was 6.295. Decimal point in the wrong place.
    .default = price
  ))

# If you can't check the source, use NA instead of making up a number.

# The same graph as before. Now you can see the box.

ggplot(autos, aes(x = price)) +
  geom_boxplot()

# Turn the word "NA" into a missing value, and then turn the text into numbers.
# (When you open a .csv file with read_csv, it does this for you.)
# If you see the warning "NAs introduced by coercion", stop and look. It means that
# something wasn't a number, and R just deleted it.

autos <- autos %>%
  mutate(rep78 = na_if(rep78, "NA"),
         rep78 = as.numeric(rep78))

# Now R can see the five cars that are missing a repair record. The other two were
# the test row and a duplicate. We don't know what they should be, so leave them.

autos %>%
  filter(is.na(rep78)) %>%
  select(make, rep78)


# Split and label text ---------------------------------------------------------

# Split "Buick Century" at the first space, into brand "Buick" and model "Century".
#   too_many    a few names have three words, so keep the last two together
#   too_few     one name only has one word, so leave its model missing

autos <- autos %>%
  separate_wider_delim(make, delim = " ", names = c("brand", "model"),
                       too_many = "merge", too_few = "align_start",
                       cols_remove = FALSE)

# In the Stata file, foreign is stored as 0 and 1 with a label for each number.
# This uses the labels instead. R calls a column of categories a "factor".

autos <- autos %>%
  mutate(foreign = as_factor(foreign),
         brand = factor(brand))

autos %>% count(foreign)


# Check and save ---------------------------------------------------------------

# "stopifnot" checks that something is true. If it is, nothing happens. If it isn't,
# you get an error, so you'll know right away.

# There should be 74 cars. We started with 78, then dropped 3 duplicates and 1 test row.

stopifnot(nrow(autos) == 74)

# Is every car only listed once? The ! means "not".

stopifnot(!any(duplicated(autos$make)))

# Is every price reasonable?

stopifnot(autos$price > 1000 & autos$price < 20000)

# Look over everything one more time.

summary(autos)

# Always save under a new name, so that the original data never changes.
# In your own project, save this in the "working_data" folder. See 01-organize-a-project.

write_csv(autos, "auto_clean.csv", na = "")

# If your coauthor uses Stata, you can save a Stata file instead:
# write_dta(autos, "auto_clean.dta")
