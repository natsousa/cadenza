#' Circadian Cadence Index (CCI)
#'
#' Novel digital outcome measure combining circadian regularity and peak
#' ambulatory cadence. CCI is bounded \[0, 1\]; higher = more
#' clinically favorable rhythm + capacity profile.
#'
#' \deqn{CCI = (1 - circ\_irreg) \cdot \tfrac{cadence_{p95}}{140}}
#'
#' @param bio Tibble from \code{\link{extract_biomarkers}}.
#' @return The input tibble with a \code{cci} column appended.
#' @export
circadian_cadence_index <- function(bio) {
  dplyr::mutate(bio,
                cci = pmin(1, (1 - .data$circ_irreg) * (.data$cadence_p95 / 140)))
}

#' Effort-Adjusted Mobility Score (EAMS)
#'
#' Novel mobility dOM that normalises daily step volume by gait quality
#' (lower stride coefficient of variation = higher quality) and by
#' realised life-space. Designed to be insensitive to "junk steps" common
#' in pedometer-only endpoints, a frequent criticism from regulators.
#'
#' \deqn{EAMS = \log_{10}(1 + steps_{med}) \cdot (1 - stride\_cv) \cdot \sqrt{life\_space}}
#'
#' @param bio Tibble from \code{\link{extract_biomarkers}}.
#' @return Input tibble with \code{eams} column appended.
#' @export
effort_adjusted_mobility <- function(bio) {
  dplyr::mutate(bio,
                eams = log10(1 + .data$steps_med) *
                       (1 - .data$stride_cv_mean) *
                       sqrt(pmax(0, .data$life_space)))
}

#' Autonomic Recovery Slope (ARS)
#'
#' Novel autonomic dOM: per-subject linear slope of nightly HRV (RMSSD)
#' over the monitoring window, conditioned on sleep efficiency. A
#' positive slope indicates restored autonomic tone over time; negative
#' indicates deterioration.
#'
#' @param streams_qc QC'd tibble (per-day) from \code{\link{qc_stream}}.
#' @return Tibble with one row per subject: \code{subject_id}, \code{ars}.
#' @export
arc_recovery_slope <- function(streams_qc) {
  streams_qc |>
    dplyr::filter(.data$include_subject, .data$valid_day) |>
    dplyr::group_by(.data$subject_id) |>
    dplyr::summarise(
      ars = {
        fit <- stats::lm(hrv_rmssd ~ day + sleep_eff,
                         data = dplyr::cur_data())
        unname(stats::coef(fit)["day"])
      },
      .groups = "drop"
    )
}
