# View: v_cirrus_fnb_transaction

## DDL

```sql
CREATE VIEW datamart_v2.v_cirrus_fnb_transaction UUID '66b29587-a2a0-47ad-8d88-363f19f7e663'
AS WITH
    orders AS (SELECT Id AS id, BusinessDate AS business_date, PropertyId AS property_id, OutletId AS outlet_id, Cover AS cover, OrderStart AS order_start, OrderEnd AS order_end, OrderStatus AS order_status, RoomId AS room_id, VinIdCardNumber AS vin_id_card_number, VinIdCardName AS vin_id_card_name, ConfirmationNumber AS confirmation_number FROM vp_prod_pms_fnb.Orders),
    order_details AS (SELECT Id AS id, OrderId AS order_id, ItemId AS item_id, ItemCode AS item_code, ItemName AS item_name, ItemShortName AS item_short_name, ItemCategoryId AS item_category_id, Price AS price, Tax AS tax, SVC AS svc, SCT AS sct, Quantity AS quantity, QuantityShare AS quantity_share, DiscountTotal AS discount_total, Discount AS discount, TotalPrice AS total_price, OrderDetailStatus AS order_detail_status, (TotalPrice - DiscountTotal) - Discount AS total, ((Price + Tax) + SVC) + SCT AS gross_price, multiIf(QuantityShare != 0, Quantity / QuantityShare, NULL) AS unit_quantity, multiIf((QuantityShare != 0) AND ((Quantity / QuantityShare) != 0), (DiscountTotal + Discount) / (Quantity / QuantityShare), NULL) AS unit_discount FROM vp_prod_pms_fnb.OrderDetails WHERE (IsDelete = 0) AND (OrderDetailStatus IN (1, 2, 3))),
    outlets AS (SELECT Id AS id, Code AS code, Name AS name FROM vp_prod_pms_fnb.Outlets WHERE IsDelete = 0),
    categories AS (SELECT Id AS id, Code AS code, Name AS name FROM vp_prod_pms_fnb.Categories WHERE IsDelete = 0),
    products AS (SELECT Id AS id FROM vp_prod_pms_fnb.Products WHERE IsDelete = 0),
    properties AS (SELECT Id AS id, Code AS code, OrganizationId AS organization_id FROM vp_prod_pms_fnb.Properties)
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

## CTE Analysis

- **CTEs:** 6

| # | CTE Name | Base Table | Database | Notes |
|---|----------|-----------|----------|-------|
| 1 | orders | Orders | vp_prod_pms_fnb | Lookup table — no filter |
| 2 | order_details | OrderDetails | vp_prod_pms_fnb | Filter: IsDelete=0, OrderDetailStatus IN (1,2,3) |
| 3 | outlets | Outlets | vp_prod_pms_fnb | Filter: IsDelete=0 |
| 4 | categories | Categories | vp_prod_pms_fnb | Filter: IsDelete=0 |
| 5 | products | Products | vp_prod_pms_fnb | Filter: IsDelete=0 |
| 6 | properties | Properties | vp_prod_pms_fnb | Lookup table — no filter |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| orders | vp_prod_pms_fnb | Orders |
| order_details | vp_prod_pms_fnb | OrderDetails |
| outlets | vp_prod_pms_fnb | Outlets |
| categories | vp_prod_pms_fnb | Categories |
| products | vp_prod_pms_fnb | Products |
| properties | vp_prod_pms_fnb | Properties |

## JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Orders | OrderDetails | LEFT | orders.id = order_details.order_id | NO |
| 2 | Orders | Outlets | INNER | orders.outlet_id = outlets.id | NO |
| 3 | OrderDetails | Categories | INNER | order_details.item_category_id = categories.id | NO |
| 4 | OrderDetails | Products | LEFT | order_details.item_id = products.id | NO |
| 5 | Orders | Properties | INNER | properties.id = orders.property_id | NO |

## Join Patterns

- **Total JOINs:** 5
- **INNER:** 3
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0 (all same database vp_prod_pms_fnb)
- **Max Chain Depth:** 2 (Orders → OrderDetails → Categories/Products)

## Special Patterns

- **Star + Chain Hybrid:**
  - Star: Orders JOIN Outlets, Properties (lookup tables)
  - Chain: Orders → OrderDetails → Categories/Products
- **Computed Columns:** order_details CTE có nhiều computed columns (total, gross_price, unit_quantity, unit_discount)
- **binToString_35():** Function được sử dụng để convert binary IDs trong SELECT
- **WHERE Filters:**
  - `binToString_35(properties.organization_id) = '00000001-0000-0000-0000-000000000000'` — Filter specific organization
  - `orders.order_status IN (4, 9)` — Filter specific order statuses

## Column Mapping

| View Column | Source Expression |
|-------------|------------------|
| order_detail_id | binToString_35(order_details.id) |
| business_date | toDate(orders.business_date) |
| property_id | binToString_35(properties.id) |
| property_code | properties.code |
| order_id | binToString_35(orders.id) |
| outlet_id | binToString_35(orders.outlet_id) |
| outlet_code | outlets.code |
| outlet_name | outlets.name |
| category_code | categories.code |
| category_name | categories.name |
| number_of_guest | orders.cover |
| order_start | orders.order_start |
| order_end | orders.order_end |
| item_code | order_details.item_code |
| item_name | order_details.item_name |
| item_short_name | order_details.item_short_name |
| net_price | order_details.price |
| gross_price | order_details.gross_price |
| quantity | order_details.unit_quantity |
| discount | order_details.unit_discount |
| vin_id_card_number | orders.vin_id_card_number |
| vin_id_card_name | orders.vin_id_card_name |
| confirmation_number | orders.confirmation_number |
| total | order_details.total |
| outsite | multiIf(coalesce(orders.room_id, '') = '', 'Outsite', 'In-house') |

## Validation Queries

```sql
-- JOIN 1: Orders LEFT JOIN OrderDetails
SELECT * FROM vp_prod_pms_fnb.Orders o LEFT JOIN vp_prod_pms_fnb.OrderDetails od ON o.id = od.order_id WHERE od.IsDelete = 0 AND od.OrderDetailStatus IN (1, 2, 3) LIMIT 100;

-- JOIN 2: Orders INNER JOIN Outlets
SELECT * FROM vp_prod_pms_fnb.Orders o INNER JOIN vp_prod_pms_fnb.Outlets ol ON o.outlet_id = ol.id WHERE ol.IsDelete = 0 LIMIT 100;

-- JOIN 3: OrderDetails INNER JOIN Categories
SELECT * FROM vp_prod_pms_fnb.OrderDetails od INNER JOIN vp_prod_pms_fnb.Categories c ON od.item_category_id = c.id WHERE od.IsDelete = 0 AND od.OrderDetailStatus IN (1, 2, 3) AND c.IsDelete = 0 LIMIT 100;

-- JOIN 4: OrderDetails LEFT JOIN Products
SELECT * FROM vp_prod_pms_fnb.OrderDetails od LEFT JOIN vp_prod_pms_fnb.Products p ON od.item_id = p.id WHERE od.IsDelete = 0 AND od.OrderDetailStatus IN (1, 2, 3) AND p.IsDelete = 0 LIMIT 100;

-- JOIN 5: Orders INNER JOIN Properties
SELECT * FROM vp_prod_pms_fnb.Orders o INNER JOIN vp_prod_pms_fnb.Properties p ON p.id = o.property_id LIMIT 100;
```
