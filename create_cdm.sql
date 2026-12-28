CREATE TABLE cdm.dm_sales_performance (
    report_dt date NOT NULL,
    campaign_id integer NOT NULL,
    campaign_name varchar(100) NOT NULL,
    channel_id integer NOT NULL,
    channel_name varchar(100) NOT NULL,
    orders_count bigint NOT NULL,
    customers_count bigint NOT NULL,
    order_amount numeric(16, 2) NOT NULL,
    avg_order_amount numeric(14, 2) NOT NULL,
    new_customers bigint NOT NULL,
    campaign_budget numeric(14, 2) NOT NULL,
    spend numeric(16, 2) NOT NULL,
    revenue numeric(16, 2) NOT NULL,
    roi numeric(16, 2) NOT NULL,
    PRIMARY KEY (report_dt, campaign_id)
)
DISTRIBUTED BY (campaign_id);