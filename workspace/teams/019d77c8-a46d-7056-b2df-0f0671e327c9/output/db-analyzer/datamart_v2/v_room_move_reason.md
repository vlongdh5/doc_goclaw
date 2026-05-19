# View: v_room_move_reason

## DDL

```sql
CREATE VIEW datamart_v2.v_room_move_reason UUID '650e9c2c-ff98-48ef-9420-267ac7bd9e73'
AS SELECT
    Code AS code,
    Description AS description,
    binToString(PropertyId) AS property_id
FROM vp_prod_ops_front_office.MoveRoomReason
WHERE (1 = 1) AND (IsDeleted = 0) AND isNotNull(PropertyId)
UNION ALL
SELECT
    c.Code AS code,
    c.Description AS description,
    h.id AS property_id
FROM vp_prod_ops_front_office.MoveRoomReason AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS h ON binToString(c.OrganizationId) = h.organizationId
WHERE (1 = 1) AND (c.IsDeleted = 0) AND isNotNull(c.OrganizationId)
```

## CTE Analysis

- **CTEs:** 0
- **UNION ALL:** View gồm 2 query branches kết hợp bằng UNION ALL

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| (query 1) | vp_prod_ops_front_office | MoveRoomReason |
| c (query 2) | vp_prod_ops_front_office | MoveRoomReason |
| h (query 2) | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB | Query Branch |
|---|-------------|-------------|-----------|-----------|----------|--------------|
| 1 | MoveRoomReason (c) | pro_hotel (h) | LEFT | binToString(c.OrganizationId) = h.organizationId | YES | UNION ALL branch 2 |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1
- **Max Chain Depth:** 1

## Special Patterns

- **UNION ALL view:** 2 query branches
  - Branch 1: Không JOINs — SELECT trực tiếp từ MoveRoomReason, filter IsDeleted=0, isNotNull(PropertyId)
  - Branch 2: LEFT JOIN MoveRoomReason → pro_hotel qua binToString(OrganizationId) = organizationId
- **binToString():** 1 JOIN sử dụng binToString()
- **Cross-DB:** vp_prod_ops_front_office → vp_prod_pms_property
- **Same table, different branches:** MoveRoomReason xuất hiện ở cả 2 branches

## Validation Queries

```sql
-- JOIN 1 (UNION ALL branch 2): MoveRoomReason LEFT JOIN pro_hotel
SELECT c.OrganizationId, h.organizationId FROM vp_prod_ops_front_office.MoveRoomReason c LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(c.OrganizationId) = h.organizationId WHERE c.IsDeleted = 0 AND isNotNull(c.OrganizationId) LIMIT 100;
```
