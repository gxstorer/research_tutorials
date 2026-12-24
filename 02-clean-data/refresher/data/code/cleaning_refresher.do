clear

********************************************************************************
*
*   Data cleaning refresher
*
*   Takes a messy export of expense claims (635 rows) to a clean dataset (600 claims).
*   Everything here is built into Stata, so there is nothing to install.
*
*   To find something, search for its number, such as "8." for dates.
*
*    1. Set macros                       9. Fix categories
*    2. Import                          10. Fill in from other rows
*    3. First look                      11. Indicator variables
*    4. Rename and label                12. Duplicates
*    5. Remove rows that aren't data    13. New variables and labels
*    6. Clean up text                   14. Check and save
*    7. Fix IDs and numbers             15. Collapse, reshape, and merge
*    8. Fix dates
*
*   If you run one part at a time, always run part 1 first. Also run these together:
*     - everything from "preserve" to "restore"
*     - everything from "foreach" to its closing "}"
*     - a "local" or "ds" and the lines that use it, since Stata forgets them after each run
*
********************************************************************************


********************************************************************************
****                                                                        ****
****                             1. Set Macros                              ****
****                                                                        ****
********************************************************************************

* Set Project Folder Paths *****************************************************

    global      data_dir        "data/original_data"                                    // Source data. Never edit these files.
    global      work_dir        "data/working_data"                                     // Any data that this do-file creates
    global      xwalk_dir       "data/crosswalks"                                       // Lists that match messy names to clean ones

* Set Current Directory ********************************************************

    cd "X"                                                                              // (Required) Replace "X" with the full path to the "refresher" folder.

* With coauthors, give each person their own path, so that nobody has to edit this line:
*   if "`c(username)'" == "yourname" cd "/Users/yourname/GitHub/project"
*   if "`c(username)'" == "coauthor" cd "/Users/coauthor/GitHub/project"

* Set Variable Lists ***********************************************************

    global      date_vars       "expense_date date_submitted date_approved"
    global      cat_vars        "department office_city state category vendor payment_method"

* Global = $name, and lasts until you close Stata. Use it for paths and lists that the whole project needs.
* Local = `name', and only lasts for one run. Use it for everything else.


********************************************************************************
****                                                                        ****
****                               2. Import                                ****
****                                                                        ****
********************************************************************************

* stringcols(_all) brings in every column as text. Otherwise Stata guesses, and ZIP code 02108 becomes 2108.
* bindquote(strict) keeps a cell with a line break in it as one row.

    import delimited "$data_dir/expense_claims_dirty.csv", varnames(1) stringcols(_all) bindquote(strict) encoding("utf-8") clear

* For Excel:       import excel "$data_dir/file.xlsx", sheet("Sheet1") firstrow case(lower) allstring clear
* For Stata data:  use "$data_dir/file.dta", clear

    gen         row = _n                                                                // Save the original order, so you can always get back to it.


********************************************************************************
****                                                                        ****
****                             3. First Look                              ****
****                                                                        ****
********************************************************************************

    describe                                                                            // Variable names and types
    codebook, compact                                                                   // Number of unique values. There should only be 6 departments, not 60.
    browse

    tab         dept, missing sort                                                      // Every spelling of a category
    tab         paymentmethod, missing sort
    duplicates report claimid                                                           // How many claims are listed more than once?
    list        claimid amount if missing(real(amount)) in 1/40                         // real() turns text into a number, so this shows what isn't one.


********************************************************************************
****                                                                        ****
****                          4. Rename and Label                           ****
****                                                                        ****
********************************************************************************

    rename      (claimid employeeid employeename dept officecity) (claim_id employee_id name department office_city)
    rename      (expensedate datesubmitted dateapproved paymentmethod) (expense_date date_submitted date_approved payment_method)
    rename      approved approved_text

* Other ways to rename:  rename *_mxn *      (remove an ending)
*                        rename (a b c) q_=   (add the same beginning to several)

    label       variable    claim_id        "Claim ID"
    label       variable    employee_id     "Employee ID"
    label       variable    department      "Department"
    label       variable    office_city     "Office city"
    label       variable    expense_date    "Date of expense"
    label       variable    date_submitted  "Date submitted"
    label       variable    date_approved   "Date approved"
    label       variable    payment_method  "Payment method"
    label       variable    row             "Row in the original file"


********************************************************************************
****                                                                        ****
****                    5. Remove Rows That Aren't Data                     ****
****                                                                        ****
********************************************************************************

* Exports often have blank rows, a total at the bottom, or the header repeated in the middle.
* A real claim has a number in its ID, so look at everything that doesn't.

    list        row claim_id amount if !regexm(upper(claim_id), "CLM-?[0-9]+")

    drop if     !regexm(upper(claim_id), "CLM-?[0-9]+")                                 // 7 rows

* regexm() asks if the text matches a pattern:  ? = optional   [0-9] = any digit   + = one or more   ^ = start   $ = end


********************************************************************************
****                                                                        ****
****                            6. Clean Up Text                            ****
****                                                                        ****
********************************************************************************

* Extra spaces and hidden characters make two identical words look different to Stata, so do this before anything else.

    foreach v of varlist _all {
        capture confirm string variable `v'                                             // Skip numbers, since these are text functions.
        if _rc  continue

        quietly replace `v' = subinstr(`v', uchar(160), " ", .)                         // Non-breaking spaces, common in anything copied from the web
        quietly replace `v' = subinstr(`v', char(9),  " ", .)                           // Tabs
        quietly replace `v' = subinstr(`v', char(10), " ", .)                           // Line breaks
        quietly replace `v' = subinstr(`v', char(13), " ", .)                           // Line breaks from Windows
        quietly replace `v' = strtrim(stritrim(`v'))                                    // Double spaces, and spaces at the start or end

        quietly replace `v' = "" if inlist(`v', "NA", "N/A", "n/a", ".", "-", "missing", "NULL", "pending")
    }

