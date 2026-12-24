********************************************************************************
*
*   Tables and figures
*
*   This makes three tables and one graph, and saves them as files that you can
*   put in a paper. When the data changes, run it again and they all update.
*
*   Run one part at a time: highlight the lines and click the Do button.
*
********************************************************************************


* PART 1. Set up ***************************************************************

* Replace the X with the full path to the "03-tables-and-figures" folder.

cd "X"

* Stata can't make nice tables by itself, so install a free package called estout.
* You only need to do this once. Remove the two stars, run it, and put them back.

**ssc install estout

* (Optional) Graph colors that are easier to see for people who are colorblind.
* "capture" tells Stata to keep going if you don't have them.
* To get them, run: ssc install schemepack

capture set scheme cblind1

* Open the car dataset that comes with Stata, and look at it.

sysuse auto, clear
browse

* Tables use the label of a variable instead of its name, so write labels that
* you would want to see in a paper.

label variable price   "Price (USD)"
label variable mpg     "Miles per gallon"
label variable weight  "Weight (lbs.)"
label variable foreign "Foreign car"


* PART 2. Your first table: summary statistics *********************************

* First, look at the numbers in Stata.

summarize price mpg weight

* You could type these into Word, but you would have to do it again every time
* the data changes. Instead, let Stata make the table. It takes two steps.

* Step 1: "estpost" runs the command again and saves the results.
* Always start a new table with "eststo clear". Otherwise, esttab may use the
* results from an older table, and it won't give you an error.

eststo clear
estpost summarize price mpg weight

* Step 2: "esttab" turns the saved results into a table. Without a file name,
* it only shows the table on your screen, so you can check it first.
*   cells()     which numbers to show, in order
*   fmt()       how to show them: %9.1fc means 1 decimal place, with commas
*   label       use the variable labels
*   the rest    hide the parts we don't need

esttab, cells("mean(fmt(%9.1fc)) sd(fmt(%9.1fc)) min(fmt(%9.0fc)) max(fmt(%9.0fc))") ///
    label nomtitle nonumber

* The three slashes (///) mean that the command continues on the next line.

* When it looks right, add "using" and a file name to save it.
* A name that ends in .rtf makes a file that opens in Word.

esttab using "outputs/tables/table_summary.rtf", replace ///
    cells("mean(fmt(%9.1fc)) sd(fmt(%9.1fc)) min(fmt(%9.0fc)) max(fmt(%9.0fc))") ///
    collabels("Mean" "Std. dev." "Min" "Max") ///
    title("Summary statistics") ///
    label nomtitle nonumber

* Open the outputs folder, then tables, and open table_summary.rtf in Word.
* On a Mac, don't use TextEdit, since it puts every number in one long column.


* PART 3. Compare two groups ***************************************************

* "eststo" saves results under a name, so you can put several in one table.
* Here, that is one column for domestic cars and one for foreign cars.

eststo clear
eststo domestic: estpost summarize price mpg weight if foreign == 0
eststo foreign:  estpost summarize price mpg weight if foreign == 1

* The standard deviation is in parentheses below each average.
*   mtitles()   the title of each column

esttab domestic foreign using "outputs/tables/table_groups.rtf", replace ///
    cells(mean(fmt(%9.1fc)) sd(fmt(%9.1fc) par)) ///
    mtitles("Domestic" "Foreign") collabels(none) ///
    title("Domestic and foreign cars") ///
    label nonumber


* PART 4. A regression table ***************************************************

* A regression estimates how one thing changes when another thing changes.
* The variable you want to explain goes first, and the rest come after it.

* This asks: do cars with better gas mileage cost more or less?

regress price mpg

* Look at the Coefficient column. Each extra mile per gallon goes with a price
* that is about $239 lower. That seems strange, since good gas mileage is useful.
* But cars with good gas mileage are also smaller, and small cars cost less.

* This compares cars that have the same weight and are both domestic or foreign.

regress price mpg weight foreign

* Now gas mileage barely matters. The weight of the car explained most of it.

* Save both, and put them side by side.

eststo clear
eststo: regress price mpg
eststo: regress price mpg weight foreign

*   b() and se()   decimal places for the coefficients and standard errors
*   star()         how many stars to show for each p-value
*   r2             show the R-squared

esttab using "outputs/tables/table_regression.rtf", replace ///
    b(%9.1fc) se(%9.1fc) star(* .10 ** .05 *** .01) r2 ///
    mtitles("Mileage only" "With controls") ///
    title("What explains the price of a car?") ///
    label

* How to read it: the top number is the coefficient, and the standard error is
* in parentheses below it. More stars mean that it is less likely to be chance.
* The stars don't tell you if an effect is large, or if one thing caused another.


* PART 5. A graph **************************************************************

* "twoway" puts graphs on top of each other. Each set of parentheses is one layer.
* "scatter" makes a dot for each car, and "lfit" draws the line that fits best.

twoway  (scatter price weight if foreign == 0) ///
        (scatter price weight if foreign == 1) ///
        (lfit price weight, lcolor(gs8)), ///
    title("Heavier cars cost more") ///
    xtitle("Weight (lbs.)") ytitle("Price (USD)") ///
    ylabel(, format(%9.0fc)) xlabel(, format(%9.0fc)) ///
    legend(order(1 "Domestic" 2 "Foreign" 3 "Line of best fit") rows(1) position(6))

* Use .png for Word, and .pdf for LaTeX, since a .pdf never looks blurry.

graph export "outputs/figures/graph_price_weight.png", replace width(2000)
graph export "outputs/figures/graph_price_weight.pdf", replace


* PART 6. The same tables for LaTeX ********************************************

* You'll learn about LaTeX in step 04. When you're ready for it, the only changes
* are the end of the file name and the word "booktabs", which makes nicer lines.

eststo clear
estpost summarize price mpg weight

esttab using "outputs/tables/table_summary.tex", replace booktabs ///
    cells("mean(fmt(%9.1fc)) sd(fmt(%9.1fc)) min(fmt(%9.0fc)) max(fmt(%9.0fc))") ///
    collabels("Mean" "Std. dev." "Min" "Max") ///
    title("Summary statistics") ///
    label nomtitle nonumber

eststo clear
eststo domestic: estpost summarize price mpg weight if foreign == 0
eststo foreign:  estpost summarize price mpg weight if foreign == 1

esttab domestic foreign using "outputs/tables/table_groups.tex", replace booktabs ///
    cells(mean(fmt(%9.1fc)) sd(fmt(%9.1fc) par)) ///
    mtitles("Domestic" "Foreign") collabels(none) ///
    title("Domestic and foreign cars") ///
    label nonumber

eststo clear
eststo: regress price mpg
eststo: regress price mpg weight foreign

esttab using "outputs/tables/table_regression.tex", replace booktabs ///
    b(%9.1fc) se(%9.1fc) star(* .10 ** .05 *** .01) r2 ///
    mtitles("Mileage only" "With controls") ///
    title("What explains the price of a car?") ///
    label

eststo clear
