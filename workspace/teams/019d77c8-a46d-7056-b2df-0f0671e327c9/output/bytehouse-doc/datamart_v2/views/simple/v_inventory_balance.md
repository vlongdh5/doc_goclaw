# View: v_inventory_balance

## DDL

```sql
CREATE VIEW datamart_v2.v_inventory_balance UUID 'c01ec2af-0c30-4116-8b85-759e2343faf2'
(
    `property_id` Nullable(String),
    `property_code` Nullable(String),
    `business_date` Date,
    `item_id` Nullable(String),
    `sku` Nullable(String),
    `name` Nullable(String),
    `max_qty` Int32,
    `occ` Int64,
    `available` Int64,
    `day_of_week` String,
    `id` String,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    properties AS
    (
        SELECT
            Id AS id,
            Code AS code
        FROM vp_prod_pms_fnb.Properties
    ),
    date_range AS
    (
        SELECT date_series AS business_date
        FROM
        (
            SELECT arrayJoin(arrayMap(x -> ((today() - toIntervalDay(3)) + x), range(toUInt64((today() + 93) - (today() - 3))))) AS date_series
        )
    ),
    items AS
    (
        SELECT
            Id AS id,
            SKU AS sku,
            Name AS name,
            PropertyId AS property_id
        FROM vp_prod_ops_inventory.Items
    ),
    item_stocks AS
    (
        SELECT
            ItemId AS item_id,
            Quantity AS quantity
        FROM vp_prod_ops_inventory.ItemStocks
    ),
    stocks AS
    (
        SELECT
            items.id AS item_id,
            items.sku AS sku,
            items.name AS name,
            item_stocks.quantity AS max_qty,
            properties.id AS property_id,
            properties.code AS property_code,
            date_range.business_date AS business_date
        FROM item_stocks, date_range
        LEFT JOIN items ON item_stocks.item_id = items.id
        LEFT JOIN properties ON items.property_id = properties.id
    ),
    transactions AS
    (
        SELECT
            Id AS id,
            RefReservationId AS ref_reservation_id,
            PropertyId AS property_id,
            TransactionStatus AS transaction_status
        FROM vp_prod_ops_inventory.Transactions
        WHERE TransactionStatus IN (6, 8)
    ),
    runner_pre_order_raw_details AS
    (
        SELECT
            TransactionId AS transaction_id,
            ItemId AS item_id,
            Quantity AS quantity,
            multiIf(toTime(StartDate) <= toTime('1970-01-01 12:00:00'), toDate(StartDate) - 1, toDate(StartDate)) AS business_startdate,
            multiIf(toTime(EndDate) <= toTime('1970-01-01 12:00:00'), toDate(EndDate) - 1, toDate(EndDate)) AS business_enddate,
            row_number() OVER (PARTITION BY TransactionId ORDER BY CreatedDate DESC) AS rn
        FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails
        WHERE 1
    ),
    raws AS
    (
        SELECT
            transactions.ref_reservation_id AS ref_reservation_id,
            runner_pre_order_raw_details.item_id AS item_id,
            runner_pre_order_raw_details.quantity AS quantity,
            runner_pre_order_raw_details.business_startdate AS business_startdate,
            runner_pre_order_raw_details.business_enddate AS business_enddate,
            transactions.property_id AS property_id
        FROM runner_pre_order_raw_details
        INNER JOIN transactions ON transactions.id = runner_pre_order_raw_details.transaction_id
        WHERE 1 AND (DATE(runner_pre_order_raw_details.business_enddate) >= today())
    ),
    agg AS
    (
        SELECT DISTINCT
            raws.ref_reservation_id AS ref_reservation_id,
            stocks.property_id AS property_id,
            stocks.property_code AS property_code,
            stocks.business_date AS business_date,
            stocks.item_id AS item_id,
            stocks.sku AS sku,
            stocks.name AS name,
            stocks.max_qty AS max_qty,
            coalesce(raws.quantity, 0) AS quantity
        FROM stocks
        LEFT JOIN raws ON (stocks.business_date >= raws.business_startdate) AND (stocks.business_date <= raws.business_enddate) AND (stocks.item_id = raws.item_id)
        WHERE 1
        ORDER BY 1 ASC
    ),
    summary AS
    (
        SELECT
            binToString_35(agg.property_id) AS property_id,
            agg.property_code AS property_code,
            toDate(agg.business_date) AS business_date,
            binToString_35(item_id) AS item_id,
            sku AS sku,
            name AS name,
            max_qty AS max_qty,
            sum(quantity) AS occ
        FROM agg
        GROUP BY
            1,
            2,
            3,
            4,
            5,
            6,
            7
        ORDER BY
            1 ASC,
            2 ASC,
            3 ASC,
            4 ASC
    )
SELECT
    *,
    max_qty - occ AS available,
    formatDateTime(business_date, '%a') AS day_of_week,
    lower(hex(MD5(concat(toString(coalesce(business_date, '')), '-', toString(coalesce(property_id, '')), '-', toString(coalesce(item_id, '')))))) AS id,
    now('Asia/Bangkok') AS processing_time
FROM summary
```

## Metadata

- **Engine:** View
- **Columns:** 12
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:33
