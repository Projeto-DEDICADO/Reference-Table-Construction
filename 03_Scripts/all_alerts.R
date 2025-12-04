# setwd("/home/jovyan/dedicado_Amostras/03_Scripts")

# bbox_DETER <- st_as_sfc(st_bbox(DETER))
# mapview(bbox_DETER)

library(sf)
library(terra)
library(mapview)
library(tidyterra)
library(tidyverse)

col_year <- c("white", "yellow", "gold", "orange", "#ff4b33", "red", "darkred")
level_year <- c("Before2020", "2020", "2021", "2022", "2023", "2024", "2025")
label_year <- c("Before2020", "2020", "2021", "2022", "2023", "2024", "2025")

deter_grid <- st_read("/home/jovyan/dedicado_Amostras/02_Data/deter_gird/deter_grid.shp")
crs_deter <- st_crs(deter_grid)
unique(st_is_empty(deter_grid))

#### RADD ####
RADD <- read_sf("~/dedicado_Amostras/01_Pre_processing/GLAD_RADD/05_outputs/RADD/final_RADD.shp")
RADD <- st_transform(RADD, crs_deter) |> st_cast("POLYGON")

st_write(RADD, "RADD.shp")

#### GLAD ####
GLAD <- read_sf("~/dedicado_Amostras/01_Pre_processing/GLAD_RADD/05_outputs/GLAD/final_GLAD.shp")
GLAD <- st_transform(GLAD, crs_deter)

GLAD$year[GLAD$year == 1]  <- "Before 2020"
GLAD$year[GLAD$year == 20] <- "2020"
GLAD$year[GLAD$year == 21] <- "2021"
GLAD$year[GLAD$year == 22] <- "2022"
GLAD$year[GLAD$year == 23] <- "2023"
GLAD$year[GLAD$year == 24] <- "2024"

st_write(GLAD, "GLAD.shp")

#### DETER ####
DETER <- read_sf("~/dedicado_Amostras/01_Pre_processing/PRODES_DETER/03_outputs/DETER.shp")
DETER <- st_transform(DETER, crs_deter) |> st_make_valid() |> st_cast("POLYGON")

write_sf(DETER, "DETER.shp")

#### PRODES ####
PRODES <- read_sf("~/dedicado_Amostras/01_Pre_processing/PRODES_DETER/03_outputs/PRODES.shp")
PRODES <- st_transform(PRODES, crs_deter) |> st_cast("POLYGON")

st_write(PRODES, "PRODES.shp")

#### MapBiomas ####
MapBiomas <- read_sf("~/dedicado_Amostras/01_Pre_processing/MapBiomas/dashboard_alerts-shapefile.shp")
MapBiomas <- st_transform(MapBiomas, crs_deter) |> st_cast("POLYGON")
names(MapBiomas)[7] <- "year"
MapBiomas$year[MapBiomas$year == 2019]  <- "Before 2020"

st_write(MapBiomas, "MapBiomas.shp")

#### TropiSCO ####
TropiSCO <- read_sf("~/dedicado_Amostras/01_Pre_processing/TropiSCO/output/tropisco_year.gpkg")
TropiSCO <- st_transform(Tropisco, crs_deter) |> st_cast("POLYGON")

st_write(TropiSCO, "TropiSCO.shp")

#### SAD ####
SAD <- read_sf("~/dedicado_Amostras/01_Pre_processing/SAD/SAD_Alerts.shp")
SAD <- st_transform(SAD, crs_deter) |> st_cast("POLYGON")
names(SAD)[3] <- "year"

st_write(SAD, "SAD.shp")

#### BDC and No Forest ####

BDC_tiles_L <- st_read("~/dedicado_Amostras/02_Data/BDC_LG/BDC_LG_V2.shp")
BDC_tiles_L <- st_transform(BDC_tiles_L, crs_deter)
no_forest <- st_read("~/dedicado_Amostras/02_Data/no_forest/accumulated_deforestation_2000_nf_biome.shp")

