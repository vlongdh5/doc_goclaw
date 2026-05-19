# View: v_cirrus_fnb_transaction

## DDL

```sql
CREATE VIEW datamart_v2.v_cirrus_fnb_transaction UUID '66b29587-a2a0-47ad-8d88-363f19f7e663'
(
    `order_detail_id` Nullable(String),
    `business_date` Nullable(Date),
    `property_id` String,
    `property_code` Nullable(String),
    `order_id` String,
    `outlet_id` Nullable(String),
    `outlet_code` Nullable(String),
    `outlet_name` Nullable(String),
    `category_code` Nullable(String),
    `category_name` Nullable(String),
    `number_of_guest` Nullable(Int32),
    `order_start` Nullable(DateTime64(6)),
    `order_end` Nullable(DateTime64(6)),
    `item_code` Nullable(String),
    `item_name` Nullable(String),
    `item_short_name` Nullable(String),
    `net_price` Nullable(Decimal(21, 3)),
    `gross_price` Nullable(Decimal(38, 3)),
    `quantity` Nullable(Decimal(38, 3)),
    `discount` Nullable(Decimal(38, 3)),
    `vin_id_card_number` Nullable(String),
    `vin_id_card_name` Nullable(String),
    `confirmation_number` Nullable(String),
    `total` Nullable(Decimal(38, 3)),
    `outsite` String
)
AS WITH
    orders AS
    (
        SELECT
            Id AS id,
            BusinessDate AS business_date,
            PropertyId AS property_id,
            OutletId AS outlet_id,
            Cover AS cover,
            OrderStart AS order_start,
            OrderEnd AS order_end,
            OrderStatus AS order_status,
            RoomId AS room_id,
            VinIdCardNumber AS vin_id_card_number,
            VinIdCardName AS vin_id_card_name,
            ConfirmationNumber AS confirmation_number
        FROM vp_prod_pms_fnb.Orders
    ),
    order_details AS
    (
        SELECT
            Id AS id,
            OrderId AS order_id,
            ItemId AS item_id,
            ItemCode AS item_code,
            ItemName AS item_name,
            ItemShortName AS item_short_name,
            ItemCategoryId AS item_category_id,
            Price AS price,
            Tax AS tax,
            SVC AS svc,
            SCT AS sct,
            Quantity AS quantity,
            QuantityShare AS quantity_share,
            DiscountTotal AS discount_total,
            Discount AS discount,
            TotalPrice AS total_price,
            OrderDetailStatus AS order_detail_status,
            (TotalPrice - DiscountTotal) - Discount AS total,
            ((Price + Tax) + SVC) + SCT AS gross_price,
            multiIf(QuantityShare != 0, Quantity / QuantityShare, NULL) AS unit_quantity,
            multiIf((QuantityShare != 0) AND ((Quantity / QuantityShare) != 0), (DiscountTotal + Discount) / (Quantity / QuantityShare), NULL) AS unit_discount
        FROM vp_prod_pms_fnb.OrderDetails
        WHERE (IsDelete = 0) AND (OrderDetailStatus IN (1, 2, 3))
    ),
    outlets AS
    (
        SELECT
            Id AS id,
            Code AS code,
            Name AS name
        FROM vp_prod_pms_fnb.Outlets
        WHERE IsDelete = 0
    ),
    categories AS
    (
        SELECT
            Id AS id,
            Code AS code,
            Name AS name
        FROM vp_prod_pms_fnb.Categories
        WHERE IsDelete = 0
    ),
    products AS
    (
        SELECT Id AS id
        FROM vp_prod_pms_fnb.Products
        WHERE IsDelete = 0
    ),
    properties AS
    (
        SELECT
            Id AS id,
            Code AS code,
            OrganizationId AS organization_id
        FROM vp_prod_pms_fnb.Properties
    )
SELECT
    binToString_35(order_details.id) AS order_detail_id,
    toDate(orders.business_date) AS business_date,
    binToString_35(properties.id) AS property_id,
    properties.code AS property_code,
    binToString_35(orders.id) AS order_id,
    binToString_35(orders.outlet_id) AS outlet_id,
    outlets.code AS outlet_code,
    outlets.name AS outlet_name,
    categories.code AS category_code,
    categories.name AS category_name,
    orders.cover AS number_of_guest,
    orders.order_start AS order_start,
    orders.order_end AS order_end,
    order_details.item_code AS item_code,
    order_details.item_name AS item_name,
    order_details.item_short_name AS item_short_name,
    order_details.price AS net_price,
    order_details.gross_price AS gross_price,
    order_details.unit_quantity AS quantity,
    order_details.unit_discount AS discount,
    orders.vin_id_card_number AS vin_id_card_number,
    orders.vin_id_card_name AS vin_id_card_name,
    orders.confirmation_number AS confirmation_number,
    order_details.total AS total,
    multiIf(coalesce(orders.room_id, '') = '', 'Outsite', 'In-house') AS outsite
FROM orders
LEFT JOIN order_details ON orders.id = order_details.order_id
INNER JOIN outlets ON orders.outlet_id = outlets.id
INNER JOIN categories ON order_details.item_category_id = categories.id
LEFT JOIN products ON order_details.item_id = products.id
INNER JOIN properties ON properties.id = orders.property_id
WHERE (binToString_35(properties.organization_id) = '00000001-0000-0000-0000-000000000000') AND (orders.order_status IN (4, 9))
```

## Metadata

- **Engine:** View
- **Columns:** 25
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:30
