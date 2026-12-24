# Data cleaning refresher

I went about a year without using Stata, and I needed a way to get back into it without starting from the beginning. This is one do-file that goes through nearly every cleaning step I use, on one very messy dataset. It is set up the same way as my research do-files, with the folder paths and macros at the top.

If you are new to Stata, start with [00 Start here](../../00-start-here/) and the [step 02 demo](../) first.

## The dataset

`expense_claims_dirty.csv` is a made-up export from an expense system. It has 635 rows, which should become 600 claims from 60 employees. Almost every column has a problem: names in different orders, six date formats, misspelled vendors, missing IDs, duplicates, and a total row at the bottom.

## How to use it

**To refresh your memory:** Open `data/code/cleaning_refresher.do`, replace the `X` in `cd "X"` with the full path to this `refresher` folder, and go through it one part at a time.

**To test yourself:** Write your own do-file first, and only look at mine when you get stuck. Save your result as `data/working_data/expense_claims_final.dta`, and then run `data/code/check_answers.do`. It compares your data to the answer key, and lists every value that is different.

There is nothing to install.

## Find what you need

| I want to... | Command | Part |
|---|---|---|
| Set folder paths | `global`, `cd` | 1 |
| Import without losing the zeros in a ZIP code | `import delimited, stringcols(_all)` | 2 |
| Look over a new dataset | `describe`, `codebook, compact`, `tab, missing` | 3 |
| Rename several variables at once | `rename (a b) (c d)` | 4 |
| Remove blank rows, totals, and repeated headers | `drop if !regexm()` | 5 |
| Do the same thing to every variable | `foreach v of varlist` | 6 |
| Remove extra spaces and hidden characters | `strtrim()`, `stritrim()`, `subinstr()` | 6 |
| Turn text into numbers | `destring`, `real()` | 7 |
| Put the zeros back in an ID | `string(x, "%04.0f")` | 7 |
| Find outliers | `summarize, detail`, `gsort`, `graph hbox` | 7 |
| Turn text into dates | `date()`, `format %td` | 8 |
| Fix a few misspelled categories | `replace` with `inlist()` | 9 |
| Fix a lot of misspelled categories | `merge m:1` with a crosswalk | 9 |
| Fill in a blank from another row | `bysort`, `egen mode()` | 10 |
| Split a name | `word()`, `substr()`, `strpos()` | 10 |
| Make a 0 or 1 variable | `gen`, `replace` | 11 |
| Find and remove duplicates | `duplicates report`, `tag`, and `drop` | 12 |
| Calculate something for each group | `bysort: egen`, `_n`, `_N` | 13 |
| Add labels to numbers | `label define`, `label values`, `encode` | 13 |
| Make sure nothing went wrong | `assert`, `isid`, `misstable` | 14 |
| Change what each row is | `collapse`, `reshape` | 15 |
| Set up panel data | `xtset`, `L.` | 15 |
| Combine two datasets | `merge`, `append` | 15 |

## Files

```text
refresher/
└── data/
    ├── original_data/    The messy export. Never edited.
    ├── crosswalks/       The list that matches each vendor spelling to the right name
    ├── working_data/     Empty until you run the do-file
    ├── answer_key/       The clean version, and a list of every problem (spoilers)
    └── code/             The refresher and the answer checker
```

**Back to:** [02 Clean data](../)
