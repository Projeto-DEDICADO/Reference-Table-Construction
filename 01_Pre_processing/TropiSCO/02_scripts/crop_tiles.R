# setwd('/home/jovyan/dedicado_Amostras/01_Pre_processing/TropiSCO/')

library(sf)
library(terra)

raster_path <- "01_raw_data/forest_loss_br_2021_v1/forest_loss_br_2024_v1.tif"
zip_dir   <- "01_raw_data/grouped_tiles/"

r <- rast(raster_path)

# zip_files <- list.files(zip_dir, pattern = "\\.zip$", full.names = TRUE)

vetor <- st_as_sf(as.polygons(r$forest_loss_br_2024_v1))

# for (zip_path in zip_files) {
#   
#   file_name_base <- sub("\\.zip$", "", basename(zip_path))
#   # zip_path <- "01_raw_data/grouped_tiles/tiles_L_000002.zip"
#   
#   tmp_dir <- tempfile(pattern = "tile_")
#   dir.create(tmp_dir)
#   
#   unzip(zip_path, exdir = tmp_dir)
#   
#   shp_file <- list.files(tmp_dir, pattern = "\\.shp$", full.names = TRUE)
#   shp_file <- st_read(shp_file)
#   tile <- st_transform(shp_file, crs(r))
#   
#   r_crop <- crop(r, tile)
#   # vetor <- stars:::st_as_sf.stars(stars::st_as_stars(r_crop$forest_loss_br_2024_v1), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
#   
#   # writeRaster(r_crop, "03_outputs/cropped_tropisco/tile_000002.tif", overwrite = TRUE)
#   
#   output_filename <- paste0("03_outputs/cropped_tropisco/", file_name_base, ".tif")
#   
#   # writeRaster(r_crop, output_filename, overwrite = TRUE)
#   st_write(vetor, output_filename, overwrite = TRUE)
#   
#   # Mensagem de feedback
#   cat("Tile salvo em:", output_filename, "\n")
#   unlink(tmp_dir, recursive = TRUE)
# }

library(sf)
library(terra)
library(stars)

# Caminhos
raster_path <- "01_raw_data/forest_loss_br_2021_v1/forest_loss_br_2024_v1.tif"
zip_dir <- "01_raw_data/grouped_tiles/"
output_dir <- "03_outputs/vectorized_tropisco/"

# Cria diretório de saída, se não existir
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# Lê o raster original
r <- rast(raster_path)

# Lista todos os arquivos zipados
zip_files <- list.files(zip_dir, pattern = "\\.zip$", full.names = TRUE)

# Loop sobre cada tile
for (zip_path in zip_files) {
  
  file_name_base <- sub("\\.zip$", "", basename(zip_path))
  
  # Cria diretório temporário para extrair o shapefile
  tmp_dir <- tempfile(pattern = "tile_")
  dir.create(tmp_dir)
  
  unzip(zip_path, exdir = tmp_dir)
  
  # Lê o shapefile do tile
  shp_file <- list.files(tmp_dir, pattern = "\\.shp$", full.names = TRUE)
  tile <- st_read(shp_file, quiet = TRUE)
  tile <- st_transform(tile, crs(r))
  
  # Faz o recorte do raster pelo tile
  r_crop <- crop(r, tile)
  
  cat("Até aqui \n")
  writeRaster(r_crop, file.path("01_raw_data/teste", paste0(file_name_base, ".tif")), overwrite=TRUE)
  cat("Escreveu o raster \n")
  raster2 <- rast(file.path("01_raw_data/teste", paste0(file_name_base, ".tif")))
  cat("Passou \n")
  
  cat("Antes do vetor\n")
  # Converte o raster recortado em vetor (sf)
  vetor_tile <- stars:::st_as_sf.stars(stars::st_as_stars(r_crop), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
  
  cat("Passou do vetor\n")
  # Define nome de saída (salva em formato GeoPackage .gpkg)
  output_filename <- file.path(output_dir, paste0(file_name_base, ".shp"))
  
  cat("Antes do write\n")
  # Salva o vetor
  st_write(vetor_tile, output_filename, append = FALSE, quiet = TRUE)
  
  cat("Tile vetorizado salvo em:", output_filename, "\n")
  
  # Limpa temporário
  unlink(tmp_dir, recursive = TRUE)
}

shapefile <- st_read("03_outputs/vectorized_tropisco/tiles_L_000002.shp")

# raster <- rast("tile_000002.tif")
# vetor <- stars:::st_as_sf.stars(stars::st_as_stars(raster$forest_loss_br_2024_v1), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
# 
# 
# raster2 <- rast("01_raw_data/forest_loss_br_2021_v1/forest_loss_br_2024_v1.tif")
# writeRaster(raster2,"01_raw_data/rast2.tif", overwrite=TRUE)
# 
# raster3 <- rast("dedicado_Amostras/01_Pre_processing/TropiSCO/rast2.tif")
# vetor <- stars:::st_as_sf.stars(stars::st_as_stars(raster3$forest_loss_br_2024_v1), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
