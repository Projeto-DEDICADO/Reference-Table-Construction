# setwd('/home/jovyan/dedicado_Amostras/01_Pre_processing/GLAD_RADD')

library(sf)

carregar_RADD <- function(caminho_zip_externo, type = c("Alert", "Date"), tile_num = NULL, crs) {
  # Validate type
  type <- match.arg(type)
  
  # Create temporary folder
  dir_temp <- tempdir()
  
  # Unzip the main RADD archive
  unzip(caminho_zip_externo, exdir = dir_temp)
  
  # Find all internal tile zips (RADD/tiles_L_nnnnnn.zip)
  zips_internos <- list.files(
    file.path(dir_temp, "RADD"),
    pattern = "^tiles_L_\\d{6}\\.zip$",
    full.names = TRUE
  )
  
  if (length(zips_internos) == 0) {
    stop("Format tiles_L_nnnnnn.zip does not exist inside GLAD.zip")
  }
  
  # Select the tile: either user-specified or first available
  if (is.null(tile_num)) {
    zip_interno <- zips_internos[1]
    message("Using first tile found: ", basename(zip_interno))
  } else {
    pad_tile <- sprintf("%06d", as.integer(tile_num))
    zip_interno <- grep(paste0("tiles_L_", pad_tile, "\\.zip$"), zips_internos, value = TRUE)
    
    if (length(zip_interno) == 0) {
      stop(paste("Tile", pad_tile, "not found inside GLAD.zip"))
    }
  }
  
  # Extract the chosen tile zip
  unzip(zip_interno, exdir = dir_temp)
  
  # Construct the expected filename (depends on type)
  tif_nome <- sprintf("Elemento_-_1_RADDAlert.%s.tif", type)
  
  # Find the .tif file inside temp folder
  tif_path <- list.files(dir_temp, pattern = tif_nome, recursive = TRUE, full.names = TRUE)
  
  if (length(tif_path) == 0) {
    stop(paste("File", tif_nome, "was not found after extraction."))
  }
  
  # Load raster
  raster_RADD <- rast(tif_path[1])
  
  return(raster_RADD)
}

# Define the RADD processing function
process_RADD <- function(RADD_Alert, RADD_Date, tile_num) {
  
  RADD_Alert_NA <- RADD_Alert
  RADD_Alert_NA[RADD_Alert_NA[[1]]==0] <- NA # no alert
  RADD_Alert_NA[RADD_Alert_NA[[1]]==2] <- NA # low confidence
  RADD_Alert_NA[RADD_Alert_NA[[1]]==3] <- 1  # high confidence
  unique(values(RADD_Alert_NA))
  
  RADD_Date_NA <- RADD_Date
  RADD_Date_NA[RADD_Date_NA[[1]]== 0] <- NA
  unique(values(RADD_Date_NA)) #  NA, 0=noDate, 24227, 21278 ... (605 dates)
  
  # combine date and high confidence alerts
  RADD_Date_c <- RADD_Alert_NA*RADD_Date_NA
  names(RADD_Date_c)[1] <- "YearDoyHiConf"
  
  # define variable year
  RADD_Date_c$year <- NA
  RADD_Date_c$year[RADD_Date_c$YearDoyHiConf >19999 & RADD_Date_c$YearDoyHiConf <20999]  <- 2020
  RADD_Date_c$year[RADD_Date_c$YearDoyHiConf >20999 & RADD_Date_c$YearDoyHiConf <21999]  <- 2021
  RADD_Date_c$year[RADD_Date_c$YearDoyHiConf >21999 & RADD_Date_c$YearDoyHiConf <22999]  <- 2022
  RADD_Date_c$year[RADD_Date_c$YearDoyHiConf >22999 & RADD_Date_c$YearDoyHiConf <23999]  <- 2023
  RADD_Date_c$year[RADD_Date_c$YearDoyHiConf >23999 & RADD_Date_c$YearDoyHiConf <24999]  <- 2024
  RADD_Date_c$year[RADD_Date_c$YearDoyHiConf >24999 & RADD_Date_c$YearDoyHiConf <25999]  <- 2025
  
  # convert in vector
  RADD <- stars:::st_as_sf.stars(stars::st_as_stars(RADD_Date_c[[2]]), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
  RADD <- st_make_valid(RADD)
  
  RADD$year <- as.integer(RADD$year)
  
  # define year as atribute class
  RADD$yearclass <- NA
  RADD$yearclass[RADD$year ==2020] <- "2020"
  RADD$yearclass[RADD$year ==2021] <- "2021"
  RADD$yearclass[RADD$year ==2022] <- "2022"
  RADD$yearclass[RADD$year ==2023] <- "2023"
  RADD$yearclass[RADD$year ==2024] <- "2024"
  RADD$yearclass[RADD$year ==2025] <- "2025"
  
  # reproject
  RADD <- st_transform(RADD, crs$proj4string)
  
  RADD |>
    st_drop_geometry() |>
    group_by(yearclass) |>
    summarise(frequency = n())
  
  st_write(RADD, paste0("04_processed_tiles/RADD/tile_", tile_num, ".shp"))
  
  return(RADD)
}

file_nums <- c("000002","000003","000004","001000","001001","001002","001003","001004",
               "002000","002001","002002","002003","002004","003000","003001","003002",
               "003003","003004","003005","004000","004001","004002","004003","004004",
               "004005","004006","005000","005001","005002","005003","005004","005005",
               "005006","006000","006001","006002","006003","006004","006005","007001",
               "007002","007003","007004","007005","008001","008002","008003")

crs <- readLines("00_docs/metadata/projection_wkt.txt") %>% paste(collapse = "\n") %>% st_crs()

for (n in file_nums) {
  cat("Loading tile number", n)
  RADD_Alert <- carregar_RADD("02_intermediate/RADD.zip", type="Alert", tile_num=n, crs=crs)
  RADD_Date  <- carregar_RADD("02_intermediate/RADD.zip", type="Date" , tile_num=n, crs=crs)
  process_RADD(RADD_Alert, RADD_Date, tile_num=n)
}
