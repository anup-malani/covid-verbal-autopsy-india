****************** data generation. univesal for all death dates.


**********************************************************************

global income_quartiles 0 // find income quartiles for each HH

********************* Peole of India dataset processing *************************
************************* 2014m1 - 2022m12 **************************************

global unzip 0
global csv_convert 0
global append 0
	global just_iterate_names 0 // dont really append if turned on

global check_dup 0 // produce no output, can be skipped

global clean 0
global gatherdeath 0

global finding_HH 0
global processing_HH 0

********************* Income Pyramids dataset processing ***********************

global csv2dta 0 // Convert CSV member income files to DTA files
global dtaclean 0 // Cleans up DTA member income files, saves a copy in weighted directory
global append 0 // Get a appended dataset of all income pyramids surveys

global resprate 0 // plotting
	global total 1
	global rate 0
global death_count_in_CPHS 0 // plotting

********** from here we decide what msc_${msc_weight}_m we choose for
********** msc_m = msc_${msc_weight}_m
global find_living_wt 0 // find number * wt. of (resp.) living per month
global find_living_wt_year_2 0 // collapsed weight by year 2
	*** this is named as "2" because we had an old method before
global find_dead 0 // Find number of dead people per month

global find_ref_wt 1 // find the average hh_wt and stratum_wt for each month


global collapse_income 0 // no longer needed
global collapse_age 0 // no longer needed
global collapse_region 0 // no longer needed
global collapse_state 0
global collapse_age_to_hr 0

global collect_death_wt 1 // Find wt for all deaths (not just VA) using new_dor

*************************** Processing VA **************************************

global corrected_va_conversion 0
global Leslie_va_conversion 1
global mergeVA 1 // Import VA data
***** I DONT think we will use Mahesh's dataset because it doesnt have icd
	global merge_Mahesh 0
		global Mahesh_va_conversion 0


**********************************************************************

if($income_quartiles){
	do "$data/analysis/malani/incomeQuatilesCPHS.do"
}

if($unzip){
	cd "$POI/csv"
	local poi_files_zip: dir "$POI_ext" files "*_csv.zip"
	foreach file in `poi_files_zip' {
		di "`file'"
		cap unzipfile "$POI_ext/`file'", replace
	}
}


if($csv_convert){
	local poi_files_csv: dir "$POI/csv" files "*.csv"
	foreach file in `poi_files_csv' {
		di "`file'"
		import delimited using "$POI/csv/`file'", clear 
		ren _all, upper
		save "$POI/`file'.dta", replace
	}
}

if($append){
	local poi_files_dta: dir "$POI/" files "*.dta"

	foreach file in `poi_files_dta' {
		if($just_iterate_names){
			di "`file'"
		}
		if($just_iterate_names==0){
			append using "$POI/`file'", force
			capture keep AGE_YRS CASTE_CATEGORY EDUCATION GENDER HAS_MOBILE IS_HEALTHY LITERACY RELIGION HH_ID MEM_ID STATE MONTH_SLOT MEM_WEIGHT_FOR_COUNTRY_W MEM_NON_RESPONSE_FOR_COUNTRY_W MEMBER_STATUS EMPLOYMENT_STATUS RESPONSE_STATUS MARITAL_STATUS REGION_TYPE HR
		}
	}
	
	if($just_iterate_names==0){
		save "$pre_input/CPHS/people_of_india_all.dta", replace
	}
	
}

if($check_dup){
	use "$pre_input/CPHS/people_of_india_all.dta", clear
	duplicates tag HH_ID MEM_ID MONTH_SLOT, gen(dup)
	tab dup MONTH_SLOT if dup>0
}

if($clean){
	use "$pre_input/CPHS/people_of_india_all.dta", clear
	ren _all, lower
	drop if response_status == "Non-Response" 
	
	** format date
	g msc_m = monthly(month_slot,"MY")
	format msc_m %tm
	g msc = dofm(msc_m)
	format msc %d
	drop month_slot month
	
	g cphs_wt = mem_weight_for_country_w*mem_non_response_for_country_w
	
	save "$pre_input/CPHS/people_of_india_all_cleaned.dta", replace
}


