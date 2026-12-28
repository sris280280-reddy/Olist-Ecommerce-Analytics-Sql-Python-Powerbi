## Olist E-Commerce: Sustainable Growth, Retention & Customer Experience

An end-to-end e-commerce data analytics project uncovering growth bottlenecks, retention levers, delivery bottlenecks, and unit economics across 99,441 Brazilian marketplace orders (2016–Aug 2018) using PostgreSQL, Python, and Power BI.

---

## Overview

Olist scaled rapidly during 2017 (nearly 9x monthly growth) before plateauing around ~$0.9M/month in 2018. This project evaluates 96,478 delivered orders ($13.22M in product revenue) to identify why acquisition-led growth stalled and how repeat buyer retention, delivery reliability, and basket expansion can unlock sustainable revenue.

---

## Problem Statement

While Olist operates at large marketplace scale with a healthy 4.16/5 average review score, growth has stalled due to structural behavioral and operational bottlenecks:
* **Severe One-Time Churn:** 97% of customers purchase only once.
* **Flat Basket Economics:** Average Order Value (AOV) remains locked inside a narrow $124–$149 band.
* **Logistics & Freight Friction:** Late deliveries severely degrade customer satisfaction, while freight adds 16.63% on top of product prices.

---

## Dataset

* **Source:** Olist Brazilian E-Commerce Public Dataset (9 relational tables covering 2016 to August 2018)
* **Data Volume:**
  * **Orders:** 99,441 total orders (96,478 delivered / 97.02%; 2,963 non-delivered)
  * **Order Items:** 112,650 item-level records
  * **Payments:** 103,886 payment records across credit card, boleto, voucher, and debit card
  * **Customers:** 93,358 unique delivered customers (`customer_unique_id`)
* **Scope & Proxies:** Revenue and AOV metrics use delivered orders only and exclude freight. Because COGS, CAC, and discount codes are absent, freight-to-price ratio (16.63%) and voucher share (3.81%) serve as unit-economic proxies.

---

## Tools and Technologies

* **PostgreSQL (`Ecommerce_db`, port `5433`):** Relational schema modeling and validated analytical SQL views (`vw_order_summary`, `vw_product_summary`)
* **Python (`pandas`, `SQLAlchemy`, `SciPy`, `seaborn`):** Automated ETL ingestion, RFM customer segmentation, hypothesis testing (Chi-Square), and statistical visualizations
* **Power BI:** Two-page interactive executive dashboard tracking revenue, AOV, freight ratios, regional delivery SLA performance, and customer retention
* **Jupyter Notebook:** End-to-end exploratory analysis and statistical modeling environment

---

## Methods

1. **ETL & Data Warehousing (Python + PostgreSQL):**
   * Ingested 9 raw CSV tables into PostgreSQL (`Ecommerce_db`) via SQLAlchemy.
   * Built governed SQL summary views (`vw_order_summary`, `vw_product_summary`) to standardize revenue, freight, payment splits, and delivery timeliness across tools.
2. **Pareto & Geographic Concentration Analysis (SQL + Python):**
   * Evaluated revenue distribution across product categories and Brazilian states to isolate top revenue drivers and operational underperformers.
3. **RFM Segmentation & Statistical Hypothesis Testing (Python / SciPy):**
   * Segmented 93,358 unique customers into behavioral tiers (`Dormant High-Spenders`, `High-Val Recent 1x`, `Hibernating 1x`, `Recent 1x`, `At-Risk Repeat`, `Loyal Repeat`).
   * Conducted Chi-Square testing ($\chi^2 = 13,249.82, p < 0.0001$) to quantify the statistical impact of late deliveries on customer review scores.
4. **Executive BI & 90-Day Governance Roadmap (Power BI):**
   * Designed a two-page Power BI dashboard and translated findings into a phased 90-day operational roadmap.

---

## Key Insights

