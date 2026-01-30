USE health_analysis;

SELECT * FROM healthcare;

CREATE TABLE healthcare_stage
LIKE healthcare;

INSERT INTO healthcare_stage
SELECT * FROM healthcare;

SELECT * FROM healthcare_stage;

WITH duplicate_cte AS (
	SELECT * ,
		ROW_NUMBER() OVER (PARTITION BY `Name`, `Age`, `Gender`, `Blood Type`, `Medical Condition`, `Date of Admission`, `Doctor`, `Hospital`, `Insurance Provider`, `Billing Amount`, `Room Number`, `Admission Type`, `Discharge Date`, `Medication`, `Test Results`)
        AS row_num
    FROM healthcare_stage    
)
SELECT * 
FROM duplicate_cte
WHERE row_num > 1;

CREATE TABLE `healthcare_stage2` (
  `Name` text,
  `Age` int DEFAULT NULL,
  `Gender` text,
  `Blood Type` text,
  `Medical Condition` text,
  `Date of Admission` text,
  `Doctor` text,
  `Hospital` text,
  `Insurance Provider` text,
  `Billing Amount` double DEFAULT NULL,
  `Room Number` int DEFAULT NULL,
  `Admission Type` text,
  `Discharge Date` text,
  `Medication` text,
  `Test Results` text,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO healthcare_stage2
SELECT * ,
	ROW_NUMBER() OVER (PARTITION BY `Name`, `Age`, `Gender`, `Blood Type`, `Medical Condition`, `Date of Admission`, `Doctor`, `Hospital`, `Insurance Provider`, `Billing Amount`, `Room Number`, `Admission Type`, `Discharge Date`, `Medication`, `Test Results`)
	AS row_num
FROM healthcare_stage;

SELECT * FROM healthcare_stage2
WHERE row_num > 1;

DELETE FROM healthcare_stage2
WHERE row_num > 1;

UPDATE healthcare_stage2
SET `Name` = CONCAT_WS(' ',
		CONCAT(
			UPPER(LEFT(SUBSTRING_INDEX(`Name`,' ',1),1)),
            LOWER(SUBSTR(SUBSTRING_INDEX(`Name`,' ',1),2))
        ),
        CONCAT(
			UPPER(LEFT(SUBSTRING_INDEX(`Name`,' ',-1),1)),
            LOWER(SUBSTR(SUBSTRING_INDEX(`Name`,' ',-1),2))
        )
    );
    
SELECT * FROM healthcare_stage2;

SELECT 
	TRIM(REPLACE(`Hospital`, ',', ''))
FROM healthcare_stage2;

UPDATE healthcare_stage2
SET `Hospital` = TRIM(REPLACE(`Hospital`, 'and', ''));

UPDATE healthcare_stage2
SET `Hospital` = TRIM(REPLACE(`Hospital`, ',', ''));

UPDATE healthcare_stage2
SET `Hospital` = TRIM(REPLACE(`Hospital`, '-', ' '));

UPDATE healthcare_stage2
SET `Hospital` = TRIM(REPLACE(`Hospital`, '  ', ' '));

UPDATE healthcare_stage2
SET `Insurance Provider` = 'United Healthcare'
WHERE `Insurance Provider` = 'UnitedHealthcare';

UPDATE healthcare_stage2
SET `Billing Amount` = ROUND(`Billing Amount`, 2);