if($gatherdeath){	
	
	************** simple version begins ***************
	/*
	use "$input/CPHS/people_of_india_all_cleaned.dta", clear
	keep if member_status == "Dead"
	g year = year(msc)
	keep if inrange(year, 2018, 2021)
	save "$input/CPHS/all_death", replace
	*/
	
	************** complicated version begins ***************
	use "$pre_input/CPHS/people_of_india_all_cleaned.dta", clear
	
	g year = year(msc)
	
	* g deadin20182021 = member_status == "Dead" & inrange(year, 2018, 2021)
	** mark every observation of the deceased in 2018-2021
	* bys hh_id mem_id: egen tokeep = max(deadin20182021)
	
	** find reported death date for deceased
	g new_dor = msc if member_status == "Dead"
	bys hh_id mem_id: ereplace new_dor = max(new_dor)

	** find dols for deceased 
	g temp_msc = msc
	replace temp_msc =. if member_status == "Dead"
	bys hh_id mem_id: egen dols = max(temp_msc) 
	
	** find he last survey when the individual had a positive weight (same to resp_dols)
	replace temp_msc =. if cphs_wt==0 
	bys hh_id mem_id: egen wt_dols = max(temp_msc) 
	
	** for those dead in 2018-2021 but never had a pos. weight
	** we find the last date before new_dor that their HH had a max weight > 0
	replace temp_msc = msc
	bys hh_id msc: egen hh_max_wt = max(cphs_wt) 
	replace temp_msc =. if hh_max_wt==0 | msc>=new_dor
	bys hh_id mem_id: egen hh_dols = max(temp_msc) 
	
	** sanity check
	* list hh_id mem_id if member_status == "Dead" & inrange(year, 2018, 2021)
	* sort msc hh_id mem_id
	* format *dor *dols %td
	* list msc mem_id member_status cphs_wt dols wt_dols hh_dols if hh_id == 42128586
	* list msc mem_id member_status cphs_wt dols wt_dols hh_dols if hh_id == 99998682 
	* list msc mem_id member_status cphs_wt dols wt_dols hh_dols if hh_id == 18799970
	* list msc mem_id member_status cphs_wt dols wt_dols hh_dols if hh_id == 48626495
	* list msc mem_id member_status cphs_wt dols wt_dols hh_dols if hh_id == 11250018
	* list msc mem_id member_status cphs_wt dols wt_dols hh_dols if hh_id == 10005067
	* list msc mem_id member_status cphs_wt dols wt_dols hh_dols if hh_id == 90578520
	
	* hh_dols and dols are practically the same
	
	** retain only the deceased 
	keep if member_status == "Dead" & inrange(year, 2018, 2021)
	*** all dead: 31411
	*** dead in 2018-2021: 30,451
	
	** for calculate average hh wt in the future
	replace cphs_wt =. if cphs_wt==0
	
	** date formatting and generation
	g new_dor_m = mofd(new_dor)
	g wt_dols_m = mofd(wt_dols)
	g hh_dols_m = mofd(hh_dols)
	g new_dor_minus_2_m = new_dor_m - 2
	g new_dor_minus_2 = dofm(new_dor_minus_2_m)
	
	/* old midpoint approach: between wt_dols and new_dor_m
	g imputed_wt_dols_m = wt_dols_m
	replace imputed_wt_dols_m = hh_dols_m if mi(imputed_wt_dols_m)
	replace imputed_wt_dols_m = new_dor_m-4 if mi(imputed_wt_dols_m)
	g mid_dor_m = (imputed_wt_dols_m+new_dor_m)
	*/
	
	** there should be no missing hh_dols
	g mid_dor_m = (hh_dols_m+new_dor_m)
	replace mid_dor_m = mid_dor_m/2
	replace mid_dor_m = round(mid_dor_m)
	
	g mid_dor = dofm(mid_dor_m)

	format *dor *dols %td
	format *_m %tm
	
	label var wt_dols "the last date before DOR when the individual has a positive weight"
	label var dols "the last date before DOR when the individual is surveyed (weight can be zero)"
	label var hh_dols "the last date before DOR when the HH has someone with a positive weight"
	
	save "$pre_input/CPHS/all_death", replace
}


