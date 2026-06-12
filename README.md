# Customer Retention at Olist — Designing a Discount Coupon Based on Purchase Behavior

**Author:** Alberto Marqués  
**Tools:** Python · SQL · Tableau  
**Dataset:** [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)

---

## Overview

This project analyses customer purchase behaviour on the Olist e-commerce platform to design a data-driven discount coupon strategy aimed at improving customer retention. The analysis covers commercial performance, customer segmentation, category-level revenue, and coupon viability under a worst-case financial scenario.

The central question driving the project:

> **Is it possible to design a segmented discount coupon that improves retention while remaining financially viable for Olist?**

---

## Business Context

Retaining an existing customer is 5–25× cheaper than acquiring a new one. Despite this, **97% of Olist customers make only one purchase and never return**, representing a significant untapped revenue opportunity. The project proposes a targeted coupon as a low-cost retention mechanism bridging the gap between one-time buyers and loyal customers.

---

## Project Structure

```
├── data/                  # Raw and processed datasets
├── sql/                   # SQL queries for data extraction and transformation
├── tableau/               # Tableau workbook (.twbx)
└── README.md
```

---

## Dashboard Summary

### Commercial Performance
- **Revenue per month** — bar chart showing growth from Oct 2016 to Aug 2018, peaking at ~R$1.15M in Nov 2017.
- **GMV (Gross Merchandise Volume)** — total platform GMV of R$15,374,497 over the analysis period (Jan 2017 – Aug 2018). Olist's net revenue is estimated at **10% of GMV = R$1,537,450**.

### Customer Segmentation
- **Total customers:** 93,097
- **One-time customers:** 97% — never returned after first purchase
- **Repeat customers:** 3% — purchased more than once
- Of repeat buyers, **92% stopped after the 2nd purchase**, with a median of 76 days and a mean of 115 days between the 1st and 2nd order.

### Sales Volume by Category
Top 5 best-selling categories (40% of total volume):

| Category | Orders | Share |
|---|---|---|
| Health & Beauty | 8,610 | 10% |
| Home Decor | 9,267 | 10% |
| Sports & Leisure | 7,512 | 8% |
| Computers Accessories | 6,517 | 7% |
| Furniture & Decor | 6,258 | 7% |

- **Median ticket across the top 5 categories: R$87**
- Significant price dispersion across all categories (box plot analysis)

### Coupon Design — Worst-Case Scenario

| Parameter | Value |
|---|---|
| Olist net revenue | R$1,537,450 |
| Target audience | 93,096 customers with exactly 1 purchase |
| Minimum basket value | R$90 (slightly above median R$87) |
| Applicable discount | 15% |
| Time limit for use | 2 months (aligned to 76-day median between purchases) |
| Applicable categories | Top 5 best-selling categories only |
| Total programme cost (worst case) | R$1,256,749 |
| **Olist net balance after programme** | **R$280,701** |

The worst-case scenario assumes **100% coupon redemption** across the full eligible segment — an unlikely ceiling that nonetheless leaves Olist solvent with a R$280K buffer.

### Retention vs. Acquisition
A contextual analysis comparing the cost of retaining existing customers (CRC: R$6–34 per user) against acquiring new ones (CAC: R$700–4,200), demonstrating why loyalty is the primary profitability lever in e-commerce.

---

## Key Findings

1. **97% of customers never return** — the retention problem is structural, not marginal.
2. **92% of repeat buyers stop at 2 purchases** — the second purchase is the critical conversion moment.
3. **The median time to second purchase is 76 days** — this defines the optimal coupon delivery window.
4. **A 15% discount on baskets ≥R$90 is financially viable** even under worst-case assumptions.

---

## Next Steps

1. **Design an A/B test** on existing customers with one purchase (no older than 3 months) to verify whether the coupon statistically influences a second purchase before full rollout.
   - If statistically significant → apply to the full 93,000-customer segment.
   - If not significant → adjust discount value, target segment, or delivery timing.

2. **Onboarding A/B test** to determine the optimal moment to deliver the coupon:
   - At the time of purchase
   - One or two weeks after purchase
   - One month after purchase

3. **Design more targeted coupons** based on the customer's relationship with Olist (RFM segmentation, category affinity, ticket size).

---

## Tools & Methods

- **SQL** — data extraction, aggregation, and customer segmentation queries
- **Python** — Data Wrangling
- **Tableau** — interactive dashboards for commercial performance, customer behaviour, category analysis, and coupon design
- **Dataset** — Olist Brazilian E-Commerce public dataset (Kaggle), covering orders from Oct 2016 to Aug 2018

---

## How to Run

1. Clone the repository
2. Run the Python notebooks
3. Load the Olist dataset into your SQL environment (schema in `/sql/`)
4. Open the Tableau workbook (`/tableau/`) for interactive exploration

---

## License

This project uses the [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), made available under the [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) licence.
