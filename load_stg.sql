BEGIN;

INSERT INTO stg.customers
SELECT
    n,
    'Customer ' || n,
    DATE '2024-11-01' + (n - 1) % 75,
    CASE n % 4
        WHEN 0 THEN 'Moscow'
        WHEN 1 THEN 'Siberia'
        WHEN 2 THEN 'Ural'
        ELSE 'South'
    END,
    CASE n % 3
        WHEN 0 THEN 'Premium'
        WHEN 1 THEN 'Regular'
        ELSE 'Business'
    END
FROM generate_series(1, 120) AS g(n);


INSERT INTO stg.channels
VALUES
    (1, 'Search', 'Paid'),
    (2, 'Social Media', 'Paid'),
    (3, 'Email', 'Direct'),
    (4, 'Partners', 'Referral');


INSERT INTO stg.campaigns
SELECT
    n,
    'Campaign ' || n,
    (n - 1) % 4 + 1,
    (DATE '2025-01-01'
        + ((n - 1) / 4) * INTERVAL '1 month')::date,
    (DATE '2025-01-01'
        + ((n - 1) / 4 + 1) * INTERVAL '1 month'
        - INTERVAL '1 day')::date,
    20000 + FLOOR(random() * 25000)
FROM generate_series(1, 12) AS g(n);


INSERT INTO stg.order_items
SELECT
    n,
    (n - 1) / 4 + 1,
    (n - 1) % 40 + 1,
    'Product ' || ((n - 1) % 40 + 1),
    FLOOR(random() * 3)::integer + 1,
    ROUND((100 + random() * 1900)::numeric, 2)
FROM generate_series(1, 3200) AS g(n);


WITH order_keys AS (
    SELECT
        n AS order_id,
        ((n - 1) * 17 + (n - 1) / 12) % 120 + 1
            AS customer_id,
        (n - 1) % 12 + 1 AS campaign_id
    FROM generate_series(1, 800) AS g(n)
),
order_totals AS (
    SELECT
        order_id,
        SUM(quantity * price) AS order_amount
    FROM stg.order_items
    GROUP BY order_id
)
INSERT INTO stg.orders
SELECT
    o.order_id,
    GREATEST(c.start_dt, u.signup_dt)
        + FLOOR(random() *
            (c.end_dt - GREATEST(c.start_dt, u.signup_dt) + 1)
        )::integer,
    o.customer_id,
    o.campaign_id,
    t.order_amount,
    CASE
        WHEN o.order_id % 11 = 0 THEN 'cancelled'
        WHEN o.order_id % 11 = 1 THEN 'returned'
        ELSE 'completed'
    END
FROM order_keys o
JOIN stg.customers u
    ON o.customer_id = u.customer_id
JOIN stg.campaigns c
    ON o.campaign_id = c.campaign_id
JOIN order_totals t
    ON o.order_id = t.order_id;

COMMIT;


SELECT 'customers' AS table_name, COUNT(*) AS total
FROM stg.customers
UNION ALL
SELECT 'channels', COUNT(*) FROM stg.channels
UNION ALL
SELECT 'campaigns', COUNT(*) FROM stg.campaigns
UNION ALL
SELECT 'orders', COUNT(*) FROM stg.orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM stg.order_items;


SELECT order_status, COUNT(*)
FROM stg.orders
GROUP BY order_status;