* Missing is "" for text and . for numbers. missing(x) works for both.
* inlist() can only hold 9 words at a time for text, so use a second line if you need more.


********************************************************************************
****                                                                        ****
****                         7. Fix IDs and Numbers                         ****
****                                                                        ****
********************************************************************************

* Claim ID: CLM-10001 **********************************************************

    replace     claim_id = upper(claim_id)
    replace     claim_id = subinstr(claim_id, "CLM1", "CLM-1", 1)                       // Add the missing hyphen.

    assert      regexm(claim_id, "^CLM-[0-9][0-9][0-9][0-9][0-9]$")                     // Assert stops with an error if this isn't true for every row.

* Employee ID: E0001 ***********************************************************

* These are typed as E0043, e0043, E-0043, E 0043, E43, and 43. Keep only the digits, then rebuild it.

    gen         id_number = real(ustrregexra(employee_id, "[^0-9]", ""))                // [^0-9] = anything that is not a digit
    replace     employee_id = "E" + string(id_number, "%04.0f") if !missing(id_number)  // %04.0f = 4 digits, with zeros in front
    drop        id_number

* ZIP code: 02108 **************************************************************

    replace     zip = substr(zip, 1, strpos(zip, "-") - 1) if strpos(zip, "-")          // 02108-1976 to 02108
    replace     zip = string(real(zip), "%05.0f") if zip != ""                          // 2108 to 02108

* Amount ***********************************************************************

    replace     amount = subinstr(amount, "USD", "", .)
    replace     amount = subinstr(amount, "$", "", .)
    replace     amount = subinstr(amount, "O", "0", .)                                  // The letter O, typed instead of a zero
    replace     amount = strtrim(amount)

    replace     amount = subinstr(amount, ",", ".", 1) if regexm(amount, "^[0-9]+,[0-9][0-9]$")  // 285,45 to 285.45 (European decimal)
    replace     amount = subinstr(amount, ",", "", .)                                   // 1,076.76 to 1076.76. This has to come after the line above.

    replace     amount = "-" + subinstr(subinstr(amount, "(", "", 1), ")", "", 1) if regexm(amount, "^\(")  // (94.74) is how accountants write -94.74.

    list        claim_id amount if missing(real(amount)) & amount != ""                 // Check that nothing is left before you destring.
    destring    amount, replace                                                         // Avoid "force", which deletes whatever it can't read.

