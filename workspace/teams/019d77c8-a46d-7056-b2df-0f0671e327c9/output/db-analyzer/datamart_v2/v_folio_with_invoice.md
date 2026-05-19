# View: v_folio_with_invoice

## DDL

```sql
CREATE VIEW datamart_v2.v_folio_with_invoice UUID '14840349-2122-4a69-90e2-d9866d76f485'
AS WITH
    e_invoice_summary AS (SELECT ... FROM vp_prod_ops_transaction_account.EInvoiceSummary WHERE Status != 'ERROR_PARAM' AND excludeProperty(PropertyId) = 1),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(id) = 1),
    user AS (SELECT ... FROM vp_prod_cts_customer.user)
SELECT ...
FROM e_invoice_summary
INNER JOIN pro_hotel ON pro_hotel.id = e_invoice_summary.property_id
LEFT JOIN user ON e_invoice_summary.created_by = user.id
LIMIT 1 BY e_invoice_summary.id
```

## CTE Analysis

- **CTEs:** 3

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | e_invoice_summary | EInvoiceSummary | vp_prod_ops_transaction_account | Filter: Status != 'ERROR_PARAM', excludeProperty(PropertyId)=1; Computed: net_amount_without_spec |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty(id)=1 |
| 3 | user | user | vp_prod_cts_customer | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| e_invoice_summary | vp_prod_ops_transaction_account | EInvoiceSummary |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| user | vp_prod_cts_customer | user |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | e_invoice_summary | pro_hotel | INNER | pro_hotel.id = e_invoice_summary.property_id | YES |
| 2 | e_invoice_summary | user | LEFT | e_invoice_summary.created_by = user.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 1
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 1, 2)
- **Max Chain Depth:** 1

## Special Patterns

- **LIMIT 1 BY:** View sử dụng LIMIT 1 BY e_invoice_summary.id
- **Computed Columns:** net_amount_without_spec = (NetAmount - Spec20Amount) - Spec30Amount
- **Filter:** Status != 'ERROR_PARAM', excludeProperty()

## Validation Queries

```sql
-- JOIN 1: e_invoice_summary INNER JOIN pro_hotel
SELECT eis.PropertyId, h.id FROM vp_prod_ops_transaction_account.EInvoiceSummary eis INNER JOIN vp_prod_pms_property.pro_hotel h ON h.id = eis.PropertyId WHERE eis.Status != 'ERROR_PARAM' AND excludeProperty(eis.PropertyId) = 1 LIMIT 100;

-- JOIN 2: e_invoice_summary LEFT JOIN user
SELECT eis.CreatedBy, u.id FROM vp_prod_ops_transaction_account.EInvoiceSummary eis LEFT JOIN vp_prod_cts_customer.user u ON eis.CreatedBy = u.id WHERE eis.Status != 'ERROR_PARAM' AND excludeProperty(eis.PropertyId) = 1 LIMIT 100;
```
