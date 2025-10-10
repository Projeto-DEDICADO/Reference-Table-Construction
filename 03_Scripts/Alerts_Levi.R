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


# +-----+
# RADD Alerts ####
# +-----+  

# +-----+
# tile S 017012 ####
# +-----+  

# Define o diretório base do projeto
base_path <- "~/dedicado_Amostras"
scripts <- "03_Scripts"
pre_processing <- "01_Pre_processing/final_data"

# Carrega a função definida em outro arquivo
source(file.path(base_path, scripts, "carregar_RADD.R"))

# Agora você pode usar normalmente:
RADD_Alert_017 <- carregar_RADD(file.path(base_path, pre_processing, "RADD.zip"), tipo = "Alert")


file.path(base_path, scripts, "carregar_RADD.R")RADD_Alert_017NA <- RADD_Alert_017
RADD_Alert_017NA[RADD_Alert_017NA[[1]]==0] <- NA # no alert
RADD_Alert_017NA[RADD_Alert_017NA[[1]]==2] <- NA # low confidence
RADD_Alert_017NA[RADD_Alert_017NA[[1]]==3] <- 1  # high confidence
unique(values(RADD_Alert_017NA))

# Date of the alerts YYdoy
r_date  <- carregar_RADD("~/dedicado_Amostras/Data_pre_processing/RADD.zip", tipo = "Date")
unique(values(RADD_Date_017)) #  NA, 0=noDate, 24227, 21278 ... (605 dates)

RADD_Date_017NA <- RADD_Date_017
RADD_Date_017NA[RADD_Date_017NA[[1]]== 0] <- NA

# combine date and high confidence alerts
RADD_Date_017c <- RADD_Alert_017NA*RADD_Date_017NA
names(RADD_Date_017c)[1] <- "YearDoyHiConf"

# define variable year
RADD_Date_017c$year <- NA
RADD_Date_017c$year[RADD_Date_017c$YearDoyHiConf >19999 & RADD_Date_017c$YearDoyHiConf <20999] <- 2020
RADD_Date_017c$year[RADD_Date_017c$YearDoyHiConf >20999 & RADD_Date_017c$YearDoyHiConf <21999]  <- 2021
RADD_Date_017c$year[RADD_Date_017c$YearDoyHiConf >21999 & RADD_Date_017c$YearDoyHiConf <22999]  <- 2022
RADD_Date_017c$year[RADD_Date_017c$YearDoyHiConf >22999 & RADD_Date_017c$YearDoyHiConf <23999]  <- 2023
RADD_Date_017c$year[RADD_Date_017c$YearDoyHiConf >23999 & RADD_Date_017c$YearDoyHiConf <24999]  <- 2024
RADD_Date_017c$year[RADD_Date_017c$YearDoyHiConf >24999 & RADD_Date_017c$YearDoyHiConf <25999]  <- 2025

# convert in vector
RADD_017 <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Date_017c[[2]]), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
RADD_017 <- st_make_valid(RADD_017)

RADD_017$year <- as.integer(RADD_017$year) 

# define year as atribute class
RADD_017$yearclass <- NA
RADD_017$yearclass[RADD_017$year ==2020] <- "2020"
RADD_017$yearclass[RADD_017$year ==2021] <- "2021"
RADD_017$yearclass[RADD_017$year ==2022] <- "2022"
RADD_017$yearclass[RADD_017$year ==2023] <- "2023"
RADD_017$yearclass[RADD_017$year ==2024] <- "2024"
RADD_017$yearclass[RADD_017$year ==2025] <- "2025"

# reproject 
RADD_017 <- st_transform(RADD_017, st_crs(BDC_tiles_S_ALB))

mapview(RADD_017, zcol = "yearclass") +
  mapview(subtiles_017012, alpha.regions = 0, alpha = 1, color = "red", legend = FALSE)

RADD_017 |>
  st_drop_geometry() |>
  group_by(yearclass) |>
  summarise(frequency = n())

# +-----+
# GLAD ####
# +-----+  

# +-----+
# 017012 ####
# +-----+ 

# Carrega a função definida em outro arquivo
source(file.path(base_path, scripts, "carregar_GLAD.R"))

# read the GLAD detections
GLAD_years_017  <- carregar_GLAD(file.path(base_path, pre_processing, "GLAD.zip"))
unique(values(GLAD_years_017))

GLAD_years_017NA <- GLAD_years_017
GLAD_years_017NA[GLAD_years_017NA[[1]] <= 19] <- 1 # before 2019

