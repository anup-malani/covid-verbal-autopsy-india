
** toggles
local sample 0 // unique persons & hh responding to sample
local round 0 // unique persons & hh in responding per round
* local sanity 1 // sanity check on dead and living populations by cause and year
 * sanity check has been done in a separate do file
local fig1 1 // living sample
local fig2 1 // dead sample
local figS1 0 // reporting time
* local figS2 0 // sanity check
local fig3a 1 // death counts by COD
local fig3b 1 // death counts by COD, normalized
local fig3c 0 // death counts by COD, only adj. for under-incl.
local fig3d 0 // death counts by COD, only adj. for under-incl., normalized
local fig4 1 // death rate
local fig5a 1  // death rate by COD
local fig5b 1  // death rate by COD, normalized
local fig6  1 // death share by COD 
local fig7a 1 // covid death rate by age
local fig7b 1 // covid death rate by rural
* local fig8 1 // covid death rate by income
* local fig9 1 // covid death rate by zone
local tab1 1 // yearly covid death rate by income quartile
local tab2 1 // yearly covid death rate by zone
local map 1 // state map

********************************************************************************
*			  Sample and response rates                            *
*
********************************************************************************

if `sample'==1 { // unique persons & hh responding to sample
**# Bookmark

	** dropped observations with response_status == "Non-Response" 
	use "$input/CPHS/people_of_india_all_cleaned.dta", clear
	g year = year(msc)
	
	unique hh_id mem_id
	unique hh_id
	unique hh_id if region_type == "RURAL"	
	** Number of unique values of hh_id mem_id is  1161356
	** Number of unique values of hh_id is  216714
	** Number of unique values of hh_id is  71673
	
	keep if inrange(year,2018,2021)
	unique hh_id mem_id 
	unique hh_id
	unique hh_id if region_type == "RURAL"	
	** Number of unique values of hh_id mem_id is  892755 (in 2018-2021)
	** Number of unique values of hh_id is  174003 (in 2018-2021)
	** Number of unique values of hh_id is  62049 (in 2018-2021)
}

********************************************************************************
* 		     Average Sample Size per round                            *
*
*******************************************************************************

if `round'==1 { // unique persons & hh in responding per round
	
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
	sort cphs_wt
	****************** average persons
	preserve
	duplicates drop hh_id mem_id round, force
	g respond_n = 1
	g pos_wt_n = 1 if cphs_wt > 0
	collapse (sum) respond_n pos_wt_n, by (round)
	mean respond_n pos_wt_n
	/*
Mean estimation                             Number of obs = 12

--------------------------------------------------------------
             |       Mean   Std. err.     [95% conf. interval]
-------------+------------------------------------------------
   respond_n |   645189.4   28949.55      581471.9    708906.9
    pos_wt_n |   511179.6   25631.66      454764.7    567594.5
--------------------------------------------------------------

	*/

	****************** average HHs
	restore 
	gsort -cphs_wt
	duplicates drop hh_id round, force
	g respond_n = 1
	g pos_wt_n = 1 if cphs_wt > 0
	collapse (sum) respond_n pos_wt_n, by (round)
	mean respond_n pos_wt_n
	**# Bookmark	re-run
	/*
Mean estimation                             Number of obs = 12

--------------------------------------------------------------
             |       Mean   Std. err.     [95% conf. interval]
-------------+------------------------------------------------
   respond_n |   131199.8   6228.225      117491.5      144908
    pos_wt_n |   76658.17   4828.779       66030.1    87286.24
--------------------------------------------------------------

	*/
	
}

********************************************************************************
* 		     Sanity checks                            *
*
*******************************************************************************
* 
* if `sanity'==0 {
* 	
* 	* Save file of CPHS living, responsive people
* 	
* 	use "$input/raw_income_pyramids/weight.dta", clear
* 	label data "All individuals surveyed for each month who responded"
* 	* drop if unadj_wt==0
* 	* save "$input/raw_income_pyramids/cphs_living_responsive.dta", clear
* 	
* 	g cphs_living = unadj_wt>0
* 	g cphs_dead = member_status=="Dead"
* 	g cphs = (unadj_wt>0 | member_status=="Dead")
* 	
* 	drop if year == 2017 | year == 2022
* 	
* 	preserve
* 	
* 	collapse (sum) cphs cphs_dead cphs_living pop_living = unadj_wt ///
* 		, by(msc_m)	
* 		
* 	
* } 
* 	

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
	drop if ${date_of_DEATH} < $begin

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
		line sampleN_scale ${date_of_DEATH}, lc(blue) || ///
		line sampleN_wt_scale ${date_of_DEATH}, lwidth(thick) yaxis(2) ///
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
	merge 1:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta"   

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
		line death death_p adj_death_p ${date_of_DEATH} || ///
		line adj_death_pwt_scale ${date_of_DEATH}, lwidth(thick) yaxis(2) ///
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
	
	** key statistics
	
	g VAnonresp_adj = death_p / death
	g Underincl_adj = adj_death / death
**# Bookmark re-run	
	su VAnonresp_adj Underincl_adj
	/*
	

    Variable |        Obs        Mean    Std. dev.       Min        Max
-------------+---------------------------------------------------------
VAnonresp_~j |         46    1.346257    .0959276   1.236136   1.565656
Underincl_~j |         46    1.010564    .0359712   .9999999   1.176798


	*/
	
	list ${date_of_DEATH} VAnonresp_adj Underincl_adj
	
	/*
     +---------------------------------+
     |   ${date_of_DEATH}   VAnonr~j   Underi~j |
     |---------------------------------|
  1. | 01jan2018   1.255388          1 |
  2. | 01feb2018   1.288034          1 |
  3. | 01mar2018   1.267633          1 |
  4. | 01apr2018   1.247085          1 |
  5. | 01may2018   1.236136          1 |
     |---------------------------------|
  6. | 01jun2018   1.279967          1 |
  7. | 01jul2018   1.285246   .9999999 |
  8. | 01aug2018   1.309876   .9999999 |
  9. | 01sep2018   1.287768          1 |
 10. | 01oct2018   1.240312   .9999999 |
     |---------------------------------|
 11. | 01nov2018   1.262859          1 |
 12. | 01dec2018   1.253071          1 |
 13. | 01jan2019   1.257228          1 |
 14. | 01feb2019   1.333971          1 |
 15. | 01mar2019    1.26279          1 |
     |---------------------------------|
 16. | 01apr2019   1.311899          1 |
 17. | 01may2019   1.279009   1.000086 |
 18. | 01jun2019   1.300717   1.000089 |
 19. | 01jul2019   1.327313   1.000092 |
 20. | 01aug2019   1.379632   1.000095 |
     |---------------------------------|
 21. | 01sep2019   1.295384   1.000183 |
 22. | 01oct2019   1.317296    1.00019 |
 23. | 01nov2019   1.355028   1.000197 |
 24. | 01dec2019   1.402437   1.000205 |
 25. | 01jan2020   1.487262   1.000302 |
     |---------------------------------|
 26. | 01feb2020   1.482529   1.000315 |
 27. | 01mar2020   1.483755   1.000985 |
 28. | 01apr2020   1.462635   1.001032 |
 29. | 01may2020   1.415522   1.001158 |
 30. | 01jun2020   1.529029   1.001219 |
     |---------------------------------|
 31. | 01jul2020   1.559279   1.001672 |
 32. | 01aug2020   1.534395   1.001933 |
 33. | 01sep2020   1.408505   1.002502 |
 34. | 01oct2020   1.438858   1.002541 |
 35. | 01nov2020   1.505557   1.002873 |
     |---------------------------------|
 36. | 01dec2020   1.565656   1.002919 |
 37. | 01jan2021   1.279991   1.004489 |
 38. | 01feb2021   1.289641   1.004142 |
 39. | 01mar2021   1.356112   1.007665 |
 40. | 01apr2021   1.276384   1.008516 |
     |---------------------------------|
 41. | 01may2021    1.30725   1.012165 |
 42. | 01jun2021   1.264885   1.011662 |
 43. | 01jul2021   1.329066   1.035548 |
 44. | 01aug2021   1.318127   1.033379 |
 45. | 01sep2021   1.271755    1.17097 |
     |---------------------------------|
 46. | 01oct2021   1.325569   1.176798 |
     +---------------------------------+



	*/
	
}

************************************
**** figure S1 - reporting delay ****
************************************

if `figS1'==1 { // reporting time

	** load data
	use "$input/using_${using}/collapsed_pwt.dta", clear
	g report_rate = 1/multiplier
	
	** clean data
	*reshape long avg_multiplier, i(${date_of_DEATH}) j(multiplier_index)
	*duplicates drop avg_multiplier, force
	*g report_rate = (48-avg_multiplier)/48

	** plot
	twoway line report_rate multiplier_index, ///
		ytitle("Fraction of deaths reported to CPHS") ///
		xtitle("Months after death occurred") 
	graph export "${output}/figS1_reportdelay.png", replace
**## Bookmark: new report rate 
	list multiplier_index report_rate 
	/*
     +---------------------+
     | multip~x   report~e |
     |---------------------|
  1. |       48   .9791667 |
  2. |       47   .9791667 |
  3. |       46   .9791667 |
  4. |       45   .9791667 |
  5. |       44   .9791667 |
     |---------------------|
  6. |       43   .9791667 |
  7. |       42   .9791667 |
  8. |       41   .9791667 |
  9. |       40   .9791667 |
 10. |       39   .9791667 |
     |---------------------|
 11. |       38   .9791667 |
 12. |       37   .9791667 |
 13. |       36   .9791667 |
 14. |       35   .9791667 |
 15. |       34   .9791667 |
     |---------------------|
 16. |       33   .9791667 |
 17. |       32   .9791649 |
 18. |       31   .9791648 |
 19. |       30   .9791648 |
 20. |       29   .9791647 |
     |---------------------|
 21. |       28   .9791629 |
 22. |       27   .9791627 |
 23. |       26   .9791626 |
 24. |       25   .9791624 |
 25. |       24   .9791604 |
     |---------------------|
 26. |       23   .9791601 |
 27. |       22   .9791461 |
 28. |       21   .9791452 |
 29. |       20   .9791425 |
 30. |       19   .9791413 |
     |---------------------|
 31. |       18   .9791318 |
 32. |       17   .9791264 |
 33. |       16   .9791145 |
 34. |       15   .9791138 |
 35. |       14   .9791068 |
     |---------------------|
 36. |       13   .9791058 |
 37. |       12   .9790732 |
 38. |       11   .9790804 |
 39. |       10    .979007 |
 40. |        9   .9789892 |
     |---------------------|
 41. |        8   .9789132 |
 42. |        7   .9789237 |
 43. |        6   .9784261 |
 44. |        5   .9784713 |
 45. |        4   .9756048 |
     |---------------------|
 46. |        3   .9754834 |
     +---------------------+

	*/
	
	

	

}

/*
************************************
**** figure S2 - sanity check ****
************************************
* 
* if `figS2' == 1 {
* 	
* 	** load data
* 	use "$input/raw_income_pyramids/weight.dta", clear  
* 
* 	** appending death data
* 	clear 
* 	local person_files: dir "$input/raw_income_pyramids/weight" files "*rev.dta" 
* 	
* 	foreach yr in `person_files'{
* 		di "`yr'"
* 		append using "$input/raw_income_pyramids/weight/`yr'"
* 		** we only keep the observations with the earliest survey month within each dataset
* 		** that gives us the observation in the latest dataset by income msc
* 		*keep if msc_m == msc_min_m
* 		drop if response_status=="Non-Response"
* 		* drop if unadj_wt == 0	
* 	}
* 
* 	
* }
*/
**********************************
**** figure 3 - deaths by COD ****
**********************************

