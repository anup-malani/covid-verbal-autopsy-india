

local shade upper lower $date_of_DEATH if $date_of_DEATH >= $event2 & $date_of_DEATH <= $event3, bcolor(gs14) 


** toggles
local fig1 1 // living sample (uses collapsed_pwt.dta — in aggregated bundle)
local fig2 1 // dead sample (requires $pre_input/all_death_with_va_tagged — CPHS subscription data)
local fig3a 1 // death counts by COD (uses cod_Menon_p.dta — in aggregated bundle)
local fig3b 1 // death counts by COD, normalized (uses cod_Menon_p.dta — in aggregated bundle)
local fig4 1 // death rate (uses collapsed_pwt.dta, collapsed_p.dta — in aggregated bundle)
local fig5a 1  // death rate by COD (uses cod_Menon_pwt.dta — in aggregated bundle)
local fig5b 1  // death rate by COD, normalized (uses cod_Menon_pwt.dta — in aggregated bundle)
local fig6a 1 // death share by COD (uses cod_Menon_pwt.dta — in aggregated bundle)
local fig6b 1 // death share by COD, normalized (uses cod_Menon_pwt.dta — in aggregated bundle)
local map 0 // state map (requires R)
local coefplot 0 // coefplot of income, sex, urbanicity, and income (requires individual-level CPHS data)
	local approach 1 // or 2 -- not completed
	if (`approach' == 1){
		local prepdata 1 // to prepare the extremely large dataset
	}
local figS1 1 // Delayed reporting of deaths (uses multiplier.dta — in aggregated bundle)
	
/* 
local age 0 //dont need to turn on
local income 0 //dont need to turn on
*/

*******************************************************************************
*
*				Charts									   *
*
*******************************************************************************

**********************************
**** figure 1 - living sample ****
**********************************

if `fig1' == 1 { // living sample
		
	**** graph sampleN
	**** plot the number of individuals who respond to a survey     	
	**** (and have a non-zero) weight each month from 2018-2021 

	** load data
	use "$input/using_${using}/collapsed_pwt.dta", clear  
	
	** drop if before 2018
	drop if $date_of_DEATH < $begin

	** graph parameters
	label var sampleN "Number of respondents with positive weight"

	local top = 2000	
	local top_lab = `top'-100
	g upper = `top'
	g lower = 0

	local upperlab = 2000-100

	label var sampleN "Actual living sample"
	label var sampleN_wt "Actual living sample (weighted)"

	g sampleN_scale = sampleN/1000
	label var sampleN_scale "Actual living sample (thousands)"
	g sampleN_wt_scale = sampleN_wt/1000000
	label var sampleN_wt_scale "Actual living sample (millions)"

	** plotting
	twoway rarea `shade' || ///
		line sampleN_scale $date_of_DEATH, lc(blue) || ///
		line sampleN_wt_scale $date_of_DEATH, lwidth(thick) yaxis(2) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(1250(50)1500, labsize(vsmall) axis(2)) ///
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "Lockdown" 2 "Living respondents" ///
			3 "Represented living population")) ///
		xtitle("Date") ///
		ytitle("Respondents (thousands)", c(blue)) ///
		ytitle("Represented population (millions)", axis(2) c(green)) ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "$output/fig1_livingcount.png", replace

	
} // end toggle

********************************
**** figure 2 - dead sample ****
********************************

if `fig2'==1 { // dead sample

	**** Count deaths by year

	* Tabulation block commented out: requires all_death_with_va_tagged (CPHS subscription data)
	/*
	use "$pre_input/all_death_with_va_tagged", clear

	** Keep VA data

	drop if _merge_income_pyramid==1 | _merge_income_pyramid==2

	** tab data by year of death; determine how many are dropped before 2018

	format $date_of_DEATH %td
	de $date_of_DEATH
	su $date_of_DEATH
	gen year_of_death = year($date_of_DEATH)
	format year_of_death $ty
	tab year_of_death
	tab year_of_death if year_of_death>2017
	drop year_of_death
	*/

	**** graph dead sample

	** load data
	use "$input/using_${using}/collapsed_p.dta", clear  
	merge 1:1 $date_of_DEATH using "$input/using_${using}/collapsed_pwt.dta"   

	** graph parameters
	g adj_death_pwt_scale = adj_death_pwt/1000000
	label var adj_death_pwt_scale "Represented death (million)"

	local top 4000
	local top_lab = `top'-100
	g upper = `top'
	g lower = 0

	** plot
	drop if death ==. | sampleN == . 
	twoway rarea `shade' || ///
		line death death_p adj_death_p $date_of_DEATH || ///
		line adj_death_pwt_scale $date_of_DEATH, lwidth(thick) yaxis(2) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) ///
		ylabel(0(1)7, labsize(vsmall) axis(2)) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) ///
			xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) size(vsmall) ///
			order(1 "lockdown" 2 "VA death count" ///
			3 "Add VA non-response" "adjustment" ///
			4 "Add under-inclusivity" "adjustment" ///
			5 "Represented deaths")) ///
		xtitle("Date") ///
		ytitle("Deaths in sample") ///
		ytitle("Represented deaths in population (millions)", ///
			c(purple) axis(2)) ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	
	graph export "${output}/fig2_deathcount.png", ///
		replace width(900) height(600)
		
	** Stats
	
	gen VAnonresp = death_p/death 
	gen underincl = adj_death_p/death_p
	tabstat VAnonresp underincl, stats(n mean median)
	su underincl if ${date_of_DEATH}_m >= 740, d
	drop VAnonresp underincl 
	
}

**********************************
**** figure 3 - deaths by COD ****
**********************************

if `fig3a'==1 {  // death counts by COD

	** load data
	use "$input/using_${using}/cod_Menon_p.dta", clear

	cap drop year
	** clean data
	g year = year($date_of_DEATH)

	** graph parameters
	drop if year < 2018
	local top 500
	g upper = `top'
	local top_lab = `top'
	g lower = 0

	local top5 ///
		adj_cardiovasculardeath_p ///
		adj_respiratorydeath_p ///
		adj_accidentsdeath_p ///
		adj_diarrhoealdeath_p ///
		adj_malariadeath_p
	egen top5 = rowtotal(`top5')
	g top6 = top5 + adj_coviddeath_p
	g adj_other_p = adj_death_p - top6
	label variable adj_other_p "others"

	** graph top5 death count
	twoway rarea `shade' || ///
		line adj_coviddeath_p $date_of_DEATH, lp(solid) lw(thick) || ///
		line `top5' $date_of_DEATH, lp(solid) || ///
		line adj_other_p $date_of_DEATH, lp(dash) lc(blue) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(0(50)500,labsize(vsmall)) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) ///
			xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) cols(1) ///
			order(1 "Lockdown" 2 "Covid" 3 "Cardiovascular" 4 "Respiratory" ///
			5 "Accident" 6 "Diarrhoeal" 7 "Malaria" 8 "Other")) ///
		xtitle("Date") ytitle("Estimated number of deaths in CPHS sample") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 

	graph export "${output}/fig3a_top5death.png", replace
	
	** Stats for text
	
	gen ${date_of_DEATH}_m = $date_of_DEATH
	format ${date_of_DEATH}_m %td
	list ${date_of_DEATH}_m adj_coviddeath_p adj_cardiovasculardeath_p
	
}


if `fig3b'==1 {  // death counts by COD, normalized

	** load data
	use "$input/using_${using}/cod_Menon_p.dta", clear

	cap drop year
	** clean data
	g year = year($date_of_DEATH)

	** graph parameters
	drop if year < 2018 | mi(year)

	local top5 ///
		adj_cardiovasculardeath_p ///
		adj_respiratorydeath_p ///
		adj_accidentsdeath_p ///
		adj_diarrhoealdeath_p ///
		adj_malariadeath_p
	
	egen top5 = rowtotal(`top5')
	g top6 = top5 + adj_coviddeath_p
	g adj_other_p = adj_death_p - top6
	label variable adj_other_p "others"
	
	local top5_norm 
	foreach v in `top5'{
		** 2018-2019 average
		egen `v'_avg = mean(cond(year<2020 & year>2017, `v', .))
		g `v'_norm = `v' - `v'_avg
		local top5_norm `top5_norm' `v'_norm
	}
	foreach v in adj_coviddeath_p adj_other_p{
		egen `v'_avg = mean(cond(year<2020 & year>2017, `v', .))
		g `v'_norm = `v' - `v'_avg
	}
	
	local top 400
	g upper = `top'
	local top_lab = `top'
	g lower = -200
	
	** graph top5 death count
	twoway rarea `shade' || ///
		line adj_coviddeath_p_norm $date_of_DEATH, lp(solid) lw(thick) || ///
		line `top5_norm' $date_of_DEATH, lp(solid) || ///
		line adj_other_p_norm $date_of_DEATH, lp(dash) lc(blue) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(,labsize(vsmall)) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) ///
			xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) cols(1) ///
			order(1 "Lockdown" 2 "Covid" 3 "Cardiovascular" 4 "Respiratory" ///
			5 "Accident" 6 "Diarrhoeal" 7 "Malaria" 8 "Other")) ///
		xtitle("Date") ytitle("Estimated number of deaths in CPHS sample, normalized") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 

	graph export "${output}/fig3b_top5death_norm.png", replace
	
	** Stats for text
	
	gen ${date_of_DEATH}_m = $date_of_DEATH
	format ${date_of_DEATH}_m %td
	su adj_coviddeath_p_norm `top5_norm' if year >=2020	
	list ${date_of_DEATH}_m adj_coviddeath_p_norm adj_other_p_norm if year >= 2020
	
}


******************************************
**** figure 4 - death rt - all cause  ****
******************************************

if `fig4'==1 { // death rate

	** load data
	use "$input/using_${using}/collapsed_pwt.dta", clear  
	merge 1:1 $date_of_DEATH using "$input/using_${using}/collapsed_p.dta"   

	** clean 
	*cap replace adj_dr_p = adj_death_p / sampleN
	
	** graph parameters
	local top 0.06
	g upper = `top'
	local top_lab = `top'
	g lower = 0

	drop if $date_of_DEATH < $begin 
	drop if adj_dr_pwt==.

	*replace adj_dr_p = adj_death_p/sampleN
	
	g ann_dr = dr*12
	g ann_adj_dr_p = adj_dr_p*12
	g ann_adj_dr_pwt = adj_dr_pwt*12

	twoway rarea `shade' || ///
		line ann_dr ann_adj_dr_p $date_of_DEATH || ///
		line ann_adj_dr_pwt $date_of_DEATH, lwidth(thick) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) ///
		ylabel(,labsize(vsmall)) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) ///
			xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) order(1 "Lockdown" 2 "Raw death rate" ///
			3 "Adjusted for" "under-inclusivity &" "VA non-response" ///
			4 "Also weighted to" "be population" "representative")) ///
		xtitle("Date") ytitle("Annualized death rate") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "${output}/fig4_deathrate.png", replace

	** Stats for text
	
	list ${date_of_DEATH} ann_adj_dr_pwt	
	
}

***************************************
**** figure 5 - death rt - by COD  ****
***************************************

if `fig5a'==1 { // death rate by COD

	** load data
	use "$input/using_${using}/cod_Menon_pwt.dta", clear

	** clean data
	g year = year($date_of_DEATH)

	** graph parameters
	drop if year < 2018
	local top 0.02
	g upper = `top'
	local top_lab = `top'
	g lower = 0
	
	local top5 ///
		adj_cardiovasculardr_pwt ///
		adj_respiratorydr_pwt ///
		adj_accidentsdr_pwt ///
		adj_diarrhoealdr_pwt ///
		adj_malariadr_pwt
	egen adj_top5dr_pwt = rowtotal(`top5')
	g adj_top6dr_pwt = adj_top5dr_pwt + adj_coviddr_pwt
	g adj_otherdr_pwt = adj_dr_pwt - adj_top6dr_pwt
	label variable adj_otherdr_pwt "others"

	foreach x in `top5' adj_coviddr_pwt adj_otherdr_pwt {
		replace `x' = `x'*12
	}
	
	** graph top5 death count
	twoway rarea `shade' || ///
		line adj_coviddr_pwt $date_of_DEATH, lp(solid) lw(thick) || ///
		line `top5' $date_of_DEATH, lp(solid) || ///
		line adj_otherdr_pwt $date_of_DEATH, lp(dash) lc(blue) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(,labsize(vsmall)) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) ///
			xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) cols(1) ///
			order(1 "Lockdown" 2 "Covid" 3 "Cardiovascular" 4 "Respiratory" ///
			5 "Accident" 6 "Diarrhoeal" 7 "Malaria" 8 "Other")) ///
		xtitle("Date") ytitle("Annualized death rate") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 

	graph export "${output}/fig5a_top5dr.png", replace
	
	** Stats for text
	
	gen ${date_of_DEATH}_m = $date_of_DEATH
	format ${date_of_DEATH}_m %td
	list ${date_of_DEATH}_m adj_coviddr_pwt adj_cardiovasculardr_pwt adj_otherdr_pwt if year >= 2020
	
		
}


