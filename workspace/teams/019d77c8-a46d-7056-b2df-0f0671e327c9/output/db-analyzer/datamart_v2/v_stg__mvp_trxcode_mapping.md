# View: v_stg__mvp_trxcode_mapping

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__mvp_trxcode_mapping UUID '92378b0e-1534-4c08-b9af-87b42a7e9114'
AS WITH
    transaction_account AS (SELECT Id, Code, PostingText, Type, GenerateType, TransactionGroupId, OrganizationId, PropertyId, State FROM vp_prod_ops_transaction_account.TransactionAccount),
    transaction_group AS (SELECT Id, Code FROM vp_prod_ops_transaction_account.TransactionGroup),
    outlet AS (SELECT Id, PropertyId, Code, Name FROM vp_prod_pms_fnb.Outlets),
    category_outlet AS (SELECT OutletId, TransactionId, Organization, IsDelete FROM vp_prod_pms_fnb.CategoryOutlets WHERE isNotNull(TransactionId) AND Organization = 'melia-vinpearl' AND IsDelete = 0),
    ta AS (SELECT PropertyId, Id, Code, PostingText, Type, GenerateType, TransactionGroupId, multiIf(lower(PostingText) LIKE '%food%' OR '%package%' OR '%gala%', 'FOOD', '%bev%' OR '%drink%' OR '%cocktail pkg%', 'BEVERAGE', 'OTHER') AS fb_type FROM vp_prod_ops_transaction_account.TransactionAccount WHERE OrganizationId = 'uuid' AND Type = 'FOOD_BEVERAGE' AND (GenerateType != 'FEE' OR isNull(GenerateType)) AND isNotNull(PropertyId) AND State = 1),
    outlet_mapping AS (SELECT DISTINCT outlet.property_id, outlet.code, outlet.name, transaction_group.code AS gcode, transaction_group.id AS group_id FROM category_outlet LEFT JOIN outlet ON category_outlet.outlet_id = outlet.id LEFT JOIN transaction_account ON binToString_35(category_outlet.transaction_id) = transaction_account.id LEFT JOIN transaction_group ON transaction_account.transaction_group_id = transaction_group.id WHERE outlet.code = substring(transaction_group.code, 1, 2)),
    trxcode_mapping AS (SELECT ta.*, coalesce(outlet_mapping.code, 'XX') AS outlet_code, coalesce(outlet_mapping.name, 'Other') AS outlet_name FROM ta LEFT JOIN outlet_mapping ON ta.transaction_group_id = outlet_mapping.group_id)
