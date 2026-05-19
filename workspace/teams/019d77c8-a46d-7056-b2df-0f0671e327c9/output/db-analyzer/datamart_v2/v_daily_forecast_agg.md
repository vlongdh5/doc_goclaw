# View: v_daily_forecast_agg

## DDL

```sql
CREATE VIEW datamart_v2.v_daily_forecast_agg UUID 'fa1baf69-0d4c-49e2-a5f0-6218120aa9d5'
AS WITH
    automation_posting_activity AS (SELECT ReservationId, PropertyId, PackageInRateCode, PackageType, IsBreakfast, IsLunch, IsDinner, QuantityPerStayingDate, State FROM vp_prod_ops_transaction_account.AutomationPostingActivity),
    reservation AS (SELECT binToString(ReservationId) AS reservation_id, ConfirmationNumber, ArrivalDate, DepartureDate, Status, RoomClassCode, numberOfAdult, numberOfChild FROM vp_prod_ops_front_office.Reservation),
    pro_hotel AS (SELECT id, organizationId, code, isDeleted FROM vp_prod_pms_property.pro_hotel),
    date_series_raw AS (SELECT arrayJoin(arrayMap(x -> ((today()-3) + x), range(10))) AS date),
    date_series AS (SELECT DISTINCT pro_hotel.organization_id, pro_hotel.id AS property_id, pro_hotel.code AS property_code, DATE(date) AS businessdate FROM date_series_raw CROSS JOIN pro_hotel),
    f AS (SELECT ... FROM automation_posting_activity LEFT JOIN reservation ON automation_posting_activity.reservation_id = reservation.reservation_id LEFT JOIN date_series ON automation_posting_activity.property_id = date_series.property_id AND date_series.businessdate BETWEEN reservation.arrival_date AND reservation.departure_date WHERE state=1 AND isNotNull(confirmation_number) AND status NOT IN ('Noshow','Canceled') AND room_class_code NOT IN ('PSE','PSEU')),
    daily_forecast_fact AS (SELECT f.*, row_number() OVER (PARTITION BY confirmation_number, business_date) AS flag_resv_day FROM f),
    pro_room AS (SELECT id, organizationId, hotelId, roomClassId, isPsuedo, isDeleted FROM vp_prod_pms_property.pro_room),
    pro_room_class AS (SELECT id, hotelId, code, isDeleted FROM vp_prod_pms_property.pro_room_class),
    p AS (SELECT pro_room.organization_id, pro_room.hotel_id AS property_id, pro_hotel.code AS property_code, pro_room.room_class_id, pro_room_class.code AS room_class_code, countDistinct(pro_room.id) AS room_capacity FROM pro_room LEFT JOIN pro_room_class ON pro_room.hotel_id = pro_room_class.hotel_id AND pro_room.room_class_id = pro_room_class.id AND is_psuedo=0 AND is_deleted=0 LEFT JOIN pro_hotel ON pro_room.hotel_id = pro_hotel.id AND is_deleted=0 WHERE is_deleted=0 AND is_psuedo=0 GROUP BY 1,2,3,4,5)
SELECT p.*, date_series_raw.date AS business_date, multiIf(room_class_code IN ('DIS3','VLS'), 'Villa', 'Hotel') AS room_class_group, sum(multiIf(package_name='Breakfast' AND business_date > arrival_date AND business_date <= departure_date, quantity_per_staying_date, 0)) AS breakfast_pax, ... FROM date_series_raw CROSS JOIN p LEFT JOIN daily_forecast_fact ON daily_forecast_fact.property_id = p.property_id AND daily_forecast_fact.room_class_code = p.room_class_code AND date_series_raw.date = daily_forecast_fact.business_date GROUP BY 1..7
```

## CTE Analysis

