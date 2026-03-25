# F1 Podium

This project analyzes how strongly qualifying position affects the probability of a podium finish in Formula 1.

The repo includes:

- the source notebook in [`F1_podium_project_.Rmd`](F1_podium_project_.Rmd)
- a rendered report in [`F1_podium_project_.html`](F1_podium_project_.html)
- the flat dataset in [`f1_circuit_aware_data_2006_2024.csv`](f1_circuit_aware_data_2006_2024.csv)

The analysis focuses on:

- overall podium probability by starting grid position
- differences between the V8 era (2006-2013) and Hybrid era (2014-2024)
- which circuits are most and least sensitive to qualifying position

## Preview

![Observed podium rate](images/overall_podium_rate.png)

![Era comparison](images/era_comparison.png)

![Showcase circuit curves](images/showcase_circuit_curves.png)

## Files

- `F1_podium_project_.Rmd`: main analysis notebook
- `F1_podium_project_.html`: rendered report output
- `f1_circuit_aware_data_2006_2024.csv`: flat race-results dataset used by the notebook
- `images/`: README preview charts exported from the notebook logic
- `scripts/export_readme_charts.R`: script that regenerates the README chart images

## Data source

The project uses [`f1dataR`](https://github.com/SCasanova/f1dataR) to pull Formula 1 race schedule and results data when a matching local CSV is not already present.

The notebook will:

1. look for a CSV matching the configured year range
2. read it if present
3. otherwise pull the data with `f1dataR` and write a new CSV automatically

## How to run

Install the required packages in R:

```r
install.packages(c("tidyverse", "scales", "rmarkdown"))
install.packages("f1dataR")
```

Then render the notebook:

```r
rmarkdown::render("F1_podium_project_.Rmd")
```

To regenerate the README preview images:

```r
source("scripts/export_readme_charts.R")
```

## Notes

- The working year range is set inside `F1_podium_project_.Rmd`.
- Cached API responses are stored in `f1_cache/`, which is ignored in git.
- GitHub does not render the HTML report inline, so the README images are the fastest preview of the finished work.