if($death_count_in_CPHS){
	cap restore 
	
	use "$pre_input/CPHS/all_death.dta", clear
	
	g n = 1
	
	preserve
	
	**** CPHS report month (new_dor) and report month -2 (new_dor_minus_2) ****
	collapse (sum) death = n (mean) new_dor new_dor_minus_2_m new_dor_minus_2, by (new_dor_m)

	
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
			order(1 "Lockdown" 2 "Raw death count in CPHS")) ///
		xtitle("CPHS Date (Month of Report)") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/all_CPHS_death_count_DOR.png", replace
	
	* CPHS reported month - 2 (new_dor_minus_2)
	twoway rarea upper lower new_dor_minus_2 ///
		if new_dor_minus_2 >= $event2 & new_dor_minus_2 <= $event3, bcolor(gs14)  || ///
		line death new_dor_minus_2, ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in CPHS")) ///
		xtitle("CPHS Date - 2 (Month of Report - 2)") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/all_CPHS_death_count_DOR_minus_2.png", replace	
	
	**** Midpoint btw report month and wt_dols (or resp_dols, same thing) ****
	** resp_dols: the last survey when the individual was Immigrated or Member of the household 
	** not generated in this run
	** commented code in -1_peole_of_india.do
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
			order(1 "Lockdown" 2 "Raw death count in CPHS")) ///
		xtitle("Midpoint between DOR and Last Response with someone in HH having Pos. Weight") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/all_CPHS_death_count_mid_DOR_full.png", replace
	
	twoway rarea upper lower mid_dor ///
		if mid_dor >= $event2 & mid_dor <= $event3, ///
		bcolor(gs14)  || ///
		line death mid_dor if mid_dor > `=mdy(01,01,2018)', ///
		xlabel(#8,format(%dm/CY) labsize(vsmall)) /// 
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Raw death count in CPHS")) ///
		xtitle("Midpoint between DOR and Last Response with someone in HH having Pos. Weight") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/all_CPHS_death_count_mid_DOR.png", replace
			
}

if($finding_HH){
	use "$pre_input/CPHS/people_of_india_all_cleaned.dta", clear
	gsort -msc_m 
	** only keep the latest observations for everybody
	** these observations can have weird member_status like immigrated
	duplicates drop hh_id mem_id, force
	save "$pre_input/CPHS/all_latest", replace
	
	use "$pre_input/raw_income_pyramids/all_death", clear
	keep hh_id
	duplicates drop hh_id, force
	merge 1:m hh_id using "$pre_input/CPHS/all_latest", keep(master match)
	
	label data "the latest observations of all HHs who have a family member reported dead in 2018-2021"
	save "$pre_input/CPHS/all_latest", replace
}

if($processing_HH){
	use "$pre_input/CPHS/all_latest", clear
	/*
		g n = cphs_wt!=0
		bys hh_id: egen num_of_mem_pos_weight_HH = sum(n)
		sum num_of_mem_pos_weight_HH

    Variable |        Obs        Mean    Std. dev.       Min        Max
-------------+---------------------------------------------------------
num_of_mem~H |    150,778    3.955093    1.498599          1         15

	*/
		* the actual HH size is always greater than 0
		* so we can safely drop those with cphs_wt==0
	drop if cphs_wt==0

	******* for all the code below, we do not really need to operate by msc
	******* by hh_id should be sufficient
	
	// Adults (18 and over) in HH (#mem_id) with positive weight
	g ppl = 1 
	egen ppl_HH = sum(ppl), by(hh_id msc)
	la var ppl_HH "No. people"	
	
	// Childeren (under 18) in HH (#mem_id) with positive weight
	g adult = 1 if age_yrs>=18
	g child = 1 if age_yrs<18 & age_yrs>-1
	egen children_HH = sum(child), by(hh_id msc)
	egen adult_HH = sum(adult), by(hh_id msc)
	la var children_HH "No. children"	
	la var adult_HH "No. adults"	
	
	// mean age_yrs for adults
	g adult_age = age_yrs if adult
	egen adult_age_HH = mean(adult_age), by(hh_id msc)
	la var adult_age_HH "Ave. age, adults"
	
	// upper caste (adult)
	g upper_caste = caste_category == "Upper Caste" if adult
	egen upper_caste_HH = max(upper_caste), by(hh_id msc)
	la var upper_caste_HH "Upper caste (0/1)"
	
	// backward caste (adult)
	g backward_caste = (caste_category == "OBC" | caste_category == "SC" | caste_category == "ST") if adult
	egen backward_caste_HH = max(backward_caste), by(hh_id msc)
	la var backward_caste_HH "Blackward caste (0/1)"
	
	// complete at least 8th std
	g complete_8th = education == "8th Std. Pass" | education == "9th Std. Pass" | education == "10th Std. Pass" | education == "11th Std. Pass" | education == "12th Std. Pass" | education == "Diploma / certificate course" | education == "Graduate" | education == "Ph.D / M.Phil" | education == "Post Graduate" if adult
	egen complete_8th_HH = sum(complete_8th), by(hh_id msc)
	replace complete_8th_HH = complete_8th_HH/adult_HH
	la var complete_8th_HH "An adult completed 8th grade (0/1)"
	
	// complete at least 10th std
	g complete_10th = education == "10th Std. Pass" | education == "11th Std. Pass" | education == "12th Std. Pass" | education == "Diploma / certificate course" | education == "Graduate" | education == "Ph.D / M.Phil" | education == "Post Graduate" if adult
	egen complete_10th_HH = sum(complete_10th), by(hh_id msc)
	replace complete_10th_HH = complete_10th_HH/adult_HH
	la var complete_10th_HH "An adult completed 10th grade (0/1)"
	
	// complete at least 12th std
	g complete_12th = education == "12th Std. Pass" | education == "Diploma / certificate course" | education == "Graduate" | education == "Ph.D / M.Phil" | education == "Post Graduate" if adult
	egen complete_12th_HH = sum(complete_12th), by(hh_id msc)
	replace complete_12th_HH = complete_12th_HH/adult_HH
	la var complete_12th_HH "An adult completed 12th grade (0/1)"
	
	// male
	g male = gender == "M" if adult
	egen male_HH = sum(male), by(hh_id msc)
	replace male_HH = male_HH/adult_HH
	la var male_HH "Male (% of adults)"
	
	// employed 
	g unemployed = employment_status == "Unemployed, willing and looking for a job"
	egen unemployed_HH = sum(unemployed), by(hh_id msc)
	replace unemployed_HH = unemployed_HH/adult_HH
	la var unemployed_HH "Unemployed (% of adults)"
	
	// out of labor force
	g out_of_LF = employment_status == "Unemployed, willing but not looking for a job" | employment_status == "Unemployed, not willing and not looking for a job"
	egen out_of_LF_HH = sum(out_of_LF), by(hh_id msc)
	replace out_of_LF_HH = out_of_LF_HH/adult_HH
	la var out_of_LF_HH "Out of labor force (% of adults)"

	// has mobile
	g mobile = has_mobile == "Y" if adult
	egen mobile_HH = sum(mobile), by(hh_id msc)
	replace mobile_HH = mobile_HH/adult_HH
	la var mobile_HH "Has mobile phone (% of adults)"
	
	// healthy
	g healthy = is_healthy == "Y" if adult
	egen healthy_HH = sum(healthy), by(hh_id msc)
	replace healthy_HH = healthy_HH/adult_HH
	la var healthy_HH "Self-report as healthy (% of adults)"
	
	// literacy
	g lit = literacy=="Y" if adult
	egen lit_HH = sum(lit), by(hh_id msc)
	replace lit_HH = lit_HH/adult_HH
	la var lit_HH "Literate (% of adults)"
	
	// hindu
	g hindu = religion == "Hindu" 
	egen hindu_HH = max(hindu), by(hh_id msc)
	la var hindu_HH "Hindu (0/1)"
	
	// muslim
	g muslim = religion == "Muslim" 
	egen muslim_HH = max(muslim), by(hh_id msc)
	la var muslim_HH "Muslim (0/1)"
	
	// rural
	g rural = region_type == "RURAL"
	egen rural_HH = max(rural), by(hh_id msc)
	la var rural_HH "Rural (0/1)"
	
	// zones of india
	do "$code/find_zone.do"
	
	egen southern_HH = max(southern), by(hh_id msc)
	la var southern_HH "Southern India (0/1)"
	
	egen north_eastern_HH = max(north_eastern), by(hh_id msc)
	la var north_eastern_HH "Northeastern India (0/1)"
	
	egen eastern_HH = max(eastern), by(hh_id msc)
	la var eastern_HH "Eastern India (0/1)"
	
	egen central_HH = max(central), by(hh_id msc)
	la var central_HH "Central India (0/1)"
	
	egen western_HH = max(western), by(hh_id msc)
	la var western_HH "Western India (0/1)"
	
	egen northern_HH = max(northern), by(hh_id msc)
	la var northern_HH "Northern India (0/1)"
	
	keep hh_id msc ppl_HH children_HH adult_age_HH upper_caste_HH backward_caste_HH complete_8th_HH complete_10th_HH complete_12th_HH male_HH healthy_HH mobile_HH lit_HH hindu_HH muslim_HH rural_HH southern_HH north_eastern_HH eastern_HH central_HH western_HH northern_HH unemployed_HH out_of_LF_HH 
	ren msc doHH 
	label var doHH "date when HH-level variables are measured"
	duplicates drop hh_id, force
	
	save "$pre_input/CPHS/all_latest_HH", replace
}


if($csv2dta){
		
	local person_files: dir "$pre_input/raw_income_pyramids/csv" files "*.csv"
	foreach yr in `person_files' {
		di "`yr'"
		import delimited using "$pre_input/raw_income_pyramids/csv/`yr'", clear
		ren _all, lower
		local newfile  = regexr("`yr'", "\.csv", "")
		save "$pre_input/raw_income_pyramids/dta/`newfile'.dta", replace
	}
	
}

