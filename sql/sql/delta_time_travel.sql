
-- =====================================================
-- Delta Lake Time Travel and Restore
-- Table: taxi_trips
-- =====================================================


-- Step 1: View table history

DESCRIBE HISTORY
learn_get_started_de_sapanapandey447.default.taxi_trips;


-- Step 2: Intentionally modify fare amounts

UPDATE learn_get_started_de_sapanapandey447.default.taxi_trips
SET fare_amount = 999
WHERE VendorID = 1;


-- Step 3: View historical data before the update
-- Version 0 represents the original table.

SELECT
    VendorID,
    fare_amount
FROM learn_get_started_de_sapanapandey447.default.taxi_trips
VERSION AS OF 0
WHERE VendorID = 1
LIMIT 10;


-- Step 4: Restore the table to its original state

RESTORE TABLE
learn_get_started_de_sapanapandey447.default.taxi_trips
TO VERSION AS OF 0;


-- Step 5: Verify the restored data

SELECT
    VendorID,
    fare_amount
FROM learn_get_started_de_sapanapandey447.default.taxi_trips
WHERE VendorID = 1
LIMIT 10;


-- Step 6: Verify the final table history

DESCRIBE HISTORY
learn_get_started_de_sapanapandey447.default.taxi_trips;
