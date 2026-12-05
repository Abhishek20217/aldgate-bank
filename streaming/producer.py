import csv
import json
import time
from datetime import datetime
from kafka import KafkaProducer


def event_time(row):
    for fmt in ("%Y-%m-%d %H:%M:%S", "%d/%m/%Y %H:%M"):
        try:
            return datetime.strptime(row["transaction_ts"], fmt)
        except ValueError:
            pass
    return datetime.min


producer = KafkaProducer(
    bootstrap_servers="localhost:9092",
    key_serializer=str.encode,
    value_serializer=lambda row: json.dumps(row).encode()
)

with open("/app/transactions.csv") as file:
    rows = sorted(csv.DictReader(file), key=event_time)

for row in rows:
    producer.send("transactions", key=row["account_id"], value=row)
    time.sleep(0.001)

producer.flush()
print("Sent", len(rows))