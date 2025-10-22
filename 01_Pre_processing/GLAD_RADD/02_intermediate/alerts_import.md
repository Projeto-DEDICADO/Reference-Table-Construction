# 🌎 Etapa de Aquisição dos Dados Brutos: Earth Map

Esta seção documenta o **procedimento manual** realizado para extrair os dados de desmatamento **RADD** (Radar-Based Deforestation Detection) e **GLAD** (Global Land Analysis & Discovery). Esses dados servirão como *labels* (rótulos) para o treinamento do modelo.

Os dados foram obtidos através da interface [**Earth Map**](https://earthmap.org/), seguindo um processo repetitivo para cada *tile* geográfico:

## Importação e Download por Sistema

### 1.  **Importação do Tile:** O arquivo `.zip` correspondente a um *tile* geográfico específico (por exemplo, `tilesL_000002.zip`) foi **importado** individualmente na plataforma Earth Map.
![image.png](attachment:b881dd27-ddde-4212-b943-93703c6b0bf0.png)
### 2.  **Habilitação dos Dados:** Para o *tile* importado, a camada de dados do sistema **RADD** foi **habilitada**.
### 3.  **Exportação:** Em seguida, os dados RADD gerados para aquele *tile* foram **baixados** (exportados).
![image.png](attachment:c376d897-0f24-4d68-ba2b-57cdd0da0c6d.png)
### 4.  **Repetição para GLAD:** O mesmo processo (habilitação e download) foi repetido para a camada de dados do sistema **GLAD** no mesmo *tile*.

## Compactação dos Dados Brutos

Após o download individual dos dados de cada *tile* para ambos os sistemas, a organização final foi a seguinte:

* **RADD:** Todos os arquivos de *tiles* RADD baixados foram compactados no arquivo **`RADD.zip`**.
* **GLAD:** Todos os arquivos de *tiles* GLAD baixados foram compactados no arquivo **`GLAD.zip`**.

Além disso, através do mesmo processo, foram baixados também os dados de **Global Drivers of Forest Loss** que contém as causas dos distúrbios florestais entre 2001 e 2024. A organização final foi a seguinte:

* **Global Drivers of Forest Loss:** Todos os arquivos de *tiles* baixados foram compactados no arquivo **`Forest_Loss.zip`**.

Estes arquivos brutos (`RADD.zip`, `GLAD.zip` e `Forest_Loss.zip`) são o ponto de partida para as análises seguintes do projeto.