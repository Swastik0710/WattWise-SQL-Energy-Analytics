USE wattwise_analytics;

-- 1. Hourly energy consumption analysis

SELECT
    hour,
    COUNT(*) AS total_records,
    ROUND(AVG(energy_kwh), 3) AS average_energy,
    ROUND(MAX(energy_kwh), 3) AS peak_energy
FROM energy_consumption
GROUP BY hour
ORDER BY hour;


-- 2. Daily energy consumption

SELECT
    DATE(recorded_at) AS consumption_date,
    ROUND(SUM(energy_kwh), 2) AS total_energy
FROM energy_consumption
GROUP BY DATE(recorded_at)
ORDER BY consumption_date;


-- 3. Monthly energy consumption

SELECT
    YEAR(recorded_at) AS year,
    MONTH(recorded_at) AS month,
    ROUND(SUM(energy_kwh), 2) AS total_energy,
    ROUND(AVG(energy_kwh), 3) AS average_energy
FROM energy_consumption
GROUP BY
    YEAR(recorded_at),
    MONTH(recorded_at)
ORDER BY year, month;


-- 4. Annual energy consumption

SELECT
    YEAR(recorded_at) AS year,
    ROUND(SUM(energy_kwh), 2) AS total_energy
FROM energy_consumption
GROUP BY YEAR(recorded_at)
ORDER BY year;


-- 5. Weekday vs weekend consumption

SELECT
    CASE
        WHEN is_weekend = 1 THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(*) AS total_records,
    ROUND(AVG(energy_kwh), 3) AS average_energy
FROM energy_consumption
GROUP BY is_weekend;


-- 6. Find days exceeding 30 kWh

SELECT
    DATE(recorded_at) AS consumption_date,
    ROUND(SUM(energy_kwh), 2) AS total_energy
FROM energy_consumption
GROUP BY DATE(recorded_at)
HAVING SUM(energy_kwh) > 30
ORDER BY total_energy DESC;


-- 7. Find peak consumption hours

SELECT
    hour,
    ROUND(AVG(energy_kwh), 3) AS average_energy
FROM energy_consumption
GROUP BY hour
ORDER BY average_energy DESC
LIMIT 5;


-- 8. Consumption above overall average

SELECT
    recorded_at,
    energy_kwh
FROM energy_consumption
WHERE energy_kwh > (
    SELECT AVG(energy_kwh)
    FROM energy_consumption
)
ORDER BY energy_kwh DESC;


-- 9. Find the highest consumption record

SELECT *
FROM energy_consumption
WHERE energy_kwh = (
    SELECT MAX(energy_kwh)
    FROM energy_consumption
);


-- 10. Compare consumption by day of the week

SELECT
    day_of_week,
    DAYNAME(recorded_at) AS day_name,
    ROUND(AVG(energy_kwh), 3) AS average_energy
FROM energy_consumption
GROUP BY day_of_week, DAYNAME(recorded_at)
ORDER BY day_of_week;


-- 11. Calculate monthly electricity cost

SELECT
    YEAR(e.recorded_at) AS year,
    MONTH(e.recorded_at) AS month,
    t.tariff_name,
    ROUND(SUM(e.energy_kwh), 2) AS total_energy,
    ROUND(
        SUM(e.energy_kwh) * t.rate_per_kwh,
        2
    ) AS estimated_cost
FROM energy_consumption e
CROSS JOIN electricity_tariffs t
GROUP BY
    YEAR(e.recorded_at),
    MONTH(e.recorded_at),
    t.tariff_name,
    t.rate_per_kwh
ORDER BY year, month, tariff_name;


-- 12. Compare consecutive hourly records using SELF JOIN

SELECT
    e1.recorded_at,
    e1.energy_kwh AS current_energy,
    e2.energy_kwh AS previous_energy,
    ROUND(
        e1.energy_kwh - e2.energy_kwh,
        3
    ) AS energy_difference
FROM energy_consumption e1
INNER JOIN energy_consumption e2
    ON e2.recorded_at = DATE_SUB(
        e1.recorded_at,
        INTERVAL 1 HOUR
    )
ORDER BY e1.recorded_at;


-- 13. Find records with a missing previous hour

SELECT
    e1.recorded_at,
    e1.energy_kwh
FROM energy_consumption e1
LEFT JOIN energy_consumption e2
    ON e2.recorded_at = DATE_SUB(
        e1.recorded_at,
        INTERVAL 1 HOUR
    )
WHERE e2.id IS NULL
ORDER BY e1.recorded_at;
