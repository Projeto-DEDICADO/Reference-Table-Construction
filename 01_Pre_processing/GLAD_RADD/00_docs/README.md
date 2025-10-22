# Documentação do Pré-processamento dos Dados GLAD e RADD

## 1. Introdução

Este documento descreve o processo de pré-processamento dos dados provenientes dos sistemas **GLAD** e **RADD**, utilizados no projeto [nome_do_projeto]. O objetivo dessa etapa é preparar e padronizar os dados de alertas de desmatamento, convertendo os arquivos raster originais em arquivos vetoriais (.shp) organizados por *tile* e por ano.

Os dados brutos foram previamente baixados conforme o procedimento detalhado no **notebook Python** disponível em:  
**[link_do_nb]**

---

## 2. Estrutura Geral do Processo

O pré-processamento foi realizado em **R**, em dois scripts principais: um dedicado ao sistema **RADD** e outro ao sistema **GLAD**.  
Cada script foi responsável por:

- Extrair os arquivos de cada *tile* contidos nos arquivos compactados `.zip`;
- Ler os rasters correspondentes;
- Tratar e filtrar os dados conforme critérios de confiança e ano;
- Converter os rasters em *shapefiles* vetoriais (.shp);
- Reprojetar os dados para o sistema de referência espacial utilizado no projeto;
- Salvar um arquivo `.shp` para cada *tile* processado.

Ao final, os arquivos individuais de cada *tile* foram unidos em um único *shapefile* final para cada sistema.

---

## 3. Pré-processamento dos Dados RADD

### 3.1. Função de Carregamento (`carregar_RADD`)

A função `carregar_RADD()` foi desenvolvida para:

1. **Descompactar** o arquivo principal `RADD.zip`;
2. **Identificar** os arquivos internos de cada *tile* (`tiles_L_nnnnnn.zip`);
3. **Selecionar e extrair** o *tile* especificado (ou o primeiro disponível, se não for informado);
4. **Ler** o arquivo raster correspondente ao tipo especificado (`Alert` ou `Date`);
5. **Retornar** o raster do *tile* escolhido.

### 3.2. Função de Processamento (`process_RADD`)

A função `process_RADD()` realiza o processamento de cada *tile*, com as seguintes etapas:

1. **Tratamento dos alertas (`RADD_Alert`)**:
   - Substituição de valores:
     - `0` → `NA` (sem alerta)
     - `2` → `NA` (baixa confiança)
     - `3` → `1` (alta confiança)
2. **Tratamento das datas (`RADD_Date`)**:
   - Substituição de valores `0` por `NA`.
3. **Combinação das camadas**:
   - Multiplicação entre *alertas de alta confiança* e *datas de detecção*, resultando em uma camada com os alertas válidos e suas respectivas datas.
4. **Definição do ano de cada alerta**:
   - Os valores de data (no formato `YearDoy`) foram classificados nos anos de **2020 a 2025**.
5. **Conversão para vetor (`sf`)**:
   - Os dados raster foram transformados em objetos espaciais vetoriais (*polígonos*), garantindo a validade das geometrias.
6. **Criação da variável `yearclass`**:
   - Classificação dos alertas por ano (2020–2025).
7. **Reprojeção**:
   - Reprojeção dos dados para o sistema de coordenadas do shapefile de referência `BDC_SM_V2.shp`.
8. **Exportação**:
   - Salvamento dos resultados em:  
     `dedicado_Amostras/01_Pre_processing/GLAD_RADD/RADD_processed/tile_<tile_num>.shp`

### 3.3. Processamento em Lote

Uma lista de *tiles* foi definida (`file_nums`), e o script percorreu automaticamente cada número, aplicando as funções `carregar_RADD()` e `process_RADD()` de forma sequencial para todos os *tiles* disponíveis.

---

## 4. Pré-processamento dos Dados GLAD

### 4.1. Função de Carregamento (`carregar_GLAD`)

A função `carregar_GLAD()` segue estrutura semelhante à do RADD, realizando:

1. **Extração** do arquivo `GLAD.zip`;
2. **Identificação dos zips internos** (`tiles_L_nnnnnn.zip`);
3. **Seleção e extração** do *tile* especificado;
4. **Leitura do raster de perda florestal** (`Elemento_-_1_HansenLossAllYears_2024.lossyear.tif`);
5. **Retorno** do raster para processamento.

### 4.2. Processamento e Classificação

Após o carregamento:

1. **Reclassificação dos valores**:
   - Pixels com valores `≤ 19` foram classificados como "Before2020".
2. **Conversão para vetor (`sf`)**:
   - Conversão dos rasters em geometrias vetoriais válidas.
3. **Criação do atributo `yearclass`**:
   - Conversão dos valores de perda anual em classes:  
     `Before2020`, `2020`, `2021`, `2022`, `2023`, `2024` e `2025`.
4. **Reprojeção**:
   - Aplicação do mesmo sistema de referência espacial do projeto.
5. **Exportação**:
   - Salvamento dos resultados em:  
     `dedicado_Amostras/01_Pre_processing/GLAD_RADD/GLAD_processed/tile_<tile_num>.shp`

### 4.3. Processamento em Lote

Assim como no RADD, foi definida uma lista de *tiles* (`file_nums`), e o script processou automaticamente cada *tile*, gerando um arquivo `.shp` individual.

---

## 5. Consolidação dos Resultados

Com todos os *shapefiles* individuais processados, foi executado um terceiro script em R para realizar o **"bind"** (junção) dos dados:

- Todos os arquivos `.shp` dos *tiles* RADD foram unidos em um único arquivo final;
- O mesmo procedimento foi realizado para os *tiles* GLAD.

Esse processo resultou em dois *shapefiles* consolidados:
- `RADD_final.shp`
- `GLAD_final.shp`

Esses arquivos são utilizados nas etapas subsequentes de análise espacial e comparação entre os sistemas de detecção de desmatamento.

---

## 6. Estrutura de Pastas

A estrutura de diretórios utilizada no pré-processamento foi organizada da seguinte forma:

dedicado_Amostras/  
└── 01_Pre_processing/  
└── GLAD_RADD/  
├── final_data/  
│ ├── RADD.zip  
│ └── GLAD.zip  
├── RADD_processed/  
│ ├── tile_000002.shp  
│ ├── tile_000003.shp  
│ └── ...  
└── GLAD_processed/  
├── tile_000002.shp  
├── tile_000003.shp  
└── ...  

---

## 7. Considerações Finais

Os scripts apresentados garantem a reprodutibilidade e padronização do pré-processamento dos dados GLAD e RADD, assegurando:

- A consistência espacial e temporal dos alertas;
- A filtragem por níveis de confiança;
- A compatibilidade entre os sistemas;
- A geração de arquivos vetoriais prontos para análises espaciais e estatísticas.

Esses dados processados constituem a base para as etapas de análise comparativa e integração entre os sistemas de monitoramento de desmatamento.
