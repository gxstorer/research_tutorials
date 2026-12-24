################################################################################
#
#   Tables and figures
#
#   This makes three tables and one graph, and saves them as files that you can
#   put in a paper. When the data changes, run it again and they all update.
#
#   Run one part at a time: highlight the lines and click the Run button.
#
################################################################################


# PART 1. Set up ---------------------------------------------------------------

# Install two free packages that make tables. You only need to do this once.
# Remove the #, run the line, and then put the # back.

# install.packages(c("modelsummary", "flextable"))

library(tidyverse)
library(haven)           # Opens Stata files. It was installed with the tidyverse.
library(modelsummary)    # Makes the tables

# Replace the X with the full path to the folder that holds this script.
# On Windows, change every \ in the path to /

setwd("X")

# Settings for the tables. The first one makes the Word files, the second one keeps
# the LaTeX files simple, and the last one lets Word choose the column widths.

options(modelsummary_factory_word = "flextable",
        modelsummary_format_numeric_latex = "plain")
flextable::set_flextable_defaults(table.layout = "autofit")

# This is how to show the numbers: 1 decimal place, and commas in the thousands.
# It's saved under a short name, so you don't have to type it for every table.

comma <- scales::label_comma(accuracy = 0.1)

# Open Stata's car dataset from their website, so you need to be online.
# "as_factor" shows Domestic and Foreign instead of 0 and 1.

autos <- read_dta("https://www.stata-press.com/data/r17/auto.dta") %>%
  mutate(foreign = as_factor(foreign))

View(autos)


# PART 2. Your first table: summary statistics ---------------------------------

# First, look at the numbers in R.

autos %>%
  select(price, mpg, weight) %>%
  summary()

# You could type these into Word, but you would have to do it again every time
# the data changes. Instead, let R make the table.

# "datasummary" makes a table. The ~ separates the rows from the columns.
# Rows go before it, and columns go after it. SD is the standard deviation, and N
# is the number of cars.
# The names in backticks are what you want to see in the paper.

datasummary((`Price (USD)` = price) +
              (`Miles per gallon` = mpg) +
              (`Weight (lbs.)` = weight) ~ Mean + SD + Min + Max + N,
            data = autos,
            fmt = comma)

# Without a file name, it only shows the table on your screen, so you can check it.
# When it looks right, add "output" and a file name to save it.
# A name that ends in .docx makes a Word file.

datasummary((`Price (USD)` = price) +
              (`Miles per gallon` = mpg) +
              (`Weight (lbs.)` = weight) ~ Mean + SD + Min + Max + N,
            data = autos,
            fmt = comma,
            title = "Summary statistics",
            output = "outputs/tables/table_summary.docx")

# Open the outputs folder, then tables, and open table_summary.docx.


# PART 3. Compare two groups ---------------------------------------------------

# This is the same table with one change. "foreign *" means to repeat the columns
# for each group, so there is one set for domestic cars and one for foreign cars.

datasummary((`Price (USD)` = price) +
              (`Miles per gallon` = mpg) +
              (`Weight (lbs.)` = weight) ~ foreign * (Mean + SD + N),
            data = autos,
            fmt = comma,
            title = "Domestic and foreign cars",
            output = "outputs/tables/table_groups.docx")


# PART 4. A regression table ---------------------------------------------------

# A regression estimates how one thing changes when another thing changes.
# The variable you want to explain goes before the ~, and the rest go after it.
# "lm" is short for linear model.

# This asks: do cars with better gas mileage cost more or less?

mileage_only <- lm(price ~ mpg, data = autos)
summary(mileage_only)

# Look at the Estimate column. Each extra mile per gallon goes with a price that
# is about $239 lower. That seems strange, since good gas mileage is useful.
# But cars with good gas mileage are also smaller, and small cars cost less.

# This compares cars that have the same weight and are both domestic or foreign.

with_controls <- lm(price ~ mpg + weight + foreign, data = autos)
summary(with_controls)

# Now gas mileage barely matters. The weight of the car explained most of it.

# Put both in a list, with the title for each column.

models <- list("Mileage only" = mileage_only,
               "With controls" = with_controls)

# Choose which rows to show, in order, and what to call them.
# R calls the constant "(Intercept)", and adds the group name to "foreign".
# If a variable isn't on this list, it won't be in the table.

row_names <- c("mpg" = "Miles per gallon",
               "weight" = "Weight (lbs.)",
               "foreignForeign" = "Foreign car",
               "(Intercept)" = "Constant")

#   stars      how many stars to show for each p-value
#   gof_map    what to show at the bottom: the number of cars, and the R-squared

modelsummary(models,
             coef_map = row_names,
             stars = c("*" = .10, "**" = .05, "***" = .01),
             gof_map = c("nobs", "r.squared"),
             fmt = comma,
             title = "What explains the price of a car?",
             output = "outputs/tables/table_regression.docx")

# How to read it: the top number is the coefficient, and the standard error is
# in parentheses below it. More stars mean that it is less likely to be chance.
# The stars don't tell you if an effect is large, or if one thing caused another.


# PART 5. A graph --------------------------------------------------------------

# "ggplot" builds a graph in layers, and each + adds one.
# "aes" says what goes on each axis. "geom_point" makes a dot for each car, and
# "geom_smooth" draws the line that fits best.

ggplot(autos, aes(x = weight, y = price)) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = "gray50") +
  geom_point(aes(color = foreign), size = 2) +
  scale_color_manual(values = c("Domestic" = "#0072B2", "Foreign" = "#E69F00")) +
  scale_x_continuous(labels = scales::label_comma()) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(title = "Heavier cars cost more",
       x = "Weight (lbs.)",
       y = "Price (USD)",
       color = NULL) +
  theme_classic() +
  theme(legend.position = "bottom")

# "ggsave" saves the last graph you made. The width and height are in inches.
# Use .png for Word, and .pdf for LaTeX, since a .pdf never looks blurry.

ggsave("outputs/figures/graph_price_weight.png", width = 6.5, height = 4.5)
ggsave("outputs/figures/graph_price_weight.pdf", width = 6.5, height = 4.5)


# PART 6. The same tables for LaTeX --------------------------------------------

# You'll learn about LaTeX in step 04. When you're ready for it, the only change
# is the end of the file name.
# These tables need four packages at the top of your LaTeX file: tabularray, float,
# graphicx, and siunitx. There is an example on the page for step 03.

datasummary((`Price (USD)` = price) +
              (`Miles per gallon` = mpg) +
              (`Weight (lbs.)` = weight) ~ Mean + SD + Min + Max + N,
            data = autos,
            fmt = comma,
            title = "Summary statistics",
            output = "outputs/tables/table_summary.tex")

datasummary((`Price (USD)` = price) +
              (`Miles per gallon` = mpg) +
              (`Weight (lbs.)` = weight) ~ foreign * (Mean + SD + N),
            data = autos,
            fmt = comma,
            title = "Domestic and foreign cars",
            output = "outputs/tables/table_groups.tex")

modelsummary(models,
             coef_map = row_names,
             stars = c("*" = .10, "**" = .05, "***" = .01),
             gof_map = c("nobs", "r.squared"),
             fmt = comma,
             title = "What explains the price of a car?",
             output = "outputs/tables/table_regression.tex")
