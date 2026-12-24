# Data cleaning refresher

I went about a year without using Stata, and I needed a way to get back into it without starting from the beginning. This is one do-file that goes through nearly every cleaning step I use, on one very messy dataset. It is set up the same way as my research do-files, with the folder paths and macros at the top.

There is also an R version. It has the same 15 parts and ends with the same clean data, so it can also help if you know one program and are learning the other.

If you are new to Stata or R, start with [00 Start here](../../00-start-here/) and the [step 02 demo](../) first.

## The dataset

`expense_claims_dirty.csv` is a made-up export from an expense system. It has 635 rows, which should become 600 claims from 60 employees. Almost every column has a problem: names in different orders, six date formats, misspelled vendors, missing IDs, duplicates, and a total row at the bottom.

## How to use it

**To refresh your memory:** Open the refresher for your program, replace the `X` near the top with the full path to this `refresher` folder, and go through it one part at a time.

**To test yourself:** Write your own script first, and only look at mine when you get stuck. Save your result in `data/working_data`, and then run the answer checker. It compares your data to the answer key, and lists every value that is different.

| | In Stata | In R |
|---|---|---|
| Refresher | `data/code/cleaning_refresher.do` | `data/code/cleaning_refresher.R` |
| Line to change | `cd "X"` | `setwd("X")` |
| Save your result as | `expense_claims_final.dta` | `expense_claims_final.csv` |
| Answer checker | `data/code/check_answers.do` | `data/code/check_answers.R` |
| Install | Nothing | `install.packages("tidyverse")` |

On Windows, change every `\` in the path to `/` if you're using R.

## Find what you need

| I want to... | In Stata | In R | Part |
|---|---|---|---|
| Set folder paths | `global`, `cd` | `<-`, `setwd()` | 1 |
| Import without losing the zeros in a ZIP code | `import delimited, stringcols(_all)` | `read_csv(col_types = cols(.default = "c"))` | 2 |
| Look over a new dataset | `describe`, `codebook, compact`, `tab, missing` | `glimpse()`, `n_distinct()`, `count()` | 3 |
| Rename several variables at once | `rename (a b) (c d)` | `rename()`, `rename_with()` | 4 |
| Remove blank rows, totals, and repeated headers | `drop if !regexm()` | `filter(str_detect())` | 5 |
| Do the same thing to every variable | `foreach v of varlist` | `across()`, `function(x)` | 6 |
| Remove extra spaces and hidden characters | `strtrim()`, `stritrim()`, `subinstr()` | `str_squish()` | 6 |
| Turn text into numbers | `destring`, `real()` | `as.numeric()` | 7 |
| Put the zeros back in an ID | `string(x, "%04.0f")` | `str_pad()` | 7 |
| Find outliers | `summarize, detail`, `gsort`, `graph hbox` | `summary()`, `arrange()`, `geom_boxplot()` | 7 |
| Turn text into dates | `date()`, `format %td` | `mdy()`, `dmy()`, `ymd()` | 8 |
| Fix a few misspelled categories | `replace` with `inlist()` | `case_when()` with `%in%` | 9 |
| Fix a lot of misspelled categories | `merge m:1` with a crosswalk | `left_join()` with a crosswalk | 9 |
| Fill in a blank from another row | `bysort`, `egen mode()` | `group_by()`, `most_common()` (made in the script) | 10 |
| Split a name | `word()`, `substr()`, `strpos()` | `separate_wider_delim()` | 10 |
| Make a 0 or 1 variable | `gen`, `replace` | `case_when()`, `if_else()` | 11 |
| Find and remove duplicates | `duplicates report`, `tag`, and `drop` | `duplicated()`, `add_count()`, `distinct()` | 12 |
| Calculate something for each group | `bysort: egen`, `_n`, `_N` | `group_by()`, `row_number()`, `n()` | 13 |
| Add labels to numbers | `label define`, `label values`, `encode` | `cut()`, `factor()` | 13 |
| Make sure nothing went wrong | `assert`, `isid`, `misstable` | `stopifnot()`, `duplicated()`, `is.na()` | 14 |
| Change what each row is | `collapse`, `reshape` | `summarize()`, `pivot_wider()`, `pivot_longer()` | 15 |
| Set up panel data | `xtset`, `L.` | `match()` with `months(1)` | 15 |
| Combine two datasets | `merge`, `append` | `left_join()`, `bind_rows()` | 15 |

## Files

```text
refresher/
└── data/
    ├── original_data/    The messy export. Never edited.
    ├── crosswalks/       The list that matches each vendor spelling to the right name
    ├── working_data/     Empty until you run the refresher
    ├── answer_key/       The clean version, and a list of every problem (spoilers)
    └── code/             The refresher and the answer checker, in Stata and R
```

**Back to:** [02 Clean data](../)