* Codes that mean "missing". Some programs export 9999 or -999 instead of a blank.

    tab         amount if inlist(amount, -999, -99, 0, 9999)
    replace     amount = . if inlist(amount, -999, -99, 0, 9999)                        // mvdecode amount, mv(-999 -99 0 9999) does the same.

* Outliers. Nine claims are 100 times too large, because the decimal point was lost.

    summarize   amount, detail
    graph       hbox amount
    gsort       -amount
    list        claim_id vendor amount if amount > 3000 & !missing(amount)              // Missing counts as larger than any number, so always exclude it.

    gen         amount_fixed = (amount > 10000 & !missing(amount))                      // Keep a record of which ones you changed.
    replace     amount = amount / 100 if amount_fixed == 1
    label       variable amount_fixed "Amount was divided by 100"

* Negative amounts are refunds, so leave them.


********************************************************************************
****                                                                        ****
****                              8. Fix Dates                              ****
****                                                                        ****
********************************************************************************

* Stata stores a date as the number of days since January 1, 1960. You need two things:
*   date(text, "MDY")   turns text into that number. The letters are the order of month, day, and year.
*   format x %td        shows the number as a date.
*
* These dates were typed in six different ways, so use a different order for each one.
* 2050 is only for 2-digit years. It tells Stata that "25" is 2025 and not 1925.

    foreach v of global date_vars {
        rename  `v' `v'_text
        gen     `v' = .

        replace `v' = date(`v'_text, "MDY", 2050) if strpos(`v'_text, "/")              // 01/16/2025 and 01/16/25
        replace `v' = date(`v'_text, "MDY", 2050) if regexm(`v'_text, "^[A-Z][a-z]+ ")  // January 16, 2025
        replace `v' = date(`v'_text, "DMY", 2050) if regexm(`v'_text, "-[A-Z][a-z][a-z]-")  // 16-Jan-25
        replace `v' = date(`v'_text, "YMD")       if regexm(`v'_text, "^20[0-9][0-9]-?[0-9][0-9]")  // 2025-01-16 and 20250116

        format  `v' %td
    }

* Dates that don't exist *******************************************************

* Stata makes these missing, such as 02/30/2026. Look at them, but there is no way to know the real date.

    foreach v of global date_vars {
        list    claim_id `v'_text if missing(`v') & `v'_text != ""
    }

* Typos in the year ************************************************************

* The data only covers 2025 and 2026, so 1925 and 2205 are typos. Use the year from another date in the same row.
* Look closely at any that are near January, since the dates could be in different years.

    foreach v of global date_vars {
        gen     year_`v' = year(`v') if inlist(year(`v'), 2025, 2026)
    }
    egen        good_year = rowmax(year_*)                                              // egen has functions that work across a row: rowmax, rowmean, rowtotal, rowmiss

    foreach v of global date_vars {
        list    claim_id $date_vars if !missing(`v') & missing(year_`v')
        replace `v' = mdy(month(`v'), day(`v'), good_year) if !missing(`v') & missing(year_`v')
    }
    drop        year_* good_year

* Dates in the wrong order *****************************************************

* A claim can't be approved before it was submitted, so these two were probably switched.

    list        claim_id date_submitted date_approved if date_approved < date_submitted & !missing(date_submitted)

    gen         switched = (date_approved < date_submitted & !missing(date_submitted))
    gen         temp = date_submitted
    replace     date_submitted = date_approved if switched == 1
    replace     date_approved  = temp          if switched == 1
    drop        temp switched

    assert      expense_date <= date_submitted if !missing(expense_date, date_submitted)
    assert      date_submitted <= date_approved if !missing(date_submitted, date_approved)

    drop        *_date_text date_*_text


********************************************************************************
****                                                                        ****
****                           9. Fix Categories                            ****
****                                                                        ****
********************************************************************************

