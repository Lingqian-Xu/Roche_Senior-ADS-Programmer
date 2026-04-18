# Question 4: TLG - Adverse Events Reporting
# Output: treatment-emergent AE incidence table.
#
# The table follows the usual safety reporting convention: one subject is
# counted once for an AE term within a treatment arm, and percentages are based
# on the ADSL subject count for that arm.

required_packages <- c("dplyr", "gt", "gtsummary", "pharmaverseadam", "tidyr")
missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]

if (length(missing_packages) > 0) {
  stop(
    "Install required packages before running this script: ",
    paste(missing_packages, collapse = ", "),
    call. = FALSE
  )
}

cache_dir <- file.path("question_4_tlg", ".cache")
dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(R_USER_CACHE_DIR = normalizePath(cache_dir, winslash = "/", mustWork = FALSE))

library(dplyr)
library(gt)
library(gtsummary)
library(tidyr)

output_dir <- file.path("question_4_tlg", "output")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

adae <- pharmaverseadam::adae
adsl <- pharmaverseadam::adsl

# Treatment-emergent AEs only. The distinct step converts records to
# subject-level incidence by preferred term.
teae <- adae |>
  filter(TRTEMFL == "Y") |>
  select(USUBJID, ACTARM, AESOC, AETERM) |>
  distinct()

# Denominators come from ADSL rather than ADAE, so subjects without an event are
# retained in the percentage base.
subject_denominators <- adsl |>
  filter(!is.na(ACTARM), ACTARM != "") |>
  count(ACTARM, name = "n_subjects")

overall_denominator <- adsl |>
  filter(!is.na(ACTARM), ACTARM != "") |>
  summarise(n_subjects = n_distinct(USUBJID), .groups = "drop") |>
  pull(n_subjects)

ae_summary <- teae |>
  count(AETERM, ACTARM, name = "n") |>
  left_join(subject_denominators, by = "ACTARM") |>
  mutate(
    percent = 100 * n / n_subjects,
    cell = sprintf("%d (%.1f%%)", n, percent)
  ) |>
  select(AETERM, ACTARM, cell) |>
  pivot_wider(names_from = ACTARM, values_from = cell, values_fill = "0 (0.0%)")

overall_summary <- teae |>
  count(AETERM, name = "n") |>
  mutate(
    overall = sprintf("%d (%.1f%%)", n, 100 * n / overall_denominator)
  ) |>
  select(AETERM, overall)

sort_order <- teae |>
  count(AETERM, name = "total_events") |>
  arrange(desc(total_events), AETERM)

ae_summary <- sort_order |>
  select(AETERM) |>
  left_join(overall_summary, by = "AETERM") |>
  left_join(ae_summary, by = "AETERM")

total_row <- subject_denominators |>
  mutate(cell = as.character(n_subjects)) |>
  select(ACTARM, cell) |>
  pivot_wider(names_from = ACTARM, values_from = cell) |>
  mutate(AETERM = "Subjects in safety population", overall = as.character(overall_denominator)) |>
  select(names(ae_summary))

ae_summary_gtsummary <- bind_rows(total_row, ae_summary) |>
  gtsummary::as_gtsummary()

ae_summary_table <- ae_summary_gtsummary |>
  gtsummary::as_gt() |>
  tab_header(
    title = "Treatment-Emergent Adverse Events by Preferred Term",
    subtitle = "Subject incidence, n (%)"
  ) |>
  cols_label(
    AETERM = "Adverse Event",
    overall = "Overall"
  ) |>
  tab_source_note(source_note = "A subject is counted once per adverse event term within each treatment arm.") |>
  tab_source_note(source_note = "Percentages use ADSL subject counts by actual treatment arm as denominators.") |>
  tab_options(table.font.names = "Arial")

gtsave(ae_summary_table, filename = file.path(output_dir, "ae_summary_table.html"))

ae_summary_gtsummary
