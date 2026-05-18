# V3 framework (Verification, Analytical Validation, Clinical Validation)
# Reference: Goldsack et al., npj Digital Medicine (2020) - the de facto
# regulatory framework promoted by the Digital Medicine Society (DiMe)
# and increasingly cited by FDA/EMA for digital outcome qualification.

#' V3 - Verification
#'
#' Verification asks: does the sensor/algorithm faithfully measure what
#' it claims at the signal level? Here we operationalise it as the
#' fraction of participant-days that survive QC and the wear-time
#' distribution - a transparent surrogate for the lab-bench verification
#' that would be done against reference instrumentation.
#'
#' @param streams_qc QC'd tibble.
#' @return A list with summary metrics.
#' @export
v3_verification <- function(streams_qc) {
  total_days <- nrow(streams_qc)
  valid_days <- sum(streams_qc$valid_day)
  list(
    n_subject_days      = total_days,
    n_valid_days        = valid_days,
    pct_valid_days      = round(100 * valid_days / total_days, 1),
    median_wear_minutes = stats::median(streams_qc$wear_minutes),
    iqr_wear_minutes    = stats::IQR(streams_qc$wear_minutes)
  )
}

#' V3 - Analytical Validation
#'
#' Analytical validation asks: does the algorithm output (each dOM) agree
#' with an accepted reference and behave with acceptable precision? We
#' use baseline disease severity as a synthetic ground-truth construct
#' (in real studies this would be a validated clinical scale) and report
#' Pearson correlation plus test-retest reliability via split-half ICC
#' surrogate (correlation of week-1 vs week-2 dOM).
#'
#' @param bio Per-subject biomarkers + dOMs.
#' @param streams_qc QC'd per-day tibble (for split-half reliability).
#' @return Tibble of dOM x metric.
#' @export
v3_analytical_validation <- function(bio, streams_qc) {
  doms <- c("cci", "eams", "ars")
  # Test-retest: recompute dOMs on first vs second half.
  halves <- split(streams_qc, streams_qc$day <= max(streams_qc$day) / 2)
  rebuild <- function(s) {
    b <- extract_biomarkers(s)
    b <- circadian_cadence_index(b)
    b <- effort_adjusted_mobility(b)
    ars <- arc_recovery_slope(s)
    dplyr::left_join(b, ars, by = "subject_id")
  }
  h1 <- rebuild(halves[["TRUE"]])
  h2 <- rebuild(halves[["FALSE"]])
  joined <- dplyr::inner_join(h1, h2, by = "subject_id",
                              suffix = c("_h1", "_h2"))

  purrr::map_dfr(doms, function(d) {
    truth <- bio$baseline_severity
    val   <- bio[[d]]
    r_construct <- suppressWarnings(stats::cor(val, truth,
                                               use = "complete.obs"))
    r_tt        <- suppressWarnings(stats::cor(joined[[paste0(d, "_h1")]],
                                               joined[[paste0(d, "_h2")]],
                                               use = "complete.obs"))
    tibble::tibble(
      dom                       = d,
      construct_validity_r      = round(r_construct, 3),
      test_retest_reliability_r = round(r_tt, 3)
    )
  })
}

#' V3 - Clinical Validation
#'
#' Clinical validation asks: does the dOM detect a clinically meaningful
#' difference in the target population? Here: between-arm contrast at
#' end of monitoring, with effect size (Cohen's d) and a permutation
#' p-value. This is the evidence package a regulator and the broader
#' clinical community will scrutinise.
#'
#' @param bio Per-subject biomarkers + dOMs (including arm).
#' @param n_perm Number of permutations.
#' @return Tibble of dOM x clinical-validation metrics.
#' @export
clinical_validation <- function(bio, n_perm = 2000) {
  doms <- c("cci", "eams", "ars")
  purrr::map_dfr(doms, function(d) {
    x <- bio[[d]][bio$arm == "active"]
    y <- bio[[d]][bio$arm == "control"]
    delta  <- mean(x, na.rm = TRUE) - mean(y, na.rm = TRUE)
    pooled <- sqrt((stats::var(x, na.rm = TRUE) +
                    stats::var(y, na.rm = TRUE)) / 2)
    d_eff  <- delta / pooled
    pooled_vec <- c(x, y)
    perms <- replicate(n_perm, {
      s <- sample(pooled_vec)
      mean(s[seq_along(x)]) - mean(s[-seq_along(x)])
    })
    p <- mean(abs(perms) >= abs(delta))
    tibble::tibble(
      dom         = d,
      mean_active = round(mean(x, na.rm = TRUE), 3),
      mean_ctrl   = round(mean(y, na.rm = TRUE), 3),
      delta       = round(delta, 3),
      cohen_d     = round(d_eff, 3),
      perm_pvalue = round(p, 4)
    )
  })
}
