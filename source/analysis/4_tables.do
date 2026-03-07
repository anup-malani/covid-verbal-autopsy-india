

********************************************************************************
*																			   *
* 						  Sample and response rates                            *
*																			   *
********************************************************************************

/*
** dropped observations with response_status == "Non-Response" 
use "$input/CPHS/people_of_india_all_cleaned.dta", clear
** Number of unique values of hh_id mem_id is  1124402
unique hh_id mem_id 
** Number of unique values of hh_id is  215510
unique hh_id
** Number of unique values of hh_id is  71578
unique hh_id if region_type == "RURAL"	
** to cross-check that the region_type is either rural or urban, no missing
** Number of unique values of hh_id is  143932
// unique hh_id if region_type == "URBAN"
*/

********************************************************************************
*																			   *
* 				      Average Sample Size per round                            *
*																			   *
********************************************************************************
/*
use "$input/CPHS/people_of_india_all_cleaned.dta", clear
** msc = 21185 for jan 2018, 22615 for dec 2021

keep if msc>=21185 & msc<=22615
g month = mofd(msc)
g round = 0
local i = 1
forval lo = 696(4)740{
	replace round = `i' if inrange(month, `lo', `lo'+3) 
	local i = `i'+1
}
sort unadj_pwt
preserve

****************** average persons
duplicates drop hh_id mem_id round, force
g respond_n = 1
g pos_pwt_n = 1 if unadj_pwt > 0
collapse (sum) respond_n pos_pwt_n, by (round)
mean respond_n pos_pwt_n
/*
--------------------------------------------------------------
             |       Mean   Std. err.     [95% conf. interval]
-------------+------------------------------------------------
   respond_n |   645050.3   29060.38      581088.8    709011.7
    pos_pwt_n |   511179.6   25631.66      454764.7    567594.5
--------------------------------------------------------------
*/

****************** average HHs
restore 
duplicates drop hh_id round, force
g respond_n = 1
g pos_pwt_n = 1 if unadj_pwt > 0
collapse (sum) respond_n pos_pwt_n, by (round)
mean respond_n pos_pwt_n
/*
--------------------------------------------------------------
             |       Mean   Std. err.     [95% conf. interval]
-------------+------------------------------------------------
   respond_n |   131199.8   6228.225      117491.5      144908
    pos_pwt_n |   76686.58   4812.276      66094.83    87278.33
--------------------------------------------------------------
*/
*/	

********************************************************************************
*																			   *
*						People of India Sample Size		    				   *
*																			   *
********************************************************************************


/*
**** sample size
** Number of unique values of hh_id is  215510
** Number of unique values of hh_id mem_id is  1124402
** Number of unique values of deathid is  1110331
use "$input/CPHS/people_of_india_all_cleaned.dta", clear
unique hh_id
unique deathid
unique deathid if unadj_pwt > 0 
** Number of unique values of hh_id is  215510
** Number of unique values of hh_id mem_id is  1124170
** Number of unique values of deathid is  1110331
drop if member_status == "Dead"
unique hh_id
unique deathid
unique deathid if unadj_pwt > 0 
** Number of unique values of hh_id is  215510
** Number of unique values of hh_id mem_id is  1111267
** Number of unique values of deathid is  1110331
drop if member_status == "Emigrated" 
unique hh_id
unique deathid
unique deathid if unadj_pwt > 0 
** Number of unique values of hh_id is  215510
** Number of unique values of deathid is  1110331
** 12901084
drop if member_status == "Family shifted"
unique hh_id
unique deathid
unique deathid if unadj_pwt > 0
*/


/*
** Of the 2,351 deaths that are attributed to COVID 
** 716 occurred prior to 2020. 
use "$input/using_${using}/identified_va_merged_sampleN.dta", clear
count if (icd=="U07" | icd=="U08")
count if (icd=="U07" | icd=="U08") & (${date_of_DEATH} < $pandemic)
*/


********************************************************************************
*																			   *
*			         Corr. Coeff. for Death Rate by Cause		    		   *
*																			   *
********************************************************************************

local full coviddeath cardiovasculardeath respiratorydeath tuberculosisdeath neoplasmsdeath ill_defineddeath digestivedeath diarrhoealdeath accidentsdeath selfharmdeath malariadeath hepatitisdeath genitourinarydeath unknown_feverdeath diadeath epilepsydeath sexualdeath vac_preventabledeath mendeath maternaldeath infectdeath

local full_wt coviddeath_wt cardiovasculardeath_wt respiratorydeath_wt tuberculosisdeath_wt neoplasmsdeath_wt ill_defineddeath_wt digestivedeath_wt diarrhoealdeath_wt accidentsdeath_wt selfharmdeath_wt malariadeath_wt hepatitisdeath_wt genitourinarydeath_wt unknown_feverdeath_wt diadeath_wt epilepsydeath_wt sexualdeath_wt vac_preventabledeath_wt mendeath_wt maternaldeath_wt infectdeath_wt

