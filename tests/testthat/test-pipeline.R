test_that("simulate_rpm_cohort returns expected shape", {
  out <- simulate_rpm_cohort(n_subjects = 10, n_days = 14)
  expect_named(out, c("subjects", "streams"))
  expect_equal(nrow(out$subjects), 20)
  expect_equal(nrow(out$streams), 20 * 14)
  expect_true(all(c("active", "control") %in% out$subjects$arm))
})

test_that("QC + biomarker extraction propagate cleanly", {
  out <- simulate_rpm_cohort(n_subjects = 15, n_days = 14)
  qc  <- qc_stream(out$streams)
  expect_true("valid_day" %in% names(qc))
  bio <- extract_biomarkers(qc)
  expect_gt(nrow(bio), 0)
  expect_true(all(bio$n_valid_days >= 7))
})

test_that("Novel dOMs are finite and in plausible ranges", {
  out <- simulate_rpm_cohort(n_subjects = 20, n_days = 21)
  qc  <- qc_stream(out$streams)
  bio <- extract_biomarkers(qc)
  bio <- circadian_cadence_index(bio)
  bio <- effort_adjusted_mobility(bio)
  ars <- arc_recovery_slope(qc)
  expect_true(all(is.finite(bio$cci)))
  expect_true(all(bio$cci >= 0 & bio$cci <= 1))
  expect_true(all(is.finite(bio$eams)))
  expect_true(all(is.finite(ars$ars)))
})

test_that("Clinical validation shows treatment effect direction", {
  out <- simulate_rpm_cohort(n_subjects = 40, n_days = 28,
                             treatment_effect = 0.8)
  qc  <- qc_stream(out$streams)
  bio <- extract_biomarkers(qc)
  bio <- circadian_cadence_index(bio)
  bio <- effort_adjusted_mobility(bio)
  ars <- arc_recovery_slope(qc)
  bio <- dplyr::left_join(bio, ars, by = "subject_id")
  cv <- clinical_validation(bio, n_perm = 200)
  # CCI and EAMS should be higher under active; ARS less negative.
  expect_true(cv$delta[cv$dom == "cci"]  > 0)
  expect_true(cv$delta[cv$dom == "eams"] > 0)
})
