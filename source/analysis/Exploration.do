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

global date_of_DEATH dod_censored // VA date
// global date_of_DEATH ${date_of_DEATH} // CPHS midpoint

global input "$root/data/analysis/input/20231011final/${date_of_DEATH}"

********************************************************************************

use "$input/using_${using}/identified_va_merged_sampleN_pwt", clear

g use_hh_wt = hh_wt == wt
replace hh_wt = . if !use_hh_wt
g use_month_wt = month_wt == wt
replace month_wt = . if !use_month_wt
tab use*


format ${date_of_DEATH} %td

cap drop year
g year = year( ${date_of_DEATH} )
tabstat wt hh_wt month_wt year, by(${date_of_DEATH}) s(mean n)

stop

********************************************************************************

use "$root/data/analysis/pre_input/20231011final/raw_income_pyramids/using_msc_income/stratum_wt.dta"
keep stratum stratum_wt msc
merge 1:m stratum msc using "$root/data/analysis/pre_input/20231011final/raw_income_pyramids/using_msc_income/hh_wt.dta"
g diff = stratum_wt - hh_wt
su diff // there's no difference between stratum and hh wt 

tabstat stratum_wt year, by(msc) s(mean)

use "$root/data/analysis/pre_input/20231011final/raw_income_pyramids/using_msc_income/stratum_wt.dta", clear

********************************************************************************

use "$input/using_${using}/identified_va_merged_sampleN_pwt", clear

g use_hh_wt = hh_wt == wt
replace hh_wt = . if !use_hh_wt
g use_stratum_wt = stratum_wt == wt
replace stratum_wt = . if !use_stratum_wt
g use_month_wt = month_wt == wt
replace month_wt = . if !use_month_wt

format ${date_of_DEATH} %td

cap drop year
g year = year( ${date_of_DEATH} )
tabstat wt hh_wt stratum_wt month_wt year, by(${date_of_DEATH}) s(mean n)

stop

tab use_hh use_stra
gsort -use_hh_wt
list hh_wt wt hh_id ${date_of_DEATH} in 1/10
/*
     +-------------------------------------------+
     |    hh_wt         wt      hh_id   dod_ce~d |
     |-------------------------------------------|
  1. | 2549.842   2549.842   24410680      21581 |
  2. | 438.5686   438.5686   27137721      21670 |
  3. | 848.3859   848.3859   55716342      22281 |
  4. | 6612.252   6612.252   85117024      21305 |
  5. | 1096.221   1096.221   66448503      21366 |
     |-------------------------------------------|
  6. | 862.2968   862.2968   12164772      21884 |
  7. | 1014.854   1014.854   27837283      21731 |
  8. | 1971.642   1971.642   50402894      22006 |
  9. | 3840.247   3840.247   91632980      22281 |
 10. | 2438.144   2438.144   35708014      21366 |
     +-------------------------------------------+
* matches what's in hh_wt.dta
*/


********************************************************************************

use "$input/all_death_with_va_tagged", clear
*** full cphs sample of deceased
g va = _merge_income_pyramid==3 | _merge_income_pyramid==4 | _merge_income_pyramid==5
keep if va

replace id = 1
replace id =. if icd_cat!="G" & icd_cat!="I" & icd_cat!="R"
replace id =. if icd_cat=="G" & !inrange(icd_num, 45, 46) & !inrange(icd_num, 81, 83)
replace id =. if icd_cat=="I" & !inrange(icd_num, 0, 28) & icd_num!=31 & !inrange(icd_num, 34, 38) & !inrange(icd_num, 42, 84) & !inrange(icd_num, 86, 99)
replace id =. if icd_cat=="R" & icd_num!=0 & icd_num!=1 & icd_num!=3 & icd_num!=55 & icd_num!=96 
replace id =. if icd=="R96" & age_value <= 30
g cardio = !mi(id)

g icd_covid = icd == "U07" | icd == "U08"

g year_${date_of_DEATH} = year(${date_of_DEATH})
g ${date_of_DEATH}_after_2020 = year_${date_of_DEATH} >= 2020
g covid_${date_of_DEATH} = icd_covid & ${date_of_DEATH}_after_2020

g dod_crrct = dod_phone
replace dod_crrct = new_dor if dod_phone > new_dor
g year_dod_crrct = year(dod_crrct)
g dod_crrct_after_2020 = year_dod_crrct >= 2020
g covid_dod_crrct = icd_covid & dod_crrct_after_2020

save "$input/temp_va", replace

tab dod_crrct_after_2020 ${date_of_DEATH}_after_2020 if icd_covid

********************************************************************************

use  "$input/for_balancing_test", clear

local lhs_var va
local fe i.nstratum

cap drop year
g year = year(${date_of_DEATH})

* old
qui: probit `lhs_var' ppl_HH children_HH adult_age_HH upper_caste_HH backward_caste_HH complete_8th_HH complete_10th_HH complete_12th_HH male_HH unemployed_HH out_of_LF_HH healthy_HH mobile_HH lit_HH hindu_HH muslim_HH `fe'
predict prob_`lhs_var'_old
g p_old = 1/prob_`lhs_var'_old
replace p_old = 1/(1-prob_`lhs_var'_old) if !`lhs_var'

* new
qui: probit `lhs_var' ppl_HH children_HH adult_age_HH upper_caste_HH backward_caste_HH complete_8th_HH complete_10th_HH complete_12th_HH male_HH unemployed_HH out_of_LF_HH healthy_HH mobile_HH lit_HH hindu_HH muslim_HH i.year wt `fe'
predict prob_`lhs_var'_new
g p_new = 1/prob_`lhs_var'_new
replace p_old = 1/(1-prob_`lhs_var'_new) if !`lhs_var'

drop *dor* sampleN*

save "$input/temp_two_p", replace

********************************************************************************

use "$input/temp_two_p", clear

merge 1:1 hh_id mem_id using "$input/temp_va", keep (using match) gen(_merge_pwt)
capture drop _merge_pwt n
g pwt_old = p_old * wt
g pwt_new = p_new * wt

g covid_${date_of_DEATH}_p_old = covid_${date_of_DEATH} * p_old
g covid_${date_of_DEATH}_p_new = covid_${date_of_DEATH} * p_new

g covid_dod_crrct_p_old = covid_dod_crrct * p_old
g covid_dod_crrct_p_new = covid_dod_crrct * p_new

g cardio_p_old = cardio * p_old
g cardio_p_new = cardio * p_new

g icd_covid_p_old = icd_covid * p_old
g icd_covid_p_new = icd_covid * p_new

g overall = 1

preserve 

collapse (sum) covid_${date_of_DEATH}* icd_covid_${date_of_DEATH} = icd_covid icd_covid_${date_of_DEATH}_p_old = icd_covid_p_old icd_covid_${date_of_DEATH}_p_new = icd_covid_p_new cardio_${date_of_DEATH} = cardio cardio_${date_of_DEATH}_p_old = cardio_p_old cardio_${date_of_DEATH}_p_new = cardio_p_new overall_${date_of_DEATH} = overall overall_${date_of_DEATH}_p_old = p_old overall_${date_of_DEATH}_p_new = p_new, by(${date_of_DEATH})
label var icd_covid_${date_of_DEATH} "(sum) icd_covid_${date_of_DEATH}"
label var icd_covid_${date_of_DEATH}_p_old "(sum) icd_covid_${date_of_DEATH}_p_old" 
label var icd_covid_${date_of_DEATH}_p_new "(sum) icd_covid_${date_of_DEATH}_p_new" 
label var cardio_${date_of_DEATH} "(sum) cardio_${date_of_DEATH}"
label var cardio_${date_of_DEATH}_p_old "(sum) cardio_${date_of_DEATH}_p_old"
label var cardio_${date_of_DEATH}_p_new "(sum) cardio_${date_of_DEATH}_p_new"
label var overall_${date_of_DEATH} "(sum) overall_${date_of_DEATH}"
label var overall_${date_of_DEATH}_p_old "(sum) overall_${date_of_DEATH}_p_old" 
label var overall_${date_of_DEATH}_p_new "(sum) overall_${date_of_DEATH}_p_new" 
save "$input/temp", replace

restore
collapse (sum) covid_dod_crrct* icd_covid_dod_crrct = icd_covid icd_covid_dod_crrct_p_old = icd_covid_p_old icd_covid_dod_crrct_p_new = icd_covid_p_new cardio_dod_crrct = cardio cardio_dod_crrct_p_old = cardio_p_old cardio_dod_crrct_p_new = cardio_p_new overall_dod_crrct = overall overall_dod_crrct_p_old = p_old overall_dod_crrct_p_new = p_new,  by(dod_crrct)
label var icd_covid_dod_crrct "(sum) icd_covid_dod_crrct" 
label var icd_covid_dod_crrct_p_old "(sum) icd_covid_dod_crrct_p_old" 
label var icd_covid_dod_crrct_p_new "(sum) icd_covid_dod_crrct_p_new" 
label var cardio_dod_crrct "(sum) cardio_dod_crrct"
label var cardio_dod_crrct_p_old "(sum) cardio_dod_crrct_p_old"
label var cardio_dod_crrct_p_new "(sum) cardio_dod_crrct_p_new"
label var overall_dod_crrct "(sum) overall_dod_crrct" 
label var overall_dod_crrct_p_old "(sum) overall_dod_crrct_p_old" 
label var overall_dod_crrct_p_new "(sum) overall_dod_crrct_p_new" 
ren dod_crrct ${date_of_DEATH}
merge 1:1 ${date_of_DEATH} using "$input/temp"

format ${date_of_DEATH} %td
ren ${date_of_DEATH} date
sort date

g upper = 300
local top 300
g lower = 0
local top_lab = `top'
twoway rarea `shade' || line covid_${date_of_DEATH} cardio_${date_of_DEATH} icd_covid_${date_of_DEATH} date if date >= mdy(1,1,2016), lcolor(orange green black)lwidth(thick medium medium)|| line covid_dod_crrct cardio_dod_crrct icd_covid_dod_crrct date  if date >= mdy(1,1,2016), lcolor(orange green black) lpattern(dash dash dash) lwidth(thick medium medium) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) ///
	text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left))
