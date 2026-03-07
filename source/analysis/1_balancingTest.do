
global merge_HH_variables 1 // Producing HH variables // propensity score for balancing test
local lhs_var va
	global probit_regression_output 1
	global probit_score_generation 1
global compute_overall_death_rate 1 // compute overall death rate
global investigate_dups 0 // Investigate duplicates -- dont affect later data
								

if($merge_HH_variables){
	use "$pre_input/all_death_with_va_tagged", clear
	g va = _merge_income_pyramid==3 | _merge_income_pyramid==4 | _merge_income_pyramid==5
	merge m:1 hh_id using "$pre_input/CPHS/all_latest_HH", keep(master match) nogen
	
	cap drop _merge _merge_income_pyramid
	
	*** coding for fixed effect in probit regression 
	encode stratum, gen(nstratum)
	des stratum nstratum
	label list nstratum
	
	*** coding for fixed effect in probit regression 
	encode hr, gen(nhr)
	des nhr
	label list nhr
	
	** extract the weight for each deceased (mostly average HH wt at new_dor)
	merge 1:1 hh_id mem_id using "$pre_input/raw_income_pyramids/all_death_wt", gen(_merge_death_wt)
	
	g va_wt = va*wt
	
	cap drop year
	g year = year(${date_of_DEATH})
	
	save "$input/for_balancing_test", replace
}



if($probit_regression_output){
	use  "$input/for_balancing_test", clear
	
	eststo m0: probit `lhs_var' ppl_HH children_HH adult_age_HH upper_caste_HH backward_caste_HH complete_8th_HH complete_10th_HH complete_12th_HH male_HH unemployed_HH out_of_LF_HH healthy_HH mobile_HH lit_HH hindu_HH muslim_HH rural_HH i.year wt // I added i.year and wt as RHS var
	* outreg2 using "$output/stratum_FE_results", excel
	
	eststo m1: probit `lhs_var' ppl_HH children_HH adult_age_HH upper_caste_HH backward_caste_HH complete_8th_HH complete_10th_HH complete_12th_HH male_HH unemployed_HH out_of_LF_HH healthy_HH mobile_HH lit_HH hindu_HH muslim_HH i.year wt i.nstratum // do not include rural_HH and states
	* outreg2 using "$output/stratum_FE_results", excel
	
	eststo m2: probit `lhs_var' ppl_HH children_HH adult_age_HH upper_caste_HH backward_caste_HH complete_8th_HH complete_10th_HH complete_12th_HH male_HH unemployed_HH out_of_LF_HH healthy_HH mobile_HH lit_HH hindu_HH muslim_HH i.year wt i.nhr#i.rural_HH // do not include states
	* outreg2 using "$output/stratum_FE_results", excel append
	
	etable, estimates(m0 m1 m2) title(Balancing test) cstat(_r_b, nformat(%9.4f)) cstat(_r_p, nformat(%9.4f)) showstars showstarsnote mstat(N) col(index) export("$output/balance_regression_`lhs_var'.xlsx", replace) // balacing test results
	
	eststo clear	
}