* Make everything lowercase first, so there are fewer versions to fix. Then use "tab" to see what is left.

    foreach v of global cat_vars {
        replace `v' = lower(`v')
    }

* There are four ways to do this. Use the simplest one that works for each variable.

* Method 1: List each version **************************************************

* Best for a few versions. It's easy to read, and it can't change something by accident.

    tab         department, missing
    replace     department = "Finance"                  if inlist(department, "finance", "fin", "finanace", "finance dept")
    replace     department = "Human Resources"          if inlist(department, "human resources", "human resorces", "human resource", "hr", "h.r.")
    replace     department = "Information Technology"   if inlist(department, "information technology", "information technolgy", "information tech", "info tech", "it", "i.t.")
    replace     department = "Marketing"                if inlist(department, "marketing", "marketting", "mktg")
    replace     department = "Operations"               if inlist(department, "operations", "operatons", "ops")
    replace     department = "Sales"                    if inlist(department, "sales", "slaes", "sales dept")
    tab         department, missing

    tab         payment_method, missing
    replace     payment_method = "ACH Reimbursement"    if inlist(payment_method, "ach reimbursement", "ach reimb.", "ach", "direct deposit")
    replace     payment_method = "Cash"                 if inlist(payment_method, "cash", "csh")
    replace     payment_method = "Corporate Card"       if inlist(payment_method, "corporate card", "corp. card", "corp card", "company card")
    replace     payment_method = "Personal Card"        if inlist(payment_method, "personal card", "personal cc", "personal")
    tab         payment_method, missing

* Method 2: Match a pattern ****************************************************

* Shorter, but check the result with "tab", since a pattern can match more than you meant.

    tab         category, missing
    replace     category = "Airfare"                    if regexm(category, "^air|^flight")  // | = or
    replace     category = "Client Entertainment"       if regexm(category, "entertain|^client")
    replace     category = "Ground Transportation"      if regexm(category, "^ground")
    replace     category = "Lodging"                    if regexm(category, "^lod|^hotel")
    replace     category = "Meals"                      if regexm(category, "^me")
    replace     category = "Office Supplies"            if regexm(category, "^office")
    replace     category = "Software"                   if regexm(category, "^sof")
    replace     category = "Training"                   if regexm(category, "^train")
    tab         category, missing

* Method 3: Use part of the text ***********************************************

* All six cities start with a different letter, so that is all you need.

    tab         office_city, missing
    gen         letter = substr(office_city, 1, 1)                                      // substr(text, start, length)
    replace     office_city = "Austin"      if letter == "a"
    replace     office_city = "Boston"      if letter == "b"
    replace     office_city = "Denver"      if letter == "d"
    replace     office_city = "Newark"      if letter == "n"
    replace     office_city = "Portland"    if letter == "p"
    replace     office_city = "Seattle"     if letter == "s"
    drop        letter
    tab         office_city, missing

    replace     state = upper(subinstr(state, ".", "", .))                              // n.j. to NJ
    replace     state = "CO" if state == "COLORADO"
    replace     state = "MA" if state == "MASSACHUSETTS"
    replace     state = "NJ" if state == "NEW JERSEY"
    replace     state = "OR" if state == "OREGON"
    replace     state = "TX" if state == "TEXAS"
    replace     state = "WA" if state == "WASHINGTON"
    tab         state, missing

* Method 4: Merge with a crosswalk *********************************************

* There are too many versions of the vendor names to list here. Instead, make a spreadsheet with two columns, the messy
* name and the clean name, and merge it in. This step makes the list of messy names for you to fill in.

    replace     vendor = ustrregexra(vendor, ",? (inc|corp|llc)\.?$", "")               // Remove endings like ", inc." to shorten the list.

    preserve
        drop if vendor == ""
        contract vendor                                                                 // One row for each version, and how often it appears
        export  delimited "$work_dir/vendor_list.csv", replace
    restore

