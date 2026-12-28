-- Проверка количества заказов и выручки

SELECT
    'DDS' AS layer,
    COUNT(*) AS orders_count,
    SUM(order_amount) AS revenue
FROM dds.fact_orders
WHERE order_status = 'completed'

UNION ALL

SELECT
    'CDM',
    SUM(orders_count),
    SUM(revenue)
FROM cdm.dm_sales_performance;


-- Проверка ссылочной целостности и стоимости заказов

SELECT 'missing_customers' AS check_name, COUNT(*) AS errors
FROM dds.fact_orders o
LEFT JOIN dds.dim_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT 'missing_campaigns', COUNT(*)
FROM dds.fact_orders o
LEFT JOIN dds.dim_campaigns c
    ON o.campaign_id = c.campaign_id
WHERE c.campaign_id IS NULL

UNION ALL

SELECT 'missing_channels', COUNT(*)
FROM dds.dim_campaigns c
LEFT JOIN dds.dim_channels ch
    ON c.channel_id = ch.channel_id
WHERE ch.channel_id IS NULL

UNION ALL

SELECT 'items_without_order', COUNT(*)
FROM dds.fact_order_items i
LEFT JOIN dds.fact_orders o
    ON i.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 'incorrect_order_amount', COUNT(*)
FROM dds.fact_orders o
LEFT JOIN (
    SELECT order_id, SUM(quantity * price) AS total
    FROM dds.fact_order_items
    GROUP BY order_id
) i ON o.order_id = i.order_id
WHERE o.order_amount IS DISTINCT FROM i.total;


-- Независимая сверка агрегатов DDS и CDM

WITH expected AS (
    SELECT
        order_dt AS report_dt,
        campaign_id,
        COUNT(*) AS orders_count,
        COUNT(DISTINCT customer_id) AS customers_count,
        SUM(order_amount) AS order_amount,
        ROUND(AVG(order_amount), 2) AS avg_order_amount
    FROM dds.fact_orders
    WHERE order_status = 'completed'
    GROUP BY order_dt, campaign_id
)
SELECT COUNT(*) AS incorrect_mart_rows
FROM expected e
FULL JOIN cdm.dm_sales_performance m
    ON e.report_dt = m.report_dt
    AND e.campaign_id = m.campaign_id
WHERE e.orders_count IS DISTINCT FROM m.orders_count
   OR e.customers_count IS DISTINCT FROM m.customers_count
   OR e.order_amount IS DISTINCT FROM m.order_amount
   OR e.avg_order_amount IS DISTINCT FROM m.avg_order_amount;


-- Проверка логических инвариантов витрины

SELECT COUNT(*) AS invalid_metrics
FROM cdm.dm_sales_performance
WHERE orders_count <= 0
   OR customers_count > orders_count
   OR new_customers > customers_count
   OR new_customers < 0
   OR revenue <> order_amount
   OR spend <= 0
   OR avg_order_amount <>
        ROUND(order_amount / NULLIF(orders_count, 0), 2)
   OR spend <> orders_count *
        CASE channel_id
            WHEN 1 THEN 600
            WHEN 2 THEN 500
            WHEN 3 THEN 200
            WHEN 4 THEN 400
        END
   OR roi <>
        ROUND((revenue - spend) / NULLIF(spend, 0) * 100, 2);


-- Проверка количества новых покупателей

SELECT COUNT(DISTINCT customer_id) AS expected_new_customers
FROM dds.fact_orders
WHERE order_status = 'completed';

SELECT SUM(new_customers) AS actual_new_customers
FROM cdm.dm_sales_performance;


-- Просмотр готовой витрины

SELECT *
FROM cdm.dm_sales_performance
ORDER BY report_dt, campaign_id
LIMIT 10;