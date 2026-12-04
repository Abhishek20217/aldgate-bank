# Aldgate file check, deployed from GitHub

import re
from urllib.parse import unquote_plus

import boto3

s3 = boto3.client("s3")

headers = {
    "accounts": "account_id,customer_id,account_type,currency,open_date,account_status",
    "customers": "customer_id,first_name,last_name,email,national_id,date_of_birth,city,postcode,updated_at",
    "fx_rates": "rate_date,currency,rate_to_gbp",
    "ledger": "ledger_id,transaction_id,account_id,amount,currency,posted_date",
    "merchants": "merchant_id,merchant_name,category,country",
    "settlements": "settlement_id,transaction_id,gross_amount,fee_amount,net_amount,currency,settlement_date",
    "transactions": "transaction_id,account_id,transaction_ts,channel,merchant_id,amount,currency,status",
}


def check_file(bucket, key):
    match = re.fullmatch(r"landing/(\w+)/\1_\d{4}-\d{2}-\d{2}(_to_\d{2})?\.csv", key)
    if not match or match.group(1) not in headers:
        return "invalid_file_name"

    body = s3.get_object(Bucket=bucket, Key=key)["Body"]
    first_line = next(body.iter_lines(), b"").decode("utf-8-sig").strip()

    if first_line != headers[match.group(1)]:
        return "invalid_header"

    return "valid"


def lambda_handler(event, context):
    results = []

    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = unquote_plus(record["s3"]["object"]["key"])
        result = {"file": key, "status": check_file(bucket, key)}
        print(result)
        results.append(result)

    return results
