# 02 Clean data

Almost every dataset has mistakes in it: typos, duplicates, missing values, or numbers stored as text. In this step you'll find them and fix them in a script. That way there is a record of every change.

## Files

You can do this step in Stata or R. Both versions use the same data and end with the same results. If you already know Stata or R but haven't used it in a while, go to the [data cleaning refresher](refresher/) instead.

| In the [`stata`](stata/) folder | In the [`r`](r/) folder | What it is |
|---|---|---|
| `data_cleaning_demo.do` | `data_cleaning_demo.R` | **Start here.** Goes from a messy dataset to a clean one, and explains each line |
| `data_cleaning_template.do` | `data_cleaning_template.R` | A shorter version of the same commands to copy into your own project |
| `practice_answer_key.do` | `practice_answer_key.R` | One way to clean the practice dataset. Try it yourself before you look |

The [`merge`](merge/) folder has a short example of how to [combine two datasets](#combine-two-datasets), in both programs.

The data is in the `stata` folder. R can open Stata files, so there is only one copy:

| Data | What it is |
|---|---|
| `auto_practice.dta` | The data for the demo. It is Stata's car dataset with errors added on purpose |
| `practice_dataset.dta` | A made-up dataset of people to practice on by yourself |

If you have never written a script, go through [00 Start here](../00-start-here/) first.

## How to run the demo

### In Stata

1. Open `data_cleaning_demo.do` in Stata.
2. Find the line `cd "X"` and replace the `X` with the full path to the `stata` folder on your computer.
3. Run one section at a time and read the comments on the right side as you go.

### In R

1. Open `data_cleaning_demo.R` in RStudio.
2. Find the line `setwd("X")` and replace the `X` with the full path to the `r` folder on your computer. On Windows, change every `\` in the path to `/`.
3. Run one section at a time and read the notes above each command.

It uses the tidyverse, which you installed in [Start here](../00-start-here/start-here-in-r.md). Keep the `r` and `stata` folders next to each other, since the script looks for the data in the `stata` folder. One line opens the original car dataset from Stata's website, so you need to be online.

At the end, you will have a new file called `auto_clean.dta` in Stata, or `auto_clean.csv` in R, with 74 cars. The original file will be the same as when you started.

## The order I use

The commands change with every dataset, but the steps are usually the same:

1. **Look** at the data before you change anything. Find out [what one row is](../01-organize-a-project/#know-what-one-row-is), and which column identifies it.
2. **Remove** rows that don't belong, such as duplicates and test entries.
3. **Fix** the errors that you can check against the source. If you can't check, make the value missing.
4. **Convert** numbers that are stored as text.
5. **Check** that the result is what you expect, and that no ID appears twice.
6. **Save** it as a new file, and never write over the original.

## Try it yourself

`practice_dataset.dta` has the same people as the spreadsheet in [00 Start here](../00-start-here/). You already found the two salaries and the four exact copies, but there are more problems left:

- One value in the age column is not an age.
- Two people are listed twice under different IDs.
- One row has almost nothing in it.
- Missing answers were typed as "NA".
- One person's age doesn't match their birthdate.

Write your own script that finds each one and fixes what can be fixed. Then compare it with the answer key.

## Combine two datasets

Your data often comes in more than one file. In the [`merge`](merge/) folder there are two:

- `households.csv` has 8 households, with the village each one lives in. One row is a household.
- `villages.csv` has 4 villages, and how far each one is from the nearest town. One row is a village.

To find out how far each household is from town, you match them by the column they share, `village_id`. This is called a **merge** in Stata, and a **join** in R. It's similar to VLOOKUP in Excel.

A merge can go wrong without giving you an error, so check it every time:

1. **Before:** Is the ID unique in the file that you're adding? If a village was listed twice, you wouldn't know which distance is right.
2. **After:** Which rows didn't match, and why? In this example, one household has a village that doesn't exist, and one village has no households.
3. **At the end:** Do you have the number of rows you expected? There were 8 households at the start, so there should be 8 at the end.

Open `merge_demo.do` or `merge_demo.R`, replace the `X` near the top with the full path to the `merge` folder, and run it one step at a time.

## Make it easy to read

Once your script works, you can make it easier for other people to follow. [How I lay out a do-file](how-i-lay-out-a-do-file.md) shows the same code before and after, and explains why I write mine the way I do. It also has a small script that lines up your comments for you.

## When you want a harder one

The [data cleaning refresher](refresher/) uses a much messier dataset, and covers nearly every cleaning command I use in my own research.

**Next:** [03 Tables and figures](../03-tables-and-figures/)
