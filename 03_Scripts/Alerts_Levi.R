library(sf)
library(terra)
library(mapview)
library(tidyterra)
library(tidyverse)

# +-----+
# settings ####
# +-----+  
# sf_use_s2(FALSE)
# Perform your spatial operations here
# sf_use_s2(TRUE) # Re-enable S2 if needed later

# mapviewOptions(fgb = FALSE)

# Define directories
base_path <- "~/dedicado_Amostras"
dirs <- list(
  scripts = file.path(base_path, "03_Scripts"),
  data = file.path(base_path, "02_Data"),
  preproc = file.path(base_path, "01_Pre_processing/final_data")
)

# Helper for sourcing scripts safely
safe_source <- function(script_name) {
  src_path <- file.path(dirs$scripts, script_name)
  if (file.exists(src_path)) source(src_path) else warning(paste("File not found:", src_path))
}

# +-----+
# Load Custom Functions ####
# +-----+
purrr::walk(c("carregar_RADD.R", "process_RADD.R",
              "carregar_GLAD.R", "process_GLAD.R"), safe_source)

# +-----+
# Utility function for visualization ####
# +-----+
view_tile <- function(layer, zcol = "yearclass", subtile, color = "red") {
  mapview(layer, zcol = zcol) +
    mapview(subtile, alpha.regions = 0, alpha = 1, color = color, legend = FALSE)
}

# +-----+
# 017012 ####
# +-----+ 

BDC_tiles_S <- read_sf(file.path(base_path, data, "BDC_SM/BDC_SM_V2.shp")) # Small

# extract individual tiles
BDC_tiles_S %>% filter(tile == "017012") -> tile_S_017012

# Create a subgrid for the BDC
subtiles_017012 <- st_make_grid(tile_S_017012, n = c(10, 10))
subtiles_017012 <- st_as_sf(subtiles_017012)
subtiles_017012$id <- c(1:(10*10))

# +-----+
# RADD ####
# +-----+

RADD_Alert_017 <- carregar_RADD(file.path(dirs$preproc, "RADD.zip"), type = "Alert", tile_num="000002")
RADD_Date_017  <- carregar_RADD(file.path(dirs$preproc, "RADD.zip"), type = "Date", tile_num="000002")

RADD_017 <- process_RADD(RADD_Alert_017, RADD_Date_017)

view_tile(RADD_017, subtile = subtiles_017012)

# +-----+
# GLAD ####
# +-----+

GLAD_years_017 <- carregar_GLAD(file.path(dirs$preproc, "GLAD.zip"), tile_num="000002")
GLAD_017 <- process_GLAD(GLAD_years_017)

mapview(GLAD_017, zcol = "yearclass") +
  mapview(subtiles_017012, alpha.regions = 0, alpha = 1, color = "black", legend = FALSE) +
  mapview(hydrography_017012, alpha.regions = 0, alpha = 1, color = "blue") +
  mapview(BDC_tiles_S_ALB, alpha.regions = 0, alpha = 1, color = "white", legend = FALSE)

# +-----+
# DETER ####
# +-----+  

DETER <- read_sf(file.path(dirs$data, "processed_data/DETER/DETER.shp"))
DETER_017 <- st_crop(DETER, st_bbox(subtiles_017012))

view_tile(DETER_017, subtile = subtiles_017012)

DETER_017 |> 
  st_drop_geometry() |> 
  count(CLASSNAME, name = "frequency")

DETER_017 |> 
  st_drop_geometry() |> 
  count(yearclass, name = "frequency")

# +-----+
# PRODES ####
# +-----+

# PRODES <- load_PRODES(file.path(dirs$data, "PRODES/yearly_deforestation.shp"))
PRODES <- read_sf(file.path(dirs$data, "PRODES/PRODES.shp"))
PRODES_017 <- st_crop(PRODES, st_bbox(subtiles_017012))

view_tile(PRODES_017, subtile = subtiles_017012)

PRODES_017 |> 
  st_drop_geometry() |> 
  count(sub_class, name = "frequency")

PRODES_017 |> 
  st_drop_geometry() |> 
  count(yearclass, name = "frequency")


# +----------+
# Filter and Union ####
# +----------+

PRODES_017 |>
  st_collection_extract() |> 
  st_cast('MULTIPOLYGON') |>
  filter(year >= 2020 & year <= 2024) -> PRODES_017_20_24

PRODES_017_20_24 %>%
st_collection_extract() |> 
  st_cast('MULTIPOLYGON') |> 
  st_union() %>% 
  st_as_sf() -> PRODES_017_20_24u

PRODES_017 |>
  st_collection_extract() |> 
  st_cast('MULTIPOLYGON') |>
  filter(year < 2020) -> PRODES_017anterior

PRODES_017anterior |>
  st_union() |> st_as_sf() -> PRODES_017anterioru

DETER_017 |>
  st_collection_extract() |> 
  st_cast('MULTIPOLYGON') |>
  filter(year >= 2020 & year <= 2024) -> DETER_017_20_24

DETER_017_20_24 %>% st_union() %>% st_as_sf() -> DETER_017_20_24u

