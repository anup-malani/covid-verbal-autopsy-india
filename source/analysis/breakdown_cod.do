global Menon 1


use "$weight_VA_data_path/$weight_VA_data_name", clear
****** Covid
*	U07 Emergency use of U07
*       U07.0 Vaping-related disorder
*!! 	U07.1 COVID-19
global cause covid
g ${date_of_DEATH}_year = year(${date_of_DEATH})
* replace id =. if ${date_of_DEATH}_year<2020
replace id =. if icd!="U07" & icd!="U08" 
g ${cause} = !mi(id) 
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/covid.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n

****** Cardiovascular
global cause cardiovascular
if($Menon){
	* G45-G46, G81-G83, I00-I28, I31, I34-I38, I42-I84, I86-I99, R00-R01, R03, R55, R96
	replace id =. if icd_cat!="G" & icd_cat!="I" & icd_cat!="R"
	replace id =. if icd_cat=="G" & !inrange(icd_num, 45, 46) & !inrange(icd_num, 81, 83)
	replace id =. if icd_cat=="I" & !inrange(icd_num, 0, 28) & icd_num!=31 & !inrange(icd_num, 34, 38) & !inrange(icd_num, 42, 84) & !inrange(icd_num, 86, 99)
	replace id =. if icd_cat=="R" & icd_num!=0 & icd_num!=1 & icd_num!=3 & icd_num!=55 & icd_num!=96 
	replace id =. if icd=="R96" & age_value <= 30
}
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/cardiovascular.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n

****** Respiratory diseases
global cause respiratory
if($Menon){
	* Respiratory infections: H65-H68, H70-H71, J00-J22, J32, J36, J85-86, P23, U04
	* Chronic respiratory: J30-J31, J33-J35, J37-J64, J66-J84, J90-J99, R04-R06, R84, R91
	replace id =. if icd_cat!="J" & icd_cat!="H" & icd_cat!="R" & icd_cat!="P" & icd_cat!="U"
	replace id =. if icd_cat=="J" & !inrange(icd_num,0,22) & !inrange(icd_num,30,64) & !inrange(icd_num,66,86) & !inrange(icd_num,90,99)
	replace id =. if icd_cat=="H" & !inrange(icd_num,65,68) & !inrange(icd_num,70,71)
	replace id =. if icd_cat=="P" & icd_num!=23
	replace id =. if icd_cat=="U" & !(icd_num==4 | (inrange(icd_num,7,8) & ${date_of_DEATH}_year<2020))
	replace id =. if icd_cat=="R" & !inrange(icd_num,4,6) & icd_num!=84 & icd_num!=91
}
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/respiratory.dta", replace


use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n

****** Pulmonary tuberculosis
global cause tuberculosis
if($Menon){
	* A15-A19, J65, B90
	replace id =. if icd_cat!="A" & icd_cat!="J" & icd_cat!="B"
	replace id =. if icd_cat=="A" & !inrange(icd_num,15,19)
	replace id =. if icd_cat=="J" & icd_num!=65
	replace id =. if icd_cat=="B" & icd_num!=90
}
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/tuberculosis.dta", replace

******* Malignant and Other Tumours
****** skipped ****** 
****** not defined by WHO cause of death ****** 
****** Using neoplasms instead, as ICD delineates neoplasms more clearly ****** 


use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******** Neoplasms
global cause neoplasms
if($Menon){
	* C00-C45, C47-C97, D00-D48, N60, N62-N64, N87, R59
	replace id =. if icd_cat!="C" & icd_cat!="D" & icd_cat!="N" & icd_cat!="R"
	replace id =. if icd_cat=="C" & (icd_num==46 | icd_num>97)
	replace id =. if icd_cat=="D" & icd_num>48
	replace id =. if icd_cat=="N" & icd_num!=60 & !inrange(icd_num,62,64) & icd_num!=87 
	replace id =. if icd_cat=="R" & icd_num!=59
}
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/neoplasms.dta", replace


