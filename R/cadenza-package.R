#' cadenza: Novel Digital Outcome Measures from RPM streams
#'
#' Toolkit for the Digital Biomarker (dBM) and Remote Patient Management
#' (RPM) chapter to demonstrate an end-to-end, regulatory-aware analytics
#' pipeline that turns continuous sensor data into clinically meaningful,
#' validation-ready digital outcome measures.
#'
#' @section Pipeline:
#' \enumerate{
#'   \item \code{\link{simulate_rpm_cohort}} - reference cohort with treatment
#'         arms and ground-truth disease progression.
#'   \item \code{\link{qc_stream}} - wear-time and signal QC.
#'   \item \code{\link{extract_biomarkers}} - canonical digital biomarkers.
#'   \item \code{\link{circadian_cadence_index}},
#'         \code{\link{effort_adjusted_mobility}},
#'         \code{\link{arc_recovery_slope}} - novel digital outcome measures.
#'   \item \code{\link{v3_verification}},
#'         \code{\link{v3_analytical_validation}},
#'         \code{\link{clinical_validation}} - V3 evidence package.
#' }
#'
#' @keywords internal
"_PACKAGE"
