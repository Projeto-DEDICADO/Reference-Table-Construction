# setwd("/home/jovyan/dedicado_Amostras/01_Pre_processing/TropiSCO/")

library(sf)
library(terra)

deter_grid <- st_read("01_raw_data/sdr_cell/sdr_cell.shp")
deter_grid_C61L49 <- deter_grid %>% filter(id=='C61L49')

tropisco2024 <- rast("01_raw_data/forest_loss_br_2021_v1/forest_loss_br_2024_v1.tif")
deter_grid_C61L49_WGS84 <- st_transform(deter_grid_C61L49, crs = crs(tropisco2024))
tropisco2024_C61L49 <- crop(tropisco2024, deter_grid_C61L49_WGS84)

tropisco2023 <- rast("01_raw_data/forest_loss_br_2021_v1/forest_loss_br_2023_v1.tif")
tropisco2023_C61L49 <- crop(tropisco2023, deter_grid_C61L49_WGS84)

tropisco2022 <- rast("01_raw_data/forest_loss_br_2021_v1/forest_loss_br_2022_v1.tif")
tropisco2022_C61L49 <- crop(tropisco2022, st_bbox(deter_grid_C61L49_WGS84))

tropisco2021 <- rast("01_raw_data/forest_loss_br_2021_v1/forest_loss_br_2021_v1.tif")
tropisco2021_C61L49 <- crop(tropisco2021, st_bbox(deter_grid_C61L49_WGS84))

tropisco2020 <- rast("01_raw_data/forest_loss_br_2021_v1/forest_loss_br_2020_v1.tif")
tropisco2020_C61L49 <- crop(tropisco2020, st_bbox(deter_grid_C61L49_WGS84))

unique(values(tropisco2024_C61L49))
plot(tropisco2024_C61L49)

tropisco2020_C61L49[is.na(tropisco2020_C61L49)] <- 0
tropisco2021_C61L49[is.na(tropisco2021_C61L49)] <- 0
tropisco2022_C61L49[is.na(tropisco2022_C61L49)] <- 0
tropisco2023_C61L49[is.na(tropisco2023_C61L49)] <- 0
tropisco2024_C61L49[is.na(tropisco2024_C61L49)] <- 0

tropisco_doy <- tropisco2020_C61L49 + tropisco2021_C61L49 + tropisco2022_C61L49 + tropisco2023_C61L49 + tropisco2024_C61L49
tropisco_doy[tropisco_doy == 0] <- NA
names(tropisco_doy) <- "doy"

plot(tropisco_doy)

tropisco2020_C61L49[tropisco2020_C61L49 != 0] <- 2020
tropisco2021_C61L49[tropisco2021_C61L49 != 0] <- 2021
tropisco2022_C61L49[tropisco2022_C61L49 != 0] <- 2022
tropisco2023_C61L49[tropisco2023_C61L49 != 0] <- 2023
tropisco2024_C61L49[tropisco2024_C61L49 != 0] <- 2024

tropisco_year <- tropisco2020_C61L49 + tropisco2021_C61L49 + tropisco2022_C61L49 + tropisco2023_C61L49 + tropisco2024_C61L49
tropisco_year[tropisco_year == 0] <- NA

plot(tropisco_year)
names(tropisco_year) <- "year"

# convert in vector
tropisco_vector <- stars:::st_as_sf.stars(stars::st_as_stars(tropisco_year$year), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
tropisco_vector <- st_make_valid(tropisco_vector)

tropisco_vector_doy <- stars:::st_as_sf.stars(stars::st_as_stars(tropisco_doy$doy), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
tropisco_vector_doy <- st_make_valid(tropisco_vector_doy)

tropisco_vector$yearclass <- as.character(tropisco_vector$year)

mapview(tropisco_vector, zcol = "yearclass") +
  mapview(deter_grid_C61L49, alpha.regions = 0, alpha = 1, color = "white", legend = FALSE)

write_sf(tropisco_vector, "tropisco_vector_C61L49.shp")