SELECT property_id, id, code, posting_text, type, generate_type, transaction_group_id, fb_type, outlet_code, outlet_name FROM trxcode_mapping
```

## CTE Analysis

- **CTEs:** 7

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | transaction_account | TransactionAccount | vp_prod_ops_transaction_account | Full table scan, no filters |
| 2 | transaction_group | TransactionGroup | vp_prod_ops_transaction_account | |
| 3 | outlet | Outlets | vp_prod_pms_fnb | |
| 4 | category_outlet | CategoryOutlets | vp_prod_pms_fnb | Filter: isNotNull(TransactionId), Organization='melia-vinpearl', IsDelete=0 |
| 5 | ta | TransactionAccount | vp_prod_ops_transaction_account | Filter: OrganizationId='uuid', Type='FOOD_BEVERAGE', GenerateType!='FEE', isNotNull(PropertyId), State=1; computed fb_type via multiIf |
| 6 | outlet_mapping | category_outlet + outlet + transaction_account + transaction_group | — | Derived: 3 LEFT JOINs + WHERE filter (outlet.code = substring(transaction_group.code, 1, 2)) |
| 7 | trxcode_mapping | ta + outlet_mapping | — | Derived: LEFT JOIN on transaction_group_id = group_id; coalesce for outlet_code/outlet_name |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| transaction_account, transaction_group, ta | vp_prod_ops_transaction_account | TransactionAccount, TransactionGroup |
| outlet, category_outlet | vp_prod_pms_fnb | Outlets, CategoryOutlets |

## All JOIN Operations (across CTEs + main query)

### outlet_mapping CTE JOINs (3)
| # | Source | Target | Type | Condition | Cross-DB |
|---|--------|--------|------|-----------|----------|
| M1 | category_outlet | outlet | LEFT | category_outlet.outlet_id = outlet.id | NO |
| M2 | category_outlet | transaction_account | LEFT | binToString_35(category_outlet.transaction_id) = transaction_account.id | YES (vp_prod_pms_fnb → vp_prod_ops_transaction_account) |
| M3 | transaction_account | transaction_group | LEFT | transaction_account.transaction_group_id = transaction_group.id | NO |

### trxcode_mapping CTE JOINs (1)
| # | Source | Target | Type | Condition | Cross-DB |
|---|--------|--------|------|-----------|----------|
| M4 | ta | outlet_mapping | LEFT | ta.transaction_group_id = outlet_mapping.group_id | NO |

## Join Patterns

- **Total JOINs:** 4
- **INNER:** 0
- **LEFT:** 4
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (M2: vp_prod_pms_fnb → vp_prod_ops_transaction_account)
- **Max Chain Depth:** 4 (category_outlet → outlet → transaction_account → transaction_group → outlet_mapping → trxcode_mapping)
- **Multi-Database:** 3 databases involved (vp_prod_ops_transaction_account, vp_prod_pms_fnb)

## Special Patterns

- **F&B type classification:** ta CTE uses multiIf with LIKE patterns on PostingText — '%food%'/'%package%'/'%gala%' → FOOD, '%bev%'/'%drink%'/'%cocktail pkg%' → BEVERAGE, else OTHER
- **Outlet code matching:** outlet_mapping WHERE clause uses substring(transaction_group.code, 1, 2) = outlet.code — first 2 chars of transaction group code must match outlet code
- **binToString_35():** Custom function variant on category_outlet.transaction_id
- **coalesce fallback:** trxcode_mapping uses coalesce(outlet_mapping.code, 'XX') and coalesce(outlet_mapping.name, 'Other') for unmatched transaction groups
- **Organization filter:** category_outlet filters Organization='melia-vinpearl'; ta filters OrganizationId='206e6567-5056-452e-b791-b0da17a28441'
- **DISTINCT in outlet_mapping:** Deduplicates the 4-way join result
- **Transaction chain:** CategoryOutlets → Outlets → TransactionAccount → TransactionGroup (mapping F&B categories to transaction codes to outlets)
- **Simple output:** Only 10 columns — transaction code metadata with outlet mapping

## Validation Queries

```sql
-- M1: category_outlet LEFT JOIN outlet
SELECT co.OutletId, o.Id FROM vp_prod_pms_fnb.CategoryOutlets co LEFT JOIN vp_prod_pms_fnb.Outlets o ON co.OutletId = o.Id WHERE co.IsDelete = 0 AND co.Organization = 'melia-vinpearl' AND isNotNull(co.TransactionId) LIMIT 100;

-- M2: category_outlet LEFT JOIN transaction_account (cross-DB)
SELECT co.TransactionId, ta.Id FROM vp_prod_pms_fnb.CategoryOutlets co LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount ta ON binToString_35(co.TransactionId) = ta.Id WHERE co.IsDelete = 0 AND co.Organization = 'melia-vinpearl' AND isNotNull(co.TransactionId) LIMIT 100;

-- M3: transaction_account LEFT JOIN transaction_group
SELECT ta.TransactionGroupId, tg.Id FROM vp_prod_ops_transaction_account.TransactionAccount ta LEFT JOIN vp_prod_ops_transaction_account.TransactionGroup tg ON ta.TransactionGroupId = tg.Id LIMIT 100;

-- M4: ta LEFT JOIN outlet_mapping (derived) — validated via underlying tables
-- ta = TransactionAccount (filtered); outlet_mapping = category_outlet + outlet + transaction_account + transaction_group
-- Join: ta.transaction_group_id = outlet_mapping.group_id (= transaction_group.id)
SELECT ta.TransactionGroupId, tg.Id FROM vp_prod_ops_transaction_account.TransactionAccount ta LEFT JOIN vp_prod_ops_transaction_account.TransactionGroup tg ON ta.TransactionGroupId = tg.Id WHERE ta.OrganizationId = '206e6567-5056-452e-b791-b0da17a28441' AND ta.Type = 'FOOD_BEVERAGE' AND (ta.GenerateType != 'FEE' OR isNull(ta.GenerateType)) AND isNotNull(ta.PropertyId) AND ta.State = 1 LIMIT 100;
```
