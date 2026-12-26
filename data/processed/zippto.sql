
-- =====================================================
-- PROJECT: ZIPPTO NIGHT OWL
-- PURPOSE: E-commerce Business Analysis
-- TOOL: MySQL Workbench
-- DATABASE: zippto_night_owl
-- =====================================================


-- STEP 1: Select the project database

CREATE DATABASE IF NOT EXISTS zippto_night_owl;

USE zippto_night_owl;


-- STEP 2: Create the cleaned orders table

CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR(30),
    customer_id VARCHAR(30),
    store_id VARCHAR(30),
    rider_id VARCHAR(30),
    city VARCHAR(50),
    created_at_utc DATETIME,
    source_system VARCHAR(30),
    status VARCHAR(20),
    gmv DECIMAL(10,2),
    discount DECIMAL(10,2),
    delivery_fee DECIMAL(10,2),
    promo_code VARCHAR(50),
    promised_delivery_minutes INT,
    delivered_minutes INT,
    is_test BOOLEAN,
    created_at_ist DATETIME
);


-- STEP 3: IMPORT CLEANED ORDERS
-- Run this command ONLY ONCE for a fresh, empty table.
-- Do not run again after successful import.

-- LOAD DATA LOCAL INFILE
-- 'C:/Users/chinn/OneDrive/Desktop/zippto-night-owl/data/processed/orders_cleaned.csv'
-- INTO TABLE orders
-- CHARACTER SET utf8mb4
-- FIELDS TERMINATED BY ','
-- ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n'
-- IGNORE 1 ROWS;


-- STEP 4: CHECK TOTAL ROWS

SELECT COUNT(*) AS total_orders
FROM orders;


-- STEP 5: CHECK UNIQUE ORDER IDS

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders
FROM orders;


-- STEP 6: PREVIEW THE IMPORTED DATA

SELECT *
FROM orders
LIMIT 5;
SET GLOBAL local_infile = 1;
SHOW GLOBAL VARIABLES LIKE 'local_infile';  



SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(CAST(created_at_utc AS CHAR) LIKE '0000-%') AS zero_utc_timestamps,
    SUM(created_at_utc IS NULL) AS null_utc_timestamps,
    SUM(created_at_ist IS NULL) AS null_ist_timestamps
FROM orders; 



-- Check invalid UTC timestamps by source system

SELECT
    source_system,
    COUNT(*) AS total_orders,

    SUM(
        CAST(created_at_utc AS CHAR) LIKE '0000-%'
    ) AS zero_utc_orders

FROM orders
GROUP BY source_system
ORDER BY zero_utc_orders DESC; 



-- Check available IST timestamp range by source

SELECT
    source_system,
    MIN(created_at_ist) AS first_order_ist,
    MAX(created_at_ist) AS last_order_ist,
    COUNT(*) AS total_orders
FROM orders
GROUP BY source_system;  



-- Check UTC and IST time difference for legacy POS

SELECT
    COUNT(*) AS total_records,

    SUM(
        TIMESTAMPDIFF(
            MINUTE,
            created_at_utc,
            created_at_ist
        ) = 330
    ) AS correct_ist_offset,

    SUM(
        TIMESTAMPDIFF(
            MINUTE,
            created_at_utc,
            created_at_ist
        ) <> 330
    ) AS different_offset

FROM orders
WHERE source_system = 'legacy_pos'; 



-- Check order count by city

SELECT
    city,
    COUNT(*) AS total_orders
FROM orders
GROUP BY city
ORDER BY total_orders DESC; 


-- Check city names after removing extra spaces and changing to lowercase

SELECT
    LOWER(TRIM(city)) AS cleaned_city,
    COUNT(*) AS total_orders,
    COUNT(DISTINCT city) AS original_versions
FROM orders
GROUP BY LOWER(TRIM(city))
ORDER BY total_orders DESC; 


SELECT
    LOWER(TRIM(city)) AS cleaned_city,
    COUNT(*) AS total_orders,
    COUNT(DISTINCT city) AS original_versions
