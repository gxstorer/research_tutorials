# 01 Organize a project

Good organization is mostly about one rule: **never change your original data.** Everything else in a project can be recreated from the original data and your code, but only if the original is untouched.

## The folders

This is the layout I use in my [project template](https://github.com/gxstorer/project_template):

```text
my_project/
├── main.tex              The paper
├── data/
│   ├── original_data/    Data exactly as you received it. Never edit these files.
│   ├── working_data/     Any data your code creates, such as cleaned or merged files
│   └── code/             The scripts that do the work
└── project/
    ├── sections/         Each section of the paper as its own file
    ├── tables/           Tables that your code creates
    └── figures/          Graphs that your code creates
```

## A few habits that help

- **Make changes in code, not by hand.** If you fix a number directly in a spreadsheet, there is no record of it. If you fix it in a script, anyone can see what changed and why.
- **Let your code save the output.** If a script saves a table to the `tables` folder, then rerunning the script updates the table. You don't have to copy anything.
- **Avoid names like `final_v2_REAL.docx`.** Git keeps the old versions for you, which is covered in [step 05](../05-git-and-overleaf/).
- **Avoid spaces in file names.** Use `survey_data` instead of `survey data`, since spaces can cause problems in code.

## Keep people's information private

If your data is about real people, don't put it in a public GitHub repository. This includes names, addresses, phone numbers, GPS locations, grades, and any file that links an ID number back to a name.

Deleting a file later does not fix the problem, because Git keeps the old version in its history. Before you upload anything, check what your consent form or ethics review (IRB) allows.

**Next:** [02 Clean data](../02-clean-data/)
