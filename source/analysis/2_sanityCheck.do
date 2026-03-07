
global death_count_by_diff_date 0
global yearly_table 1

if($death_count_by_diff_date){
	
	cap restore 
	
	use "$input/using_${using}/va_merged_sampleN", clear
	* use "$input/using_${using}/identified_va_merged_sampleN_pwt", clear
	g n = 1
	
	* g hh_dols_m_minus_wt_dols_m = hh_dols_m - wt_dols_m
	
	preserve
	
	**** CPHS report month (new_dor) and report month -2 (new_dor_minus_2) ****
	collapse (sum) death = n (mean) new_dor, by (new_dor_m)
	g new_dor_minus_2_m = new_dor_m - 2
	g new_dor_minus_2 = dofm(new_dor_minus_2_m)
	
	egen upper = max(death)
	g lower = 0
	
	local top = upper
	local top_lab = `top'-100
	
	* CPHS reported month (new_dor)
	twoway rarea upper lower new_dor ///
		if new_dor >= $event2 & new_dor <= $event3, bcolor(gs14)  || ///
		line death new_dor, ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in VA")) ///
		xtitle("CPHS Date (Month of Report)") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/death_count_DOR.png", replace
	
	* CPHS reported month - 2 (new_dor_minus_2)
	twoway rarea upper lower new_dor_minus_2 ///
		if new_dor_minus_2 >= $event2 & new_dor_minus_2 <= $event3, bcolor(gs14)  || ///
		line death new_dor_minus_2, ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in VA")) ///
		xtitle("CPHS Date - 2 (Month of Report - 2)") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/death_count_DOR_minus_2.png", replace
	
	**** VA's original DOD (in-person, before phone survey) ****
	restore 
	
	preserve
	collapse (sum) death = n, by(dod_in_person)
	
	egen upper = max(death)
	g lower = 0
	
	local top = upper
	local top_lab = `top'-100
	
	twoway rarea upper lower dod_in_person ///
		if dod_in_person >= $event2 & dod_in_person <= $event3, bcolor(gs14)  || ///
		line death dod_in_person, ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in VA")) ///
		xtitle("VA DOD (In Person)") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/death_count_VA_in_person.png", replace
	
	**** VA's imputed DOD (in-person, impute if DOD > DOR) ****
	restore 
	
	g dod_in_person_imputed = new_dor 
	replace dod_in_person_imputed = dod_in_person if  dod_in_person < new_dor
	
	preserve
	
	collapse (sum) death = n, by (dod_in_person_imputed)
	
	egen upper = max(death)
	g lower = 0
	
	local top = upper
	local top_lab = `top'-100
	
	twoway rarea upper lower dod_in_person_imputed ///
		if dod_in_person_imputed >= $event2 & dod_in_person_imputed <= $event3, bcolor(gs14)  || ///
		line death dod_in_person_imputed, ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in VA")) ///
		xtitle("VA DOD (In-person), Imputed with DOR if DOD > DOR") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/death_count_VA_imputed_in_person.png", replace
	
	**** VA's earliest DOD ****
	restore 
	
	g early_dod = dod_phone 
	replace early_dod = dod_in_person if dod_phone > dod_in_person
	
	preserve
	
	collapse (sum) death = n, by (early_dod)
	
	egen upper = max(death)
	g lower = 0
	
	local top = upper
	local top_lab = `top'-100
	
	twoway rarea upper lower early_dod ///
		if early_dod >= $event2 & early_dod <= $event3, bcolor(gs14)  || ///
		line death early_dod, ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in VA")) ///
		xtitle("VA DOD (Earliest)") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/death_count_VA_early.png", replace
	
	**** VA's censored DOD (phone, impute if DOD > MID_DOR) ****
	restore 
	preserve
	
	collapse (sum) death = n, by (dod_censored)
	
	drop if mi(dod_censored)
	egen upper = max(death)
	g lower = 0
	
	local top = upper
	local top_lab = `top'-100
	
	twoway rarea upper lower dod_censored ///
		if dod_censored >= $event2 & dod_censored <= $event3, bcolor(gs14)  || ///
		line death dod_censored, ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in VA")) ///
		xtitle("VA DOD (Phone), Censored with MID_DOR if MID_DOR < DOD") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/death_count_VA_censored.png", replace
	
	**** VA's earliest imputed DOD (impute if DOD > DOR) ****
	restore 
	
	g early_dod_imputed = new_dor
	replace early_dod_imputed = early_dod if early_dod < new_dor
	
	preserve
		
	collapse (sum) death = n, by (early_dod_imputed)
	
	egen upper = max(death)
	g lower = 0
	
	local top = upper
	local top_lab = `top'-100
	
	twoway rarea upper lower early_dod_imputed ///
		if early_dod_imputed >= $event2 & early_dod_imputed <= $event3, bcolor(gs14)  || ///
		line death early_dod_imputed, ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in VA")) ///
		xtitle("VA DOD (Earliest), Imputed with DOR if DOD > DOR") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/death_count_VA_imputed_early.png", replace
	
	**** Midpoint btw report month and hh_dols ****
	restore 
	
	collapse (sum) death = n, by (mid_dor)
	
	drop if mi(mid_dor)
	egen upper = max(death)
	g lower = 0
	
	local top = upper
	local top_lab = `top'-100
	
	* CPHS reported month (new_dor)
	twoway rarea upper lower mid_dor ///
		if mid_dor >= $event2 & mid_dor <= $event3, ///
		bcolor(gs14)  || ///
		line death mid_dor, ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in VA")) ///
		xtitle("Midpoint between DOR and Last Response with someone in HH having Pos. Weight") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/death_count_mid_DOR_full.png", replace
	
	twoway rarea upper lower mid_dor ///
		if mid_dor >= $event2 & mid_dor <= $event3, ///
		bcolor(gs14)  || ///
		line death mid_dor if mid_dor > `=mdy(01,01,2018)', ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in VA")) ///
		xtitle("Midpoint between DOR and Last Response with someone in HH having Pos. Weight") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/death_count_mid_DOR.png", replace
			
}