DETER_017 |>
  st_collection_extract() |> 
  st_cast('MULTIPOLYGON') |>
  filter(year < 2020) -> DETER_017anterior

DETER_017anterior |>
  st_union() |> st_as_sf() -> DETER_017anterioru

GLAD_017 |>
  filter(year >= 20 & year <= 24) -> GLAD_017_20_24

GLAD_017_20_24 |> st_union() |> st_as_sf() -> GLAD_017_20_24u

GLAD_017 %>%
  filter(year < 20) %>% 
  st_union() %>% st_as_sf() -> GLAD_017anterior

RADD_017 %>%
  filter(year >= 2020 & year <= 2024) -> RADD_017_20_24

RADD_017_20_24 %>% st_union() %>% st_as_sf() -> RADD_017_20_24u


mapview(DETER_017anterior, alpha.regions = 0.5, col.regions = "pink") +
  mapview(DETER_017_20_24, alpha.regions = 0.5, col.regions = "purple") +
  mapview(PRODES_017_20_24, alpha.regions = 0.5, col.regions = "grey") +
  mapview(PRODES_017anterior, alpha.regions = 0.5, col.regions = "grey25") +
  mapview(GLAD_017anterior, alpha.regions = 0.5, col.regions = "yellow") +
  mapview(GLAD_017_20_24, alpha.regions = 0.5, col.regions = "orange") +
  mapview(RADD_017_20_24, alpha.regions = 0.5, col.regions = "red") +
  mapview(subtiles_017012, alpha.regions = 0, color = "white", legend = FALSE) +
  # mapview(no_forest_017012, alpha.regions = 0.5, col.regions = "green") +
  mapview(hydrography_017012, alpha.regions = 0.5, col.regions = "blue")

# +----------+
# Intersection and Difference ####
# +----------+

# intersection
PRODESxDETER <- st_intersection(PRODES_017_20_24, DETER_017_20_24)
PRODESxDETER_merged <- rbind(PRODES_017["year"], PRODES_017anterior["year"], DETER_017["year"], DETER_017anterior["year"])
PRODESxDETER_merged <- st_union(PRODESxDETER_merged)

mapview(PRODESxDETER_merged) + 
  mapview(PRODES_017_20_24) +
  mapview(DETER_017_20_24)

PRODESxDETER_merged |>
  st_collection_extract('POLYGON') |> 
  st_cast('POLYGON') |>
  st_union() |>
  st_make_valid() |>
  st_as_sf() -> PRODESxDETER_merged
  
GLADxINPEdif <- st_difference(GLAD_017_20_24u, PRODESxDETER_merged)
RADDxINPEdif <- st_difference(RADD_017_20_24u, PRODESxDETER_merged)

xINPEdif <- rbind(GLADxINPEdif,RADDxINPEdif)
xINPEdif <- st_make_valid(xINPEdif)
xINPEdif <- st_as_sf(xINPEdif)
xINPEdif$system <- c("GLADx", "RADDx") #"xGLAD", "xRADD", 

mapview(xINPEdif) +
  mapview(PRODESxDETER_merged)

# +----------+
# Area ####
# +----------+

# +----------+
# INPE systems ####
# +----------+

PRODESxDETER_c <- list()
PRODESxDETER_cc <- list()
PRODESxDETER_ccc <- c()

for (i in 1:100) {
  PRODESxDETER_c[[i]] <- st_crop(PRODESxDETER_merged, subtiles_017012$x[i])
  PRODESxDETER_cc[[i]] <- st_as_sf(st_union(PRODESxDETER_c[[i]]))
  PRODESxDETER_ccc[i] <- length(st_geometry(PRODESxDETER_cc[[i]]))
}

PRODESxDETER_cb <- list()

for (i in 1:100) {
  if (PRODESxDETER_ccc[i] == 1) {
    
    PRODESxDETER_cb[[i]] <- PRODESxDETER_cc[[i]]
    st_geometry(PRODESxDETER_cb[[i]]) <- "geometry"
    
  } else {
    
    PRODESxDETER_cb[[i]] <- st_sf(st_centroid(subtiles_017012$x[i]))
    st_geometry(PRODESxDETER_cb[[i]]) <- "geometry"
    
  }
}

PRODESxDETER_cb <- do.call(rbind, PRODESxDETER_cb)
PRODESxDETER_cb$id <- subtiles_017012$id

PRODESxDETER_cb %>%
  filter(id == 69) %>%
  mapview()

PRODESxDETER_cb %>%
  st_make_valid() %>%
  st_as_sf() %>% 
  mutate("area" = st_area(.)) -> PRODESxDETER_cb

PRODESxDETER_cb |>
  arrange(desc(area)) |>
  slice_head(n = 5)

# +----------+
# GLAD vs INPE systems ####
# +----------+

GLADxINPEdif_c <- list()
GLADxINPEdif_cc <- list()
GLADxINPEdif_ccc <- c()

for (i in 1:100) {
  GLADxINPEdif_c[[i]] <- st_crop(GLADxINPEdif, subtiles_017012$x[i])
  GLADxINPEdif_cc[[i]] <- st_as_sf(st_union(GLADxINPEdif_c[[i]]))
  GLADxINPEdif_ccc[i] <- length(st_geometry(GLADxINPEdif_cc[[i]]))
}