if `fig5b'==1 { // death rate by COD, normalized

	** load data
	use "$input/using_${using}/cod_Menon_pwt.dta", clear

	** clean data
	g year = year($date_of_DEATH)

	** graph parameters
	drop if year < 2018  | mi(year)
	local top 0.015
	g upper = `top'
	local top_lab = `top'
	g lower = -.005
	
	local top5 ///
		adj_cardiovasculardr_pwt ///
		adj_respiratorydr_pwt ///
		adj_accidentsdr_pwt ///
		adj_diarrhoealdr_pwt ///
		adj_malariadr_pwt
	egen adj_top5dr_pwt = rowtotal(`top5')
	g adj_top6dr_pwt = adj_top5dr_pwt + adj_coviddr_pwt
	g adj_otherdr_pwt = adj_dr_pwt - adj_top6dr_pwt
	label variable adj_otherdr_pwt "others"

	foreach x in `top5' adj_coviddr_pwt adj_otherdr_pwt {
		replace `x' = `x'*12
		egen `x'_avg = mean(cond(year<2020 & year>2017, `x', .))
		replace `x' = `x'-`x'_avg
	}
	
	** graph top5 death count
	twoway rarea `shade' || ///
		line adj_coviddr_pwt $date_of_DEATH, lp(solid) lw(thick) || ///
		line `top5' $date_of_DEATH, lp(solid) || ///
		line adj_otherdr_pwt $date_of_DEATH, lp(dash) lc(blue) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(,labsize(vsmall)) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) ///
			xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) cols(1) ///
			order(1 "Lockdown" 2 "Covid" 3 "Cardiovascular" 4 "Respiratory" ///
			5 "Accident" 6 "Diarrhoeal" 7 "Malaria" 8 "Other")) ///
		xtitle("Date") ytitle("Annualized death rate, normalized") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 

	graph export "${output}/fig5b_top5dr_norm.png", replace
}