local full_pwt coviddeath_pwt cardiovasculardeath_pwt respiratorydeath_pwt tuberculosisdeath_pwt neoplasmsdeath_pwt ill_defineddeath_pwt digestivedeath_pwt diarrhoealdeath_pwt accidentsdeath_pwt selfharmdeath_pwt malariadeath_pwt hepatitisdeath_pwt genitourinarydeath_pwt unknown_feverdeath_pwt diadeath_pwt epilepsydeath_pwt sexualdeath_pwt vac_preventabledeath_pwt mendeath_pwt maternaldeath_pwt infectdeath_pwt

local adj_full adj_coviddeath adj_cardiovasculardeath adj_respiratorydeath adj_tuberculosisdeath adj_neoplasmsdeath adj_ill_defineddeath adj_digestivedeath adj_diarrhoealdeath adj_accidentsdeath adj_selfharmdeath adj_malariadeath adj_hepatitisdeath adj_genitourinarydeath adj_unknown_feverdeath adj_diadeath adj_epilepsydeath adj_sexualdeath adj_vacreventabledeath adj_mendeath adj_maternaldeath adj_infectdeath

local adj_full_wt adj_coviddeath_wt adj_cardiovasculardeath_wt adj_respiratorydeath_wt adj_tuberculosisdeath_wt adj_neoplasmsdeath_wt adj_ill_defineddeath_wt adj_digestivedeath_wt adj_diarrhoealdeath_wt adj_accidentsdeath_wt adj_selfharmdeath_wt adj_malariadeath_wt adj_hepatitisdeath_wt adj_genitourinarydeath_wt adj_unknown_feverdeath_wt adj_diadeath_wt adj_epilepsydeath_wt adj_sexualdeath_wt adj_vac_preventabledeath_wt adj_mendeath_wt adj_maternaldeath_wt adj_infectdeath_wt

local adj_full_p adj_coviddeath_p adj_cardiovasculardeath_p adj_respiratorydeath_p adj_tuberculosisdeath_p adj_neoplasmsdeath_p adj_ill_defineddeath_p adj_digestivedeath_p adj_diarrhoealdeath_p adj_accidentsdeath_p adj_selfharmdeath_p adj_malariadeath_p adj_hepatitisdeath_p adj_genitourinarydeath_p adj_unknown_feverdeath_p adj_diadeath_p adj_epilepsydeath_p adj_sexualdeath_p adj_vac_preventabledeath_p adj_mendeath_p adj_maternaldeath_p adj_infectdeath_p

local adj_full_pwt adj_coviddeath_pwt adj_cardiovasculardeath_pwt adj_respiratorydeath_pwt adj_tuberculosisdeath_pwt adj_neoplasmsdeath_pwt adj_ill_defineddeath_pwt adj_digestivedeath_pwt adj_diarrhoealdeath_pwt adj_accidentsdeath_pwt adj_selfharmdeath_pwt adj_malariadeath_pwt adj_hepatitisdeath_pwt adj_genitourinarydeath_pwt adj_unknown_feverdeath_pwt adj_diadeath_pwt adj_epilepsydeath_pwt adj_sexualdeath_pwt adj_vac_preventabledeath_pwt adj_mendeath_pwt adj_maternaldeath_pwt adj_infectdeath_pwt

************************* to produce month-level coeff. ************************
use "$input/using_${using}/cod_Menon_pwt.dta", clear
keep `full' ${date_of_DEATH}
eststo clear
estpost cor `full'
esttab using "$output/corr.csv", unstack not noobs compress replace

********************************************************************************
*																			   *
*			        		 Table 1 - excess death 			    		   *
*																			   *
********************************************************************************

/*
*********************** summary table - with 2021 ******************************
********************************* method 1 *************************************
use "$input/using_${using}/cod_Menon_pwt.dta", clear
g year = year(${date_of_DEATH})
** collapse by year
preserve
collapse (sum) death `full', by(year) 
merge 1:1 year using "$input/raw_income_pyramids/using_${using}/collapsed_year.dta"
export excel using "$output/dr.xlsx", sheet("raw_data") sheetmodify firstrow(variables)
restore
collapse (sum) adj_death_pwt `adj_full_pwt', by(year)
export excel using "$output/dr.xlsx", sheet("raw_data") sheetmodify cell(A13) firstrow(variables)

use "$input/using_${using}/cod_Menon_wt.dta", clear
g year = year(${date_of_DEATH})
drop if year == 2021
collapse (sum) death_wt `full_wt', by(year)
export excel using "$output/dr.xlsx", sheet("raw_data") sheetmodify cell(A5) firstrow(variables)

use "$input/using_${using}/cod_Menon_p.dta", clear
g year = year(${date_of_DEATH})
drop if year == 2021
** we do not divide by 12 because that's death counts adjusted, not weights
collapse (sum) adj_death_p `adj_full_p', by(year)
export excel using "$output/dr.xlsx", sheet("raw_data") sheetmodify cell(A9) firstrow(variables)
*/



