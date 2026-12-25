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

## Know what one row is

Before you do anything with a dataset, answer two questions:

1. **What is one row?** It could be a person, a household, a visit to the doctor, or a country in a certain year.
2. **Which column identifies it?** That is the ID. It should never be blank, and never appear twice.

Sometimes the ID is two columns together. In this table one row is a visit, not a person:

| person_id | visit | weight |
|---|---|---|
| 101 | 1 | 150 |
| 101 | 2 | 147 |
| 102 | 1 | 182 |

Person 101 is there twice, and that isn't a mistake. You need both `person_id` and `visit` to point to one row. If you didn't know that, you might delete the second row as a duplicate, or count three people instead of two.

If your data doesn't have an ID, make that the first thing your code adds. Don't type it into the original file. A plain number is best. Names don't work well, since two people can have the same name, and one name can be spelled two ways.

Write down the answers to both questions. My project template has [a page for this](https://github.com/gxstorer/project_template/blob/main/data/README.md).

## A few habits that help

- **Make changes in code, not by hand.** If you fix a number directly in a spreadsheet, there is no record of it. If you fix it in a script, anyone can see what changed and why.
- **Let your code save the output.** If a script saves a table to the `tables` folder, then rerunning the script updates the table. You don't have to copy anything.
- **Avoid names like `final_v2_REAL.docx`.** Git keeps the old versions for you, which is covered in [step 05](../05-git-and-overleaf/).
- **Avoid spaces in file names.** Use `survey_data` instead of `survey data`, since spaces can cause problems in code.

## Keep people's information private

If your data is about real people, don't put it in a public GitHub repository. This includes names, addresses, phone numbers, GPS locations, grades, and any file that links an ID number back to a name.

The easiest way to protect names is to stop using them as early as you can. You rarely need them for the analysis, so split the data into two files:

| File | What's in it | Where it goes |
|---|---|---|
| The key | ID number, name, phone number, address | Somewhere secure, away from the project. Only the people who need it can open it |
| The data | ID number and everything else | Your project folder |

1. **Give each person an ID number that means nothing.** Don't use their birthdate, initials, or student number.
2. **Save the key by itself,** in a place that your ethics review (IRB) allows.
3. **Remove the names from the data,** and only work with that version. If the file you received has names in it, the untouched original belongs with the key, and the version without names goes in `original_data`.

Removing names isn't always enough. If only one person in a small village is a 62-year-old teacher, then the village, age, and job are the same as a name. Look for columns that could point to one person when you put them together, and remove or group them, such as an age range instead of a birthdate.

Deleting a file later does not fix the problem, because Git keeps the old version in its history. Before you upload anything, check what your consent form or IRB allows.

## Back up the original data

You can recreate everything except the original data, so that is what you need to protect. A common rule is **3-2-1**:

- **3** copies of the data
- on **2** different kinds of storage, such as your computer and an external drive
- with **1** of them somewhere else, in case of a fire or theft

A synced folder, such as OneDrive or Dropbox, only counts as one copy. If you delete a file on your computer, it gets deleted there too. GitHub doesn't count if you keep your data off of it, which you should if it's private.

If the data is about people, every copy needs to be somewhere that your IRB allows, and that includes the external drive. Then try opening one of the backups, since you don't want to find out that it doesn't work on the day you need it.

**Next:** [02 Clean data](../02-clean-data/)
