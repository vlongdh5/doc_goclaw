# View: v_zero_room_rate

## DDL

```sql
CREATE VIEW datamart_v2.v_zero_room_rate UUID '7ad2c224-d0d0-48fc-958d-db4bf468e3fa'
AS WITH
    reservation_snapshot AS (SELECT ... FROM vp_prod_ops_front_office.ReservationSnapshot WHERE Status = 'Inhouse' AND RoomTypeCode NOT IN ('PM', 'PF') AND RrEffectiveRateAmount = 0),
    staying_snapshot AS (SELECT ... FROM vp_prod_ops_front_office.StayingSnapshot WHERE Status = 'Inhouse' AND ProfProfileType = 'MainGuest'),
    pro_hotel AS (SELECT id, code, organizationId AS organization_id FROM vp_prod_pms_property.pro_hotel)
SELECT ...
FROM reservation_snapshot
LEFT JOIN staying_snapshot ON (reservation_snapshot.biz_date_snapshot_at = staying_snapshot.biz_date_snapshot_at) AND (reservation_snapshot.reservation_id = staying_snapshot.reservation_id)
LEFT JOIN pro_hotel ON binToString(reservation_snapshot.property_id) = pro_hotel.id
```

## CTE Analysis

- **CTEs:** 3

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation_snapshot | ReservationSnapshot | vp_prod_ops_front_office | Filter: Status='Inhouse', RoomTypeCode NOT IN ('PM','PF'), RrEffectiveRateAmount=0 |
| 2 | staying_snapshot | StayingSnapshot | vp_prod_ops_front_office | Filter: Status='Inhouse', ProfProfileType='MainGuest' |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation_snapshot | vp_prod_ops_front_office | ReservationSnapshot |
| staying_snapshot | vp_prod_ops_front_office | StayingSnapshot |
| pro_hotel | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | reservation_snapshot | staying_snapshot | LEFT | reservation_snapshot.biz_date_snapshot_at = staying_snapshot.biz_date_snapshot_at AND reservation_snapshot.reservation_id = staying_snapshot.reservation_id | NO |
| 2 | reservation_snapshot | pro_hotel | LEFT | binToString(reservation_snapshot.property_id) = pro_hotel.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 0
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 2)
- **Max Chain Depth:** 1 (reservation_snapshot → {staying_snapshot, pro_hotel})
- **Composite Key JOINs:** JOIN 1 (2-col: biz_date_snapshot_at + reservation_id)
- **binToString():** JOIN 2
- **Multi-Database:** 2 databases involved

## Special Patterns

- **Zero-rate filter:** reservation_snapshot CTE lọc RrEffectiveRateAmount = 0 — view chuyên cho zero room rate analysis
- **Snapshot-based matching:** JOIN 1 sử dụng composite key (reservation_id + biz_date_snapshot_at) — pattern snapshot-based tương tự v_noshow
- **Computed columns:** company_name, agent_name (trimBoth + concat trong reservation_snapshot), full_name (trong staying_snapshot), persons (numberOfChild + numberOfAdult)
- **Strict filters:** staying_snapshot chỉ lấy ProfProfileType = 'MainGuest'
- **Star pattern:** reservation_snapshot → {staying_snapshot, pro_hotel}
- **Simple structure:** Không có CTE chains phức tạp, không UNION, không window functions

## Validation Queries

```sql
-- JOIN 1: reservation_snapshot LEFT JOIN staying_snapshot (composite key: reservation_id + biz_date_snapshot_at)
SELECT rs.ReservationId, rs.BizDateSnapshotAt, ss.ReservationId, ss.BizDateSnapshotAt FROM vp_prod_ops_front_office.ReservationSnapshot rs LEFT JOIN vp_prod_ops_front_office.StayingSnapshot ss ON rs.ReservationId = ss.ReservationId AND rs.BizDateSnapshotAt = ss.BizDateSnapshotAt WHERE rs.Status = 'Inhouse' AND rs.RoomTypeCode NOT IN ('PM', 'PF') AND rs.RrEffectiveRateAmount = 0 AND ss.Status = 'Inhouse' AND ss.ProfProfileType = 'MainGuest' LIMIT 100;

-- JOIN 2: reservation_snapshot LEFT JOIN pro_hotel
SELECT rs.PropertyId, ph.id FROM vp_prod_ops_front_office.ReservationSnapshot rs LEFT JOIN vp_prod_pms_property.pro_hotel ph ON binToString(rs.PropertyId) = ph.id WHERE rs.Status = 'Inhouse' AND rs.RoomTypeCode NOT IN ('PM', 'PF') AND rs.RrEffectiveRateAmount = 0 LIMIT 100;
```
