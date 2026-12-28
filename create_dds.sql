BEGIN;

CREATE TABLE dds.dim_customers (
    customer_id integer PRIMARY KEY,
    customer_name varchar(100) NOT NULL,
    signup_dt date NOT NULL,
    region varchar(100) NOT NULL,
    customer_segment varchar(50) NOT NULL,
    load_dt timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    load_src varchar(100) NOT NULL
)
DISTRIBUTED REPLICATED;


CREATE TABLE dds.dim_channels (
    channel_id integer PRIMARY KEY,
    channel_name varchar(100) NOT NULL,
    channel_type varchar(50) NOT NULL,
    load_dt timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    load_src varchar(100) NOT NULL
)
DISTRIBUTED REPLICATED;


CREATE TABLE dds.dim_campaigns (
    campaign_id integer PRIMARY KEY,
    campaign_name varchar(100) NOT NULL,
    channel_id integer NOT NULL,
    start_dt date NOT NULL,
    end_dt date NOT NULL,
    budget numeric(14, 2) NOT NULL,
    load_dt timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    load_src varchar(100) NOT NULL
)
DISTRIBUTED REPLICATED;


CREATE TABLE dds.fact_orders (
    order_id integer NOT NULL,
    order_dt date NOT NULL,
    customer_id integer NOT NULL,
    campaign_id integer NOT NULL,
    order_amount numeric(14, 2) NOT NULL,
    order_status varchar(20) NOT NULL,
    load_dt timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    load_src varchar(100) NOT NULL,
    PRIMARY KEY (order_id, order_dt)
)
DISTRIBUTED BY (order_id)
PARTITION BY RANGE (order_dt)
(
    START (DATE '2025-01-01')
    END (DATE '2025-04-01')
    EVERY (INTERVAL '1 month')
);


CREATE TABLE dds.fact_order_items (
    order_item_id integer NOT NULL,
    order_id integer NOT NULL,
    product_id integer NOT NULL,
    product_name varchar(100) NOT NULL,
    quantity integer NOT NULL,
    price numeric(12, 2) NOT NULL,
    load_dt timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    load_src varchar(100) NOT NULL,
    PRIMARY KEY (order_id, order_item_id)
)
DISTRIBUTED BY (order_id);

COMMIT;