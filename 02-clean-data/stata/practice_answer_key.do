********************************************************************************
*
*   Answer key for practice_dataset.dta
*
*   Try it yourself first. Your do-file doesn't need to look like this one.
*   There is often more than one good answer, as long as you write down
*   what you changed and why.
*
********************************************************************************

clear

* Replace the X with the full path to the folder that holds this do-file.

cd "X"
use "practice_dataset.dta", clear

describe


* 1. Missing values typed as "NA" **********************************************

* Stata reads "NA" as a word, so change it to an empty value in every text variable.
* "foreach" repeats the same line for each variable in the list.

foreach v in name_last age city birthdate educ_level {
    replace `v' = "" if `v' == "NA"
}


* 2. Exact copies **************************************************************

duplicates report
duplicates drop

* IDs 1, 2, 4, and 5 were each entered twice. There are now 96 rows.


* 3. The same person with two different IDs ************************************

* "duplicates drop" missed these, since the rows aren't exactly the same.
* Look for people with the same name and the same birthdate.

duplicates list name_first name_last birthdate
list id name_first name_last birthdate city if name_last == "Brown" & name_first == "Olivia"
list id name_first name_last birthdate city if name_last == "Smith" & name_first == "Ryan"

* Olivia Brown is ID 40, but was entered again as ID 3, which belongs to Priya Sharma.
* Ryan Smith is both 94 and 95.

drop if id == 3 & name_first == "Olivia"
drop if id == 95

* A matching name isn't enough. There are two people named Anjali Desai,
* but they have different birthdates and cities, so keep them both.

list id name_first name_last birthdate city if name_last == "Desai"

* Now every ID should belong to one person. If not, this line gives an error.

isid id


* 4. A row with no information *************************************************

* Mira has a name, but nothing else.

list if id == 67
drop if id == 67


* 5. A birthdate in the age column *********************************************

* Age is stored as text, because one person's birthdate was typed there.

list id name_first name_last age birthdate if strlen(age) > 2

* This is one we can fix. The birthdate says 1995, and everyone else who was born
* in 1995 is 28.

list id age birthdate if strpos(birthdate, "/1995")
replace age = "28" if id == 54

* Now that every age is a number, change the variable from text to numbers.

destring age, replace


* 6. Salaries that don't look right ********************************************

summarize salary
list id name_first name_last salary if salary < 10000 | (salary > 200000 & !missing(salary))

* These are probably 48,000 and 65,000, but we can't check, so make them missing.
* "!missing" is there because Stata treats a missing number as larger than any other number.

replace salary = . if id == 23    // Was 48,000,000
replace salary = . if id == 33    // Was 65


* 7. An age that doesn't match the birthdate ***********************************

* The birthdate is text too. This turns it into a date that Stata understands.
* "MDY" means that the order is month, day, year.

generate birth_date = date(birthdate, "MDY")
format birth_date %td

* Most of the ages match the year 2023, so compare them to that.

generate age_check = 2023 - year(birth_date)
list id name_first name_last age age_check birthdate if abs(age - age_check) > 1

* Ethan White is listed as 29, but someone born in 1990 would be about 33.
* Either one could be wrong, and nothing in the data tells us which, so leave
* both and make a note of it. Not every problem can be fixed.

generate check_age = (id == 4)
label variable check_age "Age and birthdate don't match"
drop age_check


* 8. What is still missing *****************************************************

* We don't know these answers, so leave them missing.

list id name_first name_last city salary educ_level if missing(name_last, city, salary, educ_level)


* 9. Check and save ************************************************************

* There should be 93 people. We started with 100, and dropped 4 copies,
* 2 repeated people, and 1 empty row.

assert _N == 93
isid id
assert age > 17 & age < 100

sort id
save "practice_clean.dta", replace
