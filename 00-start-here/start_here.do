********************************************************************************
*
*   Start here: your first do-file
*
*   This finds and fixes the same mistakes that you found in Excel.
*
*   Lines that start with a star (*) are notes. Stata skips over them.
*   To run a step, highlight its lines and click the Do button.
*
********************************************************************************


* STEP 1. Tell Stata which folder to use ***************************************

* Replace the X with the full path to the "00-start-here" folder on your computer.
* It will look something like "/Users/yourname/Downloads/research_tutorials-main/00-start-here"

cd "X"


* STEP 2. Open the spreadsheet *************************************************

* A .csv file is a simple spreadsheet, so Stata uses "import" to open it.
* "clear" closes any other data that you had open.

import delimited "practice_dataset.csv", clear

* Look at it. This opens a window that looks a lot like Excel.

browse


* STEP 3. Find the salaries that don't look right ******************************

* The smallest, largest, and average salary.
* 4.80e+07 is how Stata writes very large numbers. It means 48,000,000.

summarize salary

* Sort from largest to smallest, and show the first three rows.
* The minus sign means largest first.

gsort -salary
list id firstname lastname salary in 1/3

* Sort from smallest to largest.

gsort salary
list id firstname lastname salary in 1/3


* STEP 4. Remove the rows that were entered twice ******************************

* This counts the rows that are exactly the same as another row.

duplicates report

* This keeps one copy of each, and tells you how many it deleted.

duplicates drop


* STEP 5. Fix the salaries *****************************************************

* These are probably 48,000 and 65,000, but we can't check, so make them missing.
* In Stata, a period means that a number is missing.

replace salary = . if id == 23    // Was 48,000,000. Probably three extra zeros.
replace salary = . if id == 33    // Was 65. Probably missing three zeros.

* Look at the average now.

summarize salary


* STEP 6. Save a clean copy ****************************************************

* Put the rows back in order, and save them as a new file.
* The original spreadsheet has not changed.

sort id
export delimited "practice_clean.csv", replace
