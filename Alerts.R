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
# clrs <- sf.colors

# +-----+
# RADD ####
# +-----+  

RADD_Alert_018 <- rast("~/dados/Alertas/RADD/Elemento_-_1_RADDAlert.Alert.tif")
unique(values(RADD_Alert_018)) # NA=NA, 0=noAlert, 2=LowConfidence 3=HighConfidence

RADD_Alert_018NA <- RADD_Alert_018
RADD_Alert_018NA[RADD_Alert_018NA$`Elemento_-_1_RADDAlert.Alert`==0] <- NA
RADD_Alert_018NA[RADD_Alert_018NA$`Elemento_-_1_RADDAlert.Alert`==2] <- NA
#RADD_Alert_018NA[!is.na(RADD_Alert_018NA$`Elemento_-_1_RADDAlert.Alert`)] <- 1
polygons_RADD_Alert_018 <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Alert_018NA), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
polygons_RADD_Alert_018 <- st_make_valid(polygons_RADD_Alert_018)

names(polygons_RADD_Alert_018)[1] <- "highConf"
polygons_RADD_Alert_018 <- st_transform(polygons_RADD_Alert_018, st_crs(BDC_tiles_S_ALB))
write_sf(polygons_RADD_Alert_018, "polygons_RADD_Alert_018.shp")

RADD_Alert_018NA2 <- RADD_Alert_018
RADD_Alert_018NA2[RADD_Alert_018NA2$`Elemento_-_1_RADDAlert.Alert`==0] <- NA
RADD_Alert_018NA2[!is.na(RADD_Alert_018NA2$`Elemento_-_1_RADDAlert.Alert`)] <- 1
polygons_RADD_Alert_018b <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Alert_018NA2), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
polygons_RADD_Alert_018b <- st_make_valid(polygons_RADD_Alert_018b)

names(polygons_RADD_Alert_018b)[1] <- "bothConf"
polygons_RADD_Alert_018b <- st_transform(polygons_RADD_Alert_018b, st_crs(BDC_tiles_S_ALB))
write_sf(polygons_RADD_Alert_018b, "polygons_RADD_Alert_018b.shp")

mapview(polygons_RADD_Alert_018) +
  mapview(polygons_RADD_Alert_018b, col.regions = "yellow") +
  mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_018011, alpha.regions = 0, alpha = 1, color = "black") +
  mapview(subgrid20BDC_018011, alpha.regions = 0, alpha = 1, color = "orange")

RADD_Alert_poly_p14 <- st_crop(polygons_RADD_Alert_018, subgrid10BDC_p14)
RADD_Alertb_poly_p14 <- st_crop(polygons_RADD_Alert_018b, subgrid10BDC_p14)

mapview(RADD_Alert_poly_p14, col.regions = "yellow") +
  mapview(RADD_Alertb_poly_p14, alpha.regions = 0, alpha = 1, color = "red")

RADD_Date_018 <- rast("~/dados/Alertas/RADD/Elemento_-_1_RADDAlert.Date.tif")
unique(values(RADD_Date_018)) #  NA, 0=noDate, 24227, 21278 ... (605 dates)
mapview(RADD_Date_018)

RADD_Date_018NA <- RADD_Date_018
RADD_Date_018NA[RADD_Date_018NA$`Elemento_-_1_RADDAlert.Date`== 0] <- NA
polygons_RADD_Date_018 <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Date_018NA), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
polygons_RADD_Date_018 <- st_make_valid(polygons_RADD_Date_018)

RADD_Alert_018NA[RADD_Alert_018NA$`Elemento_-_1_RADDAlert.Alert`==3] <- 1
RADD_Date_018NAhighConf <- RADD_Alert_018NA*RADD_Date_018NA
names(RADD_Date_018NAhighConf)[1] <- "yearHiConf"

global(RADD_Date_018NA, fun="notNA")
global(RADD_Alert_018NA, fun="notNA")
global(RADD_Date_018NAhighConf, fun="notNA")

RADD_Date_018highConf <- RADD_Date_018NAhighConf
RADD_Date_018highConf$yearclass <- NA
RADD_Date_018highConf$yearclass[RADD_Date_018NAhighConf$yearHiConf >19999 & RADD_Date_018NAhighConf$yearHiConf <20999] <- 2020
RADD_Date_018highConf$yearclass[RADD_Date_018NAhighConf$yearHiConf >20999 & RADD_Date_018NAhighConf$yearHiConf <21999]  <- 2021
RADD_Date_018highConf$yearclass[RADD_Date_018NAhighConf$yearHiConf >21999 & RADD_Date_018NAhighConf$yearHiConf <22999]  <- 2022
RADD_Date_018highConf$yearclass[RADD_Date_018NAhighConf$yearHiConf >22999 & RADD_Date_018NAhighConf$yearHiConf <23999]  <- 2023
RADD_Date_018highConf$yearclass[RADD_Date_018NAhighConf$yearHiConf >23999 & RADD_Date_018NAhighConf$yearHiConf <24999]  <- 2024
RADD_Date_018highConf$yearclass[RADD_Date_018NAhighConf$yearHiConf >24999 & RADD_Date_018NAhighConf$yearHiConf <25999]  <- 2025

polygons_RADD_DateHigh_018 <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Date_018highConf[[2]]), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
polygons_RADD_DateHigh_018 <- st_make_valid(polygons_RADD_DateHigh_018)

polygons_RADD_DateHigh_018$yearclass
polygons_RADD_DateHigh_018$yearclass[polygons_RADD_DateHigh_018$year ==2020] <- "2020"
polygons_RADD_DateHigh_018$yearclass[polygons_RADD_DateHigh_018$year ==2021] <- "2021"
polygons_RADD_DateHigh_018$yearclass[polygons_RADD_DateHigh_018$year ==2022] <- "2022"
polygons_RADD_DateHigh_018$yearclass[polygons_RADD_DateHigh_018$year ==2023] <- "2023"
polygons_RADD_DateHigh_018$yearclass[polygons_RADD_DateHigh_018$year ==2024] <- "2024"
polygons_RADD_DateHigh_018$yearclass[polygons_RADD_DateHigh_018$year ==2025] <- "2025"

polygons_RADD_DateHigh_018 <- st_transform(polygons_RADD_DateHigh_018, st_crs(BDC_tiles_S_ALB))

polygons_RADD_p14 <- st_crop(polygons_RADD_DateHigh_018, st_bbox(subgrid10BDC_p14))

RADD_018 <- st_crop(polygons_RADD_DateHigh_018, st_bbox(subgrid10BDC_018011))

mapview(RADD_018, zcol = "yearclass") +
  mapview(subgrid10BDC_018011, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "orange", legend = FALSE) 

