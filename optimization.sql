-- Сбор статистики

ANALYZE stg.orders;
ANALYZE dds.dim_customers;
ANALYZE dds.dim_channels;
ANALYZE dds.dim_campaigns;
ANALYZE dds.fact_orders;
ANALYZE dds.fact_order_items;
ANALYZE cdm.dm_sales_performance;


-- Проверка распределения данных между сегментами

SELECT gp_segment_id, COUNT(*) AS rows_count
FROM dds.fact_orders
GROUP BY gp_segment_id
ORDER BY gp_segment_id;


SELECT gp_segment_id, COUNT(*) AS rows_count
FROM dds.fact_order_items
GROUP BY gp_segment_id
ORDER BY gp_segment_id;


SELECT gp_segment_id, COUNT(*) AS rows_count
FROM cdm.dm_sales_performance
GROUP BY gp_segment_id
ORDER BY gp_segment_id;


-- Проверка созданных партиций

SELECT inhrelid::regclass AS partition_name
FROM pg_inherits
WHERE inhparent = 'dds.fact_orders'::regclass;


-- План запроса без партиционирования (STG)

EXPLAIN ANALYZE
SELECT
    campaign_id,
    SUM(order_amount) AS revenue
FROM stg.orders
WHERE order_dt >= DATE '2025-02-01'
  AND order_dt < DATE '2025-03-01'
  AND order_status = 'completed'
GROUP BY campaign_id;


-- План аналогичного запроса с партиционированием (DDS)

EXPLAIN ANALYZE
SELECT
    campaign_id,
    SUM(order_amount) AS revenue
FROM dds.fact_orders
WHERE order_dt >= DATE '2025-02-01'
  AND order_dt < DATE '2025-03-01'
  AND order_status = 'completed'
GROUP BY campaign_id;


-- Проверка соединения таблиц фактов

EXPLAIN ANALYZE
SELECT SUM(i.quantity * i.price) AS revenue
FROM dds.fact_orders o
JOIN dds.fact_order_items i
    ON o.order_id = i.order_id
WHERE o.order_status = 'completed';


-- План агрегирования данных из DDS

EXPLAIN ANALYZE
SELECT
    campaign_id,
    COUNT(*) AS orders_count,
    SUM(order_amount) AS revenue
FROM dds.fact_orders
WHERE order_status = 'completed'
GROUP BY campaign_id;


-- Проверка плана запроса к витрине

EXPLAIN
SELECT
    campaign_id,
    SUM(orders_count) AS orders_count,
    SUM(revenue) AS revenue
FROM cdm.dm_sales_performance
GROUP BY campaign_id;


-- Фактическое выполнение запроса к витрине

EXPLAIN ANALYZE
SELECT
    campaign_id,
    SUM(orders_count) AS orders_count,
    SUM(revenue) AS revenue
FROM cdm.dm_sales_performance
GROUP BY campaign_id;


-- Проверка существующих индексов

SELECT schemaname, tablename, indexname
FROM pg_indexes
WHERE schemaname IN ('dds', 'cdm')
ORDER BY schemaname, tablename;