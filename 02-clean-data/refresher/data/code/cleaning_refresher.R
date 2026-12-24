################################################################################
#
#   Data cleaning refresher
#
#   Takes a messy export of expense claims (635 rows) to a clean dataset (600 claims).
#   It only needs the tidyverse. To install it: install.packages("tidyverse")
#
#   To find something, search for its number, such as "8." for dates.
#
#    1. Set up                           9. Fix categories
#    2. Import                          10. Fill in from other rows
#    3. First look                      11. Indicator variables
#    4. Rename                          12. Duplicates
#    5. Remove rows that aren't data    13. New variables and groups
#    6. Clean up text                   14. Check and save
#    7. Fix IDs and numbers             15. Summarize, reshape, and join
#    8. Fix dates
#
#   If you run one part at a time, always run part 1 first, and don't skip any.
#   Each part changes "claims", so if you get lost, start over from part 2.
#
################################################################################


################################################################################
####   1. Set Up                                                            ####
################################################################################

library(tidyverse)

# Set Current Directory --------------------------------------------------------

setwd("X")    # (Required) Replace "X" with the full path to the "refresher" folder.
              # On Windows, change every \ in the path to /

# With coauthors, give each person their own path, so that nobody has to edit this line:
# if (Sys.info()[["user"]] == "yourname") setwd("/Users/yourname/GitHub/project")
# if (Sys.info()[["user"]] == "coauthor") setwd("/Users/coauthor/GitHub/project")

# Set Project Folder Paths -----------------------------------------------------

data_dir  <- "data/original_data"    # Source data. Never edit these files.
work_dir  <- "data/working_data"     # Any data that this script creates
xwalk_dir <- "data/crosswalks"       # Lists that match messy names to clean ones

# Set Variable Lists -----------------------------------------------------------

date_vars <- c("expense_date", "date_submitted", "date_approved")
cat_vars  <- c("department", "office_city", "state", "category", "vendor", "payment_method")

options(scipen = 999)                # Show 100000 instead of 1e+05.


################################################################################
####   2. Import                                                            ####
################################################################################

# .default = "c" brings in every column as text (c is for character). Otherwise R
# guesses the type of each column, and one odd value can change the whole column.
# na = character() keeps blanks as "" for now, so that nothing is hidden. Part 6
# changes them to NA.

claims <- read_csv(file.path(data_dir, "expense_claims_dirty.csv"),
                   col_types = cols(.default = "c"),
                   na = character())

# For Excel:       readxl::read_excel("file.xlsx", sheet = "Sheet1", col_types = "text")
# For Stata data:  haven::read_dta("file.dta")

claims <- claims %>% mutate(row = row_number())    # Save the original order, so you can always get back to it.


################################################################################
####   3. First Look                                                        ####
################################################################################

glimpse(claims)                      # Column names and types
View(claims)

# Number of unique values in each column. There should only be 6 departments, not 60.

claims %>%
  summarize(across(everything(), n_distinct)) %>%
  glimpse()

claims %>% count(`Dept.`, sort = TRUE) %>% print(n = Inf)    # Every spelling of a category
claims %>% count(`Payment Method`, sort = TRUE) %>% print(n = Inf)

claims %>% count(`Claim ID`) %>% filter(n > 1)               # How many claims are listed more than once?


################################################################################
####   4. Rename                                                            ####
################################################################################

# Names with spaces and symbols need backticks every time, so fix them all at once.
# "rename_with" does the same thing to every name. This one makes them lowercase, and
# replaces anything that isn't a letter with an underscore: "Amount ($)" to "amount".

claims <- claims %>%
  rename_with(~ .x %>%
                str_to_lower() %>%
                str_replace_all("[^a-z]+", "_") %>%
                str_remove_all("^_|_$"))

# To rename one at a time, the new name goes first.

claims <- claims %>%
  rename(name = employee_name,
         department = dept,
         approved_text = approved)

