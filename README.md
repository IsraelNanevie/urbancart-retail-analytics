# 🛍️ UrbanCart Retail: Customer Behavior & Profitability Analysis (SQL, Python & Power BI)

![Python](https://shields.io)
![PostgreSQL](https://shields.io)
![Power BI](https://shields.io)
![Gamma](https://shields.io)

## 📌 Project Overview
This end-to-end **Data Analytics** and **Business Intelligence** project explores omnichannel customer purchasing behavior and product profitability for **UrbanCart Retail** across **5,120 raw POS transactions** (~4,850 validated orders) spanning 2024–2025. The goal is to diagnose margin erosion, evaluate promotional discount elasticity, and analyze customer segmentation across demographics and subscription tiers to deliver actionable merchandising and pricing recommendations.

---

## 📊 Dataset
* **Raw Records Audited:** 5,120 POS transactions (`~4,850 validated orders` after deduplication and outlier removal)
* **Analysis Period:** January 2024 – December 2025
* **Features Included:** Transaction ID, Order Date, Customer ID, Gender, Age, Age Group, Region, Category (Apparel, Footwear, Accessories), Product Name, Unit Price, Unit Cost, Quantity, Discount Rate, Gross Revenue, Discount Amount, Net Revenue, Total Cost, Net Profit, Payment Method, Subscription Status, Review Rating, and Return Status.

---

## 🛠️ Tools & Technologies
* **Python (Pandas, NumPy):** Exploratory Data Analysis (EDA), data quality auditing, ETL cleaning, and feature engineering.
* **PostgreSQL:** Relational database modeling, CTEs, Window Functions (`LAG`, `DENSE_RANK`), and analytical BI view creation (`vw_urbancart_dashboard`).
* **Power BI (DAX):** Star-schema data modeling, custom `Date_Table`, 8 explicit DAX measures, and an interactive 2-page executive dashboard.
* **Gamma AI & Documentation:** Executive summary report (`UrbanCart_Retail_Project_Report.docx`) and stakeholder presentation deck (`.pptx`).

---

## ⚙️ Project Workflow & Steps

### 1. Exploratory Data Analysis & Auditing (Python)
* Profiled the raw POS dataset (`5,120 rows × 16 columns`) using `.shape`, `.info()`, `.dtypes`, `.isnull().sum()`, and `.duplicated().sum()` prior to applying transformations.
* Diagnosed six systemic data quality anomalies: 120 duplicate `Transaction_ID` rows, text-formatted currency and discount strings (`$`, `USD`, `%`), three conflicting date formats, inconsistent categorical casing and whitespace, impossible age/quantity outliers (`-5`, `150`, `<= 0`), and missing values.

### 2. Data Cleaning & Feature Engineering (Python)
* Removed 120 duplicate records, unified `Order_Date` into `YYYY-MM-DD` format, and normalized categorical text across `Region`, `Gender`, `Category`, and `Subscription_Status`.
* Converted `Unit_Price` and `Discount_Applied` into floats, imputed missing prices using **product-level median pricing**, removed corrupted rows with non-positive quantities (`<= 0`), and imputed age outliers (`< 18` or `> 100`) with the median while preserving `NULL` review ratings.
* Engineered business metrics including `Gross_Revenue`, `Discount_Amount`, `Net_Revenue`, `Total_Cost`, `Net_Profit`, and demographic `Age_Group` cohorts (`18-25`, `26-35`, `36-50`, `51+`).

### 3. Business Analysis via SQL (PostgreSQL)
* Loaded the cleaned dataset into a strongly-typed PostgreSQL table (`sales`) and exposed it via an analytical reporting view (`vw_urbancart_dashboard`).
* Wrote SQL queries using `GROUP BY`, CTEs, and Window Functions (`LAG()`, `DENSE_RANK()`) to answer core business questions:
  * *How are net revenue, net profit, and Month-over-Month (MoM) growth trending across 2024–2025?*
  * *Do steep promotional discounts (`20%–30%`) lift average basket size, or do they erode profit margins?*
  * *Which product categories and SKUs generate the highest net profit versus return rates?*
  * *How do repeat purchase rates and spending compare across age groups and subscription tiers?*
  * *Who are the top 10 VIP customers by Customer Lifetime Value (CLV)?*

### 4. Interactive Dashboard (Power BI)
* Connected PostgreSQL (`vw_urbancart_dashboard`) to **Power BI Desktop** in a star-schema model with a dedicated `Date_Table` and 8 explicit DAX measures inside `_Measures`.
* Built a 2-page interactive report (**Page 1: Executive Overview** and **Page 2: Customer & Discount Deep-Dive**) with dynamic slicers for **Year, Region, and Subscription Status**.

### 5. Reporting & Presentation (Gamma)
* Compiled key findings, data methodology, and strategic recommendations into a structured Word report (`docs/UrbanCart_Retail_Project_Report.docx`).
* Designed a visual executive slide deck using **Gamma** (`docs/UrbanCart_Executive_Presentation.pptx`) for stakeholder review.

---

## 📈 Power BI Dashboard Preview

### Page 1: Executive Sales & Profitability Overview
![Executive Sales & Profitability Overview](powerbi/page1_executive_overview.png)

### Page 2: Customer Behavior & Discount Deep-Dive
![Customer Behavior & Discount Deep-Dive](powerbi/page2_customer_deep_dive.png)

---

## 💡 Key Results & Business Insights
* **Discount Elasticity:** Across all five discount tiers (`0%` to `30%`), **Average Basket Size remains flat at ~1.9–2.0 units per order**, while `20%–30%` discounts sharply compress net profit margins without lifting volume.
* **Top Profit Drivers:** High-ticket Footwear and Outerwear SKUs (**Leather Boots**, **Running Sneakers**, and **Denim Jackets**) generate the largest share of **Total Net Profit** due to stronger per-unit dollar margins.
* **Demographic & Regional Reach:** Revenue is distributed across all four sales regions (`North`, `South`, `East`, `West`) with core purchasing volume concentrated in the **26–50** age cohorts.
* **Product Quality & Returns:** Overall product return rates average **~12%**, requiring SKU-level tracking via the dashboard's conditional quality matrix.

### 🎯 Strategic Recommendations
1. **Cap Standard Discounts at 15%:** Replace flat `20%–30%` markdowns with tiered bundle offers (e.g., *"Buy 2 items, get 15% off"*) to protect net margin while incentivizing multi-item baskets.
2. **Prioritize High-Margin SKUs:** Reallocate paid marketing spend toward Footwear and Outerwear (`Leather Boots`, `Running Sneakers`, `Denim Jackets`) to maximize Return on Ad Spend (ROAS).
3. **Boost Subscriber Conversions:** Target repeat non-subscribers in the `26–50` age brackets with early-access loyalty perks rather than margin-eroding coupons.
4. **Enforce POS Validation Rules:** Implement checkout input checks to block non-positive quantities (`<= 0`), standardize text fields, and prevent duplicate transaction writes.

---

## 🚀 How to Run This Project

1. **Clone the Repository**
   ```bash
   git clone https://github.com
   cd urbancart-retail-analytics
   ```

2. **Install Python Dependencies**
   ```bash
   pip install pandas numpy
   ```

3. **Generate, Explore & Clean the Data**
   * Run `python scripts/00_generate_data.py` to generate the reproducible messy dataset (`data/urbancart_messy_sales.csv`).
   * Run `python scripts/01_data_cleaning.py` to execute the EDA audit, clean anomalies, and export `data/urbancart_clean_sales.csv`.

4. **Execute SQL Queries**
   * Create a database named `urbancart_db` in **PostgreSQL** and run `sql/02_business_analysis.sql` in **pgAdmin** to build the schema, load the data, and create `vw_urbancart_dashboard`.

5. **View Dashboard & Presentation**
   * Open `powerbi/urbancart_dashboard.pbix` in **Power BI Desktop**.
   * View the full report in `docs/UrbanCart_Retail_Project_Report.docx` and the summary slides in `docs/UrbanCart_Executive_Presentation.pptx`.

---

## 👤 Author
**Israel Nanevie**  
Aspiring Data Analyst | Excel • SQL • Python • Power BI  
* 📧 Email: Israelnanevie1@gmail.com  
* 🐙 GitHub: [github.com/IsraelNanevie](https://github.com)  
* 💼 LinkedIn: [linkedin.com/in/israel-nanevie](https://www.linkedin.com/in/israel-nanevie/)
