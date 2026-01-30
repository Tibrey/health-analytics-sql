USE health_analysis;

-- Re-admission rate analysis
SELECT
	h1.Name,
    h1.`Medical Condition`,
    h1.`Discharge Date` AS first_discharge,
    h2.`Date of Admission` AS readmission_date,
    DATEDIFF(h2.`Date of Admission`,h1.`Discharge Date`) AS days_between,
    h1.`Billing Amount` + h2.`Billing Amount` AS total_cost
FROM healthcare_stage2 h1
JOIN healthcare_stage2 h2
	ON h1.Name = h2.Name
    AND h1.`Medical Condition` = h2.`Medical Condition`
    AND h2.`Date of Admission` > h1.`Discharge Date`
    AND DATEDIFF(h2.`Date of Admission`,h1.`Discharge Date`)<=30
ORDER BY days_between;

-- Length of stay by medical condtion and admission type
SELECT 
    `Medical Condition`,
    `Admission Type`,
    COUNT(*) AS patient_count,
    ROUND(AVG(DATEDIFF(`Discharge Date`, `Date of Admission`)), 1) AS avg_los,
    ROUND(MIN(DATEDIFF(`Discharge Date`, `Date of Admission`)), 1) AS min_los,
    ROUND(MAX(DATEDIFF(`Discharge Date`, `Date of Admission`)), 1) AS max_los,
    ROUND(AVG(`Billing Amount`), 2) AS avg_cost
FROM healthcare_stage2
WHERE `Discharge Date` IS NOT NULL
GROUP BY `Medical Condition`, `Admission Type`
HAVING COUNT(*) >= 3
ORDER BY `Medical Condition`, avg_los DESC;

-- Insurance Provider Performance Comparison
SELECT 
    ip.`Insurance Provider`,
    COUNT(DISTINCT ip.Name) AS total_patients,
    ROUND(AVG(ip.`Billing Amount`), 2) AS avg_claim_amount,
    CASE 
        WHEN AVG(ip.`Billing Amount`) < 20000 THEN 'Low Cost'
        WHEN AVG(ip.`Billing Amount`) BETWEEN 20000 AND 30000 THEN 'Medium Cost'
        ELSE 'High Cost'
    END AS cost_category,
    COUNT(CASE WHEN ip.`Test Results` = 'Abnormal' THEN 1 END) AS abnormal_cases,
    ROUND(COUNT(CASE WHEN ip.`Test Results` = 'Abnormal' THEN 1 END) * 100.0 / COUNT(*), 2) AS abnormal_percentage
FROM healthcare_stage2 ip
GROUP BY ip.`Insurance Provider`
HAVING COUNT(DISTINCT ip.Name) >= 10
ORDER BY avg_claim_amount DESC;

-- Seasonal disease pattern analysis
SELECT
	`Medical Condition`,
    QUARTER(`Date of Admission`) AS admission_quarter,
    CASE QUARTER(`Date of Admission`)
		WHEN 1 THEN 'Q1 (Jan-Mar)'
        WHEN 2 THEN 'Q2 (Apr-Jun)'
        WHEN 3 THEN 'Q3 (Jul-Sep)'
        WHEN 4 THEN 'Q4 (Oct-Dec)'
    END AS quarter_name,
    COUNT(*) AS case_count,
    ROUND(AVG(`Billing Amount`),2) AS avg_cost
FROM healthcare_stage2
GROUP BY `Medical Condition`, admission_quarter, quarter_name
HAVING COUNT(*)>=5
ORDER BY `Medical Condition`, admission_quarter;

-- High-risk patient identification
SELECT
	Name,
    Age,
    `Medical Condition`,
    `Test Results`,
    `Billing Amount`,
    DATEDIFF(`Discharge Date`,`Date of Admission`) AS length_of_stay,
    CASE
		WHEN Age>=65 AND `Test Results` = 'Abnormal' THEN 'Critical Risk'
        WHEN Age>=65 OR `Test Results` = 'Abnormal' THEN 'High Risk'
        WHEN Age BETWEEN 50 AND 64 THEN 'Moderate Risk'
        ELSE 'Low Risk'
	END AS risk_category
FROM healthcare_stage2
WHERE `Test Results` IN ('Abnormal','Inconclusive')
ORDER BY
	CASE 
		WHEN Age >= 65 AND `Test Results` = 'Abnormal' THEN 1
		WHEN Age >= 65 OR `Test Results` = 'Abnormal' THEN 2
        ELSE 3
	END,
    Age DESC;
    
