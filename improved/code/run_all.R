# Runs the 24 regressions of Table 1 of Acemoglu and Restrepo (2017) on the authors' country file and checks every printed number.
# Use: Rscript code/run_all.R <inputs folder>
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Use: Rscript code/run_all.R <inputs folder>", call. = FALSE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])))
root <- dirname(here)
data_file <- file.path(args[1], "aging_growth_data.dta"); printed_file <- file.path(root, "test", "printed_table1.tsv")
for (f in c(data_file, printed_file)) if (!file.exists(f)) stop("Input missing: ", f, call. = FALSE)
if (!requireNamespace("haven", quietly = TRUE)) stop("The R package haven is needed.", call. = FALSE)
for (f in c("estimators.R", "models.R")) source(file.path(here, f))
out <- file.path(root, "out"); dir.create(out, showWarnings = FALSE)

d <- as.data.frame(haven::zap_labels(haven::read_dta(data_file)))
printed <- read.delim(printed_file, colClasses = "character")

checks <- character(0); core_failed <- 0      # core: the main number, its error, the counts and the tests that must fail
say <- function(ok, what, pair, core = FALSE) {
  if (!isTRUE(ok) && core) core_failed <<- core_failed + 1
  checks <<- c(checks, sprintf("%s  %s: %s", if (isTRUE(ok)) "PASS" else "FAIL", what, pair))
}
show <- function(x, digits) { s <- sprintf("%.*f", digits, x); if (grepl("^-0\\.?0*$", s)) sub("-", "", s) else s }
stars <- function(p) (p < .01) + (p < .05) + (p < .1)

run_table <- function(precision = single) lapply(PANELS, function(p) {
  v <- make_variables(d, p$start, p$measure, precision); lapply(1:8, function(j) column(v, j))
})
lay_out <- function(tab) do.call(rbind, lapply(names(tab), function(p) do.call(rbind, lapply(1:8, function(j) {
  r <- tab[[p]][[j]]; row <- function(item, value, s = NA) data.frame(panel = p, column = j, item = item, ours = value, our_stars = s)
  g <- "initial_gdp" %in% names(r$b)
  rbind(row("aging_coefficient", r$b[["aging"]], stars(r$p[["aging"]])), row("aging_error", r$se[["aging"]]),
        if (g) row("initial_gdp_coefficient", r$b[["initial_gdp"]], stars(r$p[["initial_gdp"]])),
        if (g) row("initial_gdp_error", r$se[["initial_gdp"]]),
        if (!is.null(r$J)) rbind(row("first_stage_F", r$F_robust), row("overid_p", r$J_p)),
        row("observations", r$n))
}))))

tab <- run_table(); res <- lay_out(tab)
printed$column <- as.integer(printed$column)
both <- merge(printed, res, by = c("panel", "column", "item"), all = TRUE, sort = FALSE)
if (anyNA(both$value) || anyNA(both$ours)) stop("a printed number has no partner in our run, or the reverse")
both <- both[order(both$panel, both$column, match(both$item, unique(res$item))), ]
both$digits <- ifelse(grepl("\\.", both$value), nchar(sub(".*\\.", "", both$value)), 0)
both$rounded <- mapply(show, both$ours, both$digits); both$agrees <- both$rounded == both$value
both$stars_agree <- ifelse(grepl("coefficient", both$item), as.integer(both$stars) == both$our_stars, NA)
w <- both[c("panel", "column", "item", "value", "ours", "agrees", "stars", "our_stars", "stars_agree")]
names(w)[4] <- "printed"; w$ours <- sprintf("%.7f", w$ours)
write.table(w, file.path(out, "table1_against_print.tsv"), sep = "\t", quote = FALSE, row.names = FALSE, na = "")

print_of <- function(p, j, i) printed$value[printed$panel == p & printed$column == j & printed$item == i]
main <- tab$A[[4]]; target <- print_of("A", 4, "aging_coefficient"); target_se <- print_of("A", 4, "aging_error")
rule <- function(b) show(b, 3) == target