if($dtaclean){

	clear
	local person_files: dir "$pre_input/raw_income_pyramids/dta" files "*.dta"
	di `person_files'
	foreach yr in `person_files' {
		di "`yr'"
		use "$pre_input/raw_income_pyramids/dta/`yr'", clear
		ren _all, lower
		
		* keep hh_id mem_id state region_type mem_weight_for_country_ms mem_non_response_for_country_ms mem_weight_ms mem_non_response_ms month_slot age_yrs response_status education gender literacy nature_of_occupation marital_status religion state district 

		g msc_m = monthly(month_slot,"MY")	
		label var msc_m "month_slot in monthly income pyramids data"
		g msc = dofm(msc_m)
		label var msc "month_slot in monthly income pyramids data"
		egen msc_min_m = min(msc_m) 
		egen msc_max_m = max(msc_m)
				
		g unadj_wt = mem_weight_for_country_ms*mem_non_response_for_country_ms
		
		save "$pre_input/raw_income_pyramids/weight/`yr'", replace
	}

}

if($append){
	clear 
	local person_files: dir "$pre_input/raw_income_pyramids/weight" files "*rev.dta" 
	
	foreach yr in `person_files'{
		di "`yr'"
		append using "$pre_input/raw_income_pyramids/weight/`yr'"
		** we only keep the observations with the earliest survey month within each dataset
		** that gives us the observation in the latest dataset by income msc
		* drop if unadj_wt == 0	
	}
	
	save "$pre_input/raw_income_pyramids/weight_and_nonresponse.dta", replace
	
	drop if response_status=="Non-Response"
	
	save "$pre_input/raw_income_pyramids/weight.dta", replace
}


