# Question 4: TLG - Adverse Events Reporting
# Output: treatment-emergent AE listing.
#
# The listing keeps one row per TEAE record and presents the fields most useful
# for safety review.

required_packages <- c("dplyr", "gt", "gtsummary", "pharmaverseadam")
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

output_dir <- file.path("question_4_tlg", "output")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

ae_listing <- pharmaverseadam::adae |>
  filter(TRTEMFL == "Y") |>
  transmute(
    `Subject ID` = USUBJID,
    Treatment = ACTARM,
    `AE Term` = AETERM,
    Severity = AESEV,
    `Relationship to Drug` = AEREL,
    `Start Date` = ASTDT,
    `End Date` = AENDT
  ) |>
  arrange(`Subject ID`, `Start Date`, `AE Term`)

ae_listing_gtsummary <- ae_listing |>
  gtsummary::as_gtsummary()

ae_listing_table <- ae_listing_gtsummary |>
  gtsummary::as_gt() |>
  tab_header(
    title = "Treatment-Emergent Adverse Event Listing",
    subtitle = "Sorted by subject and event start date"
  ) |>
  cols_label(
    `Subject ID` = "Subject ID",
    Treatment = "Treatment",
    `AE Term` = "AE Term",
    Severity = "Severity",
    `Relationship to Drug` = "Relationship to Drug",
    `Start Date` = "Start Date",
    `End Date` = "End Date"
  ) |>
  fmt_date(columns = c(`Start Date`, `End Date`), date_style = "iso") |>
  tab_options(table.font.names = "Arial")

gtsave(ae_listing_table, filename = file.path(output_dir, "ae_listings.html"))

ae_listing_gtsummary
