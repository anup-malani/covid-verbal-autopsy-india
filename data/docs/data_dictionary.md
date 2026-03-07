# Data Dictionary: Aggregated Datasets

These datasets contain no individual-level identifiers. They are collapsed summaries used to produce the paper's figures and tables.

## Collapsed death rate datasets

These three files contain monthly death counts and population denominators, collapsed by month. Each uses a different weighting scheme.

### `collapsed_wt.dta`
Monthly death counts weighted by household-level CPHS weights.

### `collapsed_pwt.dta`
Monthly death counts weighted by household-level CPHS weights, merged with the living population count (sample N) to compute death rates.

### `collapsed_p.dta`
Monthly death counts using unweighted (raw) counts.

**Common variables across collapsed files:**

| Variable | Description |
|---|---|
| `dod_censored` | Date (Stata %td). Monthly date bin. |
| Death count variables | Count of deaths in each month (variable names vary by weighting scheme). |
| `sampleN` | Number of individuals in the living sample for that month. |
| `sampleN_wt` | Weighted count of individuals in the living sample. |

## Cause-of-death classification datasets

### `cod_Menon.dta`, `cod_Menon_wt.dta`, `cod_Menon_p.dta`, `cod_Menon_pwt.dta`

Monthly death counts broken down by cause-of-death category, using the Menon et al. (2019) classification of ICD-10 codes into 21 broad cause groups. Each file uses a different weighting scheme (unweighted, household weight, population weight, population + household weight).

| Variable | Description |
|---|---|
| `dod_censored` | Date (Stata %td). Monthly date bin. |
| Cause-specific columns | One column per cause-of-death category (21 causes). Values are death counts for that cause in that month. |

## Multiplier dataset

### `multiplier.dta`

Contains the ratio of total CPHS-reported deaths to VA-surveyed deaths by month. Used to scale VA-based death rates to the full CPHS death population.

| Variable | Description |
|---|---|
| `dod_censored` | Date (Stata %td). Monthly date bin. |
| `multiplier` | Ratio of all CPHS deaths to VA deaths in that month. |

## State-level COVID death rate dataset

### `covid_dr_state.dta`

State-level COVID death rates used for the state choropleth map (Figure 7 and the R map script).

| Variable | Description |
|---|---|
| `state` | Indian state name. |
| Death rate variables | COVID-attributed death rate at the state level. |

## Cause-specific datasets (`cod/` subdirectory)

Twenty-one individual `.dta` files, one per cause-of-death category from the Menon et al. (2019) classification. Each file contains monthly death counts for that specific cause, used in the cause-specific death rate figures.

| File | Cause of death |
|---|---|
| `accidents.dta` | Accidents and injuries |
| `cardiovascular.dta` | Cardiovascular diseases |
| `covid.dta` | COVID-19 |
| `diabetes_endocrine.dta` | Diabetes and endocrine disorders |
| `diarrhoeal.dta` | Diarrhoeal diseases |
| `digestive.dta` | Digestive system diseases |
| `epilepsy.dta` | Epilepsy and neurological disorders |
| `genitourinary.dta` | Genitourinary diseases |
| `hepatitis.dta` | Hepatitis |
| `ill_defined.dta` | Ill-defined causes |
| `malaria.dta` | Malaria |
| `maternal.dta` | Maternal causes |
| `meningitis_encephalitis.dta` | Meningitis and encephalitis |
| `neoplasms.dta` | Neoplasms (cancers) |
| `other_infectious.dta` | Other infectious diseases |
| `respiratory.dta` | Respiratory diseases |
| `selfharm.dta` | Self-harm |
| `sexual.dta` | Sexually transmitted diseases |
| `tuberculosis.dta` | Tuberculosis |
| `unknown_fever.dta` | Unknown fever |
| `vac_preventable.dta` | Vaccine-preventable diseases |

**Common structure across cause-specific files:**

| Variable | Description |
|---|---|
| `dod_censored` | Date (Stata %td). Monthly date bin. |
| Death count/rate variables | Cause-specific death counts or rates per month. |
| `sampleN`, `sampleN_wt` | Living sample denominators. |

## Notes

1. **No individual identifiers.** These files are aggregated at the month level (or month-by-state, month-by-cause level). No household or individual identifiers appear.

2. **Menon classification.** The 21 cause categories follow Menon GR, Singh L, Arokiasamy P, et al. (2019), which maps ICD-10 codes to broad cause-of-death groups relevant to the Indian context.

3. **Weighting suffixes.** Files with `_wt` use household weights, `_p` use unweighted counts, `_pwt` use population-adjusted household weights. The main results in the paper use the `_pwt` variants.
