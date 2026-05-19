# View: v_noshow

## DDL

```sql
CREATE VIEW datamart_v2.v_noshow UUID '28d81988-66dd-46c1-9dbc-c35257bd5201'
AS WITH
    reservation_snapshot AS (SELECT ... FROM vp_prod_ops_front_office.ReservationSnapshot WHERE Status = 'Noshow' AND RoomTypeCode NOT IN ('PM', 'PF') AND excludeProperty(binToString(PropertyId)) = 1),
    staying_snapshot AS (SELECT ... FROM vp_prod_ops_front_office.StayingSnapshot WHERE excludeProperty(binToString(PropertyId)) = 1),
    pro_hotel AS (SELECT id, code, organizationId AS organization_id FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(id) = 1)
SELECT ...
FROM reservation_snapshot
LEFT JOIN staying_snapshot ON (reservation_snapshot.reservation_id = staying_snapshot.reservation_id) AND (reservation_snapshot.biz_date_snapshot_at = staying_snapshot.biz_date_snapshot_at)
LEFT JOIN pro_hotel ON binToString(reservation_snapshot.property_id) = pro_hotel.id
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19
HAVING reservation_snapshot.departure_date != reservation_snapshot.biz_date_snapshot_at
```

## CTE Analysis

- **CTEs:** 3

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation_snapshot | ReservationSnapshot | vp_prod_ops_front_office | Filter: Status='Noshow', RoomTypeCode NOT IN ('PM','PF'), excludeProperty |
| 2 | staying_snapshot | StayingSnapshot | vp_prod_ops_front_office | Filter: excludeProperty; computed full_name |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty(id) = 1 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation_snapshot | vp_prod_ops_front_office | ReservationSnapshot |
| staying_snapshot | vp_prod_ops_front_office | StayingSnapshot |
| pro_hotel | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | reservation_snapshot | staying_snapshot | LEFT | reservation_snapshot.reservation_id = staying_snapshot.reservation_id AND reservation_snapshot.biz_date_snapshot_at = staying_snapshot.biz_date_snapshot_at | NO |
| 2 | reservation_snapshot | pro_hotel | LEFT | binToString(reservation_snapshot.property_id) = pro_hotel.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 0
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 2)
- **Max Chain Depth:** 1 (reservation_snapshot → {staying_snapshot, pro_hotel})
- **Composite Key JOINs:** JOIN 1 (2-col: reservation_id + biz_date_snapshot_at)
- **binToString():** JOIN 2
- **GROUP BY:** 19 columns
- **HAVING:** departure_date != biz_date_snapshot_at (filter sau aggregation)
- **Multi-Database:** 2 databases involved

## Special Patterns

- **multiIf (5 columns):** travel_agent_company (4-way logic dựa trên travel_agent_profile_id / company_profile_id null/not null), rate_amount, night, potential_revenue, deposit (đều dựa trên prof_profile_type = 'MainGuest')
- **Computed columns:** company_name, agent_name (trimBoth + concat trong reservation_snapshot CTE), full_name (trong staying_snapshot CTE)
- **Date-range JOIN:** JOIN 1 sử dụng composite key (reservation_id + biz_date_snapshot_at) — pattern snapshot-based matching
- **HAVING clause:** departure_date != biz_date_snapshot_at (loại trừ same-day departure)
- **Static value:** payment = 'Cash' (hardcoded)
- **excludeProperty():** Custom function dùng trong cả 3 CTE filters
- **Star pattern:** reservation_snapshot → {staying_snapshot, pro_hotel}

## Validation Queries

```sql
-- JOIN 1: reservation_snapshot LEFT JOIN staying_snapshot (composite key: reservation_id + biz_date_snapshot_at)
SELECT rs.ReservationId, rs.BizDateSnapshotAt, ss.ReservationId, ss.BizDateSnapshotAt FROM vp_prod_ops_front_office.ReservationSnapshot rs LEFT JOIN vp_prod_ops_front_office.StayingSnapshot ss ON rs.ReservationId = ss.ReservationId AND rs.BizDateSnapshotAt = ss.BizDateSnapshotAt WHERE rs.Status = 'Noshow' AND rs.RoomTypeCode NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 2: reservation_snapshot LEFT JOIN pro_hotel
SELECT rs.PropertyId, ph.id FROM vp_prod_ops_front_office.ReservationSnapshot rs LEFT JOIN vp_prod_pms_property.pro_hotel ph ON binToString(rs.PropertyId) = ph.id WHERE rs.Status = 'Noshow' AND rs.RoomTypeCode NOT IN ('PM', 'PF') LIMIT 100;
```
