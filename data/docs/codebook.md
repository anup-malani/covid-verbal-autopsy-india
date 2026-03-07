# Codebook: De-identified Verbal Autopsy Dataset

**File:** `data/public/va_deidentified.dta` (also available as `.csv`)

**Unit of observation:** One deceased individual from the CMIE Consumer Pyramids Household Survey (CPHS) sample, 2018–2021.

**Source:** Verbal autopsy surveys conducted by the Centre for Global Health Research (CGHR) on deaths identified through CPHS. Cause of death was determined by physician coding of VA narratives, mapped to ICD-10 codes.

**Observation count:** 20,453

## Variables

### Identifiers

| Variable | Type | Description |
|---|---|---|
| `hh_id` | Numeric (long) | CPHS household identifier. |
| `mem_id` | Numeric (byte) | CPHS member identifier. The pair (`hh_id`, `mem_id`) uniquely identifies an individual. |

### Demographics

| Variable | Type | Values | Source | Description |
|---|---|---|---|---|
| `age` | Numeric (byte) | 1–99 | VA instrument | Age in years at time of death. Values of 99 may indicate unknown. |
| `gender` | String | Male, Female | VA instrument | Gender of the deceased as recorded during the VA phone survey. |
| `education_years` | Numeric (byte) | 0–14, 98, 99 | VA instrument | Highest schooling completed, in years. 0 = no formal schooling; 98 = don't know; 99 = missing. |
| `caste` | String | See below | CPHS (HH-level) | Caste category, recovered from living household members in the CPHS People of India survey. May be empty if the household could not be matched. |
| `religion` | String | See below | VA instrument | Religion of the deceased as reported during the VA phone survey. |
| `incquartile` | Numeric (float) | 1–4 | CPHS Income Pyramids | Household income quartile. 1 = lowest, 4 = highest. Computed from CPHS Income Pyramids data by ranking households by average real income per person in 2018–2019. |

**Caste values:** Upper Caste, Backward Caste (OBC/SC/ST), or blank if unmatchable.

**Religion values:** Hindu, Muslim, Christian, Sikh, Buddhist, Jain, Khasi, Other Religion, Religion not stated.

### Geography

| Variable | Type | Source | Description |
|---|---|---|---|
| `state` | String | CPHS | Indian state of residence (28 states represented). |
| `district` | String | CPHS | District of residence. |
| `region_type` | String | CPHS | RURAL or URBAN. |

### Survey weight

| Variable | Type | Description |
|---|---|---|
| `wt` | Numeric (float) | Household-level survey weight adjusted for non-response. Used to produce population-representative estimates. Mean ~2,485; range 96–45,152. |

### Date of death

| Variable | Type | Format | Description |
|---|---|---|---|
| `dod_censored` | Numeric | Stata date (%td) | Date of death. Primarily from the VA phone survey; when the phone-reported date exceeds the CPHS report date, it is replaced with the midpoint between last positive-weight survey response and CPHS report date. Range: Jan 2018 – mid-2021. |
| `dod_censored_m` | Numeric | Stata month (%tm) | Month of death (derived from `dod_censored`). |

### Cause of death

| Variable | Type | Description |
|---|---|---|
| `icd` | String (3 char) | ICD-10 code assigned by CGHR physicians based on VA narratives. One letter followed by two digits (e.g., I21, U07, J18). |

## Notes on data sources

CPHS reports "Not Applicable" for demographics of deceased members in both the People of India and Income Pyramids modules. This script therefore draws demographics from two alternative sources:

1. **VA instrument.** The verbal autopsy phone survey independently collects the decedent's age, sex, religion, and education from a household respondent. These fields (`age`, `gender`, `religion`, `education_years`) come from the VA data and have high completeness.

2. **Household-level CPHS data.** Caste is not collected by the VA instrument. It is recovered from the most recent People of India survey wave where living household members reported their caste category. The variable `caste` is therefore a household-level characteristic attributed to the decedent.

3. **Income quartiles** are computed at the household level from CPHS Income Pyramids data (average real income per person, 2018–2019 base period).

## Sample period

Deaths with `dod_censored` between January 2018 and mid-2021, spanning the pre-pandemic baseline and the first two COVID waves in India.
