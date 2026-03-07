* identify zone for every state

g southern = state == "Andhra Pradesh" | state == "Karnataka" | state == "Kerala" | state == "Puducherry" | state == "Tamil Nadu" | state == "Telangana" 
la var southern "Southern India"

g north_eastern = state == "Assam" | state == "Meghalaya" | state == "Sikkim" | state == "Tripura" 
la var north_eastern "Northeastern India"

g eastern = state == "Bihar" | state == "Jharkhand" | state == "Odisha" | state == "West Bengal"
la var eastern "Eastern India"

g central = state == "Chhattisgarh" | state == "Madhya Pradesh" | state == "Uttar Pradesh" | state == "Uttarakhand" 
la var central "Central India"

g western = state == "Goa" | state == "Gujarat" | state == "Maharashtra" 
la var western "Western India"

g northern = state == "Chandigarh" | state == "Delhi" | state == "Haryana" | state == "Himachal Pradesh" | state == "Jammu & Kashmir" | state == "Punjab" | state == "Rajasthan" 
la var northern "Northern India"

g zone = "Southern" if southern
replace zone = "North Eastern" if north_eastern & mi(zone)
replace zone = "Eastern" if eastern & mi(zone)
replace zone = "Central" if central & mi(zone)
replace zone = "Western" if western & mi(zone)
replace zone = "Northern" if northern & mi(zone)

** source https://en.wikipedia.org/wiki/Administrative_divisions_of_India
/*
Zones
The six zones of India

The states of India have been grouped into six zones having an Advisory Council "to develop the habit of cooperative working" among these States. Zonal Councils were set up vide Part-III of the States Reorganisation Act, 1956. The North Eastern States' special problems are addressed by another statutory body - The North Eastern Council, created by the North Eastern Council Act, 1971.[2] The present composition of each of these Zonal Councils is as under:[3]

    Northern Zonal Council, comprising Chandigarh, Delhi, Haryana, Himachal Pradesh, Jammu and Kashmir, Ladakh, Punjab, and Rajasthan;
    North Eastern Council, comprising Assam, Arunachal Pradesh, Manipur, Meghalaya, Mizoram, Nagaland and Tripura; The State of Sikkim has also been included in the North Eastern Council vide North Eastern Council (Amendment) Act, 2002 notified on 23 December 2002.[4]
    Central Zonal Council, comprising the States of Chhattisgarh, Madhya Pradesh, Uttarakhand and Uttar Pradesh;
    Eastern Zonal Council, comprising Bihar, Jharkhand, Odisha, and West Bengal;
    Western Zonal Council, comprising Dadra and Nagar Haveli and Daman and Diu, Goa, Gujarat, and Maharashtra;
    Southern Zonal Council, comprising Andhra Pradesh, Karnataka, Kerala, Puducherry, Tamil Nadu, and Telangana.
    Andaman and Nicobar Islands, Lakshadweep are not members of any of the Zonal Councils.[5] However, they are presently special invitees to the Southern Zonal Council[6]
*/

