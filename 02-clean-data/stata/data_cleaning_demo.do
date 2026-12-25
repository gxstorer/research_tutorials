clear

* This do-file starts with a dataset that has mistakes in it, and ends with a clean copy saved as a new file.
* Run it one section at a time: highlight the lines and click the Do button.

	capture set scheme cblind1													// (Optional) Graph colors that are easier to see for people who are colorblind. To use them, first run: ssc install schemepack
																				// "capture" tells Stata to keep going if a line doesn't work, so you can skip the installation.


********************************************************************************
****                                                                        ****
****                        	 Get Data                                   ****
****                                                                        ****
********************************************************************************

	cd "X"																// (Required) // Replace "X" with the full path to the folder that holds this do-file.
	use 		"auto_practice.dta", 	clear									// This is an altered version of the locally-stored Stata dataset "auto.dta", with data entry errors added on purpose.

** Alternative dataset															// If you can't open the practice file, remove the "//" in the next line to use the following code to get the original dataset.
//	sysuse 		auto, 		clear 												// Note, this dataset doesn't have data input error examples like in the auto_practice.dta.


********************************************************************************
****                                                                        ****
****                        	 View Data                                  ****
****                                                                        ****
********************************************************************************

	describe																	// Describe just provides an overview of what the dataset is comprised of: how many variables, what format they are in, and number of observations.

	codebook, 	compact															// Codebook (compact) is a concise way to view summary statistics of all variables without taking up too much space. 
																				// This is also a good way to spot glaring issues in the data, especially outliers. Look at "price". The min/max values appear to be incorrect.
																				// The min price is 6.295, which isn't a reasonable price for a car. Likewise, the max is 145000, which is 19x the mean value.
																				
	codebook 	price															// Codebook combines summary and tabular data.
																				// You can leave variable blank, but will probably display too much data to be practical to view. Also used to spot missing values.
																				// By looking just at price, we can see if the min/max values resemble the rest of the data or are possible outliers.
																				// the 10th percentile price is 3,799, while the 90th percentile is 11,385. These appear to be outliers.

	graph 		hbox price														// To visually display the data of a single variable, this makes a boxplot. The box is the interquartile range (IQR), which is the middle half of the data.
																				// Notice how stretched out the data is? We can't see much of the box since something is well beyond the rest of the data.																																						

** List vs. Browse																// To understand more about these outliers, we need to isolate the data that we're interested in. There are two main commands regarding viewing data:
																				// "list" command will display data within the command window.
																				// "browse" command will reshape the data browser based on the criteria you set.
								
																				// If we wanted to isolate the data to only look at the following variables: make price mpg foreign, for observations that are above that 90th
																				// percentile in price within our data, we can do that both in list or browse:
	list 	make price mpg foreign 		if price > 11385
	browse 	make price mpg foreign 		if price > 11385
																				// If you're just looking at a small bit of data, the list command is probably more convenient. But if it's a large set of data, then use browse. 
																				// By selecting this data, we can see that the 145000 is a clear outlier. A quick hypothesis is that it was a data entry error with an accidental
																				// additional "0" entered.

	

** Viewing data based on missing data of a given variable.

																				// If you want to look at all the data but only look at the observations with missing data in a specified variable (or variables),
																				// it might be better to use the browse command, since you'll have the horizontal scrolling function in the browser.


	browse if missing(price)													// Notice that no variables are being specified to view, which Stata reads as "all variables."
																				// There is only one, a car named "AAAAAAAAAA". Every other variable is missing too, so it's probably a test row that someone forgot to delete.
	browse if missing(price) & missing(mpg)										// Demonstration of if you wanted multiple criteria.

** Missing values that Stata can't see.

	browse if missing(rep78)													// This shows nothing, so it looks like no repair records are missing. But that isn't true.
	tabulate rep78																// Tabulate lists every value and how often it appears. Seven of them say "NA".
																				// Someone typed the letters "NA" for "not available". Stata treats that as a word, just like any other text, and not as a missing value.
																				// That also made the whole variable text. If you look at "describe" again, rep78 is "str2", which means text (a string) up to 2 characters long.


