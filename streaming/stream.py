from pyspark.sql import SparkSession
from pyspark.sql.functions import col, from_json, coalesce, try_to_timestamp, to_date, trim, upper, lit, expr, window, count

spark = SparkSession.builder.appName("aldgate-stream").getOrCreate()
spark.sparkContext.setLogLevel("ERROR")
spark.conf.set("spark.sql.shuffle.partitions", "3")

schema = "transaction_id string, account_id string, transaction_ts string, channel string, merchant_id string, amount string, currency string, status string"

# 1. Read from Kafka
raw = spark.readStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", "localhost:9092") \
    .option("subscribe", "transactions") \
    .option("startingOffsets", "earliest") \
    .load()

# 2. Turn the JSON message into columns and clean them
txn = raw \
    .select(from_json(col("value").cast("string"), schema).alias("t")) \
    .select("t.*") \
    .withColumn("txn_ts", coalesce(try_to_timestamp(col("transaction_ts"), lit("yyyy-MM-dd HH:mm:ss")), try_to_timestamp(col("transaction_ts"), lit("dd/MM/yyyy HH:mm")))) \
    .withColumn("amount", expr("try_cast(amount as decimal(18,2))")) \
    .withColumn("currency", upper(trim(col("currency")))) \
    .withColumn("status", upper(trim(col("status"))))

# 3. Keep valid rows and remove duplicates
valid = txn \
    .filter((col("account_id") != "") & (col("amount") > 0) & col("currency").isin("GBP", "EUR", "USD", "INR")) \
    .filter(to_date(col("txn_ts")) <= "2026-11-01") \
    .withWatermark("txn_ts", "10 minutes") \
    .dropDuplicates(["transaction_id", "account_id", "txn_ts", "channel", "merchant_id", "amount", "currency", "status"])

# 4. Large value alert
large_value = valid \
    .filter((col("status") == "COMPLETED") & (col("currency") == "GBP") & (col("amount") >= 10000)) \
    .select("transaction_id", "account_id", "txn_ts", "amount")

# 5. Rapid activity alert
rapid_activity = valid \
    .groupBy(window(col("txn_ts"), "10 minutes"), col("account_id")) \
    .agg(count("*").alias("txn_count")) \
    .filter(col("txn_count") >= 5)

# 6. Run both alerts and print them
for name, alerts in [("LARGE_VALUE", large_value), ("RAPID_ACTIVITY", rapid_activity)]:
    print("=====", name, "=====", flush=True)
    alerts.writeStream \
        .queryName(name) \
        .format("console") \
        .outputMode("append") \
        .option("truncate", "false") \
        .option("numRows", 50) \
        .trigger(availableNow=True) \
        .start() \
        .awaitTermination()