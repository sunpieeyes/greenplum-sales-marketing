CREATE TABLE stg.customers (
    customer_id integer NOT NULL,
    customer_name varchar(100) NOT NULL,
    signup_dt date NOT NULL,
    region varchar(100) NOT NULL,
    customer_segment varchar(50) NOT NULL
)
DISTRIBUTED BY (customer_id);


CREATE TABLE stg.channels (
    channel_id integer NOT NULL,
    channel_name varchar(100) NOT NULL,
    channel_type varchar(50) NOT NULL
)
DISTRIBUTED BY (channel_id);


CREATE TABLE stg.campaigns (
    campaign_id integer NOT NULL,
    campaign_name varchar(100) NOT NULL,
    channel_id integer NOT NULL,
    start_dt date NOT NULL,
    end_dt date NOT NULL,
    budget numeric(14, 2) NOT NULL
)
DISTRIBUTED BY (campaign_id);


CREATE TABLE stg.orders (
    order_id integer NOT NULL,
    order_dt date NOT NULL,
    customer_id integer NOT NULL,
    campaign_id integer NOT NULL,
    order_amount numeric(14, 2) NOT NULL,
    order_status varchar(20) NOT NULL
)
DISTRIBUTED BY (order_id);


CREATE TABLE stg.order_items (
    order_item_id integer NOT NULL,
    order_id integer NOT NULL,
    product_id integer NOT NULL,
    product_name varchar(100) NOT NULL,
    quantity integer NOT NULL,
    price numeric(12, 2) NOT NULL
)
DISTRIBUTED BY (order_id);