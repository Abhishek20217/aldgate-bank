
# Aldgate Bank: Transaction Monitoring and Reconciliation

A data pipeline on AWS for a fictional UK bank, using **synthetic data** for 1–7 November 2026.

It checks whether transactions, ledger and card settlements agree, and flags unusual account activity.

## Architecture

```
CSV files -> S3 -> Bronze -> Silver -> Gold
             |      (AWS Glue PySpark, Apache Iceberg)
          Lambda file check

Step Functions: Bronze -> Silver -> Gold, with an SNS email on failure
```
## Tools
- **AWS:** S3, Lambda, Glue (PySpark), Glue Data Catalog, Athena, Step Functions, SNS, SSM Parameter Store
- **Table format:** Apache Iceberg
- **DevOps:** Terraform, GitHub Actions
- **Run locally in Docker:** Apache Airflow 3.4.0, Apache Kafka 4.4.0, Spark Structured Streaming
- **Reporting:** Power BI

## Pipeline
- **File check:** Lambda validates each uploaded file's name and header.
- **Bronze:** loads raw data with source file and load time. Reruns skip files already loaded.
- **Silver:** casts types, removes duplicates, quarantines invalid transactions and keeps customer address history (SCD Type 2).
- **Personal data:** national ID is hashed with a salt, email is masked and date of birth is reduced to birth year.
- **Gold:** four dimension tables and three fact tables, including reconciliation breaks and alerts.
- **Orchestration:** Step Functions runs the three Glue jobs in order.

## Results
- 100,146 raw transactions: 98,466 valid, 840 quarantined, 840 duplicates removed
- 1,605 reconciliation breaks
- 254 alerts
- Data checks for duplicate keys, nulls and unmatched accounts passed
- A forced failure test sent the SNS email

## Alert rules
- **Large value:** completed transaction of £10,000 or more
- **Structuring:** 3 or more completed transfers of £9,000 to £9,999.99 on one account in a day
- **Rapid activity:** 5 or more transactions on one account in a 10-minute window
- **Multi-country:** card transactions in 2 or more merchant countries within one clock hour

## Screenshots

### Successful pipeline run
![Successful run](Screenshots/portfolio%20success.png)

### Failure test
![Failed run](Screenshots/pipeline%20failure%20test%20graph.png)

![Failure email](Screenshots/pipeline%20failure%20inbox%20message.jpeg)

### Gold results
![Gold results](Screenshots/gold_results.png)

### CI/CD runs
![CI/CD runs](Screenshots/cicd_runs.png)

### Successful checks and deploy
![CI/CD deploy](Screenshots/cicd-deploy.png)

### Failed test blocks the deploy
![CI/CD blocked](Screenshots/cicd_blocked.png)

### Terraform managed resources
![Terraform resources](Screenshots/terraform_resources.png)

### Airflow DAG run
![Airflow DAG run](Screenshots/Airflow_success.png)

### Streaming alerts (1 November)
![Streaming alerts](Screenshots/kafka_alerts.png)

### Alert counts in the batch pipeline match
![Batch counts](Screenshots/stream_vs_batch.png)

### Power BI: Overview
![Overview](Screenshots/overview%20page.png)

### Power BI: Reconciliation
![Reconciliation](Screenshots/Reconciliation.png)

### Power BI: Alerts
![Alerts](Screenshots/Alerts.png)

### Power BI: Data Quality
![Data Quality](Screenshots/Data%20Quality.png)

Report file: [aldgate_bank.pbix](powerbi/aldgate_bank.pbix)

## Repository
- `lambda/` file check function
- `glue/` Bronze, Silver and Gold notebooks
- `orchestration/` Step Functions definition and Airflow DAG
- `streaming/` Kafka producer and Spark streaming alerts
- `terraform/` SNS topic, S3 bucket, Glue jobs and Step Functions, imported into Terraform (account ID removed)
- `tests/` unit tests for the Lambda file check
- `.github/workflows/` CI/CD workflow
- `powerbi/` Power BI report
-  .github/workflows/` CI/CD: tests and validation on each change, then Lambda deployment from main using OIDC
  - `orchestration/Airflow/` - Airflow DAG that runs the three Glue jobs
  - - Power BI (4-page report built from the exported Gold and quarantine tables)
    - - Power BI (4-page report built from the exported Gold and quarantine tables)