names(claims)


################################################################################
####   5. Remove Rows That Aren't Data                                      ####
################################################################################

# Exports often have blank rows, a total at the bottom, or the header repeated in the
# middle. A real claim has a number in its ID, so look at everything that doesn't.

claims %>%
  filter(!str_detect(str_to_upper(claim_id), "CLM-?[0-9]+")) %>%
  select(row, claim_id, amount)

claims <- claims %>%
  filter(str_detect(str_to_upper(claim_id), "CLM-?[0-9]+"))    # Removes 7 rows

# "str_detect" asks if the text matches a pattern:
#   ? = optional   [0-9] = any digit   + = one or more   {5} = exactly 5   ^ = start   $ = end


################################################################################
####   6. Clean Up Text                                                     ####
################################################################################

# Extra spaces and hidden characters make two identical words look different to R, so do
# this before anything else.

missing_words <- c("", "NA", "N/A", "n/a", ".", "-", "missing", "NULL", "pending")

# When you need to do the same thing to many columns, write a function. The x stands for
# whichever column you give it.
# "str_squish" removes spaces at the start and end, and turns double spaces, tabs, line
# breaks, and non-breaking spaces (common in anything copied from the web) into one space.

clean_text <- function(x) {
  x <- str_squish(x)
  if_else(x %in% missing_words, NA, x)
}

claims <- claims %>%
  mutate(across(where(is.character), clean_text))

# From here on, missing is NA for both text and numbers. Two things to remember:
#   - Use is.na(x). x == NA doesn't work.
#   - "filter" drops a row if the answer is NA. To keep those rows, ask for them:
#     filter(x != "a" | is.na(x))


################################################################################
####   7. Fix IDs and Numbers                                               ####
################################################################################

# Claim ID: CLM-10001 ----------------------------------------------------------

claims <- claims %>%
  mutate(claim_id = str_to_upper(claim_id),
         claim_id = str_replace(claim_id, "CLM1", "CLM-1"))    # Add the missing hyphen.

stopifnot(str_detect(claims$claim_id, "^CLM-[0-9]{5}$"))       # Stops with an error if this isn't true for every row.

# Employee ID: E0001 -----------------------------------------------------------

# These are typed as E0043, e0043, E-0043, E 0043, E43, and 43. Keep only the digits, then
# rebuild it. as.numeric removes the zeros in front, and str_pad puts the right number back.

claims <- claims %>%
  mutate(id_number = as.numeric(str_remove_all(employee_id, "[^0-9]")),    # [^0-9] = anything that is not a digit
         employee_id = str_c("E", str_pad(id_number, 4, pad = "0"))) %>%
  select(-id_number)                                                       # A minus sign drops a column.

# Use str_c to combine text and not paste0, which turns a missing ID into the word "ENA".

# ZIP code: 02108 --------------------------------------------------------------

claims <- claims %>%
  mutate(zip = str_remove(zip, "-.*"),                         # 02108-1976 to 02108. (.* = everything after it)
         zip = str_pad(zip, 5, pad = "0"))                     # 2108 to 02108

# Amount -----------------------------------------------------------------------

claims <- claims %>%
  mutate(amount = str_remove_all(amount, "USD|\\$"),           # | = or. Symbols like $ and ( need \\ in front.
         amount = str_replace_all(amount, "O", "0"),           # The letter O, typed instead of a zero
         amount = str_squish(amount),

         # 285,45 to 285.45 (European decimal)
         amount = if_else(str_detect(amount, "^[0-9]+,[0-9]{2}$"), str_replace(amount, ",", "."), amount),

         # 1,076.76 to 1076.76. This has to come after the line above.
         amount = str_remove_all(amount, ","),

         # (94.74) is how accountants write -94.74.
         amount = if_else(str_detect(amount, "^\\("), str_c("-", str_remove_all(amount, "[()]")), amount))

# Check that nothing is left before you turn it into a number. This shows anything that
# isn't one. "suppressWarnings" is only here because we expect a warning.

claims %>%
  filter(!is.na(amount), is.na(suppressWarnings(as.numeric(amount)))) %>%
  select(claim_id, amount)

claims <- claims %>% mutate(amount = as.numeric(amount))

# You may see "parse_number" online. It's shorter, but it reads 285,45 as 28545 and (94.74)
# as 94.74, and it doesn't warn you.

# Codes that mean "missing". Some programs export 9999 or -999 instead of a blank.

claims %>% filter(amount %in% c(-999, -99, 0, 9999)) %>% count(amount)

claims <- claims %>%
  mutate(amount = if_else(amount %in% c(-999, -99, 0, 9999), NA, amount))

# Outliers. Nine claims are 100 times too large, because the decimal point was lost.

summary(claims$amount)

ggplot(claims, aes(x = amount)) +
  geom_boxplot()

claims %>%
  filter(amount > 3000) %>%
  arrange(desc(amount)) %>%
  select(claim_id, vendor, amount)

claims <- claims %>%
  mutate(amount_fixed = coalesce(amount > 10000, FALSE),       # Keep a record of which ones you changed.
         amount = if_else(amount_fixed, amount / 100, amount))

# "coalesce" uses the second value if the first is missing. A missing amount isn't above or
# below 10000, so without it, amount_fixed would be NA instead of FALSE.

# Negative amounts are refunds, so leave them.


################################################################################
####   8. Fix Dates                                                         ####
################################################################################

# mdy(), dmy(), and ymd() turn text into dates. The letters are the order of the month, day,
# and year, and they can read almost any format in that order.
#
# These dates were typed in six different ways, so use the right order for each one.
# "case_when" checks each line and uses the first one that is true.
# "quiet = TRUE" hides the warnings, since each line only works for some of the dates.

fix_date <- function(x) {
  case_when(
    str_detect(x, "/")                 ~ mdy(x, quiet = TRUE),    # 01/16/2025 and 01/16/25
    str_detect(x, "^[A-Z][a-z]+ ")     ~ mdy(x, quiet = TRUE),    # January 16, 2025
    str_detect(x, "-[A-Z][a-z][a-z]-") ~ dmy(x, quiet = TRUE),    # 16-Jan-25
    str_detect(x, "^[0-9]{4}")         ~ ymd(x, quiet = TRUE)     # 2025-01-16 and 20250116
  )
}

claims <- claims %>%
  mutate(across(all_of(date_vars), ~ .x, .names = "{.col}_text"),    # Keep a copy of the original text.
         across(all_of(date_vars), fix_date))

# Dates that don't exist -------------------------------------------------------

# These become missing, such as 02/30/2026. Look at them, but there is no way to know the
# real date.

for (v in date_vars) {
  claims %>%
    filter(is.na(.data[[v]]), !is.na(.data[[str_c(v, "_text")]])) %>%
    select(claim_id, all_of(str_c(v, "_text"))) %>%
    print()                                                    # Inside a loop, you need print() to see anything.
}

# Typos in the year ------------------------------------------------------------

# The data only covers 2025 and 2026, so 1925 and 2205 are typos. Use the year from another
# date in the same row. Look closely at any that are near January, since the dates could be
# in different years.

good_years <- c(2025, 2026)

claims %>%
  filter(if_any(all_of(date_vars), ~ !is.na(.x) & !year(.x) %in% good_years)) %>%
  select(claim_id, all_of(date_vars))

year_if_good <- function(d) if_else(year(d) %in% good_years, year(d), NA)

claims <- claims %>%
  mutate(good_year = pmax(year_if_good(expense_date),          # pmax = the largest value in each row
                          year_if_good(date_submitted),        # max = the largest value in the whole column
                          year_if_good(date_approved),
                          na.rm = TRUE),
         across(all_of(date_vars),
                ~ if_else(year(.x) %in% good_years, .x, make_date(good_year, month(.x), day(.x)))))