say(rule(main$b[["aging"]]), "MAIN NUMBER, Table 1 panel A column 4, coefficient", sprintf("%.7f against %s printed", main$b[["aging"]], target), TRUE)
say(show(main$se[["aging"]], 3) == target_se, "main number, standard error", sprintf("%.7f against %s printed", main$se[["aging"]], target_se), TRUE)
n <- both[both$item == "observations", ]
say(all(n$agrees), "observations, all 24 columns", sprintf("%s against %s printed (columns 1 to 5, then 6 to 8)",
    paste(unique(n$ours), collapse = " and "), paste(unique(n$value), collapse = " and ")), TRUE)
for (j in c(5, 8)) for (i in c("aging_coefficient", "aging_error")) { a <- both[both$panel == "A" & both$column == j & both$item == i, ]
  say(a$agrees, sprintf("panel A column %d, %s", j, i), sprintf("%.7f against %s printed", a$ours, a$value)) }
for (i in setdiff(unique(both$item), "observations")) { a <- both[both$item == i, ]; x <- a[!a$agrees, ]
  say(!nrow(x), paste("Table 1,", i, "as printed"), paste0(sum(a$agrees), " of ", nrow(a),
      if (nrow(x)) paste0("; not: ", paste(sprintf("%s%d %.5f against %s", x$panel, x$column, x$ours, x$value), collapse = ", ")))) }
a <- both[!is.na(both$stars_agree), ]; x <- a[!a$stars_agree, ]
say(!nrow(x), "Table 1, stars at 1, 5 and 10 percent", paste0(sum(a$stars_agree), " of ", nrow(a),
    if (nrow(x)) paste0("; not: ", paste(sprintf("%s%d %s %d against %s", x$panel, x$column, x$item, x$our_stars, x$stars), collapse = ", "))))

v <- make_variables(d, 1990, "50"); g <- grepl("^Equatorial Guinea", v$country)
f <- column(v[!g, ], 4)
say(sum(g) == 1 && show(f$b[["aging"]], 3) == "0.615" && show(f$se[["aging"]], 3) == "0.290", "footnote 4, column 4 without Equatorial Guinea",
    sprintf("%.7f (%.7f), %d countries, against 0.615 (0.290) printed", f$b[["aging"]], f$se[["aging"]], f$n))

# Tests that must fail
b <- column(v, 3)$b[["aging"]]
say(!rule(b), "must fail: column 4 without the region dummies", sprintf("%.7f, %s the rule for %s", b, if (rule(b)) "passes" else "does not pass", target), TRUE)
b <- column(v, 4, robust = FALSE)$se[["aging"]]
say(show(b, 3) != target_se, "must fail: column 4 with errors that are not robust", sprintf("%.7f, printed %s", b, target_se), TRUE)
b <- column(v, 4, factor = FALSE)$se[["aging"]]
checks <- c(checks, sprintf("INFO  column 4, robust error without the factor n/(n-k): %.7f, printed %s", b, target_se))
free <- lay_out(run_table(identity))
checks <- c(checks, sprintf("INFO  variables in double in place of single precision: largest change of any number of the table %.1e", max(abs(free$ours - res$ours))))
write.table(do.call(rbind, lapply(names(tab), function(p) do.call(rbind, lapply(c(5, 8), function(j) { r <- tab[[p]][[j]]
  data.frame(panel = p, column = j, printed_F = print_of(p, j, "first_stage_F"), kleibergen_paap_F = sprintf("%.4f", r$F_robust),
             cragg_donald_F = sprintf("%.4f", r$F_plain), hansen_J = sprintf("%.4f", r$J), hansen_J_p = sprintf("%.4f", r$J_p),
             printed_p = print_of(p, j, "overid_p")) })))),
  file.path(out, "instrument_tests.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)

writeLines(checks, file.path(out, "checks.txt")); cat(checks, sep = "\n")
if (core_failed) quit(status = 1)
