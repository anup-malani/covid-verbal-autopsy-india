clear all

******************* paths *******************

if "`c(username)'"=="amalani" {
	global root "/Users/amalani/Dropbox (UChicago Law)/COVID - Mortality - Verbal autopsy"
}
else {
	global root "/Volumes/Work-SSD/Dropbox/Anup_COVID/COVID - Mortality - Verbal autopsy"	
}

global data "$root/data"
global pre_input "$root/data/analysis/pre_input/20231011final"
global POI "$pre_input/raw_people_of_india"
global code "$root/data/analysis/code/20231011final"

if "`c(username)'"=="amalani" {
	global POI_ext "/Users/amalani/Dropbox (UChicago Law)/Data/India - CPHS/people_of_india/"
}
else {
	global POI_ext "/Volumes/Work-SSD/Dropbox/India - CPHS/people_of_india/"	
}

******************* handles *******************

global using "msc_income" // or "msc"
global msc_weight "min"

******************* plot parameters *******************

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

****** pre-process data that don't depend of choice of date of death ***********

/*
**** create "$pre_input/raw_income_pyramids/income_quartile.dta"
do "$root/data/analysis/code/malani/incomeQuartilesCPHS.do"
// containing multiple external datasets:
	// COVID - Mortality - CMIE/data/cpi.dta
	// India - CPHS/income_pyramids/income_pyramids_hhld_2015_Jul2021.dta
// all paths are specified within incomeQuartilesCPHS.do that can run independently

**** create other starting datasets
global output "$root/data/analysis/output/20231011final/Preprocessing"
do "$code/-1_preprocessing.do"
*/

***************** choose date of death *************

global date_of_DEATH dod_censored // VA date
global date_of_DEATH mid_dor // CPHS midpoint

global input "$root/data/analysis/input/20231011final/${date_of_DEATH}"

***************** run *************


// **** basic data creation
// global output "$root/data/analysis/output/20231011final/${date_of_DEATH}/DataCreation"
// do "$code/0_dataCreation.do"
//
// **** balancing test
// global output "$root/data/analysis/output/20231011final/${date_of_DEATH}/BalancingTest"
// do "$code/1_balancingTest.do"
//
// **** sanity check
// global output "$root/data/analysis/output/20231011final/${date_of_DEATH}/SanityCheck"
// do "$code/2_sanityCheck.do"
// 
*** figures and dataset for state map
global output "$root/data/analysis/output/20231011final/${date_of_DEATH}/Results"
do "$code/3_results.do"

// **** excess death table and corr between deaths by COD
// global output "$root/data/analysis/output/20231011final/${date_of_DEATH}/Tables"
// do "$code/4_tables.do"
// 
// **** state map
// if "`c(os)'"=="MacOSX" | "`c(os)'"=="UNIX" {
//     rsource using "$code/$date_of_DEATH/5_stateMap.R", rpath("/usr/local/bin/R") roptions(`"--vanilla"')
// } // 5_stateMap.R only controls file paths. Real function resides in $code/map.R
// else {  // windows
//     rsource using "$code/$date_of_DEATH/5_stateMap.R", rpath(`"c:\r\R-3.5.1\bin\Rterm.exe"') roptions(`"--vanilla"')  // change version number, if necessary
// }
