# 05 Git and Overleaf

By now you have code that creates tables, and a paper that uses them. In this step you connect the two.

- **GitHub** stores your project online and keeps every past version.
- **Overleaf** is where you and your coauthors write the paper.

```text
Run your do-file    →   tables and figures are saved in your project folder
Push to GitHub      →   the new versions go online
Pull into Overleaf  →   the paper updates
```

## Paper template

[`paper_template`](paper_template/) is a small paper that is already set up this way.

| File | What it is |
|---|---|
| `replace_me.tex` | The paper, with underlined text where you fill in your own |
| `replace_me.pdf` | What the finished paper looks like |
| `code/replace_me.do` | Creates the table and figure and saves them in `outputs` |
| `code/replace_me_display_only.do` | Shows the same results in Stata without saving them |
| `references/bibliography.bib` | The sources |

To run `replace_me.do`, replace the `X` in `cd "X"` with the full path to the `paper_template` folder on your computer. It uses the same packages as [step 03](../03-tables-and-figures/).

## Connect Overleaf to GitHub

My [step-by-step guide with screenshots](https://github.com/gxstorer/project_template/blob/main/project_template/Instructions/Tutorial.pdf) covers the whole process.

Syncing with GitHub requires a paid Overleaf plan. Without one, you can still upload the new tables and figures to Overleaf yourself.

**Next:** [06 Manage citations](../06-manage-citations/)
