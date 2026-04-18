# Question 4: TLG - Adverse Events Reporting
# Output: treatment-emergent AE visualisations.
#
# Two views are produced: event-level severity distribution and subject-level
# incidence for the most frequent AE terms.

required_packages <- c("dplyr", "forcats", "ggplot2", "pharmaverseadam", "scales", "tidyr")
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
library(forcats)
library(ggplot2)
library(scales)
library(tidyr)

output_dir <- file.path("question_4_tlg", "output")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

adae <- pharmaverseadam::adae
adsl <- pharmaverseadam::adsl

teae <- adae |>
  filter(TRTEMFL == "Y")

# Event-level severity distribution. This answers a different question from the
# incidence plot below, so duplicate AE records are intentionally retained.
severity_plot_data <- teae |>
  filter(!is.na(ACTARM), !is.na(AESEV)) |>
  count(ACTARM, AESEV, name = "n") |>
  group_by(ACTARM) |>
  mutate(percent = n / sum(n)) |>
  ungroup()

severity_plot <- ggplot(severity_plot_data, aes(x = ACTARM, y = percent, fill = AESEV)) +
  geom_col(color = "white", linewidth = 0.3) +
  scale_y_continuous(labels = percent_format(accuracy = 1)) +
  scale_fill_brewer(palette = "Set2", na.translate = FALSE) +
  labs(
    title = "Severity Distribution of Treatment-Emergent Adverse Events",
    x = "Actual Treatment Arm",
    y = "Percentage of Treatment-Emergent AEs",
    fill = "Severity"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "top",
    panel.grid.minor = element_blank(),
    plot.title.position = "plot"
  )

ggsave(
  filename = file.path(output_dir, "ae_severity_distribution.png"),
  plot = severity_plot,
  width = 9,
  height = 5.5,
  dpi = 300
)

subject_denominators <- adsl |>
  filter(!is.na(ACTARM), ACTARM != "") |>
  count(ACTARM, name = "n_subjects")

# Select top terms by affected subjects, not by number of AE records.
top_terms <- teae |>
  distinct(USUBJID, AETERM) |>
  count(AETERM, name = "n_subjects_with_ae") |>
  arrange(desc(n_subjects_with_ae), AETERM) |>
  slice_head(n = 10) |>
  pull(AETERM)

# Subject-level incidence with 95% confidence intervals.
ci_data <- teae |>
  filter(AETERM %in% top_terms, !is.na(ACTARM), ACTARM != "") |>
  distinct(USUBJID, ACTARM, AETERM) |>
  count(ACTARM, AETERM, name = "n") |>
  right_join(expand_grid(ACTARM = subject_denominators$ACTARM, AETERM = top_terms), by = c("ACTARM", "AETERM")) |>
  mutate(n = replace_na(n, 0L)) |>
  left_join(subject_denominators, by = "ACTARM") |>
  rowwise() |>
  mutate(
    ci = list(stats::prop.test(n, n_subjects)$conf.int),
    rate = n / n_subjects,
    ci_low = ci[[1]],
    ci_high = ci[[2]]
  ) |>
  ungroup() |>
  select(-ci)

term_order <- ci_data |>
  group_by(AETERM) |>
  summarise(overall_rate = sum(n) / sum(n_subjects), .groups = "drop") |>
  arrange(overall_rate) |>
  pull(AETERM)

top_ae_plot <- ggplot(
  ci_data,
  aes(x = rate, y = factor(AETERM, levels = term_order), color = ACTARM)
) +
  geom_point(position = position_dodge(width = 0.6), size = 2) +
  geom_errorbar(
    aes(xmin = ci_low, xmax = ci_high),
    width = 0.2,
    position = position_dodge(width = 0.6)
  ) +
  scale_x_continuous(labels = percent_format(accuracy = 1)) +
  labs(
    title = "Top 10 Treatment-Emergent Adverse Events",
    subtitle = "Subject incidence with 95% confidence intervals",
    x = "Subject Incidence Rate",
    y = "Adverse Event Term",
    color = "Actual Treatment Arm"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    panel.grid.minor = element_blank(),
    plot.title.position = "plot"
  )

ggsave(
  filename = file.path(output_dir, "top_10_ae_incidence.png"),
  plot = top_ae_plot,
  width = 9,
  height = 6,
  dpi = 300
)

list(
  severity_plot = severity_plot,
  top_ae_plot = top_ae_plot
)
