# View: v_master_data_pms_room_move_reason

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_room_move_reason UUID '1ae1ba66-19bb-4b2f-8f29-3b00016639bb'
AS SELECT
    Code AS code,
    Description AS description,
    binToString(PropertyId) AS property_id
FROM vp_prod_ops_front_office.MoveRoomReason
WHERE IsDeleted = 0 AND isNotNull(PropertyId)
UNION ALL
SELECT
    c.Code AS code,
    c.Description AS description,
    h.id AS property_id
FROM vp_prod_ops_front_office.MoveRoomReason AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS h ON binToString(c.OrganizationId) = h.organizationId
WHERE c.IsDeleted = 0 AND isNotNull(c.OrganizationId)
```

## CTE Analysis

- **CTEs:** 0
- **UNION ALL:** 2 SELECT statements

| # | SELECT | Base Table(s) | Database | Notes |
|---|--------|--------------|----------|-------|
| 1 | SELECT 1 | MoveRoomReason | vp_prod_ops_front_office | No JOIN, filter IsDeleted=0, isNotNull(PropertyId) |
| 2 | SELECT 2 | MoveRoomReason + pro_hotel | vp_prod_ops_front_office, vp_prod_pms_property | LEFT JOIN on OrganizationId, filter IsDeleted=0, isNotNull(OrganizationId) |

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| c | vp_prod_ops_front_office | MoveRoomReason |
| h | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | MoveRoomReason | pro_hotel | LEFT | binToString(c.OrganizationId) = h.organizationId | YES |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1
- **Max Chain Depth:** 1
- **UNION ALL:** 2 branches (1 có JOIN, 1 standalone)

## Special Patterns

- **binToString():** 1 JOIN sử dụng binToString()
- **UNION ALL:** 2 branches ghép lại
- **Filter patterns:** IsDeleted=0, isNotNull() trên cả 2 branches
- **Identical structure:** Cấu trúc giống hệt v_master_data_pms_cancellation_reason và v_master_data_pms_ooo_oos_reason

## Validation Queries

```sql
-- JOIN 1: MoveRoomReason LEFT JOIN pro_hotel
SELECT c.OrganizationId, h.organizationId FROM vp_prod_ops_front_office.MoveRoomReason c LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(c.OrganizationId) = h.organizationId WHERE c.IsDeleted = 0 AND isNotNull(c.OrganizationId) LIMIT 100;
```
