# Improvement report: aging and economic growth across countries, in R

| | |
|---|---|
| Study | Secular Stagnation? The Effect of Aging on Economic Growth in the Age of Automation |
| Authors | Daron Acemoglu and Pascual Restrepo, 2017 |
| Version used | NBER Working Paper 23077, January 2017, http://www.nber.org/papers/w23077. Published in American Economic Review 107(5), 174-179, https://doi.org/10.1257/aer.p20171101 |
| Census score before | 3 of 6: code and data are public, and the code needs Stata, a licensed program |
| Census score after | 5 of 6: the main result runs again with free software from the authors' processed data; marks "our translation; the authors' processed data" |
| Date | 24 December 2026 |
| Done by | Claude Opus 5.6 (claude-opus-5-6), under the census project's improvement protocol |
| Cost | 2.33 dollars at API list prices: 1.32 for the searches, the code and its checks and 1.01 for the second check and this repository |

## 1. Summary

The authors published their country file and their Stata code, but the code runs only with a Stata licence. This improvement translates the 24 regressions of Table 1 to R and runs them on the authors' file. The main result, 0.773 with a standard error of 0.322 (Table 1, panel A, column 4), comes out as 0.7734 with 0.3222, and every other number of the table also agrees with print.

## 2. What the authors published

- An archive with the replication files, on the first author's data page at MIT (https://economics.mit.edu/people/faculty/daron-acemoglu/data-archive), fetched on 22 December 2026. It holds one Stata program and one data file with 169 countries. It holds no log and no file of results.
- The journal's page of the article, opened on 23 December 2026. It offers the article and the disclosure statements, and no data or code.
- Searches on 22 December 2026 on GitHub, Zenodo, Hugging Face and DataCite found no other files for this study. openICPSR and Harvard Dataverse refused the automatic search, and OSF gave an error.

## 3. What was improved

- **The estimators.** Two R functions do least squares and two-stage least squares with errors robust to heteroskedasticity. They use only base R. They replace the Stata command `regress` and the user-written command `ivreg2`, with its first-stage F and its overidentification test.
- **The variables and the models.** The growth of GDP per person, the change in the age structure, the controls and the eight columns of Table 1, for each of its three panels.
- **The printed table.** The numbers of Table 1, copied by us from the page of the working paper, for the comparison with print.

The code is in `improved/code`, the printed numbers in `improved/test`, and the results in `improved/out`.

## 4. How it was checked

The checks were run by the model that made the translation, except the last one in this list. `out/checks.txt` lists each one with its pair of numbers.

- **Rule set before the first run.** The main coefficient must round to 0.773. Result: 0.7734346. Passed.
- **Main regression.** Standard error 0.3222392 against 0.322 printed. Observations 169 against 169.
- **Two-stage least squares, panel A.** Column 5 gives 1.7025702 (0.4112873) against 1.703 (0.411). Column 8 gives 1.1858025 (0.4582994) against 1.186 (0.458).
- **All of Table 1.** All 42 coefficients, 42 standard errors, 6 first-stage F statistics, 6 overidentification p-values and 24 numbers of observations agree with print. So do the 42 marks of significance.
- **Footnote 4.** Column 4 without Equatorial Guinea gives 0.6146328 (0.2903413) against 0.615 (0.290).
- **Tests that must fail.** Column 4 without the region dummies gives 1.162. Errors that are not robust give 0.293 in place of 0.322. Neither passes.
- **Planted errors.** Five errors were put in copies of the code, one at a time: a wrong last year, a control left out, an instrument left out, a wrong factor in the errors, two regions merged. Each one gave FAIL lines. The two that touch only the two-stage columns left the exit code at 0 (section 8).
- **Clean copy.** A run from a new folder gave identical output files.
- **The copy of the printed table.** A script compared the typed numbers with the text of the working paper's page. All 96 decimal numbers agree, with their signs and stars. The same 96 numbers, without signs and stars, are in Table 1 of the journal article.
- **Second check.** Another agent (Claude Opus 5.6), which did not build the translation, first wrote its own version in Python with numpy from the authors' code and data. Column 4 gave 0.77343 (0.32224) and column 5 gave 1.70257 (0.41129). Its 24 regressions agree with ours on all 120 numbers of Table 1. It also read the 120 printed numbers again from the page by their position, with their signs, and found no difference from the typed copy.

