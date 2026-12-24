# 00 Start here: from Excel to code

This page is for you if you know your way around a spreadsheet, but have never written code. You'll find a few mistakes in a small dataset using Excel, and then do the same thing with a short script. It takes about 30 minutes.

The dataset is a made-up list of 100 people, with their age, city, salary, and education. The mistakes were added on purpose.

## What you need

- **The files.** On the [main page](https://github.com/gxstorer/research_tutorials), click the green **Code** button, and then **Download ZIP**. Unzip it, and open the `00-start-here` folder.
- **Excel**, or any other spreadsheet program.
- **Stata or R**, for part 3. Both are programs for working with data, and you only need one of them:
  - **Stata** is common in economics. It isn't free, but many universities have it on campus computers or offer it to students, so ask your library or IT department first. There is also [student pricing](https://www.stata.com/order/new/edu/profplus/student-pricing/).
  - **R** is free, and it's used in many different fields.

If you aren't sure which one to use, ask what your professor or coauthors use. If you don't have anyone to ask, start with R, since it's free. The R versions cover this page and step 02 so far. Step 03 is only in Stata.

## Part 1: Find the mistakes in Excel

Open `practice_dataset.csv` in Excel. Don't save any changes to it.

**Check the salaries.** Click on any salary, go to the **Data** tab, and sort from largest to smallest.

- Samuel Garcia makes $48,000,000. The next highest salary is $90,000.
- Scroll down to the lowest salary. Christopher Anderson makes $65.
- Two people have no salary at all.

Now click on the letter at the top of the salary column, and look at the average at the bottom of the window. It is about $554,000, which is six times more than anyone makes except for Samuel. One typo did almost all of that.

**Check for people who were entered twice.** Select the ID column. On the **Home** tab, click **Conditional Formatting**, then **Highlight Cells Rules**, and then **Duplicate Values**. Sort by ID to see them together.

IDs 1 through 5 each appear twice. Four of them are exact copies. ID 3 is two different people, which is a different kind of mistake that we'll come back to in [step 02](../02-clean-data/).

## Part 2: Why not just fix it in Excel?

For 100 rows, you could. You would type over the two salaries, delete the four extra rows, and be done in a minute. The problem comes later:

- **There is no record.** In six months, you won't remember which numbers you changed or why, and neither will your coauthor.
- **You have to do it all again.** If someone sends you an updated spreadsheet, you start over by hand.
- **It's easy to make a new mistake.** If you sort one column without the others, every salary is matched to the wrong person, and it's hard to notice afterward.

A script is a list of instructions that the computer follows in order. It fixes all three problems, because the instructions are the record, and you can run them again whenever you want.

You already know most of the ideas. These are the same steps in all three programs:

| In Excel | In Stata | In R |
|---|---|---|
| Open a file | `import delimited "practice_dataset.csv", clear` | `people <- read_csv("practice_dataset.csv")` |
| Scroll through the sheet | `browse` | `View(people)` |
| Look at the average, smallest, and largest | `summarize salary` | `summary(people$salary)` |
| Sort largest to smallest | `gsort -salary` | `arrange(people, desc(salary))` |
| Filter to only show Miami | `browse if city == "Miami"` | `filter(people, City == "Miami")` |
| Remove Duplicates | `duplicates drop` | `distinct(people)` |
| Type a new number in a cell | `replace salary = 48000 if id == 23` | `mutate(people, salary = if_else(id == 23, 48000, salary))` |
| Save As | `export delimited "practice_clean.csv", replace` | `write_csv(people, "practice_clean.csv")` |

## Part 3: Your first script

**If you're using R, go to [Your first R script](start-here-in-r.md).** The rest of this part is for Stata.

A script in Stata is called a **do-file**. I already wrote this one, so you only need to change one line.

**1. Open it.** Open Stata, type `doedit` in the Command box at the bottom, and press Enter. This opens a second window called the Do-file Editor. In that window, go to **File**, then **Open**, and choose `start_here.do`. This is where you write instructions, and the main Stata window is where you see what happened.

**2. Tell Stata where your files are.** Find this line near the top:

```stata
cd "X"
```

Replace the `X` with the full path to your `00-start-here` folder. A path is the address of a folder on your computer. To copy it:

- **Mac:** Right-click the folder in Finder, hold down the **Option** key, and click **Copy as Pathname**.
- **Windows:** Hold down **Shift**, right-click the folder, and click **Copy as path**. This also copies the quotation marks, so make sure you only end up with one pair.

**3. Run it one step at a time.** Highlight the lines in Step 1, and click the **Do** button at the top of the Do-file Editor. Then go on to Step 2, and read the notes as you go.

**4. Check your results.** You should see:

| Step | What Stata shows |
|---|---|
| 2 | `(8 vars, 100 obs)`, which means 8 columns and 100 rows |
| 3 | An average salary of 554,214.9 |
| 4 | `(4 observations deleted)` |
| 5 | An average salary of 66,065.22 |
| 6 | A new file in your folder called `practice_clean.csv` |

Open `practice_clean.csv` in Excel. It has 96 rows of people instead of 100, and the original file is exactly how you left it.

**5. Run the whole thing again.** This time don't highlight anything, and click **Do**. The entire cleaning process takes about a second, and you'll get the same answer every time.

## If something goes wrong

Errors are in red, and they happen to everyone. Stata stops at the first problem, so fix that one before you worry about anything else.

| Error | What it usually means |
|---|---|
| `unable to change to ...` | The path in `cd` isn't right. Copy it again, and check that it has one pair of quotation marks. |
| `file practice_dataset.csv not found` | Stata is looking in the wrong folder. Run the `cd` line first. |
| `variable ... not found` | A name is misspelled. Capital letters matter, so `Salary` and `salary` are different. |
| `command ... is unrecognized` | The command is misspelled, or you only highlighted part of a line. |

If you want to know what a command does, type `help` and its name in the main window, such as `help summarize`.

## What about the two salaries?

You may have wanted to change them to $48,000 and $65,000. That is my guess too, but it's still a guess. If this was your own survey, you would go back to the original answers and check. If you can't check, make the value missing and write down why.

There are more mistakes in this dataset. You'll find the rest in step 02.

**Next:** [01 Organize a project](../01-organize-a-project/)
