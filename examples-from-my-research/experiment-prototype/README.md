# Experiment prototype in a spreadsheet

Before we took an experiment to coffee producers in Chiapas, Mexico, I built a working version of it in Google Sheets. This let us test the game while it was still easy to change.

In the game you are a coffee farmer. Each year you have a harvest to sell and two buyers. The first buyer always pays the same price. The second buyer's price changes, and you have to decide how much to hold back for them before you know what they'll pay.

![Google Sheets version of the Coffee Harvest Game, with a row for each year and colored columns for the harvest, the two offers, and how much was sold to each buyer](experiment-prototype.jpg)

## Play it

Open the [Google Sheets version](https://docs.google.com/spreadsheets/d/1nGMtZyvtBopXmbq2ZMBXDpU2Kci7pQbSLy3U_5mMZ_k/edit), then choose **File** and **Make a copy**. The instructions are on the first tab.

`experiment_prototype.xlsx` is the same thing as an Excel file. Use it to look at the formulas, but play the game in Google Sheets, since that is what it was built for.

## What's in it

| Tab | What it does |
|---|---|
| Variable controls | The harvest sizes, prices, and order of the rounds. Change these and the whole game changes |
| Experiment Data | Every combination of harvest and price, and the choices made in each round |
| Income Potential | What a player could earn under each price |
| Experiment Simulation (1) to (4) | The four versions of the game, with 20 rounds each |
| Block Comparison | Compares the choices across the four versions |

The four versions change one thing at a time. In versions 2 and 4 the first buyer is a cooperative that you already know, and in versions 3 and 4 you also earn income from honey.

This was an early design. The final experiment had three games with 60 rounds each. You can read the results in our [paper](https://doi.org/10.1111/agec.70051), and the data and code are in the [replication package](https://github.com/spittssj/ChiapasExperimentReplication).

You'll see some `#DIV/0!` errors in the last tab. Those are rounds that nobody has played yet.
