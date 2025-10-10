carregar_GLAD <- function(caminho_zip_externo) {
  # Cria pasta temporária
  dir_temp <- tempdir()
  
  # Extrai o primeiro zip (GLAD.zip)
  unzip(caminho_zip_externo, exdir = dir_temp)
  
  # Encontra o caminho do segundo zip (assume estrutura GLAD/tiles_L_nnnnnn.zip)
  zip_interno <- file.path(dir_temp, "GLAD", "tiles_L_000002.zip")
  
  if (!file.exists(zip_interno)) {
    stop("O arquivo interno 'tiles_L_000002.zip' não foi encontrado dentro do GLAD.zip")
  }
  
  # Extrai o segundo zip
  unzip(zip_interno, exdir = dir_temp)
  
  tif_nome <- sprintf("Elemento_-_1_HansenLossAllYears_2024.lossyear.tif")
  tif_path <- file.path(dir_temp, tif_nome)
  
  if (!file.exists(tif_path)) {
    stop(paste("O arquivo", tif_nome, "não foi encontrado após extração."))
  }
  
  # Carrega o raster
  raster_GLAD <- rast(tif_path)
  
  return(raster_GLAD)
}
