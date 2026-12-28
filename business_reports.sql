-- Топ-5 кампаний по ROI

SELECT
    campaign_id,
    campaign_name,
    SUM(revenue) AS revenue,
    SUM(spend) AS spend,
    ROUND(
        (SUM(revenue) - SUM(spend))
        / NULLIF(SUM(spend), 0) * 100, 2
    ) AS roi
FROM cdm.dm_sales_performance
GROUP BY campaign_id, campaign_name
ORDER BY roi DESC
LIMIT 5;


-- сравнение расчётных затрат и бюджета кампаний

SELECT
    campaign_id,
    campaign_name,
    MAX(campaign_budget) AS campaign_budget,
    SUM(spend) AS spend,
    MAX(campaign_budget) - SUM(spend) AS budget_balance,
    ROUND(
        SUM(spend) / NULLIF(MAX(campaign_budget), 0) * 100, 2
    ) AS budget_used_pct
FROM cdm.dm_sales_performance
GROUP BY campaign_id, campaign_name
ORDER BY campaign_id;


-- анализ новых клиентов по кампаниям

SELECT
    campaign_id,
    campaign_name,
    SUM(new_customers) AS new_customers,
    SUM(orders_count) AS orders_count
FROM cdm.dm_sales_performance
GROUP BY campaign_id, campaign_name
ORDER BY new_customers DESC;


-- Отчёт по рекламным каналам

SELECT
    channel_id,
    channel_name,
    SUM(orders_count) AS orders_count,
    SUM(new_customers) AS new_customers,
    SUM(revenue) AS revenue,
    SUM(spend) AS spend,
    ROUND(
        SUM(revenue) / NULLIF(SUM(orders_count), 0), 2
    ) AS avg_order_amount,
    ROUND(
        (SUM(revenue) - SUM(spend))
        / NULLIF(SUM(spend), 0) * 100, 2
    ) AS roi
FROM cdm.dm_sales_performance
GROUP BY channel_id, channel_name
ORDER BY revenue DESC;