************************************************
**** figure 6a - fraction of deaths - by COD ****
************************************************

if `fig6a'==1 { // death share by COD
	
	** load data
	use "$input/using_${using}/cod_Menon_pwt.dta", clear

	** graph parameters
	g year = year($date_of_DEATH)
	drop if year < 2018

	local top 1
	g upper = `top'
	local top_lab = `top'*1.05
	g lower = 0

	*** generate other
	local top5 ///
		adj_cardiovasculardeath_pwt ///
		adj_respiratorydeath_pwt ///
		adj_accidentsdeath_pwt ///
		adj_diarrhoealdeath_pwt ///
		adj_malariadeath_pwt
		
	egen top5 = rowtotal(`top5')
	g top6 = top5 + adj_coviddeath_pwt
	g adj_other_pwt = adj_death_pwt - top6
	label variable adj_other_pwt "others"
	
	*** generate excess death
	foreach x in adj_death_pwt `top5' adj_coviddeath_pwt adj_other_pwt {
		g `x'_s = `x' / adj_death_pwt // contribution
	}
	
	*** generate plottable shares
	
	g adj_malariadeath_pwt_ps          = 0 ///
		+ adj_malariadeath_pwt_s
	g adj_diarrhoealdeath_pwt_ps       = adj_malariadeath_pwt_ps ///
		+ adj_diarrhoealdeath_pwt_s 
	g adj_accidentsdeath_pwt_ps        = adj_diarrhoealdeath_pwt_ps ///
		+ adj_accidentsdeath_pwt_s
	g adj_respiratorydeath_pwt_ps      = adj_accidentsdeath_pwt_ps ///
		+ adj_respiratorydeath_pwt_s
	g adj_cardiovasculardeath_pwt_ps   = adj_respiratorydeath_pwt_ps ///
		+ adj_cardiovasculardeath_pwt_s
	g adj_coviddeath_pwt_ps            = adj_cardiovasculardeath_pwt_ps ///
		+ adj_coviddeath_pwt_s
	g adj_other_pwt_ps                 = adj_coviddeath_pwt_ps ///
		+ adj_other_pwt_s
		
	g adj_zero_pwt_ps = 0	
	g adj_one_pwt_ps = 1	
	
	format ${date_of_DEATH} %td
	gen ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	format ${date_of_DEATH}_m %tm

	global event1labtemp `=mdy(1,10,2020)'
	global event4labtemp `=mdy(10,10,2020)'
	global event5labtemp `=mdy(4,30,2021)'
	
	
	keep if year >=2020
	** graph top5 death shares
	twoway  ///
		area adj_other_pwt_ps ${date_of_DEATH}, fc(%50) lc(%0) || ///
		area adj_coviddeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_cardiovasculardeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_respiratorydeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_accidentsdeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_diarrhoealdeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_malariadeath_pwt_ps ${date_of_DEATH} if year>2019, lc(%0) ///
		xmtick(#10) ///
		xlabel(#8,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(,labsize(vsmall)) ///
		xline($event1, lp(solid) lcolor(black)) ///
			xline($event4, lp(solid) lcolor(black)) ///
			xline($event5, lp(solid) lcolor(black)) ///
		legend(position(6) cols(4) ///
			order(1 "Other" 2 "Covid" 3 "Cardiovascular" 4 "Respiratory" ///
			5 "Accident" 6 "Diarrhoeal" 7 "Malaria")) ///
		xtitle("Date") ///
		ytitle("Share of all estimated deaths in population") ///
		text(`top_lab' $event1labtemp "Pandemic starts", ///
			si(vsmall) c(black) j(left)) ///
		text(`top_lab' $event4labtemp "Wave 1 peak", ///
			si(vsmall) c(black) j(left)) ///
		text(`top_lab' $event5labtemp "Wave 2 peak", ///
			si(vsmall) c(black) j(left)) 

	graph export "${output}/fig6a_shareCOD.png", replace
	
	*** Stats for text
	
	list ${date_of_DEATH} adj_coviddeath_pwt_s
}