* **Growth Trajectory:** Monthly revenue climbed ~8.8x from $112K (Jan 2017) to a $988K Black Friday peak (Nov 2017), then plateaued between $839K and $978K in 2018 with a flat $137.04 overall AOV.
* **Retention & RFM Breakdown:** 97% of customers (90,557) bought once, while repeat buyers (2,801 customers; 3.0%) generated only 5.51% ($728K) of revenue. High-value one-time buyers (`Dormant High-Spenders` averaging $267.69 and `High-Val Recent 1x`) represent $9.42M (71.2%) of product revenue.
* **Pareto Category & Regional Risk:** The top 5 categories (`health_beauty` 9.3%, `watches_gifts` 8.8%, `bed_bath_table` 7.7%, `sports_leisure` 7.2%, `computers_accessories` 6.7%) drive 40% of revenue, while SP (38.3%), RJ (13.3%), and MG (11.7%) deliver 63.4%. High-volume categories like `bed_bath_table` (3.92) and `furniture_decor` (3.95) fall below the 4.16 average rating due to bulky fulfillment friction and 20%–25% freight ratios.
* **Delivery Timeliness Drives Ratings:** On-time deliveries average 4.29 stars, dropping to 3.29 when 1–3 days late and collapsing to 1.67 when 8–14 days late. Rio de Janeiro (13.47% late rate) and Bahia (14.04% late rate) run more than double São Paulo's 5.89% late rate.
* **Freight & Voucher Unit Economics:** Freight adds $2.20M (16.63%, or $22.79/order) on top of product prices, reaching $35–$43 per order in Northeast states (PE, CE, MA). Voucher-only payments average $62.45 ($86 basket) compared to $162.24 ($143 basket) for credit cards, showing promotions subsidize small baskets.

---

## Dashboard / Model / Output

* **SQL Views & Analytical Queries (`olist_ecommerce_queries.sql`):** Validated PostgreSQL views (`vw_order_summary`, `vw_product_summary`) and queries answering the five core management questions.
* **Python Statistical & RFM Notebook (`Olist_Ecommerce_Analysis.ipynb`):** Data ingestion script, RFM segmentation logic, Chi-Square statistical testing, and publication-grade charts.
* **Power BI Executive Dashboard (`.pbix`):** Two-page interactive report covering baseline health KPIs ($13.22M revenue, 96,478 delivered orders, $137.04 AOV, 4.16 rating), Pareto concentration, state SLA watchlists, and RFM win-back pools.
* **Executive Presentation Deck (`.pdf` / `.pptx`):** 10-slide board-ready strategy deck featuring six data-driven recommendations and a 90-day implementation roadmap.

---

## How to Run This Project

1. **Clone the Repository:**
   ```bash
   git clone https://github.com/sris280280-reddy/Olist-Ecommerce-Analytics.git
   cd Olist-Ecommerce-Analytics
   ```

2. **Install Required Python Libraries:**
   ```bash
   pip install pandas sqlalchemy psycopg2-binary scipy seaborn matplotlib jupyter
   ```

3. **Set Up PostgreSQL:**
   * Create a PostgreSQL database named `Ecommerce_db` (configured on port `5433` or your local port).
   * Update your database credentials (`username`, `password`, `host`, `port`) in the Python ingestion script/notebook.

4. **Run the Pipeline & Queries:**
   * Execute the Jupyter Notebook to ingest the 9 Olist CSV tables into PostgreSQL and run statistical/RFM analyses.
   * Run the `.sql` script in pgAdmin or `psql` to create `vw_order_summary` and `vw_product_summary` and execute business queries.

5. **Explore the Dashboard:**
   * Open the `.pbix` file in Power BI Desktop to interact with the two-page executive report.

---

## Results & Conclusion

Customer acquisition alone has hit a ceiling at ~$0.9M/month. Implementing six targeted actions—launching a 15–35 day post-delivery repeat flow and 90-day win-back campaign for 20.7K Dormant High-Spenders, enforcing carrier SLAs in RJ/BA, A/B testing a $150–$175 free-shipping threshold, requiring a $100+ minimum basket on vouchers, quality-gating low-rated categories, and tracking contribution margin—positions Olist to lift repeat rates from 3.0% to 5.0%, raise AOV from $137 to $150, and reduce late deliveries below 5%.

---

## Future Work

* **Contribution Margin & CAC Integration:** Incorporate seller take-rates, COGS, and customer acquisition costs into PostgreSQL and Power BI to track net LTV-to-CAC ratios.
* **Predictive Churn & Delay Scoring:** Train machine learning models to flag high-delay shipping routes at checkout and predict second-order conversion probability.
* **Live A/B Experimentation Tracking:** Automate cohort tracking views to measure lift from the $100 voucher minimum and $150–$175 free-shipping threshold tests.

---

## Author & Contact

* **Author:** N Srinivas Reddy
* **GitHub:** github.com/sris280280-reddy 
* **LinkedIn:** linkedin.com/in/n-srinivas-reddy-aa3822317
* **Email:** sris280280@gmail.com