if `fig3a'==1 {  // death counts by COD

	** load data
	use "$input/using_${using}/cod_Menon_p.dta", clear

	** clean data
	g year = year(${date_of_DEATH})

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
		line adj_coviddeath_p ${date_of_DEATH}, lp(solid) lw(thick) || ///
		line `top5' ${date_of_DEATH}, lp(solid) || ///
		line adj_other_p ${date_of_DEATH}, lp(dash) lc(blue) ///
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

	**## Bookmark: max of covid deaths
	list ${date_of_DEATH} adj_coviddeath_p
	/*
     +----------------------+
     |   ${date_of_DEATH}   adj_co.. |
     |----------------------|
  1. | 01jan2018          0 |
  2. | 01feb2018          0 |
  3. | 01mar2018          0 |
  4. | 01apr2018          0 |
  5. | 01may2018          0 |
     |----------------------|
  6. | 01jun2018          0 |
  7. | 01jul2018          0 |
  8. | 01aug2018          0 |
  9. | 01sep2018          0 |
 10. | 01oct2018          0 |
     |----------------------|
 11. | 01nov2018          0 |
 12. | 01dec2018          0 |
 13. | 01jan2019          0 |
 14. | 01feb2019          0 |
 15. | 01mar2019          0 |
     |----------------------|
 16. | 01apr2019          0 |
 17. | 01may2019          0 |
 18. | 01jun2019          0 |
 19. | 01jul2019          0 |
 20. | 01aug2019          0 |
     |----------------------|
 21. | 01sep2019          0 |
 22. | 01oct2019          0 |
 23. | 01nov2019          0 |
 24. | 01dec2019          0 |
 25. | 01jan2020    50.1187 |
     |----------------------|
 26. | 01feb2020   26.28871 |
 27. | 01mar2020   59.81111 |
 28. | 01apr2020   86.70916 |
 29. | 01may2020   169.1428 |
 30. | 01jun2020   158.7426 |
     |----------------------|
 31. | 01jul2020   114.8155 |
 32. | 01aug2020   102.4051 |
 33. | 01sep2020   116.0558 |
 34. | 01oct2020   78.88588 |
 35. | 01nov2020   88.12595 |
     |----------------------|
 36. | 01dec2020     103.03 |
 37. | 01jan2021   74.40238 |
 38. | 01feb2021   60.87509 |
 39. | 01mar2021   91.18633 |
 40. | 01apr2021   125.7339 |
     |----------------------|
 41. | 01may2021   193.3798 |
 42. | 01jun2021   135.3794 |
 43. | 01jul2021   96.89437 |
 44. | 01aug2021    118.489 |
 45. | 01sep2021    68.7575 |
     |----------------------|
 46. | 01oct2021   77.34064 |
     +----------------------+


*/
	
	**## Bookmark: resp deaths is not significantly affected by pandemic
	g pandemic = inrange(year,2020,2021)
	g adj_respdeath_p_log = log(adj_respiratorydeath_p)
	tab year, g(yr)
	/*
	
       year |      Freq.     Percent        Cum.
------------+-----------------------------------
       2018 |         12       26.09       26.09
       2019 |         12       26.09       52.17
       2020 |         12       26.09       78.26
       2021 |         10       21.74      100.00
------------+-----------------------------------
      Total |         46      100.00

*/
	
	reg adj_respdeath_p_log pandemic
	/*
------------------------------------------------------------------------------
adj_respde~g | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
    pandemic |  -.1011484   .1099215    -0.92   0.362    -.3226806    .1203837
       _cons |   4.527635   .0760177    59.56   0.000     4.374431    4.680838
------------------------------------------------------------------------------

*/
	reg adj_respdeath_p_log yr2 yr3 yr4
	/*
------------------------------------------------------------------------------
adj_respde~g | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
         yr2 |   .5197497   .1333419     3.90   0.000     .2506549    .7888445
         yr3 |   .1529221   .1333419     1.15   0.258    -.1161727    .4220169
         yr4 |   .1656916   .1398501     1.18   0.243    -.1165374    .4479206
       _cons |    4.26776   .0942869    45.26   0.000     4.077481    4.458039
------------------------------------------------------------------------------


*/
	reg adj_respdeath_p_log yr2 pandemic
	/*
------------------------------------------------------------------------------
adj_respde~g | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
         yr2 |   .5197497   .1317953     3.94   0.000     .2539591    .7855403
    pandemic |   .1587264   .1158546     1.37   0.178    -.0749166    .3923694
       _cons |    4.26776   .0931934    45.79   0.000     4.079817    4.455702
------------------------------------------------------------------------------


*/
	
}



