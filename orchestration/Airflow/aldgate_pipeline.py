from airflow.sdk import DAG
from airflow.providers.amazon.aws.operators.glue import GlueJobOperator

with DAG(dag_id="aldgate_pipeline", schedule=None, catchup=False) as dag:

    bronze = GlueJobOperator(
        task_id="bronze",
        job_name="aldgate-bronze",
        region_name="eu-north-1"
    )

    silver = GlueJobOperator(
        task_id="silver",
        job_name="aldgate-silver",
        region_name="eu-north-1"
    )

    gold = GlueJobOperator(
        task_id="gold",
        job_name="aldgate-gold-nb",
        region_name="eu-north-1"
    )

    bronze >> silver >> gold
