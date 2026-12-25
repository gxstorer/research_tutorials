# 06 Manage citations

You should not have to type a bibliography by hand. In LaTeX, you keep all of your sources in one `.bib` file. When you cite one in the paper, it is added to the bibliography in the right format, and sources you don't cite are left out.

## Files

Everything is in the [`simple_bibliography`](simple_bibliography/) folder.

| File | What it shows |
|---|---|
| `simple_bibliography.tex` | A bibliography typed by hand, for comparison |
| `simple_bibliography_bib.tex` | **Start here.** The same idea with a `.bib` file |
| `simple_bibliography_style_*.tex` | Different citation styles: APA, Science, and alphabetic |
| `simple_bibliography_sorting_*.tex` | Sorting by name first (`nyt`) or by year first (`ynt`) |
| `references.bib` | The sources that these examples use |

If you use Overleaf, upload `references.bib` to the same project.

## Where to get the `.bib` text

In Google Scholar, find the article, click **Cite**, and then click **BibTeX**. Copy that text into your `.bib` file. Always check it against the article, since the automatic version sometimes has mistakes.

**Next:** [Checklist: before you share your work](../checklist.md)
