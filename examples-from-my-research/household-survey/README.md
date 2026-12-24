# Household survey in KoboToolbox

This is the exit survey that coffee producers in Chiapas, Mexico answered after our field experiment in the summer of 2022. We ran it on tablets in 11 village centers, and most of them were more than two hours up the mountains from the nearest town. We needed a survey that worked without internet, so I built it in [KoboToolbox](https://support.kobotoolbox.org/welcome.html), which has a free plan and uses the ODK format.

The survey is in Spanish.

## Files

| File | What it is |
|---|---|
| `participant_survey.xlsx` | The survey itself. You can upload this file to KoboToolbox |
| `survey_display/` | Ten images of how the survey looks on a screen |

The form is the one we used, with one change. I replaced the names of our enumerators (the people who asked the questions) with "Encuestador 1", "Encuestador 2", and so on.

## What the survey asks

1. The farmer and their family
2. Income
3. The farm: animals, crops, and land
4. Coffee: how much they harvested, who they sold it to, and at what price
5. Honey

The first page is for the enumerator, who enters the results of the experiment. The form then adds up what the participant earned.

## How the spreadsheet works

The file follows a standard called [XLSForm](https://xlsform.org/en/), which means that you write a survey in Excel instead of writing code. It has three sheets:

- **survey**: each row is one question, in the order it is asked
- **choices**: the answers for each multiple choice question
- **settings**: the language and how each response is named

These are the columns that matter most in the `survey` sheet:

| Column | What it does |
|---|---|
| `type` | The kind of question, such as a number (`int`) or multiple choice (`select_one`) |
| `name` | The variable name you'll see in your dataset |
| `label` | The question that people read |
| `relevant` | When to show the question |

## Only ask what applies

The `relevant` column is what makes a tablet better than paper. In `survey_display/survey_02.png` there are two questions about working for pay, and both are answered yes, so the survey asks how much they earned. If the answer was no, those questions would never appear. You can see how this is done in rows 35 and 37 of the `survey` sheet.

![Survey questions in Spanish about income from other work. Both are answered yes, and each is followed by a question about how much was earned](survey_display/survey_02.png)

## Try it yourself

1. Make a free account on [KoboToolbox](https://www.kobotoolbox.org/).
2. Create a new project and choose to upload an XLSForm.
3. Upload `participant_survey.xlsx` and open the preview.
4. Change a question in Excel, upload it again, and see what is different.

The images are from the desktop preview, so the pages look a little different on a tablet.
