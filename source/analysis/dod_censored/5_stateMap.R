date_of_DEATH = "dod_censored" 
#date_of_DEATH = "mid_dor"
root = ifelse(system("whoami") =="amalani", 
              "/Users/amalani/Dropbox (UChicago Law)/COVID - Mortality - Verbal autopsy", 
              "/Volumes/Work-SSD/Dropbox/Anup_COVID/COVID - Mortality - Verbal autopsy"	)
pre_input = "/data/analysis/pre_input/20231011final"
input = paste0("/data/analysis/input/20231011final/", date_of_DEATH)
output = paste0("/data/analysis/output/20231011final/", date_of_DEATH, "/StateMap")
code = paste0(root, "/data/analysis/code/20231011final/")
source(paste0(code, "map.R"))