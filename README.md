# 🌙 Zippto Night Owl — Midnight Delivery Business Analysis

### AccioJob AI Open Challenge 2026 | Round 2 — Data Analyst Build

**Business Question:** Are late-night orders making or losing money?

---

## 📌 1. Project Overview

Zippto introduced midnight food delivery operations from **12:00 AM to 4:00 AM** across four Indian cities.

The objective of this project is to evaluate whether midnight delivery creates sustainable business value or results in financial losses.

This end-to-end Data Analytics project examines customer demand, delivery performance, refunds, revenue, operating costs, contribution margins, repeat customer behaviour, and a free-delivery experiment.

The analysis combines Python, SQL, statistical analysis, and Power BI to convert raw operational data into actionable business recommendations.

## 🎯 2. Business Objectives

- Evaluate the financial sustainability of midnight delivery.
- Compare day and night business performance.
- Measure revenue, refunds, and contribution per order.
- Identify city-level operational and profitability differences.
- Understand midnight customer acquisition and repeat behaviour.
- Evaluate the impact of a free-delivery experiment.
- Recommend strategies to improve midnight unit economics.

## ❓ 3. Key Business Questions

1. What percentage of total orders are generated during midnight hours?
2. Is midnight delivery more or less profitable than daytime delivery?
3. Which cities generate the highest midnight revenue and contribution?
4. How do delivery times and delays differ between day and night?
5. What percentage of midnight customers place repeat orders?
6. Do refunds increase during midnight operations?
7. Does free delivery increase midnight customer activity?
8. Does the free-delivery experiment improve contribution per assigned customer?
9. Should Zippto expand, optimize, or reconsider its midnight delivery model?

## 🕒 4. Business Definitions

| Definition | Business Rule |
|---|---|
| Night Operations | 12:00 AM – 3:59 AM |
| Day Operations | 4:00 AM – 11:59 PM |
| Midnight Order | Order created during night hours |
| Delivered Order | Order with delivered status |
| Night Order Share | Night delivered orders / Total delivered orders |
| Repeat Customer | Customer with more than one qualifying midnight order |
| Contribution per Order | Revenue contribution after applicable variable costs |

All time-based classifications use Indian Standard Time (IST).

## 🗂️ 5. Dataset Overview

The project uses Zippto's operational datasets, covering:

- Customer information
- Order transactions
- Rider information
- Store information
- Rider operating costs
- Experiment assignments

### Data Tables

| Table | Purpose |
|---|---|
| Customers | Customer demographics and signup information |
| Orders | Order transactions, GMV, discounts, refunds, and delivery performance |
| Riders | Rider identification and city information |
| Stores | Store identification and midnight availability |
| Rider Cost | Hour-wise rider cost per order |
| Experiment Assignment | Customer experiment groups |

## 🛠️ 6. Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.11 | Data analysis and processing |
| Pandas | Data cleaning and manipulation |
| NumPy | Numerical calculations |
| SciPy | Statistical testing |
| Matplotlib | Data visualization |
| Seaborn | Exploratory visualizations |
| Jupyter Notebook | Interactive analysis |
| MySQL | Database storage and querying |
| SQLAlchemy | Database connectivity |
| PyMySQL | MySQL connection |
| Power BI | Interactive business intelligence dashboard |
| Git & GitHub | Version control and project documentation |

## 🔍 7. Project Workflow

### Phase 1 — Data Understanding
- Inspected the available datasets.
- Examined table structures, columns, and data types.
- Identified missing values, duplicates, and inconsistent records.
- Understood relationships between customers, orders, riders, stores, and experiments.

### Phase 2 — Data Cleaning and Preparation
- Handled missing and inconsistent values.
- Checked duplicate records.
- Validated order statuses and transaction values.
- Standardized date and time fields.
- Classified transactions into day and midnight periods.
- Prepared analysis-ready datasets.

