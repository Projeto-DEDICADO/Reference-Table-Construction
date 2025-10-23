# setwd("/home/jovyan/dedicado_Amostras/01_Pre_processing/PRODES_DETER")

library(sf)

# Reads the DETER shapefile
PRODES <- read_sf("01_raw_data/PRODES/yearly_deforestation.shp")

# Reads the projection information (in WKT format)
crs <- readLines("00_docs/projection_wkt.txt") %>% paste(collapse = "\n") %>% st_crs()

# Reprojects the DETER shapefile to match the coordinate reference system defined above
PRODES <- st_transform(PRODES, crs$proj4string)

# Creates a copy of the 'year' column named 'yearclass' to classify observations by year groups
PRODES$yearclass <- PRODES$year

# Assigns the label "Before2020" to all records dated 2019 or earlier
PRODES$yearclass[PRODES$year <=2019] <- "Before2020"

# Assigns categorical labels corresponding to each individual year from 2020 to 2025
PRODES$yearclass[PRODES$year ==2020] <- "2020"
PRODES$yearclass[PRODES$year ==2021] <- "2021"
PRODES$yearclass[PRODES$year ==2022] <- "2022"
PRODES$yearclass[PRODES$year ==2023] <- "2023"
PRODES$yearclass[PRODES$year ==2024] <- "2024"
PRODES$yearclass[PRODES$year ==2025] <- "2025"

# Writes the resulting spatial object to disk as a shapefile in the processed_data folder
write_sf(PRODES, "03_outputs/PRODES.shp")