if `fig3b'==1 {  // death counts by COD, normalized

	** load data
	use "$input/using_${using}/cod_Menon_p.dta", clear

	** clean data
	g year = year(${date_of_DEATH})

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
		g `v'_norm = `v'/`v'_avg
	}
	
	local top 4.5
	g upper = `top'
	local top_lab = `top'
	g lower = 0
	
	** graph top5 death count
	twoway rarea `shade' || ///
		line adj_coviddeath_p_norm ${date_of_DEATH}, lp(solid) lw(thick) || ///
		line `top5_norm' ${date_of_DEATH}, lp(solid) || ///
		line adj_other_p_norm ${date_of_DEATH}, lp(dash) lc(blue) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(0(.5)4,labsize(vsmall)) ///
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

if `fig3c' == 1 {
		** load data
	use "$input/using_${using}/cod_Menon.dta", clear

	** clean data
	g year = year(${date_of_DEATH})

	** graph parameters
	drop if year < 2018
	local top 300
	g upper = `top'
	local top_lab = `top'
	g lower = 0

	local top5 ///
		adj_cardiovasculardeath ///
		adj_respiratorydeath ///
		adj_accidentsdeath ///
		adj_diarrhoealdeath ///
		adj_malariadeath
	egen top5 = rowtotal(`top5')
	g top6 = top5 + adj_coviddeath
	g adj_other = adj_death - top6
	label variable adj_other "others"

	** graph top5 death count
	twoway rarea `shade' || ///
		line adj_coviddeath ${date_of_DEATH}, lp(solid) lw(thick) || ///
		line `top5' ${date_of_DEATH}, lp(solid) || ///
		line adj_other ${date_of_DEATH}, lp(dash) lc(blue) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(0(50)300,labsize(vsmall)) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) ///
			xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) cols(1) ///
			order(1 "Lockdown" 2 "Covid" 3 "Cardiovascular" 4 "Respiratory" ///
			5 "Accident" 6 "Diarrhoeal" 7 "Malaria" 8 "Other")) ///
		xtitle("Date") ytitle("Death count only adjusted for under-incl.") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 

	graph export "${output}/fig3c_top5death.png", replace
}


if `fig3d'==1 {  // death counts by COD, normalized, only adj. for under-incl.

	** load data
	use "$input/using_${using}/cod_Menon.dta", clear

	** clean data
	g year = year(${date_of_DEATH})

	** graph parameters
	drop if year < 2018 | mi(year)

	local top5 ///
		adj_cardiovasculardeath ///
		adj_respiratorydeath ///
		adj_accidentsdeath ///
		adj_diarrhoealdeath ///
		adj_malariadeath
	
	egen top5 = rowtotal(`top5')
	g top6 = top5 + adj_coviddeath
	g adj_other = adj_death - top6
	label variable adj_other "others"
	
	local top5_norm 
	foreach v in `top5'{
		** all time average
		egen `v'_avg = mean(cond(year<2020 & year>2017, `v', .))
		g `v'_norm = `v'/`v'_avg
		local top5_norm `top5_norm' `v'_norm
	}
	foreach v in adj_coviddeath adj_other{
		egen `v'_avg = mean(cond(year<2020 & year>2017, `v', .))
		g `v'_norm = `v'/`v'_avg
	}
	
	local top 4.5
	g upper = `top'
	local top_lab = `top'
	g lower = 0
	
	** graph top5 death count
	twoway rarea `shade' || ///
		line adj_coviddeath_norm ${date_of_DEATH}, lp(solid) lw(thick) || ///
		line `top5_norm' ${date_of_DEATH}, lp(solid) || ///
		line adj_other_norm ${date_of_DEATH}, lp(dash) lc(blue) ///
		sort xmtick(#10) ///
		xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) /// 
		ylabel(0(.5)4,labsize(vsmall)) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) ///
			xline($event5, lcolor(purple)) ///
		legend(ring(0) position(10) cols(1) ///
			order(1 "Lockdown" 2 "Covid" 3 "Cardiovascular" 4 "Respiratory" ///
			5 "Accident" 6 "Diarrhoeal" 7 "Malaria" 8 "Other")) ///
		xtitle("Date") ytitle("Death count only adjusted for under-incl., normalized based on 20018-2019") ///
		text(`top_lab' $event1lab "Pandemic" "starts", ///
			si(vsmall) c(red) j(right)) ///
		text(`top_lab' $event4lab "Wave 1" "peak", ///
			si(vsmall) c(orange) j(left)) ///
		text(`top_lab' $event5lab "Wave 2" "peak", ///
			si(vsmall) c(purple) j(left)) 

	graph export "${output}/fig3d_top5death_norm.png", replace
}
******************************************
**** figure 4 - death rt - all cause  ****
******************************************

if `fig4'==1 { // death rate

	** load data
	use "$input/using_${using}/collapsed_pwt.dta", clear  
	merge 1:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_p.dta"   

	** clean 
	*cap replace adj_dr_p = adj_death_p / sampleN
	
	** graph parameters
	local top 0.06
	g upper = `top'
	local top_lab = `top'
	g lower = 0

	drop if ${date_of_DEATH} < $begin 
	drop if adj_dr_pwt==.

	*replace adj_dr_p = adj_death_p/sampleN
	
	g ann_dr = dr*12
	g ann_adj_dr_p = adj_dr_p*12
	g ann_adj_dr_pwt = adj_dr_pwt*12

	twoway rarea `shade' || ///
		line ann_dr ann_adj_dr_p ${date_of_DEATH} || ///
		line ann_adj_dr_pwt ${date_of_DEATH}, lwidth(thick) ///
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

	list ${date_of_DEATH} ann_adj_dr_pwt
	/*
**## Bookmark: peak in 2020May
     +----------------------+
     |   ${date_of_DEATH}   ann_ad~t |
     |----------------------|
  1. | 01jan2018   .0079502 |
  2. | 01feb2018   .0073444 |
  3. | 01mar2018   .0063899 |
  4. | 01apr2018   .0054797 |
  5. | 01may2018   .0068185 |
     |----------------------|
  6. | 01jun2018   .0050318 |
  7. | 01jul2018   .0069835 |
  8. | 01aug2018   .0059266 |
  9. | 01sep2018   .0075628 |
 10. | 01oct2018   .0070669 |
     |----------------------|
 11. | 01nov2018   .0092293 |
 12. | 01dec2018   .0085462 |
 13. | 01jan2019   .0105717 |
 14. | 01feb2019   .0120273 |
 15. | 01mar2019    .010638 |
     |----------------------|
 16. | 01apr2019   .0142601 |
 17. | 01may2019   .0114178 |
 18. | 01jun2019   .0117393 |
 19. | 01jul2019   .0124068 |
 20. | 01aug2019   .0129318 |
     |----------------------|
 21. | 01sep2019   .0145511 |
 22. | 01oct2019   .0158012 |
 23. | 01nov2019   .0163993 |
 24. | 01dec2019    .015831 |
 25. | 01jan2020   .0176309 |
     |----------------------|
 26. | 01feb2020    .018052 |
 27. | 01mar2020   .0185798 |
 28. | 01apr2020   .0225621 |
 29. | 01may2020   .0364916 |
 30. | 01jun2020   .0347532 |
     |----------------------|
 31. | 01jul2020   .0242997 |
 32. | 01aug2020   .0213669 |
 33. | 01sep2020   .0256824 |
 34. | 01oct2020   .0220482 |
 35. | 01nov2020   .0220971 |
     |----------------------|
 36. | 01dec2020   .0223725 |
 37. | 01jan2021   .0165208 |
 38. | 01feb2021   .0158235 |
 39. | 01mar2021   .0148725 |
 40. | 01apr2021   .0231431 |
     |----------------------|
 41. | 01may2021   .0274334 |
 42. | 01jun2021   .0191319 |
 43. | 01jul2021   .0140531 |
 44. | 01aug2021   .0162392 |
 45. | 01sep2021   .0168057 |
     |----------------------|
 46. | 01oct2021   .0153436 |
     +----------------------+


	 */
	
	*twoway line ann_adj_dr_p ${date_of_DEATH}
	
}

***************************************
**** figure 5 - death rt - by COD  ****
***************************************

if `fig5a'==1 { // death rate by COD

	** load data
	use "$input/using_${using}/cod_Menon_pwt.dta", clear

	** clean data
	g year = year(${date_of_DEATH})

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
		line adj_coviddr_pwt ${date_of_DEATH}, lp(solid) lw(thick) || ///
		line `top5' ${date_of_DEATH}, lp(solid) || ///
		line adj_otherdr_pwt ${date_of_DEATH}, lp(dash) lc(blue) ///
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
	
	list ${date_of_DEATH} adj_coviddr_pwt adj_cardiovasculardr_pwt adj_otherdr_pwt adj_diarrhoealdr_pwt
	/*
     +-------------------------------------------------------+
     |   ${date_of_DEATH}   adj_co..   adj_ca..   adj_ot~t   adj_di.. |
     |-------------------------------------------------------|
  1. | 01jan2018          0   .0019759   .0034073   .0004578 |
  2. | 01feb2018          0    .002354   .0022554   .0003789 |
  3. | 01mar2018          0   .0017619   .0015932   .0004923 |
  4. | 01apr2018          0   .0018266   .0012697   .0003747 |
  5. | 01may2018          0   .0017378   .0025152   .0002465 |
     |-------------------------------------------------------|
  6. | 01jun2018          0   .0012022   .0018333     .00041 |
  7. | 01jul2018          0   .0022573   .0023947   .0004502 |
  8. | 01aug2018          0   .0016067   .0019656   .0003484 |
  9. | 01sep2018          0   .0019054   .0027914   .0006372 |
 10. | 01oct2018          0   .0016787   .0026353   .0004541 |
     |-------------------------------------------------------|
 11. | 01nov2018          0   .0025025   .0029537    .000375 |
 12. | 01dec2018          0   .0025356   .0025312   .0006334 |
 13. | 01jan2019          0   .0035843   .0030635   .0005674 |
 14. | 01feb2019          0   .0039252   .0041373    .000727 |
 15. | 01mar2019          0   .0027146   .0034414   .0004701 |
     |-------------------------------------------------------|
 16. | 01apr2019          0   .0032506   .0053501   .0007383 |
 17. | 01may2019          0   .0033176   .0038515   .0005951 |
 18. | 01jun2019          0   .0043105    .003598   .0005768 |
 19. | 01jul2019          0   .0042793   .0036034   .0006355 |
 20. | 01aug2019          0   .0034643   .0046026   .0006671 |
     |-------------------------------------------------------|
 21. | 01sep2019          0   .0048687   .0047587   .0008642 |
 22. | 01oct2019          0   .0057156   .0040511   .0009082 |
 23. | 01nov2019          0   .0057832     .00459   .0006799 |
 24. | 01dec2019          0   .0030732   .0063678   .0007729 |
 25. | 01jan2020   .0019548   .0059075   .0063644   .0008288 |
     |-------------------------------------------------------|
 26. | 01feb2020   .0013061   .0072346   .0059452   .0004706 |
 27. | 01mar2020   .0017054   .0049755   .0064041   .0007472 |
 28. | 01apr2020   .0021794   .0053248    .007333   .0023247 |
 29. | 01may2020   .0033165    .009008   .0119088   .0026987 |
 30. | 01jun2020   .0041332   .0102928   .0101137   .0025284 |
     |-------------------------------------------------------|
 31. | 01jul2020   .0018376   .0064212   .0067545   .0016678 |
 32. | 01aug2020   .0021178   .0052751   .0069241   .0022172 |
 33. | 01sep2020   .0023388   .0070411    .007541   .0013867 |
 34. | 01oct2020   .0021463   .0063742   .0072241   .0015345 |
 35. | 01nov2020   .0018484   .0065125   .0067215   .0009779 |
     |-------------------------------------------------------|
 36. | 01dec2020   .0032092   .0069005   .0057754   .0013676 |
 37. | 01jan2021   .0014024   .0053604   .0047954   .0008711 |
 38. | 01feb2021   .0021333   .0032403    .005333   .0012043 |
 39. | 01mar2021   .0021369   .0035864   .0032627   .0015305 |
 40. | 01apr2021   .0028659   .0063049   .0064066   .0021521 |
     |-------------------------------------------------------|
 41. | 01may2021   .0033143     .00725    .008706   .0015877 |
 42. | 01jun2021   .0030859   .0054916   .0051979   .0009723 |
 43. | 01jul2021   .0021953   .0040995   .0039143    .000795 |
 44. | 01aug2021   .0028741   .0049553   .0042205   .0008416 |
 45. | 01sep2021   .0016395   .0049152   .0044307   .0011118 |
     |-------------------------------------------------------|
 46. | 01oct2021   .0014157   .0045617   .0046116   .0010706 |
     +-------------------------------------------------------+


	*/
	
	
	** resp deaths not signficantly lower in pandemic?
	**# Bookmark
	tab year, g(yr)
	g pandemic = inrange(year,2020,2021)
	g adj_respdr_pwt_log = log(adj_respiratorydr_pwt)
	reg adj_respdr_pwt_log yr2 yr3 yr4
	reg adj_respdr_pwt_log pandemic
	**# Bookmark: pandemic is statistically significant in the yr2 pandemic model
	reg adj_respdr_pwt_log yr2 pandemic 	
	reg adj_respdr_pwt_log yr1 yr3 yr4
	/*
.         tab year, g(yr)

       year |      Freq.     Percent        Cum.
------------+-----------------------------------
       2018 |         12       26.09       26.09
       2019 |         12       26.09       52.17
       2020 |         12       26.09       78.26
       2021 |         10       21.74      100.00
------------+-----------------------------------
      Total |         46      100.00

.         g pandemic = inrange(year,2020,2021)

.         g adj_respdr_pwt_log = log(adj_respiratorydr_pwt)

.         reg adj_respdr_pwt_log yr2 yr3 yr4

      Source |       SS           df       MS      Number of obs   =        46
-------------+----------------------------------   F(3, 42)        =     10.44
       Model |  2.94529482         3  .981764941   Prob > F        =    0.0000
    Residual |  3.94996218        42  .094046719   R-squared       =    0.4271
-------------+----------------------------------   Adj R-squared   =    0.3862
       Total |    6.895257        45  .153227933   Root MSE        =    .30667

------------------------------------------------------------------------------
adj_respdr~g | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
         yr2 |   .6074782   .1251977     4.85   0.000     .3548191    .8601373
         yr3 |   .5798674   .1251977     4.63   0.000     .3272083    .8325265
         yr4 |   .5201974   .1313084     3.96   0.000     .2552063    .7851885
       _cons |  -6.636176   .0885281   -74.96   0.000    -6.814833   -6.457519
------------------------------------------------------------------------------

.         reg adj_respdr_pwt_log pandemic

      Source |       SS           df       MS      Number of obs   =        46
-------------+----------------------------------   F(1, 44)        =      5.06
       Model |  .711695443         1  .711695443   Prob > F        =    0.0295
    Residual |  6.18356156        44   .14053549   R-squared       =    0.1032
-------------+----------------------------------   Adj R-squared   =    0.0828
       Total |    6.895257        45  .153227933   Root MSE        =    .37488

------------------------------------------------------------------------------
adj_respdr~g | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
    pandemic |   .2490056   .1106509     2.25   0.029     .0260033    .4720078
       _cons |  -6.332437   .0765222   -82.75   0.000    -6.486657   -6.178216
------------------------------------------------------------------------------

.         **# Bookmark: pandemic is statistically significant in the yr2 pandemi
> c model
.         reg adj_respdr_pwt_log yr2 pandemic     

      Source |       SS           df       MS      Number of obs   =        46
-------------+----------------------------------   F(2, 43)        =     15.85
       Model |  2.92587389         2  1.46293694   Prob > F        =    0.0000
    Residual |  3.96938311        43  .092311235   R-squared       =    0.4243
-------------+----------------------------------   Adj R-squared   =    0.3976
       Total |    6.895257        45  .153227933   Root MSE        =    .30383

------------------------------------------------------------------------------
adj_respdr~g | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
         yr2 |   .6074782   .1240371     4.90   0.000     .3573335    .8576229
    pandemic |   .5527447   .1090347     5.07   0.000     .3328552    .7726341
       _cons |  -6.636176   .0877075   -75.66   0.000    -6.813055   -6.459297
------------------------------------------------------------------------------

.         reg adj_respdr_pwt_log yr1 yr3 yr4

      Source |       SS           df       MS      Number of obs   =        46
-------------+----------------------------------   F(3, 42)        =     10.44
       Model |  2.94529482         3  .981764941   Prob > F        =    0.0000
    Residual |  3.94996218        42  .094046719   R-squared       =    0.4271
-------------+----------------------------------   Adj R-squared   =    0.3862
       Total |    6.895257        45  .153227933   Root MSE        =    .30667

------------------------------------------------------------------------------
adj_respdr~g | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
-------------+----------------------------------------------------------------
         yr1 |  -.6074782   .1251977    -4.85   0.000    -.8601373   -.3548191
         yr3 |  -.0276108   .1251977    -0.22   0.827    -.2802699    .2250483
         yr4 |  -.0872808   .1313084    -0.66   0.510    -.3522719    .1777103
       _cons |  -6.028698   .0885281   -68.10   0.000    -6.207355   -5.850041
------------------------------------------------------------------------------


*/

	
	** does dr different COD vary with COVID dr -- no
	**# Bookmark
	regress adj_coviddr_pwt ///
		adj_cardiovasculardr_pwt ///
		adj_respiratorydr_pwt ///
		adj_accidentsdr_pwt ///
		adj_diarrhoealdr_pwt ///
		adj_malariadr_pwt ///
		adj_otherdr_pwt if pandemic==1
	/*

-------------------------------------------------------------------------------
adj_coviddr~t | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
--------------+----------------------------------------------------------------
adj_car~r_pwt |   .2346893    .146757     1.60   0.131     -.078116    .5474945
adj_res~r_pwt |   .2480824   .2350185     1.06   0.308    -.2528477    .7490125
adj_acc~r_pwt |  -.2559245   .1816104    -1.41   0.179    -.6430178    .1311688
adj_d~ldr_pwt |   .3844985   .3400073     1.13   0.276    -.3402099    1.109207
adj_mal~r_pwt |   .4573325   .7351961     0.62   0.543    -1.109701    2.024366
adj_otherdr~t |  -.0704278   .1541659    -0.46   0.654    -.3990246    .2581689
        _cons |   .0005687   .0004852     1.17   0.259    -.0004656    .0016029
-------------------------------------------------------------------------------


*/
		
}

if `fig5b'==1 { // death rate by COD, normalized

	** load data
	use "$input/using_${using}/cod_Menon_pwt.dta", clear

	** clean data
	g year = year(${date_of_DEATH})

	** graph parameters
	drop if year < 2018  | mi(year)
	local top 4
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
		egen `x'_avg = mean(cond(year<2020 & year>2017, `x', .))
		replace `x' = `x'-`x'_avg
	}
	
	** graph top5 death count
	twoway rarea `shade' || ///
		line adj_coviddr_pwt ${date_of_DEATH}, lp(solid) lw(thick) || ///
		line `top5' ${date_of_DEATH}, lp(solid) || ///
		line adj_otherdr_pwt ${date_of_DEATH}, lp(dash) lc(blue) ///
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
**** figure 6 - fraction of deaths - by COD ****
************************************************

