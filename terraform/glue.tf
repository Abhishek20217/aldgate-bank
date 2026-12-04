# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform
resource "aws_glue_job" "silver" {
  connections = []
  default_arguments = {
    "--TempDir"                 = "s3://aws-glue-assets-<ACCOUNT_ID>-eu-north-1/temporary/"
    "--conf"                    = "spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions --conf spark.sql.catalog.glue_catalog=org.apache.iceberg.spark.SparkCatalog --conf spark.sql.catalog.glue_catalog.catalog-impl=org.apache.iceberg.aws.glue.GlueCatalog --conf spark.sql.catalog.glue_catalog.io-impl=org.apache.iceberg.aws.s3.S3FileIO --conf spark.sql.catalog.glue_catalog.warehouse=s3://aldgate-bank-abhi/warehouse/ --conf spark.sql.catalog.glue_catalog.glue.skip-name-validation=true"
    "--datalake-formats"        = "iceberg"
    "--enable-glue-datacatalog" = ""
    "--enable-job-insights"     = "false"
    "--enable-metrics"          = ""
    "--job-language"            = "python"
    library-set                 = "analytics"
  }
  description               = ""
  glue_version              = "5.0"
  job_mode                  = "NOTEBOOK"
  job_run_queuing_enabled   = false
  maintenance_window        = ""
  max_retries               = 0
  name                      = "aldgate-silver"
  non_overridable_arguments = {}
  number_of_workers         = 2
  region                    = "eu-north-1"
  role_arn                  = "arn:aws:iam::<ACCOUNT_ID>:role/aldgate-glue-role"
  security_configuration    = ""
  tags                      = {}
  timeout                   = 480
  worker_type               = "G.1X"
  command {
    name            = "glueetl"
    python_version  = "3"
    script_location = "s3://aws-glue-assets-<ACCOUNT_ID>-eu-north-1/scripts/aldgate-silver.py"
  }
  execution_property {
    max_concurrent_runs = 1
  }
}

# __generated__ by Terraform
resource "aws_glue_job" "gold" {
  connections = []
  default_arguments = {
    "--TempDir"                 = "s3://aws-glue-assets-<ACCOUNT_ID>-eu-north-1/temporary/"
    "--conf"                    = "spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions --conf spark.sql.catalog.glue_catalog=org.apache.iceberg.spark.SparkCatalog --conf spark.sql.catalog.glue_catalog.catalog-impl=org.apache.iceberg.aws.glue.GlueCatalog --conf spark.sql.catalog.glue_catalog.io-impl=org.apache.iceberg.aws.s3.S3FileIO --conf spark.sql.catalog.glue_catalog.warehouse=s3://aldgate-bank-abhi/warehouse/ --conf spark.sql.catalog.glue_catalog.glue.skip-name-validation=true"
    "--datalake-formats"        = "iceberg"
    "--enable-glue-datacatalog" = ""
    "--enable-job-insights"     = "false"
    "--enable-metrics"          = ""
    "--job-language"            = "python"
    library-set                 = "analytics"
  }
  description               = ""
  glue_version              = "5.0"
  job_mode                  = "NOTEBOOK"
  job_run_queuing_enabled   = false
  maintenance_window        = ""
  max_retries               = 0
  name                      = "aldgate-gold-nb"
  non_overridable_arguments = {}
  number_of_workers         = 2
  region                    = "eu-north-1"
  role_arn                  = "arn:aws:iam::<ACCOUNT_ID>:role/aldgate-glue-role"
  security_configuration    = ""
  tags                      = {}
  timeout                   = 480
  worker_type               = "G.1X"
  command {
    name            = "glueetl"
    python_version  = "3"
    script_location = "s3://aws-glue-assets-<ACCOUNT_ID>-eu-north-1/scripts/aldgate-gold-nb.py"
  }
  execution_property {
    max_concurrent_runs = 1
  }
}

# __generated__ by Terraform
resource "aws_glue_job" "bronze" {
  connections = []
  default_arguments = {
    "--TempDir"                 = "s3://aws-glue-assets-<ACCOUNT_ID>-eu-north-1/temporary/"
    "--conf"                    = "spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions --conf spark.sql.catalog.glue_catalog=org.apache.iceberg.spark.SparkCatalog --conf spark.sql.catalog.glue_catalog.catalog-impl=org.apache.iceberg.aws.glue.GlueCatalog --conf spark.sql.catalog.glue_catalog.io-impl=org.apache.iceberg.aws.s3.S3FileIO --conf spark.sql.catalog.glue_catalog.warehouse=s3://aldgate-bank-abhi/warehouse/ --conf spark.sql.catalog.glue_catalog.glue.skip-name-validation=true"
    "--datalake-formats"        = "iceberg"
    "--enable-glue-datacatalog" = ""
    "--enable-job-insights"     = "false"
    "--enable-metrics"          = ""
    "--job-language"            = "python"
    library-set                 = "analytics"
  }
  description               = ""
  glue_version              = "5.0"
  job_mode                  = "NOTEBOOK"
  job_run_queuing_enabled   = false
  maintenance_window        = ""
  max_retries               = 0
  name                      = "aldgate-bronze"
  non_overridable_arguments = {}
  number_of_workers         = 2
  region                    = "eu-north-1"
  role_arn                  = "arn:aws:iam::<ACCOUNT_ID>:role/aldgate-glue-role"
  security_configuration    = ""
  tags                      = {}
  timeout                   = 480
  worker_type               = "G.1X"
  command {
    name            = "glueetl"
    python_version  = "3"
    script_location = "s3://aws-glue-assets-<ACCOUNT_ID>-eu-north-1/scripts/aldgate-bronze.py"
  }
  execution_property {
    max_concurrent_runs = 1
  }
}
