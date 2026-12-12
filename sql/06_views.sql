USE wattwise_analytics;

-- 1. Daily energy summary

CREATE OR REPLACE VIEW daily_energy_summary AS
SELECT
    DATE(recorded_at) AS consumption_date,
    COUNT(*) AS total_records,
    ROUND(SUM(energy_kwh), 2) AS total_energy,
    ROUND(AVG(energy_kwh), 3) AS average_energy,
    ROUND(MAX(energy_kwh), 3) AS peak_energy,
    ROUND(MIN(energy_kwh), 3) AS minimum_energy
FROM energy_consumption
GROUP BY DATE(recorded_at);


-- 2. Monthly energy summary

CREATE OR REPLACE VIEW monthly_energy_summary AS
SELECT
    YEAR(recorded_at) AS year,
    MONTH(recorded_at) AS month,
    COUNT(*) AS total_records,
    ROUND(SUM(energy_kwh), 2) AS total_energy,
    ROUND(AVG(energy_kwh), 3) AS average_energy
FROM energy_consumption
GROUP BY
    YEAR(recorded_at),
    MONTH(recorded_at);


-- 3. Hourly energy summary

CREATE OR REPLACE VIEW hourly_energy_summary AS
SELECT
    hour,
    ROUND(AVG(energy_kwh), 3) AS average_energy,
    ROUND(MAX(energy_kwh), 3) AS peak_energy,
    COUNT(*) AS total_records
FROM energy_consumption
GROUP BY hour;


-- 4. High consumption records

CREATE OR REPLACE VIEW high_consumption_records AS
SELECT
    recorded_at,
    energy_kwh,
    hour,
    day_of_week,
    is_weekend
FROM energy_consumption
WHERE energy_kwh > 3;


-- 5. Electricity cost summary

CREATE OR REPLACE VIEW electricity_cost_summary AS
SELECT
    m.year,
    m.month,
    t.tariff_name,
    m.total_energy,
    t.rate_per_kwh,
    ROUND(
        m.total_energy * t.rate_per_kwh,
        2
    ) AS estimated_cost
FROM monthly_energy_summary m
CROSS JOIN electricity_tariffs t;


-- 6. Retrieve data from views

SELECT * FROM daily_energy_summary;

SELECT * FROM monthly_energy_summary;

SELECT * FROM hourly_energy_summary;

SELECT * FROM high_consumption_records;

SELECT * FROM electricity_cost_summary;