if($probit_score_generation){
	eststo clear
	
	local FE_options i.nstratum i.nhr#i.rural_HH
	
	local i=3 // start counting from column 3
	
	foreach fe in `FE_options'{
		
		di "model m`i'"
		
		use  "$input/for_balancing_test", clear
		
		
		* old method
		* qui: probit `lhs_var' ppl_HH children_HH adult_age_HH upper_caste_HH backward_caste_HH complete_8th_HH complete_10th_HH complete_12th_HH male_HH unemployed_HH out_of_LF_HH healthy_HH mobile_HH lit_HH hindu_HH muslim_HH `fe'
		* new method
		qui: probit `lhs_var' ppl_HH children_HH adult_age_HH upper_caste_HH backward_caste_HH complete_8th_HH complete_10th_HH complete_12th_HH male_HH unemployed_HH out_of_LF_HH healthy_HH mobile_HH lit_HH hindu_HH muslim_HH i.year wt `fe'
		
		predict prob_`lhs_var'

		******** generate non_response_wt
		g p_dead = 1/prob_`lhs_var'
		replace p_dead = 1/(1-prob_`lhs_var') if !`lhs_var'
		
		********* generate non_response_wt for those observations 
		********* whose reponse is perfectly predicted by i.nstratum
		if("`fe'"=="i.nstratum"){
			g n = 1
			bys nstratum: egen total_count_in_stratum = sum(n)
			bys nstratum: egen success_count_in_stratum = sum(va)
			g perfect_predict_success = total_count_in_stratum == success_count_in_stratum
			g perfect_predict_failure = success_count_in_stratum == 0
			replace p_dead = 1 if perfect_predict_success
			replace p_dead = 0 if perfect_predict_failure
		} 
		else {
			g n = 1
			bys nhr rural_HH: egen total_count_in_hr_rural = sum(n)
			bys nhr rural_HH: egen success_count_in_hr_rural = sum(va)
			g perfect_predict_success = total_count_in_hr_rural == success_count_in_hr_rural
			g perfect_predict_failure = success_count_in_hr_rural == 0
			replace p_dead = 1 if perfect_predict_success
			replace p_dead = 0 if perfect_predict_failure			
		}
		
		***** Test #2: Are the wts multiplied by p_dead among va equal to weights from CPHS unadjusted 
			
		g p = p_dead // later we will just refer to this as p
		
		if("`fe'"=="i.nstratum"){
			
			g s = 1
			g va_wt_ps = va_wt * p_dead

			egen cphs_dead_wt = sum(wt)
			egen va_dead_wt = sum(va_wt)
			egen va_dead_wt_ps = sum(va_wt_ps)
			su cphs_dead_wt va_dead_wt va_dead_wt_ps
			// Passes test: sum of ps adjusted weights for va==1 sample is same as sum of raw weights for cphs dead sample
			
			// Do test by year
			drop cphs_dead_wt va_dead_wt va_dead_wt_ps
			sort year
			by year: egen cphs_dead_wt = sum(wt)
			by year: egen va_dead_wt = sum(va_wt)
			by year: egen va_dead_wt_ps = sum(va_wt_ps)
			by year: su cphs_dead_wt va_dead_wt va_dead_wt_ps
			// Passes test by year! 
		
		}
		
		*bys stratum: egen cphs_dead = sum(s)  
		*g p_dead_`lhs_var' = `lhs_var' * p_dead
		** total p_dead from va
		*egen `lhs_var'_dead_ps = sum(p_dead_`lhs_var') 
		*bys stratum: egen `lhs_var'_dead_ps = sum(p_dead_`lhs_var') 
		*g p_dead_ps_adj = p_dead * (cphs_dead/`lhs_var'_dead_ps)  
		*g p = p_dead_ps_adj
				
		************** test **************
		* preserve
		* drop if !va
		* egen total_p_dead_ps_adj = sum(p_dead_ps_adj) // we want 30447
		* list total_p_dead_ps_adj in 1
		* restore
		**********************************
	
		***** Test #1: Do we get balance if we use prop score weights?
		
		qui{
		eststo m`i': probit `lhs_var' ppl_HH children_HH adult_age_HH upper_caste_HH backward_caste_HH complete_8th_HH complete_10th_HH complete_12th_HH male_HH unemployed_HH out_of_LF_HH healthy_HH mobile_HH lit_HH hindu_HH muslim_HH i.year wt `fe' [pw=p_dead] 
		}
		
		if("`fe'"=="i.nstratum"){ // save prop score for just the stratum fe case
			label var p_dead "Prop score adj (1/p) (no CPHS/VA scaling)"
			drop *dor* sampleN* *wt
			*label var p "P after CPHS/VA scaling (p)"
			* twoway scatter p_dead p if va, mcolor(%30) title("Propensity scores within VA sample, LHS = `lhs_var'")
			*graph save "$output/p_score_distribution.gph", replace
			merge 1:1 hh_id mem_id using "$input/using_${using}/va_merged_sampleN.dta", keep (using match) gen(_merge_pwt)
			capture drop _merge_pwt n
			g pwt = p_dead * wt
			save "$input/using_${using}/va_merged_sampleN_pwt.dta", replace
		}
		
		local i = `i'+1
		
	}
	
	// Export results of Test #1: do ps weights generate balance?
	etable, estimates(m3 m4) title("Balancing test") cstat(_r_b, nformat(%9.4f)) cstat(_r_p, nformat(%9.4f)) showstars showstarsnote mstat(N) col(index) export("$output/balance_regression_adj_`lhs_var'.xlsx", replace) 
	eststo clear
	
}


if($compute_overall_death_rate){
	
	global weight_VA_data_path "$input/using_${using}"
	global weight_VA_data_name "va_merged_sampleN_pwt"
	
	global cause
	global alt_panel 0
	global created_multi 0 // does not use created multipliers
	
	/*
	use "$weight_VA_data_path/$weight_VA_data_name", clear
	global wt wt
	do "$code/calc_dr.do"
	save "$weight_VA_data_path/collapsed_wt.dta", replace
	*/
	use "$weight_VA_data_path/$weight_VA_data_name", clear
	global wt p
	*keep if state == "Karnataka"
	do "$code/calc_dr.do"
	save "$weight_VA_data_path/collapsed_p.dta", replace
	
	use "$weight_VA_data_path/$weight_VA_data_name", clear
	global wt pwt
	*keep if state == "Karnataka"
	do "$code/calc_dr.do"
	save "$weight_VA_data_path/collapsed_pwt.dta", replace

}
********************* compute death rate by cause ******************************

global death_rate_cod 1

if($death_rate_cod){
	global weight_VA_data_path "$input/using_${using}"
	*global weight_VA_data_name "va_merged_sampleN_min"
	global weight_VA_data_name "va_merged_sampleN"
	
	use "$weight_VA_data_path/$weight_VA_data_name", clear
	
	global cause 
	global wt wt
	global created_multi 1 // use created multipliers
	global alt_panel 0
	do "$code/breakdown_cod.do"
	save "$weight_VA_data_path/cod_Menon.dta", replace
}


global compute_bycause_death_rate 1

if($compute_bycause_death_rate){
	global weight_VA_data_path "$input/using_${using}"
	global weight_VA_data_name "va_merged_sampleN_pwt"
	
	global cause
	global alt_panel 0
	global created_multi 1 // use created multipliers
	
	use "$weight_VA_data_path/$weight_VA_data_name", clear
	global wt wt
	*keep if state == "Karnataka"
	do "$code/breakdown_cod.do"
	save "$weight_VA_data_path/cod_Menon_wt.dta", replace
	
	use "$weight_VA_data_path/$weight_VA_data_name", clear
	global wt p
	*keep if state == "Karnataka"
	do "$code/breakdown_cod.do"
	save "$weight_VA_data_path/cod_Menon_p.dta", replace
	
	use "$weight_VA_data_path/$weight_VA_data_name", clear
	global wt pwt
	*keep if state == "Karnataka"
	do "$code/breakdown_cod.do"
	save "$weight_VA_data_path/cod_Menon_pwt.dta", replace	
}


if($investigate_dups){
	** having all VA observations
	** including those with no cod identified and those with zero weight
	
	use "$input/using_$using/identified_va_merged_sampleN.dta", clear
	g cause_of_death = ""
	foreach v in covid cardiovascular respiratory tuberculosis neoplasms ill_defined digestive diarrhoeal accidents selfharm malaria hepatitis genitourinary unknown_fever dia epilepsy sexual vac_preventable men maternal infect{
		replace cause_of_death = "`v'" if `v'
	}
	duplicates tag hh_id ${date_of_DEATH}, gen(num_dup)
	/*
	duplicates report hh_id ${date_of_DEATH}
	Duplicates in terms of hh_id ${date_of_DEATH}
	
--------------------------------------
   Copies | Observations       Surplus
----------+---------------------------
        1 |        18937             0
        2 |         1092           546
        3 |          141            94
        4 |           72            54
        5 |            5             4
        6 |            6             5
        7 |            7             6
--------------------------------------

	*/
	preserve
	keep if num_dup>0
	graph hbar (count), over(cause_of_death, sort(1) descending) title("Cause of death for HHs with multiple deaths per month")
	graph export "$output/barplot_cod_duplicates.png", replace
	
	restore
	by hh_id ${date_of_DEATH} cause_of_death, sort: gen nvals = _n == 1
	by hh_id ${date_of_DEATH}: replace nvals = sum(nvals)
	by hh_id ${date_of_DEATH}: replace nvals = nvals[_N]
	label var nvals "Number of distinct causes of death per HH" 
	duplicates drop hh_id ${date_of_DEATH}, force
	
	twoway histogram nvals, discrete gap(15) title("Cause of death for all HHs") xlabel(1 2 3)
	graph export "$output/distinct_cod_per_HH_${date_of_DEATH}_all.png", replace
	
	keep if num_dup>0
	twoway histogram nvals, discrete gap(15) title("Cause of death for HHs with multiple deaths per month") xlabel(1 2 3)
	graph export "$output/distinct_cod_per_HH_${date_of_DEATH}_duplicates.png", replace

}

