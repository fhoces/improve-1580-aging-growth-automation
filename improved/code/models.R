# The variables and the eight columns of Table 1, for one panel.
INSTRUMENTS <- paste0("birthrate", c("1960_1965", "1965_1970", "1970_1975", "1975_1980", "1980_1985", "1985_1990"))

# start: first year of the panel. measure: "50" (ratio of old to young) or "ave" (average age above 20).
make_variables <- function(d, start, measure, precision = single) {
  y <- function(name, year) d[[paste0(name, year)]]
  g <- precision
  gdp_end <- g(log(y("rgdpna", 2014) / y("pop", 2014))); gdp_start <- g(log(y("rgdpna", start) / y("pop", start)))
  age <- function(year) d[[paste0("dependency_", measure, "_y", year)]]
  data.frame(country = d$cname_ifr, region = d$region, oecd = !is.na(d$sample_oecd) & d$sample_oecd == 1,
             change_gdp = g(gdp_end - gdp_start), aging = g(age(2015) - age(start)), initial_gdp = gdp_start,
             log_pop = g(log(y("pop", start))), initial_age = g(age(start)), d[INSTRUMENTS])
}

region_dummies <- function(v) {
  r <- sort(unique(v$region))[-1]
  m <- sapply(r, function(x) as.numeric(v$region == x)); colnames(m) <- paste0("region_", r); m
}

column <- function(v, j, ...) {
  if (j >= 6) v <- v[v$oecd, ]
  used <- c("change_gdp", "aging", "initial_gdp", "log_pop", "initial_age", INSTRUMENTS)
  if (anyNA(v[used])) stop("blank values in the variables of column ", j)      # nothing is dropped in silence
  M <- function(...) as.matrix(v[c(...)])
  controls <- M("log_pop", "initial_age")
  switch(j,
    ols(v$change_gdp, M("aging"), ...),
    ols(v$change_gdp, M("aging", "initial_gdp"), ...),
    ols(v$change_gdp, cbind(M("aging", "initial_gdp"), controls), ...),
    ols(v$change_gdp, cbind(M("aging", "initial_gdp"), controls, region_dummies(v)), ...),
    iv(v$change_gdp, v$aging, M(INSTRUMENTS), M("initial_gdp"), cbind(controls, region_dummies(v))),
    ols(v$change_gdp, M("aging"), ...),
    ols(v$change_gdp, cbind(M("aging", "initial_gdp"), controls), ...),
    iv(v$change_gdp, v$aging, M(INSTRUMENTS), M("initial_gdp"), controls))
}

PANELS <- list(A = list(start = 1990, measure = "50"), B = list(start = 1990, measure = "ave"), C = list(start = 2000, measure = "50"))