# Dates in the wrong order -----------------------------------------------------

# A claim can't be approved before it was submitted, so these two were probably switched.

claims %>%
  filter(date_approved < date_submitted) %>%
  select(claim_id, date_submitted, date_approved)

claims <- claims %>%
  mutate(switched = coalesce(date_approved < date_submitted, FALSE),
         temp = date_submitted,
         date_submitted = if_else(switched, date_approved, date_submitted),
         date_approved  = if_else(switched, temp, date_approved))

stopifnot(all(claims$expense_date <= claims$date_submitted, na.rm = TRUE))
stopifnot(all(claims$date_submitted <= claims$date_approved, na.rm = TRUE))

claims <- claims %>% select(-good_year, -switched, -temp, -all_of(str_c(date_vars, "_text")))


################################################################################
####   9. Fix Categories                                                    ####
################################################################################

# Make everything lowercase first, so there are fewer versions to fix. Then use "count" to
# see what is left.

claims <- claims %>% mutate(across(all_of(cat_vars), str_to_lower))

# There are four ways to do this. Use the simplest one that works for each column.

# Method 1: List each version --------------------------------------------------

# Best for a few versions. It's easy to read, and it can't change something by accident.
# %in% asks if the value is on the list. ".default" keeps anything that isn't on one.

claims %>% count(department) %>% print(n = Inf)

claims <- claims %>%
  mutate(department = case_when(
    department %in% c("finance", "fin", "finanace", "finance dept")                           ~ "Finance",
    department %in% c("human resources", "human resorces", "human resource", "hr", "h.r.")    ~ "Human Resources",
    department %in% c("information technology", "information technolgy", "information tech",
                      "info tech", "it", "i.t.")                                              ~ "Information Technology",
    department %in% c("marketing", "marketting", "mktg")                                      ~ "Marketing",
    department %in% c("operations", "operatons", "ops")                                       ~ "Operations",
    department %in% c("sales", "slaes", "sales dept")                                         ~ "Sales",
    .default = department
  ))

claims %>% count(department)

claims %>% count(payment_method) %>% print(n = Inf)

claims <- claims %>%
  mutate(payment_method = case_when(
    payment_method %in% c("ach reimbursement", "ach reimb.", "ach", "direct deposit")         ~ "ACH Reimbursement",
    payment_method %in% c("cash", "csh")                                                      ~ "Cash",
    payment_method %in% c("corporate card", "corp. card", "corp card", "company card")        ~ "Corporate Card",
    payment_method %in% c("personal card", "personal cc", "personal")                         ~ "Personal Card",
    .default = payment_method
  ))

claims %>% count(payment_method)

# Method 2: Match a pattern ----------------------------------------------------

# Shorter, but check the result with "count", since a pattern can match more than you meant.

claims %>% count(category) %>% print(n = Inf)

claims <- claims %>%
  mutate(category = case_when(
    str_detect(category, "^air|^flight")       ~ "Airfare",
    str_detect(category, "entertain|^client")  ~ "Client Entertainment",
    str_detect(category, "^ground")            ~ "Ground Transportation",
    str_detect(category, "^lod|^hotel")        ~ "Lodging",
    str_detect(category, "^me")                ~ "Meals",
    str_detect(category, "^office")            ~ "Office Supplies",
    str_detect(category, "^sof")               ~ "Software",
    str_detect(category, "^train")             ~ "Training",
    .default = category
  ))

claims %>% count(category)

# Method 3: Use part of the text -----------------------------------------------

# All six cities start with a different letter, so that is all you need.

claims %>% count(office_city) %>% print(n = Inf)

claims <- claims %>%
  mutate(letter = str_sub(office_city, 1, 1),                  # str_sub(text, start, end)
         office_city = case_when(
           letter == "a" ~ "Austin",
           letter == "b" ~ "Boston",
           letter == "d" ~ "Denver",
           letter == "n" ~ "Newark",
           letter == "p" ~ "Portland",
           letter == "s" ~ "Seattle"
         )) %>%
  select(-letter)

