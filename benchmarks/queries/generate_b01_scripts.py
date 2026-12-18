from pathlib import Path
import csv

# Project paths
ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "seed_data/generated/validation/customers.csv"
OUTPUT = ROOT / "benchmarks/queries"

TABLE = "commerceiq_benchmark.ingestion_customers"

TRIALS = 3
BATCH_SIZE = 500

# Read the same source dataset for every method
with SOURCE.open(encoding="utf-8-sig", newline="") as file:
    customers = list(csv.DictReader(file))

if len(customers) != 2000:
    raise ValueError("Expected exactly 2000 customer records.")


# Convert text safely into MySQL-compatible values
def sql_value(value):

    if value is None or value == r"\N":
        return "NULL"

    encoded = value.encode("utf-8").hex()

    return f"CONVERT(UNHEX('{encoded}') USING utf8mb4)"


# Build a SQL value tuple
def customer_values(row):

    return "(" + ", ".join([
        str(int(row["customer_id"])),
        sql_value(row["full_name"]),
        sql_value(row["email"]),
        sql_value(row["phone"]),
        sql_value(row["created_at"])
    ]) + ")"


values = [customer_values(row) for row in customers]

insert_prefix = f"""
INSERT INTO {TABLE}
(customer_id, full_name, email, phone, created_at)
VALUES
"""

# Method 1: Individual INSERT
individual = [
    insert_prefix + value + ";"
    for value in values
]

# Method 2: Batch INSERT
batch = [
    insert_prefix
    + ",\n".join(values[i:i + BATCH_SIZE])
    + ";"
    for i in range(0, len(values), BATCH_SIZE)
]

# Method 3: Bulk loading
bulk = [r"""
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/CommerceIQ_validation/customers.csv'
INTO TABLE commerceiq_benchmark.ingestion_customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, full_name, email, phone, created_at);
"""]


def generate_benchmark(filename, method, statements):

    script = [
        "-- CommerceIQ Benchmark B01",
        f"-- Method: {method}",
        "USE commerceiq_benchmark;",
        "SET SESSION autocommit = 1;",
        "SET SESSION foreign_key_checks = 1;",
        "SET SESSION unique_checks = 1;"
    ]

    for trial in range(1, TRIALS + 1):

        script.extend([
            f"-- Trial {trial}",

            # Reset ONLY the dedicated benchmark table
            f"TRUNCATE TABLE {TABLE};",

            # Start timing before transaction
            "SET @start_time = NOW(6);",
            "START TRANSACTION;"
        ])

        script.extend(statements)

        script.extend([
            "COMMIT;",
            f"""
SET @elapsed_{trial} =
    TIMESTAMPDIFF(MICROSECOND, @start_time, NOW(6))
    / 1000.0;
""",
            f"""
SET @rows_{trial} = (
    SELECT COUNT(*) FROM {TABLE}
);
"""
        ])

    result_queries = []

    for trial in range(1, TRIALS + 1):

        result_queries.append(f"""
SELECT
    '{method}' AS method,
    {trial} AS trial,
    @rows_{trial} AS records_loaded,
    ROUND(@elapsed_{trial}, 3) AS elapsed_ms,
    ROUND(
        @rows_{trial} * 1000
        / NULLIF(@elapsed_{trial}, 0), 2
    ) AS rows_per_second,
    CASE
        WHEN @rows_{trial} = 2000 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
""")

    script.append(
        "\nUNION ALL\n".join(result_queries) + ";"
    )

    path = OUTPUT / filename

    # Do not overwrite existing benchmark scripts
    with path.open("x", encoding="utf-8") as file:
        file.write("\n".join(script))

    print(f"Created: {path.name}")


files = [
    ("B01_02_individual_insert.sql", "INDIVIDUAL_INSERT", individual),
    ("B01_03_batch_insert.sql", "BATCH_INSERT", batch),
    ("B01_04_bulk_loading.sql", "BULK_LOADING", bulk)
]

if any((OUTPUT / filename).exists() for filename, _, _ in files):
    raise FileExistsError("Benchmark scripts already exist.")

for filename, method, statements in files:
    generate_benchmark(filename, method, statements)

print("All benchmark scripts generated successfully.")