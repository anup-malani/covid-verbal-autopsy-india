** load VA dataset
use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear 

** drop unnecessary vars
keep dod_censored mid_dor ///
	age_* sex region_type covid ///
	hh_id mem_id hr state pwt unadj_wt ///
	backward_caste_HH children_HH complete_10th_HH ///
	complete_12th_HH complete_8th_HH hindu_HH muslim_HH ///
	resp_religion upper_caste_HH

** create year
cap drop year
g year = year(${date_of_DEATH})
drop if year<2020 | year > 2021 // drop all but ~7500 obs

** create round
g msc_m = mofd(${date_of_DEATH}) 
g round = 0
local i = 1
forval lo = 696(4)740{ // 2018m01 - 2021m9
	replace round = `i' if inrange(msc_m, `lo', `lo'+3) 
	local i = `i'+1
}
drop msc_m // drop month

** adjust VA weight for underinclusivity
merge m:1 ${date_of_DEATH} using "$input/using_$using/collapsed_pwt.dta", nogenerate keep(master match)
cap g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
g adj_pwt =.
forvalues i=0/47{
	local j 48-`i'
	local j "`=`j''"
	replace adj_pwt = pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
	replace adj_pwt = pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
}
drop pwt

* Pare down
drop avg_* multiplier* touch _multiplier_merging
drop adj_death* adj_dr* 
drop count_of_fraction_used death death_pwt dr dr_pwt fraction sampleN sampleN_wt 
cap drop dod_censored_m

* Generate indicator for death/sampleN*12
g dead = 1
la var dead "Death captured by VA"

**************** find group indicators *****************

** create age group 
g agegrp = "0-20" if age_unit == "Months" | age_value < 21
local HI 40 60 80
forval lo = 21(20)61{
	gettoken hi HI:HI
	replace agegrp = "`lo'-`hi'" if inrange(age_value, `lo', `lo'+19) & age_unit == "Years"
}
replace agegrp = ">80" if age_value > 80 & age_unit == "Years"
la var agegrp "age group"
drop age_*

** create income quartile (will produce one unmatched)
merge m:1 hh_id using "$pre_input/raw_income_pyramids/income_quartile.dta", keep(master match) force nogenerate 
la var incquartile "Income quartile"
la def incquartiles 1 "1st (lowest)" 2 "2nd" 3 "3rd" 4 "4th (highest)"
la val incquartile qtiles 