claims %>% count(office_city)

claims <- claims %>%
  mutate(state = str_to_upper(str_remove_all(state, "\\.")),   # n.j. to NJ
         state = case_when(
           state == "COLORADO"      ~ "CO",
           state == "MASSACHUSETTS" ~ "MA",
           state == "NEW JERSEY"    ~ "NJ",
           state == "OREGON"        ~ "OR",
           state == "TEXAS"         ~ "TX",
           state == "WASHINGTON"    ~ "WA",
           .default = state
         ))

claims %>% count(state)

# Method 4: Join with a crosswalk ----------------------------------------------

# There are too many versions of the vendor names to list here. Instead, make a spreadsheet
# with two columns, the messy name and the clean name, and join it. This step makes the
# list of messy names for you to fill in.

claims <- claims %>%
  mutate(vendor = str_remove(vendor, ",? (inc|corp|llc)\\.?$"))    # Remove endings like ", inc." to shorten the list.

claims %>%
  filter(!is.na(vendor)) %>%
  count(vendor) %>%                                                # One row for each version, and how often it appears
  write_csv(file.path(work_dir, "vendor_list.csv"))

# I filled in the second column and saved it as vendor_crosswalk.csv.

crosswalk <- read_csv(file.path(xwalk_dir, "vendor_crosswalk.csv"), col_types = "cc")

# "left_join" keeps every claim, and adds the columns from the crosswalk.
# "many-to-one" means that many claims match one row of the crosswalk. If a messy name is
# in the crosswalk twice, you get an error instead of extra rows.

claims <- claims %>%
  left_join(crosswalk, by = "vendor", relationship = "many-to-one")

claims %>% filter(is.na(vendor_clean), !is.na(vendor)) %>% count(vendor)    # New versions to add to the crosswalk
stopifnot(is.na(claims$vendor) | !is.na(claims$vendor_clean))

claims <- claims %>%
  select(-vendor) %>%
  rename(vendor = vendor_clean)

# For a very long list, look up the "fuzzyjoin" package. It can match names that are spelled
# almost the same, but always check them by hand.


################################################################################
####   10. Fill in From Other Rows                                          ####
################################################################################

# Each employee is in the data several times, so a blank or a typo in one row can be fixed
# using the others.

# Put names in the same order --------------------------------------------------

claims <- claims %>%
  mutate(name = str_replace(name, "^(.+), (.+)$", "\\2 \\1"),      # "Larsen, Marcus" to "Marcus Larsen". \\1 is the first ( ).
         name = str_replace(name, " [A-Za-z]\\. ", " "))           # Remove middle initials.

# Find the most common spelling for each employee ------------------------------

# R doesn't have a function for this. (There is one called "mode", but it does something
# else.) This one ignores missing values, and gives NA if there is a tie.

most_common <- function(x) {
  counts <- sort(table(x), decreasing = TRUE)
  if (length(counts) == 0) return(NA)
  if (length(counts) > 1 && counts[1] == counts[2]) return(NA)
  names(counts)[1]
}

# "group_by" does everything after it separately for each employee, until "ungroup".

claims <- claims %>%
  group_by(employee_id) %>%
  mutate(name_mode = most_common(name)) %>%
  ungroup() %>%
  mutate(name_mode = if_else(is.na(employee_id), NA, name_mode))   # R treats the missing IDs as one group, so undo that.

claims %>% filter(is.na(name_mode), !is.na(employee_id)) %>% count(employee_id)    # Ties to fix by hand

# Two employees have an accent that was usually left out, so the most common spelling is
# wrong. This finds names with an accent by comparing them to a version without one.

remove_accents <- function(x) stringi::stri_trans_general(x, "Latin-ASCII")        # José to Jose

