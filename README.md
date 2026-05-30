# iFood Case — NYC Taxi Data Pipeline

Solução em Databricks + S3 para ingestão, tratamento e disponibilização analítica dos dados de viagens de táxi de Nova York.

## Visão geral

O pipeline foi construído com a seguinte arquitetura:

1. **Landing zone / raw**: arquivos originais em Parquet armazenados no S3.
2. **Silver**: dados tratados com PySpark, normalizados e persistidos em Delta Lake no S3.
3. **Consumo analítico**: tabela Delta exposta para consultas via SQL no Databricks.

A solução utiliza:

* **Databricks** para orquestração e processamento
* **PySpark** para transformação de dados
* **S3** como camada de armazenamento
* **Delta Lake** como formato da camada de consumo
* **Databricks SQL** para consulta analítica

## Estrutura do repositório

```text
ifood-case/
├─ src/
│  ├─ extract_taxi.ipynb
│  └─ process_silver.ipynb
├─ analysis/
│  └─ answers.sql
├─ README.md
└─ requirements.txt
```

## Arquitetura da solução

```text
NYC TLC public files
        ↓
Databricks Job
        ↓
Landing zone (S3 / Volumes)
        ↓
PySpark transformations
        ↓
Silver layer (Delta no S3)
        ↓
Databricks SQL / SQL Editor
```

### Camada raw / landing zone

* Os arquivos originais foram baixados do site da NYC TLC.
* Os arquivos de **yellow taxi** e **green taxi** foram organizados em diretórios por ano e mês.
* Essa camada preserva os dados brutos para rastreabilidade.

### Camada silver

A camada silver foi construída com PySpark e contém apenas as colunas necessárias para análise:

* `taxi_type`
* `VendorID`
* `passenger_count`
* `total_amount`
* `tpep_pickup_datetime`
* `tpep_dropoff_datetime`
* `dt_processamento`

Tratamentos aplicados:

* normalização entre arquivos yellow e green
* padronização de nomes de colunas
* conversão de tipos
* preenchimento de nulos em campos numéricos com `0`
* remoção de registros com `VendorID` nulo
* particionamento por `dt_processamento`

## Execução

### 1. Criar o volume externo no Databricks

A camada raw foi armazenada em um volume externo apontando para o S3.

### 2. Rodar a ingestão da raw

O script `src/extract_taxi.py` realiza o download dos arquivos originais e persiste na landing zone.

### 3. Rodar o processamento da silver

O script `src/process_silver.py` lê os arquivos da raw, aplica as transformações e grava a camada silver em Delta no S3.

### 4. Criar a tabela SQL

A tabela Delta foi exposta para consulta analítica via Databricks SQL.

## Consultas analíticas

As respostas das perguntas do desafio estão em `analysis/answers.sql`.

## Perguntas respondidas

### 1. Qual a média de valor total (`total_amount`) recebido em um mês considerando todos os yellow táxis da frota?

```sql
SELECT
    YEAR(tpep_pickup_datetime) AS ano,
    MONTH(tpep_pickup_datetime) AS mes,
    AVG(total_amount) AS media_total_amount
FROM silver.default.taxi
WHERE taxi_type = 'yellow'
GROUP BY
    YEAR(tpep_pickup_datetime),
    MONTH(tpep_pickup_datetime)
ORDER BY
    ano,
    mes;
```

### 2. Qual a média de passageiros (`passenger_count`) por cada hora do dia que pegaram táxi no mês de maio considerando todos os táxis da frota?

```sql
SELECT
    HOUR(tpep_pickup_datetime) AS hora_dia,
    AVG(passenger_count) AS media_passageiros
FROM silver.default.taxi
WHERE YEAR(tpep_pickup_datetime) = 2023
  AND MONTH(tpep_pickup_datetime) = 5
GROUP BY HOUR(tpep_pickup_datetime)
ORDER BY hora_dia;
```

## Decisões técnicas

### Por que Databricks?

O Databricks foi usado por permitir processamento com PySpark, orquestração de jobs e consulta SQL no mesmo ambiente.

### Por que Delta Lake?

Delta Lake foi escolhido para a camada de consumo por oferecer melhor suporte a consultas analíticas, além de permitir uma organização mais robusta da tabela.

### Por que particionar por `dt_processamento`?

A partição por `dt_processamento` ajuda na rastreabilidade da carga e facilita futuras execuções incrementais.

### Como seria em um cenário contínuo?

Em produção, o pipeline poderia ser parametrizado por data de execução, permitindo cargas incrementais em vez de sobrescrita total.

## Observações finais

* A solução usa **PySpark** em etapa de transformação.
* A raw preserva os arquivos originais.
* A silver está pronta para consumo por SQL.
* O pipeline foi configurado como **on-demand** para atender ao escopo do desafio.

## Requisitos

* Databricks workspace
* Acesso ao S3
* Permissões para criar volume externo e tabela Delta

## Autor

Vitor Roza