graph save "$output/covid_two_dates", replace

twoway line covid_${date_of_DEATH}_p_old cardio_${date_of_DEATH}_p_old date if date >= mdy(1,1,2020), lcolor(orange green) lwidth(medthick medthick)|| line covid_dod_crrct_p_old cardio_dod_crrct_p_old date if date >= mdy(1,1,2020), lcolor(orange green) lpattern(dash dash) 
graph save "$output/covid_two_dates_p_old", replace

twoway line covid_${date_of_DEATH}_p_new cardio_${date_of_DEATH}_p_new date if date >= mdy(1,1,2020), lcolor(orange green) lwidth(medthick medthick)|| line covid_dod_crrct_p_new cardio_dod_crrct_p_new date if date >= mdy(1,1,2020), lcolor(orange green) lpattern(dash dash) 
graph save "$output/covid_two_dates_p_new", replace

twoway line cardio_${date_of_DEATH} cardio_dod_crrct date
graph save "$output/cardio_two_dates", replace

twoway line overall_${date_of_DEATH} overall_dod_crrct date
graph save "$output/overall_two_dates", replace

twoway line icd_covid_${date_of_DEATH} icd_covid_dod_crrct date // || line covid_${date_of_DEATH} covid_dod_crrct date, lpattern(dash dash) lwidth(thin thin)
graph save "$output/cardio_four_types", replace

********************************************************************************

use "$input/using_${using}/identified_va_merged_sampleN_pwt", clear

preserve
collapse (sum) cardiovascular respiratory tuberculosis neoplasms ill_defined digestive diarrhoeal accidents, by(${date_of_DEATH}) 
ren * *_${date_of_DEATH}
ren ${date_of_DEATH}_${date_of_DEATH} ${date_of_DEATH}
save "$input/temp", replace

restore
g dod_crrct = dod_phone
replace dod_crrct = new_dor if dod_phone > new_dor
collapse (sum) cardiovascular respiratory tuberculosis neoplasms ill_defined digestive diarrhoeal accidents, by(dod_crrct) 
ren * *_dod_crrct
ren dod_crrct_dod_crrct ${date_of_DEATH}
merge 1:1 ${date_of_DEATH} using "$input/temp"

format ${date_of_DEATH} %td
ren ${date_of_DEATH} date
sort date

twoway line neoplasms_${date_of_DEATH} neoplasms_dod_crrct date
twoway line respiratory_${date_of_DEATH} respiratory_dod_crrct date
twoway line neoplasms_${date_of_DEATH} neoplasms_dod_crrct date
twoway line digestive_${date_of_DEATH} digestive_dod_crrct date
