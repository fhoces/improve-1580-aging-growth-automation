# Least squares and two-stage least squares with errors robust to heteroskedasticity, in base R.

single <- function(x) readBin(writeBin(as.numeric(x), raw(), size = 4), "numeric", n = length(x), size = 4)   # Stata's gen stores single precision

# Stata: reg y x, r      (factor n/(n-k))
ols <- function(y, X, robust = TRUE, factor = TRUE) {
  X <- cbind(X, constant = 1)
  q <- qr(X); if (q$rank < ncol(X)) stop("collinear regressors: ", paste(colnames(X), collapse = " "))
  A <- chol2inv(qr.R(q)); b <- qr.coef(q, y); e <- drop(y - X %*% b); n <- nrow(X); k <- ncol(X)
  V <- if (robust) A %*% crossprod(X * e) %*% A * (if (factor) n / (n - k) else 1) else A * sum(e^2) / (n - k)
  se <- sqrt(diag(V)); names(se) <- names(b)
  list(b = b, se = se, p = 2 * pt(-abs(b / se), n - k), n = n, k = k)
}

# Stata: ivreg2 y (d = Z) w, r partial(P)      (no small-sample factor, normal p-values)
# P and the constant are first taken out of every variable, as the option partial() does.
iv <- function(y, d, Z, w, P) {
  P <- cbind(P, constant = 1); n <- length(y); L <- ncol(Z)
  q <- qr(P); if (q$rank < ncol(P)) stop("collinear controls")
  out <- function(M) qr.resid(q, as.matrix(M))
  y <- drop(out(y)); X <- cbind(aging = drop(out(d)), out(w)); Z <- cbind(out(Z), out(w))
  if (qr(Z)$rank < ncol(Z)) stop("collinear instruments")
  k <- ncol(Z) + ncol(P)
  ZZi <- solve(crossprod(Z)); ZX <- crossprod(Z, X); Zy <- crossprod(Z, y)
  B <- solve(t(ZX) %*% ZZi %*% ZX); b <- drop(B %*% t(ZX) %*% ZZi %*% Zy)
  e <- drop(y - X %*% b); S <- crossprod(Z * e)
  se <- sqrt(diag(B %*% t(ZX) %*% ZZi %*% S %*% ZZi %*% ZX %*% B)); names(b) <- names(se) <- colnames(X)
  # First stage: F of the instruments outside the equation. Robust form = Kleibergen-Paap Wald F when one variable is instrumented.
  g <- ZZi %*% ZX[, 1]; u <- drop(X[, 1] - Z %*% g); i <- seq_len(L)
  wald <- function(V) drop(t(g[i]) %*% solve(V[i, i]) %*% g[i]) / L
  F_robust <- wald(ZZi %*% crossprod(Z * u) %*% ZZi) * (n - k) / n
  F_plain <- wald(ZZi * sum(u^2) / (n - k))
  # Hansen J: two-step GMM, weights from the residuals of two-stage least squares.
  Si <- solve(S); bg <- solve(t(ZX) %*% Si %*% ZX, t(ZX) %*% Si %*% Zy); m <- Zy - ZX %*% bg
  J <- drop(t(m) %*% Si %*% m)
  list(b = b, se = se, p = 2 * pnorm(-abs(b / se)), n = n, k = k, F_robust = F_robust, F_plain = F_plain,
       J = J, J_p = pchisq(J, ncol(Z) - ncol(X), lower.tail = FALSE))
}
