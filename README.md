# 🛰️ Sistema DEDICADO

**Detecção de Distúrbios Florestais Com Algoritmos Desenvolvidos para Séries Temporais de Imagens de Observação da Terra**
<img width="719" height="618" alt="image" src="https://github.com/user-attachments/assets/4160cbc8-0a22-4de7-8888-080534b05270" />

## 💡 Visão Geral e Objetivo

O **Sistema DEDICADO** é uma iniciativa de pesquisa e desenvolvimento focada em aprimorar o **Monitoramento Ambiental** por meio da aplicação de técnicas avançadas de **Sensoriamento Remoto** e **Inteligência Artificial**.

### 🎯 Missão Principal

Desenvolver e implementar algoritmos robustos para a **detecção automática de distúrbios florestais em tempo quase real** nas regiões da **Amazônia Legal Brasileira (ALB)** e **Cerrado**. O projeto foca em utilizar padrões espaciais e temporais complexos para produzir **alertas florestais com alta acurácia**.

---

## 🛠️ Foco Técnico e Tecnologias

Este projeto opera na interseção de diversas áreas de ponta, lidando com o processamento de grandes volumes de dados de observação da Terra (**Big Data**):

| Categoria | Termos-Chave |
| :--- | :--- |
| **Domínio** | Monitoramento Ambiental, Detecção de Distúrbios Florestais |
| **Dados** | **Séries Temporais** de Imagens de Satélites, **Cubos de Dados Prontos para Análise (ARD)** |
| **Métodos** | **Inteligência Artificial**, Aprendizado de Máquina, **Sensoriamento Remoto** |

---

## 📝 Etapas de Desenvolvimento

O desenvolvimento e a implementação do Sistema DEDICADO seguem um rigoroso plano de trabalho:

1.  **Coleta de Amostras de Referência:** Coletar amostras de referências para treinamento de algoritmos, representando diferentes distúrbios, localidades e períodos.
2.  **Avaliação de Sistemas Atuais:** Avaliar sistemas de referência (PRODES, DETER, RADD e GLAD) em relação à acurácia, sensores e métodos utilizados.
3.  **Otimização de Parâmetros:** Testar diferentes resoluções espaciais, temporais e espectrais, tecnologias de sensores e informações de contexto em arquiteturas hierárquicas.
4.  **Seleção de Métodos:** Identificar e testar métodos com potencial de **detecção automática em tempo real** utilizando as amostras de treinamento.
5.  **Implementação do Algoritmo:** Desenvolver o algoritmo final, implementando o método com o **melhor custo-benefício** entre alta acurácia e performance computacional.
6.  **Disponibilização e Documentação:** Elaborar documentações detalhadas e disponibilizar os algoritmos em **código aberto** em repositórios do INPE, com informações sobre incertezas por região, estação e tipo de distúrbio.

---

### 📝 Etapa 1: Coleta e Processamento de Amostras de Referência

A fase inicial visa construir um *dataset* robusto de referências (com e sem distúrbios) para o treinamento dos algoritmos, utilizando e comparando dados de múltiplas fontes oficiais.

#### 1.1. Fluxo de Trabalho e Processamento de Dados (R Workflow)

O processo de coleta e validação é complexo, envolvendo a harmonização de diferentes resoluções e formatos de dados de sensoriamento remoto:

| Ação | Ferramentas/Pacotes R | Descrição Detalhada |
| :--- | :--- | :--- |
| **Aquisição Inicial** | `terra`, APIs (e.g., STAC) | Dividir a área de estudo (Amazônia e Cerrado) em grandes *tiles* (mosaicos) de imagens. Baixar os dados brutos e realizar a intersecção com a fronteira da Amazônia Legal Brasileira (ALB). |
| **Coleta de Referência** | `terra`, `sf` | Para cada *tile* principal, baixar as informações de detecção dos sistemas **GLAD** e **RADD** na área interna do *tile*. |
| **Harmonização de Dados** | `terra` | Transformar e reamostrar os *tiles* **GLAD/RADD** para formatos e resoluções compatíveis com os sistemas **PRODES/DETER**. |
| **Divisão Inteligente** | Scripts R customizados | Para evitar problemas de memória com *tiles* muito grandes, o processamento será particionado: **1. Tiles** $\rightarrow$ **2. Subtiles (tile/4)** $\rightarrow$ **3. Subsubtiles (subtile/4)**. Ao final, teremos 16 imagens (*subsubtiles*) por *tile* por sistema. |
| **Carregamento PRODES/DETER** | Bibliotecas R específicas | Carregar os dados consolidados dos sistemas **PRODES** e **DETER** disponíveis, geralmente em formatos vetoriais (`sf`). |

#### 1.2. Algoritmo de Validação e Amostragem

A comparação dos sistemas é realizada no nível do *subsubtile* para garantir a precisão espacial da referência:

1.  **Comparação por Seção:** Cada *subsubtile* é dividido em 100 partes (células de validação).
2.  **Identificação de Distúrbio:** Observar e mapear os locais apontados como distúrbios pela união **(GLAD + RADD)** e pela união **(PRODES + DETER)**.
3.  **Regras de Classificação:**
    * **Distúrbio Confirmado (Alta Confiança):** Locais onde os 4 sistemas encontram distúrbio **OU** onde **PRODES + DETER** encontram distúrbio e **GLAD + RADD** não encontram.
    * **Verificação de Falso Positivo:** Locais onde **GLAD + RADD** encontram distúrbio, mas **PRODES + DETER** não encontram. Estes casos são submetidos a verificação manual ou semi-automática para confirmar se é um falso positivo ou um distúrbio real não mapeado pelos sistemas mais antigos.
4.  **Seleção de Amostras:** Após a verificação em todas as 100 partes do *subsubtile*, são separadas **3 amostras** onde o distúrbio foi confirmado e **3 amostras** onde o não-distúrbio (floresta intacta/estável) foi confirmado, aplicando-se este critério a todos os *subsubtiles*.

---

## 💻 Stack Tecnológico (Linguagem R)

O projeto será majoritariamente desenvolvido na linguagem **R**, utilizando pacotes essenciais para manipulação e análise de dados espaciais:

| Pacote R | Funcionalidade Principal |
| :--- | :--- |
| **`terra`** | Manipulação e análise de dados **Raster** (imagens e grades) de alta performance. |
| **`sf`** | Manipulação e análise de dados **Vetoriais** (polígonos, pontos e linhas). |
| **`mapview`** | Visualização interativa rápida de vetores e rasters sobrepostos a mosaicos de imagens base. |
| **`tidyverse`** | Conjunto de pacotes (como `dplyr` e `ggplot2`) para manipulação de dados (`data frames`) e visualização. |

---

## 🤝 Como Contribuir

Se você é pesquisador, desenvolvedor ou especialista em sensoriamento remoto, sinta-se à vontade para abrir uma *Issue* ou submeter um *Pull Request*.

## 🔗 Repositórios Relacionados

[Link para o repositório final do INPE, quando disponível]
