USE health_analysis;

-- Total patient counts by medical condition
SELECT 
	`Medical Condition`,
    COUNT(*) AS patient_count,
    ROUND(COUNT(*) * 100.0/ (SELECT COUNT(*) FROM healthcare_stage2),2) AS pecentage
FROM healthcare_stage2
GROUP BY `Medical Condition`
ORDER BY patient_count DESC;

-- Average billing amount by insurance provider
SELECT
	`Insurance Provider`,
    COUNT(*) AS patient_count,
    ROUND(AVG(`Billing Amount`),2) AS avg_billing,
    ROUND(MIN(`Billing Amount`),2) AS min_billing,
    ROUND(MAX(`Billing Amount`),2) AS max_billing
FROM healthcare_stage2
GROUP BY `Insurance Provider`
ORDER BY patient_count DESC;

-- Patient distribution by age groups
SELECT 
	CASE 
		WHEN Age < 18 THEN '0-17 (Pediatric)'
        WHEN Age BETWEEN 18 AND 35 THEN '18-35 (Young Adult)'
        WHEN Age BETWEEN 36 AND 50 THEN '36-50 (Adult)'
        WHEN Age BETWEEN 51 AND 65 THEN '51-65 (Middle Age)'
        ELSE '65+ (Senior)'
	END AS age_group,
    COUNT(*) AS patient_count,
    ROUND(AVG(`Billing Amount`),2) AS avg_billing_amt,
    ROUND(SUM(`Billing Amount`),2) AS total_billing_amt
FROM healthcare_stage2
GROUP BY age_group
ORDER BY patient_count DESC;

-- Admission type analysis
SELECT 
	`Admission Type`,
    COUNT(*) AS admission_count,
    ROUND(COUNT(*) * 100.0/ (SELECT COUNT(*) FROM healthcare_stage2),2) AS percentage,
    ROUND(AVG(`Billing Amount`),2) AS avg_billing_amt
FROM healthcare_stage2
GROUP BY `Admission Type`
ORDER BY admission_count DESC;

-- Top 10 most expensive treatments
SELECT
	`Name`,
    `Age`,
    `Gender`,
    `Medical Condition`,
    `Admission Type`,
    `Billing Amount`,
    DATEDIFF(`Discharge Date`,`Date of Admission`) AS length_of_stay
FROM healthcare_stage2
ORDER BY `Billing Amount` DESC
LIMIT 10;

-- Gender based health analysis
SELECT 
	`Gender`,
    `Medical Condition`,
    COUNT(*) AS case_count,
    ROUND(AVG(`Age`),1) AS avg_age,
    ROUND(AVG(`Billing Amount`),2) AS avg_cost
FROM healthcare_stage2
GROUP BY `Gender`,`Medical Condition`
HAVING COUNT(*)>=5
ORDER BY `Gender`, case_count DESC;

-- Monthly admission trends
SELECT 
	MONTH(`Date of Admission`) AS admission_month,
    MONTHNAME(`Date of Admission`) AS month_name,
    COUNT(*) AS total_admissions,
    ROUND(AVG(`Billing Amount`),2) AS avg_amount
FROM healthcare_stage2
GROUP BY admission_month, month_name
ORDER BY admission_month;

-- Blood type distribution
SELECT
	`Blood Type`,
    COUNT(*) AS patient_count,
    ROUND(COUNT(*)*100.0/(SELECT COUNT(*) FROM healthcare_stage2),2) AS percentage
FROM healthcare_stage2
GROUP BY `Blood Type`
ORDER BY patient_count DESC;

-- Test result analysis
SELECT 
    `Test Results`,
    COUNT(*) AS result_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM healthcare_stage2), 2) AS percentage,
    ROUND(AVG(`Billing Amount`), 2) AS avg_cost
FROM healthcare_stage2
GROUP BY `Test Results`
ORDER BY result_count DESC;

-- Doctor workload analysis
SELECT 
    Doctor,
    COUNT(*) AS patient_count,
    ROUND(AVG(`Billing Amount`), 2) AS avg_billing,
    ROUND(AVG(DATEDIFF(`Discharge Date`, `Date of Admission`)), 1) AS avg_length_of_stay
FROM healthcare_stage2
GROUP BY Doctor
HAVING COUNT(*) >= 10
ORDER BY patient_count DESC
LIMIT 15;

    