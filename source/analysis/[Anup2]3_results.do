

local shade upper lower $date_of_DEATH if $date_of_DEATH >= $event2 & $date_of_DEATH <= $event3, bcolor(gs14) 


** toggles
local fig1 0 // living sample
local fig2 0 // dead sample
local fig3a 0 // death counts by COD
local fig3b 0 // death counts by COD, normalized
local fig4 0 // death rate
local fig5a 0  // death rate by COD
local fig5b 0  // death rate by COD, normalized
local fig6a  0 // death share by COD
local fig6b  0 // death share by COD, normalized 
local map 0 // state map
local age 0
local income 1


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
}

**********************************
**** figure 3 - deaths by COD ****
**********************************

if `fig3a'==1 {  // death counts by COD

	** load data
	use "$input/using_${using}/cod_Menon_p.dta", clear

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
	
}


if `fig3b'==1 {  // death counts by COD, normalized

	** load data
	use "$input/using_${using}/cod_Menon_p.dta", clear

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
			4 "Also weighted to" "be population" "representive")) ///
		xtitle("Date") ytitle("Annualized death rate") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 
	graph export "${output}/fig4_deathrate.png", replace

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

	graph export "${output}/fig6a_shareCOD.png", replace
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

if `map' {
	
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
	}
	
	drop if year < 2020 | year > 2021
	collapse (sum) adj* covid*, by(state)

	replace coviddr_pwt = coviddr_pwt/2
	replace coviddr = coviddr/2
	replace adj_coviddr_pwt = adj_coviddr_pwt/2
	replace adj_coviddr = adj_coviddr/2
	ren adj_coviddr_pwt ann_adj_coviddr_pwt
	ren adj_coviddr ann_adj_coviddr
	ren coviddr_pwt ann_coviddr_pwt
	ren coviddr ann_coviddr
	
	g coviddr = ann_coviddr/12
	g coviddr_pwt = ann_coviddr_pwt/12
	
	replace ann_adj_coviddr_pwt = 0 if mi(ann_adj_coviddr_pwt)
	replace ann_adj_coviddr = 0 if mi(ann_adj_coviddr)
	
	save "$input/using_$using/covid_dr_state.dta", replace
	
}


********************************************************************************
*																 			   *
*			             	    group-wise effect			         		   *
*																			   *
********************************************************************************

************************************************
**** a - fraction of deaths - by age ****
************************************************

* local age 1

if `age'== 1 { // covid death rate by age
	
	**** age group all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear 

	** age group indicators
	g agegrp = "0-20" if age_unit == "Months" | age_value < 21
	local HI 40 60 80
	forval lo = 21(20)61{
		gettoken hi HI:HI
		replace agegrp = "`lo'-`hi'" if inrange(age_value, `lo', `lo'+19) & age_unit == "Years"
	}
	replace agegrp = ">80" if age_value > 80 & age_unit == "Years" 
	
	*************
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name age
	do "$code/calc_dr.do"
	**************
	
	g year = year(${date_of_DEATH})
	drop if year<2020

	** plot
	g lower = 0
	g upper = .2
	g filler = 0

	** Cleaning: Label age, sex group var, scale death variable
	la var agegrp "age group"
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_coviddeath_pwt = adj_coviddeath_pwt/1000000 // scale by millions
	*ereplace upper = max(ann_adj_coviddr_pwt) 
	encode agegrp, g(agebin)
	tab agebin
	
	encode sex, g(male)
	la var male "sex"
	
	* Coefplot
	
	set scheme stcolor	
	
	local y "dr"
	reg ann_adj_covid`y' [pw= ann_adj_covid`y'_pwt]
	local mean_`y' = _b[_cons]
	reg ann_adj_covid`y' i.agebin i.male [pw= ann_adj_covid`y'_pwt], noconstant	
	coefplot, recast(rscatter) ciopts(recast(rcap)) ///
		xscale(log) xlabel(0 0.0002 0.0004 0.0008 0.0016 0.0032 0.0064) ///
		xline(`mean_`y'') ///
		xtitle("Annualized death rate") ytitle("Age (yrs)") 
	graph export "${output}/fig7a1_covid_rate_age_`y'.png", replace
		
	local y "death"
	reg adj_covid`y' [pw= adj_covid`y'_pwt]
	local mean_`y' = _b[_cons]
	reg adj_covid`y' i.agebin i.sex [pw= adj_covid`y'_pwt], noconstant	
	coefplot, recast(rscatter) ciopts(recast(rcap)) ///
		xline(`mean_`y'') ///
		xtitle("Deaths (millions)") ytitle("Age (yrs)")
		// xscale(log) /// // xlabel(0 0.0002 0.0004 0.0008 0.0016 0.0032 0.0064)
	graph export "${output}/fig7a2_covid_age_`y'.png", replace
	
}

************************************************
**** a - fraction of deaths - by income ****
************************************************

if `income'== 1 { // covid death rate by income group
	
	**** age group all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear 

	** age group indicators
	g agegrp = "0-20" if age_unit == "Months" | age_value < 21
	local HI 40 60 80
	forval lo = 21(20)61{
		gettoken hi HI:HI
		replace agegrp = "`lo'-`hi'" if inrange(age_value, `lo', `lo'+19) & age_unit == "Years"
	}
	replace agegrp = ">80" if age_value > 80 & age_unit == "Years" 
	
	*************
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name income
	do "$code/calc_dr.do"
	**************
	
	
	stop
	
	
	g year = year(${date_of_DEATH})
	drop if year<2020

	** plot
	g lower = 0
	g upper = .2
	g filler = 0

	** Cleaning: Label age, sex group var, scale death variable
	la var agegrp "age group"
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_coviddeath_pwt = adj_coviddeath_pwt/1000000 // scale by millions
	*ereplace upper = max(ann_adj_coviddr_pwt) 
	encode agegrp, g(agebin)
	tab agebin
	
	encode sex, g(male)
	la var male "sex"
	
	* Coefplot
	
	set scheme stcolor	
	
	local y "dr"
	reg ann_adj_covid`y' [pw= ann_adj_covid`y'_pwt]
	local mean_`y' = _b[_cons]
	reg ann_adj_covid`y' i.agebin i.male [pw= ann_adj_covid`y'_pwt], noconstant	
	coefplot, recast(rscatter) ciopts(recast(rcap)) ///
		xscale(log) xlabel(0 0.0002 0.0004 0.0008 0.0016 0.0032 0.0064) ///
		xline(`mean_`y'') ///
		xtitle("Annualized death rate") ytitle("Age (yrs)") 
	graph export "${output}/fig7a1_covid_rate_age_`y'.png", replace
		
	local y "death"
	reg adj_covid`y' [pw= adj_covid`y'_pwt]
	local mean_`y' = _b[_cons]
	reg adj_covid`y' i.agebin i.sex [pw= adj_covid`y'_pwt], noconstant	
	coefplot, recast(rscatter) ciopts(recast(rcap)) ///
		xline(`mean_`y'') ///
		xtitle("Deaths (millions)") ytitle("Age (yrs)")
		// xscale(log) /// // xlabel(0 0.0002 0.0004 0.0008 0.0016 0.0032 0.0064)
	graph export "${output}/fig7a2_covid_age_`y'.png", replace
	
}

