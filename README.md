# nyc-yellow-taxi-analysis
# NYC Yellow Taxi Data Analysis using Databricks and Delta Lake

## Project Overview

This project analyzes one month of New York City Yellow Taxi trip data (January 2026) using **Databricks, SQL, Unity Catalog, and Delta Lake**.

The objective is to explore taxi trip patterns, identify useful insights through SQL queries, and demonstrate Delta Lake capabilities such as Time Travel and Restore.

## Technologies Used

- **Databricks:** Data processing and analytics
- **SQL:** Data querying and analysis
- **Unity Catalog:** Data organization and governance
- **Delta Lake:** Transaction history, Time Travel, and data recovery
- **GitHub:** Project documentation and version control

## Dataset

**Dataset:** NYC Yellow Taxi Trip Data – January 2026

The dataset contains taxi trip information, including:

- Pickup and drop-off timestamps
- Trip distance
- Passenger count
- Pickup and drop-off location IDs
- Fare amount
- Tip amount
- Payment type
- Total amount

The taxi zone lookup dataset was also used to map pickup location IDs to NYC boroughs.

**Main table:**

`learn_get_started_de_sapanapandey447.default.taxi_trips`

**Lookup table:**

`learn_get_started_de_sapanapandey447.default.taxi_zone_lookup`

The main table contained **3,724,889 records**.

## Data Preparation

1. Downloaded the January 2026 Yellow Taxi Parquet dataset.
2. Uploaded the dataset to Databricks.
3. Created a managed Delta table using the Databricks upload interface.
4. Uploaded the taxi zone lookup CSV as a separate table.
5. Used SQL joins to connect taxi trips with their corresponding pickup boroughs.

## SQL Analysis and Findings

### 1. Busiest Pickup Hour

**Objective:** Identify the hour with the highest number of taxi pickups.

**Methodology:**
- Extracted the hour from `tpep_pickup_datetime` using `HOUR()`.
- Grouped trips by pickup hour.
- Counted the number of trips for each hour.
- Sorted the results in descending order.

**Key Findings:**
- The busiest pickup hour was **6 PM (18:00–18:59)**, with 265,574 trips.
- The second busiest hour was 5 PM, with 252,173 trips.
- The third busiest hour was 7 PM, with 234,542 trips.
- The lowest activity was observed at 4 AM, with 28,673 trips.

**Conclusion:** Taxi demand was highest during the evening hours, particularly between 5 PM and 7 PM.

### 2. Average Fare by Borough

**Objective:** Calculate the average taxi fare for each pickup borough.

**Methodology:**
- Joined the taxi trips table with the taxi zone lookup table.
- Used `PULocationID` and `LocationID` as join keys.
- Calculated average fare using `AVG()`.
- Grouped results by borough.

**Key Findings:**

| Borough / Location | Average Fare ($) | Total Trips |
|---|---:|---:|
| EWR | 89.73 | 486 |
| N/A | 87.74 | 1,539 |
| Queens | 45.22 | 344,823 |
| Staten Island | 41.41 | 486 |
| Bronx | 32.49 | 36,886 |
| Brooklyn | 30.85 | 155,668 |
| Manhattan | 17.48 | 3,180,603 |

**Conclusion:**
- Among the five NYC boroughs, Queens had the highest average fare at $45.22.
- Manhattan had the lowest average fare at $17.48.
- Manhattan recorded the highest number of trips, with 3,180,603.
- EWR and N/A were retained in the results but are not regular NYC borough categories.

### 3. Top 10 Longest Trips

**Objective:** Identify the ten longest taxi trips based on trip distance.

**Methodology:**
- Selected pickup time, drop-off time, trip distance, and fare amount.
- Excluded zero and negative trip distances.
- Applied an exploratory upper distance limit of 100 miles to filter extreme values.
- Excluded zero and negative fares.
- Sorted trips by distance in descending order.
- Selected the top ten records.

**Key Findings:**

| Rank | Distance (Miles) | Fare ($) |
|---:|---:|---:|
| 1 | 99.93 | 601.50 |
| 2 | 99.50 | 283.64 |
| 3 | 98.96 | 550.00 |
| 4 | 98.64 | 500.00 |
| 5 | 97.79 | 545.50 |
| 6 | 96.61 | 350.00 |
| 7 | 95.56 | 634.40 |
| 8 | 95.44 | 569.30 |
| 9 | 95.10 | 39.50 |
| 10 | 94.80 | 20.50 |

