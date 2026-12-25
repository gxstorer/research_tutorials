********************************************************************************
*
*   Merge demo: combine two datasets
*
*   households.csv has 8 households. One row is a household.
*   villages.csv has 4 villages. One row is a village.
*   The goal is to add the distance to town to every household.
*
*   The data is made up. Open both files in Excel first to see what they look like.
*
********************************************************************************

clear

* Replace the X with the full path to the folder that holds this do-file.

cd "X"


* 1. Get the villages ready ****************************************************

* Stata can only merge with a Stata file, so open the villages and save them as one.
* "isid" gives an error if a village is listed twice. If it is, stop and fix that first.

import delimited "villages.csv", clear
isid village_id
list
save "villages.dta", replace


* 2. Open the households *******************************************************

import delimited "households.csv", clear
isid household_id
list


* 3. Merge *********************************************************************

* "m:1" means many to one: many households can be in one village.
* If you were adding something with one row for each household, it would be 1:1.
* Don't use m:m. It runs without an error, but it matches the rows in each village by the order they're in.

merge m:1 village_id using "villages.dta"

* Stata adds a variable called _merge that tells you what happened to each row:
*   1 = only in the data you had open (a household without a village)
*   2 = only in the file you added (a village without any households)
*   3 = matched

tabulate _merge
list household_id village_id village _merge if _merge != 3

* Household 107 is in village 33, which doesn't exist. My guess is that someone typed 3 twice.
* Lakeside is a real village, but nobody there was in the survey. That isn't a mistake.


* 4. Fix it, and merge again ***************************************************

* As always, check the source before you change anything. Let's say the paper form says village 3.
* Start over from the original file, so that the fix comes before the merge.

import delimited "households.csv", clear
replace village_id = 3 if household_id == 107                   // Was 33. The paper form says 3.

merge m:1 village_id using "villages.dta"

* Now every household should have a village. If one doesn't, this line gives an error.

assert _merge != 1

* Remove the village without any households, since one row should be a household.

drop if _merge == 2
drop _merge


* 5. Check and save ************************************************************

* There were 8 households at the start, so there should be 8 now.

assert _N == 8
isid household_id
list

save "households_with_distance.dta", replace