# +-----+
# 017 ####
# +-----+  
RADD_Alert_017 <- rast("~/dados/Alertas/RADD/RADDAlert_017012.tif")
RADD_Alert_017NA <- RADD_Alert_017
RADD_Alert_017NA[RADD_Alert_017NA[[1]]==0] <- NA
RADD_Alert_017NA[RADD_Alert_017NA[[1]]==2] <- NA
#RADD_Alert_017NA[!is.na(RADD_Alert_017NA$`Elemento_-_1_RADDAlert.Alert`)] <- 1
polygons_RADD_Alert_017 <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Alert_017NA), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
polygons_RADD_Alert_017 <- st_make_valid(polygons_RADD_Alert_017)

names(polygons_RADD_Alert_017)[1] <- "highConf"
polygons_RADD_Alert_017 <- st_transform(polygons_RADD_Alert_017, st_crs(BDC_tiles_S_ALB))
write_sf(polygons_RADD_Alert_017, "polygons_RADD_Alert_017.shp")

RADD_Alert_017NA2 <- RADD_Alert_017
RADD_Alert_017NA2[RADD_Alert_017NA2[[1]]==0] <- NA
RADD_Alert_017NA2[!is.na(RADD_Alert_017NA2[[1]])] <- 1
polygons_RADD_Alert_017b <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Alert_017NA2), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
polygons_RADD_Alert_017b <- st_make_valid(polygons_RADD_Alert_017b)

names(polygons_RADD_Alert_017b)[1] <- "bothConf"
polygons_RADD_Alert_017b <- st_transform(polygons_RADD_Alert_017b, st_crs(BDC_tiles_S_ALB))
write_sf(polygons_RADD_Alert_017b, "polygons_RADD_Alert_017b.shp")

mapview(polygons_RADD_Alert_017) +
  mapview(polygons_RADD_Alert_017b, col.regions = "yellow") +
  mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_017012, alpha.regions = 0, alpha = 1, color = "black") +
  mapview(subgrid10BDC_017012, alpha.regions = 0, alpha = 1, color = "orange")

RADD_Date_017 <- rast("~/dados/Alertas/RADD/RADDAlert_Date_017012.tif")
unique(values(RADD_Date_017)) #  NA, 0=noDate, 24227, 21278 ... (605 dates)
mapview(RADD_Date_017)

RADD_Date_017NA <- RADD_Date_017
RADD_Date_017NA[RADD_Date_017NA[[1]]== 0] <- NA
polygons_RADD_Date_017 <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Date_017NA), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
polygons_RADD_Date_017 <- st_make_valid(polygons_RADD_Date_017)

RADD_Alert_017NA[RADD_Alert_017NA[[1]]==3] <- 1
RADD_Date_017NAhighConf <- RADD_Alert_017NA*RADD_Date_017NA
names(RADD_Date_017NAhighConf)[1] <- "yearHiConf"

global(RADD_Date_017NA, fun="notNA")
global(RADD_Alert_017NA, fun="notNA")
global(RADD_Date_017NAhighConf, fun="notNA")

RADD_Date_017highConf <- RADD_Date_017NAhighConf
RADD_Date_017highConf$yearclass <- NA
RADD_Date_017highConf$yearclass[RADD_Date_017NAhighConf$yearHiConf >19999 & RADD_Date_017NAhighConf$yearHiConf <20999] <- 2020
RADD_Date_017highConf$yearclass[RADD_Date_017NAhighConf$yearHiConf >20999 & RADD_Date_017NAhighConf$yearHiConf <21999]  <- 2021
RADD_Date_017highConf$yearclass[RADD_Date_017NAhighConf$yearHiConf >21999 & RADD_Date_017NAhighConf$yearHiConf <22999]  <- 2022
RADD_Date_017highConf$yearclass[RADD_Date_017NAhighConf$yearHiConf >22999 & RADD_Date_017NAhighConf$yearHiConf <23999]  <- 2023
RADD_Date_017highConf$yearclass[RADD_Date_017NAhighConf$yearHiConf >23999 & RADD_Date_017NAhighConf$yearHiConf <24999]  <- 2024
RADD_Date_017highConf$yearclass[RADD_Date_017NAhighConf$yearHiConf >24999 & RADD_Date_017NAhighConf$yearHiConf <25999]  <- 2025

polygons_RADD_DateHigh_017 <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Date_017highConf[[2]]), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
polygons_RADD_DateHigh_017 <- st_make_valid(polygons_RADD_DateHigh_017)

polygons_RADD_DateHigh_017$year <- as.integer(polygons_RADD_DateHigh_017$yearclass) 

polygons_RADD_DateHigh_017$yearclass
polygons_RADD_DateHigh_017$yearclass[polygons_RADD_DateHigh_017$year ==2020] <- "2020"
polygons_RADD_DateHigh_017$yearclass[polygons_RADD_DateHigh_017$year ==2021] <- "2021"
polygons_RADD_DateHigh_017$yearclass[polygons_RADD_DateHigh_017$year ==2022] <- "2022"
polygons_RADD_DateHigh_017$yearclass[polygons_RADD_DateHigh_017$year ==2023] <- "2023"
polygons_RADD_DateHigh_017$yearclass[polygons_RADD_DateHigh_017$year ==2024] <- "2024"
polygons_RADD_DateHigh_017$yearclass[polygons_RADD_DateHigh_017$year ==2025] <- "2025"

polygons_RADD_DateHigh_017 <- st_transform(polygons_RADD_DateHigh_017, st_crs(BDC_tiles_S_ALB))

#polygons_RADD_p14 <- st_crop(polygons_RADD_DateHigh_017, st_bbox(subgrid10BDC_p14))

RADD_017 <- st_crop(polygons_RADD_DateHigh_017, st_bbox(subgrid10BDC_017012))

mapview(RADD_017, zcol = "yearclass") +
  mapview(subgrid10BDC_017012, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "orange", legend = FALSE) 

# +-----+
# GLAD ####
# +-----+  

# +-----+
# 018011 ####
# +-----+  
GLAD_years_018 <- rast("~/dados/Alertas/GLAD_L/GLAD_lossyear_018011.tif")
unique(values(GLAD_years_018))

GLAD_years_018NA <- GLAD_years_subgrid10BDC
GLAD_years_018NA[GLAD_years_018NA[[1]] <= 19] <- 1
GLAD_018 <- stars:::st_as_sf.stars(stars::st_as_stars(GLAD_years_018NA), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
GLAD_018 <- st_make_valid(GLAD_018)

names(GLAD_018)[1] <- "year"

GLAD_018$yearclass <- GLAD_018$year 
GLAD_018$yearclass[GLAD_018$year ==1] <- "Before2020"
GLAD_018$yearclass[GLAD_018$year ==20] <- "2020"
GLAD_018$yearclass[GLAD_018$year ==21] <- "2021"
GLAD_018$yearclass[GLAD_018$year ==22] <- "2022"
GLAD_018$yearclass[GLAD_018$year ==23] <- "2023"
GLAD_018$yearclass[GLAD_018$year ==24] <- "2024"
GLAD_018$yearclass[GLAD_018$year ==25] <- "2025"

mapview(GLAD_018, zcol = "yearclass") +
  mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_018011, alpha.regions = 0, alpha = 1, color = "black") +
  #mapview(subgrid20BDC_018011, alpha.regions = 0, alpha = 1, color = "orange") +
  mapview(no_forest_018011, alpha.regions = 0.5, col.regions = "green") +
  mapview(BDC_tiles_S_ALB, alpha.regions = 0, alpha = 1, color = "white")

