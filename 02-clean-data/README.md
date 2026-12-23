# 02 Clean data

Almost every dataset has mistakes in it: typos, duplicates, missing values, or numbers stored as text. In this step you'll find them and fix them in a do-file, which is a Stata script. That way there is a record of every change.

## Files

Everything is in the [`stata`](stata/) folder.

| File | What it is |
|---|---|
| `data_cleaning_demo.do` | **Start here.** Explains how to look over a dataset, spot outliers, and remove duplicates |
| `auto_practice.dta` | The data for the demo. It is Stata's car dataset with errors added on purpose |
| `data_cleaning_template.do` | A shorter version of the same commands to copy into your own project |
| `practice_dataset.csv` and `.dta` | A made-up dataset of people to practice on by yourself |

## How to run the demo

1. Open `data_cleaning_demo.do` in Stata.
2. Find the line `cd "X"` and replace the `X` with the full path to the `stata` folder on your computer.
3. Install the two packages it uses. You only need to do this once:
   ```stata
   ssc install schemepack
   ssc install estout
   ```
4. Run one section at a time and read the comments on the right side as you go.

## Try it yourself

Open `practice_dataset.csv` and look for problems before you change anything. Does every salary look possible? Is anything missing? Then write a do-file that fixes what you found, and leave the original file alone.

**Next:** [03 Tables and figures](../03-tables-and-figures/)
