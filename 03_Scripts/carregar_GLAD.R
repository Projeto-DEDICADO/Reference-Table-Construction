carregar_GLAD <- function(caminho_zip_externo, tile_num = NULL) {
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
  
  return(raster_GLAD)
}