if `fig6'==1 { // death share by COD
	
	** load data
	use "$input/using_${using}/cod_Menon_pwt.dta", clear

	** graph parameters
	g year = year(${date_of_DEATH})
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
	
	*** generate true shares
	foreach x in `top5' adj_coviddeath_pwt adj_other_pwt {
		g `x'_s = `x' / adj_death_pwt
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
		
	** graph top5 death shares
	twoway  ///
		area adj_other_pwt_ps ${date_of_DEATH}, fc(%50) lc(%0) || ///
		area adj_coviddeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_cardiovasculardeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_respiratorydeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_accidentsdeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_diarrhoealdeath_pwt_ps ${date_of_DEATH}, lc(%0) || ///
		area adj_malariadeath_pwt_ps ${date_of_DEATH}, lc(%0) ///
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

	graph export "${output}/fig6_shareCOD.png", replace

	list ${date_of_DEATH} adj_coviddeath_pwt_s
	/*
	     +----------------------+
     |   ${date_of_DEATH}   adj_co.. |
     |----------------------|
  1. | 01jan2018          0 |
  2. | 01feb2018          0 |
  3. | 01mar2018          0 |
  4. | 01apr2018          0 |
  5. | 01may2018          0 |
     |----------------------|
  6. | 01jun2018          0 |
  7. | 01jul2018          0 |
  8. | 01aug2018          0 |
  9. | 01sep2018          0 |
 10. | 01oct2018          0 |
     |----------------------|
 11. | 01nov2018          0 |
 12. | 01dec2018          0 |
 13. | 01jan2019          0 |
 14. | 01feb2019          0 |
 15. | 01mar2019          0 |
     |----------------------|
 16. | 01apr2019          0 |
 17. | 01may2019          0 |
 18. | 01jun2019          0 |
 19. | 01jul2019          0 |
 20. | 01aug2019          0 |
     |----------------------|
 21. | 01sep2019          0 |
 22. | 01oct2019          0 |
 23. | 01nov2019          0 |
 24. | 01dec2019          0 |
 25. | 01jan2020   .1108736 |
     |----------------------|
 26. | 01feb2020   .0723508 |
 27. | 01mar2020   .0917881 |
 28. | 01apr2020   .0965961 |
 29. | 01may2020   .0908851 |
 30. | 01jun2020    .118929 |
     |----------------------|
 31. | 01jul2020   .0756219 |
 32. | 01aug2020   .0991139 |
 33. | 01sep2020   .0910648 |
 34. | 01oct2020   .0973463 |
 35. | 01nov2020   .0836502 |
     |----------------------|
 36. | 01dec2020   .1434458 |
 37. | 01jan2021   .0848856 |
 38. | 01feb2021   .1348155 |
 39. | 01mar2021   .1436793 |
 40. | 01apr2021   .1238327 |
     |----------------------|
 41. | 01may2021   .1208119 |
 42. | 01jun2021   .1612976 |
 43. | 01jul2021   .1562135 |
 44. | 01aug2021   .1769842 |
 45. | 01sep2021   .0975556 |
     |----------------------|
 46. | 01oct2021   .0922631 |
     +----------------------+


*/
	
	**#Bookmark
	regress adj_coviddeath_pwt_s ///
		adj_cardiovasculardeath_pwt_s ///
		adj_respiratorydeath_pwt_s ///
		adj_accidentsdeath_pwt_s ///
		adj_diarrhoealdeath_pwt_s ///
		adj_malariadeath_pwt_s
		/*
-------------------------------------------------------------------------------
adj_covidd~_s | Coefficient  Std. err.      t    P>|t|     [95% conf. interval]
--------------+----------------------------------------------------------------
adj_cardio~_s |  -.3419946   .1460164    -2.34   0.024    -.6371048   -.0468843
adj_respir~_s |   -.925314   .1163414    -7.95   0.000    -1.160449   -.6901791
adj_accide~_s |  -.6639476   .2108122    -3.15   0.003    -1.090015   -.2378802
adj_diarrh~_s |   .2871118   .3619466     0.79   0.432    -.4444097    1.018633
adj_malari~_s |  -.6942324    .515184    -1.35   0.185    -1.735458    .3469933
        _cons |    .363413   .0739718     4.91   0.000     .2139103    .5129156
-------------------------------------------------------------------------------

*/
	test _b[adj_respiratorydeath_pwt_s]==1
		/*
		
 ( 1)  adj_respiratorydeath_pwt_s = 1

       F(  1,    40) =  273.86
            Prob > F =    0.0000



*/
		
}



************************************************
**** figure 6b - fraction of deaths - by COD ****
************************************************

if `fig6b'==1 { // death share by COD
	
	** load data
	use "$input/using_${using}/cod_Menon_pwt.dta", clear

	** graph parameters
	g year = year(${date_of_DEATH})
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
	foreach x in `top5' adj_coviddeath_pwt adj_otherdeath_pwt adj_death_pwt {
		egen `x'_avg = mean(cond(year<2020 & year>2017, `x', .))
		replace `x' = `x'-`x'_avg
	}
	
	*** generate true shares
	foreach x in `top5' adj_coviddeath_pwt adj_other_pwt {
		g `x'_s = `x' / adj_death_pwt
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

	graph export "${output}/fig6_shareCOD_borm.png", replace
}

************************************************
**** figure 7a - fraction of deaths - by COD ****
************************************************

if `fig7a'== 1 { // covid death rate by age
	
	**** age group all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // merged CPHS and VA data, n = 20,600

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

	** Cleaning: Label group var, scale death variable
	la var agegrp "age group"
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_coviddeath_pwt = adj_coviddeath_pwt/1000000 // scale by millions
	*ereplace upper = max(ann_adj_coviddr_pwt) 
	encode agegrp, g(agebin)
	tab agebin
	/*
	  age group |      Freq.     Percent        Cum.
------------+-----------------------------------
       0-20 |         41       20.00       20.00
      21-40 |         41       20.00       40.00
      41-60 |         41       20.00       60.00
      61-80 |         41       20.00       80.00
        >80 |         41       20.00      100.00
------------+-----------------------------------
      Total |        205      100.00
*/
	
	* Coefplot
	
	set scheme stcolor	
	
	local y "dr"
	reg adj_covid`y' [pw= adj_covid`y'_pwt]
	local mean_`y' = _b[_cons]
	reg adj_covid`y' i.agebin [pw= adj_covid`y'_pwt], noconstant	
	coefplot, recast(rscatter) ciopts(recast(rcap)) ///
		xscale(log) xlabel(0 0.0002 0.0004 0.0008 0.0016 0.0032 0.0064) ///
		xline(`mean_`y'') ///
		xtitle("Death rate") ytitle("Age (yrs)") saving("${output}/fig7a1_covid_age_`y'.gph", replace) nodraw
	
	local y "death"
	reg adj_covid`y' [pw= adj_covid`y'_pwt]
	local mean_`y' = _b[_cons]
	reg adj_covid`y' i.agebin [pw= adj_covid`y'_pwt], noconstant	
	coefplot, recast(rscatter) ciopts(recast(rcap)) ///
		xscale(log) /// // xlabel(0 0.0002 0.0004 0.0008 0.0016 0.0032 0.0064)
		xline(`mean_`y'') ///
		xtitle("Deaths (millions)") ytitle("Age (yrs)") saving("${output}/fig7a2_covid_age_`y'.gph", replace) nodraw
	
	local y "death"
	reg covid`y' 
	local mean_`y' = _b[_cons]
	reg covid`y' i.agebin , noconstant	
	coefplot, recast(rscatter) ciopts(recast(rcap)) ///
		/// xscale(log) // xlabel(0 0.0002 0.0004 0.0008 0.0016 0.0032 0.0064)
		xline(`mean_`y'') ///
		xtitle("Deaths") ytitle("Age (yrs)") saving("${output}/fig7a2_covid_age_`y'.gph", replace) nodraw
	
	
	/* Coefplot from Bangalore paper (for reference)
		coefplot ///
			(age_`i', nokey) (sex_`i', nokey) ///
			, msize(large) lw(thick) bylabel(IFN-g) xline(`line_`i'')  ///
			|| , recast(rconnected) ciopts(recast(rcap)) ///
			byopts(xrescale) title("`title_`i''",size(medium)) ///
			xlabel(,labsize(medium)) /// 
			ylabel(,noticks labsize(medium)) // yscale(lstyle(none))
			// note("Average positivity rate = `line_`i'' (dashed line).")
	*/
	set scheme white_tableau
	
	** plot covid dr by age group
	sort ${date_of_DEATH}
	
	twoway rarea `shade' || line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		ytitle("Annualized population death rate from COVID", c(orange)) ///
		sort xmtick(#10) ///
		ylabel(,labsize(vsmall)) ///
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) ///
		xline($event5, lcolor(purple)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" 3 "COVID deaths"))  ///
		xtitle("Date") ///
		|| line adj_coviddeath_pwt ${date_of_DEATH}, yaxis(2)  ///
		xlabel(#8,format(%dm/CY) labsize(tiny) ang(45)) ///
		by(agegrp, edge legend(at(6) position(0)) ///
			r1title("COVID deaths in population (millions)", ///
			color("green") size("small")) note("")) 
	
	graph save "${output}/fig7a_covid_age_dr.gph", replace
	graph export "${output}/fig7a_covid_age_dr.png", replace
	
	
	/*
	**** age group all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // merged CPHS and VA data, n = 20,600

	** age group indicators
	g agegrp = "0-20" if age_unit == "Months" | age_value < 21
	local HI 40 60 80
	forval lo = 21(20)61{
		gettoken hi HI:HI
		replace agegrp = "`lo'-`hi'" if inrange(age_value, `lo', `lo'+19) & age_unit == "Years"
	}
	replace agegrp = ">80" if age_value > 80 & age_unit == "Years" 
	
	
	local leading_cause covid cardiovascular respiratory accidents diarrhoeal malaria
	
	** cod
	foreach v in `leading_cause'{
		g `v'_pwt = `v'*pwt
	}
	drop unadj_wt sampleN_wt

	** collapse to cod x age group x date level
	collapse (sum) `leading_cause' *_pwt, by (agegrp ${date_of_DEATH})

	** merge adjusted weights (WZ: shoudl this be collapsed_pwt.dta?)
	merge m:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta", nogenerate
	drop sampleN*

	ren ${date_of_DEATH} msc
	merge 1:1 agegrp msc using "$input/using_$using/collapsed_panel_age.dta", nogenerate keep(master match)
	ren msc ${date_of_DEATH}
	g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	foreach v in `leading_cause'{
		g adj_`v' =.
		g adj_`v'_pwt =.
		forvalues i=0/47{
			local j 48-`i'
			local j "`=`j''"
			replace adj_`v'= `v'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`v'_pwt = `v'_pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		}	
		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	} 
	drop ${date_of_DEATH}_m

	g year = year(${date_of_DEATH})
	drop if year<2020

	** plot
	g lower = 0
	g upper = .2
	g filler = 0

	** plot covid dr by age group
	la var agegrp "age group"
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_covid_pwt = adj_covid_pwt/1000000 // scale by millions
	ereplace upper = max(ann_adj_coviddr_pwt) 

	twoway rarea `shade' || ///
		line adj_covid_pwt ${date_of_DEATH}, yaxis(2) || ///
		line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		sort xmtick(#10) ///
		xlabel(#4, format(%dm/CY) labsize(tiny)) ///
		ylabel(,labsize(vsmall)) ///
		by(agegrp, edge legend(at(6) position(0))) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" 3 "COVID deaths"))  ///
		xtitle("Date") ///
		ytitle("Annualized population death rate from COVID", c(green)) 

	*graph export "${output}/fig7a_covid_age_dr.png", replace
	*/
}


*********************************************************
**** figure 7b - fraction of deaths - by rural/urban ****
*********************************************************

if `fig7b'== 1 {
	
	**** rural/urban all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // lod merged CPHS and VA data, n = 20,600
	
	*************
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name region
	do "$code/calc_dr.do"
	**************
	
	/*
	***************
	** cod
	local leading_cause covid cardiovascular respiratory accidents diarrhoeal malaria
	foreach v in `leading_cause'{
		g `v'_pwt = `v'*pwt
	}
	drop unadj_wt sampleN_wt
	
	** collapse to cod x age group x date level
	collapse (sum) `leading_cause' *_pwt, by (region_type ${date_of_DEATH})

	** merge adjusted weights (WZ: shoudld this be collapsed_pwt.dta?)
	merge m:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta", nogenerate
	drop sampleN*

	ren ${date_of_DEATH} msc
	merge 1:1 region_type msc using "$input/using_$using/collapsed_panel_region.dta", nogenerate keep(master match)

	ren msc ${date_of_DEATH}

	g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	foreach v in `leading_cause'{
		g adj_`v' =.
		g adj_`v'_pwt =.
		forvalues i=0/47{
			local j 48-`i'
			local j "`=`j''"
			replace adj_`v'= `v'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`v'_pwt = `v'_pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		}	
		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	} 
	drop ${date_of_DEATH}_m
	ren adj_covid_pwt adj_coviddeath_pwt 
	***************
	*/
		
	g year = year(${date_of_DEATH})
	drop if year<2020

	
	** plot
	g lower = 0
	g filler = 0

	la var region "urban/rural status"
	replace region = "Urban" if region=="URBAN" 
	replace region = "Rural" if region=="RURAL" 
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	*replace adj_covid_pwt = adj_covid_pwt/1000000 // scale by millions
	replace adj_coviddeath_pwt = adj_coviddeath_pwt/1000000 // scale by millions
	g upper = .006
	
	twoway rarea `shade' || line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		ytitle("Annualized population death rate from COVID", c(orange)) ///
		sort xmtick(#10) ///
		ylabel(,labsize(vsmall)) ///
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) ///
		xline($event5, lcolor(purple)) ///
		xtitle("Date") ///
		|| line adj_coviddeath_pwt ${date_of_DEATH}, yaxis(2)  ///
		xlabel(#8,format(%dm/CY) labsize(tiny) ang(45)) ///
		ylabel(0(0.1).4, axis(2)) ///
		by(region, edge legend(at(6) position(0)) ///
			r1title("COVID deaths in population (millions)", ///
			color("green") size("small")) note("")) 
/*
	twoway rarea `shade' || ///
		line adj_coviddeath_pwt ${date_of_DEATH}, yaxis(2) || ///
		*line adj_covid_pwt ${date_of_DEATH}, yaxis(2) || ///
		line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		sort xmtick(#10) ///
		xlabel(#4, format(%dm/CY) labsize(tiny)) ///
		ylabel(,labsize(vsmall)) ///
		by(region, edge legend(at(6) position(0))) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" "(left y-axis)" 3 "COVID deaths" "(right y-axis)"))  ///
		xtitle("Date") ///
		ytitle("Annualized population death rate from COVID", c(green)) 
*/
	graph save "${output}/fig7b_covid_region_dr", replace
	graph export "${output}/fig7b_covid_region_dr.png", replace

}
/*
*************************************************************************
**** figure 8 - death rate - by income quartile ****
*************************************************************************

if `fig8'== 1 {
	
	**** income quartile all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // lod merged CPHS and VA data, n = 20,600
	merge m:1 hh_id using "$input/raw_income_pyramids/income_quartile.dta", keep(master match) force nogenerate
	
	*************
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name income
	do "$code/calc_dr.do"
	**************

	/*
	** cod
	local leading_cause covid cardiovascular respiratory accidents diarrhoeal malaria
	foreach v in `leading_cause'{
		g `v'_pwt = `v'*pwt
	}
	drop unadj_wt sampleN_wt
	
	** merge in income data
	merge m:1 hh_id using "$input/raw_income_pyramids/income_quartile.dta", keep(master match) force
	
	** collapse to cod x age group x date level
	collapse (sum) `leading_cause' *_pwt, by (incquartile ${date_of_DEATH})

	** merge adjusted weights (WZ: shoudld this be collapsed_pwt.dta?)
	merge m:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta", nogenerate
	drop sampleN*

	ren ${date_of_DEATH} msc
	merge 1:1 incquartile msc using "$input/raw_income_pyramids/collapsed_income.dta", nogenerate keep(master match)

	ren msc ${date_of_DEATH}

	g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	foreach v in `leading_cause'{
		g adj_`v' =.
		g adj_`v'_pwt =.
		forvalues i=0/47{
			local j 48-`i'
			local j "`=`j''"
			replace adj_`v'= `v'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`v'_pwt = `v'_pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		}	
		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	} 
	drop ${date_of_DEATH}_m
	
	*/
	g year = year(${date_of_DEATH})
	drop if year<2020

	** plot
	g lower = 0
	g upper = .006
	g filler = 0

	la var incquartile "Income quartile"
	la def incquartiles 1 "1st (lowest)" 2 "2nd" 3 "3rd" 4 "4th (highest)"
	la val incquartile qtiles
	
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_coviddeath_pwt = adj_coviddeath_pwt/1000000 // scale by millions
	*replace adj_covid_pwt = adj_covid_pwt/1000000 // scale by millions
	*ereplace upper = max(ann_adj_coviddr_pwt) 

	twoway rarea `shade' || line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		ytitle("Annualized population death rate from COVID", c(orange)) ///
		sort xmtick(#10) ///
		ylabel(,labsize(vsmall)) ///
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) ///
		xline($event5, lcolor(purple)) ///
		xtitle("Date") ///
		|| ,  ///
		xlabel(#8,format(%dm/CY) labsize(tiny) ang(45)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" 3 "COVID deaths"))  ///
		by(incquartile, cols(2) edge legend(at(6) position(0)) ///
			note("")) 

// 	twoway rarea `shade' || line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
// 		ytitle("Annualized population death rate from COVID", c(orange)) ///
// 		sort xmtick(#10) ///
// 		ylabel(,labsize(vsmall)) ///
// 		ylabel(0(0.2)1.2,labsize(vsmall) axis(2)) ///
// 		xline($event1, lcolor(red)) ///
// 		xline($event4, lcolor(orange)) ///
// 		xline($event5, lcolor(purple)) ///
// 		xtitle("Date") ///
// 		|| line adj_coviddeath_pwt ${date_of_DEATH}, yaxis(2)  ///
// 		xlabel(#4, format(%dm/CY) labsize(tiny)) ///
// 		legend(order(1 "Lockdown" 2 "COVID death rate" 3 "COVID deaths"))  ///
// 		by(incquartile, cols(2) edge legend(at(6) position(0)) ///
// 			r1title("COVID deaths in population (millions)", ///
// 			color("green") size("small")) note("")) 
	/*
	twoway rarea `shade' || ///
		line adj_covid_pwt ${date_of_DEATH}, yaxis(2) || ///
		line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		sort xmtick(#10) ///
		xlabel(#4, format(%dm/CY) labsize(tiny)) ///
		ylabel(,labsize(vsmall)) ///
		by(incquartile, edge legend(at(6) position(0))) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" "(left y-axis)" 3 "COVID deaths" "(right y-axis)"))  ///
		xtitle("Date") ///
		ytitle("Annualized population death rate from COVID", c(green)) 
*/
	graph save "${output}/fig8_covid_inc_dr", replace
	graph export "${output}/fig8_covid_inc_dr.png", replace

}

