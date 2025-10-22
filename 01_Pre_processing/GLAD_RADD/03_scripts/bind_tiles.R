# setwd('dedicado_Amostras/01_Pre_processing/GLAD_RADD')

# GLAD ----

list_glad <- list.files(
  "04_processed_tiles/GLAD",
  pattern = "^tile_\\d{6}\\.shp$",
  full.names = TRUE
)

list_glad_sf <- lapply(list_glad, st_read)
glad_binded <- do.call(rbind, list_sf)

st_write(glad_binded, "05_outputs/GLAD_final.shp")

# RADD ----

list_radd <- list.files(
  "04_processed_tiles/RADD",
  pattern = "^tile_\\d{6}\\.shp$",
  full.names = TRUE
)

list_radd_sf <- lapply(list_radd, st_read)
radd_binded <- do.call(rbind, list_sf)

st_write(glad_binded, "RADD_final.shp")
