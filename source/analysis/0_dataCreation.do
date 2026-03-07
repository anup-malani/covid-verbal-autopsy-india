


global keep20182021 1 // drop deaths of uninterested dates from VA
global mergeIncPyramid 1 // Finding wt for VA 
global death_rate 1 // compute overall death rate



if($keep20182021){
	
	use "$pre_input/all_death_with_va_tagged", clear
		
	drop if _merge_income_pyramid==1 | _merge_income_pyramid==2 
			
	****** only keep those ${date_of_DEATH} within 2018-2021
	drop if ${date_of_DEATH}_m < 696 | ${date_of_DEATH}_m > 743
	****** only keep those dod_phone within 2018-2021
	* drop if dod_phone_m < 696 | dod_phone_m > 743
	
	save "$input/using_${using}/va.dta", replace
}


if($mergeIncPyramid){
	use "$input/using_${using}/va.dta", clear
	
	ren ${date_of_DEATH} msc
	merge m:1 hh_id msc using "$pre_input/raw_income_pyramids/using_${using}/hh_wt.dta", keep(master match) gen(_merge_hh_wt)

	* merge m:1 stratum msc using "$pre_input/raw_income_pyramids/using_${using}/stratum_wt.dta", keep(master match) gen(_merge_stratum_wt)
	
	ren msc ${date_of_DEATH}
	   
	g wt = hh_wt 
	* replace wt = stratum_wt if mi(wt)
		
	save "$input/using_${using}/va_wt.dta", replace
	
	use "$pre_input/raw_income_pyramids/using_${using}/collapsed_panel.dta", clear
	g month_wt = sampleN_wt/sampleN
	ren msc ${date_of_DEATH}
	merge 1:m ${date_of_DEATH} using "$input/using_${using}/va_wt.dta", keep(using match) gen(_merge_collapsed_panel)
	replace wt = month_wt if mi(wt)
	
	save "$input/using_${using}/va_merged_sampleN.dta", replace
}


if($death_rate){
	global weight_VA_data_path "$input/using_${using}"
	global weight_VA_data_name "va_merged_sampleN"
	
	use "$weight_VA_data_path/$weight_VA_data_name", clear
	
	* global cause
	global cause
	global wt wt
	global created_multi 0 // does not use created multipliers
	global alt_panel 0
	do "$code/calc_dr.do"
	*save "$input/using_${using}/collapsed.dta", replace
	*** theoretically the same to "$input/using_${using}/collapsed_wt.dta" created by 0.5_BalancingTest.do
	save "$input/using_${using}/collapsed_wt.dta", replace
	*save "$input/using_${using}/collapsed_min.dta", replace
}

