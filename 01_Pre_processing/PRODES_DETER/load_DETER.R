library(sf)

DETER <- read_sf(file.path(base_path, data, "raw_data/DETER/deter-amz-deter-public.shp"))
crs <- file.path(base_path, data, "BDC_SM/BDC_SM_V2.shp") %>% read_sf() %>% st_crs()
DETER <- st_transform(DETER, crs$proj4string)
DETER$year <- as.integer(year(DETER$VIEW_DATE))

DETER$yearclass <- DETER$year
DETER$yearclass[DETER$year <=2019] <- "Before2020"
DETER$yearclass[DETER$year ==2020] <- "2020"
DETER$yearclass[DETER$year ==2021] <- "2021"
DETER$yearclass[DETER$year ==2022] <- "2022"
DETER$yearclass[DETER$year ==2023] <- "2023"
DETER$yearclass[DETER$year ==2024] <- "2024"
DETER$yearclass[DETER$year ==2025] <- "2025"

write_sf(PRODES, file.path(dirs$data, "processed_data/DETER/DETER.shp"))