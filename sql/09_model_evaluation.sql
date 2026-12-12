USE wattwise_analytics;

-- 1. Compare actual and predicted consumption

SELECT
    e.recorded_at,
    e.energy_kwh AS actual_energy,
    p.predicted_kwh AS predicted_energy,
    p.model_name,
    ROUND(
        e.energy_kwh - p.predicted_kwh,
        4
    ) AS residual
FROM energy_consumption e
INNER JOIN energy_predictions p
    ON e.id = p.consumption_id
ORDER BY e.recorded_at;


-- 2. Calculate absolute and squared errors

SELECT
    e.recorded_at,
    p.model_name,
    e.energy_kwh AS actual_energy,
    p.predicted_kwh AS predicted_energy,
    ROUND(
        ABS(e.energy_kwh - p.predicted_kwh),
        4
    ) AS absolute_error,
    ROUND(
        POWER(e.energy_kwh - p.predicted_kwh, 2),
        4
    ) AS squared_error
FROM energy_consumption e
INNER JOIN energy_predictions p
    ON e.id = p.consumption_id;


-- 3. Calculate MAE, MSE and RMSE

SELECT
    p.model_name,
    COUNT(*) AS total_predictions,

    ROUND(
        AVG(ABS(e.energy_kwh - p.predicted_kwh)),
        4
    ) AS MAE,

    ROUND(
        AVG(POWER(e.energy_kwh - p.predicted_kwh, 2)),
        4
    ) AS MSE,

    ROUND(
        SQRT(
            AVG(
                POWER(e.energy_kwh - p.predicted_kwh, 2)
            )
        ),
        4
    ) AS RMSE

FROM energy_consumption e
INNER JOIN energy_predictions p
    ON e.id = p.consumption_id
GROUP BY p.model_name;


-- 4. Calculate R-squared score

WITH prediction_data AS (
    SELECT
        p.model_name,
        e.energy_kwh AS actual,
        p.predicted_kwh AS predicted,
        AVG(e.energy_kwh) OVER (
            PARTITION BY p.model_name
        ) AS mean_actual
    FROM energy_consumption e
    INNER JOIN energy_predictions p
        ON e.id = p.consumption_id
)
SELECT
    model_name,
    ROUND(
        1 -
        SUM(POWER(actual - predicted, 2)) /
        NULLIF(
            SUM(POWER(actual - mean_actual, 2)),
            0
        ),
        4
    ) AS r_squared
FROM prediction_data
GROUP BY model_name;


-- 5. Identify missing predictions

SELECT
    e.id,
    e.recorded_at,
    e.energy_kwh
FROM energy_consumption e
LEFT JOIN energy_predictions p
    ON e.id = p.consumption_id
WHERE p.prediction_id IS NULL;


-- 6. Identify the best performing model

WITH model_performance AS (
    SELECT
        p.model_name,
        COUNT(*) AS prediction_count,
        AVG(
            ABS(e.energy_kwh - p.predicted_kwh)
        ) AS MAE
    FROM energy_consumption e
    INNER JOIN energy_predictions p
        ON e.id = p.consumption_id
    GROUP BY p.model_name
)
SELECT
    model_name,
    prediction_count,
    ROUND(MAE, 4) AS MAE,
    DENSE_RANK() OVER (
        ORDER BY MAE ASC
    ) AS model_rank
FROM model_performance;


-- 7. Create a prediction performance view

CREATE OR REPLACE VIEW model_performance_summary AS
SELECT
    p.model_name,
    COUNT(*) AS total_predictions,
    ROUND(
        AVG(ABS(e.energy_kwh - p.predicted_kwh)),
        4
    ) AS MAE,
    ROUND(
        SQRT(
            AVG(
                POWER(e.energy_kwh - p.predicted_kwh, 2)
            )
        ),
        4
    ) AS RMSE
FROM energy_consumption e
INNER JOIN energy_predictions p
    ON e.id = p.consumption_id
GROUP BY p.model_name;


SELECT *
FROM model_performance_summary
ORDER BY MAE;
