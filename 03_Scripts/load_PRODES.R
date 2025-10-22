library(sf)

PRODES <- read_sf(file.path(dirs$data, "raw_data/PRODES/yearly_deforestation.shp"))
crs <- file.path(base_path, data, "BDC_SM/BDC_SM_V2.shp") %>% read_sf() %>% st_crs()
PRODES <- st_transform(PRODES, crs$proj4string)

PRODES$yearclass <- PRODES$year
PRODES$yearclass[PRODES$year <=2019] <- "Before2020"
PRODES$yearclass[PRODES$year ==2020] <- "2020"
PRODES$yearclass[PRODES$year ==2021] <- "2021"
PRODES$yearclass[PRODES$year ==2022] <- "2022"
PRODES$yearclass[PRODES$year ==2023] <- "2023"
PRODES$yearclass[PRODES$year ==2024] <- "2024"
PRODES$yearclass[PRODES$year ==2025] <- "2025"

write_sf(PRODES, file.path(dirs$data, "processed_data/PRODES/PRODES.shp"))