claims %>% filter(name != remove_accents(name)) %>% count(employee_id, name)

claims <- claims %>%
  mutate(name_mode = case_when(
    employee_id == "E0021" ~ "Anthony Ramírez",
    employee_id == "E0031" ~ "José White",
    .default = name_mode
  ))

# Use the name to find a missing ID --------------------------------------------

# Make a list with one row per employee, then join it by name. Take out accents and capital
# letters so that they match.

employees <- claims %>%
  filter(!is.na(employee_id)) %>%
  distinct(id_found = employee_id, name_found = name_mode) %>%
  mutate(name_key = str_to_lower(remove_accents(name_found)))

stopifnot(!any(duplicated(employees$id_found)))
stopifnot(!any(duplicated(employees$name_key)))                # No two employees can have the same name, or this won't work.

claims <- claims %>%
  mutate(name_key = str_to_lower(remove_accents(name))) %>%
  left_join(employees, by = "name_key", relationship = "many-to-one") %>%
  mutate(employee_id = coalesce(employee_id, id_found))        # Only fills in the ones that are missing

# Data corrections -------------------------------------------------------------

# A few are missing the ID and also have a typo in the name. Fix these one at a time, using
# the claim ID. Be careful with similar names. Jon Lopez and Jonathan Hassan, or Alison St.
# James and Allison Tanaka, are different people.

claims %>%
  filter(is.na(employee_id)) %>%
  select(claim_id, name, department, office_city)

claims <- claims %>%
  mutate(employee_id = case_when(
    claim_id == "CLM-10149" ~ "E0016",                         # Kaaren Andersen
    claim_id == "CLM-10387" ~ "E0029",                         # A. Van Der Berg
    claim_id == "CLM-10535" ~ "E0036",                         # Fatima McDoonald
    claim_id == "CLM-10585" ~ "E0050",                         # Yui Anderson
    .default = employee_id
  ))

stopifnot(!is.na(claims$employee_id))

# Fill in the rest by employee -------------------------------------------------

# Each employee has one name, department, and office, so use the most common value for all
# of their rows. This also fixes rows with the wrong department or state.

claims <- claims %>%
  mutate(name = coalesce(name_mode, name_found)) %>%
  select(-name_mode, -name_key, -name_found, -id_found)

before <- claims                                               # A copy, to see how many rows change

claims <- claims %>%
  group_by(employee_id) %>%
  mutate(across(c(name, department, office_city, state, zip), most_common)) %>%
  ungroup()

sum(before$department != claims$department, na.rm = TRUE)      # Rows with the wrong department
sum(is.na(before$department))                                  # Rows where it was missing
stopifnot(!is.na(claims %>% select(name, department, office_city, state, zip)))

# If the value is right in one row and blank in the others, this is another way to do it:
#   claims %>% group_by(employee_id) %>% fill(zip, .direction = "downup") %>% ungroup()

# Split the name ---------------------------------------------------------------

# "merge" keeps everything after the first space together, such as "De La Cruz".

claims <- claims %>%
  separate_wider_delim(name, delim = " ", names = c("first_name", "last_name"), too_many = "merge")


################################################################################
####   11. Indicator Variables                                              ####
################################################################################

# An indicator (or dummy) variable is 1 for yes and 0 for no. R also has TRUE and FALSE,
# which work as 1 and 0 when you add them up or put them in a regression.

claims <- claims %>% mutate(approved_text = str_to_lower(approved_text))
claims %>% count(approved_text)

claims <- claims %>%
  mutate(approved = case_when(
    approved_text %in% c("yes", "y", "true", "1", "approved")            ~ 1,
    approved_text %in% c("no", "n", "false", "0", "denied", "pending")  ~ 0
  ))

# Some are blank or say no, but have an approval date and the name of who approved it. Count
# those as approved.