- **CTEs:** 10

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | automation_posting_activity | AutomationPostingActivity | vp_prod_ops_transaction_account | |
| 2 | reservation | Reservation | vp_prod_ops_front_office | binToString(ReservationId), binToString |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 4 | date_series_raw | Generated (arrayJoin) | — | Date series: today()-3 → today()+7 (10 days) |
| 5 | date_series | date_series_raw + pro_hotel | — | Derived: CROSS JOIN; DISTINCT on org+property+date |
| 6 | f | automation_posting_activity + reservation + date_series | — | Derived: 2 LEFT JOINs; date-range filter on businessdate BETWEEN arrival and departure |
| 7 | daily_forecast_fact | f (CTE 6) | — | Derived: adds row_number() OVER (PARTITION BY confirmation_number, business_date) AS flag_resv_day |
| 8 | pro_room | pro_room | vp_prod_pms_property | |
| 9 | pro_room_class | pro_room_class | vp_prod_pms_property | |
| 10 | p | pro_room + pro_room_class + pro_hotel | — | Derived: 2 LEFT JOINs + GROUP BY; room capacity per room_class per property |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| automation_posting_activity | vp_prod_ops_transaction_account | AutomationPostingActivity |
| reservation | vp_prod_ops_front_office | Reservation |
| pro_hotel, pro_room, pro_room_class | vp_prod_pms_property | pro_hotel, pro_room, pro_room_class |
| date_series_raw | — | Generated (arrayJoin + range) |

## All JOIN Operations (across CTEs + main query)

### CTE-level JOINs (5)
| # | Source | Target | Type | Condition | Cross-DB | Location |
|---|--------|--------|------|-----------|----------|----------|
| C1 | date_series_raw | pro_hotel | CROSS | (implicit cartesian) | NO | CTE date_series |
| C2 | automation_posting_activity | reservation | LEFT | automation_posting_activity.reservation_id = reservation.reservation_id | YES (vp_prod_ops_transaction_account → vp_prod_ops_front_office) | CTE f |
| C3 | automation_posting_activity | date_series | LEFT | automation_posting_activity.property_id = date_series.property_id AND date_series.businessdate BETWEEN arrival_date AND departure_date | NO | CTE f |
| C4 | pro_room | pro_room_class | LEFT | pro_room.hotel_id = pro_room_class.hotel_id AND pro_room.room_class_id = pro_room_class.id AND is_psuedo=0 AND is_deleted=0 | NO | CTE p |
| C5 | pro_room | pro_hotel | LEFT | pro_room.hotel_id = pro_hotel.id AND is_deleted=0 | NO | CTE p |

### Main Query JOINs (2)
| # | Source | Target | Type | Condition | Cross-DB |
|---|--------|--------|------|-----------|----------|
| M1 | date_series_raw | p | CROSS | (explicit CROSS JOIN) | NO |
| M2 | date_series_raw × p | daily_forecast_fact | LEFT | daily_forecast_fact.property_id = p.property_id AND daily_forecast_fact.room_class_code = p.room_class_code AND date_series_raw.date = daily_forecast_fact.business_date | NO |

## Join Patterns

- **Total JOINs:** 7
- **INNER:** 0
- **LEFT:** 5
- **CROSS:** 2
- **RIGHT:** 0
- **Cross-DB JOINs:** 1 (C2)
- **Max Chain Depth:** 5 (date_series_raw → date_series → f → daily_forecast_fact → main query)
- **Composite Key JOINs:** M2 (3-col: property_id + room_class_code + business_date)
- **Date-range JOINs:** C3 (businessdate BETWEEN arrival_date AND departure_date)
- **Multi-Database:** 3 databases involved (vp_prod_ops_transaction_account, vp_prod_ops_front_office, vp_prod_pms_property)

## Special Patterns