* I filled in the second column and saved it as vendor_crosswalk.csv. Turn it into Stata data, then merge.

    preserve
        import  delimited "$xwalk_dir/vendor_crosswalk.csv", varnames(1) stringcols(_all) bindquote(strict) encoding("utf-8") clear
        isid    vendor                                                                  // Each messy name should only be in the list once.
        save    "$work_dir/vendor_crosswalk.dta", replace
    restore

    merge       m:1 vendor using "$work_dir/vendor_crosswalk.dta"                       // m:1 = many claims match one row of the crosswalk

    tab         _merge                                                                  // 1 = only in the claims   2 = only in the crosswalk   3 = matched
    assert      vendor == "" if _merge == 1                                             // If this fails, there is a new version to add to the crosswalk.
    drop if     _merge == 2
    drop        _merge vendor
    rename      vendor_clean vendor
    label       variable vendor "Vendor"

* For a very long list, look up "matchit" on SSC. It suggests matches by how similar the spelling is, but always check them by hand.


********************************************************************************
****                                                                        ****
****                      10. Fill in From Other Rows                       ****
****                                                                        ****
********************************************************************************

* Each employee is in the data several times, so a blank or a typo in one row can be fixed using the others.

* Put names in the same order **************************************************

    replace     name = regexs(2) + " " + regexs(1) if regexm(name, "^(.+), (.+)$")      // "Larsen, Marcus" to "Marcus Larsen". Regexs(1) is the first ( ).
    replace     name = ustrregexra(name, " [A-Za-z]\. ", " ")                           // Remove middle initials.

* Find the most common spelling for each employee ******************************

    bysort employee_id: egen name_mode = mode(name) if employee_id != ""                // Missing if there is a tie
    tab         employee_id if name_mode == "" & employee_id != ""                      // Ties to fix by hand

* Two employees have an accent that was usually left out, so the most common spelling is wrong.
* This finds names with an accent by comparing them to a version without one.

    gen         name_plain = ustrto(ustrnormalize(name, "nfd"), "ascii", 2)             // José to Jose
    tab         name if name != name_plain

    replace     name_mode = "Anthony Ramírez"   if employee_id == "E0021"
    replace     name_mode = "José White"        if employee_id == "E0031"

* Use the name to find a missing ID ********************************************

* Make a list with one row per employee, then merge it in by name. Take out accents and capital letters so that they match.

    preserve
        keep if employee_id != ""
        keep    employee_id name_mode
        duplicates drop
        isid    employee_id
        gen     name_key = lower(ustrto(ustrnormalize(name_mode, "nfd"), "ascii", 2))
        rename  (employee_id name_mode) (id_found name_found)
        isid    name_key                                                                // No two employees can have the same name, or this won't work.
        save    "$work_dir/employee_list.dta", replace
    restore

    gen         name_key = lower(name_plain)
    merge       m:1 name_key using "$work_dir/employee_list.dta", keep(master match) nogenerate  // Same as dropping _merge == 2

    replace     employee_id = id_found      if employee_id == ""
    replace     name_mode   = name_found    if name_mode == ""

* Data corrections *************************************************************

* A few are missing the ID and also have a typo in the name. Fix these one at a time, using the claim ID.
* Be careful with similar names. Jon Lopez and Jonathan Hassan, or Alison St. James and Allison Tanaka, are different people.

    list        claim_id name department office_city if employee_id == ""

    replace     employee_id = "E0016" if claim_id == "CLM-10149"                        // Kaaren Andersen
    replace     employee_id = "E0029" if claim_id == "CLM-10387"                        // A. Van Der Berg
    replace     employee_id = "E0036" if claim_id == "CLM-10535"                        // Fatima McDoonald
    replace     employee_id = "E0050" if claim_id == "CLM-10585"                        // Yui Anderson

    assert      employee_id != ""

* Fill in the rest by employee *************************************************

* Each employee has one name, department, and office, so use the most common value for all of their rows.
* This also fixes rows with the wrong department or state.

    drop        name name_plain name_key name_found id_found
    rename      name_mode name

    foreach v in name department office_city state zip {
        bysort employee_id: egen `v'_mode = mode(`v')
        count if `v' != `v'_mode                                                        // How many rows will change?
        replace `v' = `v'_mode
        drop    `v'_mode
        assert  `v' != ""
    }

