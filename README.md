# DSX Data Scientist Coding Assessment

## Aim

This repository focuse on two sections:

- Question 1: an R package, `descriptiveStats`, for descriptive statistics.
- Question 4: adverse event Tables, Listings, and Graphs (TLGs) using
  Pharmaverse ADaM datasets.

## Introduction

Question 1 demonstrates basic R package development, including package metadata,
exported functions, roxygen documentation, examples, and unit tests. Question 4
demonstrates clinical safety reporting using `pharmaverseadam::adae` and
`pharmaverseadam::adsl`. The adverse event outputs use treatment-emergent events
and subject-level denominators, which is the usual convention for safety
incidence summaries.

## Repository Structure

```text
.
|-- README.md
|-- .gitignore
|-- question_1/
|   `-- descriptive_stats/
|       |-- DESCRIPTION
|       |-- NAMESPACE
|       |-- LICENSE
|       |-- README.md
|       |-- R/
|       |-- man/
|       `-- tests/
`-- question_4_tlg/
    |-- 01_create_ae_summary_table.R
    |-- 02_create_visualizations.R
    |-- 03_create_listings.R
    `-- output/
```

## Folder Contents

- `question_1/descriptive_stats/`: Complete R package needed for Question 1.
- `question_1/descriptive_stats/R/descriptive_stats.R`: Source code for the
  descriptive statistics functions. this is the main part
- `question_1/descriptive_stats/man/`: Help files generated from roxygen
  documentation.
- `question_1/descriptive_stats/tests/testthat/`: Unit tests covering normal
  use cases and edge cases.
- `question_4_tlg/`: Scripts for the adverse event summary table,
  visualizations, and listing.
- `question_4_tlg/output/`: Generated HTML and PNG output files.

## Question 1: Descriptive Statistics Package

The `descriptiveStats` package includes the following functions:

- `calc_mean(x)`: arithmetic mean
- `calc_median(x)`: median
- `calc_mode(x)`: mode
- `calc_q1(x)`: first quartile
- `calc_q3(x)`: third quartile
- `calc_iqr(x)`: interquartile range

All functions expect a numeric vector. Missing values are removed before the
calculation. Empty vectors, non-numeric inputs, and vectors containing only
missing values return informative errors.

Install and test the package from the repository root:

```r
install.packages(c("devtools", "testthat", "roxygen2"))
devtools::install("question_1/descriptive_stats")
devtools::test("question_1/descriptive_stats")
```

Example:

```r
library(descriptiveStats)

x <- c(1, 2, 2, 3, 4, 5, 5, 5, 6, 10)

calc_mean(x)
calc_median(x)
calc_mode(x)
calc_q1(x)
calc_q3(x)
calc_iqr(x)
```

## Question 4: Adverse Event TLGs

Question 4 uses:

- `pharmaverseadam::adae`: adverse event analysis dataset
- `pharmaverseadam::adsl`: subject-level analysis dataset

The analysis population for the table and plots is treatment-emergent adverse
events, defined as records where `TRTEMFL == "Y"`. Percentages are calculated
using the number of subjects in each actual treatment arm (`ACTARM`) from ADSL
as the denominator.

The scripts create:

- `ae_summary_table.html`: subject-level incidence of treatment-emergent
  adverse events by treatment group.
- `ae_severity_distribution.png`: distribution of AE severity by treatment.
- `top_10_ae_incidence.png`: top 10 most frequent AEs with 95% confidence
  intervals for subject incidence.
- `ae_listings.html`: listing of treatment-emergent adverse events by subject.

Run the scripts from the repository root:

```r
install.packages(c(
  "dplyr",
  "forcats",
  "ggplot2",
  "gt",
  "gtsummary",
  "pharmaverseadam",
  "scales",
  "tidyr"
))

source("question_4_tlg/01_create_ae_summary_table.R")
source("question_4_tlg/02_create_visualizations.R")
source("question_4_tlg/03_create_listings.R")
```

Generated outputs are written to:

```text
question_4_tlg/output/
```

## Working Directory

In RStudio, set the working directory to the repository root:

```r
setwd("D:/Codex/2026-04-18-you-can-read-my-latest-discussion")
```

Then confirm the folder contents:

```r
list.files()
```

You should see `README.md`, `.gitignore`, `question_1`, and `question_4_tlg`.
