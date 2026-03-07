if(!${created_multi}){	
	
	preserve
	clear
	set obs 1
	g touch=.
	save "$input/using_${using}/multiplier", replace
	restore
	
	global method 5  // assuming a 32 full-report period
	
	replace ${wt}=0 if id == .
	g n=!mi(id)
	egen ff_${cause}_death = total(n), by (${date_of_DEATH}_m new_dor_m)	
	if ("${cause}" != "") {
		g ff_${cause}_${wt} = ${cause} * ${wt}
		egen ff_${cause}_death_${wt} = total(ff_${cause}_${wt}), by (${date_of_DEATH} new_dor_m)
	} 
	else {
		egen ff_${cause}_death_${wt} = total(${wt}), by (${date_of_DEATH} new_dor_m)
	}
	collapse (mean) ff_${cause}_death ff_${cause}_death_${wt} sampleN sampleN_wt, by (${date_of_DEATH}_m new_dor_m)
	drop if mi(new_dor_m) | mi(${date_of_DEATH}_m)

	** generate adjusted death count
	* numerator = how many deaths you would see if you could observe deaths for the infinite future 	* 
	
	g f_${cause}_death = ff_${cause}_death		
	if($method == 4){
		if ("${date_of_DEATH}" == "dod_censored"){
			replace f_${cause}_death = . if !inrange(new_dor_m, ${date_of_DEATH}_m, ${date_of_DEATH}_m+24) // or 36
		} 
	}
	if ($method == 5){
		replace f_${cause}_death = . if !inrange(new_dor_m, ${date_of_DEATH}_m, ${date_of_DEATH}_m+32)
	}
	by ${date_of_DEATH}_m: egen numerator = sum(f_${cause}_death) 
	* g adj_${cause}death =.
	* g adj_${cause}death_${wt} =.
	
	forvalues i=0/47{
		preserve
		* compute the avg_multiplier for Jan 2018 
		local j 48-`i'
		local j_str "`=`j''"
		replace f_${cause}_death = . if !inrange(new_dor_m, ${date_of_DEATH}_m, ${date_of_DEATH}_m-1+`j') 
		* how many deaths you actually see through Dec 2021
		by ${date_of_DEATH}_m: egen denominator`j_str' =  sum(f_${cause}_death)
		by ${date_of_DEATH}_m: g fraction`j_str' = numerator/denominator`j_str'
		
		* on what months do we take the average?
		** only keep multiplier for months where the fraction can be calculated completely
		*** eliminate fractions that have incomplete numerator

		* in practice, the maximum difference between new_dor_m and ${date_of_DEATH}_m is 
			// 32 for mid_dor 
			// 47 for dod_censored
		** assume that with dod_censored, all deaths are reported within 47 months
			* we observe all deaths happening only in Jan 2018
		** assume that with mid_dor, all deaths are reported with 32 months
			* we observe all deaths happening only in Jan 2018, ..., Apr 2019
		
		*************** method 1: underestimation for both mid_dor and dod_censored, but use the most of our data
		if($method == 1){
			replace fraction`j_str' =. if !inrange(${date_of_DEATH}_m, 696, 696+47-`j') 
		}
			// multiplier for Jan 2018 is absent
			// multiplier for Feb 2018 takes the average over one month: Jan 2018
			// multiplier for Mar 2018 takes the average over two months: Jan 2018, Feb 2018
			// ...
			// multiplier for Dec 2022 takes the average over 47 months: Jan 2018 - Nov 2022
			// underestimating multipliers, because 
				// when using dod_censored: we do not observe all deaths happenning in Feb 2018, Mar 2018, ...
				// when using mid_dor: we do not observe all deaths happening in May 2019, Jun 2019, ...
				// consider this simplified example in the study. 
					// In Oct 2022, there are 3 deaths in the real world. 
					// We observe 2 deaths, one reported in Oct and one reported in Nov.
					// In Nov 2022, there is 1 death reported in Dec. No death in Dec 2022.
					// We want to find the multiplier for Nov 2022, 1 month before the end of the survey.
					// We take the average over months including Oct 2022. 
					// In our data, 100% of the deaths are reported in a month based on the fraction from Oct. 
					// So the reciporal from Oct that contributes to the multiplier for Nov 2022 is 1.
					// But in the real world, only 2/3 of the deaths in Oct are reported with a month. 
					// The real-world multiplier for Nov 2022 should be 3/2.
					// So with this approach, the multiplier is underestimating.
		

		*************** method 2: follows the description in our email at 11/08/2023
							// only underestimation for dod_censored
		if($method == 2){ 
			if ("${date_of_DEATH}" == "mid_dor"){
				replace fraction`j_str' =. if !inrange(${date_of_DEATH}_m,696,696+15) 
				// multiplier for every month from Jan 2019 to Oct 2021 takes the average over first 16 months
				// no underestimation if we assume that we observe all deaths happening only in Jan 2018, ..., Apr 2019
			} 
			if ("${date_of_DEATH}" == "dod_censored"){
				replace fraction`j_str' =. if !inrange(${date_of_DEATH}_m, 696,696+48-`j') 
				// multiplier for every month j takes the average over Jan 2018 - j
				// unavoidably underestimate, for the same reason as in method 1
			} 
		}

		*************** method 3: no underestimation at all, uses very little data
		if($method == 3){
			if ("${date_of_DEATH}" == "mid_dor"){
				replace fraction`j_str' =. if !inrange(${date_of_DEATH}_m, 696, 696+15) 
				// same as to method 2, no underestimation
			} 
			if ("${date_of_DEATH}" == "dod_censored"){
				replace fraction`j_str' =. if !inrange(${date_of_DEATH}_m, 696, 696) 
				// no underestimation under the assumption that we observe all deaths happening only in Jan 2018
				// disadvantage: lack of data
			} 
		}
		
		if($method == 4){
			if ("${date_of_DEATH}" == "mid_dor"){
				replace fraction`j_str' =. if !inrange(${date_of_DEATH}_m, 696, 696+15) 
				// same as to method 2, no underestimation
			} 
			if ("${date_of_DEATH}" == "dod_censored"){
				replace fraction`j_str' =. if !inrange(${date_of_DEATH}_m, 696, 696+23) // or 11
			} 
		} // issues: jump at Jan 2020 and missing too many deaths beyond the 24 month period

		if($method == 5){
			replace fraction`j_str' =. if !inrange(${date_of_DEATH}_m, 696, 696+15) 
		} 

		
		save "$input/temp", replace

		
		duplicates drop ${date_of_DEATH}_m, force
		g n = !mi(fraction`j_str')
		egen count_of_fraction_used = sum(n)
		egen avg_multiplier`j_str' = mean(fraction`j_str')
		g fraction = fraction`j_str'
		keep avg_multiplier`j_str' count_of_fraction_used fraction
		g multiplier = avg_multiplier`j_str'
		g multiplier_index = `j_str'
		g ${date_of_DEATH}_m = `i'+696
		format ${date_of_DEATH}_m %tm
		duplicates drop avg_multiplier`j_str', force
		append using "$input/using_${using}/multiplier"
		drop if mi(${date_of_DEATH}_m)
		save "$input/using_${using}/multiplier", replace
		restore 
	}
	
	
	use "$weight_VA_data_path/$weight_VA_data_name", clear
	if($alt_panel){
		if("$panel_name" == "income"){
			local grp incquartile
		} 
		if("$panel_name" == "age"){
			local grp agegrp
		}
		if("$panel_name" == "region"){
			local grp region_type
		}
		if("$panel_name" == "zone"){
			local grp zone
		}
		if("$panel_name" == "state"){
			local grp state
		}
		if("$panel_name" == "year_age_income_sex_region_hr"){
			local grp agegrp incquartile region_type sex hr_code
		}
	}
	else {
		local grp
	}
	if ("${cause}" != "") {
		g n=${cause}
		* g n=!mi(id)
		g ff_${cause}_${wt} = ${cause} * ${wt}
		collapse (sum) ${cause}death = n ${cause}death_${wt} = ff_${cause}_${wt} (mean) sampleN sampleN_wt, by (`grp' ${date_of_DEATH})
	} 
	else {
		g n=1
		collapse (sum) ${cause}death = n ${cause}death_${wt} = ${wt} (mean) sampleN sampleN_wt, by (`grp' ${date_of_DEATH})
	}
	g ${cause}dr = ${cause}death/sampleN
	if("${wt}"=="p"){
		g ${cause}dr_${wt} = ${cause}death_${wt}/sampleN
	}
	else {
		g ${cause}dr_${wt} = ${cause}death_${wt}/sampleN_wt
	}
	replace ${cause}dr = 0 if mi(${cause}death)
	replace ${cause}death = 0 if mi(${cause}death)
	replace ${cause}dr_${wt} = 0 if mi(${cause}death_${wt})
	replace ${cause}death_${wt} = 0 if mi(${cause}death_${wt})
	cap g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	format ${date_of_DEATH} %td
	
	merge 1:1 ${date_of_DEATH}_m using "$input/using_${using}/multiplier", gen(_multiplier_merging)
	
	cap g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	g adj_${cause}death =.
	g adj_${cause}death_${wt} =.
	forvalues i=0/47{
		local j 48-`i'
		local j "`=`j''"
		replace adj_${cause}death = ${cause}death*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		replace adj_${cause}death_${wt} = ${cause}death_${wt}*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
	}
	** generate adjusted death rates
	g adj_${cause}dr = adj_${cause}death/sampleN
	if("${wt}"=="p"){
		g adj_${cause}dr_${wt} = adj_${cause}death_${wt}/sampleN
	}
	else {
		g adj_${cause}dr_${wt} = adj_${cause}death_${wt}/sampleN_wt
	}
	replace adj_${cause}dr_${wt} = . if sampleN_wt == 0

	
	** labeling
	label variable ${cause}death "death count ${cause}"
	label variable ${cause}death_${wt} "death weight ${cause}"
	label variable ${cause}dr "death rate ${cause}"
	label variable ${cause}dr_${wt} "weighted death rate ${cause}"
	label variable adj_${cause}death "adjusted death count ${cause}"
	label variable adj_${cause}death_${wt} "adjusted death weight ${cause}"
	label variable adj_${cause}dr "adjusted death rate ${cause}"
	label variable adj_${cause}dr_${wt} "adjusted weighted death rate ${cause}"
	label variable sampleN "sample size"
	label variable sampleN_wt "sample weight"
	
	drop if mi(${date_of_DEATH})
}

if(${created_multi}){
	replace ${wt}=0 if id == .
	
	if($alt_panel){
		if("$panel_name" == "income"){
			local grp incquartile
		} 
		if("$panel_name" == "age"){
			local grp agegrp
		}
		if("$panel_name" == "region"){
			local grp region_type
		}
		if("$panel_name" == "zone"){
			local grp zone
		}
		if("$panel_name" == "state"){
			local grp state
		}
	}

	
	if ("${cause}" != "") {
		g n=${cause}
		* g n=!mi(id)
		g ff_${cause}_${wt} = ${cause} * ${wt}
		collapse (sum) ${cause}death = n ${cause}death_${wt} = ff_${cause}_${wt}, by (`grp' ${date_of_DEATH})
		/*
		egen ${cause}death_${wt} = total(ff_${cause}_${wt}), by (`grp' ${date_of_DEATH})
		*/
	} 
	else {
		g n=1
		collapse (sum) ${cause}death = n ${cause}death_${wt} = ${wt}, by (`grp' ${date_of_DEATH})
		/*egen ${cause}death_${wt} = total(${wt}), by (`grp' ${date_of_DEATH})*/
	}
	
	* egen ${cause}death = total(n), by (`grp' ${date_of_DEATH})
	* collapse (mean) ${cause}death ${cause}death_${wt} ${cause}dr ${cause}dr_${wt} sampleN sampleN_wt, by (`grp' ${date_of_DEATH})
	
	if($alt_panel){
		g msc = ${date_of_DEATH}
		merge 1:1 msc `grp' using "$pre_input/raw_income_pyramids/using_$using/collapsed_panel_${panel_name}.dta", keep(master match) 
		save "$input/temp", replace
		use "$weight_VA_data_path/collapsed_${wt}.dta", clear
		keep ${date_of_DEATH} avg*
		merge 1:m ${date_of_DEATH} using "$input/temp.dta", keep(using match) nogenerate 
	}
	else {
		merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/collapsed_${wt}.dta", nogenerate
		
	}
	
	g ${cause}dr = ${cause}death/sampleN
	if("${wt}"=="p"){
		g ${cause}dr_${wt} = ${cause}death_${wt}/sampleN
	}
	else {
		g ${cause}dr_${wt} = ${cause}death_${wt}/sampleN_wt
	}
	
	replace ${cause}dr = 0 if mi(${cause}death)
	replace ${cause}death = 0 if mi(${cause}death)
	replace ${cause}dr_${wt} = 0 if mi(${cause}death_${wt})
	replace ${cause}death_${wt} = 0 if mi(${cause}death_${wt})
	

	cap g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	g adj_${cause}death =.
	g adj_${cause}death_${wt} =.
	forvalues i=0/47{
		local j 48-`i'
		local j "`=`j''"
		replace adj_${cause}death = ${cause}death*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		replace adj_${cause}death_${wt} = ${cause}death_${wt}*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
	}
	g adj_${cause}dr = adj_${cause}death/sampleN
	if("${wt}"=="p"){
		g adj_${cause}dr_${wt} = adj_${cause}death_${wt}/sampleN
		replace adj_${cause}dr_${wt} = . if sampleN == 0
	}
	else {
		g adj_${cause}dr_${wt} = adj_${cause}death_${wt}/sampleN_wt
		replace adj_${cause}dr_${wt} = . if sampleN_wt == 0
	}
	
	drop ${date_of_DEATH}_m
	
	label variable ${cause}death "death count ${cause}"
	label variable ${cause}death_${wt} "death weight ${cause}"
	label variable ${cause}dr "death rate ${cause}"
	label variable ${cause}dr_${wt} "weighted death rate ${cause}"
	label variable adj_${cause}death "adjusted death count ${cause}"
	label variable adj_${cause}death_${wt} "adjusted death weight ${cause}"
	label variable adj_${cause}dr "adjusted death rate ${cause}"
	label variable adj_${cause}dr_${wt} "adjusted weighted death rate ${cause}"
	label variable sampleN "sample size"
	label variable sampleN_wt "sample weight"
	
	drop if mi(${date_of_DEATH})
}