FROM orders
GROUP BY LOWER(TRIM(city))
ORDER BY total_orders DESC; 



/* =========================================
   DATA QUALITY CHECK: TEST ORDERS
   Purpose: Identify test and normal orders
   ========================================= */

SELECT
    is_test,
    COUNT(*) AS total_orders
FROM orders
GROUP BY is_test
ORDER BY is_test; 


/* =========================================
   DATA QUALITY CHECK: ORDER STATUS
   Purpose: Count orders by their status
   ========================================= */

SELECT
    status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY total_orders DESC;


/* =========================================
   DATA QUALITY CHECK: REFUNDED ORDERS
   Purpose: Inspect GMV and refund-related values
   ========================================= */

SELECT
    status,
    COUNT(*) AS total_orders,
    SUM(gmv) AS total_gmv,
    SUM(discount) AS total_discount,
    SUM(delivery_fee) AS total_delivery_fee
FROM orders
WHERE status = 'REFUNDED'
GROUP BY status;


/* =========================================
   DATA QUALITY CHECK: NEGATIVE GMV
   Purpose: Identify negative GMV records
   ========================================= */

SELECT
    status,
    COUNT(*) AS negative_gmv_orders,
    SUM(gmv) AS total_negative_gmv
FROM orders
WHERE gmv < 0
GROUP BY status
ORDER BY negative_gmv_orders DESC; 


/* =========================================
   DATA QUALITY CHECK: DUPLICATE ORDERS
   Purpose: Find duplicate order IDs
   ========================================= */

SELECT
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_rows
FROM orders;



/* =========================================
   DATA QUALITY CHECK: ORDER TIME
   Purpose: Count orders by hour in IST
   ========================================= */

SELECT
    HOUR(created_at_ist) AS order_hour,
    COUNT(*) AS total_orders
FROM orders
GROUP BY HOUR(created_at_ist)
ORDER BY order_hour; 



/* =========================================
   NIGHT OWL ANALYSIS: DAY VS NIGHT
   Night: 00:00 to before 04:00 IST
   Day:   04:00 to before 24:00 IST
   ========================================= */

SELECT
    CASE
        WHEN HOUR(created_at_ist) >= 0
         AND HOUR(created_at_ist) < 4
        THEN 'Night'
        ELSE 'Day'
    END AS time_period,

    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders),
        2
    ) AS order_percentage

FROM orders
GROUP BY time_period
ORDER BY total_orders DESC; 


/* =========================================
   DATA QUALITY CHECK: DELIVERY TIME
   Purpose: Inspect promised and actual delivery
   ========================================= */

SELECT
    COUNT(*) AS delivered_orders,

    SUM(delivered_minutes IS NULL) AS missing_actual_time,

    SUM(promised_delivery_minutes IS NULL) AS missing_promised_time,

    MIN(delivered_minutes) AS minimum_delivery_minutes,

    MAX(delivered_minutes) AS maximum_delivery_minutes,

    AVG(delivered_minutes) AS average_delivery_minutes

FROM orders
WHERE status = 'DELIVERED'; 


/* =========================================
   PROJECT CHECK: CURRENT DATABASE TABLES
   Purpose: See which datasets are imported
   ========================================= */

SHOW TABLES; 


/* =========================================
   PROJECT: ZIPPTO NIGHT OWL
   PURPOSE: CHECK ALL IMPORTED TABLES
   ========================================= */

USE zippto_night_owl;

/* Show all existing tables */
SHOW TABLES;

/* Check orders table columns */
DESCRIBE orders; 


SELECT COUNT(*) AS total_orders
FROM orders;  




/* =====================================================
   PROJECT: ZIPPTO NIGHT OWL
   TASK: IMPORT ALL REMAINING CLEANED CSV FILES
   TOOL: MYSQL WORKBENCH
   ===================================================== */

USE zippto_night_owl;


/* =====================================================
   STEP 1: CREATE CUSTOMERS TABLE
   ===================================================== */

CREATE TABLE IF NOT EXISTS customers (
    customer_id VARCHAR(30),
    city VARCHAR(50),
    signup_date DATE
);


