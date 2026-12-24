# 02 Clean data

Almost every dataset has mistakes in it: typos, duplicates, missing values, or numbers stored as text. In this step you'll find them and fix them in a do-file, which is a Stata script. That way there is a record of every change.

## Files

Everything for this step is in the [`stata`](stata/) folder. If you already know Stata but haven't used it in a while, go to the [data cleaning refresher](refresher/) instead.

| File | What it is |
|---|---|
| `data_cleaning_demo.do` | **Start here.** Goes from a messy dataset to a clean one, and explains each line |
| `auto_practice.dta` | The data for the demo. It is Stata's car dataset with errors added on purpose |
| `data_cleaning_template.do` | A shorter version of the same commands to copy into your own project |
| `practice_dataset.dta` | A made-up dataset of people to practice on by yourself |
| `practice_answer_key.do` | One way to clean the practice dataset. Try it yourself before you look |

If you have never used a do-file, go through [00 Start here](../00-start-here/) first.

## How to run the demo

1. Open `data_cleaning_demo.do` in Stata.
2. Find the line `cd "X"` and replace the `X` with the full path to the `stata` folder on your computer.
3. Run one section at a time and read the comments on the right side as you go.

At the end, you will have a new file called `auto_clean.dta` with 74 cars, and the original file will be the same as when you started.

## The order I use

The commands change with every dataset, but the steps are usually the same:

1. **Look** at the data before you change anything.
2. **Remove** rows that don't belong, such as duplicates and test entries.
3. **Fix** the errors that you can check against the source. If you can't check, make the value missing.
4. **Convert** numbers that are stored as text.
5. **Check** that the result is what you expect.
6. **Save** it as a new file, and never write over the original.

## Try it yourself

`practice_dataset.dta` has the same people as the spreadsheet in [00 Start here](../00-start-here/). You already found the two salaries and the four exact copies, but there are more problems left:

- One value in the age column is not an age.
- Two people are listed twice under different IDs.
- One row has almost nothing in it.
- Missing answers were typed as "NA".
- One person's age doesn't match their birthdate.

Write your own do-file that finds each one and fixes what can be fixed. Then compare it with `practice_answer_key.do`.

## When you want a harder one

The [data cleaning refresher](refresher/) uses a much messier dataset, and covers nearly every cleaning command I use in my own research.

**Next:** [03 Tables and figures](../03-tables-and-figures/)
