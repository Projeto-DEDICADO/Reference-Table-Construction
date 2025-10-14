library(sf)
library(terra)
library(tidyterra)
library(tidyverse)
library(mapview)

# In case o error in the st_intersection / st_difference , set
# sf_use_s2(FALSE)
# sf_use_s2(TRUE) # Re-enable S2 if needed later

# +-----+
# ALB ####
# +-----+ 


# Define o diretório base do projeto
base_path <- "~/dedicado_Amostras"
data <- "02_Data"


# read a vector the limits of the Amazônia Legal Brasileira (ALB)
ALB_limites <- read_sf(file.path(base_path, data, "ALB_limits/brazilian_legal_amazon.shp"))
mapview(ALB_limites, alpha.regions = 0, color = "black", lwd = 5)

# +-----+
# BDC tiles ####
# +-----+

# read the tile´s grid (tiling) from the Brazil Data Cube platform (BDC) 
BDC_tiles_L <- read_sf(file.path(base_path, data, "BDC_LG/BDC_LG_V2.shp")) # Large
BDC_tiles_M <- read_sf(file.path(base_path, data, "BDC_MD/BDC_MD_V2.shp")) # Medium
BDC_tiles_S <- read_sf(file.path(base_path, data, "BDC_SM/BDC_SM_V2.shp")) # Small

crs <- st_crs(BDC_tiles_S)$proj4string
# reproject the ALB_limites sf object to BDC system
ALB_limites_BDC <- st_transform(ALB_limites, crs = crs)
ALB_limites_BDC <- st_simplify(ALB_limites_BDC, dTolerance = 4e4)
# crop the tiles to ALB limites
BDC_tiles_S_ALB <- st_intersection(BDC_tiles_S, ALB_limites_BDC)
BDC_tiles_M_ALB <- st_intersection(BDC_tiles_M, ALB_limites_BDC)
BDC_tiles_L_ALB <- st_intersection(BDC_tiles_L, ALB_limites_BDC)

mapview(BDC_tiles_S_ALB, alpha.regions = 0, color = "orange") +
  mapview(BDC_tiles_M_ALB, alpha.regions = 0, color = "blue") +
  mapview(BDC_tiles_L_ALB, alpha.regions = 0, color = "red") +
  mapview(ALB_limites_BDC, alpha.regions = 0, lwd = 5, color="black")

# +-----+
# Non Forest ####
# +-----+ 

no_forest <- read_sf(file.path(base_path, data, "no_forest/accumulated_deforestation_2000_nf_biome.shp"))
no_forest <- st_make_valid(no_forest)
no_forest <- st_union(no_forest)
no_forest <- st_transform(no_forest, crs)

# +-----+
# Hydrology ####
# +-----+ 

hydrography <- read_sf(file.path(base_path, data, "hidrography/hydrography_biome.shp"))
hydrography <- st_make_valid(hydrography)
hydrography <- st_union(hydrography)
hydrography <- st_transform(hydrography, crs)

# +-----+
# tiles L for download alerts and sampling ####
# +-----+

BDC_tiles_L_ALB %>%
  mutate("area_calc" = st_area(.)) -> BDC_tiles_L_ALB

BDC_tiles_L_ALB %>%
  #filter(area_calc >= units::set_units(40000000000, "m^2")) %>%
  mapview(zcol = "area_calc", alpha.regions = 0, alpha = 1, color = "red", cex = 3, label = FALSE) + 
  mapview(ALB_limites_BDC, alpha.regions = 0, alpha = 1, color = "yellow", cex =7, label = FALSE)

BDC_tiles_L |>
  filter(tile %in% BDC_tiles_L_ALB$tile) |>
  mapview(alpha.regions = 0, alpha = 1, color = "red", cex =7) + 
  mapview(ALB_limites_BDC, alpha.regions = 0, alpha = 1, color = "yellow", cex =7, label = FALSE)


for (i in 1:47) {
  
  nome <-  BDC_tiles_L |>
    filter(tile %in% BDC_tiles_L_ALB$tile) |>
    slice(i)
  write_sf(nome, file.path(base_path, data, paste0("Tiles_L_splited/tiles_L_", BDC_tiles_L_ALB$tile[i],".shp")))
}

# +-----+
# tiles S masked for sampling ####
# +-----+

BDC_tiles_S_ALB_Forest <- st_difference(BDC_tiles_S_ALB, no_forest)
BDC_tiles_S_ALB_Forest <- st_difference(BDC_tiles_S_ALB_Forest, hydrography)
BDC_SM_ALB_Forest <- st_make_valid(BDC_tiles_S_ALB_Forest)

BDC_SM_ALB_Forest %>%
  mutate("area_forest" = st_area(.)) -> BDC_SM_ALB_Forest

write_sf(BDC_SM_ALB_Forest, "BDC_SM_ALB_Forest.shp")
BDC_S_ALB_Forest <- read_sf("BDC_SM_ALB_Forest.shp")

mapview(BDC_S_ALB_Forest, alpha.regions = 0, alpha = 1, color = "red")

BDC_SM_ALB_Forest %>%
  filter(area_forest >= units::set_units(9500000000, "m^2")) %>% #11151360000
  mapview(zcol = "area_forest", alpha.regions = 0, alpha = 1, color = "white", cex = 3, label = FALSE) + 
  mapview(no_forest, col = "red", col.regions = "brown", alpha.regions = 0.3, alpha = 1, cex = 1)

# extract individual tiles
BDC_tiles_S %>% filter(tile == "018011") -> tile_S_018011
BDC_tiles_S %>% filter(tile == "017012") -> tile_S_017012

# Create a subgrid for the BDC
subtiles_018011 <- st_make_grid(tile_S_018011, n = c(10, 10))
subtiles_018011 <- st_as_sf(subtiles_018011)
subtiles_018011$id <- c(1:(10*10))

subtiles_017012 <- st_make_grid(tile_S_017012, n = c(10, 10))
subtiles_017012 <- st_as_sf(subtiles_017012)
subtiles_017012$id <- c(1:(10*10))

mapview(subtiles_018011, alpha.regions = 0, alpha = 1, color = "purple") +
  mapview(subtiles_017012, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(BDC_tiles_S_ALB, alpha.regions = 0, alpha = 1, color = "blue")

# extract other layers
hydrography_018011 <- st_crop(hydrography, st_bbox(subtiles_018011))
hydrography_017012 <- st_crop(hydrography, st_bbox(subtiles_017012))

no_forest_018011 <- st_crop(no_forest, st_bbox(subtiles_018011))
no_forest_017012 <- st_crop(no_forest, st_bbox(subtiles_017012))