if($resprate){
	
	/*
	Explanation of response rates.

	People of India reports:
	- Date a person is reported dead to CPHS
	- Date a person (HH) is interviewed by CPHS (max 3x per year, every 4 months)
	
	Income Pyramids reports:
	- Weight and income for each person (HH) for each month of the year
	- The survey asks: what is you income this month and each of last 3 months
	- We think: the first month for each person is the month they (HH) was interviewed
	
	So in the response rate or total respondents code below, we use Income Pyramids, but pick the min of the 4 months in which a round reports information on a respondent.  We think this is correct because it generates a response rate that hits a minimum in April 2020, which is when CPHS documentation reports that response rate hit a minimum.
	
	*/
	
	if($total){
		
	use "$pre_input/raw_income_pyramids/weight.dta", clear
	label data "All individuals surveyed for each month who responded"
		
	gen s=1
	collapse (sum) n=s, by(msc_${msc_weight}_m)
	
	format msc_${msc_weight}_m %tm
	la var msc_${msc_weight}_m "Date"
	
	la var n "Total respondents"
	list msc_${msc_weight}_m n

	twoway line n msc_${msc_weight}_m, xlabel(#16, angle(45)) saving("${output}/figS0_totalrespondents.gph", replace)
	
	save "${output}/figS0_totalrespondents.png", replace

	}

	if($rate){
		
	use "$input/raw_income_pyramids/weight_and_nonresponse.dta", clear
	label data "All individuals surveyed for each month"

	encode response_status, g(resp_status)
	recode resp_status (2=0)
	
	collapse (mean) resp_status, by(msc_${msc_weight}_m)
		
	format msc_${msc_weight}_m %tm
	
	la var msc_${msc_weight}_m "Date"
	cap la var resp_status "Response rate"
	
	cap list msc_${msc_weight}_m resp_status
	
	*cap su resp_status if msc_${msc_weight}_m<tm(2020m1)
	
	twoway line resp_status msc_${msc_weight}_m, xlabel(#16, angle(45)) saving("${output}/figS0_responserate.gph", replace)
	
	save "${output}/figS0_responserate.png", replace
	
	}

}



if($find_living_wt){
	 
	local person_files: dir "$pre_input/raw_income_pyramids/weight" files "*rev.dta" 
	foreach yr in `person_files'{
		use "$pre_input/raw_income_pyramids/weight/`yr'", clear
		di "`yr'"
		
		drop if response_status=="Non-Response"
		keep msc_${msc_weight}_m hh_id mem_id unadj_wt stratum
		* keep msc_${msc_weight}_m hh_id mem_id unadj_wt stratum
		drop if unadj_wt == 0
		
		g msc_m = msc_${msc_weight}_m
		label var msc_m "msc_${msc_weight}_m"
		g msc = dofm(msc_m)
		g year = year(msc)
		
		save "$pre_input/raw_income_pyramids/using_$using/cleaned_wt/`yr'", replace
	}

	local wt_files: dir "$pre_input/raw_income_pyramids/using_$using/cleaned_wt" files "*rev.dta" 
	foreach yr in `wt_files'{
		use "$pre_input/raw_income_pyramids/using_$using/cleaned_wt/`yr'", clear
		di "`yr'"
		
		keep msc msc_m unadj_wt
		g n = 1
		collapse (sum) sampleN = n sampleN_wt = unadj_wt, by (msc_m)
		
		save "$pre_input/raw_income_pyramids/using_$using/sum_wt/`yr'", replace

	}
	clear

	local wt_files: dir "$pre_input/raw_income_pyramids/using_$using/sum_wt" files "*rev.dta"
	foreach yr in `wt_files'{
		append using "$pre_input/raw_income_pyramids/using_$using/sum_wt/`yr'"
	}
	
	save "$pre_input/raw_income_pyramids/using_$using/collapsed_panel.dta", replace
}



if($find_living_wt_year_2){
	
	use "$pre_input/raw_income_pyramids/using_$using/collapsed_panel.dta", clear
	
	g year = year(msc)
	collapse (mean) denom = sampleN denom_wt = sampleN_wt, by(year)
	
	label var denom "average number of living population across 12 months"
	label var denom_wt "average represented number of living population across 12 months"
	
	save "$pre_input/raw_income_pyramids/using_$using/collapsed_year2.dta", replace
}



