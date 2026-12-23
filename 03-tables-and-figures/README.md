# 03 Tables and figures

Copying numbers from Stata into a paper by hand is slow, and it is easy to make a mistake. In this step Stata writes the table for you, so when the data changes you just run the do-file again.

All of these examples use the car dataset that comes with Stata, so you don't need to download any data.

## 1. Preview a table in Stata

These files are in [`preview-in-stata`](preview-in-stata/). They only show results on your screen, so there is nothing to set up besides the packages below.

| File | What it shows |
|---|---|
| `esttab_display_only.do` | Two ways to lay out the same summary table |
| `mean_stats_types_display_only.do` | Six ways to get a mean and standard deviation, and why some are easier to turn into a table |

## 2. Write a table for your paper

These files are in [`write-latex-tables`](write-latex-tables/). They create LaTeX files, which you can add to a paper with one line.

| File | What it shows |
|---|---|
| `code/file_write_method_simple_tables.do` | Builds one table in five steps, from plain numbers to a finished table with a title and notes |
| `code/file_write_method_means_table.do` | Only the finished table |

The results are saved in the `outputs` folder. I've included mine, so you can compare them with yours.

To run them, replace the `X` in `cd "X"` with the full path to the `write-latex-tables` folder on your computer.

## Packages

You only need to install these once:

```stata
ssc install schemepack
ssc install estout
```

To use the finished tables in a paper, add `\usepackage{booktabs}` and `\usepackage{threeparttable}` to the top of your LaTeX file.

**Next:** [04 Write in LaTeX](../04-write-in-latex/)