### Phase 3 — Exploratory Data Analysis
- Analyzed order volume and GMV.
- Compared midnight and daytime demand.
- Examined hourly and weekly trends.
- Evaluated customer and city-level performance.
- Investigated refunds and delivery performance.

### Phase 4 — Business and Financial Analysis
- Calculated gross and net GMV.
- Evaluated average order value.
- Estimated contribution per order.
- Compared midnight and daytime unit economics.
- Examined rider costs and operational assumptions.

### Phase 5 — Customer and Experiment Analysis
- Measured midnight customer activity.
- Evaluated repeat-customer behaviour.
- Compared free-delivery and control groups.
- Examined order lift and contribution per assigned customer.
- Performed statistical significance testing.

### Phase 6 — Power BI Dashboard
Developed an interactive four-page dashboard to communicate business performance and operational insights.

### Phase 7 — Business Recommendations
Converted analytical findings into practical recommendations for operational efficiency and sustainable growth.

## 📊 8. Key Performance Indicators

| KPI | Description |
|---|---|
| Total Delivered Orders | Successfully delivered orders |
| Gross GMV | Gross merchandise value |
| Net GMV | GMV after applicable refunds |
| Average Order Value | Average order value |
| Night Order Share | Midnight orders as a percentage of delivered orders |
| Night Contribution | Estimated midnight contribution |
| Contribution per Order | Contribution divided by delivered orders |
| Night On-Time Rate | Percentage of midnight orders delivered on time |
| Night Repeat Rate | Percentage of midnight customers placing repeat orders |
| Refund Rate | Refunds relative to applicable order value |

## 📈 9. Key Findings

| Metric | Finding |
|---|---:|
| Cleaned delivered orders | 316,981 |
| Midnight delivered orders | 29,343 |
| Midnight order share | 16.89% |
| Midnight contribution per order | -₹21.52 |
| Day contribution per order | +₹97.17 |
| Midnight repeat-customer rate | 85.72% |
| Midnight refund rate | 2.72% |
| Day refund rate | 1.81% |
| Free-delivery order lift per assigned user | +14.85% |

*Figures reflect the project's reported analysis results. Refer to the notebooks and final analysis report for calculation definitions and supporting methodology.*

## 🧪 10. Free-Delivery Experiment

The project evaluates whether free delivery improves midnight customer activity and business contribution.

### Experiment Results

| Metric | Control / Comparison | Free Delivery |
|---|---:|---:|
| Contribution per assigned user | ₹40.30 | ₹27.82 |

**Key observations:**

- Free delivery increased midnight orders per assigned user by 14.85%.
- Contribution per assigned user decreased from ₹40.30 to ₹27.82.
- The difference in midnight buyer conversion was not statistically significant.

**Business interpretation:**

Free delivery generated additional order activity, but the increase did not translate into improved contribution per assigned customer.

Therefore, increasing order volume alone should not be treated as evidence of improved profitability.

## 📊 11. Power BI Dashboard

The project includes a four-page interactive Power BI dashboard.

### Dashboard Pages

**Page 1 — Executive Overview**
- Total delivered orders
- Gross GMV and Net GMV
- Average order value
- Night order share
- Night versus day comparisons
- City-level business performance

**Page 2 — Night Operations**
- Midnight delivered orders
- On-time delivery rate
- Delayed orders
- Hourly demand analysis
- City-level delivery performance
- Weekly midnight order trends

**Page 3 — City & Profitability**
- Night net GMV
- Night contribution
- Contribution per midnight order
- Rider cost analysis
- City-level profitability comparisons

**Page 4 — Customers & Experiments**
- Unique midnight customers
- Repeat customers
- Repeat-customer rate
- Orders per customer
- Customer growth trends
- Experiment group comparison

### Download the Interactive Dashboard

**File:** `Zippto_Night_Owl_Dashboard_Style.pbix`

**Location:** `dashboard/`

[Open Power BI Dashboard File on GitHub](dashboard/Zippto_Night_Owl_Dashboard_Style.pbix)

