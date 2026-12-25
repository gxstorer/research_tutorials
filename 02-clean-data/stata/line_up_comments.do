********************************************************************************
****                                                                        ****
****                            Line Up Comments                            ****
****                                                                        ****
********************************************************************************

* What it does:   Moves the comments on the right side of a do-file to the same column.
* Uses:           Any do-file
* Creates:        A copy with "_lined_up" added to the name, in the same folder. The original isn't changed.
*
* It only changes spaces and tabs. It doesn't change your code, your text in quotation marks, or the data you have open.
* It also lists the comments that are too long for the right side, so you can shorten them or move them above the code.
*
* You can also run it from the Command box without changing anything below:
*     do "line_up_comments.do" "my_do_file.do"

version 15

* Settings *********************************************************************

    local       file        "X"                                                 // (Required) Full path to your do-file.
    local       column      80                                                  // (Optional) Where the comments start.
    local       widest      120                                                 // (Optional) List lines past this.
    local       tab         4                                                   // (Optional) Spaces in each tab.

    if          `"`1'"' != ""           local file `"`1'"'

* Check the file ***************************************************************

    capture     confirm file `"`file'"'
    if _rc {
        display as error `"Stata can't find this file: `file'"'
        display as error "Replace the X under Settings with the full path to your do-file."
        exit 601
    }

    if substr(`"`file'"', -3, 3) != ".do" {
        display as error "This only works on files that end in .do"
        exit 198
    }

    local       new_file = substr(`"`file'"', 1, strlen(`"`file'"') - 3) + "_lined_up.do"

* The functions that do the work ***********************************************

