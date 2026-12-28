WITH completed_orders AS (
    SELECT
        order_id,
        order_dt,
        customer_id,
        campaign_id,
        order_amount,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_dt, order_id
        ) AS order_number
    FROM dds.fact_orders
    WHERE order_status = 'completed'
),
daily_sales AS (
    SELECT
        o.order_dt AS report_dt,
        c.campaign_id,
        c.campaign_name,
        ch.channel_id,
        ch.channel_name,
        COUNT(*) AS orders_count,
        COUNT(DISTINCT o.customer_id) AS customers_count,
        SUM(o.order_amount) AS order_amount,
        ROUND(AVG(o.order_amount), 2) AS avg_order_amount,
        COUNT(*) FILTER (
            WHERE o.order_number = 1
        ) AS new_customers,
        c.budget AS campaign_budget,
        SUM(
            CASE ch.channel_id
                WHEN 1 THEN 600
                WHEN 2 THEN 500
                WHEN 3 THEN 200
                WHEN 4 THEN 400
            END
        )::numeric AS spend,
        SUM(o.order_amount) AS revenue
    FROM completed_orders o
    JOIN dds.dim_campaigns c
        ON o.campaign_id = c.campaign_id
    JOIN dds.dim_channels ch
        ON c.channel_id = ch.channel_id
    GROUP BY
        o.order_dt,
        c.campaign_id,
        c.campaign_name,
        ch.channel_id,
        ch.channel_name,
        c.budget
)
INSERT INTO cdm.dm_sales_performance (
    report_dt,
    campaign_id,
    campaign_name,
    channel_id,
    channel_name,
    orders_count,
    customers_count,
    order_amount,
    avg_order_amount,
    new_customers,
    campaign_budget,
    spend,
    revenue,
    roi
)
SELECT
    report_dt,
    campaign_id,
    campaign_name,
    channel_id,
    channel_name,
    orders_count,
    customers_count,
    order_amount,
    avg_order_amount,
    new_customers,
    campaign_budget,
    spend,
    revenue,
    ROUND((revenue - spend) / NULLIF(spend, 0) * 100, 2)
FROM daily_sales;


SELECT
    COUNT(*) AS mart_rows,
    SUM(orders_count) AS total_orders,
    SUM(new_customers) AS total_new_customers,
    SUM(revenue) AS total_revenue
FROM cdm.dm_sales_performance;