use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Ill-Defined Conditions 
global cause ill_defined
if($Menon){
	* R02, R07-R09, R25, R51-R54, R57-R58, R60-R62, R64-R69, R78-R79, R83, R89, R92-R94, R96, R98-R99
	replace id =. if icd_cat!="R" 
	replace id =. if inrange(icd_num,0,1) | inrange(icd_num,3,6) | inrange(icd_num,10,24) | inrange(icd_num,26,50) | inrange(icd_num,55,56) | icd_num==59 | icd_num==63 | inrange(icd_num,70,77) | inrange(icd_num,80,82) | inrange(icd_num,84,88) | inrange(icd_num,90,91) | icd_num == 95 | icd_num == 97
	replace id =. if icd=="R96" & age_value > 30 // ischaemic heart diseases
	replace id =. if icd=="R96" & age_unit == "Months" // perinatal

}
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/ill_defined.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Digestive Diseases
global cause digestive
if($Menon){
	* B18, F10, I85, K20-K60, K62-K63, K66, K70-K80, K82-K93, R10-R19, R63, R85, X45, Y15, Y90, Y91
	replace id =. if icd_cat!="B" & icd_cat!="F" & icd_cat!="I" & icd_cat!="K" & icd_cat!="R" & icd_cat!="X" & icd_cat!="Y"
	replace id =. if icd_cat=="B" & icd_num!=18
	replace id =. if icd_cat=="F" & icd_num!=10
	replace id =. if icd_cat=="I" & icd_num!=85
	replace id =. if icd_cat=="K" & inrange(icd_num,20,62)==0 & inrange(icd_num,62,63)==0 & icd_num!=66 & inrange(icd_num,70,80)==0 & inrange(icd_num,82,93)==0
	replace id =. if icd_cat=="R" & inrange(icd_num,10,19)==0 & icd_num!=63 & icd_num!=85
	replace id =. if icd_cat=="X" & icd_num!=45
	replace id =. if icd_cat=="Y" & icd_num!=15 & icd_num!=90 & icd_num!=91
}
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/digestive.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Diarrhoeal Diseases
* A00-A09
* same for WHO and Menon
global cause diarrhoeal
replace id =. if icd_cat!="A" | 9<icd_num
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/diarrhoeal.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Unintentional Injuries
global cause accidents
if($Menon){
	* V01-V99, W00-99, X00-44, X46-52, X57-59, X85-Y14, Y16-Y36, Y40-Y89, Y96-98
	replace id =. if icd_cat!="V" & icd_cat!="W" & icd_cat!="X" & icd_cat!="Y"
	replace id =. if icd_cat=="V" & icd_num<1
	replace id =. if icd_cat=="X" & (icd_num==45 | inrange(icd_num,53,56) | inrange(icd_num,60,84))
	replace id =. if icd_cat=="Y" & (icd_num==15 | inrange(icd_num,37,39) | inrange(icd_num,90,95) | icd_num>98) 
}
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/accidents.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Intentional Self-Harm
* X60-X84
* same for WHO and Menon
global cause selfharm
replace id =. if icd_cat!="X" | 84<icd_num | icd_num<60
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/selfharm.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Malaria
* B50-B54
* same for WHO and Menon
global cause malaria
replace id =. if icd_cat!= "B" | icd_num<50 | icd_num>54
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do, WHO = $WHO; Menon = $Menon"
save "$weight_VA_data_path/cod/malaria.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
****************************  Menon *******************************
******* Hepatitis
*  B15-17, B19 
global cause hepatitis
replace id =. if icd_cat!= "B" | icd_num<15 | icd_num>19
replace id =. if icd_num == 18
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/hepatitis.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Genitourinary diseases
*  N00-N08, N11-N29, N31-N33, N35-N40, N42-N48, N50-N51, N75-N86, N88-N99, R30-R39, R80, R82, R86, R87, Q00-Q99
global cause genitourinary
replace id =. if icd_cat!="N" & icd_cat!="R" & icd_cat!="Q"
replace id =. if icd_cat=="N" & !inrange(icd_num,0,8) & !inrange(icd_num,11,29) & !inrange(icd_num,31,33) & !inrange(icd_num,35,40) & !inrange(icd_num,42,48) & !inrange(icd_num,50,51) & !inrange(icd_num,75,86) & !inrange(icd_num,88,99)
replace id =. if icd_cat=="R" & !inrange(icd_num,30,39) & icd_num!=80 & icd_num!=82 & icd_num!=86 & icd_num!=87
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/genitourinary.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Fever of other and unknown origin
*  R50
global cause unknown_fever
replace id =. if icd!="R50"
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/unknown_fever.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Diabetes/endocrine
*	D55-D63, D65-D83, D86-D89, E03-E07, E10-E16, E20-E35, E65-E90, R70-R74, R76-R77, R81
global cause dia
replace id =. if icd_cat!="D" & icd_cat!="E" & icd_cat!="R"
replace id =. if icd_cat=="D" & !inrange(icd_num,55,63) & !inrange(icd_num,65,83) & !inrange(icd_num,86,89)
replace id =. if icd_cat=="E" & !inrange(icd_num,3,7) & !inrange(icd_num,10,16) & !inrange(icd_num,20,35) & !inrange(icd_num,65,90)
replace id =. if icd_cat=="R" & !inrange(icd_num,70,74) & !inrange(icd_num,76,77) & icd_num!=81
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/diabetes_endocrine.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******* Epilepsy
*	G40-G41, R56
global cause epilepsy
replace id =. if icd_cat!="G" & icd_cat!="R"
replace id =. if icd_cat=="G" & !inrange(icd_num,40,41) 
replace id =. if icd_cat=="R" & icd_num!=56
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/epilepsy.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******** Sexually-transmitted infections
*	A51-A64, B20-B24, C46, D84, N70-N74, R75
global cause sexual
replace id =. if icd_cat!="A" & icd_cat!="B" & icd_cat!="C" & icd_cat!="D" & icd_cat!="N" & icd_cat!="R"
replace id =. if icd_cat=="A" & !inrange(icd_num,51,64) 
replace id =. if icd_cat=="B" & !inrange(icd_num,20,24)
replace id =. if icd_cat=="C" & icd_num!=46
replace id =. if icd_cat=="D" & icd_num!=84
replace id =. if icd_cat=="N" & !inrange(icd_num,70,74)
replace id =. if icd_cat=="R" & icd_num!=75
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/sexual.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******** Selected vaccine-preventable
*	A33-A37, A80, B01, B03, B05-B06, B26, B91
global cause vac_preventable
replace id =. if icd_cat!="A" & icd_cat!="B" 
replace id =. if icd_cat=="A" & !inrange(icd_num,33,37) & icd_num!=80
replace id =. if icd_cat=="B" & icd_num!=1 & icd_num!=3 & !inrange(icd_num,5,6) & icd_num!=26 & icd_num!=91
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/vac_preventable.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******** meningitis_encephalitis
*	A39, A81-A89, G00-G09
global cause men
replace id =. if icd_cat!="A" & icd_cat!="G" 
replace id =. if icd_cat=="A" & !inrange(icd_num,81,89) & icd_num!=39
replace id =. if icd_cat=="G" & !inrange(icd_num,0,9)
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
* relabeling
	label variable ${cause}death "death count meningitis_encephalitis"
	label variable ${cause}death_${wt} "death weight meningitis_encephalitis"
	label variable ${cause}dr "death rate meningitis_encephalitis"
	label variable ${cause}dr_${wt} "weighted death rate meningitis_encephalitis"
	label variable adj_${cause}death "adjusted death count meningitis_encephalitis"
	label variable adj_${cause}death_${wt} "adjusted death weight meningitis_encephalitis"
	label variable adj_${cause}dr "adjusted death rate meningitis_encephalitis"
	label variable adj_${cause}dr_${wt} "adjusted weighted death rate meningitis_encephalitis"	
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/meningitis_encephalitis.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******** Maternal
*	O00-O99, A34, F53
global cause maternal
replace id =. if icd_cat!="O" & icd_cat!="A" & icd_cat!="F" 
replace id =. if icd_cat=="A" & icd_num!=34
replace id =. if icd_cat=="F" & icd_num!=53
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/maternal.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
******** Other infectious and parasitic
*	A20-A32, A38, A40-A50, A65-A79, A90-A99, B00, B02, B04, B07-B09, B25, B27-B49, B55-B83, B85-B89, B92-B99, I30, I32-I33, I39-I41, L00-L04, L08, N10, N30, N34, N41, N49, N61
*	hard-coded, specific to current dataset only
* 	unaccounted: P35, H10, H60, K02, K04-K05, K61, K65, K67, K81, M00-M01, M60, M86, P36-P39, U80-U89, Y95
global cause infect
replace id =. if icd_cat!="A" & icd_cat!="B" & icd_cat!="L" & icd_cat!="I" & icd_cat!="N" 
replace id =. if icd_cat=="A" & !inrange(icd_num,20,32) & icd_num!=38 & !inrange(icd_num,40,50) & !inrange(icd_num,65,79) & !inrange(icd_num,90,99)
replace id =. if icd_cat=="B" & !inrange(icd_num,7,9) & !inrange(icd_num,27,49) & !inrange(icd_num,55,83) & !inrange(icd_num,85,89) & !inrange(icd_num,92,99) & icd_num!=0 & icd_num!=2 & icd_num!=4 & icd_num!=25 
replace id =. if icd_cat=="I" & !inrange(icd_num,32,33) & !inrange(icd_num,39,41) & icd_num!=30 
replace id =. if icd_cat=="L" & !inrange(icd_num,0,4) & icd_num!=8
replace id =. if icd_cat=="N" & icd_num!=10 & icd_num!=30 & icd_num!=34 & icd_num!=41 & icd_num!=49 & icd_num!=61
g ${cause} = !mi(id)
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace
do "$code/calc_dr.do"
* relabeling
	label variable ${cause}death "death count other_infectious"
	label variable ${cause}death_${wt} "death weight other_infectious"
	label variable ${cause}dr "death rate other_infectious"
	label variable ${cause}dr_${wt} "weighted death rate other_infectious"
	label variable adj_${cause}death "adjusted death count other_infectious"
	label variable adj_${cause}death_${wt} "adjusted death weight other_infectious"
	label variable adj_${cause}dr "adjusted death rate other_infectious"
	label variable adj_${cause}dr_${wt} "adjusted weighted death rate other_infectious"
label data "by 2_Cod.do"
save "$weight_VA_data_path/cod/other_infectious.dta", replace

use "$weight_VA_data_path/identified_$weight_VA_data_name", clear
replace id = _n
save "$weight_VA_data_path/identified_$weight_VA_data_name", replace

*********************************** Merging ************************************ 


use "$weight_VA_data_path/cod/covid.dta", clear
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/cardiovascular.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/respiratory.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/tuberculosis.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/neoplasms.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/ill_defined.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/digestive.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/diarrhoeal.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/accidents.dta",  nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/selfharm.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/malaria.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/hepatitis.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/genitourinary.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/unknown_fever.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/diabetes_endocrine.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/epilepsy.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/sexual.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/vac_preventable.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/meningitis_encephalitis.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/maternal.dta", nogenerate
merge 1:1 ${date_of_DEATH} using "$weight_VA_data_path/cod/other_infectious.dta", nogenerate
label data "by 2_Cod.do"
