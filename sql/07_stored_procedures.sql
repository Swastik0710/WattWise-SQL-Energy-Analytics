USE wattwise_analytics;

DROP PROCEDURE IF EXISTS GetEnergyReport;
DROP PROCEDURE IF EXISTS GetPeakHours;
DROP PROCEDURE IF EXISTS EstimateEnergyCost;
DROP PROCEDURE IF EXISTS GetMonthlyReport;
DROP FUNCTION IF EXISTS GetConsumptionCategory;

DELIMITER $$


-- 1. Generate an energy report

CREATE PROCEDURE GetEnergyReport(
    IN start_date DATE,
    IN end_date DATE
)
BEGIN

    IF start_date IS NULL
       OR end_date IS NULL
       OR start_date > end_date THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid date range';

    END IF;

    SELECT
        DATE(recorded_at) AS consumption_date,
        ROUND(SUM(energy_kwh), 2) AS total_energy,
        ROUND(AVG(energy_kwh), 3) AS average_energy,
        ROUND(MAX(energy_kwh), 3) AS peak_energy
    FROM energy_consumption
    WHERE recorded_at >= start_date
    AND recorded_at < DATE_ADD(
        end_date,
        INTERVAL 1 DAY
    )
    GROUP BY DATE(recorded_at)
    ORDER BY consumption_date;

END $$


-- 2. Retrieve peak consumption hours

CREATE PROCEDURE GetPeakHours(
    IN number_of_hours INT
)
BEGIN

    IF number_of_hours IS NULL
       OR number_of_hours < 1
       OR number_of_hours > 24 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Enter a value between 1 and 24';

    END IF;

    SELECT
        hour,
        ROUND(AVG(energy_kwh), 3) AS average_energy
    FROM energy_consumption
    GROUP BY hour
    ORDER BY average_energy DESC
    LIMIT number_of_hours;

END $$


-- 3. Estimate electricity cost

CREATE PROCEDURE EstimateEnergyCost(
    IN start_date DATE,
    IN end_date DATE,
    IN rate DECIMAL(10, 2)
)
BEGIN

    DECLARE total_energy DECIMAL(15, 5);

    IF start_date IS NULL
       OR end_date IS NULL
       OR start_date > end_date
       OR rate IS NULL
       OR rate < 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid input parameters';

    END IF;

    SELECT COALESCE(SUM(energy_kwh), 0)
    INTO total_energy
    FROM energy_consumption
    WHERE recorded_at >= start_date
    AND recorded_at < DATE_ADD(
        end_date,
        INTERVAL 1 DAY
    );

    SELECT
        ROUND(total_energy, 2) AS total_energy,
        rate AS rate_per_kwh,
        ROUND(total_energy * rate, 2) AS estimated_cost;

END $$


-- 4. Generate a monthly energy report

CREATE PROCEDURE GetMonthlyReport(
    IN selected_year INT,
    IN selected_month INT
)
BEGIN

    SELECT
        DATE(recorded_at) AS consumption_date,
        ROUND(SUM(energy_kwh), 2) AS total_energy,
        ROUND(AVG(energy_kwh), 3) AS average_energy
    FROM energy_consumption
    WHERE YEAR(recorded_at) = selected_year
    AND MONTH(recorded_at) = selected_month
    GROUP BY DATE(recorded_at)
    ORDER BY consumption_date;

END $$


-- 5. User-defined consumption classification function

CREATE FUNCTION GetConsumptionCategory(
    energy DECIMAL(12, 5)
)
RETURNS VARCHAR(20)
DETERMINISTIC
NO SQL
BEGIN

    IF energy IS NULL THEN
        RETURN NULL;

    ELSEIF energy < 1 THEN
        RETURN 'Low';

    ELSEIF energy < 3 THEN
        RETURN 'Moderate';

    ELSE
        RETURN 'High';

    END IF;

END $$

DELIMITER ;


-- Execute stored procedures

CALL GetEnergyReport(
    '2008-01-01',
    '2008-01-31'
);

CALL GetPeakHours(5);

CALL EstimateEnergyCost(
    '2008-01-01',
    '2008-01-31',
    7.00
);

CALL GetMonthlyReport(2008, 1);


-- Execute user-defined function

SELECT
    recorded_at,
    energy_kwh,
    GetConsumptionCategory(energy_kwh)
        AS consumption_category
FROM energy_consumption;
