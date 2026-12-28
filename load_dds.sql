BEGIN;

INSERT INTO dds.dim_customers (
    customer_id,
    customer_name,
    signup_dt,
    region,
    customer_segment,
    load_src
)
SELECT DISTINCT
    customer_id,
    customer_name,
    signup_dt,
    region,
    customer_segment,
    'stg.customers'
FROM stg.customers;


INSERT INTO dds.dim_channels (
    channel_id,
    channel_name,
    channel_type,
    load_src
)
SELECT DISTINCT
    channel_id,
    channel_name,
    channel_type,
    'stg.channels'
FROM stg.channels;


INSERT INTO dds.dim_campaigns (
    campaign_id,
    campaign_name,
    channel_id,
    start_dt,
    end_dt,
    budget,
    load_src
)
SELECT DISTINCT
    campaign_id,
    campaign_name,
    channel_id,
    start_dt,
    end_dt,
    budget,
    'stg.campaigns'
FROM stg.campaigns;


INSERT INTO dds.fact_orders (
    order_id,
    order_dt,
    customer_id,
    campaign_id,
    order_amount,
    order_status,
    load_src
)
SELECT
    order_id,
    order_dt,
    customer_id,
    campaign_id,
    order_amount,
    order_status,
    'stg.orders'
FROM stg.orders;


INSERT INTO dds.fact_order_items (
    order_item_id,
    order_id,
    product_id,
    product_name,
    quantity,
    price,
    load_src
)
SELECT
    order_item_id,
    order_id,
    product_id,
    product_name,
    quantity,
    price,
    'stg.order_items'
FROM stg.order_items;

COMMIT;


SELECT 'dim_customers' AS table_name, COUNT(*) AS total
FROM dds.dim_customers
UNION ALL
SELECT 'dim_channels', COUNT(*) FROM dds.dim_channels
UNION ALL
SELECT 'dim_campaigns', COUNT(*) FROM dds.dim_campaigns
UNION ALL
SELECT 'fact_orders', COUNT(*) FROM dds.fact_orders
UNION ALL
SELECT 'fact_order_items', COUNT(*) FROM dds.fact_order_items;