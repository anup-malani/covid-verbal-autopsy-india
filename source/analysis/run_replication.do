/*==============================================================================
    run_replication.do

    Master replication script for:
    "The Mortality Burden from COVID in India — Evidence from Verbal Autopsies"
    Malani et al., BMC Public Health

    USAGE
    -----
    1. Set the `repo` global below to the path where you cloned this repository.
    2. Set the `dropbox` global to the root of the Dropbox folder containing
       the CPHS and VA source data (required for preprocessing and data
       creation steps).
    3. Run this file in Stata 17 or later.

    DATA REQUIREMENTS
    -----------------
    Steps -1 through 2 require access to CPHS subscription data from CMIE.
    These data are not included in this repository; researchers must obtain
    their own CPHS license from https://www.cmie.com/.

    Steps 3 through 5 run on the aggregated datasets provided in
    data/aggregated/ and the de-identified VA extract in data/public/.
    These steps reproduce the paper's published figures and tables.

==============================================================================*/

clear all
set more off

* ─── USER: SET THESE TWO PATHS ───────────────────────────────────────────────

* Path to the root of this repository
global repo ""
* Example: global repo "/Users/yourname/github/covid-verbal-autopsy-india"

* Path to the Dropbox data root (needed only for steps -1 through 2)
global dropbox ""
* Example: global dropbox "/Users/yourname/Dropbox/COVID - Mortality - Verbal autopsy"

* ─── VALIDATE PATHS ──────────────────────────────────────────────────────────

if "$repo" == "" {
    display as error "ERROR: Set the repo global to the path of this repository."
    exit 198
}
if "$dropbox" == "" {
    display as text "NOTE: dropbox global is empty. Only steps 3-5 will run."
    display as text "      Set dropbox to run the full pipeline (steps -1 through 2)."
}

* ─── DERIVED PATHS ───────────────────────────────────────────────────────────

* Code lives in this directory
global code "$repo/source/analysis"

* Aggregated datasets shipped with the repo
global repo_data "$repo/data/aggregated"

* When running from Dropbox source data (steps -1 through 2)
global data "$dropbox/data"
global pre_input "$dropbox/data/analysis/pre_input/20231011final"
global POI "$pre_input/raw_people_of_india"

* ─── PARAMETERS (match original 20231011final.do) ───────────────────────────

global using "msc_income"
global msc_weight "min"

set scheme white_tableau

global event1 `=mdy(1,1,2020)'
global event2 `=mdy(2,23,2020)'
global event3 `=mdy(5,1,2020)'
global event4 `=mdy(8,30,2020)'
global event5 `=mdy(3,15,2021)'

global begin `=mdy(1,1,2018)'
global pandemic `=mdy(1,1,2020)'

global event1lab `=mdy(10,15,2019)'
global event2lab `=mdy(3,9,2020)'
global event3lab `=mdy(6,1,2020)'
global event4lab `=mdy(11,1,2020)'
global event5lab `=mdy(5,15,2021)'

* ─── CHOOSE DATE-OF-DEATH DEFINITION ────────────────────────────────────────

* The paper uses the VA-reported (censored) date of death.
global date_of_DEATH dod_censored

global input "$dropbox/data/analysis/input/20231011final/${date_of_DEATH}"

* ─── PIPELINE ────────────────────────────────────────────────────────────────

* STEP -1: Preprocessing (requires CPHS subscription data)
*          Creates pre_input datasets from raw CPHS files.
*          Skip if you do not have CPHS access.
/*
global output "$dropbox/data/analysis/output/20231011final/Preprocessing"
do "$code/-1_preprocessing.do"
*/

* STEP 0: Data creation (requires CPHS subscription data)
*         Builds analysis datasets from preprocessed inputs.
/*
global output "$dropbox/data/analysis/output/20231011final/${date_of_DEATH}/DataCreation"
do "$code/0_dataCreation.do"
*/

* STEP 1: Balancing test (requires CPHS subscription data)
/*
global output "$dropbox/data/analysis/output/20231011final/${date_of_DEATH}/BalancingTest"
do "$code/1_balancingTest.do"
*/

* STEP 2: Sanity check (requires CPHS subscription data)
/*
global output "$dropbox/data/analysis/output/20231011final/${date_of_DEATH}/SanityCheck"
do "$code/2_sanityCheck.do"
*/

* STEP 3: Main results — figures (runs on aggregated data)
global output "$repo/output/figures"
do "$code/3_results.do"

* STEP 4: Tables — excess deaths and COD correlations (runs on aggregated data)
global output "$repo/output/tables"
do "$code/4_tables.do"

* STEP 5: State map (requires R; runs on aggregated data)
/*
if "`c(os)'" == "MacOSX" | "`c(os)'" == "UNIX" {
    rsource using "$code/dod_censored/5_stateMap.R", rpath("/usr/local/bin/R") roptions(`"--vanilla"')
}
*/

display as text ""
display as text "╔══════════════════════════════════════════════════════════════╗"
display as text "║  Replication complete.                                      ║"
display as text "║  Figures saved to: $repo/output/figures/                    ║"
display as text "║  Tables saved to:  $repo/output/tables/                    ║"
display as text "╚══════════════════════════════════════════════════════════════╝"