**Conclusion:** The longest trip in the filtered results covered 99.93 miles. Filtering helped remove extreme distance values and records with non-positive fares. Further validation would be needed to confirm the validity of every trip.

### 4. Tip Percentage by Payment Type

**Objective:** Analyze the average tip percentage across different payment methods.

**Methodology:**
- Grouped trips by `payment_type`.
- Calculated tip percentage using tip amount divided by fare amount, multiplied by 100.
- Excluded records with zero or negative fares.
- Calculated the average tip percentage for each payment type.

**Key Findings:**

| Payment Type | Average Tip (%) | Total Trips |
|---:|---:|---:|
| 1 | 25.52 | 2,249,457 |
| 0 | 1.75 | 1,087,491 |
| 3 | 0.01 | 12,005 |
| 2 | 0.00 | 304,203 |
| 4 | 0.00 | 30,188 |

**Conclusion:** Payment type 1 recorded the highest average tip percentage at 25.52%. Payment type 0 recorded an average of 1.75%, while payment types 2 and 4 recorded no average tips.

### 5. Daily Trip Count

**Objective:** Analyze the daily taxi trip volume throughout January 2026.

**Methodology:**
- Extracted the date from the pickup timestamp using `DATE()`.
- Filtered records to include January 1 through January 31, 2026.
- Grouped trips by date.
- Counted trips for each day.

**Key Findings:**
- Busiest day: **January 30, 2026**, with 153,101 trips.
- Lowest activity: **January 25, 2026**, with 44,858 trips.
- A noticeable decrease in trip volume occurred on January 25 and January 26.

**Conclusion:** Daily taxi demand varied throughout the month, with January 30 recording the highest trip volume.

## Delta Lake Time Travel and Restore

An important part of this project was demonstrating Delta Lake's ability to maintain historical table versions and recover data after an incorrect update.

### Step 1: Inspect Table History

Used:

`DESCRIBE HISTORY`

The original table was recorded as Version 0.

### Step 2: Perform an Intentional Update

Executed an update to change the fare amount to 999 for records where `VendorID = 1`.

This affected **710,425 rows** and created Version 1.

### Step 3: Inspect Historical Data

Used Delta Lake Time Travel:

`VERSION AS OF 0`

This retrieved the original fare values before the intentional update.

### Step 4: Restore the Original Table

Executed:

`RESTORE TABLE ... TO VERSION AS OF 0`

This restored the table to its original state and created Version 3.

### Final Delta Table History

| Version | Operation | Description |
|---:|---|---|
| 0 | CREATE TABLE AS SELECT | Original table creation |
| 1 | UPDATE | Intentional fare modification |
| 2 | OPTIMIZE | Delta table optimization |
| 3 | RESTORE | Recovery of original data |

**Verification:** After restoration, the original fare values were successfully retrieved.

**Conclusion:** Delta Lake provides reliable data versioning and recovery capabilities. Time Travel allows access to previous table versions, while RESTORE helps recover data after accidental modifications.

## Project Structure

```text
nyc-yellow-taxi-analysis/
│
├── README.md
│
├── sql/
│   ├── 01_busiest_pickup_hour.sql
│   ├── 02_average_fare_by_borough.sql
│   ├── 03_top_10_longest_trips.sql
│   ├── 04_tip_percentage_by_payment_type.sql
│   ├── 05_daily_trip_count.sql
│   └── 06_delta_time_travel_restore.sql
│
└── screenshots/
    ├── table_creation.png
    ├── sql_results/
    ├── delta_history.png
    ├── time_travel.png
    └── restore_verification.png
```

## Key Learnings

Through this project, I gained practical experience with:

- Uploading and managing Parquet and CSV datasets in Databricks.
- Creating managed Delta tables using Unity Catalog.
- Writing SQL queries for aggregation, filtering, sorting, and joins.
- Analyzing large datasets to identify trends and patterns.
- Identifying data-quality issues and applying basic filtering.
- Understanding Delta Lake transaction history.
- Using Time Travel to query historical data.
- Restoring a Delta table to a previous version.

## Author

**Sapana Pandey**

GitHub: [@sapanaaa](https://github.com/sapanaaa)

---

*This project was completed as part of a hands-on data engineering assignment using Databricks and Delta Lake.*
