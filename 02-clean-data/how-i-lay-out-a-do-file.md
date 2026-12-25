# How I lay out a do-file

This is how I write my do-files. It isn't the only way, and Stata doesn't care about any of it. The code gives the same results if you squeeze it all together.

It matters to the people who read it, which includes you in six months. If every do-file looks the same, you know where to look. Being consistent is more important than which style you choose, so take what you like from this. If your coauthors already have a style, use theirs.

## The same code, twice

Both versions make the same variable and the same graph. Here it is without any layout:

```stata
use "$work_dir/cars_clean.dta", clear
gen good_mpg=0 if !missing(mpg)
replace good_mpg=1 if mpg>25&!missing(mpg)
label variable good_mpg "Over 25 mpg"
twoway (scatter price mpg if good_mpg==0) (scatter price mpg if good_mpg==1), legend(order(1 "25 mpg or less" 2 "Over 25 mpg")) title("Price and Mileage") xtitle("Mileage (mpg)") ytitle("Price (US dollars)")
graph export "$figure_dir/graph_good_mpg.png", as(png) replace
```

And here is how I would write it:

```stata
********************************************************************************
****                                                                        ****
****                          Price and Mileage                             ****
****                                                                        ****
********************************************************************************

* What it does:   Compares the price of cars with high and low gas mileage.
* Uses:           data/working_data/cars_clean.dta
* Creates:        project/figures/graph_good_mpg.png

    use         "$work_dir/cars_clean.dta",     clear

* Create variables *************************************************************

    gen         good_mpg = 0                if !missing(mpg)
    replace     good_mpg = 1                if mpg > 25 & !missing(mpg)         // (Manual) Choose your own cutoff.

    label       variable good_mpg           "Over 25 mpg"

* Graph ************************************************************************

    local       label       "graph_good_mpg"                                    // (Manual) Name of the file.
    local       legend      "legend(order(1 "25 mpg or less" 2 "Over 25 mpg"))"
    local       titles      "title("Price and Mileage") xtitle("Mileage (mpg)") ytitle("Price (US dollars)")"

    twoway      (scatter    price mpg       if good_mpg == 0) ///
                (scatter    price mpg       if good_mpg == 1) ///
                , `legend' `titles'

    graph       export      "$figure_dir/`label'.png",      as(png) replace
```

It's longer, but you can find what you need without reading all of it.

## What I do, and why

**I start with what the do-file does,** what data it uses, and what it creates. When you come back to a project after a few months, you can find the right file without reading the code.

**I line up the code in columns.** The command comes first, then what it works on, then any conditions, and then the comment. In the second version you can look straight down the columns, and see the value and the condition for each `good_mpg` line. Mistakes are easier to see too, because the line that's different stands out.

**I put a box around each big section,** such as Get Data or Figures, and a smaller heading on each part inside it. When you scroll through a long do-file, those are what you see first.

**I put short comments on the right.** They start at column 80 on every line, so you can read only the code or only the comments. Stata's Do-file Editor can show a thin line there, which it calls the page guide. I keep these to about 35 characters, because anything longer can get cut off on a smaller screen. If something needs a full sentence, I write it above the code instead. You'll see both in these tutorials, and some of the older do-files still have long comments on the right.

**I label the comments that need attention.** Most comments only explain something. These ones tell you if there is something to do:

| Label | What it means |
|---|---|
| `(Required)` | You have to change this before running the do-file |
| `(Manual)` | Change this for each table or graph |
| `(Optional)` | Change this only if you want to |
| `(NOTE)` | Extra information |

**I put the settings first, and the command after.** Titles and legends can make a command so long that you can't tell what it's doing. I save each one in a `local`, which is a name that holds some text, and then use the names in the command. To use a local, put it between a backtick and an apostrophe, like `` `titles' ``. Run the locals and the command together, since Stata forgets them when the lines you highlighted are done.

**I only type the name of a file once.** The local called `label` is the name of the graph. For a table, I use the same name as the reference in LaTeX, so the file and the reference always match.

**I use names that tell you what something is.** Do-files that make a figure start with `fig_`, and ones that make a table start with `table_`, so they're grouped together in the folder. Variables are lowercase with underscores, such as `total_income`. In Stata, `Income` and `income` are two different variables, so using only lowercase means one less thing to remember.

## Let a script line up the comments

Lining up comments by hand takes too long, and one small change can move them again. I use [`line_up_comments.do`](stata/line_up_comments.do) to do it for me:

1. Write your code, and put two spaces and then `//` before each comment. Don't worry about where it lands.
2. When you're done, type this in Stata's Command box, with the full path to each file:
   ```stata
   do "line_up_comments.do" "my_do_file.do"
   ```
3. It saves a copy called `my_do_file_lined_up.do`, with every comment at column 80. It also lists the comments that are too long.
4. Run the copy to make sure that it still works, and then use it in place of the original.

It only changes the spacing, and your original file stays the same. It doesn't work on do-files that use `#delimit` or Python.

## Use spaces to line things up

A tab can be a different width in every program, so columns that line up in Stata can look messy somewhere else. Spaces are always the same width, and the script above changes your tabs into spaces. I used tabs for a long time, and some of the older do-files here still have them.

## If you use R

The same ideas work in R, even though the code looks different. The R scripts in these tutorials start each section with a line like this:

```r
# Create variables -------------------------------------------------------------
```

RStudio turns any comment that ends in four or more dashes into an outline, so you can click on a section to jump to it.

## Try it

Open a do-file you already have, and only add the headings. If that makes it easier to find things, line up one section and see if you like it. You don't have to go back and fix the old ones.

My [project template](https://github.com/gxstorer/project_template) has do-files that are already laid out this way.

**Back to:** [02 Clean data](README.md)