************************************************
**** figure 6b - fraction of deaths - by COD normalized ****
************************************************

if `fig6b'==1 { // death share by COD
	
	** load data
	use "$input/using_${using}/cod_Menon_pwt.dta", clear

	** graph parameters
	g year = year($date_of_DEATH)
	drop if year < 2018

	local top 1
	g upper = `top'
	local top_lab = `top'*1.05
	g lower = 0

	*** generate other
	local top5 ///
		adj_cardiovasculardeath_pwt ///
		adj_respiratorydeath_pwt ///
		adj_accidentsdeath_pwt ///
		adj_diarrhoealdeath_pwt ///
		adj_malariadeath_pwt
		
	egen top5 = rowtotal(`top5')
	g top6 = top5 + adj_coviddeath_pwt
	g adj_other_pwt = adj_death_pwt - top6
	label variable adj_other_pwt "others"
	
	*** generate excess death
	foreach x in adj_death_pwt `top5' adj_coviddeath_pwt adj_other_pwt {
		egen `x'_avg = mean(cond(year<2020 & year>2017, `x', .))
		replace `x' = `x' - `x'_avg // excess death
		g `x'_s = `x' / adj_death_pwt // contribution
	}
	
	*** generate plottable shares
	
	g adj_malariadeath_pwt_ps          = 0 ///
		+ adj_malariadeath_pwt_s
	g adj_diarrhoealdeath_pwt_ps       = adj_malariadeath_pwt_ps ///
		+ adj_diarrhoealdeath_pwt_s 
	g adj_accidentsdeath_pwt_ps        = adj_diarrhoealdeath_pwt_ps ///
		+ adj_accidentsdeath_pwt_s
	g adj_respiratorydeath_pwt_ps      = adj_accidentsdeath_pwt_ps ///
		+ adj_respiratorydeath_pwt_s
	g adj_cardiovasculardeath_pwt_ps   = adj_respiratorydeath_pwt_ps ///
		+ adj_cardiovasculardeath_pwt_s
	g adj_coviddeath_pwt_ps            = adj_cardiovasculardeath_pwt_ps ///
		+ adj_coviddeath_pwt_s
	g adj_other_pwt_ps                 = adj_coviddeath_pwt_ps ///
		+ adj_other_pwt_s
		
	g adj_zero_pwt_ps = 0	
	g adj_one_pwt_ps = 1	
		
		
	keep if year >=2020
	** graph top5 death shares
	twoway  ///
		area adj_other_pwt_ps $date_of_DEATH, fc(%50) lc(%0) || ///
		area adj_coviddeath_pwt_ps $date_of_DEATH, lc(%0) || ///
		area adj_cardiovasculardeath_pwt_ps $date_of_DEATH, lc(%0) || ///
		area adj_respiratorydeath_pwt_ps $date_of_DEATH, lc(%0) || ///
		area adj_accidentsdeath_pwt_ps $date_of_DEATH, lc(%0) || ///
		area adj_diarrhoealdeath_pwt_ps $date_of_DEATH, lc(%0) || ///
		area adj_malariadeath_pwt_ps $date_of_DEATH if year>2019, lc(%0) ///
		xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(,labsize(vsmall)) ///
		xline($event1, lp(solid) lcolor(black)) ///
			xline($event4, lp(solid) lcolor(black)) ///
			xline($event5, lp(solid) lcolor(black)) ///
		legend(position(6) cols(4) ///
			order(1 "Other" 2 "Covid" 3 "Cardiovascular" 4 "Respiratory" ///
			5 "Accident" 6 "Diarrhoeal" 7 "Malaria")) ///
		xtitle("Date") ///
		ytitle("Share of all estimated deaths in population") ///
		text(`top_lab' $event1lab "Pandemic starts", ///
			si(vsmall) c(black) j(right)) ///
		text(`top_lab' $event4lab "Wave 1 peak", ///
			si(vsmall) c(black) j(left)) ///
		text(`top_lab' $event5lab "Wave 2 peak", ///
			si(vsmall) c(black) j(left)) 

	graph export "${output}/fig6b_shareCOD_norm.png", replace
}



*************************************************************************
********* compute death rate by state *********
*************************************************************************

if `map' == 1 {
	
	**** compute overall 2-year covid death rate by state 
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear 
	
	keep if covid 
	
	*************
	global weight_VA_data_path "$input/using_$using"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name state
	do "$code/calc_dr.do"
	**************
	
	collapse (sum) adj* covid*, by($date_of_DEATH state)
	
	ren $date_of_DEATH msc
	merge 1:1 state msc using "$pre_input/raw_income_pyramids/using_$using/collapsed_panel_state.dta", nogenerate keep(match)
	ren msc $date_of_DEATH
	replace coviddr_pwt = coviddeath_pwt/sampleN_wt
	replace coviddr = coviddeath/sampleN
	replace adj_coviddr_pwt = adj_coviddeath_pwt/sampleN_wt
	replace adj_coviddr = adj_coviddeath/sampleN
	
	g year = year($date_of_DEATH)
	drop if year < 2018  | mi(year)
	
	local vlist adj_coviddr_pwt adj_coviddr coviddr_pwt coviddr
	
	foreach x in `vlist' {
		egen `x'_avg = mean(cond(year<2020 & year>2017, `x', .))
		replace `x' = `x'-`x'_avg
		g ann_`x' = `x'*12
	}
	
	drop if year < 2020 | year > 2021
	collapse (mean) ann_* , by(state) // Suppose we have 24 months of data. 
	// For each month, there are X_1, X_2, … X_24 living and Y_1, Y_2, …, Y_24 dead. 
	// The monthly death rates are Y_1/X_1, Y_2/X_2, etc.
	// The annualized death rates are Y_1/X_1*12, Y_2/X_2*12, etc.
	// The annualized death rate throughout the pandemic is 
		// (Y_1/X_1 + … + Y_24/X_24)*12/24 = (mean) ann_* (correctly)
		// (Y_1/X_1 + … + Y_24/X_24)*12 = (sum) ann_*
 
	replace ann_adj_coviddr_pwt = 0 if mi(ann_adj_coviddr_pwt)
	replace ann_adj_coviddr = 0 if mi(ann_adj_coviddr)
	
	save "$input/using_$using/covid_dr_state.dta", replace
	
}



