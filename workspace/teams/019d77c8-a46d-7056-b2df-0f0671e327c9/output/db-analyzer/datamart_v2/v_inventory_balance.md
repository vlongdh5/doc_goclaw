# View: v_inventory_balance

## DDL

```sql
CREATE VIEW datamart_v2.v_inventory_balance UUID 'c01ec2af-0c30-4116-8b85-759e2343faf2'
AS WITH
    properties AS (SELECT ... FROM vp_prod_pms_fnb.Properties),
    date_range AS (SELECT arrayJoin(arrayMap(...)) AS business_date),
    items AS (SELECT ... FROM vp_prod_ops_inventory.Items),
    item_stocks AS (SELECT ... FROM vp_prod_ops_inventory.ItemStocks),
    stocks AS (SELECT ... FROM item_stocks, date_range LEFT JOIN items ON item_stocks.item_id = items.id LEFT JOIN properties ON items.property_id = properties.id),
    transactions AS (SELECT ... FROM vp_prod_ops_inventory.Transactions WHERE TransactionStatus IN (6, 8)),
    runner_pre_order_raw_details AS (SELECT ... FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails),
    raws AS (SELECT ... FROM runner_pre_order_raw_details INNER JOIN transactions ON transactions.id = runner_pre_order_raw_details.transaction_id WHERE DATE(business_enddate) >= today()),
    agg AS (SELECT DISTINCT ... FROM stocks LEFT JOIN raws ON stocks.business_date >= raws.business_startdate AND stocks.business_date <= raws.business_enddate AND stocks.item_id = raws.item_id),
    summary AS (SELECT ... FROM agg GROUP BY ...)
SELECT *, max_qty - occ AS available, formatDateTime(business_date, '%a') AS day_of_week, lower(hex(MD5(...))) AS id FROM summary
```

## CTE Analysis

- **CTEs:** 10

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | properties | Properties | vp_prod_pms_fnb | |
| 2 | date_range | (generated) | - | Array-generated dates: today-3 to today+93 |
| 3 | items | Items | vp_prod_ops_inventory | |
| 4 | item_stocks | ItemStocks | vp_prod_ops_inventory | |
| 5 | stocks | item_stocks + date_range + items + properties | Multiple | CROSS JOIN + 2 LEFT JOINs |
| 6 | transactions | Transactions | vp_prod_ops_inventory | Filter: TransactionStatus IN (6, 8) |
| 7 | runner_pre_order_raw_details | RunnerPreOrderRawDetails | vp_prod_ops_inventory | Window function: row_number() |
| 8 | raws | runner_pre_order_raw_details + transactions | vp_prod_ops_inventory | INNER JOIN, filter: business_enddate >= today() |
| 9 | agg | stocks + raws | Multiple | LEFT JOIN on date range + item_id, DISTINCT |
| 10 | summary | agg | - | Aggregated: sum(quantity) GROUP BY |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| properties | vp_prod_pms_fnb | Properties |
| items | vp_prod_ops_inventory | Items |
| item_stocks | vp_prod_ops_inventory | ItemStocks |
| transactions | vp_prod_ops_inventory | Transactions |
| runner_pre_order_raw_details | vp_prod_ops_inventory | RunnerPreOrderRawDetails |

## CTE-level JOIN Operations

| # | Source CTE | Target CTE | Join Type | Condition | Cross-DB |
|---|-----------|-----------|-----------|-----------|----------|
| 1 | item_stocks + date_range | items | CROSS + LEFT | item_stocks.item_id = items.id | NO |
| 2 | items | properties | LEFT | items.property_id = properties.id | YES |
| 3 | runner_pre_order_raw_details | transactions | INNER | transactions.id = runner_pre_order_raw_details.transaction_id | NO |
| 4 | stocks | raws | LEFT | stocks.business_date >= raws.business_startdate AND stocks.business_date <= raws.business_enddate AND stocks.item_id = raws.item_id | NO |

## Join Patterns

- **Total JOINs:** 4 (all within CTEs, no main query JOINs)
- **INNER:** 1
- **LEFT:** 3 (including 1 combined with CROSS JOIN)
- **RIGHT:** 0
- **CROSS:** 1 (item_stocks × date_range in stocks CTE)
- **Cross-DB JOINs:** 1 (JOIN 2: items → properties)
- **Max Chain Depth:** 3 (item_stocks → items → properties; runner_pre_order_raw_details → transactions; stocks → raws)

## Special Patterns

- **CROSS JOIN (implicit):** item_stocks × date_range (comma syntax in FROM clause)
- **Date Range JOIN:** JOIN 4 uses date range condition (business_date BETWEEN startdate AND enddate)
- **Generated Date Range:** date_range CTE generates array of dates (today-3 to today+93)
- **Window Function:** runner_pre_order_raw_details uses row_number() OVER (PARTITION BY TransactionId ORDER BY CreatedDate DESC)
- **Aggregated CTEs:** summary (sum quantity GROUP BY 7 columns)
- **Computed Columns:** available (max_qty - occ), day_of_week (formatDateTime), id (MD5 hash)
- **DISTINCT:** agg CTE uses DISTINCT
- **Multi-Database:** 2 databases (vp_prod_pms_fnb, vp_prod_ops_inventory)

## Validation Queries

```sql
-- JOIN 1: item_stocks LEFT JOIN items (within stocks CTE, after CROSS JOIN with date_range)
SELECT istocks.item_id, it.id FROM vp_prod_ops_inventory.ItemStocks istocks LEFT JOIN vp_prod_ops_inventory.Items it ON istocks.item_id = it.id LIMIT 100;

-- JOIN 2: items LEFT JOIN properties (within stocks CTE)
SELECT it.PropertyId, p.id FROM vp_prod_ops_inventory.Items it LEFT JOIN vp_prod_pms_fnb.Properties p ON it.PropertyId = p.id LIMIT 100;

-- JOIN 3: runner_pre_order_raw_details INNER JOIN transactions (within raws CTE)
SELECT rpd.TransactionId, t.id FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails rpd INNER JOIN vp_prod_ops_inventory.Transactions t ON t.id = rpd.TransactionId WHERE t.TransactionStatus IN (6, 8) LIMIT 100;

-- JOIN 4: stocks LEFT JOIN raws (within agg CTE, date range join)
SELECT istocks.item_id, it.id, p.id, rpd.item_id, rpd.business_startdate, rpd.business_enddate FROM vp_prod_ops_inventory.ItemStocks istocks LEFT JOIN vp_prod_ops_inventory.Items it ON istocks.item_id = it.id LEFT JOIN vp_prod_pms_fnb.Properties p ON it.PropertyId = p.id LEFT JOIN (SELECT rpd.TransactionId, rpd.ItemId AS item_id, rpd.business_startdate, rpd.business_enddate FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails rpd INNER JOIN vp_prod_ops_inventory.Transactions t ON t.id = rpd.TransactionId WHERE t.TransactionStatus IN (6, 8) AND DATE(rpd.business_enddate) >= today()) r ON istocks.item_id = r.item_id LIMIT 100;
```