The authors' archive holds no log, so the comparison goes only as far as the two or three printed decimals.

## 5. What it does not do

- It does not build the country file. The authors made it from the Penn World Tables and the population data of the United Nations. The code for that step is not in the archive, and the file is used here as published.
- It does not cover Table 2, the regressions with two periods for each country. Their Stata code is in the archive.
- It does not cover the figures. The archive has no data on robots, which Figure 3 needs.
- It does not cover the model of technology adoption in the last section.
- It does not judge the instruments or the other assumptions of the study.

## 6. Choices the paper does not state

The full list is in `out/choices.tsv`. The ones that matter:

- **Last year of GDP.** The paper writes 2015. The code measures growth to 2014, the last year of GDP in the file. We follow the code.
- **Instruments.** The code uses six birth rate variables, from 1960-1965 to 1985-1990. The notes to the table name 1960, 1965, ..., 1980. We follow the code.
- **First-stage F.** The paper does not say which statistic it prints. We took the robust one, the first that `ivreg2` reports with robust errors, before any run. All six agree with print.
- **Overidentification test.** The paper does not name it. We took Hansen's J, the one that `ivreg2` reports with robust errors. All six p-values agree with print.
- **Factor of the errors.** Stata multiplies the robust variance of least squares by n/(n-k), and `ivreg2` does not. We follow each command.

## 7. How to get the data

Download the archive https://economics.mit.edu/sites/default/files/inline-files/repfiles_secular_stagnation.rar (0.5 MB, no sign-in). Open it with a program that reads RAR files, for example `bsdtar -xf`. Put the file `aging_growth_data.dta`, from its folder `data`, in a folder of your own. Its sha256 value is:

- `aging_growth_data.dta`: cd2cab01af791d1db1c7207e11a4f1c31841510967ef9a4a809ae896135cdb52

This repository holds no data and no file of the authors.

## 8. How to run it

R 4.4.0 with the package haven 2.5.4 (to read the Stata file). The run takes a few seconds. From the folder `improved/`:

    Rscript code/run_all.R <folder with the data file>

The command prints the checks and writes the results to `out`. It stops with a message if the file is missing. A failed check of the main number, its standard error, the numbers of observations or the tests that must fail gives exit code 1. Any other difference from print is shown as a line FAIL, and the exit code stays 0. This holds for the coefficients and standard errors of the two-stage columns 5 and 8 too, so read the lines and not only the exit code. In our run no line says FAIL.

## 9. Files

All in `improved/`:

- `code/run_all.R`: runs everything. `code/estimators.R`: the two estimators. `code/models.R`: the variables and the eight columns.
- `test/printed_table1.tsv`: the numbers of Table 1 as printed.
- `inputs/SOURCES.tsv`: files, addresses and checksums.
- `log/frozen.txt`: what was fixed before the first run. `log/clean_copy_and_planted.txt`: the run from a new folder and the planted errors.
- `out/checks.txt`: every check with its pair of numbers. `out/table1_against_print.tsv`: our run beside the printed table.
- `out/instrument_tests.tsv`: the first-stage F and the overidentification test in the six columns that use instruments. `out/choices.tsv`: the choices.

## Note of 29 December 2026: the 10 percent match rule

On 29 December 2026 the project lead changed the census project's match rule: a re-run number matches when it is within 10 percent of the printed number and in the same direction. The condition that it also round to the printed digits was dropped, and a printed bound is compared as the printed number. The rules for a match stated in this file are those in force when it was written (within 4 percent, and in some cases rounding to the printed digits). Under the new rule the level of this study, 5 of 6, does not change.