*************************************************************************
**** figure 9 - death rate - by zone ****
*************************************************************************

if `fig9'== 1 {
	
	**** income quartile all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // lod merged CPHS and VA data, n = 20,600
	
	do "$code/find_zone.do"

	*************
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name zone
	do "$code/calc_dr.do"
	**************

	/*
	** cod
	local leading_cause covid cardiovascular respiratory accidents diarrhoeal malaria
	foreach v in `leading_cause'{
		g `v'_pwt = `v'*pwt
	}
	drop unadj_wt sampleN_wt
	
	** merge in income data
	merge m:1 hh_id using "$input/raw_income_pyramids/income_quartile.dta", keep(master match) force
	
	** collapse to cod x age group x date level
	collapse (sum) `leading_cause' *_pwt, by (incquartile ${date_of_DEATH})

	** merge adjusted weights (WZ: shoudld this be collapsed_pwt.dta?)
	merge m:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta", nogenerate
	drop sampleN*

	ren ${date_of_DEATH} msc
	merge 1:1 incquartile msc using "$input/raw_income_pyramids/collapsed_income.dta", nogenerate keep(master match)

	ren msc ${date_of_DEATH}

	g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	foreach v in `leading_cause'{
		g adj_`v' =.
		g adj_`v'_pwt =.
		forvalues i=0/47{
			local j 48-`i'
			local j "`=`j''"
			replace adj_`v'= `v'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`v'_pwt = `v'_pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		}	
		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	} 
	drop ${date_of_DEATH}_m
	
	*/
	g year = year(${date_of_DEATH})
	drop if year<2020

	** plot
	g lower = 0
	g upper = 0.01
	g filler = 0

	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_coviddeath_pwt = adj_coviddeath_pwt/1000000 // scale by millions
	*replace adj_covid_pwt = adj_covid_pwt/1000000 // scale by millions
	*egen upper = max(ann_adj_coviddr_pwt) 

	twoway rarea `shade' || line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		ytitle("Annualized population death rate from COVID", c(orange)) ///
		sort xmtick(#10) ///
		ylabel(0(.005).015,labsize(vsmall)) ///
		ylabel(0(.05).25,labsize(vsmall) axis(2)) ///
		xline($event1, lcolor(red)) ///
		xline($event4, lcolor(orange)) ///
		xline($event5, lcolor(purple)) ///
		xtitle("Date") ///
		|| line adj_coviddeath_pwt ${date_of_DEATH}, yaxis(2)  ///
		xlabel(#8,format(%dm/CY) labsize(tiny) ang(45)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" 3 "COVID deaths"))  ///
		by(zone, edge legend(off) ///
			r1title("COVID deaths in population (millions)", ///
			color("green") size("small")) note("")) 
	/*
	twoway rarea `shade' || ///
		line adj_covid_pwt ${date_of_DEATH}, yaxis(2) || ///
		line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		sort xmtick(#10) ///
		xlabel(#4, format(%dm/CY) labsize(tiny)) ///
		ylabel(,labsize(vsmall)) ///
		by(incquartile, edge legend(at(6) position(0))) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" "(left y-axis)" 3 "COVID deaths" "(right y-axis)"))  ///
		xtitle("Date") ///
		ytitle("Annualized population death rate from COVID", c(green)) 
*/
	graph save "${output}/fig9_covid_zone_dr", replace
	graph export "${output}/fig9_covid_zone_dr.png", replace

}
*/
if `tab1'==1 {
	
	
	**** income quartile all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // lod merged CPHS and VA data, n = 20,600
	merge m:1 hh_id using "$input/raw_income_pyramids/income_quartile.dta", keep(master match) force nogenerate
	
	*************
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name income
	do "$code/calc_dr.do"
	**************
	
	merge m:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta" 

	g year = year(${date_of_DEATH})
	collapse (sum) adj_death* adj_coviddeath* sampleN*, by(year incquartile)
	g adj_dr = adj_death/sampleN
	g adj_dr_pwt = adj_death_pwt/sampleN_wt
	g adj_coviddr = adj_coviddeath/sampleN
	g adj_coviddr_pwt = adj_coviddeath_pwt/sampleN_wt

	la var incquartile "Income quartile"
	la def incquartiles 1 "1st (lowest)" 2 "2nd" 3 "3rd" 4 "4th (highest)"
	la val incquartile qtiles
	
	replace adj_coviddr_pwt = adj_coviddr_pwt*12
	replace adj_dr_pwt = adj_dr_pwt*12
	label var adj_coviddr_pwt "Annualized represented covid death rate"
	label var adj_dr_pwt "Annualized represented overall death rate"
	
	export excel using "$output/income_year_dr.xls", firstrow(variables) replace
	
	/*
	use "$input/raw_income_pyramids/collapsed_income.dta", clear
	g year = year(msc)
	collapse  (sum) sampleN = sampleN sampleN_wt = sampleN_wt, by(year incquartile) 
	merge 1:1 year incquartile using "$input/temp.dta", nogenerate
**# Bookmark #3***** adj_dr_pwt?
	g dr = n/sampleN
	g dr_pwt = pwt/sampleN_wt
	g covid_dr = covid/sampleN
	g covid_dr_pwt = covid_pwt/sampleN_wt

		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	
	g adj_dr_pwt = pwt/sampleN_wt
	*/
	
	drop if year < 2018 | year > 2021

	preserve
	twoway bar adj_dr_pwt incquartile, by(year)
	graph save "$output/income_year_overall.gph", replace
	drop if year < 2020
	twoway bar adj_coviddr_pwt incquartile if year > 2019, by(year)
	graph save "$output/income_year_covid.gph", replace
	
	restore
	keep adj_dr_pwt adj_coviddr_pwt year incquartile
	reshape wide adj_dr_pwt adj_coviddr_pwt, j(year) i(incquartile)
	twoway line adj_dr_pwt* incquartile, legend(order(1 "2018" 2 "2019" 3 "2020" 4 "2021")) ytitle("Represented overall death rate")
	graph save "$output/income_year_overall-line.gph", replace 
	twoway line adj_coviddr_pwt2020 adj_coviddr_pwt2021 incquartile, legend(order(1 "2020" 2 "2021")) ytitle("Represented covid death rate")
	graph save "$output/income_year_covid-line.gph", replace 
	
	*g income_quartile = string(incquartile)
	
}


**************************************************************************
**** table 2 - death rate - by zone ****
**************************************************************************

if `tab2' == 1{
	

	**** income quartile all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // lod merged CPHS and VA data, n = 20,600
	do "$code/find_zone.do"
	
	*************
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name zone
	do "$code/calc_dr.do"
	**************
	
	merge m:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta" 

	g year = year(${date_of_DEATH})
	collapse (sum) adj_death* adj_coviddeath* sampleN*, by(year zone)
	g adj_dr = adj_death/sampleN
	g adj_dr_pwt = adj_death_pwt/sampleN_wt
	g adj_coviddr = adj_coviddeath/sampleN
	g adj_coviddr_pwt = adj_coviddeath_pwt/sampleN_wt

	replace adj_coviddr_pwt = adj_coviddr_pwt*12
	replace adj_dr_pwt = adj_dr_pwt*12
	label var adj_coviddr_pwt "Annualized represented covid death rate"
	label var adj_dr_pwt "Annualized represented overall death rate"
	
	export excel using "$output/zone_year_dr.xls", firstrow(variables) replace
	
	/*
	use "$input/raw_income_pyramids/collapsed_income.dta", clear
	g year = year(msc)
	collapse  (sum) sampleN = sampleN sampleN_wt = sampleN_wt, by(year incquartile) 
	merge 1:1 year incquartile using "$input/temp.dta", nogenerate
**# Bookmark #3***** adj_dr_pwt?
	g dr = n/sampleN
	g dr_pwt = pwt/sampleN_wt
	g covid_dr = covid/sampleN
	g covid_dr_pwt = covid_pwt/sampleN_wt

		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	
	g adj_dr_pwt = pwt/sampleN_wt
	*/
}



