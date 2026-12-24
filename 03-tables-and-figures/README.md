# 03 Tables and figures

Copying numbers into a paper by hand is slow, and it is easy to make a mistake. In this step, Stata or R makes the table for you and saves it as a file. When the data changes, you run the script again and every table is updated.

You don't need to know LaTeX for this. The tables open in Word, and the last part shows how to get the same ones for LaTeX when you're ready.

## What you'll make

A table of summary statistics, a table that compares two groups, a regression table, and this graph:

![A scatter plot of car prices by weight, with domestic and foreign cars in different colors and a line of best fit](outputs/figures/graph_price_weight.png)

This is the regression table:

| | Mileage only | With controls |
|---|:---:|:---:|
| **Miles per gallon** | -238.9*** | 21.9 |
| | (53.1) | (74.2) |
| **Weight (lbs.)** | | 3.5*** |
| | | (0.6) |
| **Foreign car** | | 3,673.1*** |
| | | (684.0) |
| **Constant** | 11,253.1*** | -5,853.7* |
| | (1,170.8) | (3,377.0) |
| Observations | 74 | 74 |
| R-squared | 0.220 | 0.500 |

The first column makes it look like cars with better gas mileage cost less. The second column compares cars that weigh the same and are both domestic or foreign, and the difference mostly goes away. The script explains how to read the rest.

## How to run it

If you have never written a script, go through [00 Start here](../00-start-here/) first.

You can do this step in Stata or R. Both use Stata's car dataset and get the same numbers. The layout of the tables is a little different.

### In Stata

1. Open `tables_and_figures_demo.do` in Stata.
2. Find the line `cd "X"` and replace the `X` with the full path to the `03-tables-and-figures` folder on your computer.
3. Install the package that makes the tables. You only need to do this once:
   ```stata
   ssc install estout
   ```
4. Run one part at a time, and read the notes as you go.

The car dataset comes with Stata, so there is nothing to download. I've included my results in the `outputs` folder, so you can compare them with yours. The colors of your graph may be different.

**Open the `.rtf` tables in Word.** On a Mac, a double-click may open them in TextEdit instead, which puts every number in one long column. Right-click the file, and choose **Open With** and then **Microsoft Word**.

### In R

1. Open `tables_and_figures_demo.R` in RStudio. It's in the [`r`](r/) folder.
2. Install the packages that make the tables. You only need to do this once:
   ```r
   install.packages(c("modelsummary", "flextable"))
   ```
3. Find the line `setwd("X")` and replace the `X` with the full path to the `r` folder on your computer. On Windows, change every `\` in the path to `/`.
4. Run one part at a time, and read the notes as you go.

It also uses the tidyverse, which you installed in [Start here](../00-start-here/start-here-in-r.md). One line opens the car dataset from Stata's website, so you need to be online. My results are in `r/outputs`, and the tables are `.docx` files that open in Word.

## The parts of a table command

This is the command for the regression table in Stata:

```stata
esttab using "outputs/tables/table_regression.rtf", replace ///
    b(%9.1fc) se(%9.1fc) star(* .10 ** .05 *** .01) r2 ///
    mtitles("Mileage only" "With controls") ///
    title("What explains the price of a car?") ///
    label
```

| Part | What it does |
|---|---|
| `using "..."` | Saves the table as a file. Without it, the table only shows on your screen |
| `.rtf` | Makes a file for Word. Use `.tex` for LaTeX, or `.csv` for Excel |
| `replace` | Writes over the last version of the file |
| `b(%9.1fc)` | Shows the coefficients with 1 decimal place, and commas in the thousands |
| `se(%9.1fc)` | Shows the standard errors the same way |
| `star(...)` | How many stars to show for each p-value |
| `r2` | Shows the R-squared |
| `mtitles(...)` | The title of each column |
| `label` | Uses the variable labels, such as "Miles per gallon" instead of `mpg` |

This is the same table in R:

```r
modelsummary(models,
             coef_map = row_names,
             stars = c("*" = .10, "**" = .05, "***" = .01),
             gof_map = c("nobs", "r.squared"),
             fmt = comma,
             title = "What explains the price of a car?",
             output = "outputs/tables/table_regression.docx")
```

| Part | What it does |
|---|---|
| `models` | The list of regressions, with the title of each column |
| `coef_map` | Which variables to show, in order, and what to call them |
| `stars` | How many stars to show for each p-value |
| `gof_map` | What to show at the bottom. Here, that is the number of cars and the R-squared |
| `fmt` | How to show the numbers. `comma` is a format that the script makes in part 1 |
| `output` | Saves the table as a file. Without it, the table only shows on your screen |
| `.docx` | Makes a file for Word. Use `.tex` for LaTeX |

## If something goes wrong

In Stata:

| Problem | What it usually means |
|---|---|
| `command esttab is unrecognized` | The package isn't installed. Run `ssc install estout`. |
| `file ... could not be opened` | The table is still open in Word. Close it and run the line again. |
| The table is empty, or has the wrong numbers | Stata used the results from an older table. Run `eststo clear` first, and then the whole part again. |

In R:

| Problem | What it usually means |
|---|---|
| `could not find function "modelsummary"` | The package isn't open. Run `library(modelsummary)`. |
| `object 'comma' not found` | You skipped part 1. Run all of it first. |
| A variable is missing from the table | It isn't in `row_names`. Add it there and run the table again. |

## Try it yourself

Add `length` to the second regression, and run the whole script again. In R, you also need to add `"length" = "Length (in.)"` to `row_names`. Then open the table. You didn't have to retype anything.

## When you're ready for LaTeX

Part 6 of the script saves the same three tables as `.tex` files. After you've gone through [step 04](../04-write-in-latex/), you can add one to a paper. This is for a table from Stata:

```latex
\documentclass{article}
\usepackage{booktabs}

\begin{document}

\input{table_regression.tex}

\end{document}
```

Tables from R need different packages, so replace the `booktabs` line with these:

```latex
\usepackage{tabularray}
\usepackage{float}
\usepackage{graphicx}
\usepackage{siunitx}
```

If you want full control over how a table looks, the [advanced](advanced/) folder shows how to write one line by line in Stata.

**Next:** [04 Write in LaTeX](../04-write-in-latex/)
