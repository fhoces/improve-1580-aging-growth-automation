# Improvement of "Secular Stagnation? The Effect of Aging on Economic Growth in the Age of Automation" (Acemoglu and Restrepo)

NBER Working Paper 23077, January 2017. Published in American Economic Review 107(5), 2017.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy. The authors posted their data
and their code, but the code needs Stata. This work translates the 24 regressions of Table 1 to R. Every number of the table agrees with
print. Everything is in `improved/`. It holds none of the authors' files.

## Where to get the original materials

- **The paper**: http://www.nber.org/papers/w23077. The journal version: https://doi.org/10.1257/aer.p20171101.
- **The authors' data and code** (public, no sign-in):
  https://economics.mit.edu/sites/default/files/inline-files/repfiles_secular_stagnation.rar, listed on
  https://economics.mit.edu/people/faculty/daron-acemoglu/data-archive. Files and checksums: `improved/inputs/SOURCES.tsv`.

## Running

Download the archive and open it with a program that reads RAR files, for example `bsdtar -xf`. Put `aging_growth_data.dta` (folder `data`)
in a folder of your own. Then, from the folder `improved/`:

```
Rscript code/run_all.R <the folder with the data file>
```

R with the package haven. It takes a few seconds. A difference from print in the two-stage columns 5 and 8 shows as a line FAIL and does not
change the exit code, so read the lines. In our run no line says FAIL. The result of every check is in `improved/out/checks.txt`.