- **Date series generation:** date_series_raw CTE uses arrayJoin(arrayMap(x -> (today()-3 + x), range(10))) — 10 days: 3 days back to 7 days forward
- **Double CROSS JOIN pattern:** C1 (date_series_raw × pro_hotel) creates date×hotel grid; M1 (date_series_raw × p) creates date×room_capacity grid — cartesian expansion for forecast
- **Date-range matching:** CTE f LEFT JOINs date_series with businessdate BETWEEN arrival_date AND departure_date — explodes each reservation into daily rows
- **Window function:** daily_forecast_fact adds row_number() OVER (PARTITION BY confirmation_number, business_date) AS flag_resv_day — flags first occurrence per reservation per day
- **Room capacity aggregation:** CTE p computes countDistinct(pro_room.id) AS room_capacity per (organization, property, room_class) — room inventory by class
- **multiIf package_name:** is_breakfast=1 → 'Breakfast', is_lunch=1 → 'Lunch', is_dinner=1 → 'Dinner', else 'Other'
- **multiIf room_class_group:** room_class_code IN ('DIS3','VLS') → 'Villa', else 'Hotel'
- **Arrival/Departure/Occupied flags:** multiIf(businessdate = arrival_date, 1) AS arrival; multiIf(businessdate = departure_date, 1) AS departure; multiIf(businessdate >= arrival AND businessdate < departure, 1) AS occupied
- **Meal pax aggregation:** breakfast_pax/lunch_pax/dinner_pax use sum(multiIf(package_name = 'X' AND date range, quantity_per_staying_date, 0))
- **Status filter:** reservation.status NOT IN ('Noshow', 'Canceled'); room_class_code NOT IN ('PSE', 'PSEU') (pseudo)
- **is_deleted/is_psuedo filters:** Applied extensively in pro_room, pro_room_class, pro_hotel CTEs and JOIN conditions
- **GROUP BY 7 columns:** Main query aggregates on organization_id, property_id, property_code, business_date, room_class_code, room_class_group, room_capacity

## Validation Queries

```sql
-- C1: date_series_raw CROSS JOIN pro_hotel (structural — cartesian product, no validation needed)

-- C2: automation_posting_activity LEFT JOIN reservation (cross-DB)
SELECT apa.ReservationId, binToString(r.ReservationId) FROM vp_prod_ops_transaction_account.AutomationPostingActivity apa LEFT JOIN vp_prod_ops_front_office.Reservation r ON apa.ReservationId = r.ReservationId LIMIT 100;

-- C3: automation_posting_activity LEFT JOIN date_series (date-range) — structural validation
SELECT apa.PropertyId, apa.ReservationId FROM vp_prod_ops_transaction_account.AutomationPostingActivity apa WHERE apa.State = 1 LIMIT 100;

-- C4: pro_room LEFT JOIN pro_room_class
SELECT pr.hotelId, pr.roomClassId, prc.id FROM vp_prod_pms_property.pro_room pr LEFT JOIN vp_prod_pms_property.pro_room_class prc ON pr.hotelId = prc.hotelId AND pr.roomClassId = prc.id WHERE pr.isPsuedo = 0 AND pr.isDeleted = 0 AND prc.isDeleted = 0 LIMIT 100;

-- C5: pro_room LEFT JOIN pro_hotel
SELECT pr.hotelId, ph.id FROM vp_prod_pms_property.pro_room pr LEFT JOIN vp_prod_pms_property.pro_hotel ph ON pr.hotelId = ph.id WHERE pr.isDeleted = 0 AND ph.isDeleted = 0 LIMIT 100;

-- M2: date_series_raw × p LEFT JOIN daily_forecast_fact (3-col composite key) — structural validation
-- daily_forecast_fact derived from f which is automation_posting_activity + reservation + date_series
-- Validated via: property_id + room_class_code + business_date matching
SELECT ph.id, prc.code, apa.ReservationId FROM vp_prod_pms_property.pro_hotel ph LEFT JOIN vp_prod_pms_property.pro_room pr ON pr.hotelId = ph.id LEFT JOIN vp_prod_pms_property.pro_room_class prc ON pr.roomClassId = prc.id LEFT JOIN vp_prod_ops_transaction_account.AutomationPostingActivity apa ON apa.PropertyId = ph.id WHERE pr.isPsuedo = 0 AND pr.isDeleted = 0 LIMIT 100;
```
