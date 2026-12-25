# Checklist: before you share your work

Go through this before you send a paper to a coauthor, a professor, or a journal. If you can't check something off, the link shows you where to learn it. You don't have to do all of it for a class paper, but the first section is worth doing every time.

## Can someone else run it?

- [ ] There is one file that runs everything in order, from the original data to the last table.
- [ ] I closed Stata or R, opened it again, and ran that file from start to finish without an error.
- [ ] Someone else only has to change the folder path in one place.
- [ ] The packages they need to install are listed.
- [ ] If anything is random, such as picking a sample, I set a seed first (`set seed` in Stata, `set.seed()` in R), so that everyone gets the same result.

My [project template](https://github.com/gxstorer/project_template) is already set up this way.

## Is the data safe?

- [ ] The original data is exactly how I received it. ([Step 01](01-organize-a-project/))
- [ ] It's backed up in more than one place. ([Step 01](01-organize-a-project/#back-up-the-original-data))
- [ ] There are no names, phone numbers, or anything else that points to a person. That includes the data, the code, the screenshots, and the names of my files. ([Step 01](01-organize-a-project/#keep-peoples-information-private))
- [ ] I looked at the list of files before I uploaded them.

## Is the data clean?

- [ ] I know what one row is, and the ID is never blank or repeated. ([Step 01](01-organize-a-project/#know-what-one-row-is))
- [ ] Every value I changed has a note that says what it was, and why I changed it. ([Step 02](02-clean-data/))
- [ ] Every row I dropped has a reason, including duplicates.
- [ ] Missing values are really missing, and not "NA", 99, or -99.
- [ ] After every merge, I know which rows didn't match and why. ([Step 02](02-clean-data/#combine-two-datasets))
- [ ] Every variable has a label or a description, with its units.

## Are the results right?

- [ ] My code creates every table and figure, and I didn't type any of the numbers by hand. ([Step 03](03-tables-and-figures/))
- [ ] The number of observations in each table is what I expect. If it changes between columns, I know why.
- [ ] The numbers in my writing match the numbers in the tables.
- [ ] Each table and figure makes sense by itself, with a title, units, and notes.

## If you want more depth

The World Bank's DIME Analytics team has a free book called [Development Research in Practice](https://worldbank.github.io/dime-data-handbook/), and [checklists for reviewing code](https://github.com/worldbank/dime-standards/tree/master/dime-coding-standards/checklists). Theirs gave me the idea for this one. They're written for large research teams, so they cover a lot more, and they're a good next step once you're comfortable with the tutorials here.

**Back to:** [all tutorials](README.md)
