# setwd("/home/jovyan/dedicado_Amostras/01_Pre_processing/PRODES_DETER")

library(sf)

# Reads the DETER shapefile
DETER <- read_sf("01_raw_data/DETER/deter-amz-deter-public.shp")

# Reads the projection information (in WKT format)
crs <- readLines("00_docs/projection_wkt.txt") %>% paste(collapse = "\n") %>% st_crs()

# Reprojects the DETER shapefile to match the coordinate reference system defined above
DETER <- st_transform(DETER, crs$proj4string)

# Extracts the year from the 'VIEW_DATE' field and stores it as an integer in a new column 'year'
DETER$year <- as.integer(year(DETER$VIEW_DATE))

# Creates a copy of the 'year' column named 'yearclass' to classify observations by year groups
DETER$yearclass <- DETER$year

# Assigns the label "Before2020" to all records dated 2019 or earlier
DETER$yearclass[DETER$year <=2019] <- "Before2020"

# Assigns categorical labels corresponding to each individual year from 2020 to 2025
DETER$yearclass[DETER$year ==2020] <- "2020"
DETER$yearclass[DETER$year ==2021] <- "2021"
DETER$yearclass[DETER$year ==2022] <- "2022"
DETER$yearclass[DETER$year ==2023] <- "2023"
DETER$yearclass[DETER$year ==2024] <- "2024"
DETER$yearclass[DETER$year ==2025] <- "2025"

# Writes the resulting spatial object to disk as a shapefile in the processed_data folder
write_sf(DETER, "03_outputs/DETER.shp")
