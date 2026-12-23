# 04 Write in LaTeX

In Word, you format the paper as you write it. In LaTeX, you write plain text with short commands, and LaTeX takes care of the page numbers, table numbers, and layout.

Each file here is a small, complete document. Within a folder, each file changes only one or two things, so you can see what each command does.

## How to use these

The easiest way is [Overleaf](https://www.overleaf.com), a free website where you can write LaTeX without installing anything.

1. Create a blank project in Overleaf.
2. Copy the text of one of these files into it and click **Recompile**.
3. Change something, recompile, and see what happens.

Some examples also need a second file. For figures, upload `simple_figure/figure1.pdf`. If you copy a beamer figure into a blank project, change `../simple_figure/figure1.pdf` to `figure1.pdf`.

## Suggested order

| Folder | Start with | What it covers |
|---|---|---|
| [`simple_text`](simple_text/) | `simple_text.tex` | The smallest possible document, then margins, sections, spacing, and footnotes |
| [`simple_title`](simple_title/) | `simple_title.tex` | Title page and coauthors |
| [`simple_abstract`](simple_abstract/) | `simple_abstract.tex` | Abstract |
| [`simple_table`](simple_table/) | `simple_table.tex` | Tables, and where they go on the page |
| [`simple_figure`](simple_figure/) | `simple_figures.tex` | Images, and where they go on the page |
| [`simple_equation`](simple_equation/) | `simple_equation.tex` | Equations, and how to refer to them |
| [`simple_TOC`](simple_TOC/) | `simple_TOC.tex` | Table of contents |
| [`simple_appendix`](simple_appendix/) | `simple_appendix.tex` | Appendix |
| [`simple_beamer`](simple_beamer/) | `simple_beamer.tex` | Presentation slides |

**Next:** [05 Git and Overleaf](../05-git-and-overleaf/)