# convert to vector
GLAD_017 <- stars:::st_as_sf.stars(stars::st_as_stars(GLAD_years_017NA), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
GLAD_017 <- st_make_valid(GLAD_017)

names(GLAD_017)[1] <- "year"

# create a atribute class to year
GLAD_017$yearclass <- GLAD_017$year 
GLAD_017$yearclass[GLAD_017$year ==1] <- "Before2020"
GLAD_017$yearclass[GLAD_017$year ==20] <- "2020"
GLAD_017$yearclass[GLAD_017$year ==21] <- "2021"
GLAD_017$yearclass[GLAD_017$year ==22] <- "2022"
GLAD_017$yearclass[GLAD_017$year ==23] <- "2023"
GLAD_017$yearclass[GLAD_017$year ==24] <- "2024"
GLAD_017$yearclass[GLAD_017$year ==25] <- "2025"

GLAD_017 <- st_transform(GLAD_017, st_crs(BDC_tiles_S_ALB))

mapview(GLAD_017, zcol = "yearclass") +
  mapview(subtiles_017012, alpha.regions = 0, alpha = 1, color = "black", legend = FALSE) +
  mapview(no_forest_017012, alpha.regions = 0.5, col.regions = "green") +
  mapview(hydrography_017012, alpha.regions = 0, alpha = 1, color = "blue") +
  mapview(BDC_tiles_S_ALB, alpha.regions = 0, alpha = 1, color = "white", legend = FALSE)

GLAD_017 |>
  st_drop_geometry() |>
  group_by(yearclass) |>
  summarise(frequency = n())

# +-----+
# DETER ####
# +-----+  

# read the DETER vector for all ALB
DETER <- read_sf("~/dados/Alertas/DETER/deter-amz-public-2025set22/deter-amz-deter-public.shp")
DETER <- st_transform(DETER, st_crs(BDC_tiles_S_ALB))
DETER$year <- as.integer(year(DETER$VIEW_DATE))

DETER$yearclass <- DETER$year
DETER$yearclass[DETER$year <=2019] <- "Before2020"
DETER$yearclass[DETER$year ==2020] <- "2020"
DETER$yearclass[DETER$year ==2021] <- "2021"
DETER$yearclass[DETER$year ==2022] <- "2022"
DETER$yearclass[DETER$year ==2023] <- "2023"
DETER$yearclass[DETER$year ==2024] <- "2024"
DETER$yearclass[DETER$year ==2025] <- "2025"

#write_sf(DETER, "~/dados/Alertas/DETER/DETER.shp")
DETER <- read_sf("~/dados/Alertas/DETER/DETER.shp")

# +-----+
# 017012 ####
# +-----+ 

DETER_017 <- st_crop(DETER, st_bbox(subtiles_017012))

mapview(DETER_017, zcol = "yearclass") +
  mapview(subtiles_017012, alpha.regions = 0, alpha = 1, color = "red", legend = FALSE) 

DETER_017 |>
  st_drop_geometry() |>
  group_by(CLASSNAME) |>
  summarise(frequency = n())

DETER_017 |>
  st_drop_geometry() |>
  group_by(yearclass) |>
  summarise(frequency = n())

# +-----+
# PRODES ####
# +-----+

PRODES <- read_sf("~/dados/Alertas/prodes/yearly_deforestation.shp")
PRODES <- st_transform(PRODES, st_crs(BDC_tiles_S_ALB))

PRODES$yearclass <- PRODES$year
PRODES$yearclass[PRODES$year <=2019] <- "Before2020"
PRODES$yearclass[PRODES$year ==2020] <- "2020"
PRODES$yearclass[PRODES$year ==2021] <- "2021"
PRODES$yearclass[PRODES$year ==2022] <- "2022"
PRODES$yearclass[PRODES$year ==2023] <- "2023"
PRODES$yearclass[PRODES$year ==2024] <- "2024"
PRODES$yearclass[PRODES$year ==2025] <- "2025"

write_sf(PRODES, "~/dados/Alertas/prodes/PRODES.shp")
#PRODES <- read_sf("~/dados/Alertas/prodes/PRODES.shp")

# +-----+
# 017012 ####
# +-----+ 

# crop to the tile
PRODES_017 <- st_crop(PRODES, st_bbox(subtiles_017012))

mapview(PRODES_017, zcol = "yearclass") +
  mapview(subtiles_017012, alpha.regions = 0, alpha = 1, color = "red", legend = FALSE)

PRODES_017 |>
  st_drop_geometry() |>
  group_by(sub_class) |>
  summarise(frequency = n())

PRODES_017 |>
  st_drop_geometry() |>
  group_by(yearclass) |>
  summarise(frequency = n())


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
  mapview(no_forest_017012, alpha.regions = 0.5, col.regions = "green") +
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
  mapview(PRODESxDETER)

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