claims %>%
  filter(is.na(approved) | approved == 0, !is.na(date_approved), !is.na(approver)) %>%
  select(claim_id, approved_text, date_approved, approver)

claims <- claims %>%
  mutate(approved = if_else(!is.na(date_approved) & !is.na(approver), 1, approved),
         approved = coalesce(approved, 0)) %>%
  select(-approved_text)

# Each department has one person who approves its claims, so use the most common name.

claims <- claims %>%
  group_by(department) %>%
  mutate(approver = if_else(approved == 1, most_common(approver), NA)) %>%
  ungroup()


################################################################################
####   12. Duplicates                                                       ####
################################################################################

# Do this near the end. If you look for duplicates before fixing the text, you'll miss the
# ones that are typed differently.

sum(duplicated(claims))                                        # None, because "row" is different for every one
sum(duplicated(claims %>% select(-row)))                       # Exact copies, not counting "row"

# "pick" chooses which columns to compare. ".keep_all" keeps the other columns too.

claims <- claims %>% distinct(pick(-row), .keep_all = TRUE)

# What is left has the same claim ID, but a different amount.

claims <- claims %>% add_count(claim_id, name = "copies")

claims %>%
  filter(copies > 1) %>%
  arrange(claim_id, row) %>%
  select(row, claim_id, amount, notes) %>%
  print(n = Inf)

# Most of these say "Resubmitted". I kept the original, but this is a judgment call, and the
# new amount could be the right one. In your own work, ask whoever made the data. Either
# way, keep a column that shows which ones had a conflict.

# Don't use: filter(!(copies > 1 & notes == "Resubmitted")). Both rows of CLM-10486 say that,
# so you would lose the whole claim. It would also drop rows where notes is missing.
# Instead, sort so that the row you want is first, and keep one row for each claim.

claims <- claims %>%
  mutate(amount_conflict = copies > 1,
         resubmitted = coalesce(notes == "Resubmitted", FALSE)) %>%
  arrange(claim_id, resubmitted, row) %>%                      # FALSE sorts before TRUE.
  distinct(claim_id, .keep_all = TRUE) %>%                     # Keeps the first row for each claim
  select(-copies, -resubmitted)

stopifnot(!any(duplicated(claims$claim_id)))


################################################################################
####   13. New Variables and Groups                                         ####
################################################################################

# Numbers from other columns

claims <- claims %>%
  mutate(days_to_approve = as.numeric(date_approved - date_submitted),    # Dates are numbers, so you can subtract them.
         expense_month = floor_date(expense_date, "month"))               # The first day of the month

# Numbers within a group

claims <- claims %>%
  arrange(employee_id, expense_date, claim_id) %>%
  group_by(employee_id) %>%
  mutate(employee_total = sum(amount, na.rm = TRUE),           # Also mean, max, min, sd, and n()
         claim_order = row_number()) %>%                       # 1st claim, 2nd claim...
  ungroup()

# Always "ungroup" when you're done. If you forget, R keeps doing everything by group, and it
# won't give you an error.

# Groups from a number. "ntile" makes groups of the same size, so a value at the edge can be
# in a different group than with xtile in Stata. "right = FALSE" puts exactly 100 in the
# second group.

claims <- claims %>%
  mutate(amount_quartile = ntile(amount, 4),
         amount_size = cut(amount, breaks = c(-Inf, 100, 1000, Inf), right = FALSE,
                           labels = c("Under $100", "$100 to $999", "$1,000 or more")))

claims %>% count(amount_size)

# Text to a category, for regressions and graphs. R calls this a "factor".
# The first level is the comparison group in a regression, and "fct_relevel" changes it.

claims <- claims %>%
  mutate(department = factor(department),
         category = factor(category))

levels(claims$department)
levels(fct_relevel(claims$department, "Sales"))


################################################################################
####   14. Check and Save                                                   ####
################################################################################

