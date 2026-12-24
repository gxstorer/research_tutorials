# Your first R script

This is the R version of part 3 of [Start here](README.md). Do parts 1 and 2 on that page first, since you'll fix the same mistakes here.

R is a free program for working with data. It does the same things as Stata, and you'll get the same answers.

## Get R

You need two free programs. Install them in this order:

1. **[R](https://cran.r-project.org/)**, which does the work. On that page, choose the link for Mac or Windows.
2. **[RStudio](https://posit.co/download/rstudio-desktop/)**, which gives you a nicer window to work in. This is the one that you'll open.

If you can't install programs on your computer, [Posit Cloud](https://posit.cloud/) runs RStudio in your web browser. You'll need to make an account and upload the files, and there is a free plan.

## Run the script

I already wrote the script, so you only need to change two lines.

**1. Open it.** Open RStudio, go to **File**, then **Open File**, and choose `start_here.R`. The script opens in the top left. The box below it is the Console, which is where you see what happened.

**2. Install the tidyverse.** This is a free set of tools that makes R easier to use, and you only install it once. Click in the Console, paste this line, and press Enter:

```r
install.packages("tidyverse")
```

It takes a few minutes and prints a lot of text. Wait until you see the `>` symbol again.

**3. Tell R where your files are.** Find this line near the top of the script:

```r
setwd("X")
```

Replace the `X` with the full path to your `00-start-here` folder. A path is the address of a folder on your computer. To copy it:

- **Mac:** Right-click the folder in Finder, hold down the **Option** key, and click **Copy as Pathname**.
- **Windows:** Hold down **Shift**, right-click the folder, and click **Copy as path**. This also copies the quotation marks, so make sure you only end up with one pair. Then change every `\` in the path to `/`, since R doesn't read `\` the way Windows does.

**4. Run it one step at a time.** Highlight the lines in Step 1, and click the **Run** button at the top of the script. Then go on to Step 2, and read the notes as you go.

When you run `library(tidyverse)`, you'll see a list that includes the word "Conflicts". That is normal, and it isn't an error.

**5. Check your results.** You should see:

| Step | What R shows |
|---|---|
| 2 | `Rows: 100 Columns: 8` |
| 3 | An average salary of 554214.9 |
| 4 | `4` copies, and then `96` rows left |
| 5 | An average salary of 66065.22 |
| 6 | A new file in your folder called `practice_clean.csv` |

Open `practice_clean.csv` in Excel. It has 96 rows of people instead of 100, and the original file is exactly how you left it.

**6. Run the whole thing again.** Click anywhere in the script, select all of it (**Command + A** on a Mac, or **Ctrl + A** on Windows), and click **Run**. You'll get the same answer every time.

## If something goes wrong

Fix the first error before you worry about any others, since one mistake often causes the rest.

| Error | What it usually means |
|---|---|
| `there is no package called 'tidyverse'` | It isn't installed yet. Go back to number 2. |
| `could not find function "read_csv"` | The tools aren't open. Run `library(tidyverse)` first. You need to do this every time you open R. |
| `cannot change working directory` | The path in `setwd` isn't right. Copy it again, and check that it has one pair of quotation marks. |
| `'\U' used without hex digits` | There is a `\` in your path. Change every `\` to `/`. |
| `'practice_dataset.csv' does not exist` | R is looking in the wrong folder. Run the `setwd` line first. |
| `object ... not found` | A name is misspelled, or you skipped a line. Capital letters matter, so `Salary` and `salary` are different. |
| The Console shows `+` instead of `>` | R is waiting for the rest of a line. Click in the Console, press **Esc**, and run the whole command again. |

If you want to know what a command does, type `?` and its name in the Console, such as `?arrange`.

When you're done, read [What about the two salaries?](README.md#what-about-the-two-salaries) at the end of Start here.

**Next:** [01 Organize a project](../01-organize-a-project/)
