# Data cleaning template
#
# Copy this into your own project and change the parts in capital letters.
# For an explanation of each command, see data_cleaning_demo.R.


# Get data ---------------------------------------------------------------------

library(tidyverse)
library(haven)      # Only for Stata files

setwd("X")

my_data <- read_csv("MY_FILE.csv")
# my_data <- read_dta("MY_FILE.dta")                # For a Stata file
# my_data <- readxl::read_excel("MY_FILE.xlsx")     # For an Excel file


# View data --------------------------------------------------------------------

glimpse(my_data)
summary(my_data)
View(my_data)

my_data %>% count(TEXT_COLUMN)
my_data %>% filter(is.na(NUMBER_COLUMN))


# Duplicates -------------------------------------------------------------------

sum(duplicated(my_data))
my_data <- my_data %>% distinct()


# Fix errors -------------------------------------------------------------------

my_data <- my_data %>%
  filter(ID_COLUMN != "TEST ROW") %>%
  mutate(
    # Correct a value that you checked against the source
    NUMBER_COLUMN = if_else(ID_COLUMN == "ID TO FIX", 100, NUMBER_COLUMN),
    # If you can't check it, make it missing
    NUMBER_COLUMN = if_else(ID_COLUMN == "ID TO REMOVE", NA, NUMBER_COLUMN)
  )

# If a column of numbers is stored as text because of the word "NA", remove the #s.
# You usually only need this for Stata files, since read_csv does it for you.

# my_data <- my_data %>%
#   mutate(TEXT_COLUMN = na_if(TEXT_COLUMN, "NA"),
#          TEXT_COLUMN = as.numeric(TEXT_COLUMN))


# Check and save ---------------------------------------------------------------

stopifnot(!any(duplicated(my_data$ID_COLUMN)))

write_csv(my_data, "MY_FILE_clean.csv", na = "")
