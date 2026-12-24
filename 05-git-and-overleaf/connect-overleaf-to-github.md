# Connect Overleaf to GitHub

This is a step-by-step guide to connecting your analysis to your paper, two stages that don't naturally flow together. It uses my [project template](https://github.com/gxstorer/project_template), and focuses on how the pieces connect more than on the do-file itself.

You will need:

- A GitHub account
- [GitHub Desktop](https://desktop.github.com/)
- A paid Overleaf plan, which is required to sync with GitHub. Without one, you can still upload new versions of your files to Overleaf by hand.

The screenshots are from 2023, so some menus and files may look a little different now. Click on one to see it at full size.

## 1. Download the template

Go to the [project template](https://github.com/gxstorer/project_template), click the green **Code** button, and then click **Download ZIP**.

[![The Code menu on GitHub with the Download ZIP option](images/project_template_001.png)](images/project_template_001.png)

## 2. Create an Overleaf project

Create a new blank project in Overleaf. You could also import from GitHub or upload the .zip file, but a blank project is easier to follow.

[![Creating a new blank project in Overleaf](images/project_template_01.png)](images/project_template_01.png)

Click on the menu in the top left corner of Overleaf, and select **GitHub**.

[![The Overleaf menu with the GitHub option](images/project_template_02.png)](images/project_template_02.png)

The first time, Overleaf will ask to export the project to GitHub. This creates a new GitHub repository that is connected to your Overleaf project. You can use any name you like, just know that this will be the folder name on both GitHub and your computer.

[![Exporting an Overleaf project to a new GitHub repository](images/project_template_03.png)](images/project_template_03.png)

## 3. Copy the project to your computer

Open GitHub Desktop. Click on the **File** menu, select **Clone a repository**, and choose the repository you just created. You can change where it is saved on your computer.

[![Choosing a repository to clone in GitHub Desktop](images/project_template_04.png)](images/project_template_04.png)

In that folder, you should find the `main.tex` file that Overleaf created.

[![The new project folder with only main.tex in it](images/project_template_05.png)](images/project_template_05.png)

Replace that file with the files from the template. `main.tex` should be directly inside your project folder, not inside a second folder.

[![The project folder after copying in the template files](images/project_template_06.png)](images/project_template_06.png)

## 4. Send the template to Overleaf

Go back to GitHub Desktop, which will list all of the files you added. Write a short description in the bottom left corner, and click **Commit to main**.

[![Committing the new files in GitHub Desktop](images/project_template_07.png)](images/project_template_07.png)

This saves the changes, but only on your computer. Click **Push origin** to send them to GitHub.

[![The Push origin button in GitHub Desktop](images/project_template_08.png)](images/project_template_08.png)

Now return to Overleaf, and select **GitHub** from the menu again. Overleaf will see that there is an update. Click **Pull GitHub changes into Overleaf**.

[![Overleaf showing new changes to pull from GitHub](images/project_template_09.png)](images/project_template_09.png)

Your Overleaf project now has all of the template files, and you can compile the paper.

[![The template files in Overleaf](images/project_template_10.png)](images/project_template_10.png)

[![The compiled template paper in Overleaf](images/project_template_11.png)](images/project_template_11.png)

## 5. Create tables and figures in Stata

Now you can make changes in either the analysis or the paper, and they will sync to the other side. To see how it works, start with the analysis.

In your project folder, go to `data/code` and open `00_master.do`. This file runs the others in order.

Before you run it:

1. Type `display c(username)` in Stata to see your username.
2. Under **Project Folder**, replace `username1` with your username, and `X` with the full path to your project folder.

Then run the do-file. If you're missing any packages, it stops and tells you what to install. Otherwise, it will create a few tables and graphs, and save them in `project/tables` and `project/figures`.

[![A graph created by the example do-file in Stata](images/project_template_15.png)](images/project_template_15.png)

Go back to GitHub Desktop, then commit and push the new tables and figures.

[![The new tables and figures in GitHub Desktop](images/project_template_16.png)](images/project_template_16.png)

[![Pulling the new tables and figures into Overleaf](images/project_template_17.png)](images/project_template_17.png)

The template already adds these to the paper in `project/sections/5_results.tex`. For your own results, use `\include` for a table and `\includegraphics` for a figure.

[![Adding tables and figures to the results section](images/project_template_18.png)](images/project_template_18.png)

[![The graphs in the compiled paper](images/project_template_19.png)](images/project_template_19.png)

[![The regression table in the compiled paper](images/project_template_20.png)](images/project_template_20.png)

## 6. Change a result

One of the most useful parts of this setup is that changing a result doesn't disrupt your paper. For instance, what if you decide to use `gear_ratio` as a control variable instead of `length`? Replace it in `02_analysis.do`, run `00_master.do` again, and then push the changes.

[![The regression before the change](images/project_template_21.png)](images/project_template_21.png)

[![The regression after the change](images/project_template_22.png)](images/project_template_22.png)

[![Pushing the updated table in GitHub Desktop](images/project_template_23.png)](images/project_template_23.png)

Return to Overleaf and pull the changes. The row for length is now gear ratio, and the rest of the numbers have been updated to match. Once you recompile, the paper has the new table in the same format.

[![Overleaf with the old table, showing a new change to pull](images/project_template_24.png)](images/project_template_24.png)

[![The table code in Overleaf after pulling, with a new row for gear ratio](images/project_template_25.png)](images/project_template_25.png)

[![The compiled paper with the updated table](images/project_template_26.png)](images/project_template_26.png)

## 7. Send your writing back to your computer

This also works in the other direction. Here I replaced "Introduction test" with a new sentence in Overleaf.

[![The introduction before the edit in Overleaf](images/project_template_27.png)](images/project_template_27.png)

[![The introduction after the edit in Overleaf](images/project_template_28.png)](images/project_template_28.png)

Select **GitHub** from the menu, and click **Push Overleaf changes to GitHub**.

[![The option to push Overleaf changes to GitHub](images/project_template_29.png)](images/project_template_29.png)

[![Writing a short description of the changes in Overleaf](images/project_template_30.png)](images/project_template_30.png)

Then pull the changes in GitHub Desktop, and you'll see the edit in the file on your computer.

[![The introduction file on the computer before pulling the change](images/project_template_31.png)](images/project_template_31.png)

[![The introduction file on the computer after pulling the change](images/project_template_33.png)](images/project_template_33.png)

## 8. Connect Zotero

[Zotero](https://www.zotero.org) is a free program that saves articles and their citation information from your web browser. In this image, the left side has folders, the middle has the articles, and the right side has the citation information.

[![A Zotero library with folders, articles, and citation information](images/project_template_35.png)](images/project_template_35.png)

In Overleaf, click the **upload** button below the menu, and select **From Zotero**. Choose the library, and name the file. For the format, choose **BibLaTeX**.

[![Adding a bibliography from Zotero in Overleaf](images/project_template_34.png)](images/project_template_34.png)

This adds a `.bib` file to your project. You can now cite anything that you've saved in Zotero, and your bibliography will only include the sources that you cite in the paper.

If you add more articles to Zotero later, click on the `.bib` file in Overleaf and then the **Refresh** button at the top.

[![The Refresh button for a Zotero bibliography in Overleaf](images/project_template_36.png)](images/project_template_36.png)

If any part of this is hard to follow, please let me know so I can make it better for the next person.

**Back to:** [05 Git and Overleaf](README.md)
