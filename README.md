# 🌙 Zippto Night Owl
### AccioJob AI Open Challenge 2026 | Round 2 — Data Analyst (Build)

**Business Question:** Are late-night orders making or losing money?

## 📌 Project Overview

Zippto introduced midnight delivery from 12 AM to 4 AM across four Indian cities. This project investigates whether late-night operations create sustainable business value or generate financial losses.

The analysis evaluates customer demand, delivery performance, refunds, contribution margins, customer repeat behaviour, and the impact of a free-delivery experiment.

## 🎯 Business Objectives

- Evaluate midnight delivery profitability.
- Compare day and night unit economics.
- Identify city-level profitability differences.
- Measure customer repeat behaviour.
- Evaluate the free-delivery experiment.
- Recommend data-driven operational decisions.

## 🛠️ Technology Stack

- Python
- Pandas and NumPy
- SciPy
- Jupyter Notebook
- SQL (planned)
- Streamlit (planned)

## 📂 Project Structure

```text
acciojob-zippto-night-owl/
├── data/
│   ├── raw/
│   └── processed/
├── docs/
├── notebooks/
├── sql/
├── dashboard/
├── reports/
├── src/
├── tests/
├── .gitignore
└── README.md
```

## 📊 Key Findings

| Metric | Finding |
|---|---:|
| Cleaned delivered orders | 316,981 |
| Midnight orders since launch | 29,343 |
| Midnight order share | 16.89% |
| Midnight contribution/order | -₹21.52 |
| Day contribution/order | +₹97.17 |
| Midnight repeat-customer rate | 85.72% |
| Midnight refund rate | 2.72% |
| Day refund rate | 1.81% |
| Free-delivery order lift per assigned user | +14.85% |

## 🧪 Experiment Finding

Free delivery increased midnight orders per assigned user by 14.85%.

However, contribution per assigned user decreased from ₹40.30 to ₹27.82. The difference in night buyer conversion was not statistically significant.

## 💡 Business Recommendation

Do not expand the existing midnight operating model yet.

Prioritize city-level cost optimization, targeted pricing experiments, and further controlled testing before scaling midnight delivery.

## 📑 Reports

- `reports/CFO_Executive_Memo.md`
- `reports/Zippto_Final_Analysis_Report.md`

## ⚠️ Project Status

Data profiling, cleaning, business analysis, unit economics, experiment analysis, and initial reporting completed.

SQL development, interactive dashboard, and deployment are planned next.

---

**Project:** Zippto Night Owl  
**Challenge:** AccioJob AI Open Challenge 2026  
**Category:** Data Analyst — Build Round