********************************* method 2 *************************************
use "$input/using_${using}/cod_Menon_pwt.dta", clear			
g year = year(${date_of_DEATH})

preserve
collapse (sum) death `full', by(year) 
merge 1:1 year using "$pre_input/raw_income_pyramids/using_${using}/collapsed_year2.dta"
// export excel using "$output/dr2-full.xlsx", sheet("raw_data") sheetreplace firstrow(variables) replace
export excel using "$output/dr2-full.xlsx", sheet("raw_data") firstrow(variables) replace

restore
preserve
collapse (sum) adj_death_pwt `adj_full_pwt', by(year)
export excel using "$output/dr2-full.xlsx", sheet("raw_data") sheetmodify cell(A16) firstrow(variables)

use "$input/using_${using}/cod_Menon_pwt.dta", clear
g year = year(${date_of_DEATH})
collapse (sum) death_pwt `full_pwt', by(year)
export excel using "$output/dr2-full.xlsx", sheet("raw_data") sheetmodify cell(A6) firstrow(variables)

use "$input/using_${using}/cod_Menon_p.dta", clear
g year = year(${date_of_DEATH})
collapse (sum) adj_death_p `adj_full_p', by(year)
export excel using "$output/dr2-full.xlsx", sheet("raw_data") sheetmodify cell(A11) firstrow(variables)
restore

if ("${date_of_DEATH}" == "mid_dor"){
	use "$input/using_${using}/cod_Menon_pwt.dta", clear			
	g year = year(${date_of_DEATH})
	
	preserve
	local varlist death adj_death_pwt death_pwt adj_death_p `full' `adj_full_pwt' `full_pwt' `adj_full_p'
	foreach v in `varlist'{
		replace `v' = `v'*1.2 if year == 2021
	}
	collapse (sum) death `full', by(year) 
	merge 1:1 year using "$pre_input/raw_income_pyramids/using_${using}/collapsed_year2.dta"
	export excel using "$output/dr2-full.xlsx", sheet("raw_data_full2021") sheetreplace firstrow(variables)
	
	restore
	collapse (sum) adj_death_pwt `adj_full_pwt', by(year)
	export excel using "$output/dr2-full.xlsx", sheet("raw_data_full2021") sheetmodify cell(A16) firstrow(variables)
	
	use "$input/using_${using}/cod_Menon_pwt.dta", clear
	g year = year(${date_of_DEATH})
	collapse (sum) death_pwt `full_pwt', by(year)
	export excel using "$output/dr2-full.xlsx", sheet("raw_data_full2021") sheetmodify cell(A6) firstrow(variables)
	
	use "$input/using_${using}/cod_Menon_p.dta", clear
	g year = year(${date_of_DEATH})
	** we do not divide by 12 because that's death counts adjusted, not weights
	collapse (sum) adj_death_p `adj_full_p', by(year)
	export excel using "$output/dr2-full.xlsx", sheet("raw_data_full2021") sheetmodify cell(A11) firstrow(variables)
}

/*
*********************** summary table - without p ******************************
********************************* method 2 *************************************

use "$input/using_${using}/cod_Menon_wt.dta", clear			
g year = year(${date_of_DEATH})
drop if year == 2021
** collapse by year
preserve
collapse (sum) death `full', by(year) 
merge 1:1 year using "$input/raw_income_pyramids/using_${using}/collapsed_year2.dta"
export excel using "$output/dr2-without_p.xlsx", sheet("raw_data") sheetmodify firstrow(variables)
restore
collapse (sum) adj_death_wt `adj_full_wt', by(year)
export excel using "$output/dr2-without_p.xlsx", sheet("raw_data") sheetmodify cell(A13) firstrow(variables)

use "$input/using_${using}/cod_Menon_wt.dta", clear
g year = year(${date_of_DEATH})
drop if year == 2021
collapse (sum) death_wt `full_wt', by(year)
export excel using "$output/dr2-without_p.xlsx", sheet("raw_data") sheetmodify cell(A5) firstrow(variables)

use "$input/using_${using}/cod_Menon.dta", clear
g year = year(${date_of_DEATH})
drop if year == 2021
** we do not divide by 12 because that's death counts adjusted, not weights
collapse (sum) adj_death `adj_full', by(year)
export excel using "$output/dr2-without_p.xlsx", sheet("raw_data") sheetmodify cell(A9) firstrow(variables)

*/

/*
egen other_wt = rowtotal(`full_wt')
replace other_wt = death_wt-other_wt
egen other = rowtotal(`full')
replace other = death-other
egen adj_other_pwt = rowtotal(`adj_full_pwt')
replace adj_other_pwt = adj_death_pwt-adj_other_pwt
egen adj_other_p = rowtotal(`adj_full_p')
replace adj_other_p = adj_death_p-adj_other_p
*/
