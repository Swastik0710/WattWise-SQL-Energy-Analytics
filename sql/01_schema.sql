CREATE DATABASE IF NOT EXISTS wattwise_analytics;

USE wattwise_analytics;

CREATE TABLE IF NOT EXISTS energy_consumption (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    recorded_at DATETIME NOT NULL UNIQUE,
    energy_kwh DECIMAL(12, 5) NOT NULL,
    hour TINYINT GENERATED ALWAYS AS (
        HOUR(recorded_at)
    ) STORED,
    day_of_week TINYINT GENERATED ALWAYS AS (
        WEEKDAY(recorded_at)
    ) STORED,
    month TINYINT GENERATED ALWAYS AS (
        MONTH(recorded_at)
    ) STORED,
    is_weekend BOOLEAN GENERATED ALWAYS AS (
        WEEKDAY(recorded_at) >= 5
    ) STORED,

    CHECK (energy_kwh >= 0)
);

CREATE TABLE IF NOT EXISTS energy_predictions (
    prediction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    consumption_id BIGINT NOT NULL,
    predicted_kwh DECIMAL(12, 5) NOT NULL,
    model_name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (consumption_id)
        REFERENCES energy_consumption(id)
        ON DELETE CASCADE,

    UNIQUE (consumption_id, model_name),

    CHECK (predicted_kwh >= 0)
);

CREATE TABLE IF NOT EXISTS electricity_tariffs (
    tariff_id INT AUTO_INCREMENT PRIMARY KEY,
    tariff_name VARCHAR(50) NOT NULL UNIQUE,
    rate_per_kwh DECIMAL(10, 2) NOT NULL,

    CHECK (rate_per_kwh >= 0)
);
