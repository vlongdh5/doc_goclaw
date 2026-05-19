# View: v_cirrus_fnb_payment

## DDL

```sql
CREATE VIEW datamart_v2.v_cirrus_fnb_payment UUID 'e3251c3a-fd5e-4cfc-aa06-d5a62f19fc55'
AS WITH
    orders AS (SELECT ... FROM vp_prod_pms_fnb.Orders WHERE OrderStatus IN (4, 9)),
    order_payments AS (SELECT ... FROM vp_prod_pms_fnb.OrderPayments),
    properties AS (SELECT ... FROM vp_prod_pms_fnb.Properties WHERE binToString_35(OrganizationId) = '00000001-0000-0000-0000-000000000000')
SELECT ...
FROM orders
LEFT JOIN order_payments ON orders.id = order_payments.order_id
INNER JOIN properties ON properties.id = orders.property_id
```

## CTE Analysis

- **CTEs:** 3

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | orders | Orders | vp_prod_pms_fnb | Filter: OrderStatus IN (4, 9) |
| 2 | order_payments | OrderPayments | vp_prod_pms_fnb | Computed: payment_method_name (multiIf), payment = (Deposit + ChangeAmount) - Tip |
| 3 | properties | Properties | vp_prod_pms_fnb | Filter: binToString_35(OrganizationId) = '00000001-...' |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| orders | vp_prod_pms_fnb | Orders |
| order_payments | vp_prod_pms_fnb | OrderPayments |
| properties | vp_prod_pms_fnb | Properties |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | orders | order_payments | LEFT | orders.id = order_payments.order_id | NO |
| 2 | orders + order_payments | properties | INNER | properties.id = orders.property_id | NO |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 1
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Single Database:** All tables in vp_prod_pms_fnb
- **Computed Columns:** payment_method_name (multiIf mapping 22 values), payment formula
- **Filter:** OrderStatus IN (4, 9), binToString_35(OrganizationId) filter

## Validation Queries

```sql
-- JOIN 1: orders LEFT JOIN order_payments
SELECT o.Id, op.OrderId FROM vp_prod_pms_fnb.Orders o LEFT JOIN vp_prod_pms_fnb.OrderPayments op ON o.Id = op.OrderId WHERE o.OrderStatus IN (4, 9) LIMIT 100;

-- JOIN 2: orders INNER JOIN properties
SELECT o.PropertyId, p.Id FROM vp_prod_pms_fnb.Orders o INNER JOIN vp_prod_pms_fnb.Properties p ON p.Id = o.PropertyId WHERE o.OrderStatus IN (4, 9) LIMIT 100;
```
