USE wattwise_analytics;

-- 1. Rank days by energy consumption

WITH daily_energy AS (
    SELECT
        DATE(recorded_at) AS consumption_date,
        SUM(energy_kwh) AS total_energy
    FROM energy_consumption
    GROUP BY DATE(recorded_at)
)
SELECT
    consumption_date,
    ROUND(total_energy, 2) AS total_energy,
    RANK() OVER (
        ORDER BY total_energy DESC
    ) AS energy_rank
FROM daily_energy;


-- 2. Rank months using DENSE_RANK

WITH monthly_energy AS (
    SELECT
        YEAR(recorded_at) AS year,
        MONTH(recorded_at) AS month,
        SUM(energy_kwh) AS total_energy
    FROM energy_consumption
    GROUP BY
        YEAR(recorded_at),
        MONTH(recorded_at)
)
SELECT
    year,
    month,
    ROUND(total_energy, 2) AS total_energy,
    DENSE_RANK() OVER (
        ORDER BY total_energy DESC
    ) AS monthly_rank
FROM monthly_energy;


-- 3. Find the highest consumption hour of each day

WITH ranked_energy AS (
    SELECT
        recorded_at,
        energy_kwh,
        ROW_NUMBER() OVER (
            PARTITION BY DATE(recorded_at)
            ORDER BY energy_kwh DESC, recorded_at
        ) AS row_num
    FROM energy_consumption
)
SELECT
    recorded_at,
    energy_kwh
FROM ranked_energy
WHERE row_num = 1
ORDER BY recorded_at;


-- 4. Calculate cumulative energy consumption

SELECT
    recorded_at,
    energy_kwh,
    ROUND(
        SUM(energy_kwh) OVER (
            ORDER BY recorded_at
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS cumulative_energy
FROM energy_consumption;


-- 5. Calculate rolling average of 24 observations

SELECT
    recorded_at,
    energy_kwh,
    ROUND(
        AVG(energy_kwh) OVER (
            ORDER BY recorded_at
            ROWS BETWEEN 23 PRECEDING
            AND CURRENT ROW
        ),
        3
    ) AS rolling_average_24
FROM energy_consumption;


-- 6. Compare previous consumption using LAG

SELECT
    recorded_at,
    energy_kwh,
    LAG(energy_kwh, 1) OVER (
        ORDER BY recorded_at
    ) AS previous_consumption,
    ROUND(
        energy_kwh - LAG(energy_kwh, 1) OVER (
            ORDER BY recorded_at
        ),
        3
    ) AS consumption_difference
FROM energy_consumption;


-- 7. Retrieve the next recorded consumption using LEAD

SELECT
    recorded_at,
    energy_kwh,
    LEAD(energy_kwh, 1) OVER (
        ORDER BY recorded_at
    ) AS next_consumption
FROM energy_consumption;


-- 8. Calculate month-over-month percentage change

WITH monthly_energy AS (
    SELECT
        YEAR(recorded_at) AS year,
        MONTH(recorded_at) AS month,
        SUM(energy_kwh) AS total_energy
    FROM energy_consumption
    GROUP BY
        YEAR(recorded_at),
        MONTH(recorded_at)
),
monthly_comparison AS (
    SELECT
        year,
        month,
        total_energy,
        LAG(total_energy) OVER (
            ORDER BY year, month
        ) AS previous_month_energy
    FROM monthly_energy
)
SELECT
    year,
    month,
    ROUND(total_energy, 2) AS total_energy,
    ROUND(previous_month_energy, 2) AS previous_energy,
    ROUND(
        (total_energy - previous_month_energy)
        * 100.0 / NULLIF(previous_month_energy, 0),
        2
    ) AS percentage_change
FROM monthly_comparison
ORDER BY year, month;


-- 9. Detect unusually high energy consumption

WITH statistics AS (
    SELECT
        AVG(energy_kwh) AS mean_energy,
        STDDEV_POP(energy_kwh) AS std_energy
    FROM energy_consumption
)
SELECT
    e.recorded_at,
    e.energy_kwh,
    ROUND(
        (e.energy_kwh - s.mean_energy)
        / NULLIF(s.std_energy, 0),
        3
    ) AS z_score
FROM energy_consumption e
CROSS JOIN statistics s
WHERE e.energy_kwh >
    s.mean_energy + 3 * s.std_energy
ORDER BY e.energy_kwh DESC;


-- 10. Calculate percentage contribution by hour

WITH hourly_energy AS (
    SELECT
        hour,
        SUM(energy_kwh) AS total_energy
    FROM energy_consumption
    GROUP BY hour
)
SELECT
    hour,
    ROUND(total_energy, 2) AS total_energy,
    ROUND(
        total_energy * 100.0 /
        NULLIF(SUM(total_energy) OVER (), 0),
        2
    ) AS percentage_contribution
FROM hourly_energy
ORDER BY hour;


-- 11. Divide consumption into four quartiles

SELECT
    recorded_at,
    energy_kwh,
    NTILE(4) OVER (
        ORDER BY energy_kwh, recorded_at
    ) AS consumption_quartile
FROM energy_consumption;


-- 12. Find the top three consumption hours of each month

WITH hourly_monthly_energy AS (
    SELECT
        YEAR(recorded_at) AS year,
        MONTH(recorded_at) AS month,
        hour,
        AVG(energy_kwh) AS average_energy
    FROM energy_consumption
    GROUP BY
        YEAR(recorded_at),
        MONTH(recorded_at),
        hour
),
ranked_hours AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY year, month
            ORDER BY average_energy DESC
        ) AS hour_rank
    FROM hourly_monthly_energy
)
SELECT
    year,
    month,
    hour,
    ROUND(average_energy, 3) AS average_energy,
    hour_rank
FROM ranked_hours
WHERE hour_rank <= 3
ORDER BY year, month, hour_rank;


-- 13. Identify missing hourly observations

WITH timestamp_comparison AS (
    SELECT
        recorded_at,
        LAG(recorded_at) OVER (
            ORDER BY recorded_at
        ) AS previous_timestamp
    FROM energy_consumption
)
SELECT
    previous_timestamp,
    recorded_at,
    TIMESTAMPDIFF(
        HOUR,
        previous_timestamp,
        recorded_at
    ) - 1 AS missing_hours
FROM timestamp_comparison
WHERE TIMESTAMPDIFF(
    HOUR,
    previous_timestamp,
    recorded_at
) > 1;


-- 14. Calculate daily energy consumption deviation

WITH daily_energy AS (
    SELECT
        DATE(recorded_at) AS consumption_date,
        SUM(energy_kwh) AS total_energy
    FROM energy_consumption
    GROUP BY DATE(recorded_at)
)
SELECT
    consumption_date,
    ROUND(total_energy, 2) AS total_energy,
    ROUND(AVG(total_energy) OVER (), 2) AS overall_average,
    ROUND(
        total_energy - AVG(total_energy) OVER (),
        2
    ) AS deviation_from_average
FROM daily_energy
ORDER BY consumption_date;