*************************************************************************
********* compute death rate by state *********
*************************************************************************

if `map' {
	
	use "$input/using_$using/collapsed_panel_state.dta", clear
	g year = year(msc)
	drop if year < 2020 | year > 2021
	collapse (mean) denom = sampleN denom_wt = sampleN_wt, by(state)
	
	label var denom "average number of living population across 24 months"
	label var denom_wt "average represented number of living population across 24 months"
	
	save "$input/using_$using/collapsed_state.dta", replace
	
	
	**** compute overall 2-year covid death rate by state 
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear 
	
	keep if covid 
	
	*************
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name state
	do "$code/calc_dr.do"
	**************
	
	g year = year(${date_of_DEATH})
	drop if year < 2020 | year > 2021

	collapse (sum) adj* covid*, by(state)
	
	merge 1:1 state using "$input/using_$using/collapsed_state.dta", nogenerate
	replace coviddr_pwt = coviddeath_pwt/denom_wt
	replace coviddr = coviddeath/denom
	replace adj_coviddr_pwt = adj_coviddeath_pwt/denom_wt
	replace adj_coviddr = adj_coviddeath/denom
	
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

	stop
	
/*
local death_rate_income 1

if `death_rate_income'== 1 {
	
	use "$input/using_$using/collapsed_panel_income.dta", clear
	g year = year(msc)
	drop if year < 2020
	collapse (mean) denom = sampleN denom_wt = sampleN_wt, by(incquartile)
	
	label var denom "average number of living population across 12 months"
	label var denom_wt "average represented number of living population across 12 months"
	
	save "$input/using_$using/collapsed_income.dta", replace
	
	
	
	**** compute overall 2-year covid death rate by state 
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // lod merged CPHS and VA data, n = 20,600

	*************
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name income
	do "$code/calc_dr.do"
	**************
	g year = year(${date_of_DEATH})
	drop if year<2020
	
	collapse (sum) adj*, by(incquartile)
	
	merge 1:1 incquartile using "$input/using_$using/collapsed_income.dta", clear
	g adj_coviddr_pwt = adj_coviddeath_pwt/sampleN_wt
	g adj_coviddr = adj_coviddeath/sampleN
	
	save "$input/using_$using/covid_dr_income.dta", replace
	
}
*/


/*
************************************************
**** figure 7a - fraction of deaths - by COD ****
************************************************

if `fig7a'== 1 {
	
	**** age group all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // merged CPHS and VA data, n = 20,600

	** age group indicators
	g agegrp = "0-20" if age_unit == "Months" | age_value < 21
	local HI 40 60 80
	forval lo = 21(20)61{
		gettoken hi HI:HI
		replace agegrp = "`lo'-`hi'" if inrange(age_value, `lo', `lo'+19) & age_unit == "Years"
	}
	replace agegrp = ">80" if age_value > 80 & age_unit == "Years" 
	
	global weight_VA_data_path "$input/using_${using}"
	global created_multi 1
	global wt pwt
	global cause covid
	global alt_panel 1
		global panel_name age
	
	do "$code/calc_dr.do"
	
	g year = year(${date_of_DEATH})
	drop if year<2020

	** plot
	g lower = 0
	g upper = .2
	g filler = 0

	** plot covid dr by age group
	la var agegrp "age group"
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_coviddeath_pwt = adj_coviddeath_pwt/1000000 // scale by millions
	ereplace upper = max(ann_adj_coviddr_pwt) 
	
	sort ${date_of_DEATH}

	twoway rarea `shade' || ///
		line adj_coviddeath_pwt ${date_of_DEATH}, yaxis(2) || ///
		line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		sort xmtick(#10) ///
		xlabel(#4, format(%dm/CY) labsize(tiny)) ///
		ylabel(,labsize(vsmall)) ///
		by(agegrp, edge legend(at(6) position(0))) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" 3 "COVID deaths"))  ///
		xtitle("Date") ///
		ytitle("Annualized population death rate from COVID", c(green)) 
		** modified using graph editor to add colored right y axis label

	graph export "${output}/fig7a_covid_age_dr.png", replace
	
	/*
	local leading_cause covid cardiovascular respiratory accidents diarrhoeal malaria
	
	** cod
	foreach v in `leading_cause'{
		g `v'_pwt = `v'*pwt
	}
	drop unadj_wt sampleN_wt

	** collapse to cod x age group x date level
	collapse (sum) `leading_cause' *_pwt, by (agegrp ${date_of_DEATH})

	** merge adjusted weights (WZ: shoudl this be collapsed_pwt.dta?)
	merge m:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta", nogenerate
	drop sampleN*

	ren ${date_of_DEATH} msc
	merge 1:1 agegrp msc using "$input/raw_income_pyramids/collapsed_panel_age.dta", nogenerate keep(master match)
	ren msc ${date_of_DEATH}
	g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	foreach v in `leading_cause'{
		g adj_`v' =.
		g adj_`v'_pwt =.
		forvalues i=0/47{
			local j 48-`i'
			local j "`=`j''"
			replace adj_`v'= `v'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`v'_pwt = `v'_pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		}	
		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	} 
	drop ${date_of_DEATH}_m

	g year = year(${date_of_DEATH})
	drop if year<2020

	** plot
	g lower = 0
	g upper = .2
	g filler = 0

	** plot covid dr by age group
	la var agegrp "age group"
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_covid_pwt = adj_covid_pwt/1000000 // scale by millions
	ereplace upper = max(ann_adj_coviddr_pwt) 

	twoway rarea `shade' || ///
		line adj_covid_pwt ${date_of_DEATH}, yaxis(2) || ///
		line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		sort xmtick(#10) ///
		xlabel(#4, format(%dm/CY) labsize(tiny)) ///
		ylabel(,labsize(vsmall)) ///
		by(agegrp, edge legend(at(6) position(0))) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" 3 "COVID deaths"))  ///
		xtitle("Date") ///
		ytitle("Annualized population death rate from COVID", c(green)) 
		** modified using graph editor to add colored right y axis label

	graph export "${output}/fig7a_covid_age_dr.png", replace
	*/
}


*********************************************************
**** figure 7b - fraction of deaths - by rural/urban ****
*********************************************************

if `fig7b'== 1 {
	

	**** rural/urban all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // lod merged CPHS and VA data, n = 20,600

	** cod
	local leading_cause covid cardiovascular respiratory accidents diarrhoeal malaria
	foreach v in `leading_cause'{
		g `v'_pwt = `v'*pwt
	}
	drop unadj_wt sampleN_wt
	
	** collapse to cod x age group x date level
	collapse (sum) `leading_cause' *_pwt, by (region_type ${date_of_DEATH})

	** merge adjusted weights (WZ: shoudld this be collapsed_pwt.dta?)
	merge m:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta", nogenerate
	drop sampleN*

	ren ${date_of_DEATH} msc
	merge 1:1 region_type msc using "$input/raw_income_pyramids/collapsed_panel_region.dta", nogenerate keep(master match)

	ren msc ${date_of_DEATH}

	g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	foreach v in `leading_cause'{
		g adj_`v' =.
		g adj_`v'_pwt =.
		forvalues i=0/47{
			local j 48-`i'
			local j "`=`j''"
			replace adj_`v'= `v'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`v'_pwt = `v'_pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		}	
		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	} 
	drop ${date_of_DEATH}_m
	g year = year(${date_of_DEATH})
	drop if year<2020

	** plot
	g lower = 0
	g upper = .008
	g filler = 0

	la var region "urban/rural status"
	replace region = "Urban" if region=="URBAN" 
	replace region = "Rural" if region=="RURAL" 
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_covid_pwt = adj_covid_pwt/1000000 // scale by millions
	ereplace upper = max(ann_adj_coviddr_pwt) 

	twoway rarea `shade' || ///
		line adj_covid_pwt ${date_of_DEATH}, yaxis(2) || ///
		line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		sort xmtick(#10) ///
		xlabel(#4, format(%dm/CY) labsize(tiny)) ///
		ylabel(,labsize(vsmall)) ///
		by(region, edge legend(at(6) position(0))) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" "(left y-axis)" 3 "COVID deaths" "(right y-axis)"))  ///
		xtitle("Date") ///
		ytitle("Annualized population death rate from COVID", c(green)) 

	graph export "${output}/fig7b_covid_age_dr.png", replace

}

*************************************************************************
**** figure 8 - death rate - by income quartile ****
*************************************************************************

if `fig8'== 1 {
	

	**** income quartile all causes
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear // lod merged CPHS and VA data, n = 20,600

	** cod
	local leading_cause covid cardiovascular respiratory accidents diarrhoeal malaria
	foreach v in `leading_cause'{
		g `v'_pwt = `v'*pwt
	}
	drop unadj_wt sampleN_wt
	
	** merge in income data
	merge m:1 hh_id using "$input/raw_income_pyramids/income_quartile.dta", keep(master match) force
	
	** collapse to cod x age group x date level
	collapse (sum) `leading_cause' *_pwt, by (incquartile ${date_of_DEATH})

	** merge adjusted weights (WZ: shoudld this be collapsed_pwt.dta?)
	merge m:1 ${date_of_DEATH} using "$input/using_${using}/collapsed_pwt.dta", nogenerate
	drop sampleN*

	ren ${date_of_DEATH} msc
	merge 1:1 incquartile msc using "$input/raw_income_pyramids/collapsed_income.dta", nogenerate keep(master match)

	ren msc ${date_of_DEATH}

	g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
	foreach v in `leading_cause'{
		g adj_`v' =.
		g adj_`v'_pwt =.
		forvalues i=0/47{
			local j 48-`i'
			local j "`=`j''"
			replace adj_`v'= `v'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
			replace adj_`v'_pwt = `v'_pwt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		}	
		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	} 
	drop ${date_of_DEATH}_m
	g year = year(${date_of_DEATH})
	drop if year<2020

	** plot
	g lower = 0
	g upper = .008
	g filler = 0

	la var incquartile "Income quartile"
	la def qtiles 1 "1st (lowest)" 2 "2nd" 3 "3rd" 4 "4th (highest)"
	la val incquartile qtiles
	
	g ann_adj_coviddr_pwt = adj_coviddr_pwt*12 // make annualized rate
	replace adj_covid_pwt = adj_covid_pwt/1000000 // scale by millions
	ereplace upper = max(ann_adj_coviddr_pwt) 

	twoway rarea `shade' || ///
		line adj_covid_pwt ${date_of_DEATH}, yaxis(2) || ///
		line ann_adj_coviddr_pwt ${date_of_DEATH}, ///
		sort xmtick(#10) ///
		xlabel(#4, format(%dm/CY) labsize(tiny)) ///
		ylabel(,labsize(vsmall)) ///
		by(incquartile, edge legend(at(6) position(0))) ///
		xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) ///
		legend(order(1 "Lockdown" 2 "COVID death rate" "(left y-axis)" 3 "COVID deaths" "(right y-axis)"))  ///
		xtitle("Date") ///
		ytitle("Annualized population death rate from COVID", c(green)) 

	graph export "${output}/fig8_covid_inc_dr.png", replace

}

if `tab1'==1 {
	
	**** income quartile 
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear
	merge m:1 hh_id using "$input/raw_income_pyramids/income_quartile.dta", keep(master match) nogenerate force
	g covid_pwt = covid*pwt
	g n = 1
	collapse (sum) n pwt covid covid_pwt, by(year incquartile)
	save "$input/temp", replace
	
	use "$input/raw_income_pyramids/collapsed_income.dta", clear
	g year = year(msc)
	collapse  (sum) sampleN = sampleN sampleN_wt = sampleN_wt, by(year incquartile) 
	merge 1:1 year incquartile using "$input/temp.dta", nogenerate
