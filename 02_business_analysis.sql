-- ============================================================================
-- 1. EXECUTIVE KPI SUMMARY
-- High-level snapshot of revenue, profit, margins, and return rate
-- ============================================================================
SELECT 
    COUNT(transaction_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(net_profit), 2) AS total_net_profit,
    ROUND((SUM(net_profit) / NULLIF(SUM(net_revenue), 0)) * 100, 2) AS profit_margin_pct,
    ROUND(COUNT(CASE WHEN is_returned = 'Yes' THEN 1 END) * 100.0 / COUNT(*), 2) AS return_rate_pct
FROM sales;


-- ============================================================================
-- 2. MONTHLY REVENUE & MONTH-OVER-MONTH (MoM) GROWTH (Window Functions)
-- Answers: How are sales trending over time, and where are the seasonal peaks?
-- ============================================================================
WITH monthly_metrics AS (
    SELECT 
        order_month,
        SUM(net_revenue) AS monthly_revenue,
        SUM(net_profit) AS monthly_profit,
        ROUND((SUM(net_profit) / NULLIF(SUM(net_revenue), 0)) * 100, 2) AS margin_pct
    FROM sales
    GROUP BY order_month
)
SELECT 
    order_month,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(monthly_profit, 2) AS monthly_profit,
    margin_pct,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY order_month)) * 100.0 / 
        NULLIF(LAG(monthly_revenue) OVER (ORDER BY order_month), 0), 
    2) AS mom_revenue_growth_pct
FROM monthly_metrics
ORDER BY order_month;


-- ============================================================================
-- 3. DISCOUNT IMPACT ON BASKET SIZE & PROFITABILITY
-- Answers: Do heavy discounts increase units per order, or just destroy margin?
-- ============================================================================
SELECT 
    CONCAT(ROUND(discount_rate * 100, 0), '%') AS discount_tier,
    COUNT(transaction_id) AS order_count,
    ROUND(AVG(quantity), 2) AS avg_units_per_order,
    ROUND(SUM(net_revenue), 2) AS total_net_revenue,
    ROUND(SUM(net_profit), 2) AS total_net_profit,
    ROUND((SUM(net_profit) / NULLIF(SUM(net_revenue), 0)) * 100, 2) AS profit_margin_pct
FROM sales
GROUP BY discount_rate
ORDER BY discount_rate;


-- ============================================================================
-- 4. CATEGORY & PRODUCT PERFORMANCE (Profitability & Quality Check)
-- Answers: Which products drive profit vs. which suffer from high returns/low ratings?
-- ============================================================================
SELECT 
    category,
    product_name,
    COUNT(transaction_id) AS total_orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(net_revenue), 2) AS net_revenue,
    ROUND(SUM(net_profit), 2) AS net_profit,
    ROUND((SUM(net_profit) / NULLIF(SUM(net_revenue), 0)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(review_rating), 2) AS avg_rating,
    ROUND(COUNT(CASE WHEN is_returned = 'Yes' THEN 1 END) * 100.0 / COUNT(*), 2) AS return_rate_pct
FROM sales
GROUP BY category, product_name
ORDER BY net_profit DESC;


-- ============================================================================
-- 5. CUSTOMER SEGMENTATION: SUBSCRIBERS VS. NON-SUBSCRIBERS & AGE GROUPS
-- Answers: Who are our most valuable customer segments?
-- ============================================================================
SELECT 
    age_group,
    subscription_status,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(transaction_id) AS total_orders,
    ROUND(SUM(net_revenue) / COUNT(DISTINCT customer_id), 2) AS revenue_per_customer,
    ROUND(AVG(net_revenue), 2) AS avg_order_value
FROM sales
GROUP BY age_group, subscription_status
ORDER BY age_group, subscription_status DESC;


-- ============================================================================
-- 6. TOP 10 VIP CUSTOMERS BY LIFETIME VALUE (CTEs & Window Ranking)
-- Answers: Who are our highest-spending repeat customers for loyalty rewards?
-- ============================================================================
WITH customer_summary AS (
    SELECT 
        customer_id,
        MAX(gender) AS gender,
        MAX(region) AS primary_region,
        MAX(subscription_status) AS is_subscribed,
        COUNT(transaction_id) AS total_orders,
        SUM(quantity) AS total_items_bought,
        ROUND(SUM(net_revenue), 2) AS lifetime_spend,
        ROUND(SUM(net_profit), 2) AS lifetime_profit,
        MAX(order_date) AS last_order_date
    FROM sales
    GROUP BY customer_id
)
SELECT 
    DENSE_RANK() OVER (ORDER BY lifetime_spend DESC) AS customer_rank,
    customer_id,
    gender,
    primary_region,
    is_subscribed,
    total_orders,
    lifetime_spend,
    lifetime_profit,
    last_order_date
FROM customer_summary
ORDER BY customer_rank
LIMIT 10;