if($find_dead){    
	
	/********************** some test code ********************
	use "$input/raw_income_pyramids/weight.dta", clear
	
	g msc_m_match = (msc_m==msc_min_m)	
	
	g die_thismonth_20182021_msc_m = (member_status == "Dead") & inrange(msc_m, 696, 743)
	g die_thismonth_20182021_msc_min_m = (member_status == "Dead") & inrange(msc_min_m, 696, 743)
	
	save "$input/temp", replace
	
	use "$input/CPHS/all_death_imputed.dta", clear
	keep hh_id mem_id msc_m
	rename msc_m msc_min_m
	
	merge 1:1 hh_id mem_id msc_min_m using "$input/temp"
	
	stop
	
	tab die_thismonth_20182021_msc_m msc_min_m
		
	keep if _merge == 3
	
	save "$input/raw_income_pyramids/all_death", replace
	****************************************************************/

	
	***************** using people of india data *****************
	**************************************************************
	
	*********** all death between 2018-2021
	use "$pre_input/CPHS/all_death", clear
	
	cap keep hh_id mem_id msc* *dols *dor *_m dor* 
	keep hh_id mem_id msc* *dols *dor *_m 
	rename msc_m msc_min_m
	
	merge 1:1 hh_id mem_id msc_min_m using "$pre_input/raw_income_pyramids/weight.dta", keep(match)
	
	cap g msc = dofm(msc_m)
	drop msc msc_m
	*** no need to rename--already got the variables created in "$input/CPHS/all_death"
	*** should have msc = new_dor and msc_m = new_dor_m 
	* ren msc new_dor
	* ren msc_m new_dor_m
	
	drop unadj_wt
	save "$pre_input/raw_income_pyramids/all_death", replace

	
	/*
	***************** using income pyramids data alone *****************
	********************************************************************
	
	use "$input/raw_income_pyramids/weight.dta", clear
	
	***** Is msc_m or (msc_min_m-1) the month that someone is reported dead?
	
	* use "$input/raw_income_pyramids/weight_min.dta", clear
	* drop msc_${msc_weight}_m
	keep if msc_m == msc_${msc_weight}_m
	drop msc_${msc_weight}_m
	
	** find date of report
	** Tag all hh_id and mem_id where they are listed as dead in some survey in 2018-2021
	g die_thismonth_20182021 = (member_status == "Dead") & inrange(msc_m, 696, 743)
	
	** for each individual, find the survey month when the individual is dead
	* bys mem_id hh_id: egen new_dor_m =max(die_thismonth_20182021) 
	* g new_dor = dofm(new_dor_m) 
	
	** for calculate average weights in the future
	replace unadj_wt =. if unadj_wt==0
	
	* preserve
	** only keep the observations where an invidiual is reported dead
	keep if die_thismonth_20182021
	
	** rename the date of report
	g msc = dofm(msc_m) // we want days because DOD is an exact date 
	ren msc new_dor
	ren msc_m new_dor_m
	
	** save
	drop unadj_wt die_thismonth_20182021 month_slot month
	*save "$input/raw_income_pyramids/all_death_min", replace
	save "$input/raw_income_pyramids/all_death", replace
	*/
}



if($find_ref_wt){
	local wt_files: dir "$pre_input/raw_income_pyramids/using_$using/cleaned_wt" files "*rev.dta"
	
	foreach yr in `wt_files'{
		use "$pre_input/raw_income_pyramids/using_$using/cleaned_wt/`yr'", clear
		di "`yr'"
		
		bys hh_id: egen hh_wt = mean(unadj_wt)
		duplicates drop hh_id hh_wt, force
		save "$pre_input/raw_income_pyramids/using_$using/hh_wt/`yr'", replace
	}
	
	clear
	local hh_wt_files: dir "$pre_input/raw_income_pyramids/using_$using/hh_wt" files "*rev.dta"
	
	foreach yr in `hh_wt_files'{
		append using "$pre_input/raw_income_pyramids/using_$using/hh_wt/`yr'"
	}
	
	save "$pre_input/raw_income_pyramids/using_$using/hh_wt.dta", replace
}


/*** old: using hh_wt and stratum_wt and month_wt
if($find_ref_wt){
	local wt_files: dir "$pre_input/raw_income_pyramids/using_$using/cleaned_wt" files "*rev.dta"
	
	foreach yr in `wt_files'{
		use "$pre_input/raw_income_pyramids/using_$using/cleaned_wt/`yr'", clear
		di "`yr'"
		
		preserve
		bys hh_id: egen hh_wt = mean(unadj_wt)
		duplicates drop hh_id hh_wt, force
		save "$pre_input/raw_income_pyramids/using_$using/hh_wt/`yr'", replace
		
		restore
		bys stratum: egen stratum_wt = mean(unadj_wt)
		duplicates drop stratum stratum_wt, force
		save "$pre_input/raw_income_pyramids/using_$using/stratum_wt/`yr'", replace
	}
	
	clear
	local hh_wt_files: dir "$pre_input/raw_income_pyramids/using_$using/hh_wt" files "*rev.dta"
	
	foreach yr in `hh_wt_files'{
		append using "$pre_input/raw_income_pyramids/using_$using/hh_wt/`yr'"
	}
	
	save "$pre_input/raw_income_pyramids/using_$using/hh_wt.dta", replace
	
	clear

	local stratum_wt_files: dir "$pre_input/raw_income_pyramids/using_$using/stratum_wt" files "*rev.dta"
	foreach yr in `stratum_wt_files'{
		append using "$pre_input/raw_income_pyramids/using_$using/stratum_wt/`yr'"
	}
	
	save "$pre_input/raw_income_pyramids/using_$using/stratum_wt.dta", replace
}
*/

if($collapse_income){
	use "$pre_input/raw_income_pyramids/weight.dta", clear
	replace msc_m = msc_${msc_weight}_m
	label var msc_m "msc_${msc_weight}_m"
	* cap g msc = dofm(msc_m)
	replace msc = dofm(msc_m)
	
	drop if unadj_wt==0
	keep unadj_wt msc hh_id
	g n = 1
	merge m:1 hh_id using "$pre_input/raw_income_pyramids/income_quartile.dta", keep(master match) 
	collapse (sum) sampleN = n sampleN_wt = unadj_wt, by(msc incquartile) 
	save "$pre_input/raw_income_pyramids/using_$using/collapsed_panel_income.dta", replace	
}