* Remove old copies first, so that you can run this more than once.
foreach function in luc_read luc_width luc_untab luc_find luc_list luc_run {
    capture mata: mata drop `function'()
}

mata:

// Open a file as one long piece of text.
string scalar luc_read(string scalar file)
{
    real scalar     fh
    string matrix   piece
    string scalar   text

    text = ""
    fh   = fopen(file, "r")
    while ((piece = fread(fh, 65536)) != J(0, 0, "")) text = text + piece
    fclose(fh)
    return(text)
}

// How wide a line looks on the screen, counting each tab up to its next stop.
real scalar luc_width(string scalar line, real scalar tab)
{
    real scalar     p, width
    string scalar   rest

    rest  = line
    width = 0
    while ((p = strpos(rest, char(9))) > 0) {
        width = width + udstrlen(substr(rest, 1, p - 1))
        width = width + tab - mod(width, tab)
        rest  = substr(rest, p + 1, .)
    }
    return(width + udstrlen(rest))
}

// Change tabs to spaces, except between the first and last quotation mark.
string scalar luc_untab(string scalar line, real scalar tab, real scalar keep_quotes)
{
    real scalar     i, first, last
    string scalar   c, out

    first = strpos(line, char(34))
    last  = strrpos(line, char(34))
    if (first == 0 | keep_quotes == 0) {
        first = strlen(line) + 1
        last  = 0
    }

    out = ""
    for (i = 1; i <= strlen(line); i++) {
        c = substr(line, i, 1)
        if (c == char(9) & (i < first | i > last)) {
            out = out + (tab - mod(luc_width(out, tab), tab)) * " "
        }
        else out = out + c
    }
    return(out)
}

// Find where the comment starts. 0 means there isn't one, and -1 means it isn't clear.
real scalar luc_find(string scalar line)
{
    real scalar     i, quotes, inside, depth
    string scalar   c, before

    if (substr(strltrim(subinstr(line, char(9), " ")), 1, 1) == "*") return(0)

    quotes = inside = depth = 0
    for (i = 1; i <= strlen(line); i++) {
        c = substr(line, i, 1)

        if (c == char(34)) {
            quotes = !quotes
            if (i > 1) {
                if (substr(line, i - 1, 1) == char(96)) inside = inside + 1
            }
            if (substr(line, i + 1, 1) == char(39) & inside > 0) inside = inside - 1
        }
        if (c == "(") depth = depth + 1
        if (c == ")") depth = depth - 1

        if (substr(line, i, 2) == "//") {
            before = (i == 1 ? " " : substr(line, i - 1, 1))
            if (before == " " | before == char(9)) {
                if (substr(line, i, 3) == "///") return(0)
                if (quotes | inside | depth > 0)  return(-1)
                return(i)
            }
            i = i + 1
        }
    }
    return(0)
}

// Print a list of line numbers, 15 to a row.
void luc_list(string colvector numbers)
{
    real scalar     i

    for (i = 1; i <= rows(numbers); i++) {
        printf("{res}%s  ", numbers[i])
        if (i == rows(numbers) | mod(i, 15) == 0) printf("\n")
    }
}

// Go through the file one line at a time.
void luc_run(string scalar file, string scalar new_file, real scalar column, real scalar widest, real scalar tab)
{
    string scalar   text, rest, line, ending, code, note, out, all
    string colvector too_long, too_far, unclear
    real scalar     p, n, at, width, moved, fh

    text = luc_read(file)
    rest = text
    all  = ""
    n    = moved = 0
    too_long = too_far = unclear = J(0, 1, "")

    while (rest != "") {
        n = n + 1
        p = strpos(rest, char(10))
        if (p) {
            line = substr(rest, 1, p - 1)
            rest = substr(rest, p + 1, .)
            ending  = char(10)
        }
        else {
            line = rest
            rest = ""
            ending  = ""
        }
        if (substr(line, -1, 1) == char(13)) {
            line = substr(line, 1, strlen(line) - 1)
            ending  = char(13) + ending
        }

        if (regexm(line, "^[ ]*#delimit") | regexm(line, "^[ ]*python[ ]*:")) {
            errprintf("This doesn't work on do-files that use #delimit or Python. See line %g.\n", n)
            exit(198)
        }

        at = luc_find(line)

        if (at <= 0) {
            out = luc_untab(line, tab, 1)
            if (at < 0) unclear = unclear \ strofreal(n)
        }
        else {
            code  = luc_untab(substr(line, 1, at - 1), tab, 1)
            note  = luc_untab(substr(line, at, .), tab, 0)
            width = luc_width(code, tab)

            if (strtrim(code) == "" & width < column / 2) {
                out = code + note
            }
            else {
                code  = strrtrim(code)
                width = luc_width(code, tab)
                if (width + 2 > column) {
                    out     = code + "  " + note
                    too_far = too_far \ strofreal(n)
                }
                else out = code + (column - width) * " " + note

                if (out != line) moved = moved + 1
                if (luc_width(strrtrim(out), tab) > widest) too_long = too_long \ strofreal(n)
            }
        }
        all = all + out + ending
    }

    // Take out every space and tab, and make sure that nothing else is different.
    if (subinstr(subinstr(text, " ", ""), char(9), "") != subinstr(subinstr(all, " ", ""), char(9), "")) {
        errprintf("Something other than the spacing would have changed, so nothing was saved.\n")
        exit(9)
    }

    if (fileexists(new_file)) unlink(new_file)
    fh = fopen(new_file, "w")
    fwrite(fh, all)
    fclose(fh)

    printf("\n{txt}Saved as {res}%s\n", new_file)
    printf("{txt}Comments that moved: {res}%g\n", moved)

    printf("\n{txt}Lines wider than %g characters: {res}%g\n", widest, rows(too_long))
    if (rows(too_long)) {
        printf("{txt}Shorten the comment, or move it above the code. Line numbers:\n")
        luc_list(too_long)
    }
    if (rows(too_far)) {
        printf("\n{txt}Code that goes past column %g: {res}%g\n", column, rows(too_far))
        printf("{txt}Break the line with ///, or move the comment above the code. Line numbers:\n")
        luc_list(too_far)
    }
    if (rows(unclear)) {
        printf("\n{txt}Lines with // inside quotation marks or parentheses: {res}%g\n", rows(unclear))
        printf("{txt}These weren't moved, since they might not be comments. Line numbers:\n")
        luc_list(unclear)
    }
}

end

* Run it ***********************************************************************

    mata:       luc_run(st_local("file"), st_local("new_file"), `column', `widest', `tab')