* If the value is right in one row and blank in the others, this is another way to do it:
*   bysort employee_id (zip): replace zip = zip[_N] if zip == ""       (blanks sort first, so the last row has a value)

* Split the name ***************************************************************

    gen         first_name = word(name, 1)
    gen         last_name  = substr(name, strpos(name, " ") + 1, .)                     // Everything after the first space, such as "De La Cruz"
    drop        name


********************************************************************************
****                                                                        ****
****                        11. Indicator Variables                         ****
****                                                                        ****
********************************************************************************

* An indicator (or dummy) variable is 1 for yes and 0 for no.

    replace     approved_text = lower(approved_text)
    tab         approved_text, missing

    gen         approved = .
    replace     approved = 1 if inlist(approved_text, "yes", "y", "true", "1", "approved")
    replace     approved = 0 if inlist(approved_text, "no", "n", "false", "0", "denied", "pending")

* Some are blank or say no, but have an approval date and the name of who approved it. Count those as approved.

    list        claim_id approved_text date_approved approver if approved != 1 & !missing(date_approved) & approver != ""

    replace     approved = 1 if approved != 1 & !missing(date_approved) & approver != ""
    replace     approved = 0 if approved == .
    drop        approved_text

* Each department has one person who approves its claims, so use the most common name.

    bysort department: egen approver_mode = mode(approver)
    replace     approver = approver_mode if approved == 1
    replace     approver = ""            if approved == 0
    drop        approver_mode


********************************************************************************
****                                                                        ****
****                             12. Duplicates                             ****
****                                                                        ****
********************************************************************************

