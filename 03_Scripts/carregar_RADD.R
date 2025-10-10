carregar_RADD <- function(caminho_zip_externo, tipo = c("Alert", "Date")) {
  # Verifica o tipo
  tipo <- match.arg(tipo)
  
  # Cria pasta temporária
  dir_temp <- tempdir()
  
  # Extrai o primeiro zip (RADD.zip)
  unzip(caminho_zip_externo, exdir = dir_temp)
  
  # Encontra o caminho do segundo zip (assume estrutura RADD/tiles_L_nnnnnn.zip)
  zip_interno <- file.path(dir_temp, "RADD", "tiles_L_000002.zip")
  
  if (!file.exists(zip_interno)) {
    stop("O arquivo interno 'tiles_L_000002.zip' não foi encontrado dentro do RADD.zip.")
  }
  
  # Extrai o segundo zip
  unzip(zip_interno, exdir = dir_temp)
  
  # Monta o nome do arquivo .tif conforme o tipo escolhido
  tif_nome <- sprintf("Elemento_-_1_RADDAlert.%s.tif", tipo)
  tif_path <- file.path(dir_temp, tif_nome)
  
  if (!file.exists(tif_path)) {
    stop(paste("O arquivo", tif_nome, "não foi encontrado após extração."))
  }
  
  # Carrega o raster
  raster_RADD <- rast(tif_path)
  
  return(raster_RADD)
}
