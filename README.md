# Olist E-commerce: Customer Repurchase & Coupon Optimization Dashboard

**Author:** Alberto Marqués  
**Tools:** Python · SQL · Tableau  
**Dataset:** [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)  
**Interactive Tableau Dashboard:** [View Dashboard](https://public.tableau.com/views/Libro1_17821480821720/4_TopCategoriesBoxplot?:language=es-ES&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

---

## Overview

An end-to-end data analytics project using the Olist E-commerce dataset. This project designs a data-driven CRM coupon strategy by analyzing transaction health, diagnosing customer retention drop-offs, and calculating personalized, margin-safe discount thresholds using statistical dispersion models in Tableau.

---

## 🎯 Project Objective
Optimize Olist's marketing margins by designing a predictive and automated coupon strategy. Instead of applying blanket discounts that erode profitability, this project utilizes customer behavioral timelines and product category price-dispersion to issue hyper-targeted, profitable vouchers.

---

## ⚙️ Data Engineering & ETL Pipeline (SQL & Python)

Before designing the visualizations in Tableau, the raw Olist relational database underwent a structured ETL process using SQL and Python to clean, aggregate, and compute complex retention metrics.

### 🐍 Python Data Cleaning & Database Migration Pipeline
Python (Pandas & SQLAlchemy) was leveraged to design a robust, custom ETL pipeline to clean the raw datasets, execute feature engineering, and automate the database migration:

* **Advanced Data Cleaning:** Diagnosed structural discrepancies across datasets; resolved spatial data inflation by dropping duplicate rows within `geolocation` based on a unique subset of zip code prefixes (`geolocation_zip_code_prefix`).

* **Category Mapping & Imputation:** Discovered missing string translations between the operational product log and the translation reference table. Created an automated text patch to append custom localized definitions (`pc_gamer` and `kitchen_portables_and_food_preparators`) directly into a key-value dictionary, re-mapping Portuguese entries into English across the entire `products` dataset.

* **Automated MySQL Schema Migration:** Programmed a secure database engine using SQLAlchemy to instantiate the `Brazilian_Ecommerce` schema from scratch. Spec-defined strict relational data types manually for every single entity attribute (enforcing `VARCHAR`, `INT`, `FLOAT`, and `DATETIME` limits) before executing a batch pipeline via `.to_sql()` to populate the production server database.

### 📝 Advanced SQL Behavioral Modeling & Window Functions
SQL was utilized as the primary statistical engine to validate metrics, calculate exact baselines, and model the core relational structure from the `Brazilian_Ecommerce` schema:
* **Manual Median Computations:** Engineered complex mathematical pipelines to extract exact financial and operational medians directly from the database. Implemented Window Functions (`ROW_NUMBER() OVER (PARTITION BY)`) combined with `FLOOR` and `CEIL` position checks to compute both the **Median Ticket Size per Category** and the **74-Day Median Time to Repurchase**, circumventing SQL's lack of a native median function.

* **Granular Cohort Isolation:** Developed self-joining Common Table Expressions (CTEs) to map unique historical timelines per customer (`customer_unique_id`). Executed chronological ranking to track distinct purchase orders, measuring precise deltas via `DATEDIFF` to classify user acceleration.

* **Customer Retention Table Engineering:** Architected the final analytical model to power Tableau's retention dashboards. By combining CTE filters with a strategic `LEFT JOIN` targeting row orders (`ranked_rows = 1` vs `ranked_rows = 2`), the query isolates a user's exact first-to-second purchase interval in days while maintaining `NULL` structures for single-buyers—effectively designing the operational data model from scratch.

---

## 🗺️ Dashboard Architecture & Storytelling Flow
The project is structured across four interactive dashboards designed for a "Top-Down" executive presentation:

1. **Monthly GMV (Executive Overview):** Monitors macroeconomic business health, tracking GMV, Order Volumes, and Active Customers. It isolates Olist's **Net Profit** based on its standard **10% marketplace commission (take-rate)**.

2. **Purchase Behavior & Regional Mapping (Retention Diagnostics):** Highlights the core retention challenge by contrasting **Churn Rate vs. Repeat Purchase Rate**. Includes an interactive map of Brazil to filter and isolate geographic clusters of loyal vs. one-time buyers.

3. **Repurchase Distribution (Behavioral Deep Dive):** Explores the time-lag between first and second orders. Establishes a **Median of 74 days** and a **Mean of 115 days**, defining the exact operational window to trigger automated retention campaigns.

4. **Top Categories & Boxplot Strategy (Actionable ROI):** The core algorithmic engine. It runs pricing data through boxplots to assess category dispersion. 

   * **High Dispersion:** Automatically sets a conservative **Median x 1.20** threshold with a **7% discount voucher**.

   * **Low Dispersion:** Automatically sets an aggressive **Q3 (75th Percentile) x 1.10** upsell trigger with a **5% discount voucher**.

---

## 🧠 Business Logic & Financial Justification

### 1. The CRM Automation Window (When to send)

* **The Trigger Window:** Based on our behavioral analysis, the **Median days to repurchase is 74 days**. The automated coupon is dispatched exactly on **Day 75**—targeting customers the moment they transition from *Accelerated* to *At-Risk* status.

* **Psychological Urgency:** To maximize conversion and create immediate purchase intent (FOMO), the voucher features a strict **15-day expiration window** (valid from **Day 75 to Day 90**).

* **The Strategic Buffer:** If the customer fails to convert during the initial 15-day window, the system triggers a final "Last-Chance" flash campaign just before **Day 115 (The Mean)**. Instead of reminding them of a lapsed voucher, the CRM issues a new **48-hour reactivation code**. This acts as Olist's final profitable defense line to rescue the user before they drift into the cold retention tail (up to **609 days**).

### 2. Safeguarding Profit Margins (Where the money comes from)

* **The Dynamic Source:** The real monetary discount is calibrated based on category risk. We offer a **7% discount** in high-dispersion categories (leveraging the safer, conservative Median threshold) and a **5% discount** in low-dispersion categories (where higher average basket sizes require tighter margin protection). This effectively reinvests a strategic portion of Olist's 10% marketplace commission directly back into customer retention.

* **The Basket Upsell:** The strategy effectively forces a **10% to 20% growth in Average Order Value (AOV)** by mandating the calculated *Minimum Purchase Threshold* to unlock the fixed discount value. Retaining an at-risk customer on Day 73 by sacrificing 5% to 7% of the take-rate is **5x more cost-effective** than paying high Customer Acquisition Costs (CAC) to replace them via paid digital marketing.

---

## 🚀 Future Roadmap: Phase 2 (Next Steps)

### 📌 Category-Specific Time Triggers
While the Phase 1 model implements a 74-day Global Median as a baseline for brand re-engagement, product lifecycles vary. Immediate accessory needs (e.g., phone cases) require short-term triggers, whereas durable goods require longer windows. Phase 2 will scale into category-specific time-triggers to prevent coupon fatigue and optimize touchpoint precision.

### 📌 Automated Cross-Selling Engine
Developing predictive models to trigger a coupon for a "Target Category" based on a purchase within the Top 10 categories. For example, triggering a tailored discount for textiles exactly 7 days before the historic category purchase median, preventing margin sacrifice if organic buying behavior occurs early.

### 📌 Data Sparsity & Cold Start Mitigation
In cases where niche cross-category intersections lack statistical significance, the data model will execute a structured Fallback Cascade:

1. **Macro-Category Clustering:** Grouping specific items into broader parent clusters (e.g., Furniture).

2. **Target Base Median:** Adopting the overall median behavior of the target category.

3. **Industry Benchmarking:** Applying global e-commerce parameters as seed variables until regional Olist data matures.

---

## 🛠️ Tech Stack & Data Model
* **BI Tool:** Tableau Public
* **Data Source:** Olist E-commerce Relational Schema (CSV)
* **Data Model Components:** `orders.csv`, `customers.csv`, `items.csv`, `products.csv`, `payments.csv`, and a custom analytical table `customer_retention_first_purchase.csv` mapping client repurchase intervals.