**# Bookmark #3***** adj_dr_pwt?
	g dr = n/sampleN
	g dr_pwt = pwt/sampleN_wt
	g covid_dr = covid/sampleN
	g covid_dr_pwt = covid_pwt/sampleN_wt

		g `v'dr = `v'/(sampleN)
		g `v'dr_pwt = `v'_pwt/(sampleN_wt)
		g adj_`v'dr = adj_`v'/(sampleN)
		g adj_`v'dr_pwt = adj_`v'_pwt/(sampleN_wt) 
		replace adj_`v'dr_pwt = . if sampleN_wt == 0
	
	g adj_dr_pwt = pwt/sampleN_wt
	g adj_covid_dr = covid/sampleN
	g adj_covid_dr_pwt = covid_pwt/sampleN_wt
	export excel using "$output/income_year_dr.xls", firstrow(variables) replace
	
	drop if year <2018 | year >2021
	replace adj_covid_dr_pwt = adj_covid_dr_pwt*12
	replace adj_dr_pwt = adj_dr_pwt*12
	label var adj_covid_dr_pwt "Represented covid death rate"
	label var adj_dr_pwt "Represented overall death rate"
	
	preserve
	twoway bar adj_dr_pwt incquartile, by(year)
	graph save "$output/income_year_overall.gph", replace
	drop if year < 2020
	twoway bar adj_covid_dr_pwt incquartile if year > 2019, by(year)
	graph save "$output/income_year_covid.gph", replace
	
	restore
	keep adj_dr_pwt adj_covid_dr_pwt year incquartile
	reshape wide adj_dr_pwt adj_covid_dr_pwt, j(year) i(incquartile)
	twoway line adj_dr_pwt* incquartile, legend(order(1 "2018" 2 "2019" 3 "2020" 4 "2021")) ytitle("Represented overall death rate")
	graph save "$output/income_year_overall-line.gph", replace 
	twoway line adj_covid_dr_pwt2020 adj_covid_dr_pwt2021 incquartile, legend(order(1 "2020" 2 "2021")) ytitle("Represented covid death rate")
	graph save "$output/income_year_covid-line.gph", replace 
	
	*g income_quartile = string(incquartile)
	
}


**************************************************************************
**** table 2 - death rate - by zone ****
**************************************************************************

if `tab2' == 1{
	
	use "$input/using_${using}/identified_va_merged_sampleN_pwt.dta", clear
	
	do "$code/find_zone.do"
	
	g covid_wt = covid*wt
	g n = 1
	collapse (sum) n wt covid covid_wt, by(year zone)
	save "$input/temp", replace
	
	use "$input/raw_income_pyramids/collapsed_panel_zone.dta", clear
	g year = year(msc)
	collapse  (sum) sampleN = sampleN sampleN_wt = sampleN_wt, by(year zone) 
	merge 1:1 year zone using "$input/temp.dta", nogenerate
**# Bookmark #5
	** should be adj 
	g dr = n/sampleN
	g dr_wt = wt/sampleN_wt
	g covid_dr = covid/sampleN
	g covid_dr_wt = covid_wt/sampleN_wt
	export excel using "$output/zone_year_dr.xls", firstrow(variables) replace
	
	drop if year <2018 | year >2021
	replace covid_dr_wt = covid_dr_wt*12
	replace dr_wt = dr_wt*12
	label var covid_dr_wt "Represented covid death rate"
	label var dr_wt "Represented overall death rate"
	
	** second y-axis for total death
	preserve
	twoway bar dr_wt zone, by(year)
	graph save "$output/zone_year_overall.gph", replace
	drop if year < 2020
	twoway bar covid_dr_wt incquartile if year > 2019, by(year)
	graph save "$output/zone_year_covid.gph", replace
	/*
	restore
	keep dr_wt covid_dr_wt year incquartile
	reshape wide dr_wt covid_dr_wt, j(year) i(incquartile)
	twoway line dr_wt* incquartile, legend(order(1 "2018" 2 "2019" 3 "2020" 4 "2021")) ytitle("Represented overall death rate")
	graph save "$output/income_year_overall-line.gph", replace 
	twoway line covid_dr_wt2020 covid_dr_wt2021 incquartile, legend(order(1 "2020" 2 "2021")) ytitle("Represented covid death rate")
	graph save "$output/income_year_covid-line.gph", replace 
	*/
}
*/	

stop

	// legend(order(3 "Covid"))
	// line filler ${date_of_DEATH} || ///


** plot covid deaths by age group
// ereplace upper = max(covid)
// twoway rarea `shade' || line filler ${date_of_DEATH} || line covid ${date_of_DEATH}, sort xmtick(#10) xlabel(#4, format(%dm/CY) labsize(tiny)) ylabel(,labsize(vsmall)) by(agegrp) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(order(3 "Covid death count")) xtitle("Date") ytitle("Number of Deceased")
// graph save "${output}/covid_age.gph", replace

	
}


stop

		rarea adj_coviddeath_pwt_ps adj_other_pwt_ps ${date_of_DEATH} || ///
		rarea adj_cardiovasculardeath_pwt_ps adj_coviddeath_pwt_ps ${date_of_DEATH} || ///
		rarea adj_respiratorydeath_pwt_ps adj_cardiovasculardeath_pwt_ps ${date_of_DEATH} || ///
		rarea adj_accidentsdeath_pwt_ps adj_respiratorydeath_pwt_ps ${date_of_DEATH} || ///
		rarea adj_diarrhoealdeath_pwt_ps adj_accidentsdeath_pwt_ps ${date_of_DEATH} || ///
		rarea adj_malariadeath_pwt_ps adj_diarrhoealdeath_pwt_ps ${date_of_DEATH} || ///
		rarea adj_zero_pwt_ps adj_malariadeath_pwt_ps ${date_of_DEATH} ///



** Of the 2,351 deaths that are attributed to COVID 
** 716 occurred prior to 2020. 
use "$input/using_${using}/identified_va_merged_sampleN.dta", clear
count if (icd=="U07" | icd=="U08")
count if (icd=="U07" | icd=="U08") & (${date_of_DEATH} < $pandemic)

/*

**** sample size
** Number of unique values of hh_id is  215510
** Number of unique values of hh_id mem_id is  1124402
** Number of unique values of deathid is  1110331
use "$input/CPHS/people_of_india_all_cleaned.dta", clear
unique hh_id
unique deathid
unique deathid if unadj_wt > 0 
** Number of unique values of hh_id is  215510
** Number of unique values of hh_id mem_id is  1124170
** Number of unique values of deathid is  1110331
drop if member_status == "Dead"
unique hh_id
unique deathid
unique deathid if unadj_wt > 0 
** Number of unique values of hh_id is  215510
** Number of unique values of hh_id mem_id is  1111267
** Number of unique values of deathid is  1110331
drop if member_status == "Emigrated" 
unique hh_id
unique deathid
unique deathid if unadj_wt > 0 
** Number of unique values of hh_id is  215510
** Number of unique values of deathid is  1110331
** 12901084
drop if member_status == "Family shifted"
unique hh_id
unique deathid
unique deathid if unadj_wt > 0
*/



**** graph top5 death count
use "$input/using_${using}/cod_Menon.dta", clear
g year = year(${date_of_DEATH})
drop if year < 2018
g upper = 250
g lower = 0

