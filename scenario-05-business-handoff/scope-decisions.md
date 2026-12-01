# Scenario 5: Business Handoff — Market Performance Demo
# In this demo, market performance means order count, total USD revenue, and order/shipment status broken down by market_region using our three order-fulfillment tables.
#
#

## Stakeholder Request
"Show me how markets are performing."

## What I Included
* **Market Grouping:** `market_region` (such as `North America` and `Europe`) from `fact_orders` and `dim_customers`.
* **Core Metrics:**
  * Order volume (`COUNT(order_id)`)
  * Revenue (`SUM(order_total_usd)`)
  * Order and shipment status (`order_status`, `shipment_status`, and `actual_ship_date` vs. `promised_ship_date`)
* **Genie Space Scope:** Only the curated order-fulfillment tables (`fact_orders`, `fact_shipments`, `dim_customers`) so Genie stays focused on relevant columns and joins.

## What I Excluded (and Why)
* **Unrelated domains and raw/staging tables:** Excluded to keep the Genie Space tightly scoped and avoid ambiguous columns or wrong joins.
* **Multi-year trends and forecasting:** Excluded from the initial demo because the sample dataset is a small fulfillment snapshot focused on current order and shipment performance.

## Assumptions & Open Questions for Stakeholder
* **Currency assumption:** Assumes `order_total_usd` is already normalized in USD.
* **Open questions to confirm:**
  1. Should `CANCELLED` orders be excluded by default when reporting market revenue?
  2. Should on-time shipment rate (`actual_ship_date <= promised_ship_date`) be the primary fulfillment metric for future reviews?
  