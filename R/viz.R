#' Plot V3 evidence summary
#'
#' @param av Output of \code{\link{v3_analytical_validation}}.
#' @param cv Output of \code{\link{clinical_validation}}.
#' @return A \code{ggplot} object.
#' @export
plot_v3_summary <- function(av, cv) {
  d <- dplyr::left_join(av, cv, by = "dom") |>
    tidyr::pivot_longer(c("construct_validity_r",
                          "test_retest_reliability_r",
                          "cohen_d"),
                        names_to = "metric", values_to = "value")
  ggplot2::ggplot(d, ggplot2::aes(x = .data$dom,
                                  y = abs(.data$value),
                                  fill = .data$metric)) +
    ggplot2::geom_col(position = "dodge") +
    ggplot2::scale_fill_brewer(palette = "Set2") +
    ggplot2::labs(
      title = "V3 evidence package for candidate digital outcome measures",
      subtitle = "Verification / Analytical / Clinical validation - cadenza",
      x = "Candidate dOM", y = "|value|", fill = NULL
    ) +
    ggplot2::theme_minimal(base_size = 12)
}

#' Plot responder curves by arm for each dOM
#'
#' @param bio Per-subject biomarkers + dOMs (with arm).
#' @return A \code{ggplot} object.
#' @export
plot_dom_responder <- function(bio) {
  d <- bio |>
    dplyr::select("arm", "cci", "eams", "ars") |>
    tidyr::pivot_longer(-"arm", names_to = "dom", values_to = "value")
  ggplot2::ggplot(d, ggplot2::aes(x = .data$value,
                                  colour = .data$arm,
                                  fill = .data$arm)) +
    ggplot2::geom_density(alpha = 0.25) +
    ggplot2::facet_wrap(~ .data$dom, scales = "free") +
    ggplot2::labs(title = "Distribution of digital outcome measures by arm",
                  x = NULL, y = "density") +
    ggplot2::theme_minimal(base_size = 12)
}
