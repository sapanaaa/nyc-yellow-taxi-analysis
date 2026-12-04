
-- =====================================================
-- NYC Yellow Taxi Data Analysis
-- Dataset: January 2026
-- Platform: Databricks SQL
-- =====================================================


-- Query 1: Find the busiest pickup hour

SELECT
    HOUR(tpep_pickup_datetime) AS pickup_hour,
    COUNT(*) AS total_trips
FROM learn_get_started_de_sapanapandey447.default.taxi_trips
GROUP BY HOUR(tpep_pickup_datetime)
ORDER BY total_trips DESC;


-- Query 2: Calculate average fare by borough

SELECT
    z.Borough,
    ROUND(AVG(t.fare_amount), 2) AS average_fare,
    COUNT(*) AS total_trips
FROM learn_get_started_de_sapanapandey447.default.taxi_trips AS t
JOIN learn_get_started_de_sapanapandey447.default.taxi_zone_lookup AS z
    ON t.PULocationID = z.LocationID
WHERE z.Borough <> 'Unknown'
  AND t.tpep_pickup_datetime >= '2026-01-01'
  AND t.tpep_pickup_datetime < '2026-02-01'
GROUP BY z.Borough
ORDER BY average_fare DESC;


-- Query 3: Find the top 10 longest trips

SELECT
    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    trip_distance,
    fare_amount
FROM learn_get_started_de_sapanapandey447.default.taxi_trips
WHERE trip_distance > 0
  AND trip_distance <= 100
  AND fare_amount > 0
ORDER BY trip_distance DESC
LIMIT 10;


-- Query 4: Calculate average tip percentage by payment type

SELECT
    payment_type,
    ROUND(
        AVG(
            CASE
                WHEN fare_amount > 0
                THEN (tip_amount / fare_amount) * 100
            END
        ), 2
    ) AS average_tip_percentage,
    COUNT(*) AS total_trips
FROM learn_get_started_de_sapanapandey447.default.taxi_trips
WHERE fare_amount > 0
GROUP BY payment_type
ORDER BY average_tip_percentage DESC;


-- Query 5: Calculate daily trip count

SELECT
    DATE(tpep_pickup_datetime) AS trip_date,
    COUNT(*) AS total_trips
FROM learn_get_started_de_sapanapandey447.default.taxi_trips
WHERE tpep_pickup_datetime >= '2026-01-01'
  AND tpep_pickup_datetime < '2026-02-01'
GROUP BY DATE(tpep_pickup_datetime)
ORDER BY trip_date;
