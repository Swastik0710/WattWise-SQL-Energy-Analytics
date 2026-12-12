USE wattwise_analytics;

-- 1. Retrieve the first 20 records

SELECT *
FROM energy_consumption
ORDER BY recorded_at
LIMIT 20;


-- 2. Count total records

SELECT COUNT(*) AS total_records
FROM energy_consumption;


-- 3. Retrieve unique months

SELECT DISTINCT month
FROM energy_consumption
ORDER BY month;


-- 4. Find consumption greater than 3 kWh

SELECT recorded_at, energy_kwh
FROM energy_consumption
WHERE energy_kwh > 3
ORDER BY energy_kwh DESC;


-- 5. Find the top 10 consumption records

SELECT recorded_at, energy_kwh
FROM energy_consumption
ORDER BY energy_kwh DESC
LIMIT 10;


-- 6. Retrieve weekend consumption

SELECT recorded_at, energy_kwh
FROM energy_consumption
WHERE is_weekend = 1;


-- 7. Retrieve consumption within a range

SELECT recorded_at, energy_kwh
FROM energy_consumption
WHERE energy_kwh BETWEEN 1 AND 3;


-- 8. Retrieve morning consumption

SELECT recorded_at, energy_kwh
FROM energy_consumption
WHERE hour IN (6, 7, 8, 9);


-- 9. Calculate overall statistics

SELECT
    COUNT(*) AS total_records,
    ROUND(SUM(energy_kwh), 2) AS total_energy,
    ROUND(AVG(energy_kwh), 3) AS average_energy,
    MAX(energy_kwh) AS maximum_energy,
    MIN(energy_kwh) AS minimum_energy
FROM energy_consumption;


-- 10. Retrieve records within a date range

SELECT *
FROM energy_consumption
WHERE recorded_at >= '2008-01-01'
AND recorded_at < '2008-02-01';


-- 11. Categorize energy consumption

SELECT
    recorded_at,
    energy_kwh,
    CASE
        WHEN energy_kwh < 1 THEN 'Low'
        WHEN energy_kwh < 3 THEN 'Moderate'
        ELSE 'High'
    END AS consumption_category
FROM energy_consumption;


-- 12. Find the dataset time period

SELECT
    MIN(recorded_at) AS start_date,
    MAX(recorded_at) AS end_date
FROM energy_consumption;