local top5 cardiovasculardeath respiratorydeath accidentsdeath diarrhoealdeath malariadeath
egen top5 = rowtotal(`top5')
g top6 = top5+coviddeath
g other = death-top6
label variable other "others"

twoway rarea `shade' || line other ${date_of_DEATH}, lp(dash) || line coviddeath ${date_of_DEATH}, lp(solid) lw(thick) || line `top5' ${date_of_DEATH}, lp(solid) sort xmtick(#10) xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45)) ylabel(,labsize(vsmall)) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(position(6) cols(4) order(2 "Other" 3 "Covid" 4 "Cardiovascular" 5 "Respiratory" 6 "Accident" 7 "Diarrhoeal" 8 "Malaria")) xtitle("Date") ytitle("Number of deaths")
graph save "${output}/top5.gph", replace


******************
**** figure 3 ****
******************

**** graph top5 death rate
use "$input/using_${using}/cod_Menon.dta", clear

g year = year(${date_of_DEATH})
drop if year < 2018

g upper = 0.04
g lower = 0

local top5 adj_cardiovasculardr_wt adj_respiratorydr_wt adj_accidentsdr_wt adj_diarrhoealdr_wt adj_malariadr_wt
egen top5 = rowtotal(`top5')
g top6 = top5+adj_coviddr_wt
g other = adj_dr_wt-top6
label variable other "others"

foreach v in `top5'{
	g ann_`v' = `v'*12
}
g ann_other = other*12
g ann_adj_coviddr_wt = adj_coviddr_wt*12

local ann_top5 ann_adj_cardiovasculardr_wt ann_adj_respiratorydr_wt ann_adj_accidentsdr_wt ann_adj_diarrhoealdr_wt ann_adj_malariadr_wt

twoway rarea `shade' || line ann_other ${date_of_DEATH}, lp(dash) || line ann_adj_coviddr_wt ${date_of_DEATH}, lp(solid) lw(thick) || line `ann_top5' ${date_of_DEATH}, lp(solid) sort xmtick(#10) xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45))  ylabel(,labsize(vsmall)) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(position(6) cols(4) order(2 "Other" 3 "Covid" 4 "Cardiovascular" 5 "Respiratory" 6 "Accident" 7 "Diarrhoeal" 8 "Malaria")) xtitle("Date") ytitle("Annualized represented death rate (adjusted)")
graph save "${output}/top5_adj.gph", replace

**** graph top5 pandemic death rate
drop if year < 2020

replace upper = 0.0008
g filler = 0
 
twoway rarea `shade' || line filler ${date_of_DEATH} || line coviddr ${date_of_DEATH}, lp(solid) lw(thick) || line cardiovasculardr respiratorydr accidentsdr diarrhoealdr ${date_of_DEATH}, lp(solid) sort xmtick(#10) xlabel(#16,format(%dm/CY) labsize(vsmall) ang(45))  ylabel(,labsize(vsmall)) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(position(6) order(1 "lockdown" 3 "Covid" 4 "Cardiovascular" 5 "Respiratory" 6 "Accident" 7 "Diarrhoeal") cols(3) size(vsmall)) xtitle("Date") title("Death rates after the pandemic") 	
graph save "${output}/top5_pandemic.gph", replace


**** figure 3
**** graph reporting rate
use "$input/using_${using}/cod_Menon.dta", clear
reshape long avg_multiplier, i(${date_of_DEATH}) j(multiplier_index)
duplicates drop avg_multiplier, force
g report_rate = (48-avg_multiplier)/48
twoway line report_rate multiplier_index, ytitle("Fraction of deaths") xtitle("Months after death") 
graph save "${output}/report.gph", replace


**** correlation
local full coviddeath cardiovasculardeath respiratorydeath tuberculosisdeath neoplasmsdeath ill_defineddeath digestivedeath diarrhoealdeath accidentsdeath selfharmdeath malariadeath hepatitisdeath genitourinarydeath unknown_feverdeath diadeath epilepsydeath sexualdeath vac_preventabledeath mendeath maternaldeath infectdeath

local full_wt coviddeath_wt cardiovasculardeath_wt respiratorydeath_wt tuberculosisdeath_wt neoplasmsdeath_wt ill_defineddeath_wt digestivedeath_wt diarrhoealdeath_wt accidentsdeath_wt selfharmdeath_wt malariadeath_wt hepatitisdeath_wt genitourinarydeath_wt unknown_feverdeath_wt diadeath_wt epilepsydeath_wt sexualdeath_wt vac_preventabledeath_wt mendeath_wt maternaldeath_wt infectdeath_wt

local adj_full adj_coviddeath adj_cardiovasculardeath adj_respiratorydeath adj_tuberculosisdeath adj_neoplasmsdeath adj_ill_defineddeath adj_digestivedeath adj_diarrhoealdeath adj_accidentsdeath adj_selfharmdeath adj_malariadeath adj_hepatitisdeath adj_genitourinarydeath adj_unknown_feverdeath adj_diadeath adj_epilepsydeath adj_sexualdeath adj_vac_preventabledeath adj_mendeath adj_maternaldeath adj_infectdeath

local adj_full_wt adj_coviddeath_wt adj_cardiovasculardeath_wt adj_respiratorydeath_wt adj_tuberculosisdeath_wt adj_neoplasmsdeath_wt adj_ill_defineddeath_wt adj_digestivedeath_wt adj_diarrhoealdeath_wt adj_accidentsdeath_wt adj_selfharmdeath_wt adj_malariadeath_wt adj_hepatitisdeath_wt adj_genitourinarydeath_wt adj_unknown_feverdeath_wt adj_diadeath_wt adj_epilepsydeath_wt adj_sexualdeath_wt adj_vac_preventabledeath_wt adj_mendeath_wt adj_maternaldeath_wt adj_infectdeath_wt

/*
** to produce state-level coeff.
use "$input/using_${using}//cod_Menon.dta", clear
egen other = rowtotal(`full')
replace other = death-other
keep `full' ${date_of_DEATH}
g month = month(${date_of_DEATH})
g year=year(${date_of_DEATH})
keep if 2019<year
collapse (sum) `full', by(month state) // state 
eststo clear
estpost cor `full'
esttab using "$output/corr.csv", unstack not noobs compress replace
*/

**** summary table
restore
use "$input/using_${using}/cod_Menon.dta", clear
g year = year(${date_of_DEATH})
drop if year>2020 | year<2018

preserve
collapse (sum) death `full', by(year)
merge 1:1 year using "$input/raw_income_pyramids/collapsed_year.dta"
export excel using "$output/dr.xlsx", sheet("raw_data") sheetmodify firstrow(variables)

restore
preserve
collapse (sum) death_wt `full_wt', by(year)
export excel using "$output/dr.xlsx", sheet("raw_data") sheetmodify cell(A5) firstrow(variables)

restore
preserve
collapse (sum) adj_death `adj_full', by(year)
export excel using "$output/dr.xlsx", sheet("raw_data") sheetmodify cell(A9) firstrow(variables)

restore
collapse (sum) adj_death_wt `adj_full_wt', by(year)
export excel using "$output/dr.xlsx", sheet("raw_data") sheetmodify cell(A13) firstrow(variables)


**** covid and total death
use "$input/using_${using}/identified_va_merged_sampleN.dta", clear
g n = 1
collapse (sum) n covid, by(${date_of_DEATH})
drop if year < 2018
g upper = 800
g lower = 0
twoway rarea `shade' || line n covid ${date_of_DEATH}, sort xscale(range(22615)) xmtick(#10) xlabel(#8, labsize(vsmall) format(%dm/CY)) ylabel(,labsize(vsmall)) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(position(6) order(2 "Total" 3 "Covid") cols(3) size(vsmall)) xtitle("Date") ytitle("Number of Deceased")
graph save "${output}/covid.gph", replace



local leading_cause covid cardiovascular respiratory accidents diarrhoeal malaria

**** age group all causes
use "$input/using_${using}/identified_va_merged_sampleN.dta", clear
** age group
g agegrp = "0-20" if age_unit == "Months" | age_value < 21
local HI 40 60 80
forval lo = 21(20)61{
	gettoken hi HI:HI
	replace agegrp = "`lo'-`hi'" if inrange(age_value, `lo', `lo'+19) & age_unit == "Years"
}
replace agegrp = ">80" if age_value > 80 & age_unit == "Years" 
foreach v in `leading_cause'{
	g `v'_wt = `v'*wt
}
drop unadj_wt sampleN_wt
collapse (sum) `leading_cause' *_wt, by (agegrp ${date_of_DEATH})
merge m:1 ${date_of_DEATH} using "$input/using_${using}//collapsed.dta", nogenerate
drop sampleN*
ren ${date_of_DEATH} msc
merge 1:1 agegrp msc using "$input/raw_income_pyramids/collapsed_panel_age.dta", nogenerate keep(master match)
ren msc ${date_of_DEATH}
g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
foreach v in `leading_cause'{
	g adj_`v' =.
	g adj_`v'_wt =.
	forvalues i=0/47{
		local j 48-`i'
		local j "`=`j''"
		replace adj_`v'= `v'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		replace adj_`v'_wt = `v'_wt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
	}	
	g `v'dr = `v'/(sampleN+`v')
	g `v'dr_wt = `v'_wt/(sampleN_wt+`v'_wt)
	g adj_`v'dr = adj_`v'/(sampleN+adj_`v')
	g adj_`v'dr_wt = adj_`v'_wt/(sampleN_wt + adj_`v'_wt) 
	replace adj_`v'dr_wt = . if sampleN_wt == 0
} 
drop ${date_of_DEATH}_m
g year = year(${date_of_DEATH})
drop if year<2020

** plot
g lower = 0
* local drlist coviddr cardiovasculardr respiratorydr accidentsdr diarrhoealdr malariadr 
local adj_dr_wtlist adj_coviddr_wt adj_cardiovasculardr_wt adj_respiratorydr_wt adj_accidentsdr_wt adj_diarrhoealdr_wt adj_malariadr_wt

g upper = .2
g filler = 0
twoway rarea `shade' || line filler ${date_of_DEATH} ||line `adj_dr_wtlist' ${date_of_DEATH}, sort xmtick(#10) xlabel(#4, format(%dm/CY) labsize(tiny)) ylabel(,labsize(vsmall)) by(agegrp) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(rows(2) order(3 "Covid" 4 "Cardiovascular" 5 "Respiratory" 6 "Accident" 7 "Diarrohoeal" 8 "Malaria")) xtitle("Date") ytitle("Represented death rate (adjusted)")
graph save "${output}/age_dr_wt.gph", replace

**** age group covid
ereplace upper = max(adj_coviddr_wt) 
twoway rarea `shade' || line filler ${date_of_DEATH} ||line adj_coviddr_wt ${date_of_DEATH}, sort xmtick(#10) xlabel(#4, format(%dm/CY) labsize(tiny)) ylabel(,labsize(vsmall)) by(agegrp) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(order(3 "Covid")) xtitle("Date") ytitle("Death rate (weighted, adjusted)")
graph save "${output}/covid_age_dr.gph", replace

ereplace upper = max(covid)
twoway rarea `shade' || line filler ${date_of_DEATH} || line covid ${date_of_DEATH}, sort xmtick(#10) xlabel(#4, format(%dm/CY) labsize(tiny)) ylabel(,labsize(vsmall)) by(agegrp) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(order(3 "Covid death count")) xtitle("Date") ytitle("Number of Deceased")
graph save "${output}/covid_age.gph", replace

**** region group
use "$input/using_${using}/identified_va_merged_sampleN.dta", clear

foreach v in `leading_cause'{
	g `v'_wt = `v'*wt
}
drop unadj_wt sampleN_wt
collapse (sum) `leading_cause' *_wt, by (region_type ${date_of_DEATH})
merge m:1 ${date_of_DEATH} using "$input/using_${using}//collapsed.dta", nogenerate
drop sampleN*
ren ${date_of_DEATH} msc
merge 1:1 region_type msc using "$input/raw_income_pyramids/collapsed_panel_region.dta", nogenerate keep(master match)
ren msc ${date_of_DEATH}
g ${date_of_DEATH}_m = mofd(${date_of_DEATH})
foreach v in `leading_cause'{
	g adj_`v' =.
	g adj_`v'_wt =.
	forvalues i=0/47{
		local j 48-`i'
		local j "`=`j''"
		replace adj_`v'= `v'*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
		replace adj_`v'_wt = `v'_wt*avg_multiplier`j' if ${date_of_DEATH}_m==`i'+696 
	}	
	g `v'dr = `v'/(sampleN+`v')
	g `v'dr_wt = `v'_wt/(sampleN_wt+`v'_wt)
	g adj_`v'dr = adj_`v'/(sampleN+`v')
	g adj_`v'dr_wt = adj_`v'_wt/(sampleN_wt + adj_`v'_wt) 
	replace adj_`v'dr_wt = . if sampleN_wt == 0
} 
drop ${date_of_DEATH}_m	
g year = year(${date_of_DEATH})
drop if year<2020

** plot
g lower = 0
g upper = .008
g filler = 0
twoway rarea `shade' || line filler ${date_of_DEATH} || line `adj_dr_wtlist' ${date_of_DEATH}, sort xmtick(#10) xlabel(#4, format(%dm/CY) labsize(tiny)) ylabel(,labsize(vsmall)) by(region_type) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(rows(2) order(3 "Covid" 4 "Cardiovascular" 5 "Respiratory" 6 "Accident" 7 "Diarrohoeal" 8 "Malaria")) xtitle("Date") ytitle("Represented death rate (adjusted)")
graph save "${output}/region_dr_wt.gph", replace

**** region group covid
ereplace upper = max(adj_coviddr_wt) 
twoway rarea `shade' || line adj_coviddr_wt ${date_of_DEATH}, sort xmtick(#10) xlabel(#4, format(%dm/CY) labsize(tiny)) ylabel(,labsize(vsmall)) by(region) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(order(2 "Covid")) xtitle("Date") ytitle("Represented death rate (adjusted)")
graph save "${output}/covid_region_dr.gph", replace

replace upper = 100
twoway rarea `shade' || line covid ${date_of_DEATH}, sort xmtick(#10) xlabel(#4, format(%dm/CY) labsize(tiny)) ylabel(,labsize(vsmall)) by(region) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(order(2 "Covid death count")) xtitle("Date") ytitle("Number of Deceased")
graph save "${output}/covid_region.gph", replace


**** income quartile 
use "$input/using_${using}//identified_va_merged_sampleN.dta", clear
merge m:1 hh_id using "$input/raw_income_pyramids/income_quartile.dta", keep(master match) nogenerate force

g year = year(${date_of_DEATH})
g covid_wt = covid*wt
g n = 1
collapse (sum) n wt covid covid_wt, by(year incquartile)
save "$input/temp", replace

use "$input/raw_income_pyramids/collapsed_income.dta", clear
g year = year(msc)
collapse  (sum) sampleN = sampleN sampleN_wt = sampleN_wt, by(year incquartile) 
merge 1:1 year incquartile using "$input/temp.dta", nogenerate
g dr = n/sampleN
g dr_wt = wt/sampleN_wt
g covid_dr = covid/sampleN
g covid_dr_wt = covid_wt/sampleN_wt
export excel using "$output/income_year_dr.xls", firstrow(variables) replace

drop if year <2018 | year >2021
replace covid_dr_wt = covid_dr_wt*12
replace dr_wt = dr_wt*12
label var covid_dr_wt "Represented covid death rate"
label var dr_wt "Represented overall death rate"

preserve
twoway bar dr_wt incquartile, by(year)
graph save "$output/income_year_overall.gph", replace
drop if year < 2020
twoway bar covid_dr_wt incquartile if year > 2019, by(year)
graph save "$output/income_year_covid.gph", replace

restore
keep dr_wt covid_dr_wt year incquartile
reshape wide dr_wt covid_dr_wt, j(year) i(incquartile)
twoway line dr_wt* incquartile, legend(order(1 "2018" 2 "2019" 3 "2020" 4 "2021")) ytitle("Represented overall death rate")
graph save "$output/income_year_overall-line.gph", replace 
twoway line covid_dr_wt2020 covid_dr_wt2021 incquartile, legend(order(1 "2020" 2 "2021")) ytitle("Represented covid death rate")
graph save "$output/income_year_covid-line.gph", replace 

g income_quartile = string(incquartile)


**** average individual weight by cause of death
use "$input/using_${using}//identified_va_merged_sampleN.dta", clear
g covid_wt = wt if covid
g non_covid_wt = wt if !covid
g covid_wt_ratio = wt_ratio if covid
g non_covid_wt_ratio = wt_ratio if !covid

collapse (mean) covid_wt non_covid_wt covid_wt_ratio non_covid_wt_ratio, by(${date_of_DEATH})

drop if mi(covid_wt)
replace covid_wt = covid_wt/1000
replace non_covid_wt = non_covid_wt/1000

g upper = 40
g lower = 0
twoway rarea `shade' || line covid_wt non_covid_wt ${date_of_DEATH}, sort xmtick(#10) xlabel(#4, format(%dm/CY) labsize(tiny)) ylabel(,labsize(vsmall)) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(position(6)  order(2 "Covid death (orange)" 3 "Non-covid death (green)")) xtitle("Date") ytitle("Represented population (thousand)") title("Average population represented by a deceased individual")
graph save "${output}/covid_weight.gph", replace

replace upper = 30
twoway rarea `shade' || line covid_wt_ratio non_covid_wt_ratio ${date_of_DEATH}, sort xmtick(#10) xlabel(#4, format(%dm/CY) labsize(tiny)) ylabel(,labsize(vsmall)) xline($event1, lcolor(red)) xline($event4, lcolor(orange)) xline($event5, lcolor(purple)) legend(position(6)  order(2 "Covid death (orange)" 3 "Non-covid death (green)")) xtitle("Date") ytitle("Weight ratio") title("Weight ratio (New weight / Old weight)") 
** caption("We compute the ratio using two reference scales. The old scale is the average weight for an invidual's specific state and region type (rural/urban) at the month when they are last reported to have positive weight, i.e. not dead, shifted, or migrated. The new scale is the average weight for an individual's specific state and region type (rural/urban) at the month when the individual is dead, according to the Verbal Autopsy. The ratio is determined by ratio of the new reference scale to the old. We then multiply the individual's last positive weight before their death (the Old weight) with the ratio to acquire the New weight.")
graph save "${output}/covid_weight_ratio.gph", replace

