# Scenario 1: Build from Scratch — Order Fulfillment

## Setup Notes
* **Catalog & Schema:** `<your_catalog>.gold` (managed Delta tables created in SQL Editor).
* **Scoped Tables:** `fact_orders`, `fact_shipments`, and `dim_customers` only (no raw/Bronze or unrelated tables).
* **SQL Warehouse:** Selected an active warehouse and verified `SELECT` access before creating the Genie Space.

## Metadata Checklist
* [ ] Added clear table comments on `fact_orders`, `fact_shipments`, and `dim_customers` in Unity Catalog.
* [ ] Documented primary/foreign keys (`order_id`, `customer_id`) and date columns (`order_date`, `promised_ship_date`, `actual_ship_date`, `delivered_date`).
* [ ] Documented status values (`order_status`, `shipment_status`) and currency units (`order_total_usd`).
* [ ] Verified column descriptions appear under **Catalog** in Databricks.

## Sample Instructions (Question + SQL)

### 1. On-Time Shipment Rate
* **Question:** What is our on-time shipment rate for shipped orders?

### sql
SELECT ROUND(100.0 * COUNT_IF(s.actual_ship_date <= o.promised_ship_date) / NULLIF(COUNT(*), 0), 2) AS on_time_shipment_rate_pct
FROM workspace.gold.fact_orders o
JOIN workspace.gold.fact_shipments s
ON o.order_id = s.order_id
WHERE s.actual_ship_date IS NOT NULL;

### 2. Open Orders Count
* **Question:** How many open orders do we currently have?

### sql
SELECT COUNT(*) AS open_orders_count
FROM workspace.gold.fact_orders
WHERE order_status IN ('CREATED', 'ALLOCATED', 'PICKING', 'PACKING');

### 3. Average Fulfillment Days
* **Question:** What is the average number of days from order creation to delivery?

### sql
SELECT
ROUND(AVG(DATEDIFF(s.delivered_date, o.order_date)), 1) AS avg_fulfillment_days
FROM workspace.gold.fact_orders o
JOIN workspace.gold.fact_shipments s
ON o.order_id = s.order_id
WHERE s.delivered_date IS NOT NULL
AND o.order_date IS NOT NULL;
