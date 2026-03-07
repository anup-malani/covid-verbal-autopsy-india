library(sf)
# library(tmap)
library(RColorBrewer)
library(haven)
library(ggplot2)
library(dplyr)
library(ggrepel)

graph_theme <- theme(legend.key=element_rect(fill=NA), 
                     panel.grid.major = element_blank(),
                     panel.grid.minor = element_blank(),
                     panel.border = element_blank(), 
                     panel.background = element_blank(),
                     axis.text.x = element_blank(),
                     axis.text.y = element_blank(),
                     axis.title.y = element_blank(),
                     axis.title.x = element_blank(),
                     axis.ticks.x = element_blank(),
                     axis.ticks.y = element_blank(),
                     legend.title = element_text(size=10, face="bold"),
                     legend.text = element_text(size = 10),
                     plot.title = element_text(face="bold", vjust=1)) 

shp = st_read(paste0(root, pre_input, '/Map/gadm41_IND_shp/gadm41_IND_1.shp'))
covid_dr_state <- read_dta(paste0(root, input, "/using_msc_income/covid_dr_state.dta"))

shp = shp %>% 
  mutate(NAME_1 = ifelse(NAME_1=="NCT of Delhi", "Delhi", NAME_1)) %>%
  mutate(NAME_1 = ifelse(NAME_1=="Jammu and Kashmir", "Jammu & Kashmir", NAME_1))

covid_dr_state$ann_adj_coviddr_pwt_label =
  scales::label_percent(accuracy = 0.01)(covid_dr_state$ann_adj_coviddr_pwt)

dt = merge(shp, covid_dr_state, by.x = "NAME_1", by.y = "state", all.x = TRUE, all.y = FALSE)
dt$na = "NA"

ggplot(data = dt) + 
  geom_sf(aes(fill = ann_adj_coviddr_pwt, color = na)) + 
  geom_label_repel(aes(label = ann_adj_coviddr_pwt_label, 
                       geometry = geometry), 
                   stat = "sf_coordinates",
                   label.size = NA,
                   size = 2,
                   fill = alpha(c("white"),0.6)) +
  # scale_color_manual(guide = FALSE, values = c("black", "white")) +
  scale_fill_gradient2(low="white", high="red", na.value="grey", 
                       breaks = seq(0,0.006,0.002),
                       labels = scales::label_percent(suffix = " %", accuracy = 0.01)) + 
  guides(fill=guide_legend(title="Death Rate"),
         color=guide_legend("No data", override.aes=list(fill="grey"))) + 
  ggtitle("Annualized population death rate from COVID (2020 Jan - 2021 Oct)") + 
  #geom_text_repel(aes(x = , y = , label = ann_adj_coviddr_pwt_percent)) +
  graph_theme  # + theme_void()
ggsave(filename=paste0(root, output, '/jenks.png'))