**How to view:** Download the `.pbix` file and open it using Microsoft Power BI Desktop. GitHub does not directly preview Power BI files.

## 💡 12. Business Recommendations

Based on the reported financial and experiment findings:

1. **Avoid immediate expansion:** Do not scale the existing midnight operating model until unit economics improve.
2. **Optimize city-level operations:** Identify cities and operating hours with the highest cost pressure.
3. **Improve contribution per order:** Review delivery pricing, discounts, and variable operating costs.
4. **Use targeted promotions:** Avoid applying free delivery universally without measuring incremental contribution.
5. **Retain repeat customers:** Investigate customer retention opportunities while monitoring acquisition and servicing costs.
6. **Continue controlled experiments:** Test alternative promotional strategies and evaluate statistical significance.
7. **Monitor operational KPIs:** Track midnight demand, delivery performance, refunds, and contribution regularly.

## ⚠️ 13. Assumptions and Limitations

- Midnight operations are defined as 12:00 AM to 3:59 AM IST.
- Financial contribution depends on the revenue and cost assumptions documented in the analysis.
- Rider costs and store operating costs should be validated before treating estimated contribution as final operating profit.
- Customer repeat behaviour depends on the selected analysis period and qualifying-order definition.
- Experiment results should be interpreted using appropriate statistical testing.
- The findings apply to the available dataset and should not automatically be generalized to all future operations.

## 📁 14. Repository Structure

```text
acciojob-zippto-night-owl/
│
├── data/
│   ├── raw/
│   └── processed/
│
├── dashboard/
│   └── Zippto_Night_Owl_Dashboard_Style.pbix
│
├── docs/
│   └── Zippto_Night_Owl_Project_Requirements.docx
│
├── notebooks/
│   └── Python analysis notebooks
│
├── sql/
│   └── SQL scripts
│
├── reports/
│   ├── CFO_Executive_Memo.md
│   └── Zippto_Final_Analysis_Report.md
│
├── src/
│   └── Python source files
│
├── tests/
│   └── Validation scripts
│
├── requirements.txt
├── .gitignore
└── README.md
```

*The structure above describes the intended organization. Keep only files and folders that are actually present in the repository.*

## 📦 15. Project Deliverables

- Cleaned and analysis-ready datasets.
- Python notebooks for data preparation and analysis.
- SQL scripts and database analysis.
- Business and financial analysis.
- Customer and experiment analysis.
- Four-page interactive Power BI dashboard.
- Project requirements documentation.
- CFO executive memo.
- Final analytical report.
- GitHub repository with project documentation.

## 🚀 16. Project Status

| Project Component | Status |
|---|---|
| Data profiling | Completed |
| Data cleaning | Completed |
| Exploratory analysis | Completed |
| Business analysis | Completed |
| Unit economics analysis | Completed |
| Experiment analysis | Completed |
| Power BI dashboard | Completed |
| Project documentation | Prepared |
| Final validation | Pending final review |

## 👨‍💻 17. Author & Project Information

**Project:** Zippto Night Owl — Midnight Delivery Business Analysis

**Challenge:** AccioJob AI Open Challenge 2026

**Round:** Round 2 — Data Analyst Build

**Category:** Data Analytics / Business Intelligence

**GitHub Repository:**  
https://github.com/Sriramgoud0811/acciojob-zippto-night-owl

**Portfolio:**  
https://sri-ram-goud-data-ai-portfolio.ai.studio

**GitHub Profile:**  
https://github.com/Sriramgoud0811

---

### Final Business Conclusion

Midnight delivery demonstrates meaningful customer demand and repeat engagement, but the reported negative contribution per order raises concerns about financial sustainability.

Zippto should prioritize improving midnight unit economics, optimizing operating costs, and testing targeted promotional strategies before expanding the midnight delivery model.

**The objective is not simply to increase orders — it is to build a profitable and sustainable midnight delivery business.**
