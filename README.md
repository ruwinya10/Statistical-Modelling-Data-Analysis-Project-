<h1 align="center">📊 Tourism Accommodation Data Analysis (R Project)</h1>

<p align="center">
  <strong>Statistical Analysis, Predictive Modelling & Validation of Service Timeliness Impact on Customer Confidence</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/R-Statistical%20Computing-276DC3?style=flat-square&logo=r&logoColor=white" />
  <img src="https://img.shields.io/badge/Hypothesis%20Testing-ANOVA%20%7C%20t--test-green?style=flat-square" />
  <img src="https://img.shields.io/badge/Regression-Predictive%20Modelling-orange?style=flat-square" />
  <img src="https://img.shields.io/badge/Data%20Science-End--to--End-purple?style=flat-square" />
</p>

---

## 📌 Research Statement

This project was conducted to validate the following analytical statement:

> **“Customers who receive timely service updates feel more confident about the service.”**

We investigated whether **service response time (timeliness)** significantly affects **customer service quality perception (confidence/satisfaction)** in a smart hospitality environment.

---

## 📌 Project Overview

This study is part of the module **Theory and Practices in Statistical Modelling (TPSM)** at SLIIT.

We analyzed how **service efficiency and environmental factors** influence customer satisfaction using statistical modelling techniques in R.

---

## 🔍 Problem Background

In the hospitality industry, customer satisfaction is highly dependent on **service responsiveness**. Delays in handling requests (room service, maintenance, etc.) may reduce trust and overall experience.

We explored:
- Whether faster service improves satisfaction
- Whether environmental conditions also affect customer perception
- Whether service response time is the strongest predictor of satisfaction

---

## 📊 Dataset Overview

- 📦 Source: Kaggle (Tourism Accommodation Dataset)
- 📊 Observations: ~3000 records
- 📁 Final Cleaned Data: 2957 records

### Key Variables

| Variable | Description |
|----------|------------|
| service_quality_score | Customer satisfaction (target) |
| service_response_time_min | Service timeliness |
| noise_level_db | Environmental noise |
| air_quality_index | Environmental condition |
| motion_detected | Sensor activity |
| door_open | Room status |
| temperature, humidity | Environmental factors |

---

## 🧹 Data Preprocessing

- Removed missing values (`drop_na`)
- Removed duplicates
- Outlier detection using IQR method
- Feature engineering:
  - Timeliness Group (High / Medium / Low)
  - Noise Group (Quiet / Moderate / Noisy)
- Converted categorical variables into factors

---

## 📊 Exploratory Data Analysis

### Response Time vs Customer Confidence
<p>
  <img width="55%" alt="graph1_scatter" src="https://github.com/user-attachments/assets/74b631a8-e7f0-4152-8f5a-4151a8b1aa8a" />
</p>

---

### Service Quality Distribution
<p>
  <img width="55%" alt="graph2_histogram" src="https://github.com/user-attachments/assets/8e4f8c93-be98-413f-b868-b6e258258087" />
</p>

---

### Environmental Impact (Noise Level)
<p>
  <img width="55%" alt="graph3_boxplot" src="https://github.com/user-attachments/assets/faf3c2f3-9e4d-4741-856b-c390e4c2768c" />
</p>

---

## 📈 Key Findings

- 📌 Service response time has a strong negative correlation with satisfaction (**r = -0.60**)
- 📌 Faster response (≤15 mins) leads to significantly higher customer confidence
- 📌 Each additional minute delay reduces satisfaction by ~0.30 points
- 📌 Noise level and air quality negatively impact satisfaction
- 📌 Door status shows no significant impact

---

## 📊 Statistical Analysis

### Correlation Analysis

To understand relationships between numerical variables, a correlation matrix was generated.

<p>
  <img width="55%" alt="graph4_corrplot" src="https://github.com/user-attachments/assets/2c0733d9-796f-4b3b-a804-c17989a75d0a" />
</p>

### 📊 Key Observations
- Service response time shows a strong negative correlation with service quality score (r ≈ -0.60)
- Air quality index also shows a strong negative relationship
- Most other variables show weak or negligible correlations

---

### Hypothesis Testing

- ✔ Motion detection vs satisfaction → **Significant**
- ❌ Door open vs satisfaction → **Not significant**

---

### ANOVA Results

- ✔ Timeliness Group → Highly significant (p < 0.001)
- ✔ Noise Group → Highly significant (p < 0.001)

---

## 🤖 Predictive Modelling

### Simple Linear Regression
- R² = 0.36

### Multiple Regression Model
- R² = 0.884 (strong predictive power)

### Key Predictors:
- Service response time (strong negative effect)
- Air quality (negative effect)
- Noise level (negative effect)
- Motion detection (positive effect)

---

## 📉 Model Evaluation

RMSE (Prediction Error):

```text
RMSE = 6.76
```

## 📊 Final Decision

Based on **descriptive, inferential, and predictive statistical analysis**, we:

> ❌ **Reject H₀ (Null Hypothesis)**  
> ✔ **Accept H₁ (Alternative Hypothesis)**

This confirms that **timely service updates significantly increase customer confidence and satisfaction**.
