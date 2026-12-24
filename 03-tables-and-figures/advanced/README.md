# Advanced tables

For most tables, use `esttab`, which is covered in [step 03](../). These examples are for when you need a table that it can't make, or want to know how it works. They are easier to follow after [step 04](../../04-write-in-latex/), since they use a lot of LaTeX.

All of them use the car dataset that comes with Stata.

## 1. How Stata stores results

These files are in [`preview-in-stata`](preview-in-stata/). They only show results on your screen.

| File | What it shows |
|---|---|
| `esttab_display_only.do` | Two ways to lay out the same summary table |
| `mean_stats_types_display_only.do` | Six ways to get a mean and standard deviation, and why some are easier to turn into a table |

## 2. Write a table line by line

These files are in [`write-latex-tables`](write-latex-tables/). They use `file write` to create the LaTeX code for a table, so you control every part of it.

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

**Back to:** [03 Tables and figures](../)
