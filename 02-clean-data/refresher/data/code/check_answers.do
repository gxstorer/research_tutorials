clear

********************************************************************************
*
*   Compare your clean data to the answer key
*
*   Run this after cleaning_refresher.do, or after your own version of it.
*   It needs a file called expense_claims_final.dta in data/working_data, with
*   the same variable names as data/answer_key/expense_claims_clean.csv.
*   Dates and amounts should be numbers, and approved should be 0 or 1.
*
********************************************************************************

    cd "X"                                                                              // (Required) Replace "X" with the full path to the "refresher" folder.

* Get the answer key ready *****************************************************

    import delimited "data/answer_key/expense_claims_clean.csv", varnames(1) stringcols(_all) bindquote(strict) encoding("utf-8") clear

    destring    amount approved, replace
    foreach v in expense_date date_submitted date_approved {
        gen     temp = date(`v', "YMD")
        drop    `v'
        rename  temp `v'
        format  `v' %td
    }

    rename      * key_*                                                                 // Add "key_" to every name, so both versions can be side by side.
    rename      key_claim_id claim_id
    save        "data/working_data/answer_key.dta", replace

* Compare **********************************************************************

    use         "data/working_data/expense_claims_final.dta", clear
    merge       1:1 claim_id using "data/working_data/answer_key.dta"
    tab         _merge                                                                  // All 600 should be matched.

    foreach v in employee_id first_name last_name department office_city state zip expense_date date_submitted ///
                 date_approved category vendor amount payment_method approved approver notes {

        capture confirm numeric variable `v'
        if _rc  gen different = (`v' != key_`v')
        else    gen different = (abs(`v' - key_`v') > .001 & !missing(`v', key_`v')) | (missing(`v') != missing(key_`v'))

        quietly count if different == 1
        display as text "`v'" _column(20) as result r(N) as text " different"
        if r(N) > 0  list claim_id `v' key_`v' if different == 1
        drop    different
    }
