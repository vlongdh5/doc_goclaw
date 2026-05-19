# View: v_reservation_statistics

## DDL

```sql
CREATE VIEW datamart_v2.v_reservation_statistics UUID '70d577af-7f4b-449d-bd5d-96d7ca515a58'
AS WITH
    cirrus_reservation_stat AS (SELECT resv_name_id, property_id, business_date, market_code, sum(stay_rooms), sum(stay_persons), sum(stay_adults), sum(stay_children), sum(room_revenue), sum(food_revenue), sum(other_revenue), sum(single_occupancy), sum(multi_occupancies) FROM datamart.cirrus_reservation_stat GROUP BY resv_name_id, property_id, business_date, market_code),
    pro_hotel AS (SELECT id, code, organizationId AS organization_id FROM vp_prod_pms_property.pro_hotel),
    pro_room_type AS (SELECT propertyId AS property_id, numberOfRoom AS number_of_room FROM vp_prod_pms_room_management.pro_room_type),
    reservation AS (SELECT ConfirmationNumber, binToString(PropertyId) AS property_id, numberOfInfant AS number_of_infant FROM vp_prod_ops_front_office.Reservation),
    hotel_room_type AS (SELECT pro_hotel.id, pro_hotel.code, pro_hotel.organization_id, sum(pro_room_type.number_of_room) AS total_rooms FROM pro_hotel INNER JOIN pro_room_type ON pro_room_type.property_id = pro_hotel.id GROUP BY 1,2,3),
    final AS (SELECT ... FROM cirrus_reservation_stat INNER JOIN hotel_room_type ON hotel_room_type.id = cirrus_reservation_stat.property_id INNER JOIN reservation ON cirrus_reservation_stat.resv_name_id = reservation.confirmation_number GROUP BY 1,2,3,4,5,6)
SELECT concat(organization_id, property_id, code, staying_date, market_code, total_rooms) AS id, ... FROM final
```

## CTE Analysis

- **CTEs:** 6 (trong đó 2 aggregated: cirrus_reservation_stat, hotel_room_type; 1 có JOIN: hotel_room_type)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | cirrus_reservation_stat | cirrus_reservation_stat | datamart | Aggregated: 10 sum() columns, GROUP BY 4 cols |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 3 | pro_room_type | pro_room_type | vp_prod_pms_room_management | |
| 4 | reservation | Reservation | vp_prod_ops_front_office | binToString(PropertyId) |
| 5 | hotel_room_type | pro_hotel + pro_room_type | vp_prod_pms_property + vp_prod_pms_room_management | INNER JOIN, aggregated: sum(number_of_room) |
| 6 | final | cirrus_reservation_stat + hotel_room_type + reservation | datamart + vp_prod_pms_property + vp_prod_ops_front_office | 2 INNER JOINs, aggregated |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| cirrus_reservation_stat | datamart | cirrus_reservation_stat |
| pro_hotel, hotel_room_type | vp_prod_pms_property | pro_hotel |
| pro_room_type, hotel_room_type | vp_prod_pms_room_management | pro_room_type |
| reservation | vp_prod_ops_front_office | Reservation |

## Main Query JOIN Operations (final CTE)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | cirrus_reservation_stat | hotel_room_type | INNER | hotel_room_type.id = cirrus_reservation_stat.property_id | YES |
| 2 | cirrus_reservation_stat | reservation | INNER | cirrus_reservation_stat.resv_name_id = reservation.confirmation_number | YES |

## Internal CTE JOINs (not counted in main query)

| # | Source Table | Target Table | Join Type | Condition |
|---|-------------|-------------|-----------|-----------|
| — | pro_hotel | pro_room_type | INNER | pro_room_type.property_id = pro_hotel.id |

## Join Patterns

- **Total Main Query JOINs:** 2
- **Internal CTE JOINs:** 1
- **INNER:** 3 (2 main + 1 internal)
- **LEFT:** 0
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2
- **Max Chain Depth:** 2 (cirrus_reservation_stat → hotel_room_type → pro_room_type)

## Special Patterns

- **All INNER JOINs:** Không có LEFT JOINs — view chỉ trả về matching records
- **Aggregated CTEs:** cirrus_reservation_stat (10 sum columns), hotel_room_type (sum number_of_room)
- **Computed columns:** occ = (stay_rooms * 100.) / total_rooms, single_occ, multi_occ, adr = 0 (hardcoded)
- **ID generation:** concat(organization_id, property_id, code, staying_date, market_code, total_rooms)
- **Multi-Database:** 4 databases (datamart, vp_prod_pms_property, vp_prod_pms_room_management, vp_prod_ops_front_office)
- **Star pattern:** cirrus_reservation_stat → {hotel_room_type, reservation}

## Validation Queries

```sql
-- JOIN 1: cirrus_reservation_stat INNER JOIN hotel_room_type (via pro_hotel + pro_room_type)
SELECT crs.property_id, h.id FROM datamart.cirrus_reservation_stat crs INNER JOIN vp_prod_pms_property.pro_hotel h ON h.id = crs.property_id LIMIT 100;

-- JOIN 2: cirrus_reservation_stat INNER JOIN reservation
SELECT crs.resv_name_id, r.ConfirmationNumber FROM datamart.cirrus_reservation_stat crs INNER JOIN vp_prod_ops_front_office.Reservation r ON crs.resv_name_id = r.ConfirmationNumber LIMIT 100;

-- Internal JOIN: pro_hotel INNER JOIN pro_room_type
SELECT h.id, rt.propertyId FROM vp_prod_pms_property.pro_hotel h INNER JOIN vp_prod_pms_room_management.pro_room_type rt ON rt.propertyId = h.id LIMIT 100;
```