if($yearly_table){
	
	use "$input/using_${using}/identified_va_merged_sampleN_pwt", clear
	
	g non_covid = !covid
	g n = 1
	
	g covid_p = covid*p
	g covid_wt = covid*wt
	g covid_pwt = covid*pwt
	
	g non_covid_p = non_covid*p
	g non_covid_wt = non_covid*wt
	g non_covid_pwt = non_covid*pwt
	
	collapse (sum) covid covid_p covid_wt covid_pwt non_covid non_covid_p non_covid_wt non_covid_pwt all=n all_p=p all_wt=wt all_pwt=pwt, by(${date_of_DEATH}) 
	
	merge 1:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_wt.dta", nogenerate
	
	ren ${date_of_DEATH} msc 
	
	merge 1:1 msc using "$pre_input/raw_income_pyramids/all_death_wt_collapsed", nogenerate
	
	ren msc ${date_of_DEATH}
	
	cap g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	
	local cause_list all covid non_covid
	
	foreach cause in `cause_list'{
		
		g adj_`cause'_p = .
		g adj_`cause'_pwt =.
		g adj_`cause' = .
		g adj_`cause'_wt = .
		
		forvalues i=0/47{
			local j 48-`i'
			local j "`=`j''"
			replace adj_`cause' = `cause'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`cause'_p = `cause'_p*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`cause'_pwt = `cause'_pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`cause'_wt = `cause'_wt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		}
		
	}
	
		egen upper = max(adj_all_pwt)
		g lower = 0
		local top = upper
		local top_lab = `top'-100
		twoway rarea upper lower ${date_of_DEATH} ///
			if ${date_of_DEATH} >= $event2 & ${date_of_DEATH} <= $event3, ///
			bcolor(gs14)  || ///
			line adj_all_pwt ${date_of_DEATH} if ${date_of_DEATH} > `=mdy(01,01,2018)', ///
			xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
			xline($event1, lcolor(red)) ///
			xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
			legend(ring(0) position(10) size(vsmall) ///
				order(1 "Lockdown" 2 "Double-adjusted weighted death in VA")) ///
			xtitle("VA DOD (Phone), Censored with MID_DOR if MID_DOR < DOD") ///
			text(`top_lab' $event1lab "Pandemic" "starts", ///
				si(vsmall) c(red) j(right)) ///
			text(`top_lab' $event4lab "Wave 1" "peak", ///
				si(vsmall) c(orange) j(left)) ///
			text(`top_lab' $event5lab "Wave 2" "peak", ///
				si(vsmall) c(purple) j(left)) 
		graph export "$output/adj_all_pwt_${date_of_DEATH}.png", replace
	
	
	g year = year(${date_of_DEATH})
	
	collapse (sum) adj* covid* non_covid* all* cphs* (mean) sampleN*, by(year)
	// cphs*: death accorrding to the cphs survey
	
	foreach var of varlist cphs* adj* covid* non_covid* all* sampleN* {
		ren `var' long_`var'
		g `var' = int(long_`var')
	}
	
	
	format *wt %12.00g 
	
	preserve
	keep year sampleN* cphs* 