GLAD_018 <- st_transform(GLAD_018, st_crs(BDC_tiles_S_ALB))
GLAD_p14 <- st_crop(GLAD_018, st_bbox(subgrid10BDC_p14))

mapview(GLAD_018, zcol = "yearclass") +
  mapview(subgrid10BDC_018011, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_p14, alpha.regions = 1, alpha = 1, color = "orange", legend = FALSE) 

# +-----+
# 017012 ####
# +-----+  
GLAD_years_017 <- rast("~/dados/Alertas/GLAD_L/GLAD_lossyear_017012.tif")
unique(values(GLAD_years_017))

GLAD_years_017NA <- GLAD_years_017
GLAD_years_017NA[GLAD_years_017NA[[1]] <= 19] <- 1
GLAD_017 <- stars:::st_as_sf.stars(stars::st_as_stars(GLAD_years_017NA), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
GLAD_017 <- st_make_valid(GLAD_017)

names(GLAD_017)[1] <- "year"

GLAD_017$yearclass <- GLAD_017$year 
GLAD_017$yearclass[GLAD_017$year ==1] <- "Before2020"
GLAD_017$yearclass[GLAD_017$year ==20] <- "2020"
GLAD_017$yearclass[GLAD_017$year ==21] <- "2021"
GLAD_017$yearclass[GLAD_017$year ==22] <- "2022"
GLAD_017$yearclass[GLAD_017$year ==23] <- "2023"
GLAD_017$yearclass[GLAD_017$year ==24] <- "2024"
GLAD_017$yearclass[GLAD_017$year ==25] <- "2025"

mapview(GLAD_017, zcol = "yearclass") +
 # mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_017012, alpha.regions = 0, alpha = 1, color = "black") +
  mapview(no_forest_017012, alpha.regions = 0.5, col.regions = "green") +
  mapview(hydrography_017012, alpha.regions = 0, alpha = 1, color = "blue") +
  mapview(BDC_tiles_S_ALB, alpha.regions = 0, alpha = 1, color = "white")

GLAD_017 <- st_transform(GLAD_017, st_crs(BDC_tiles_S_ALB))
#GLAD_p14 <- st_crop(GLAD_017, st_bbox(subgrid10BDC_p14))

mapview(GLAD_017, zcol = "yearclass") +
  mapview(subgrid10BDC_017012, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_p14, alpha.regions = 1, alpha = 1, color = "orange", legend = FALSE) 

# +-----+
# DETER ####
# +-----+  

DETER <- read_sf("~/dados/Alertas/DETER/deter-amz-public-2025set22/deter-amz-deter-public.shp")
DETER <- st_transform(DETER, st_crs(BDC_tiles_S_ALB))
DETER$year <- as.integer(year(DETER$VIEW_DATE))
#DETER <- st_make_valid(DETER)
#write_sf(DETER, "~/dados/Alertas/DETER/DETER.shp")
DETER <- read_sf("~/dados/Alertas/DETER/DETER.shp")

DETER$yearclass <- DETER$year 
DETER$yearclass[DETER$year <=2019] <- "Before2020"
DETER$yearclass[DETER$year ==2020] <- "2020"
DETER$yearclass[DETER$year ==2021] <- "2021"
DETER$yearclass[DETER$year ==2022] <- "2022"
DETER$yearclass[DETER$year ==2023] <- "2023"
DETER$yearclass[DETER$year ==2024] <- "2024"
DETER$yearclass[DETER$year ==2025] <- "2025"

# +-----+
# 018011 ####
# +-----+ 

DETER_p14 <- st_crop(DETER, st_bbox(subgrid10BDC_p14))
DETER_018 <- st_crop(DETER, st_bbox(subgrid10BDC_018011))

mapview(DETER_018, zcol = "yearclass") +
  mapview(subgrid10BDC_018011, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "orange", legend = FALSE) 

mapview(DETER_p14, zcol = "CLASSNAME")

# +-----+
# 017012 ####
# +-----+ 

DETER_017 <- st_crop(DETER, st_bbox(subgrid10BDC_017012))

mapview(DETER_017, zcol = "yearclass") +
  mapview(subgrid10BDC_017012, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "orange", legend = FALSE) 

DETER_017 |>
  st_drop_geometry() |>
  group_by(CLASSNAME) |>
  summarise(frequency = n())

# +-----+
# PRODES ####
# +-----+

PRODES <- read_sf("~/dados/Alertas/prodes/yearly_deforestation.shp")
PRODES <- st_make_valid(PRODES)
PRODES <- st_transform(PRODES, st_crs(BDC_tiles_S_ALB))

#PRODES_WGS84 <- st_transform(PRODES, st_crs(S2_tiles_ALB))
write_sf(PRODES, "~/dados/Alertas/prodes/PRODES.shp")
#PRODES <- read_sf("~/dados/Alertas/prodes/PRODES.shp")

PRODES$yearclass <- PRODES$year
PRODES$yearclass[PRODES$year <=2019] <- "Before2020"
PRODES$yearclass[PRODES$year ==2020] <- "2020"
PRODES$yearclass[PRODES$year ==2021] <- "2021"
PRODES$yearclass[PRODES$year ==2022] <- "2022"
PRODES$yearclass[PRODES$year ==2023] <- "2023"
PRODES$yearclass[PRODES$year ==2024] <- "2024"
PRODES$yearclass[PRODES$year ==2025] <- "2025"

# +-----+
# 018011 ####
# +-----+ 
PRODES_p14 <- st_crop(PRODES, st_bbox(subgrid10BDC_p14))
PRODES_018 <- st_crop(PRODES, st_bbox(subgrid10BDC_018011))

#mapviewOptions(fgb = FALSE)
mapview(PRODES_p14, zcol = "yearclass")

mapview(PRODES_018, zcol = "yearclass") +
  mapview(subgrid10BDC_018011, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "orange", legend = FALSE) 

# +-----+
# 017012 ####
# +-----+ 
PRODES_p14 <- st_crop(PRODES, st_bbox(subgrid10BDC_p14))
PRODES_017 <- st_crop(PRODES, st_bbox(subgrid10BDC_017012))

#mapviewOptions(fgb = FALSE)

mapview(PRODES_017, zcol = "yearclass") +
  mapview(subgrid10BDC_017012, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(subgrid10BDC_p14, alpha.regions = 0, alpha = 1, color = "orange", legend = FALSE) 

PRODES_017 |>
  st_drop_geometry() |>
  group_by(sub_class) |>
  summarise(frequency = n())

PRODES_018 |>
  st_drop_geometry() |>
  group_by(sub_class) |>
  summarise(frequency = n())

# sf_use_s2(FALSE)
# Perform your spatial operations here
# sf_use_s2(TRUE) # Re-enable S2 if needed later
#PRODES_21MUP <- st_crop(PRODES, st_bbox(grid_MUP))
#PRODES_21MUP$year <- as.integer(year(PRODES_21MUP$VIEW_DATE))

# PRODES_21MUP$yearclass <- PRODES_21MUP$year
# PRODES_21MUP$yearclass[PRODES_21MUP$year <=2019] <- "Before2020"
# PRODES_21MUP$yearclass[PRODES_21MUP$year ==2020] <- "2020"
# PRODES_21MUP$yearclass[PRODES_21MUP$year ==2021] <- "2021"
# PRODES_21MUP$yearclass[PRODES_21MUP$year ==2022] <- "2022"
# PRODES_21MUP$yearclass[PRODES_21MUP$year ==2023] <- "2023"
# PRODES_21MUP$yearclass[PRODES_21MUP$year ==2024] <- "2024"
# PRODES_21MUP$yearclass[PRODES_21MUP$year ==2025] <- "2025"
# 
# PRODES_21MUP349 <- st_crop(PRODES_21MUP, st_bbox(grid_MUP_349))
# 
# mapview(PRODES_21MUP, zcol = "year", col.regions = clrs, at = seq(2016, 2026, 2), legend = TRUE) +
#   mapview(Region1, alpha.regions = 0, alpha = 1, color = "red") +
#   mapview(grid_MUP, alpha.regions = 0, alpha = 1, color = "black", legend = FALSE) +
#   mapview(grid_MUP_349, alpha.regions = 0.1, alpha = 1, color = "orange", cex = 5, legend = FALSE)
# 
# mapview(PRODES_21MUP, zcol = "yearclass")

#PRODES DETER, RADD and GLAD

mapview(PRODES_017, zcol = "yearclass") +
  mapview(DETER_017, zcol = "yearclass") +
  mapview(GLAD_017, zcol = "yearclass") +
  mapview(RADD_017, zcol = "yearclass") +
  mapview(subgrid10BDC_017012, alpha.regions = 0, alpha = 1, color = "red") +
  mapview(no_forest_017012, alpha.regions = 0.5, alpha = 1, col.regions = "green", legend = FALSE) +
  mapview(hydrography_017012, alpha.regions = 1, alpha = 1, col.regions = "blue", cex = 5, legend = FALSE)


# +----------+
# Filter and Union ####
# +----------+

PRODES_017 %>%
  filter(year >= 2020 & year <= 2024) -> PRODES_017_20_24

PRODES_017_20_24 %>%
st_collection_extract() |> 
  st_cast('MULTIPOLYGON') %>% 
  st_union() %>% 
  st_as_sf() -> PRODES_017_20_24u

PRODES_017 %>%
  filter(year < 2020)  -> PRODES_017anterior

PRODES_017anterior %>% 
  st_union() %>% st_as_sf() -> PRODES_017anterioru

DETER_017 %>%
  filter(year >= 2020 & year <= 2024) -> DETER_017_20_24

DETER_017_20_24 %>% st_union() %>% st_as_sfc() -> DETER_017_20_24u

DETER_017 %>%
  filter(year < 2020) -> DETER_017anterior

DETER_017anterior %>% 
  st_union() %>% st_as_sf() -> DETER_017anterioru

GLAD_017 %>%
  filter(year >= 20 & year <= 24) -> GLAD_017_20_24

GLAD_017_20_24 %>% st_union() %>% st_as_sf() -> GLAD_017_20_24u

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
  mapview(subgrid10BDC_017012, alpha.regions = 0, color = "white") +
  mapview(no_forest_017012, alpha.regions = 0.5, col.regions = "green") +
  mapview(hydrography_017012, alpha.regions = 0.5, col.regions = "blue")

# sf_use_s2(FALSE)
# Perform your spatial operations here
# sf_use_s2(TRUE) # Re-enable S2 if needed later

#PRODES_017_20_24s <- st_simplify(PRODES_017_20_24, dTolerance = 20)
#mapview(PRODES_017_20_24)
#mapview(PRODES_017_20_24s)

#library(rmapshaper)
#PRODES_017_20_24si <- ms_filter_islands(PRODES_017_20_24, min_area = 10000000, min_vertices = 50)

# +----------+
# Intersection and Difference ####
# +----------+

# intersection
PRODESxDETER <- st_intersection(PRODES_017_20_24, DETER_017_20_24)
PRODESxDETER_merged <- rbind(PRODES_017["year"], PRODES_017anterior["year"], DETER_017["year"], DETER_017anterior["year"])
PRODESxDETER_mergedu <- st_union(PRODESxDETER_merged)

mapview(PRODESxDETER_mergedu) + 
  mapview(PRODES_017_20_24) +
  mapview(DETER_017_20_24)

PRODESxDETER |>
  st_collection_extract('POLYGON') |> 
  st_cast('POLYGON') |>
  st_union() |>
  st_make_valid() |>
  st_as_sf() -> PRODESxDETERu
  
PRODESxDETERdif <- st_difference(PRODES_017_20_24u, DETER_017_20_24u)
PRODESxRADDdif <- st_difference(PRODES_017_20_24u, RADD_017_20_24u)
PRODESxGLADdif <- st_difference(PRODES_017_20_24u, GLAD_017_20_24u)

DETERxPRODESdif <- st_difference(DETER_017_20_24u, PRODES_017_20_24u)
RADDxPRODESdif <- st_difference(RADD_017_20_24u, PRODES_017_20_24u)
GLADxPRODESdif <- st_difference(GLAD_017_20_24u, PRODES_017_20_24u)

INPExGLADdif <- st_difference(PRODESxDETERu, GLAD_017_20_24u)
INPExRADDdif <- st_difference(PRODESxDETERu, RADD_017_20_24u)
GLADxINPEdif <- st_difference(GLAD_017_20_24u, PRODESxDETERu)
RADDxINPEdif <- st_difference(RADD_017_20_24u, PRODESxDETERu)

GLADxINPEdif <- st_difference(GLAD_017_20_24u, PRODESxDETER_mergedu)
RADDxINPEdif <- st_difference(RADD_017_20_24u, PRODESxDETER_mergedu)

xINPEdif <- rbind(GLADxINPEdif,RADDxINPEdif)
xINPEdif <- st_make_valid(xINPEdif)
xINPEdif <- st_as_sf(xINPEdif)
xINPEdif$system <- c("GLADx", "RADDx") #"xGLAD", "xRADD", 

xINPEdif |>
  filter(system == "GLADx") -> GLADxINPEdif

xINPEdif |>
  filter(system == "RADDx") -> RADDxINPEdif

mapview(xINPEdif) +
  mapview(PRODESxDETERu)

xPRODESdif <- rbind(PRODESxDETERdif,PRODESxRADDdif,PRODESxGLADdif,DETERxPRODESdif,RADDxPRODESdif,GLADxPRODESdif)
xPRODESdif <- st_make_valid(xPRODESdif)
xPRODESdif <- st_as_sf(xPRODESdif)
xPRODESdif$system <- c("xDETER", "xRADD", "xGLAD", "DETERx", "RADDx", "GLADx")
xPRODESdif <- st_make_valid(xPRODESdif)

# +----------+
# Area ####
# +----------+

PRODESxDETERu_c <- list()
PRODESxDETERu_cc <- list()
PRODESxDETERu_ccc <- c()

for (i in 1:100) {
  PRODESxDETERu_c[[i]] <- st_crop(PRODESxDETER_mergedu, subgrid10BDC_017012$x[i])
  PRODESxDETERu_cc[[i]] <- st_as_sf(st_union(PRODESxDETERu_c[[i]]))
  PRODESxDETERu_ccc[i] <- length(st_geometry(PRODESxDETERu_cc[[i]]))
}

PRODESxDETERu_cb <- list()

for (i in 1:100) {
  if (PRODESxDETERu_ccc[i] == 1) {
    
    PRODESxDETERu_cb[[i]] <- PRODESxDETERu_cc[[i]]
    st_geometry(PRODESxDETERu_cb[[i]]) <- "geometry"
    
  } else {
    
    PRODESxDETERu_cb[[i]] <- st_sf(st_centroid(subgrid10BDC_017012$x[i]))
    st_geometry(PRODESxDETERu_cb[[i]]) <- "geometry"
    
  }
}

PRODESxDETERu_cb <- do.call(rbind, PRODESxDETERu_cb)
PRODESxDETERu_cb$id <- subgrid10BDC_017012$id

PRODESxDETERu_cb %>%
  filter(id == 69) %>%
  mapview()

PRODESxDETERu_cb %>%
  st_make_valid() %>%
  st_as_sf() %>% 
  mutate("area" = st_area(.)) -> PRODESxDETERu_cb

PRODESxDETERu_cb |>
  arrange(desc(area)) |>
  slice_head(n = 5)

GLADxINPEdifu_c <- list()
GLADxINPEdifu_cc <- list()
GLADxINPEdifu_ccc <- c()

for (i in 1:100) {
  GLADxINPEdifu_c[[i]] <- st_crop(GLADxINPEdif, subgrid10BDC_017012$x[i])
  GLADxINPEdifu_cc[[i]] <- st_as_sf(st_union(GLADxINPEdifu_c[[i]]))
  GLADxINPEdifu_ccc[i] <- length(st_geometry(GLADxINPEdifu_cc[[i]]))
}

GLADxINPEdifu_cb <- list()

for (i in 1:100) {
  if (GLADxINPEdifu_ccc[i] == 1) {
    
    GLADxINPEdifu_cb[[i]] <- GLADxINPEdifu_cc[[i]]
    st_geometry(GLADxINPEdifu_cb[[i]]) <- "geometry"
    
  } else {
    
    GLADxINPEdifu_cb[[i]] <- st_sf(st_centroid(subgrid10BDC_017012$x[i]))
    st_geometry(GLADxINPEdifu_cb[[i]]) <- "geometry"
    
  }
}

GLADxINPEdifu_cb <- do.call(rbind, GLADxINPEdifu_cb)
GLADxINPEdifu_cb$id <- subgrid10BDC_017012$id

GLADxINPEdifu_cb %>%
  filter(id == 69) %>%
  mapview()

GLADxINPEdifu_cb %>%
  st_make_valid() %>% 
  st_as_sf() %>% 
  mutate("area" = st_area(.)) -> GLADxINPEdifu_cb

GLADxINPEdifu_cb |>
  arrange(desc(area)) |>
  slice_head(n = 5)

#RADD
RADDxINPEdifu_c <- list()
RADDxINPEdifu_cc <- list()
RADDxINPEdifu_ccc <- c()

for (i in 1:100) {
  RADDxINPEdifu_c[[i]] <- st_crop(RADDxINPEdif, subgrid10BDC_017012$x[i])
  RADDxINPEdifu_cc[[i]] <- st_as_sf(st_union(RADDxINPEdifu_c[[i]]))
  RADDxINPEdifu_ccc[i] <- length(st_geometry(RADDxINPEdifu_cc[[i]]))
}

RADDxINPEdifu_cb <- list()

for (i in 1:100) {
  if (RADDxINPEdifu_ccc[i] == 1) {
    
    RADDxINPEdifu_cb[[i]] <- RADDxINPEdifu_cc[[i]]
    st_geometry(RADDxINPEdifu_cb[[i]]) <- "geometry"
    
  } else {
    
    RADDxINPEdifu_cb[[i]] <- st_sf(st_centroid(subgrid10BDC_017012$x[i]))
    st_geometry(RADDxINPEdifu_cb[[i]]) <- "geometry"
    
  }
}

RADDxINPEdifu_cb <- do.call(rbind, RADDxINPEdifu_cb)
RADDxINPEdifu_cb$id <- subgrid10BDC_017012$id

RADDxINPEdifu_cb %>%
  filter(id == 69) %>%
  mapview()

RADDxINPEdifu_cb %>%
  st_make_valid() %>% 
  st_as_sf() %>% 
  mutate("area" = st_area(.)) -> RADDxINPEdifu_cb

RADDxINPEdifu_cb |>
  arrange(desc(area)) |>
  slice_head(n = 5)

PRODESxDETERu_cb$area_GLAD <- GLADxINPEdifu_cb$area
PRODESxDETERu_cb$area_RADD <- RADDxINPEdifu_cb$area
PRODESxDETERu_cb$areaBOTH <- RADDxINPEdifu_cb$area + GLADxINPEdifu_cb$area
PRODESxDETERu_cb$areaDIF <- PRODESxDETERu_cb$areaBOTH - PRODESxDETERu_cb$area
PRODESxDETERu_cb$areaGLADdifF <- PRODESxDETERu_cb$area_GLAD - PRODESxDETERu_cb$area
PRODESxDETERu_cb$areaRADDdifF <- PRODESxDETERu_cb$area_RADD - PRODESxDETERu_cb$area
PRODESxDETERu_cb$areatotal <- RADDxINPEdifu_cb$area + GLADxINPEdifu_cb$area + PRODESxDETERu_cb$area

PRODESxDETERu_cb |>
  arrange(desc(areaDIF)) |>
  slice_head(n = 3) 

PRODESxDETERu_cb |>
  arrange(desc(areaGLADdifF)) |>
  slice_head(n = 3)

PRODESxDETERu_cb |>
  arrange(desc(areaRADDdifF), desc(areaDIF)) |>
  slice_head(n = 3)

PRODESxDETERu_cb |>
  arrange(desc(areatotal), desc(area)) |>
  slice_tail(n = 3) 


mapview(subgrid10BDC_017012, color = "red", alpha.regions = 0, labels = F) +
  #mapview(PRODES_017anterior, col.regions = "white") +
  #mapview(DETER_017anterior, col.regions = "yellow") +
  #mapview(GLAD_017anterior, col.regions = "purple") +
  mapview(PRODES_017_20_24, col.regions = "grey") +
  mapview(DETER_017_20_24, col.regions = "gold") +
  mapview(GLAD_017_20_24, col.regions = "pink") +
  mapview(RADD_017_20_24, col.regions = "orange") +
  mapview(GLADxINPEdifu_cb, col.regions = "red") +
  mapview(RADDxINPEdifu_cb, col.regions = "brown") +
  mapview(PRODESxDETERu_cb, col.regions = "grey50") +
  mapview(no_forest_017012, col.regions = "blue")



# 
# xPRODESdifw <- st_transform(xPRODESdif, st_crs(ALB_limites_WGS84))
# xPRODESdifUTM <- st_transform(xPRODESdifw, crs = 32710)
# 
# xPRODESdifUTM |>
#  st_collection_extract('POLYGON') |> 
#  st_cast('POLYGON') -> xPRODESdif_m
# 
# unique(xPRODESdif_m$system)
# 
# xPRODESdif_m %>%
#   mutate("area" = st_area(.)) -> xPRODESdif_m
# 
# xINPEdif %>%
#   mutate("area" = st_area(.)) -> xINPEdif
# 
# PRODESxDETERu %>%
#   mutate("area" = st_area(.)) -> PRODESxDETERu
# 
# mapview() +
#   mapview(PRODESxDETERu)
# 
# unique(xPRODESdif_m$area)
# 
# mapview(xPRODESdif_m, zcol="area")
# 
# xPRODESdif_m %>%
#   filter(area >= units::set_units(60000, "m^2")) %>%
#   mapview(zcol = "system")
# 
# xPRODESdif_m %>%
#   filter(area >= units::set_units(600000, "m^2")) -> xPRODESdif_big
# 
# xPRODESdif_m2 <- st_transform(xPRODESdif, st_crs(subgrid10BDC_017012))
# 
# xPRODESdif_m2 %>%
#   st_collection_extract() |> 
#   st_cast('MULTIPOLYGON') %>% 
#   st_union() %>% 
#   st_as_sf() -> xPRODESdif_m2
# 
# 
# PRODESdif_c <- list()
# 
# for (i in 1:100) {
#   PRODESdif_c[[i]] <- st_crop(xPRODESdif_m2, subgrid10BDC_017012$x[i])
# }
# 
# PRODESdif_cb <- do.call(rbind, PRODESdif_c)
# PRODESdif_cb$id <- subgrid10BDC_017012$id
# 
# PRODESdif_cb %>%
#   filter(id == 69) %>%
#   mapview()
# 
# PRODESdif_cb %>%
#   mutate("area" = st_area(.)) -> PRODESdif_cb
# 
# 
# 
# GLADxINPEdif_c <- list()
# GLADxINPEdif_cu <- list()
# 
# for (i in 1:100) {
#   GLADxINPEdif_c[[i]] <- st_crop(GLADxINPEdif, subgrid10BDC_017012$x[i])
#   GLADxINPEdif_cu[[i]] <- st_as_sf(st_union(GLADxINPEdif_c[[i]]))
# }
# 
# GLADxINPEdif_cb <- do.call(rbind, GLADxINPEdif_cu)
# GLADxINPEdif_cb$id <- subgrid10BDC_017012$id
# 
# xINPEdif_cb %>%
#   filter(id == 69) %>%
#   mapview()
# 
# xINPEdif_cb %>%
#   mutate("area" = st_area(.)) -> xINPEdif_cb
# 
# 
# 
# 
# #
# #
# 
# 
# 
# 
# PRODES_017_20_24c <- list()
# 
# for (i in 1:100) {
#   PRODES_017_20_24c[[i]] <- st_crop(PRODES_017_20_24u, subgrid10BDC_017012$x[i])
# }
# 
# PRODES_017_20_24cc <- c()
# 
# for (i in 1:100) {
# PRODES_017_20_24cc[i] <- length(st_geometry(PRODES_017_20_24c[[i]]))
# }
# 
# PRODES_017_20_24cb <- list() #do.call(rbind, PRODES_017_20_24cc)
# 
# for (i in 1:100) {
#   if (PRODES_017_20_24cc[i] == 1) {
#   
#     PRODES_017_20_24cb[[i]] <- PRODES_017_20_24c[[i]]
#     st_geometry(PRODES_017_20_24cb[[i]]) <- "geometry"
#     
#   } else {
#     
#     PRODES_017_20_24cb[[i]] <- st_sf(st_centroid(subgrid10BDC_017012$x[i]))
#     st_geometry(PRODES_017_20_24cb[[i]]) <- "geometry"
# 
#     }
# }
# 
# PRODES_017_20_24b <- do.call(rbind, PRODES_017_20_24cb)
# 
# PRODES_017_20_24b$id <- subgrid10BDC_017012$id
# 
# PRODES_017_20_24b %>%
#   mutate("area" = st_area(.)) -> PRODES_017_20_24b
# 
# PRODESdif_cb$area_dif <- PRODESdif_cb$area - PRODES_017_20_24b$area
# 
# PRODESdif_cb |>
#   arrange(desc(area_dif), desc(area)) |>
#   slice_head(n = 10) |>
#   mapview()+
#   mapview(subgrid10BDC_017012, color = "red", alpha.regions = 0, labels = F) 
#   




# +----------+
# Systems mapview #####
# +----------+

 mapview(subgrid10BDC_017012, color = "red", alpha.regions = 0, labels = F) +
  mapview(PRODES_017_20_24, zcol = "yearclass") +
  mapview(DETER_017_20_24, zcol = "yearclass") +
  mapview(GLAD_017_20_24, zcol = "yearclass") +
  mapview(RADD_017_20_24, zcol = "yearclass") +
  mapview(PRODES_017anterior, col.regions = "lightgreen") +
  mapview(DETER_017anterior, col.regions = "green") +
  mapview(GLAD_017anterior, col.regions = "darkgreen") +
  mapview(xPRODESdif_m, zcol = "system", legend = TRUE, burst = FALSE, 
          col.regions = c("red", "darkred","yellow", "orange", "pink", "purple")) +
  #mapview(intersection_all, zcol = "yearclass", legend = TRUE, burst = FALSE, 
       #   col.regions = c("grey90", "grey70","grey50", "grey30", "grey10")) +
   mapview(no_forest_017012, col.regions = "blue")
 

# +----------+
# Classes DETER&PROBES ####
# +----------+
PRODES %>%
  #filter(sub_class=="reservatorio") %>%
  #filter(sub_class=="floresta inundada") %>%
  #filter(sub_class=="mineração") %>%
  #filter(sub_class=="corte raso com solo exposto") %>%
  #filter(sub_class=="corte raso com vegetação") %>%
  #filter(sub_class=="desmatamento por degradação progressiva") %>%
  #filter(sub_class %in% c("d2020", "d2021", "d2022")) %>%
  filter(sub_class=="d2022") %>%
  mapview()

PRODESclass <- PRODES %>%
  filter(year >= 2020 & year <= 2024) %>%
  select(sub_class) %>%
  group_by(sub_class)

table(PRODESclass$sub_class)

unique(DETER$CLASSNAME)

mapview(DETER_p14, zcol = "CLASSNAME")
mapview(DETER_p14, zcol = "SENSOR")
mapview(DETER_p14, zcol = "QUADRANT")

DETER_p14 %>%
  filter(CLASSNAME=="CICATRIZ_DE_QUEIMADA") %>%
  #filter(sub_class=="DESMATAMENTO_VEG") %>%
  #filter(sub_class=="DESMATAMENTO_CR") %>%
  #filter(sub_class=="MINERACAO") %>%
  #filter(sub_class=="DEGRADACAO") %>%
  #filter(sub_class=="CS_DESORDENADO") %>%
  #filter(sub_class=="CS_GEOMETRICO") %>%
  #filter(sub_class=="CORTE_SELETIVO") %>%
  mapview()

DETERclasses <- DETER %>%
  filter(year >= 2020 & year <= 2024) %>%
  select(CLASSNAME) %>%
  group_by(CLASSNAME)

table(DETERclasses$CLASSNAME)

mapview(PRODES_21MUP, zcol = "sub_class")
mapview(PRODES_21MUP, zcol = "def_cloud")
mapview(PRODES_21MUP, zcol = "source")
mapview(PRODES_21MUP, zcol = "sensor")
mapview(PRODES_21MUP, zcol = "satellite")

PRODES %>%
  #filter(sub_class=="CICATRIZ_DE_QUEIMADA") %>%
  #filter(sub_class=="DESMATAMENTO_VEG") %>%
  #filter(sub_class=="DESMATAMENTO_CR") %>%
  #filter(sub_class=="MINERACAO") %>%
  #filter(sub_class=="DEGRADACAO") %>%
  #filter(sub_class=="CS_DESORDENADO") %>%
  #filter(sub_class=="CS_GEOMETRICO") %>%
  #filter(sub_class=="CORTE_SELETIVO") %>%
  mapview()

PRODESclasses <- PRODES %>%
  filter(year >= 2020 & year <= 2024) %>%
  select(sub_class) %>%
  group_by(sub_class)

table(DETERclasses$CLASSNAME)


# +----------+
# NEED cleaning ####
# +----------+
library(rmapshaper)
PRODES_21MUP2020_24sni <- ms_filter_islands(PRODES_21MUP2020_24s, min_area = 10000000, min_vertices = 500)

mapview(xPRODESdifu) +
  mapview(PRODES_21MUP2020_24u, col.regions = "red") +
  mapview(DETER_p14_24u, col.regions = "orange") + 
  mapview(polygons_RADD_21MUP2020_24u, col.regions = "pink") +
  mapview(polygons_GLAD_21MUP2020_24u, col.regions = "cyan")

PRODES_21MUP349u <- st_union(PRODES_21MUP349)
DETER_p14349u <- st_union(DETER_p14349)
mapview(PRODES_21MUP349u, zcol = "yearclass")

mapview(PRODES_21MUP349u, zcol = "yearclass") +
  mapview(PRODESxDETER, col.regions = "red") +
  mapview(PRODESxDETERdiu, zcol = "system") +
  mapview(polygons_RADD_21MUP349, zcol = "yearclass") +
  mapview(polygons_GLAD_21MUP349, zcol = "yearclass") +
  mapview(DETER_p14349u, zcol = "yearclass")


system_ls_MUP <- list(DETER_p14_24u,PRODES_21MUP2020_24u, polygons_GLAD_21MUP2020_24u, polygons_RADD_21MUP2020_24)

accumulated_intersections <- accumulate(system_ls_MUP, st_intersection)
mapview(accumulated_intersections[[1]]) +
  mapview(accumulated_intersections[[2]], color = "red") +
  mapview(accumulated_intersections[[3]], color = "yellow")

intersection_all <- reduce(system_ls_MUP, st_intersection)
mapview(intersection_all, zcol = "yearclass")


difference_all <- reduce(system_ls_MUP, st_difference)
mapview(difference_all, zcol = "yearclass")

difference_all <- st_make_valid(difference_all)
difference_all <- st_as_sf(difference_all)
write_sf(difference_all, "difference_all.shp")

difference_all <- read_sf("difference_all.shp")
difference_allu <- st_union(difference_all)
mapview(difference_allu)


# +----------+
# Opera code ####
# +----------+
library(earthdatalogin)
edl_netrc() # This will prompt for your Earthdata Login credentials if a .netrc file isn't configured.

# Example using edl_download from earthdatalogin package
file_url <- "https://data.lpdaac.earthdatacloud.nasa.gov/lp-prod-protected/OPERA_L3_DIST-ALERT-HLS_V1/OPERA_L3_DIST-ALERT-HLS_T21MVN_20250920T140709Z_20250922T073803Z_S2B_30_v1/OPERA_L3_DIST-ALERT-HLS_T21MVN_20250920T140709Z_20250922T073803Z_S2B_30_v1_VEG-DIST-STATUS.tif" # Replace with your actual file URL
edl_download(href = file_url, dest = "downloaded_GLAD_Alert.tif")

GLAD_data <- rast("~/dedicado_Amostras/downloaded_GLAD_Alert.tif")
plot(GLAD_data)
unique(GLAD_data$Vegetation_disturbance_status)

Link_EARTHDATA_GLAD_R1 <- read_table("~/dedicado_Amostras/EARTHDATA_GLAD_R1.txt", col_names = FALSE)

Link_EARTHDATA_GLAD_R1 %>%
  filter(str_detect(X1, "v1_VEG-LAST-DATE")) -> Link_GLAD_R1_DATE

Link_EARTHDATA_GLAD_R1 %>%
  filter(str_detect(X1, c("2024_2025"))) -> Link_GLAD_R1_2024_25

Link_GLAD_R1_2024_25 %>%
  filter(str_detect(X1, c("VEG-DIST-STATUS"))) -> Link_GLAD_R1_24_25_STATUS

for (i in 1:20) {
  edl_download(href = Link_GLAD_R1_24_25_STATUS$X1[i], dest = paste0("~/dados/Alertas/GLAD_L/R1/", substr(Link_GLAD_R1_24_25_STATUS$X1, start = 151, stop = 220)[i]))
}

Link_EARTHDATA_GLAD_R1 %>%
  filter(str_detect(X1, c("2023_2024"))) -> Link_GLAD_R1_2023_24

Link_GLAD_R1_2023_24 %>%
  filter(str_detect(X1, c("VEG-DIST-STATUS"))) -> Link_GLAD_R1_23_24_STATUS

for (i in 1:20) {
edl_download(href = Link_GLAD_R1_23_24_STATUS$X1[i], dest = paste0("~/dados/Alertas/GLAD_L/R1/", substr(Link_GLAD_R1_23_24_STATUS$X1, start = 151, stop = 220)[i]))
}

# library(gtools)
# old_names <- list.files(path = "~/dados/Alertas/GLAD_L/R1/", full.names = TRUE) 
# old_names <- mixedsort(old_names)
# new_names <- substr(Link_GLAD_R1_24_25_STATUS$X1, start = 151, stop = 220)
# file.rename(from = old_names, to = new_names)

sf::sf_use_s2(FALSE)
VEG_STATUS_24_25 <- rast(list.files(path = "~/dados/Alertas/GLAD_L/R1/", full.names = TRUE)[1])

polygons_GLAD_sf_1 <- stars:::st_as_sf.stars(stars::st_as_stars(VEG_STATUS_24_25), point = FALSE, merge = TRUE, connect8 = TRUE)
names(polygons_GLAD_sf_1)[1] <- "CONF"
polygons_GLAD_sf_1 %>%
  filter(CONF !=0) -> polygons_GLAD_sf_1

polygons_GLAD_sf <- list()

for (i in 1:20) {
VEG_STATUS_24_25_2 <- rast(list.files(path = "~/dados/Alertas/GLAD_L/R1/", full.names = TRUE)[i])

polygons_GLAD_sf_2 <- stars:::st_as_sf.stars(stars::st_as_stars(VEG_STATUS_24_25_2), point = FALSE, merge = TRUE, connect8 = TRUE)

names(polygons_GLAD_sf_2)[1] <- "CONF"

polygons_GLAD_sf_2 %>%
  filter(CONF !=0) -> polygons_GLAD_sf[[i]]
}

for (i in 1:20) {
polygons_GLAD_sf[[i]] <- st_transform(polygons_GLAD_sf[[i]], st_crs(Region1))
}

polygons_GLAD_sf_merged <- bind_rows(polygons_GLAD_sf)
write_sf(polygons_GLAD_sf_merged, "polygons_GLAD_sf_merged.shp")

polygons_GLAD_sf_merged %>%
      group_by(CONF) -> GLAD_grouped_polygons

GLAD_merged_polygons <- GLAD_grouped_polygons %>%
      summarise(geometry = st_union(geometry))
write_sf(GLAD_merged_polygons, "GLAD_merged_polygons.shp")

polygons_GLAD_sf_r1 <- st_crop(GLAD_merged_polygons, st_bbox(Region1))
write_sf(polygons_GLAD_sf_r1, "polygons_GLAD_sf_r1.shp")

mapview(polygons_GLAD_sf_r1) +
  mapview(Region1, alpha.regions = 0, alpha = 1, cex = 3, color = "white")

polygons_GLAD_sf_r1MUP <- st_crop(GLAD_merged_polygons, st_bbox(Region1_MUP))

#mapview(polygons_GLAD_sf_r1, zcol = "CONF", at = seq(1, 8, 1), legend = TRUE, burst = FALSE, col.regions = c("grey95", "grey85", "grey75", "grey65","grey55", "grey45", "grey35", "grey25")) +
mapview(polygons_GLAD_sf_r1, alpha.regions = 0, alpha = 1, cex = 1, color = "grey50") +
  mapview(Region1, alpha.regions = 0, alpha = 1, cex = 3, color = "white") +
  mapview(no_forest_R1, col = "white", col.regions = "white", alpha.regions = 0.3, alpha = 1, cex = 1) +
  mapview(yearly_deforestation_R1, zcol = "year", at = seq(2008, 2024, 4), legend = TRUE, burst = FALSE, col.regions = c("yellow", "orange", "red", "darkred")) +
  mapview(hydrography_R1, color = "darkblue", alpha.regions = 0, cex = 1) 



# library(rstac)
# library(earthdatalogin)
# 
# po_collections <- stac("https://cmr.earthdata.nasa.gov/stac/POCLOUD/") |>
#   collections() |>
#   get_request()
# 
# po_collections
# 
# all_po_collections <- collections_fetch(po_collections)
# all_po_collections
# 
# head(all_po_collections$collections)
# 
# # Just look at the titles:
# sapply(all_po_collections$collections, `[[`, "title")
# 
# # Get shortnames from the 'id' field and search for a match:
# grep("OPERA_L3", sapply(all_po_collections$collections, `[[`, "id"), value = TRUE)
# 
# # "OPERA_L3_DSWX-HLS_V1_1.0"
# # "OPERA_L3_DSWX-S1_V1_1.0" water surface dynamics
# 
# start <- "2023-01-01"
# end   <- "2023-12-31" 
# 
# items <- stac("https://cmr.earthdata.nasa.gov/stac/POCLOUD") |> 
#   stac_search(collections = "OPERA_L3_DSWX-HLS_V1_1.0",
#               datetime = paste(start,end, sep = "/")) |>
#   post_request() |>
#   items_fetch()
# 
# items
# 
# items$features
# 
# # And the urls:
# edl_stac_urls(items)
# 
# 
# granules <- edl_search(
#   short_name = "ECCO_L4_SSH_05DEG_MONTHLY_V4R4",
#   temporal = c(start, end), 
#   parse_results = FALSE
# )
# 
# granules
# 
# granules[[1]]
# 
# # See the granule titles
# sapply(granules, `[`, "title")
# 
# # Note these are the same urls obtained via the rstac workflow demonstrated above
# granule_urls <- edl_extract_urls(granules)
# granule_urls



# RADD

RADD_shp <- read_sf("~/dados/Alertas/RADD/Deforestation_alerts_(RADD).shp")
mapview(RADD_shp)

RADD_loss <- rast("~/dados/Alertas/RADD/Hansen_GFC-2024-v1.12_lossyear_00N_070W.tif")
RADD_alert_060W <- rast("~/dados/Alertas/RADD/alert25_060W_10S_050W_00N.tif")

grid_MUP_349 <- st_transform(grid_MUP_349, crs(RADD_loss))
RADD_loss_349 <- crop(RADD_alert_060W, grid_MUP_349)

unique(values(RADD_loss_349))

RADD_loss_349NA <- RADD_loss_349
RADD_loss_349NA[RADD_loss_349NA$alert25_060W_10S_050W_00N==0] <- NA
RADD_loss_349NA[!is.na(RADD_loss_349NA$alert25_060W_10S_050W_00N)] <- 1
polygons_RADD_349 <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_loss_349NA), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
polygons_RADD_349 <- st_make_valid(RADD_loss_349NA)

names(polygons_RADD_349)[1] <- "values"
#polygons_RADD_349 %>%
 # filter(values !=0) -> polygons_RADD_349


# GLAD
polygons_GLAD_sf_r1MUP_349 <- st_intersection(polygons_GLAD_sf_r1MUP, grid_MUP_349)
# GLAD
yearly_deforestation_R1MUP_349 <- st_intersection(yearly_deforestation_R1MUP, grid_MUP_349)


mapview(polygons_RADD_349, col.regions="yellow") + 
  mapview(yearly_deforestation_R1MUP_349, col.regions="orange") +
  mapview(polygons_GLAD_sf_r1MUP_349, col.regions="red")


#AMZ_2022 <- rast("~/dados/AMZ.2022.M.tif")
#grid_MUP_349_sirgas <- st_transform(grid_MUP_349, terra::crs(AMZ_2022))
#AMZ_2022_MUP <- crop(AMZ_2022, grid_MUP_349_sirgas)
#mapview(AMZ_2022_MUP)