********************************************************************************
****                                                                        ****
****                        	 Duplicates                                 ****
****                                                                        ****
********************************************************************************

	duplicates list 															// If left unspecified, will look through all variables for any duplicates.
	duplicates list price 														// This will look specifically at the price variable.
	duplicates drop														// Drops observations that are exact copies across all variables.
																				// You may see "duplicates drop mpg, force" online. That keeps only one car for each value of mpg, even though they're different cars. Here it would delete 53 of the 75 rows.
																				// If two rows have the same ID but aren't exact copies, list them, find out which one is right, and write down why you kept it.


********************************************************************************
****                                                                        ****
****                               Fix Errors                               ****
****                                                                        ****
********************************************************************************

** Remove the test row.

	drop if make == "AAAAAAAAAA"												// Use "==" to ask whether two things are equal, and "=" to change something. Text always needs quotation marks.


** Correct the prices.

																				// We found three prices that don't look right: 145000, 9.69, and 6.295. My guess is an extra zero in the first one, and a decimal point
																				// where the comma should be in the other two. But a guess isn't enough to change data, so go back to the source and check.
																				// For a survey, that might be the paper form. Here, the source is the original car dataset that comes with Stata.
	preserve																	// Preserve saves your place, so that you can open a different dataset and come back. Highlight and run these four lines together, from "preserve" to "restore".
	sysuse auto, clear															// Opens Stata's original dataset.
	list make price if inlist(make, "Audi 5000", "Audi Fox", "Cad. Eldorado")	// Inlist is a short way to write: if make == "Audi 5000" | make == "Audi Fox" | ...  ("|" means "or")
	restore																		// Restore brings back the data you were working on.

																				// The source confirms all three. Each fix gets its own line, so anyone can see what was changed.
	replace price = 14500 if make == "Cad. Eldorado"							// Was 145000. Extra zero.
	replace price = 9690 if make == "Audi 5000"									// Was 9.69. Decimal point in the wrong place.
	replace price = 6295 if make == "Audi Fox"									// Was 6.295. Decimal point in the wrong place.
																				// If you can't check the source, it's safer to make the value missing than to make up a number: replace price = . if make == "Audi Fox"

	graph hbox price															// The same graph as before. Now you can see the box.


** Turn text back into numbers.

	replace rep78 = "" if rep78 == "NA"											// For text, missing is an empty pair of quotation marks. For numbers, missing is a period.
	destring rep78, replace														// Destring turns text into numbers. It only works if everything left in the variable is a number.
																				// You may see "destring rep78, replace force" online. Be careful with "force", since it deletes anything that isn't a number without showing you what it was.
	list make rep78 if missing(rep78)											// Now Stata can see the five cars that are missing a repair record (the other two were the test row and a duplicate). We don't know what they should be, so leave them missing.


********************************************************************************
****                                                                        ****
****                         Split and Encode Text                          ****
****                                                                        ****
********************************************************************************

	split 		make, 		gen(make_)											// Split makes a new variable at every space. "Buick Century" becomes make_1 "Buick" and make_2 "Century".
	replace 	make_2 	= 	make_2 + make_3										// A few names have three words, such as "Linc. Mark V", so this puts the last two back together.
	drop 		make_3															// Drop deletes a variable.
	encode 		make_1, 	gen(brand)											// Encode gives each brand a number, but still shows you the name. Many commands need numbers.
	encode 		make_2, 	gen(model)											// The same for the model.


********************************************************************************
****                                                                        ****
****                             Check and Save                             ****
****                                                                        ****
********************************************************************************

																				// Assert checks that something is true. If it is, nothing happens. If it isn't, Stata stops with an error, so you'll know right away.
	assert _N == 74																// There should be 74 cars. We started with 78, then dropped 3 duplicates and 1 test row. "_N" is the number of rows.
	isid make																	// Is every car only listed once?
	assert price > 1000 & price < 20000											// Is every price reasonable?
	codebook, compact															// Look over everything one more time.

	save "auto_clean.dta", replace												// Always save under a new name, so that the original data never changes. "replace" writes over the last clean copy, not the original.
																				// In your own project, save this in the "working_data" folder. See 01-organize-a-project.