stopifnot(nrow(claims) == 600)
stopifnot(!any(duplicated(claims$claim_id)))
stopifnot(all(year(claims$expense_date) %in% good_years | is.na(claims$expense_date)))
stopifnot(all(claims$amount < 10000, na.rm = TRUE))
stopifnot(claims$approved %in% c(0, 1))

# Each employee should only have one department and office.

offices <- claims %>% distinct(employee_id, department, office_city, state, zip)
stopifnot(!any(duplicated(offices$employee_id)))

# What is still missing?

claims %>%
  summarize(across(everything(), ~ sum(is.na(.x)))) %>%
  glimpse()

# These can't be filled in, so leave them missing. The one exception is category. Every vendor
# here only has one category, so you could fill it in the same way as department. I didn't,
# because Costco sells more than office supplies.

claims <- claims %>%
  arrange(claim_id) %>%
  select(claim_id, employee_id, first_name, last_name, department, office_city, state, zip,
         all_of(date_vars), category, vendor, amount, payment_method, approved, approver, notes,
         everything())                                         # The rest of the columns

write_csv(claims, file.path(work_dir, "expense_claims_final.csv"), na = "")

# A .csv file opens anywhere, but it doesn't remember which columns are factors, and Excel drops
# the zeros in front of ZIP codes. If you'll only use it in R, this keeps everything:
#   write_rds(claims, file.path(work_dir, "expense_claims_final.rds"))
# For Stata:
#   haven::write_dta(claims, file.path(work_dir, "expense_claims_final.dta"))


################################################################################
####   15. Summarize, Reshape, and Join                                     ####
################################################################################

# These change what each row is, so save them under a new name. R can have many datasets open
# at once, so "claims" stays the same.

# Summarize: from one row per claim to one row per employee and month ----------

employee_month <- claims %>%
  filter(!is.na(expense_month)) %>%
  group_by(employee_id, expense_month) %>%
  summarize(total = sum(amount, na.rm = TRUE),
            claims = sum(!is.na(amount)),
            department = first(department),
            .groups = "drop")                                  # The same as adding ungroup()

# Be careful with sum. If every amount in a group is missing, the total is 0 and not missing.
# That is why "claims" is there too.

head(employee_month, 5)

# Panel data: a value from the month before ------------------------------------

# "lag" uses the row before, even if that was three months ago. This looks for the month
# before, and gives NA if they had no claims that month.

employee_month <- employee_month %>%
  group_by(employee_id) %>%
  mutate(last_month = total[match(expense_month - months(1), expense_month)]) %>%
  ungroup()

write_csv(employee_month, file.path(work_dir, "employee_month.csv"), na = "")

# Reshape: from long (a row for each quarter) to wide (a column for each quarter), and back

quarters <- claims %>%
  filter(year(expense_date) == 2025) %>%
  mutate(quarter = quarter(expense_date)) %>%
  group_by(employee_id, quarter) %>%
  summarize(total = sum(amount, na.rm = TRUE), .groups = "drop")

wide <- quarters %>%
  pivot_wider(names_from = quarter, values_from = total, names_prefix = "total", names_sort = TRUE)

head(wide, 5)

long <- wide %>%
  pivot_longer(starts_with("total"), names_to = "quarter", names_prefix = "total", values_to = "total")

nrow(quarters)
nrow(long)                                                     # Now every employee has all 4 quarters, even the empty ones.

# Join: add information about each employee to every claim ----------------------

employee_average <- claims %>%
  group_by(employee_id) %>%
  summarize(employee_average = mean(amount, na.rm = TRUE))

claims_with_average <- claims %>%
  left_join(employee_average, by = "employee_id", relationship = "many-to-one")

stopifnot(nrow(claims_with_average) == nrow(claims))           # A join should never add rows by accident.
stopifnot(!is.na(claims_with_average$employee_average))

# To see what didn't match:                                    anti_join(claims, employee_average, by = "employee_id")
# To add more rows, such as a new year of data:                bind_rows(claims, new_claims)
