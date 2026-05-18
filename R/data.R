#' Simulate a Remote Patient Monitoring (RPM) cohort
#'
#' Generates a synthetic but biologically plausible cohort of participants
#' wearing a multi-sensor device (tri-axial accelerometer + PPG) for a
#' decentralized clinical trial. Two arms (active vs control) and a
#' latent disease severity drive longitudinal sensor streams sampled at
#' minute-level resolution.
#'
#' @param n_subjects Integer. Participants per arm.
#' @param n_days Integer. Days of continuous monitoring per participant.
#' @param treatment_effect Numeric in \[0,1\]. Multiplicative damping of
#'   disease-driven signal degradation in the active arm.
#' @param seed Integer. RNG seed for reproducibility.
#'
#' @return A list with two tibbles: \code{subjects} (one row per
#'   participant) and \code{streams} (one row per participant-day with
#'   summarised minute-level features).
#'
#' @export
simulate_rpm_cohort <- function(n_subjects = 60,
                                n_days = 28,
                                treatment_effect = 0.55,
                                seed = 2026) {
  set.seed(seed)
  arms <- c("control", "active")
  ids  <- seq_len(2 * n_subjects)

  subjects <- tibble::tibble(
    subject_id = sprintf("S%04d", ids),
    arm        = rep(arms, each = n_subjects),
    age        = round(stats::rnorm(2 * n_subjects, 64, 9)),
    sex        = sample(c("F", "M"), 2 * n_subjects, replace = TRUE),
    baseline_severity = stats::rbeta(2 * n_subjects, 2, 5)  # 0 healthy .. 1 severe
  )

  day_grid <- tidyr::expand_grid(
    subject_id = subjects$subject_id,
    day        = seq_len(n_days)
  ) |>
    dplyr::left_join(subjects, by = "subject_id")

  # Disease progresses; active arm slows progression.
  progression <- function(sev, day, arm, te) {
    drift <- 0.004 * day
    drift <- ifelse(arm == "active", drift * (1 - te), drift)
    pmin(1, sev + drift)
  }

  streams <- day_grid |>
    dplyr::mutate(
      severity_today = progression(.data$baseline_severity, .data$day,
                                   .data$arm, treatment_effect),
      # Canonical digital biomarkers (daily summaries of minute streams).
      steps_total   = pmax(0, round(stats::rnorm(dplyr::n(),
                                                 9000 - 6500 * .data$severity_today,
                                                 1500))),
      cadence_peak  = pmax(40, stats::rnorm(dplyr::n(),
                                            115 - 35 * .data$severity_today, 8)),
      stride_cv     = pmin(0.4, pmax(0.02, stats::rnorm(dplyr::n(),
                                            0.04 + 0.18 * .data$severity_today, 0.02))),
      hrv_rmssd     = pmax(5, stats::rnorm(dplyr::n(),
                                           42 - 22 * .data$severity_today, 6)),
      sleep_eff     = pmin(1, pmax(0.4, stats::rnorm(dplyr::n(),
                                            0.90 - 0.25 * .data$severity_today, 0.05))),
      circ_irreg    = pmin(1, pmax(0, stats::rnorm(dplyr::n(),
                                            0.10 + 0.55 * .data$severity_today, 0.06))),
      life_space_km = pmax(0, stats::rnorm(dplyr::n(),
                                           6.5 - 5.2 * .data$severity_today, 1.1)),
      wear_minutes  = pmin(1440, pmax(0,
                                      round(stats::rnorm(dplyr::n(), 1320, 90))))
    )

  list(subjects = subjects, streams = streams)
}
