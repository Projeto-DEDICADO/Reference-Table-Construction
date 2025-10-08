# 🌿 DEDICADO - Amostras de Referência para Treinamento

**Repositório dedicado ao processamento, validação e armazenamento das amostras de referência (Ground Truth) para o treinamento dos algoritmos do Sistema DEDICADO.**

## 💡 Objetivo deste Repositório

O principal objetivo deste repositório é garantir a **qualidade e a rastreabilidade** do *dataset* utilizado para desenvolver os algoritmos de detecção de distúrbios florestais.

As amostras aqui processadas representam o **Distúrbio Confirmado** e o **Não-Distúrbio** nas regiões da **Amazônia Legal Brasileira (ALB)** e **Cerrado**, servindo como base fundamental para o treinamento do modelo final.

---

## 🛠️ Stack Tecnológico

Todo o processamento de dados espaciais (Raster e Vetorial) é realizado na linguagem **R**, utilizando pacotes de alta performance:

| Pacote R | Funcionalidade Principal |
| :--- | :--- |
| **`terra`** | Manipulação e análise de dados **Raster** e particionamento de grandes *tiles*. |
| **`sf`** | Manipulação e validação de dados **Vetoriais** (fronteiras da ALB, geometrias dos sistemas de referência). |
| **`tidyverse`** | Suporte para manipulação e estruturação dos metadados das amostras. |

---

## 📝 Etapas do Workflow de Coleta e Validação

O processamento segue um fluxo rigoroso para harmonizar e validar os dados de diferentes fontes de monitoramento, garantindo a seleção de amostras de alta confiança.

### 1. Preparação e Harmonização de Dados

1.  **Aquisição e Particionamento:** Grandes *tiles* de imagens são baixados e intersectados com a fronteira da ALB.
2.  **Coleta dos Sistemas:** Dados de detecção dos sistemas **GLAD** e **RADD** são baixados para cada *tile*.
3.  **Divisão Inteligente:** Para gerenciamento eficiente de memória e processamento, os *tiles* são subdivididos sequencialmente em **Subtiles (tile/4)** e **Subsubtiles (subtile/4)**. Isso resulta em 16 imagens por *tile* por sistema.
4.  **Harmonização de Resolução:** Os dados **GLAD/RADD** são transformados para serem espacialmente compatíveis com os dados do **PRODES** e **DETER**.

### 2. Validação Cruzada (Cross-Validation)

O coração do processo é a validação cruzada entre os sistemas de monitoramento, realizada no nível do **Subsubtile**:

1.  **Grade de Análise:** Cada *subsubtile* é dividido em 100 partes (células de validação).
2.  **Identificação de Distúrbios:** Comparamos a união **(GLAD + RADD)** com a união **(PRODES + DETER)** em cada célula.
3.  **Regras de Confirmação:**
    * **Distúrbio Confirmado (Alta Confiança):** Locais onde todos os 4 sistemas (ou PRODES/DETER) encontram distúrbio.
    * **Verificação de Discrepância:** Locais onde **GLAD + RADD** encontram distúrbio, mas **PRODES + DETER** não encontram. Estes casos são marcados para verificação de falso positivo ou distúrbio real não mapeado.

### 3. Amostragem Final (Output)

O algoritmo de amostragem final seleciona aleatoriamente e com base em critérios de confirmação:

* **3 Amostras de Distúrbio** (alta confiança) por seção de *subsubtile*.
* **3 Amostras de Não-Distúrbio** por seção de *subsubtile*.

Essas amostras compõem o *dataset* final para o treinamento do modelo.

---

## 📁 Estrutura do Repositório (Em Breve)

A estrutura de pastas será organizada para refletir o fluxo de trabalho:
