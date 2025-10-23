# PRODES & DETER Subproject

This subproject processes deforestation alert data from the **PRODES** and **DETER** programs, obtained from [TerraBrasilis (INPE)](https://terrabrasilis.dpi.inpe.br/downloads/).

## Overview
The workflow involves:
- Downloading the official **shapefile** datasets containing forest disturbance alerts.
- Running two R scripts that adjust and standardize certain attributes, mainly related to **dates** and **years of disturbance occurrences**.
- Exporting the processed shapefiles as final `.shp` outputs for further spatial analysis and visualization.

## Outputs
The resulting files are transformed shapefiles with updated temporal attributes for both PRODES and DETER datasets.
