# setwd('/home/jovyan/dedicado_Amostras/01_Pre_processing/GLAD_RADD')

library(sf)

carregar_TropiSCO <- function(caminho_zip_externo, tile_num = NULL, crs) {
  # Create temporary folder
  dir_temp <- tempdir()
  
  # Unzip the main GLAD archive
  unzip(caminho_zip_externo, exdir = dir_temp)
  
  # Find all internal tile zips inside "GLAD"
  zips_internos <- list.files(
    file.path(dir_temp, "GLAD"),
    pattern = "^tiles_L_\\d{6}\\.zip$",
    full.names = TRUE
  )
  
  if (length(zips_internos) == 0) {
    stop("Format tiles_L_nnnnnn.zip does not exist inside GLAD.zip")
  }
  
  # Choose tile automatically or by user input
  if (is.null(tile_num)) {
    zip_interno <- zips_internos[1]  # default: first tile found
    message("Using first tile found: ", basename(zip_interno))
  } else {
    pad_tile <- sprintf("%06d", as.integer(tile_num))  # ensures correct zero-padding
    zip_interno <- grep(paste0("tiles_L_", pad_tile, "\\.zip$"), zips_internos, value = TRUE)
    
    if (length(zip_interno) == 0) {
      stop(paste("Tile", pad_tile, "not found inside GLAD.zip"))
    }
  }
  
  # Extract the chosen tile zip
  unzip(zip_interno, exdir = dir_temp)
  
  # Look for the HansenLoss raster
  tif_nome <- "Elemento_-_1_HansenLossAllYears_2024.lossyear.tif"
  tif_path <- list.files(dir_temp, pattern = tif_nome, recursive = TRUE, full.names = TRUE)
  
  if (length(tif_path) == 0) {
    stop(paste("File", tif_nome, "was not found after extraction."))
  }
  
  # Load the raster
  raster_GLAD <- rast(tif_path[1])
  
  unique(values(raster_GLAD))
  
  GLAD_years_NA <- raster_GLAD
  GLAD_years_NA[GLAD_years_NA[[1]] <= 19] <- 1 # before 2020
  
  # convert to vector
  GLAD <- stars:::st_as_sf.stars(stars::st_as_stars(GLAD_years_NA), point = FALSE, merge = TRUE, connect8 = TRUE, na.rm = TRUE)
  GLAD <- st_make_valid(GLAD)
  
  names(GLAD)[1] <- "year"
  
  # create a atribute class to year
  GLAD$yearclass <- GLAD$year 
  GLAD$yearclass[GLAD$year ==1] <- "Before2020"
  GLAD$yearclass[GLAD$year ==20] <- "2020"
  GLAD$yearclass[GLAD$year ==21] <- "2021"
  GLAD$yearclass[GLAD$year ==22] <- "2022"
  GLAD$yearclass[GLAD$year ==23] <- "2023"
  GLAD$yearclass[GLAD$year ==24] <- "2024"
  GLAD$yearclass[GLAD$year ==25] <- "2025"
  
  # reproject
  GLAD <- st_transform(GLAD, crs$proj4string)
  
  GLAD |>
    st_drop_geometry() |>
    group_by(yearclass) |>
    summarise(frequency = n())
  
  st_write(GLAD, paste0("04_processed_tiles/GLAD/tile_", tile_num, ".shp"))
  
  return(raster_GLAD)
}

file_nums <- c("000002","000003","000004","001000","001001","001002","001003","001004",
               "002000","002001","002002","002003","002004","003000","003001","003002",
               "003003","003004","003005","004000","004001","004002","004003","004004",
               "004005","004006","005000","005001","005002","005003","005004","005005",
               "005006","006000","006001","006002","006003","006004","006005","007001",
               "007002","007003","007004","007005","008001","008002","008003")

crs <- readLines("00_docs/metadata/projection_wkt.txt") %>% paste(collapse = "\n") %>% st_crs()

for (n in file_nums) {
  cat("Loading tile number", n, "\n")
  carregar_GLAD("02_intermediate/GLAD.zip", tile_num=n, crs=crs)
}

BDC_tiles_S <- read_sf("~/dedicado_Amostras/02_Data/BDC_SM/BDC_SM_V2.shp") # Small
crs <- st_crs(BDC_tiles_S)