if($collapse_age){
	use "$pre_input/raw_income_pyramids/weight.dta", clear
	replace msc_m = msc_${msc_weight}_m
	label var msc_m "msc_${msc_weight}_m"
	* cap g msc = dofm(msc_m)
	replace msc = dofm(msc_m)
	
	drop if unadj_wt==0
	keep unadj_wt age_yrs msc
	g n = 1
	g agegrp = "0-20" if age_yrs < 21
	local HI 40 60 80 
	forval lo = 21(20)61{
		gettoken hi HI:HI
		replace agegrp = "`lo'-`hi'" ///
			if inrange(age_yrs, `lo', `lo'+19)
	}
	replace agegrp = ">80" if age_yrs>80
	collapse (sum) sampleN = n sampleN_wt = unadj_wt, by (agegrp msc)
	save "$pre_input/raw_income_pyramids/using_$using/collapsed_panel_age.dta", replace
}

if($collapse_region){
	use "$pre_input/raw_income_pyramids/weight.dta", clear
	keep msc* region unadj_wt
	replace msc_m = msc_${msc_weight}_m
	label var msc_m "msc_${msc_weight}_m"
	* cap g msc = dofm(msc_m)
	replace msc = dofm(msc_m)
	
	drop if unadj_wt==0
	keep unadj_wt region_type msc
	g n = 1
	collapse (sum) sampleN = n sampleN_wt = unadj_wt, by (region_type msc)
	save "$pre_input/raw_income_pyramids/using_$using/collapsed_panel_region.dta", replace	
}

if($collapse_state){
	use "$pre_input/raw_income_pyramids/weight.dta", clear
	replace msc_m = msc_${msc_weight}_m
	label var msc_m "msc_${msc_weight}_m"
	* cap g msc = dofm(msc_m)
	replace msc = dofm(msc_m)
	
	drop if unadj_wt==0
	keep unadj_wt state msc
	g n = 1
	collapse (sum) sampleN = n sampleN_wt = unadj_wt, by (state msc)
	save "$pre_input/raw_income_pyramids/using_$using/collapsed_panel_state.dta", replace	
}

if($collapse_age_to_hr){
	use "$pre_input/raw_income_pyramids/weight.dta", clear
	keep msc* age* hh_id mem_id gender region_type hr unadj_wt
	
	replace msc_m = msc_${msc_weight}_m
	label var msc_m "msc_${msc_weight}_m"
	* cap g msc = dofm(msc_m)
	replace msc = dofm(msc_m)
	
	* create year
	cap drop year
	g year = year(msc)
	* drop if year<2020
	
	* create round
	g round = 0
	local i = 1
	forval lo = 696(4)740{ // 2018m01 - 2021m9
		replace round = `i' if inrange(msc_m, `lo', `lo'+3) 
		local i = `i'+1
	}
	
	* create sex
	g sex = "Female" if gender == "F"
	replace sex = "Male" if gender == "M"
	
	* create income quartile
	merge m:1 hh_id using "$pre_input/raw_income_pyramids/income_quartile.dta", keep(master match) force
	
	* create age group
	g agegrp = "0-20" if age_yrs < 21
	local HI 40 60 80 
	forval lo = 21(20)61{
		gettoken hi HI:HI
		replace agegrp = "`lo'-`hi'" ///
			if inrange(age_yrs, `lo', `lo'+19)
	}
	replace agegrp = ">80" if age_yrs>80

	keep hh_id mem_id msc round year agegrp incquartile sex region_type hr unadj_wt
	g n = 1
	save "$pre_input/raw_income_pyramids/using_$using/weight_age_income_sex_region_hr.dta", replace

	drop if unadj_wt==0
	collapse (sum) sampleN = n sampleN_wt = unadj_wt (mean) year, by(region_type sex agegrp incquartile hr round) // round-level collapsed data
	save "$pre_input/raw_income_pyramids/using_$using/collapsed_round_age_income_sex_region_hr.dta", replace 
	collapse (sum) sampleN sampleN_wt, by(region_type sex agegrp incquartile hr year) // year-level collapsed data
	save "$pre_input/raw_income_pyramids/using_$using/collapsed_year_age_income_sex_region_hr.dta", replace
}


if($collect_death_wt){
	// this is different from mergeIncPyramid because we use new_dor, not dod_censored here
	use "$pre_input/raw_income_pyramids/all_death", clear

	cap drop year 
	cap drop msc _merge_hh_wt _merge_stratum_wt _merge_collapsed_panel wt month_wt 
	ren new_dor msc
	
	merge m:1 hh_id msc using "$pre_input/raw_income_pyramids/using_${using}/hh_wt.dta", keep(master match) gen(_merge_hh_wt)
	* merge m:1 stratum msc using "$pre_input/raw_income_pyramids/using_${using}/stratum_wt.dta", keep(master match) gen(_merge_stratum_wt)
	
	g wt = hh_wt 
	* replace wt = stratum_wt if mi(wt)
		
	merge m:1 msc using "$pre_input/raw_income_pyramids/using_${using}/collapsed_panel.dta", keep(master match) gen(_merge_collapsed_panel)
	
	g month_wt = sampleN_wt/sampleN
	replace wt = month_wt if mi(wt)
	
	save "$pre_input/raw_income_pyramids/all_death_wt", replace
	
	g n = 1
	
	collapse (sum) cphs_wt=wt cphs_n=n, by(msc)
		
	save "$pre_input/raw_income_pyramids/all_death_wt_collapsed", replace
}


if($corrected_va_conversion){
	import excel "$data/Death dates from phone survey/correction_va.xlsx", sheet("Sheet1") firstrow clear
	
	destring hh_id mem_id, replace
	
	g dod_phone = date(date_of_death_corrected,"DMY")
	
	g dod_phone_m=mofd(dod_phone)
	replace dod_phone=dofm(dod_phone_m)
	
	format dod_phone %td
	format dod_phone_m %tm
	
	keep hh_id mem_id dod_phone dod_phone_m date_of_death_corrected
	
	save "$pre_input/VA/correction_va", replace
}

if($Leslie_va_conversion){
	import delimited using "$data/VA data from CGHR/cmie_cghr_va.csv", stringcols(4) clear

	g id = _n

	g dod_in_person = mdy(dod_month, 1, dod_year) 
	format dod_in_person %d
	g dod_in_person_m = mofd(dod_in_person)
	format dod_in_person_m %tm
	
	replace adccod = upper(adccod)
	
	g icd_cat =  substr(icd, 1, 1)
	g icd_num_str =  substr(icd, 2, 2)
	destring icd_num_str, gen (icd_num)
	
	g hh_id = substr(deathid,1,8)
	g mem_id = substr(deathid,9,11)
	destring hh_id mem_id, replace
	
	save "$pre_input/VA/cleaned_cmie_cghr_va.dta", replace	
}


if($mergeVA){
	
	if($merge_Mahesh){
		
		if($Mahesh_va_conversion){
			** Mahesh's dataset
			import excel "$data/VA-Deaths.xls", sheet("Sheet1") firstrow allstring clear
			ren _all, lower
			
			destring hh_id mem_id, replace
		
			** format mahesh_dod
			g mahesh_dod = date(date_of_death,"DMY")
			g mahesh_dod_m = mofd(mahesh_dod)
			replace mahesh_dod = dofm(mahesh_dod_m)
			format mahesh_dod %td
			format mahesh_dod_m %tm
			
			** rename
			ren age_mths age_mths_Mahesh
			ren age_yrs age_yrs_Mahesh
			
			save "$pre_input/VA/VA-Deaths", replace
		}
		
		use "$pre_input/VA/VA-Deaths", clear

		** merge with Leslie's dataset
		merge 1:1 hh_id mem_id using "$input/VA/cleaned_cmie_cghr_va.dta", gen(_merge_Leslie) forces
	/*
	    Result                      Number of obs
    -----------------------------------------
    Not matched                            92
        from master                        24  (_merge_Leslie==1)
        from using                         68  (_merge_Leslie==2)

    Matched                            22,110  (_merge_Leslie==3)
    -----------------------------------------
	*/
	
	
		g from_Mahesh = _merge_Leslie == 3 | _merge_Leslie == 1
		g from_Leslie = _merge_Leslie == 3 | _merge_Leslie == 2
		drop _merge_Leslie
	** 22,202 in total 
	** 22,178 from Leslie's dataset
	
	} 
	
	else {
		
		use "$pre_input/VA/cleaned_cmie_cghr_va.dta", clear
	}

	// Add corrected dates
	** merge with correction_va
	merge 1:1 hh_id mem_id using "$pre_input/VA/correction_va", nogen
	/* without Mahesh's dataset:
    Result                      Number of obs
    -----------------------------------------
    Not matched                        17,317
        from master                    17,317  
        from using                          0  

    Matched                             4,861  
    -----------------------------------------
	*/
	
	** fill in missing dod_phone
	********** we use leslie's dod (phone) as the reference
	********** but Leslie's and Mahesh's dod are sometimes slightly different
	replace dod_phone = dod_in_person if mi(dod_phone)
	replace dod_phone_m = dod_in_person_m if mi(dod_phone_m)

	** diffrent stratum encoding system from CPHS
	drop stratum deathid
	
	** save just VA data
	save "$pre_input/VA/all_va", replace
	
	** merge with income pyramid dataset for unadj_wt
	merge 1:1 hh_id mem_id using "$pre_input/raw_income_pyramids/all_death.dta", gen(_merge_income_pyramid) update replace

	** VA (phone survey) date if not missing and midpoint if missing (for ~1500 obs) (call this VA date)
	g dod_censored = dod_phone
	replace dod_censored = mid_dor if dod_phone > new_dor
	g dod_censored_m = mofd(dod_censored)
	
	save "$pre_input/all_death_with_va_tagged", replace 
}