* Do this near the end. If you look for duplicates before fixing the text, you'll miss the ones that are typed differently.

    duplicates report                                                                   // None, because "row" is different for every one
    duplicates report claim_id

    ds          row, not                                                                // List every variable except row, and save it as r(varlist).
    duplicates drop `r(varlist)', force                                                 // Exact copies

* What is left has the same claim ID, but a different amount.

    duplicates tag claim_id, gen(copies)
    sort        claim_id row
    list        row claim_id amount notes if copies > 0, sepby(claim_id)

* Most of these say "Resubmitted". I kept the original, but this is a judgment call, and the new amount could be the right one.
* In your own work, ask whoever made the data. Either way, keep a variable that shows which ones had a conflict.

    gen         amount_conflict = (copies > 0)
    label       variable amount_conflict "Another row had a different amount"

* Don't use: drop if copies > 0 & notes == "Resubmitted". Both rows of CLM-10486 say that, so you would lose the whole claim.
* Instead, sort so that the row you want is first, and keep one row for each claim.

    gen         resubmitted = (notes == "Resubmitted")
    bysort claim_id (resubmitted row): keep if _n == 1                                  // _n = position within the group, and _N = size of the group
    drop        copies resubmitted

    isid        claim_id


********************************************************************************
****                                                                        ****
****                      13. New Variables and Labels                      ****
****                                                                        ****
********************************************************************************

* Numbers from other variables

    gen         days_to_approve = date_approved - date_submitted                        // Dates are numbers, so you can subtract them.
    gen         expense_month   = mofd(expense_date)
    format      expense_month %tm

* Numbers within a group

    bysort employee_id: egen employee_total = total(amount)                             // Also mean, max, min, count, sd
    bysort employee_id (expense_date claim_id): gen claim_order = _n                    // 1st claim, 2nd claim...

* Groups from a number

    xtile       amount_quartile = amount, nquantiles(4)
    gen         amount_size = cond(missing(amount), ., cond(amount < 100, 1, cond(amount < 1000, 2, 3)))  // cond(if, then, else)

* Labels for numbers. Define the label once, then attach it to as many variables as you want.

    label       define  size_label  1 "Under $100"  2 "$100 to $999"  3 "$1,000 or more"
    label       values  amount_size size_label

    label       define  yesno       0 "No"  1 "Yes"
    label       values  approved amount_fixed amount_conflict yesno

* Text to a labeled number, for regressions and graphs. Decode does the opposite.

    encode      department, gen(department_code)
    encode      category,   gen(category_code)

    label       variable amount             "Amount (USD)"
    label       variable approved           "Claim was approved"
    label       variable days_to_approve    "Days from submitted to approved"
    label       variable expense_month      "Month of expense"
    label       variable employee_total     "Total claimed by employee"
    label       variable claim_order        "Order of claim within employee"
    label       variable amount_quartile    "Quartile of amount"
    label       variable amount_size        "Size of claim"
    label       variable first_name         "First name"
    label       variable last_name          "Last name"
    label       variable department_code    "Department"
    label       variable category_code      "Category"


********************************************************************************
****                                                                        ****
****                           14. Check and Save                           ****
****                                                                        ****
********************************************************************************

    assert      _N == 600
    isid        claim_id
    assert      inrange(year(expense_date), 2025, 2026) if !missing(expense_date)
    assert      amount < 10000 if !missing(amount)
    assert      inlist(approved, 0, 1)

    foreach v in department office_city state zip {                                     // Each employee should only have one of these.
        bysort employee_id (`v'): assert `v'[1] == `v'[_N]
    }

    misstable summarize amount $date_vars                                               // What is still missing?
    count if    vendor == ""
    count if    category == ""
    count if    payment_method == ""

* These can't be filled in, so leave them missing. The one exception is category. Every vendor here only has one category,
* so you could fill it in the same way as department. I didn't, because Costco sells more than office supplies.

    sort        claim_id
    order       claim_id employee_id first_name last_name department office_city state zip expense_date date_submitted ///
                date_approved category vendor amount payment_method approved approver notes
    compress                                                                            // Makes the file smaller without changing the data.

    save        "$work_dir/expense_claims_final.dta", replace


********************************************************************************
****                                                                        ****
****                    15. Collapse, Reshape, and Merge                    ****
****                                                                        ****
********************************************************************************

* These change what each row is, so they are saved as a separate file. The clean data stays the same.

* Collapse: from one row per claim to one row per employee and month ***********

    use         "$work_dir/expense_claims_final.dta", clear
    drop if     missing(expense_month)
    collapse    (sum) total = amount (count) claims = amount (first) department, by(employee_id expense_month)
    isid        employee_id expense_month

* Be careful with (sum). If every amount in a group is missing, the total is 0 and not missing. That is why "claims" is there too.

    list        in 1/5

* Panel data: tell Stata which variable is the person, and which is the time ***

    encode      employee_id, gen(id)
    xtset       id expense_month
    gen         last_month = L.total                                                    // L. = the month before. Missing if they had no claims that month.
    save        "$work_dir/employee_month.dta", replace

* Reshape: from long (a row for each quarter) to wide (a column for each quarter), and back 

    use         "$work_dir/expense_claims_final.dta", clear
    keep if     year(expense_date) == 2025
    gen         quarter = quarter(expense_date)
    collapse    (sum) total = amount, by(employee_id quarter)

    reshape     wide total, i(employee_id) j(quarter)                                   // i = what each row is   j = what becomes the end of each column name
    list        in 1/5
    reshape     long total, i(employee_id) j(quarter)                                   // Now every employee has all 4 quarters, even the empty ones.

* Merge: add information about each employee to every claim ********************

    use         "$work_dir/expense_claims_final.dta", clear
    collapse    (mean) employee_average = amount, by(employee_id)
    save        "$work_dir/employee_average.dta", replace

    use         "$work_dir/expense_claims_final.dta", clear
    merge       m:1 employee_id using "$work_dir/employee_average.dta"                  // 1:1, m:1, or 1:m. Avoid m:m, which almost never does what you want.
    assert      _merge == 3
    drop        _merge

* To add more rows instead of more columns, such as a new year of data:  append using "file.dta"

    use         "$work_dir/expense_claims_final.dta", clear                             // End with the clean data open.
