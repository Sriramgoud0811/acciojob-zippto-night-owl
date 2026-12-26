
# ZIPPTO NIGHT OWL
## Business & Financial Analysis Report

### 1. Executive Summary

Zippto launched midnight delivery from 00:00 to 04:00 IST.
This analysis evaluates demand, delivery performance,
customer retention, refunds, unit economics and the free-delivery
experiment.

The analysis covers 316,981 cleaned delivered orders across
the available 16-week dataset.

Key finding: Midnight delivery has meaningful customer demand
but currently generates negative contribution after fixed store
costs. Free delivery increases order frequency but reduces
contribution per assigned user.

### 2. Data and Methodology

Tools: Python, Pandas, NumPy, SciPy and Jupyter Notebook.

Seven source datasets were separately profiled and validated.
Order records were standardized, deduplicated and converted
to Indian Standard Time where required.

Night period: 00:00 to before 04:00 IST.
Launch period: 28 September 2026 onward.

Refunds were linked to original delivered orders and attributed
to the original order's city and date.

### 3. Data Quality

- Raw order rows: 340,249
- Duplicate order rows removed: 3,702
- Remaining test rows excluded: 900
- Final cleaned order rows: 335,647
- UTC timestamps converted to IST: 102,224
- Refund transactions retained: 10,005

Missing delivery-minute values were preserved for cancelled
and refund transactions rather than imputed.

### 4. Answers to the 12 Business Questions

1. Cleaned delivered orders: 316,981.
2. Net GMV: Bengaluru ₹3.21 Cr; Mumbai ₹2.92 Cr;
   Gurugram ₹1.70 Cr; Hyderabad ₹1.68 Cr.
3. Night order share: 16.89%.
4. AOV: Night ₹475.08; Day ₹575.30.
5. On-time delivery: Night 80.31%; Day 66.58%.
6. Contribution per order: Night -₹21.52; Day +₹97.17.
7. Most negative night contribution per order:
   Hyderabad, -₹52.14.
8. Night repeat-customer rate: 85.72%.
9. Refund rate: Night 2.72%; Day 1.81%.
10. Duplicate order rows removed: 3,702.
11. Raw UTC timestamp rows: 102,224.
12. Free-delivery night-order lift: +14.85%.

### 5. Unit Economics

Night contribution per order is negative in all four cities.

- Bengaluru: -₹1.77
- Mumbai: -₹9.41
- Gurugram: -₹50.65
- Hyderabad: -₹52.14

Daytime contribution is approximately ₹98 per order.
Late-evening contribution is approximately ₹89–₹91 per order.

The main profitability problem is concentrated in the
midnight operating window.

### 6. Experiment Analysis

Control:
- 20,902 assigned users
- 13,589 night orders
- ₹40.30 contribution per assigned user

Free delivery:
- 21,098 assigned users
- 15,754 night orders
- ₹27.82 contribution per assigned user

Night orders per assigned user increased by 14.85%.

However, night buyer conversion increased only from 21.18%
to 21.53%. This difference was not statistically significant
(p = 0.377).

Contribution per assigned user decreased by ₹12.48.
This difference was statistically significant (p < 0.001).

### 7. Business Recommendation

Do not expand the current midnight model yet.

Continue daytime and late-evening operations.
Redesign midnight economics through city-specific cost
optimization and controlled pricing experiments.

Do not roll out free delivery universally at night.

Investigate Hyderabad and Gurugram first.
Evaluate Bengaluru separately because its midnight contribution
is closest to break-even.

### 8. Limitations

- The analysis covers the available launch-period dataset.
- Repeat usage does not prove long-term customer lifetime value.
- The experiment's order-frequency lift does not establish
  a significant conversion improvement.
- Fixed store costs were allocated across night-enabled
  stores and analysis nights.
- Forecasting and longer-term causal effects require
  additional validation.

### 9. Final Conclusion

Night delivery has demonstrated customer demand and repeat
usage, but the current midnight operating model is not
financially sustainable.

Zippto should optimize midnight unit economics before
expanding the service.
