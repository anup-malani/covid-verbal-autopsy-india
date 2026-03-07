# Replication Package: The Mortality Burden from COVID in India

This repository contains replication code, output, and data for:

> Anup Malani and Wanran Zhao, "The Mortality Burden from COVID in Low-Income Settings: Evidence from Verbal Autopsies in India," *BMC Public Health* (forthcoming, 2026).

A preprint is available at [medRxiv (doi:10.1101/2024.01.02.24300728)](https://doi.org/10.1101/2024.01.02.24300728).

## Overview

We completed WHO-compliant verbal autopsy surveys on roughly 20,000 deaths drawn from a population-representative sample in India (the CMIE Consumer Pyramids Household Survey). The analysis estimates cause-specific death rates from January 2018 through mid-2021, covering the first and second COVID waves.

## Repository structure

```
├── data/
│   ├── public/          De-identified VA dataset (one record per decedent)
│   ├── aggregated/      Collapsed datasets used in figures and tables
│   │   └── cod/         21 cause-specific monthly death count files
│   └── docs/            Codebook and data dictionary
├── source/
│   ├── build/           Script to create the de-identified extract
│   └── analysis/        Stata do-files and R scripts for all results
├── output/
│   ├── figures/         Published figures (.png)
│   └── tables/          Published tables (.xlsx, .csv)
└── literature/          (reserved)
```

## Data

### De-identified VA dataset (`data/public/`)

Individual-level records for each decedent in the VA sample. Variables include ICD-10 cause-of-death codes, date of death, and demographic and socioeconomic covariates authorized for release under the CMIE/Emergent Ventures agreement: household and member identifiers, survey weight, age, gender, education, caste, religion, income quartile, state, district, and urban/rural status. See [`data/docs/codebook.md`](data/docs/codebook.md) for variable definitions and permitted values.

### Aggregated datasets (`data/aggregated/`)

Collapsed monthly death counts, cause-of-death breakdowns (using the Menon et al. 2019 classification), death rate multipliers, and state-level COVID death rates. These power the paper's figures and tables and contain no individual-level identifiers. See [`data/docs/data_dictionary.md`](data/docs/data_dictionary.md) for file descriptions.

### Source data requiring a CPHS license

The full replication pipeline (preprocessing through dataset creation) requires access to CMIE's Consumer Pyramids Household Survey. Researchers can obtain a CPHS license at [https://www.cmie.com](https://www.cmie.com). The preprocessing and data creation steps (steps -1 through 2 in the pipeline) use raw CPHS data that cannot be redistributed.

## Replication instructions

### Requirements

- Stata 17 or later
- R 4.0+ with packages: `sf`, `ggplot2`, `dplyr`, `ggrepel`, `scales`, `RColorBrewer`, `haven` (for the state map only)

### Running the analysis

1. Clone this repository.
2. Open `source/analysis/run_replication.do` in Stata.
3. Set the `repo` global to the path where you cloned this repository.
4. To reproduce figures and tables from the provided aggregated data, run steps 3-5 in the do-file.
5. To run the full pipeline from raw CPHS data, set the `dropbox` global to your local data root and uncomment steps -1 through 2.

### Pipeline steps

| Step | File | Requires CPHS? | Description |
|------|------|:--------------:|-------------|
| -1 | `-1_preprocessing.do` | Yes | Creates pre-input datasets from raw CPHS files |
| 0 | `0_dataCreation.do` | Yes | Builds analysis datasets |
| 1 | `1_balancingTest.do` | Yes | Sample balancing tests |
| 2 | `2_sanityCheck.do` | Yes | Sanity checks on constructed variables |
| 3 | `3_results.do` | Partial | Most figures run from aggregated data; fig7 coefplot/regression figures require CPHS subscription data (see note below) |
| 4 | `4_tables.do` | No | Excess death tables and COD correlations |
| 5 | `5_stateMap.R` | No | State-level choropleth map (runs from `covid_dr_state.dta` in aggregated bundle) |

Additional files in `source/analysis/` include helper routines (`calc_dr.do`, `breakdown_cod.do`, `find_zone.do`) and variant analyses used during development.

**Note on CPHS data requirements for step 3.** The following figures in `3_results.do` require the full CPHS Income Pyramids panel and cannot be reproduced from the aggregated bundle:

- `fig7a_covid_indiv_dr.png` and `fig7a_noncovid_indiv_dr.png` — coefplots of annualized COVID and non-COVID death rates by age group, sex, urbanicity, and income quartile, estimated from individual-level logistic regressions on the merged VA/CPHS panel.
- `fig7b_covid_death.png` and `fig7b_noncovid_death.png` — bar charts of annualized deaths by the same groupings.
- `fig7_covid.png` and `fig7_noncovid.png` — combined versions of the above.

All other figures (fig1–fig6b and figS1) reproduce from the collapsed monthly datasets in `data/aggregated/`. The state map (step 5) reproduces from `covid_dr_state.dta` in the aggregated bundle.

## License

This work is licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). You are free to share and adapt the material for any purpose, provided you give appropriate credit.

## Citation

If you use these data or code, please cite:

```bibtex
@article{malani2026mortality,
  title={The Mortality Burden from {COVID} in Low-Income Settings: Evidence from Verbal Autopsies in {India}},
  author={Malani, Anup and Zhao, Wanran},
  journal={BMC Public Health},
  year={2026}
}
```

## Contact

Anup Malani, University of Chicago — [amalani@uchicago.edu](mailto:amalani@uchicago.edu)
