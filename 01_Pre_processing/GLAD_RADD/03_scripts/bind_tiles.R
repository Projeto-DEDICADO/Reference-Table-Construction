# setwd('/home/jovyan/dedicado_Amostras/01_Pre_processing/GLAD_RADD')

library(sf)

# GLAD ----
list_glad <- list.files(
  "04_processed_tiles/GLAD",
  pattern = "^tile_\\d{6}\\.shp$",
  full.names = TRUE
)

# Read and merge all GLAD shapefiles
list_glad_sf <- lapply(list_glad, st_read)
glad_binded <- do.call(rbind, list_glad_sf)

# Create output folder for GLAD (if it doesn’t exist)
dir.create("05_outputs/GLAD", showWarnings = FALSE)

# Save the merged GLAD shapefile
st_write(glad_binded, "05_outputs/GLAD/final_GLAD.shp", delete_layer = TRUE)

# Zip the GLAD folder into GLAD.zip
zip(zipfile = "05_outputs/GLAD.zip", files = list.files("05_outputs/GLAD", full.names = TRUE))

# RADD ----
list_radd <- list.files(
  "04_processed_tiles/RADD",
  pattern = "^tile_\\d{6}\\.shp$",
  full.names = TRUE
)

# Read and merge all RADD shapefiles
list_radd_sf <- lapply(list_radd, st_read)
radd_binded <- do.call(rbind, list_radd_sf)

# Create output folder for RADD (if it doesn’t exist)
dir.create("05_outputs/RADD", showWarnings = FALSE)

# Save the merged RADD shapefile
st_write(radd_binded, "05_outputs/RADD/final_RADD.shp", delete_layer = TRUE)

# Zip the RADD folder into RADD.zip
zip(zipfile = "05_outputs/RADD.zip", files = list.files("05_outputs/RADD", full.names = TRUE))

bbox_GLAD <- st_as_sfc(st_bbox(glad_binded))
bbox_RADD <- st_as_sfc(st_bbox(radd_binded))
mapview(bbox_GLAD) + mapview(bbox_RADD)
