-- 1. Create the gold schema for your Genie Space
CREATE SCHEMA IF NOT EXISTS your_catalog.gold
COMMENT 'Business-ready Gold tables for order fulfillment and market analytics';

-- 2. Create dim_customers
CREATE OR REPLACE TABLE your_catalog.gold.dim_customers (
  customer_id BIGINT COMMENT 'Unique identifier for each customer',
  customer_name STRING COMMENT 'Customer or company name',
  market_region STRING COMMENT 'Sales and fulfillment region such as North America or Europe',
  customer_tier STRING COMMENT 'Account tier such as Enterprise, Mid-Market, or SMB'
)
USING DELTA
COMMENT 'Customer dimension table with one row per customer';

INSERT INTO your_catalog.gold.dim_customers VALUES
  (101, 'Apex Retail', 'North America', 'Enterprise'),
  (102, 'Maple Goods', 'North America', 'Mid-Market'),
  (103, 'Nordic Home', 'Europe', 'Enterprise'),
  (104, 'Bistro Supply', 'Europe', 'SMB');

-- 3. Create fact_orders
CREATE OR REPLACE TABLE your_catalog.gold.fact_orders (
  order_id BIGINT COMMENT 'Unique identifier for each order',
  customer_id BIGINT COMMENT 'Foreign key joining to dim_customers.customer_id',
  market_region STRING COMMENT 'Market region where the order was placed',
  order_date DATE COMMENT 'Date the order was created',
  promised_ship_date DATE COMMENT 'Date the order was promised to leave the warehouse',
  order_status STRING COMMENT 'Current status: CREATED, ALLOCATED, SHIPPED, DELIVERED, or CANCELLED',
  order_total_usd DECIMAL(10,2) COMMENT 'Total order value in US dollars'
)
USING DELTA
COMMENT 'Order fact table with one row per order';

INSERT INTO your_catalog.gold.fact_orders VALUES
  (5001, 101, 'North America', DATE '2026-10-01', DATE '2026-10-03', 'DELIVERED', 2400.00),
  (5002, 102, 'North America', DATE '2026-10-02', DATE '2026-10-04', 'SHIPPED', 850.00),
  (5003, 103, 'Europe', DATE '2026-10-03', DATE '2026-10-05', 'DELIVERED', 3100.00),
  (5004, 104, 'Europe', DATE '2026-10-05', DATE '2026-10-07', 'ALLOCATED', 420.00),
  (5005, 101, 'North America', DATE '2026-10-06', DATE '2026-10-08', 'CANCELLED', 1200.00);

-- 4. Create fact_shipments
CREATE OR REPLACE TABLE your_catalog.gold.fact_shipments (
  shipment_id BIGINT COMMENT 'Unique identifier for each shipment',
  order_id BIGINT COMMENT 'Foreign key joining to fact_orders.order_id',
  actual_ship_date DATE COMMENT 'Date the shipment actually left the warehouse; NULL if not shipped yet',
  delivered_date DATE COMMENT 'Date the shipment reached the customer; NULL if not delivered yet',
  carrier_name STRING COMMENT 'Shipping carrier name such as UPS or FedEx',
  shipment_status STRING COMMENT 'Shipment status: PENDING, IN_TRANSIT, or DELIVERED'
)
USING DELTA
COMMENT 'Shipment fact table tracking dispatch and delivery dates per order';

INSERT INTO your_catalog.gold.fact_shipments VALUES
  (9001, 5001, DATE '2026-10-03', DATE '2026-10-06', 'UPS', 'DELIVERED'),
  (9002, 5002, DATE '2026-10-06', NULL, 'FedEx', 'IN_TRANSIT'),
  (9003, 5003, DATE '2026-10-04', DATE '2026-10-08', 'DHL', 'DELIVERED'),
  (9004, 5004, NULL, NULL, 'UPS', 'PENDING');
