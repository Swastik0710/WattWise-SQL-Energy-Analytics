USE wattwise_analytics;

CREATE TEMPORARY TABLE staging_energy (
    recorded_at VARCHAR(50),
    energy_kwh VARCHAR(50)
);

LOAD DATA LOCAL INFILE
'C:/Users/swast/Desktop/WattWise-SQL-Energy-Analytics/dataset/processed_hourly_data.csv'
INTO TABLE staging_energy
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(recorded_at, energy_kwh);

INSERT INTO energy_consumption (
    recorded_at,
    energy_kwh
)
SELECT DISTINCT
    STR_TO_DATE(
        TRIM(recorded_at),
        '%Y-%m-%d %H:%i:%s'
    ),
    CAST(TRIM(energy_kwh) AS DECIMAL(12, 5))
FROM staging_energy
WHERE STR_TO_DATE(
    TRIM(recorded_at),
    '%Y-%m-%d %H:%i:%s'
) IS NOT NULL
AND TRIM(energy_kwh) REGEXP '^[0-9]+([.][0-9]+)?$';

DROP TEMPORARY TABLE staging_energy;

INSERT INTO electricity_tariffs (
    tariff_name,
    rate_per_kwh
)
VALUES
    ('Residential', 7.00),
    ('Commercial', 9.50),
    ('Industrial', 8.50);

SELECT COUNT(*) AS total_records
FROM energy_consumption;

SELECT *
FROM energy_consumption
LIMIT 10;