/* =====================================================
   STEP 2: CREATE STORES TABLE
   ===================================================== */

CREATE TABLE IF NOT EXISTS stores (
    store_id VARCHAR(30),
    city VARCHAR(50),
    night_enabled BOOLEAN
);


/* =====================================================
   STEP 3: CREATE RIDERS TABLE
   ===================================================== */

CREATE TABLE IF NOT EXISTS riders (
    rider_id VARCHAR(30),
    city VARCHAR(50)
);


/* =====================================================
   STEP 4: CREATE EXPERIMENT ASSIGNMENT TABLE
   ===================================================== */

CREATE TABLE IF NOT EXISTS experiment_assignment (
    experiment_group VARCHAR(30),
    assigned_at DATETIME,
    customer_id VARCHAR(30)
);


/* =====================================================
   STEP 5: CREATE RIDER COST TABLE
   ===================================================== */

CREATE TABLE IF NOT EXISTS rider_cost (
    hour INT,
    rider_cost_per_order DECIMAL(10,2)
);


/* =====================================================
   STEP 6: CHECK TABLES ARE EMPTY BEFORE IMPORT
   ===================================================== */

SELECT
    (SELECT COUNT(*) FROM customers) AS customers_rows,
    (SELECT COUNT(*) FROM stores) AS stores_rows,
    (SELECT COUNT(*) FROM riders) AS riders_rows,
    (SELECT COUNT(*) FROM experiment_assignment) AS experiment_rows,
    (SELECT COUNT(*) FROM rider_cost) AS rider_cost_rows;


/* =====================================================
   STEP 7: IMPORT CUSTOMERS
   ===================================================== */

LOAD DATA LOCAL INFILE
'C:/Users/chinn/OneDrive/Desktop/zippto-night-owl/data/processed/customers_cleaned.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(customer_id, city, signup_date);


/* =====================================================
   STEP 8: IMPORT STORES
   ===================================================== */

LOAD DATA LOCAL INFILE
'C:/Users/chinn/OneDrive/Desktop/zippto-night-owl/data/processed/stores_cleaned.csv'
INTO TABLE stores
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(store_id, city, night_enabled);


/* =====================================================
   STEP 9: IMPORT RIDERS
   ===================================================== */

LOAD DATA LOCAL INFILE
'C:/Users/chinn/OneDrive/Desktop/zippto-night-owl/data/processed/riders_cleaned.csv'
INTO TABLE riders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(rider_id, city);


/* =====================================================
   STEP 10: IMPORT EXPERIMENT ASSIGNMENTS
   ===================================================== */

LOAD DATA LOCAL INFILE
'C:/Users/chinn/OneDrive/Desktop/zippto-night-owl/data/processed/experiment_assignment_cleaned.csv'
INTO TABLE experiment_assignment
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(experiment_group, assigned_at, customer_id);


/* =====================================================
   STEP 11: IMPORT RIDER COSTS
   ===================================================== */

LOAD DATA LOCAL INFILE
'C:/Users/chinn/OneDrive/Desktop/zippto-night-owl/data/processed/rider_cost_cleaned.csv'
INTO TABLE rider_cost
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(hour, rider_cost_per_order);


/* =====================================================
   STEP 12: VERIFY ALL IMPORTED ROW COUNTS
   ===================================================== */

SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM customers

UNION ALL

SELECT 'stores', COUNT(*)
FROM stores

UNION ALL

SELECT 'riders', COUNT(*)
FROM riders

UNION ALL

SELECT 'experiment_assignment', COUNT(*)
FROM experiment_assignment

UNION ALL

SELECT 'rider_cost', COUNT(*)
FROM rider_cost; 


/* =========================================
   ZIPPTO NIGHT OWL
   VERIFY ALL IMPORTED DATASETS
   ========================================= */

USE zippto_night_owl;

SELECT 'orders' AS table_name, COUNT(*) AS total_rows
FROM orders

UNION ALL

SELECT 'customers', COUNT(*) FROM customers

UNION ALL

SELECT 'stores', COUNT(*) FROM stores