#### Load Alerts ####

RADD <- read_sf("RADD.shp")
GLAD <- read_sf("GLAD.shp")
DETER <- read_sf("DETER.shp")
PRODES <- read_sf("PRODES.shp")
MapBiomas <- read_sf("MapBiomas.shp")
TropiSCO <- read_sf("TropiSCO.shp")
SAD <- read_sf("SAD.shp")

#### Loop for ####
tiles_table <- tibble()

for (tile_id in deter_grid$id) {
  print(tile_id)

  # tile_id <- 'C61L49'
  print(system.time{
  deter_grid_tile <- deter_grid %>% filter(id==tile_id)

  RADD_tile      <- st_intersection(deter_grid_tile, RADD)
  GLAD_tile      <- st_intersection(deter_grid_tile, GLAD)
  DETER_tile     <- st_intersection(deter_grid_tile, DETER)
  PRODES_tile    <- st_intersection(deter_grid_tile, PRODES)
  MapBiomas_tile <- st_intersection(deter_grid_tile, MapBiomas)

  no_forest_tile <- st_intersection(deter_grid_tile, no_forest)

  # Intersection and Difference ####
  # +----------+
  # unique(PRODES_tile$year)
  # unique(DETER_tile$year)
  # unique(GLAD_tile$year)
  # unique(RADD_tile$year)
  # # unique(tropisco_tile$year)
  # unique(MapBiomas_tile$year)

  tiles_table_line <- tibble(
    # "BDC_LG" = st_intersection(BDC_tiles_L, deter_grid_tile)[[1]],
    # "DETER_grd" = st_intersection(BDC_tiles_L, deter_grid_tile)[[2]],
    "area_DETER" = sum(st_area(filter(DETER_tile, year >= 2020 & year <= 2024))),
    # "area_PRODES" = sum(st_area(filter(PRODES_tile, year >= 2020 & year <= 2024))),
    # "area_MapBiomas" = sum(st_area(filter(MapBiomas_tile, year >= 2020 & year <= 2024))),
    # "area_GLAD" = sum(st_area(filter(GLAD_tile, year >= 2020 & year <= 2024))),
    # "area_RADD" = sum(st_area(filter(RADD_tile, year >= 2020 & year <= 2024))),
    # "area_TropiSCO" = sum(st_area(filter(tropisco_tile, year >= 2020 & year <= 2024))),

    # "area_outros" = sum(st_area(st_union(rbind(
    #   filter(GLAD_tile["year"], year >= 2020 & year <= 2024),
    #   filter(RADD_tile["year"], year >= 2020 & year <= 2024)
    #   # filter(tropisco_tile["year"], year >= 2020 & year <= 2024)
    #   )))),
    # 
    # "area_SAR" = sum(st_area(st_union(rbind(
    #   filter(RADD_tile["year"], year >= 2020 & year <= 2024)
    #   # filter(tropisco_tile["year"], year >= 2020 & year <= 2024)
    #   )))),

    # "area_optico" = sum(st_area(st_union(rbind(
    #   filter(DETER_tile["year"], year >= 2020 & year <= 2024),
    #   filter(GLAD_tile["year"], year >= 2020 & year <= 2024))))),
# 
#     "area_Total" = sum(st_area(st_union(rbind(
#       filter(DETER_tile["year"], year >= 2020 & year <= 2024)
#       # filter(PRODES_tile["year"], year >= 2020 & year <= 2024),
#       # filter(MapBiomas_tile["year"], year >= 2020 & year <= 2024),
#       # filter(GLAD_tile["year"], year >= 2020 & year <= 2024),
#       # filter(RADD_tile["year"], year >= 2020 & year <= 2024),
#       # filter(tropisco_tile["year"], year >= 2020 & year <= 2024)
#       )))),

    # "area_intersec" = sum(st_area(st_intersection(st_union(filter(DETER_tile["year"], year >= 2020 & year <= 2024)),
    #                                               st_union(rbind(filter(GLAD_tile["year"], year >= 2020 & year <= 2024),
    #                                                              filter(RADD_tile["year"], year >= 2020 & year <= 2024)
    #                                                              # filter(tropisco_tile["year"], year >= 2020 & year <= 2024)
    #                                                              ))))),
    # 
    # "area_dif" = sum(st_area(st_difference(st_union(DETER_tile),
    #                                        st_union(rbind(filter(GLAD_tile["year"], year >= 2020 & year <= 2024),
    #                                                       filter(RADD_tile["year"], year >= 2020 & year <= 2024)
    #                                                       # filter(tropisco_tile["year"], year >= 2020 & year <= 2024)
    #                                                       ))))),
    # 
    # "area_difSAR" = sum(st_area(st_difference(st_union(DETER_tile),
    #                                           st_union(rbind(filter(RADD_tile["year"], year >= 2020 & year <= 2024)
    #                                                          # filter(tropisco_tile["year"], year >= 2020 & year <= 2024)
    #                                                          )) ))),

    # "area_<2020" = sum(st_area(filter(DETER_tile, year <= 2019))),
    "area_2020" = sum(st_area(filter(DETER_tile, year == 2020))),
    "area_2021" = sum(st_area(filter(DETER_tile, year == 2021))),
    "area_2022" = sum(st_area(filter(DETER_tile, year == 2022))),
    "area_2023" = sum(st_area(filter(DETER_tile, year == 2023))),
    "area_2024" = sum(st_area(filter(DETER_tile, year == 2024))),

    "area_1CzQ" = sum(st_area(filter(DETER_tile, CLASSNAME == "CICATRIZ_DE_QUEIMADA"))),
    "area_2CsD" = sum(st_area(filter(DETER_tile, CLASSNAME == "CS_DESORDENADO"))),
    "area_3CsG" = sum(st_area(filter(DETER_tile, CLASSNAME == "CS_GEOMETRICO"))),
    "area_4Deg" = sum(st_area(filter(DETER_tile, CLASSNAME == "DEGRADACAO"))),
    "area_5CrS" = sum(st_area(filter(DETER_tile, CLASSNAME == "DESMATAMENTO_CR"))),
    "area_6CrV" = sum(st_area(filter(DETER_tile, CLASSNAME == "DESMATAMENTO_VEG"))),
    "area_7Min" = sum(st_area(filter(DETER_tile, CLASSNAME == "MINERACAO")))

    # "area_PRes" = sum(st_area(filter(PRODES_tile, sub_class == "reservatorio"))),
    # "area_PInu" = sum(st_area(filter(PRODES_tile, sub_class == "floresta inundada"))),
    # "area_PDPr" = sum(st_area(filter(PRODES_tile, sub_class == "desmatamento por degradação progressiva"))),
    # "area_PCrS" = sum(st_area(filter(PRODES_tile, sub_class == "corte raso com solo exposto"))),
    # "area_PCrV" = sum(st_area(filter(PRODES_tile, sub_class == "corte raso com vegetação"))),
    # "area_PMin" = sum(st_area(filter(PRODES_tile, sub_class == "mineração"))),
    # 
    # "area_BAgr" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "agriculture"))),
    # "area_BRes" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "reservoir_or_dam"))),
    # "area_BOut" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "others"))),
    # "area_BEne" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "renewable_energy_project"))),
    # "area_BAqu" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "aquaculture"))),
    # "area_BRua" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "roads"))),
    # "area_BUrb" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "urban_expansion"))),
    # "area_BNat" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "natural_cause"))),
    # "area_BIMi" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "ilegal_mining"))),
    # "area_BMin" = sum(st_area(filter(MapBiomas_tile, VPRESSAO == "mining"))),

    # "area_nao_floresta" = sum(st_area(no_forest_tile))
    )})

  tiles_table <- rbind(tiles_table, tiles_table_line)
  write_csv(tiles_tibble, "tabela.csv")
  # 
  # # tiles_table
  # # names(tiles_table)
  # # unique(PRODES$sub_class)
}


