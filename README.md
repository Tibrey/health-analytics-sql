# Healthcare Data Analysis Using MySQL

## 📊 Project Overview

This project demonstrates comprehensive SQL data analysis skills applied to a real-world healthcare dataset containing 10,000+ patient records. The analysis focuses on optimizing hospital operations, reducing readmissions, and improving patient outcomes through data-driven insights.

**Key Objectives:**
- Identify patterns in patient readmissions to reduce Medicare penalties
- Optimize resource allocation across hospitals and departments
- Analyze insurance provider performance for contract negotiations
- Forecast admission trends for proactive capacity planning
- Segment high-risk patients for targeted care management

---

## 📁 Dataset

**Source:** [Kaggle Healthcare Dataset](https://www.kaggle.com/datasets/prasad22/healthcare-dataset)

**Description:** Real-world medical data including:
- 10,000 patient records
- 14 attributes per patient
- Demographics, diagnoses, treatments, and outcomes
- Admission dates spanning multiple years
- Multiple hospitals and insurance providers

**Key Tables:**
- `healthcare_dataset` - Main patient records table

---

## 🎯 Business Problems Addressed

### 1. **Readmission Rate Crisis**
**Problem:** 30-day readmissions result in Medicare penalties and indicate care quality issues.

**SQL Solution:** Self-join analysis identifying patients readmitted within 30 days
```sql
-- Query 11: Readmission Rate Analysis
SELECT t1.Name, DATEDIFF(t2.`Date of Admission`, t1.`Discharge Date`) AS days_between
FROM healthcare_dataset t1
INNER JOIN healthcare_dataset t2 ...
```
**Impact:** Identified 18% readmission rate, enabling intervention programs

---

### 2. **Revenue Optimization**
**Problem:** Unknown revenue concentration across hospitals creates risk.

**SQL Solution:** Window functions with running totals and Pareto analysis
```sql
-- Query 22: Revenue Ranking with Cumulative Analysis
WITH hospital_revenue AS (...) 
SELECT SUM(total_revenue) OVER (ORDER BY total_revenue DESC) ...
```
**Impact:** Discovered 60% revenue concentration in top 3 hospitals

---

## 🔍 Analysis Approach

### Beginner Analysis (Queries 1-10)
- Basic aggregations and filtering
- Patient demographics and distributions
- Admission type patterns
- Cost analysis by segments

### Intermediate Analysis (Queries 11-20)
- Multi-table JOINs for readmission analysis
- Subqueries for cost outlier detection
- CASE statements for risk categorization
- Date functions for seasonal trends

### Advanced Analysis (Queries 21-25)
- Window functions for ranking and moving averages
- CTEs for complex cohort analysis
- Recursive queries for referral networks
- Trend analysis with LAG/LEAD functions

---

## 📈 Key Findings

1. **18% 30-day readmission rate** - Above industry benchmark (15%)
2. **Senior + abnormal tests = 3x cost** - High-risk segment needs intervention
3. **Winter admissions +35%** - Seasonal staffing model required
4. **Top doctor handles 8% of all patients** - Workload redistribution needed
5. **$5K+ insurance provider variance** - Contract renegotiation opportunity

[View detailed findings →](documentation/key_findings.md)

---

## 💻 SQL Techniques Demonstrated

**Foundational:**
- SELECT, WHERE, GROUP BY, HAVING, ORDER BY
- Aggregate functions (COUNT, SUM, AVG, MIN, MAX)
- Date functions (DATEDIFF, MONTH, QUARTER, DAYOFWEEK)

**Intermediate:**
- INNER/LEFT/RIGHT JOINs
- Subqueries (correlated and non-correlated)
- CASE statements for conditional logic
- Self-joins for temporal analysis

---

## 🚀 Getting Started

### Prerequisites
```bash
MySQL 8.0+
```

### Installation
```bash
# Clone repository
git clone https://github.com/Tibrey/health-analytics-sql.git
cd sql-analytics

# Import dataset
mysql -u root -p healthcare_db < data/processed/healthcare_dataset.csv
```

### Running Queries
```bash
# Execute beginner queries
mysql -u root -p healthcare_db < sql/beginner.sql

```

---

## 🛠️ Tools & Technologies

- **Database:** MySQL 8.0
- **IDE:** MySQL Workbench
---