********************************************************************************
*																 			   *
*			             	    group-wise effect			         		   *
*																			   *
********************************************************************************

if `coefplot' == 1 {
	
	if (`approach' == 1){		
		************************************************************************
		** ideal approach: regress an indicator of death of death on explan_vars
		
		if `prepdata'==1{
			
			do "$code/multivar_preapproach.do"
		
			* unify month variable name
			cap drop msc
			g msc = ${date_of_DEATH}
			
			cap merge 1:1 hh_id mem_id msc using "$pre_input/raw_income_pyramids/using_$using/weight_age_income_sex_region_hr.dta", force generate(_merge_VA_death)
			if _rc == 0 { 
				di "Merging on individual-month level succeeds!"
				g VA_dead = _merge_VA_death == 3
				drop _merge_VA_death
				di "Now please run the regression."
			} 
			else {
				di "Merging on individual-month level fails. Try append."
				// we dont try merge on individual-round because the using data have duplicates on individual-round
				append using "$pre_input/raw_income_pyramids/using_$using/weight_age_income_sex_region_hr.dta", generate(full_sample) force
				g VA_dead = full_sample==0
				drop full_sample
				di "Now please run the regression."
			}
			
			* only keep those after 2020
			replace year = year(msc)
			drop if year<2020 | year>2021
			
			* drop those unweighted from the CPHS weight
			drop if unadj_wt == 0
			
			* unify weight
			g new_wt = adj_pwt if VA_dead==1
			replace new_wt = unadj_wt if VA_dead==0
			
			**************** spanning group indicators *****************
			
			** encode agegrp
			encode agegrp, g(age)
			g age0_20 = (agegrp =="0-20") 
			g age21_40 = (agegrp =="21-40") 
			g age41_60 = (agegrp =="41-60") 
			g age61_80 = (agegrp =="61-80") 
			g age81 = (agegrp ==">80") 
			la var age0_20 "0-20" 
			la var age21_40 "21-40" 
			la var age41_60 "41-60" 
			la var age61_80 "61-80" 
			la var age81 ">80" 
			
			** create sex
			g male = (sex=="Male")
			g female = 1 - male
			la var male "Male"
			la var female "Female"
			
			** Region type
			g urban = (region_type=="URBAN")
			g rural = 1 - urban
			la var urban "Urban"
			la var rural "Rural"
			replace region_type = cond(region_type == "URBAN", "Urban", "Rural")
			
			** Income quartiles
			tab incquartile, g(incquart)
			la var incquart1 "1st (lowest)"
			la var incquart2 "2nd"
			la var incquart3 "3rd"
			la var incquart4 "4th (highest)"
			
			** Generate dependent variable
			replace dead = 0 if dead~=1
			replace covid = 0 if covid==.
			gen noncovid = dead - covid //
			la var noncovid "Non-COVID death"
			la var covid "COVID death"
			
			* Save data
			save "$input/using_$using/indiv_death_adj_pwt.dta", replace
			
		}

		
** Regress an indicator (VA_dead) for whether an individual dies on `explan_vars' and msc
	
		* exploratory regression
