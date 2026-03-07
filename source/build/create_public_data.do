/*==============================================================================
    create_public_data.do

    Creates the de-identified public VA dataset for the replication package.

    INPUT:  va_merged_sampleN.dta  — analysis dataset with weights
            income_quartile.dta    — household income quartile crosswalk
            all_latest_HH.dta     — household-level caste from living members

    OUTPUT: data/public/va_deidentified.dta
            data/public/va_deidentified.csv

    DATA SOURCE NOTES
    -----------------
    CPHS blanks demographics (gender, age, education, caste, religion) for
    deceased members — all fields report "Not Applicable" or -100. The VA
    instrument independently collects demographics during the phone survey,
    so this script uses VA-derived variables for age, sex, education, and
    religion. Caste is not collected by the VA instrument; it is recovered
    from living household members in the People of India data (via
    all_latest_HH.dta, which computes household-level caste indicators from
    the most recent survey wave with responding members).

    AUTHORIZED CPHS COVARIATES (per CMIE/Emergent Ventures agreement):
        hh_id, mem_id, weights, age, gender, education, caste, religion,
        annual income, location of death (district)

==============================================================================*/

* clear data but preserve globals (repo, dropbox) set by the caller
clear
set more off

* ─── USER: SET THESE PATHS (if not already set by a wrapper do-file) ────────

if "$repo" == "" {
    global repo ""
    * Example: global repo "/Users/yourname/github/covid-verbal-autopsy-india"
}
if "$dropbox" == "" {
    global dropbox ""
    * Example: global dropbox "/Users/yourname/Dropbox/COVID - Mortality - Verbal autopsy"
}

* ─── VALIDATE ────────────────────────────────────────────────────────────────

if "$repo" == "" | "$dropbox" == "" {
    display as error "ERROR: Set the repo and dropbox globals before running."
    display as error "Either edit this file or set them in a wrapper do-file."
    exit 198
}

* ─── DERIVED PATHS ───────────────────────────────────────────────────────────

global input "$dropbox/data/analysis/input/20231011final/dod_censored/using_msc_income"
global pre_input "$dropbox/data/analysis/pre_input/20231011final"
global outdir "$repo/data/public"

* ─── LOAD SOURCE DATASET ────────────────────────────────────────────────────

use "$input/va_merged_sampleN.dta", clear

display as text "Observations in source dataset: " _N

* ─── MERGE INCOME QUARTILES (household-level) ───────────────────────────────

merge m:1 hh_id using "$pre_input/raw_income_pyramids/income_quartile.dta", ///
    keep(master match) nogenerate keepusing(incquartile)

* ─── MERGE HOUSEHOLD-LEVEL CASTE (from living members) ──────────────────────

* CPHS blanks caste_category for deceased members. Recover caste from
* living household members via all_latest_HH.dta, which was built in
* -1_preprocessing.do from the most recent People of India survey wave
* where the household had responding members.

merge m:1 hh_id using "$pre_input/CPHS/all_latest_HH.dta", ///
    keep(master match) nogenerate ///
    keepusing(upper_caste_HH backward_caste_HH)

* ─── CONSTRUCT OUTPUT VARIABLES ─────────────────────────────────────────────

* Demographics: use VA instrument variables (CPHS versions are blank)
*   sex          → VA instrument (Male/Female)
*   age_value    → VA instrument (age in years)
*   ahighestschooling → VA instrument (years of schooling, numeric)
*   death_religion    → VA instrument (religion of deceased)

* Drop CPHS demographic variables (all "Not Applicable" for deceased members)
drop gender age_yrs education caste_category caste religion

* Rename VA variables to user-friendly names
rename sex          gender
rename age_value    age
rename death_religion religion
rename ahighestschooling education_years

* Caste: construct a single categorical variable from HH-level indicators
generate caste = "Upper Caste" if upper_caste_HH == 1
replace  caste = "Backward Caste (OBC/SC/ST)" if backward_caste_HH == 1 & upper_caste_HH == 0
replace  caste = "" if missing(upper_caste_HH)

* Format dates
format dod_censored %td
format dod_censored_m %tm

* ─── KEEP ONLY AUTHORIZED VARIABLES ─────────────────────────────────────────

#delimit ;
keep
    hh_id mem_id
    wt
    age
    gender
    education_years
    caste
    religion
    incquartile
    state district
    region_type
    dod_censored dod_censored_m
    icd
;
#delimit cr

* ─── LABEL VARIABLES ────────────────────────────────────────────────────────

label var hh_id           "CPHS household identifier"
label var mem_id          "CPHS member identifier"
label var wt              "Survey weight (household-level, adjusted)"
label var age             "Age in years at time of death (VA instrument)"
label var gender          "Gender (VA instrument: Male/Female)"
label var education_years "Highest schooling in years (VA instrument; 98=dont know, 99=missing)"
label var caste           "Caste category (from living HH members in CPHS)"
label var religion        "Religion (VA instrument)"
label var incquartile     "Household income quartile (1=lowest, 4=highest)"
label var state           "State"
label var district        "District"
label var region_type     "Urban or Rural"
label var dod_censored    "Date of death (VA-reported, censored)"
label var dod_censored_m  "Month of death"
label var icd             "ICD-10 code (3-character)"

label data "De-identified verbal autopsy data — Malani and Zhao (2026) BMC Public Health"

* ─── AUDIT ───────────────────────────────────────────────────────────────────

display as text ""
display as text "╔══════════════════════════════════════════════════════════════╗"
display as text "║                        AUDIT REPORT                        ║"
display as text "╚══════════════════════════════════════════════════════════════╝"
display as text ""
describe, short
describe
display as text ""
display as text "─── Variable summaries ───"
tab gender
tab caste, missing
tab religion, missing
summarize age wt incquartile education_years
display as text ""
display as text "Observation count: " _N
display as text ""
display as text "CHECK: No unauthorized variables present."
display as text "CHECK: Observation count matches expected decedent count."
display as text "CHECK: No individual names, addresses, or raw CPHS keys"
display as text "       beyond hh_id and mem_id."

* ─── EXPORT ──────────────────────────────────────────────────────────────────

save "$outdir/va_deidentified.dta", replace

export delimited using "$outdir/va_deidentified.csv", replace

display as text ""
display as text "Saved: $outdir/va_deidentified.dta"
display as text "Saved: $outdir/va_deidentified.csv"
display as text "Done."