-- Hospital performance benchmarking
SELECT
	Hospital,
    COUNT(*) AS total_admissions,
    ROUND(AVG(DATEDIFF(`Discharge Date`,`Date of Admission`)),1) AS avg_los,
    ROUND(AVG(`Billing Amount`),2) AS avg_cost,
    COUNT(CASE WHEN `Test Results` = 'Normal' THEN 1 END) AS normal_results,
    ROUND(COUNT(CASE WHEN `Test Results` = 'Normal' THEN 1 END) * 100.0 / COUNT(*), 2) AS normal_percentage,
    COUNT(DISTINCT Doctor) AS doctor_count
FROM healthcare_stage2
GROUP BY Hospital
HAVING COUNT(*)>= 50
ORDER BY normal_percentage DESC, avg_los ASC;

-- Medication prescription pattern analysis
SELECT 
    `Medical Condition`,
    Medication,
    COUNT(*) AS prescription_count,
    ROUND(AVG(Age), 1) AS avg_patient_age,
    ROUND(AVG(`Billing Amount`), 2) AS avg_cost,
    COUNT(CASE WHEN `Test Results` = 'Normal' THEN 1 END) AS successful_outcomes
FROM healthcare_stage2
GROUP BY `Medical Condition`, Medication
HAVING COUNT(*) >= 5
ORDER BY `Medical Condition`, prescription_count DESC;

-- Revenue analysis by admission day of week
SELECT 
	DAYNAME(`Date of Admission`) AS day_of_week,
    DAYOFWEEK(`Date of Admission`) AS day_number,
    COUNT(*) AS admission_count,
    ROUND(AVG(`Billing Amount`),2) AS avg_billing,
    ROUND(SUM(`Billing Amount`),2) AS total_revenue,
    ROUND(AVG(DATEDIFF(`Discharge Date`,`Date of Admission`)),1) AS avg_los
FROM healthcare_stage2
GROUP BY day_of_week, day_number
ORDER BY day_number;

-- Cost Outlier Detection
SELECT 
    hd.Name,
    hd.`Medical Condition`,
    hd.`Billing Amount`,
    avg_costs.avg_condition_cost,
    ROUND(hd.`Billing Amount` - avg_costs.avg_condition_cost, 2) AS cost_deviation,
    ROUND((hd.`Billing Amount` - avg_costs.avg_condition_cost) / avg_costs.avg_condition_cost * 100, 2) AS deviation_percentage,
    hd.`Admission Type`,
    DATEDIFF(hd.`Discharge Date`, hd.`Date of Admission`) AS length_of_stay
FROM healthcare_stage2 hd
INNER JOIN (
    SELECT 
        `Medical Condition`,
        AVG(`Billing Amount`) AS avg_condition_cost
    FROM healthcare_stage2
    GROUP BY `Medical Condition`
) avg_costs ON hd.`Medical Condition` = avg_costs.`Medical Condition`
WHERE ABS(hd.`Billing Amount` - avg_costs.avg_condition_cost) > avg_costs.avg_condition_cost * 0.5
ORDER BY ABS(cost_deviation) DESC
LIMIT 20;

-- Patient age vs billing correlation by gender
SELECT 
    Gender,
    CASE 
        WHEN Age < 30 THEN 'Under 30'
        WHEN Age BETWEEN 30 AND 45 THEN '30-45'
        WHEN Age BETWEEN 46 AND 60 THEN '46-60'
        WHEN Age BETWEEN 61 AND 75 THEN '61-75'
        ELSE 'Over 75'
    END AS age_bracket,
    COUNT(*) AS patient_count,
    ROUND(AVG(`Billing Amount`), 2) AS avg_cost,
    ROUND(MIN(`Billing Amount`), 2) AS min_cost,
    ROUND(MAX(`Billing Amount`), 2) AS max_cost,
    ROUND(AVG(DATEDIFF(`Discharge Date`, `Date of Admission`)), 1) AS avg_los
FROM healthcare_stage2
GROUP BY Gender, age_bracket
ORDER BY Gender, 
    CASE age_bracket
        WHEN 'Under 30' THEN 1
        WHEN '30-45' THEN 2
        WHEN '46-60' THEN 3
        WHEN '61-75' THEN 4
        ELSE 5
    END;