// 		reg dead i.age i.male i.urban i.incquartile	[pw=new_wt]
// 		reg covid i.age i.male i.urban i.incquartile [pw=new_wt]
// 		reg covid i.age i.male i.urban i.incquartile if noncovid==0 [pw=new_wt]
	
		****************** Coefplot and bar plot ******************
		set scheme stcolor
		local death_types covid noncovid
		
		foreach death_type in `death_types'{
			
			use "$input/using_$using/indiv_death_adj_pwt.dta", clear

			g covid_ind = covid
			g noncovid_ind = noncovid
			g dead_ind = dead
			
			* annualize death for regression
			replace covid = covid_ind*12
			replace noncovid = noncovid_ind*12
			replace dead = dead_ind*12
			
			* generate covid interactions
			
			foreach x in age0_20 age21_40 age41_60 age61_80 age81 female male urban rural incquart1 incquart2 incquart3 incquart4 {				
				gen `x'_c = `x'*covid_ind				
			} 
			
			local indepvars "age21_40 age41_60 age61_80 age81 male rural incquart2 incquart3 incquart4"
			local indepvars_c "covid_ind age21_40_c age41_60_c age61_80_c age81_c male_c rural_c incquart2_c incquart3_c incquart4_c"
			
			reg covid `indepvars' [pw=new_wt]						
			reg noncovid `indepvars' [pw=new_wt]
			reg dead `indepvars' `indepvars_c' [pw=new_wt]
			
			* create explanatory variable lists
			local explan_factors Age Sex Urbanicity Income
			local varnames agegrp sex region_type incquartile
			local n: word count `explan_factors'
			local Age "age0_20 age21_40 age41_60 age61_80 age81"
			local Sex "female male"
			local Urbanicity "rural urban"
			local Income "incquart1 incquart2 incquart3 incquart4"
			
			* find mean deathrate
			local y "dr"
			if ("`death_type'" == "covid") {
				reg covid if noncovid==0 [pw=new_wt]
			} 
			if ("`death_type'" == "noncovid") {
				reg noncovid if covid==0 [pw=new_wt]
			}
			local mean_`y' = _b[_cons]
		
			* macro to be populated within loop
			local reg_list
			
			* loop over explanatory variable lists
			forvalues index = 1/`n' {
				
				local explan_factor: word `index' of `explan_factors'
				local varname: word `index' of `varnames'
				
				* label explanatory variable group
				if("`explan_factor'"=="Age"){
					local factor_label`index' `""`explan_factor' group (yrs)""' 
				}
				else if("`explan_factor'"=="Income"){
					local factor_label`index' `""`explan_factor' quartile""' 
				}
				else {
					local factor_label`index' `""`explan_factor'""' 
				}
				
				* annualize death for regression
				replace covid = covid_ind*12
				replace noncovid = noncovid_ind*12
				
				* regress and store
				if ("`death_type'" == "covid"){
					reg covid ``explan_factor'' if noncovid==0 [pw=new_wt], noconstant
				}
				if ("`death_type'" == "noncovid") {
					reg noncovid ``explan_factor'' if covid==0 [pw=new_wt], noconstant
				}
				eststo reg_`index'
				
				/*draw separate coeff plot
				coefplot, recast(rscatter) ciopts(recast(rcap)) ///
					xscale(log) xlabel(0 0.00005 0.0001 0.0002 0.0004 0.0008 0.0016 0.0032 0.0064) ///
					xline(`mean_`y'') ///
					xtitle("Annualized death rate (log scale)") ytitle(`factor_label`index'') 
				graph export "${output}/fig7`index'_`death_type'_`explan_factor'_indiv_`y'.png", replace
				*/
				
				* populate list of regressions and explanatory variable group names
				local reg_list `reg_list' reg_`index'
				local group`index' `"`factor_label`index''"'
				if(`index'==1){
					local group_list `" ``explan_factor'' = `group`index'' "'
					* local group_list_nameless `" ``explan_factor'' = "" "'
					// local legend `" `index' `group' "'
				}
				else {
					local group_list `group_list' ``explan_factor'' = `group`index'' 
					* local group_list_nameless `group_list_nameless' ``explan_factor''  = " " 
					di `"`group_list_nameless'"'
					// local legend `legend' `index' `group' 
				}
			
				* collapse data for bar plot
				preserve
				collapse (sum) `death_type' [pw=new_wt], by(`varname' msc)
				collapse (mean) `death_type',  by(`varname')
				ren `death_type' `explan_factor'_`death_type'
				
				* convert non-string into string
				capture confirm numeric variable `varname'
				if (_rc != 0) { 
					ren `varname' category
				} 
				else { // convert to string
					decode `varname', gen(category)
					drop `varname'				
				}
				
				* create value label for grouping order in the bar plot
				g group_order = `index'
				
				* save data for barplot
				cap mkdir "$input/coef"
				save "$input/coef/`index'_`death_type'_temp", replace
				restore
			}
			
			* draw stacked coeff plot
			if ("`death_type'" == "covid") {
				local axis_ticks 0.0004 0.0008 0.0016 0.0032 0.0064 0.0128 0.0256 0.0512 0.1024
				
			} 
			if ("`death_type'" == "noncovid") {
				local axis_ticks 0.0032 0.0064 0.0128 0.0256 0.0512 0.1024 0.2048 0.4096 0.8192
			}
			
			di "`reg_list'"
			
			coefplot `reg_list', recast(rscatter) ciopts(recast(rcap)) ///
				yscale(log) ylabel(`axis_ticks') ///
			 	yline(`mean_`y'') xtitle("") ///
			 	ytitle("Annualized `death_type' death rate (log scale)") ///
			 	groups(`group_list') legend(off) vertical ///
				xlab(, labsize(vsmall))
			graph export "${output}/fig7a_`death_type'_indiv_`y'.png", replace 
				
			coefplot `reg_list', recast(rscatter) ciopts(recast(rcap)) ///
				yscale(log) ylabel(`axis_ticks') ///
			 	yline(`mean_`y'') xtitle("") xsc(noline) xlab(none) ///
				title("Annualized `death_type' death rate (log scale)") ///
				legend(off) vertical name(g1, replace)  /// 
				groups(`group_list', nolab) nodraw 
				* groups(`"`group_list_nameless'"')
			* di `"`group_list_nameless'"'
						
			* If you prefer a horizontal coef plot
				* coefplot `reg_list', recast(rscatter) ciopts(recast(rcap)) ///
				* 	xscale(log) xlabel(`axis_ticks') ///
				* 	xline(`mean_`y'') ytitle("") ///
				* 	xtitle("Annualized `death_type' death rate (log scale)") ///
				* 	groups(`group_list') legend(off) vertical name(g1, replace)
				* graph export "${output}/fig7a`_death_type'_indiv_`y'.png", replace 
				
			eststo clear
			
			* get bar plot data and label grouping order
			clear
			forval index = 1/`n'{
				append using "$input/coef/`index'_`death_type'_temp.dta", force
				
				if (`index'==1) {
					label define group_orderlbl `index' `group`index''
				}
				else {
					label define group_orderlbl `index' `group`index'', add
				}
			}
			label values group_order group_orderlbl
			save "$input/coef/`death_type'_temp", replace
			
			* draw bar plot
			graph bar (sum) *_`death_type', stack ///
			over(category, label(labsize(vsmall))) ///
			over(group) nofill legend(off)  ///
			ytitle("Annualized `death_type' deaths")
			
			graph bar (sum) *_`death_type', stack ///
			over(category, label(labsize(vsmall))) ///
			over(group) nofill legend(off) nodraw ///
			title("Annualized `death_type' deaths") ///
			name(g2, replace) 
				// legend(order(`legend')) 
			graph export "${output}/fig7b_`death_type'_death.png", replace
			
			* draw combined graphs
			gr combine g1 g2, c(1) com
			graph export "${output}/fig7_`death_type'.png", replace
		}		
		
		
	}
	
	stop
	
	if (`approach' == 2){
		
		*****************************************************************************
		** approach 2: find DR in each bin (region x age x sex x incquartile x round/year x hr)
		
		do "$code/multivar_preapproach.do"
		
		**************** collapse *****************
		g n = 1 
		g coviddeath_pwt = covid * adj_pwt
		collapse (sum) death = n adj_death_pwt = adj_pwt coviddeath = covid adj_coviddeath_pwt, by(`explan_vars' hr `time')
		merge 1:1 `explan_vars' hr `time' using "$pre_input/raw_income_pyramids/using_$using/collapsed_`time'_age_income_sex_region_hr.dta", keep(master match) force 
		
		g ann_dr = death/sampleN*12
		g ann_adj_dr_pwt = adj_death_pwt/sampleN_wt*12/1000000 // scale by millions
		g ann_coviddr = coviddeath/sampleN*12
		g ann_adj_coviddr_pwt = adj_coviddeath_pwt/sampleN_wt*12/1000000 // scale by millions
		
		**# run regress DR in each bin on indicators (0/1) for `explan_vars' hr `time' from here
	}

}

