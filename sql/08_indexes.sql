USE wattwise_analytics;

-- 1. Examine query execution before indexing

EXPLAIN
SELECT *
FROM energy_consumption
WHERE energy_kwh > 3;


-- 2. Create an index on energy consumption

CREATE INDEX idx_energy_kwh
ON energy_consumption(energy_kwh);


-- 3. Create an index on hour

CREATE INDEX idx_hour
ON energy_consumption(hour);


-- 4. Create a composite index

CREATE INDEX idx_weekend_hour
ON energy_consumption(is_weekend, hour);


-- 5. Create an index on model name

CREATE INDEX idx_model_name
ON energy_predictions(model_name);


-- 6. Display all indexes

SHOW INDEX FROM energy_consumption;

SHOW INDEX FROM energy_predictions;


-- 7. Examine query execution after indexing

EXPLAIN
SELECT *
FROM energy_consumption
WHERE energy_kwh > 3;


-- 8. Analyze composite index usage

EXPLAIN
SELECT *
FROM energy_consumption
WHERE is_weekend = 1
AND hour = 18;


-- 9. Non-sargable date filtering

EXPLAIN
SELECT *
FROM energy_consumption
WHERE YEAR(recorded_at) = 2008;


-- 10. Index-friendly date filtering

EXPLAIN
SELECT *
FROM energy_consumption
WHERE recorded_at >= '2008-01-01'
AND recorded_at < '2009-01-01';


-- 11. Update table statistics

ANALYZE TABLE energy_consumption;

ANALYZE TABLE energy_predictions;


-- 12. Examine actual query execution

EXPLAIN ANALYZE
SELECT
    hour,
    AVG(energy_kwh) AS average_energy
FROM energy_consumption
GROUP BY hour;
