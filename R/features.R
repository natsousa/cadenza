#' QC a multi-day RPM stream
#'
#' Flags participant-days with insufficient wear time and computes the
#' per-participant valid-day count. A day is considered valid when
#' wear time meets the configurable threshold (default 10 hours), the
#' minimum widely adopted in actigraphy-based clinical trial endpoints.
#'
#' @param streams Tibble produced by \code{\link{simulate_rpm_cohort}}.
#' @param min_wear_hours Numeric. Minimum daily wear time.
#' @param min_valid_days Integer. Minimum valid days for inclusion.
#'
#' @return The input tibble with two added columns: \code{valid_day}
#'   (logical) and \code{include_subject} (logical).
#'
#' @export
qc_stream <- function(streams,
                      min_wear_hours = 10,
                      min_valid_days = 7) {
  streams |>
    dplyr::mutate(valid_day = .data$wear_minutes >= (min_wear_hours * 60)) |>
    dplyr::group_by(.data$subject_id) |>
    dplyr::mutate(
      include_subject = sum(.data$valid_day) >= min_valid_days
    ) |>
    dplyr::ungroup()
}

#' Extract canonical digital biomarkers
#'
#' Reduces multi-day participant-level streams to a single per-participant
#' row of canonical digital biomarkers used widely in mobility, autonomic,
#' and circadian endpoint literature.
#'
#' @param streams_qc QC'd tibble (output of \code{\link{qc_stream}}).
#'
#' @return Tibble, one row per included subject.
#'
#' @export
extract_biomarkers <- function(streams_qc) {
  streams_qc |>
    dplyr::filter(.data$include_subject, .data$valid_day) |>
    dplyr::group_by(.data$subject_id, .data$arm, .data$age, .data$sex,
                    .data$baseline_severity) |>
    dplyr::summarise(
      n_valid_days   = dplyr::n(),
      steps_med      = stats::median(.data$steps_total),
      cadence_p95    = stats::quantile(.data$cadence_peak, 0.95, names = FALSE),
      stride_cv_mean = mean(.data$stride_cv),
      hrv_rmssd_mean = mean(.data$hrv_rmssd),
      sleep_eff_mean = mean(.data$sleep_eff),
      circ_irreg     = mean(.data$circ_irreg),
      life_space     = stats::median(.data$life_space_km),
      .groups = "drop"
    )
}