********************************
**** figure S1 - delayed reporting ****
********************************

if `figS1'==1 { // delayed reporting

	**** graph delayed reporting

	** load data
	use "$input/using_${using}/multiplier.dta", clear  

	** Extract fraction reporting after X months
	gen frac_reporting = 1/multiplier
	
	** Gen month 
	gen month = multiplier_index-1
	
	** Gen labels
	cap drop level
	gen level = .
	// because we are using 32-month full report period for both date_of_DEATHs
	if "${date_of_DEATH}" == "dod_censored" {
		replace level = frac_reporting if inlist(month,4,17,31) 
	}
	else if "${date_of_DEATH}" == "mid_dor" { 
		replace level = frac_reporting if inlist(month,4,17,31) 
	}
	else {
		wrong_date_of_DEATH // just a warning message
	}
	
	format level %9.3f
	tostring level, replace format("%9.3f") force
	replace level = "" if level == "."
	
	** plot	
	twoway (line frac_reporting month if month<=36) || ///
		(scatter frac_reporting month if level~="", mlabel(level) mlabposition(10) mcolor(red)), ///
		xtitle("Months since date of death") ///
		ytitle("Fraction of deaths reported to CPHS") ///
		xlabel(0(4)36) xticks(0(2)36,grid) ///
		ylabel(0(.1)1) yticks(0(0.05)1,grid) legend(off) 
		
	** save graph
	graph export "${output}/figS1_delay.png", ///
		replace width(900) height(600)
		
}