// 	export excel using "$output/SanityCheck.xlsx", sheet("raw_data") sheetreplace cell(A1) firstrow(variables) replace
	export excel using "$output/SanityCheck.xlsx", sheet("raw_data") cell(A1) firstrow(variables) replace
	
	restore 
	preserve
	keep year covid adj_covid adj_covid_p covid_wt adj_covid_pwt
	export excel using "$output/SanityCheck.xlsx", sheet("raw_data") sheetmodify cell(G1) firstrow(variables)
	
	restore 
	preserve
	keep year non_covid adj_non_covid adj_non_covid_p non_covid_wt adj_non_covid_pwt
	export excel using "$output/SanityCheck.xlsx", sheet("raw_data") sheetmodify cell(N1) firstrow(variables)
	
	restore 
	preserve
	keep year all adj_all adj_all_p all_wt adj_all_pwt
	export excel using "$output/SanityCheck.xlsx", sheet("raw_data") sheetmodify cell(U1) firstrow(variables)
	restore
	
	if ("${date_of_DEATH}"=="mid_dor"){
		local varlist cphs_n cphs_wt covid adj_covid adj_covid_p covid_wt adj_covid_pwt non_covid adj_non_covid adj_non_covid_p non_covid_wt adj_non_covid_pwt non_covid adj_non_covid adj_non_covid_p non_covid_wt adj_non_covid_pwt all adj_all adj_all_p all_wt adj_all_pwt 
	foreach i in `varlist'{
		replace `i' = `i'*1.2 if year == 2021
	}	
		local varlist_long long_adj_death long_adj_death_wt long_adj_dr long_adj_dr_wt long_adj_all_p long_adj_all_pwt long_adj_all long_adj_all_wt long_adj_covid_p long_adj_covid_pwt long_adj_covid long_adj_covid_wt long_adj_non_covid_p long_adj_non_covid_pwt long_adj_non_covid long_adj_non_covid_wt long_covid long_covid_p long_covid_wt long_covid_pwt long_non_covid long_non_covid_p long_non_covid_wt long_non_covid_pwt long_all long_all_p long_all_wt long_all_pwt long_cphs_wt long_cphs_n
		foreach i in `varlist_long'{
			replace `i' = `i'*1.2 if year == 2021
		}
		
		preserve
		keep year sampleN* cphs* 
		export excel using "$output/SanityCheck.xlsx", sheet("raw_data_full2021") sheetreplace cell(A1) firstrow(variables)
		
		restore 
		preserve
		keep year covid adj_covid adj_covid_p covid_wt adj_covid_pwt
		export excel using "$output/SanityCheck.xlsx", sheet("raw_data_full2021") sheetmodify cell(G1) firstrow(variables)
		
		restore 
		preserve
		keep year non_covid adj_non_covid adj_non_covid_p non_covid_wt adj_non_covid_pwt
		export excel using "$output/SanityCheck.xlsx", sheet("raw_data_full2021") sheetmodify cell(N1) firstrow(variables)
		
		restore 
		keep year all adj_all adj_all_p all_wt adj_all_pwt
		export excel using "$output/SanityCheck.xlsx", sheet("raw_data_full2021") sheetmodify cell(U1) firstrow(variables)
		}
	
	
	
}
	
	
	
	
	