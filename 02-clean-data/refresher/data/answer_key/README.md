# Answer key

Spoilers! Try cleaning the data first.

`expense_claims_clean.csv` is the clean version: 600 claims, 60 employees, 6 offices, 6 departments, 8 categories, 32 vendors, and 4 payment methods.

## What was wrong

| Column | Problems |
|---|---|
| **Rows** | 3 blank rows, 2 repeated headers, a total, and a footer from the export |
| **Duplicates** | 12 exact copies, 10 copies with different capital letters, and 6 with the same claim ID but a different amount |
| **Claim ID** | Lowercase, missing hyphens, and extra spaces |
| **Employee ID** | Five other ways of typing it, and 34 missing |
| **Name** | "Last, First" order, middle initials, missing accents, misspellings, and 14 missing |
| **Department** | Abbreviations, misspellings, 12 missing, and 9 that don't match the employee's other claims |
| **City, state, and ZIP** | Misspellings, states spelled out, 12 states in the wrong city, 84 ZIP codes missing the first zero, and ZIP+4 |
| **Dates** | Six formats, 14 typos in the year, 11 submitted and approved dates that were switched, and 8 dates that don't exist |
| **Category and vendor** | Abbreviations, misspellings, "Inc." and "Corp." added, and names from card statements such as "AMZN MKTP US" |
| **Amount** | Dollar signs, commas, "USD", European decimals, a letter O, 9 that are 100 times too large, 6 that are really codes for missing (such as 9999), and 4 zeros |
| **Approved** | 14 different ways to say yes or no, 14 blank, and 8 that say no but were approved |
| **Every column** | Spaces, tabs, non-breaking spaces, and eight different ways to say that a value is missing |

## Judgment calls

You could make a good argument for a different choice on some of these. What matters is that you write down what you did.

- **Amounts of 0, 9999, and -999** are treated as missing.
- **Negative amounts** are refunds, so they stay negative.
- **Amounts that are 100 times too large** are divided by 100.
- **Submitted and approved dates in the wrong order** are switched.
- **Two amounts for the same claim** keep the original. In your own work, you would ask which one is right.
- **Claims marked "No" with an approval date and an approver** count as approved.
- **Missing categories** are left missing. Every vendor in this dataset only has one category, so you could also fill them in.

## Different people with similar names

These are not typos, so check the employee ID before you combine anyone:

- Jon Lopez and Jonathan Hassan
- Kathryn Farouk, Katherine Garcia, and Catherine Hernandez
- Stephen Gallagher and Stephan Cohen
- Alison St. James and Allison Tanaka
- Naomi Thomson and Mary-Anne Thompson
- Luis Stewart and Nancy Stuart
- Kristin Reid and Philip Read
- Yuki Anderson and Karen Andersen
- Rahul MacDonald and Fatima McDonald
- Renée Johnson and Elizabeth Johnston