UNION ALL

SELECT 'riders', COUNT(*) FROM riders

UNION ALL

SELECT 'experiment_assignment', COUNT(*)
FROM experiment_assignment

UNION ALL

SELECT 'rider_cost', COUNT(*)
FROM rider_cost;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(customer_id IS NULL) AS missing_customer_ids,
    SUM(city IS NULL OR TRIM(city) = '') AS missing_cities,
    SUM(signup_date IS NULL) AS missing_signup_dates
FROM customers; 

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT store_id) AS unique_stores,
    SUM(store_id IS NULL) AS missing_store_ids,
    SUM(city IS NULL OR TRIM(city) = '') AS missing_cities,
    SUM(night_enabled IS NULL) AS missing_night_status
FROM stores; 



SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT rider_id) AS unique_riders,
    SUM(rider_id IS NULL) AS missing_rider_ids,
    SUM(city IS NULL OR TRIM(city) = '') AS missing_cities
FROM riders; 


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(customer_id IS NULL) AS missing_customer_ids,
    SUM(experiment_group IS NULL OR TRIM(experiment_group) = '') AS missing_groups,
    SUM(assigned_at IS NULL) AS missing_assignment_dates
FROM experiment_assignment; 


SELECT
    customer_id,
    experiment_group,
    assigned_at
FROM experiment_assignment
LIMIT 10; 


DESCRIBE experiment_assignment; 

SELECT
    COUNT(*) AS total_rows,
    SUM(CAST(experiment_group AS CHAR) LIKE '20%') AS dates_in_experiment_group,
    SUM(CAST(assigned_at AS CHAR) LIKE '0000-%') AS zero_assignment_dates,
    SUM(customer_id LIKE 'C%') AS customer_ids_in_correct_column
FROM experiment_assignment; 



CREATE TABLE experiment_assignment_fixed (
    customer_id VARCHAR(30),
    experiment_group VARCHAR(30),
    assigned_at DATE
);



DESCRIBE experiment_assignment_fixed; 



LOAD DATA LOCAL INFILE
'C:/Users/chinn/OneDrive/Desktop/zippto-night-owl/data/processed/experiment_assignment_cleaned.csv'
INTO TABLE experiment_assignment_fixed
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(customer_id, experiment_group, @assigned_at)
SET assigned_at = STR_TO_DATE(@assigned_at, '%d-%m-%Y'); 


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(customer_id IS NULL OR customer_id = '') AS missing_customer_ids,
    SUM(experiment_group IS NULL OR experiment_group = '') AS missing_groups,
    SUM(assigned_at IS NULL) AS missing_dates
FROM experiment_assignment_fixed;


SELECT
    experiment_group,
    COUNT(*) AS total_customers
FROM experiment_assignment_fixed
GROUP BY experiment_group; 

RENAME TABLE
    experiment_assignment TO experiment_assignment_backup; 
    
    
    RENAME TABLE
    experiment_assignment_fixed TO experiment_assignment; 
    
    
    SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM experiment_assignment; 



SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT hour) AS unique_hours,
    SUM(hour IS NULL) AS missing_hours,
    SUM(rider_cost_per_order IS NULL) AS missing_costs,
    MIN(hour) AS first_hour,
    MAX(hour) AS last_hour
FROM rider_cost; 


SELECT
    MIN(rider_cost_per_order) AS minimum_cost,
    MAX(rider_cost_per_order) AS maximum_cost,
    AVG(rider_cost_per_order) AS average_cost,
    SUM(rider_cost_per_order <= 0) AS invalid_costs
FROM rider_cost; 

SELECT
    'orders' AS table_name,
    COUNT(*) AS total_rows
FROM orders

UNION ALL

SELECT 'customers', COUNT(*) FROM customers

UNION ALL

SELECT 'stores', COUNT(*) FROM stores

UNION ALL

SELECT 'riders', COUNT(*) FROM riders

UNION ALL

SELECT 'experiment_assignment', COUNT(*) FROM experiment_assignment

UNION ALL

SELECT 'rider_cost', COUNT(*) FROM rider_cost;