GLADxINPEdif_cb <- list()

for (i in 1:100) {
  if (GLADxINPEdif_ccc[i] == 1) {
    
    GLADxINPEdif_cb[[i]] <- GLADxINPEdif_cc[[i]]
    st_geometry(GLADxINPEdif_cb[[i]]) <- "geometry"
    
  } else {
    
    GLADxINPEdif_cb[[i]] <- st_sf(st_centroid(subtiles_017012$x[i]))
    st_geometry(GLADxINPEdif_cb[[i]]) <- "geometry"
    
  }
}

GLADxINPEdif_cb <- do.call(rbind, GLADxINPEdif_cb)
GLADxINPEdif_cb$id <- subtiles_017012$id

GLADxINPEdif_cb %>%
  filter(id == 69) %>%
  mapview()

GLADxINPEdif_cb %>%
  st_make_valid() %>% 
  st_as_sf() %>% 
  mutate("area" = st_area(.)) -> GLADxINPEdif_cb

GLADxINPEdif_cb |>
  arrange(desc(area)) |>
  slice_head(n = 5)

# +----------+
# RADD vs INPE systems ####
# +----------+

RADDxINPEdif_c <- list()
RADDxINPEdif_cc <- list()
RADDxINPEdif_ccc <- c()

for (i in 1:100) {
  RADDxINPEdif_c[[i]] <- st_crop(RADDxINPEdif, subtiles_017012$x[i])
  RADDxINPEdif_cc[[i]] <- st_as_sf(st_union(RADDxINPEdif_c[[i]]))
  RADDxINPEdif_ccc[i] <- length(st_geometry(RADDxINPEdif_cc[[i]]))
}

RADDxINPEdif_cb <- list()

for (i in 1:100) {
  if (RADDxINPEdif_ccc[i] == 1) {
    
    RADDxINPEdif_cb[[i]] <- RADDxINPEdif_cc[[i]]
    st_geometry(RADDxINPEdif_cb[[i]]) <- "geometry"
    
  } else {
    
    RADDxINPEdif_cb[[i]] <- st_sf(st_centroid(subtiles_017012$x[i]))
    st_geometry(RADDxINPEdif_cb[[i]]) <- "geometry"
    
  }
}

RADDxINPEdif_cb <- do.call(rbind, RADDxINPEdif_cb)
RADDxINPEdif_cb$id <- subtiles_017012$id

RADDxINPEdif_cb %>%
  filter(id == 69) %>%
  mapview()

RADDxINPEdif_cb %>%
  st_make_valid() %>% 
  st_as_sf() %>% 
  mutate("area" = st_area(.)) -> RADDxINPEdif_cb

RADDxINPEdif_cb |>
  arrange(desc(area)) |>
  slice_head(n = 5)

PRODESxDETER_cb$area_GLAD <- GLADxINPEdif_cb$area
PRODESxDETER_cb$area_RADD <- RADDxINPEdif_cb$area
PRODESxDETER_cb$area_BOTH <- RADDxINPEdif_cb$area + GLADxINPEdif_cb$area
PRODESxDETER_cb$area_DIF <- PRODESxDETER_cb$area_BOTH - PRODESxDETER_cb$area
PRODESxDETER_cb$area_GLADdifF <- PRODESxDETER_cb$area_GLAD - PRODESxDETER_cb$area
PRODESxDETER_cb$area_RADDdifF <- PRODESxDETER_cb$area_RADD - PRODESxDETER_cb$area
PRODESxDETER_cb$area_total <- RADDxINPEdif_cb$area + GLADxINPEdif_cb$area + PRODESxDETER_cb$area

PRODESxDETER_cb |>
  arrange(desc(area_DIF)) |>
  slice_head(n = 3) 

PRODESxDETER_cb |>
  arrange(desc(area_GLADdifF)) |>
  slice_head(n = 3)

PRODESxDETER_cb |>
  arrange(desc(area_RADDdifF), desc(area_DIF)) |>
  slice_head(n = 3)

PRODESxDETER_cb |>
  arrange(desc(area_total), desc(area)) |>
  slice_tail(n = 3) 


mapview(subtiles_017012, color = "red", alpha.regions = 0, legend = FALSE) +
  #mapview(PRODES_017anterior, col.regions = "white") +
  #mapview(DETER_017anterior, col.regions = "yellow") +
  #mapview(GLAD_017anterior, col.regions = "purple") +
  mapview(PRODES_017_20_24, col.regions = "grey") +
  mapview(DETER_017_20_24, col.regions = "gold") +
  mapview(GLAD_017_20_24, col.regions = "pink") +
  mapview(RADD_017_20_24, col.regions = "orange") +
  mapview(GLADxINPEdif_cb, col.regions = "red") +
  mapview(RADDxINPEdif_cb, col.regions = "brown") +
  mapview(PRODESxDETER_cb, col.regions = "grey50") +
  mapview(no_forest_017012, col.regions = "cyan") +
  mapview(hydrography_017012, col.regions = "blue") 

