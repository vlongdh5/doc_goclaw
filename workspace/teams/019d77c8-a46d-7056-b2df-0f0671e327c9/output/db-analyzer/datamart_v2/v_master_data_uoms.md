# View: v_master_data_uoms

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_uoms UUID 'b0162771-d391-41e9-bf5b-0376d42ce0f3'
AS SELECT
    c.Code AS code,
    c.Name AS name,
    c.CreatedDate AS created_date,
    binToString_35(p.Id) AS property_id
FROM vp_prod_pms_fnb.Uoms AS c
LEFT JOIN vp_prod_pms_fnb.Properties AS p ON c.OrganizationId = p.OrganizationId
WHERE c.IsDelete = 0 AND c.Status = 1 AND isNotNull(p.Id)
```

## CTE Analysis

- **CTEs:** 0

| # | SELECT | Base Table(s) | Database | Notes |
|---|--------|--------------|----------|-------|
| 1 | Main SELECT | Uoms + Properties | vp_prod_pms_fnb | LEFT JOIN on OrganizationId, filter IsDelete=0, Status=1, isNotNull(p.Id) |

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| c | vp_prod_pms_fnb | Uoms |
| p | vp_prod_pms_fnb | Properties |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Uoms | Properties | LEFT | c.OrganizationId = p.OrganizationId | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Single database:** Cả 2 tables cùng trong vp_prod_pms_fnb
- **Simple 1-table → 1-table:** Chỉ 1 JOIN duy nhất
- **binToString_35():** Sử dụng binToString_35() cho property_id
- **Filter:** IsDelete=0 AND Status=1 AND isNotNull(p.Id) — LEFT JOIN với isNotNull trên target table effectively trở thành INNER JOIN

## Validation Queries

```sql
-- JOIN 1: Uoms LEFT JOIN Properties
SELECT c.OrganizationId, p.OrganizationId FROM vp_prod_pms_fnb.Uoms c LEFT JOIN vp_prod_pms_fnb.Properties p ON c.OrganizationId = p.OrganizationId WHERE c.IsDelete = 0 AND c.Status = 1 AND isNotNull(p.Id) LIMIT 100;
```
