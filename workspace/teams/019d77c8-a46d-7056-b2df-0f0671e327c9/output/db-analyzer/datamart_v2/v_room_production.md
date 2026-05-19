# View: v_room_production

## DDL

```sql
CREATE VIEW datamart_v2.v_room_production UUID 'c4bf276c-cd8e-4021-93c2-53554bc42518'
AS WITH
    post_transaction_base AS (SELECT ... FROM vp_prod_ops_transaction_account.PostTransaction WHERE excludeProperty(PropertyId) = 1 AND BusinessDate >= toDate(getPreviousYear(today()))),
    post_transaction AS (SELECT ... FROM post_transaction_base AS pt LEFT JOIN post_transaction_base AS parent ON pt.parent_id = parent.id WHERE ...),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(id) = 1),
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE excludeProperty(binToString(PropertyId)) = 1),
    reservation_snapshot AS (SELECT ... FROM vp_prod_ops_front_office.ReservationSnapshot WHERE excludeProperty(binToString(PropertyId)) = 1),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(binToString(PropertyId)) = 1),
    folio AS (SELECT ... FROM vp_prod_ops_transaction_account.Folio WHERE excludeProperty(PropertyId) = 1),
    pro_room AS (SELECT ... FROM vp_prod_pms_property.pro_room WHERE excludeProperty(hotelId) = 1 AND isDeleted = 0),
    pro_room_type AS (SELECT ... FROM vp_prod_pms_room_management.pro_room_type WHERE excludeProperty(propertyId) = 1 AND isDeleted = 0)
SELECT ...
FROM post_transaction
LEFT JOIN pro_hotel ON post_transaction.property_id = pro_hotel.id
LEFT JOIN reservation ON post_transaction.reservation_id = binToString(reservation.reservation_id)
LEFT JOIN reservation_snapshot ON (post_transaction.reservation_id = binToString(reservation_snapshot.reservation_id)) AND (post_transaction.business_date = reservation_snapshot.biz_date_snapshot_at)
LEFT JOIN pms_profile AS main_guest_profile ON reservation.main_guest_profile_id = main_guest_profile.id
LEFT JOIN folio ON post_transaction.folio_id = folio.id
LEFT JOIN pro_room ON (post_transaction.property_id = pro_room.hotel_id) AND (post_transaction.room_number = pro_room.room_number)
LEFT JOIN pro_room_type ON pro_room.room_type_id = pro_room_type.id
LEFT JOIN pms_profile AS company_profile ON reservation.company_profile_id = company_profile.id
LEFT JOIN pms_profile AS travel_agent_profile ON reservation.travel_agent_profile_id = travel_agent_profile.id
```

## CTE Analysis

- **CTEs:** 9 (trong đó 1 có self-join: post_transaction)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | post_transaction_base | PostTransaction | vp_prod_ops_transaction_account | Filter: excludeProperty, date >= getPreviousYear |
| 2 | post_transaction | post_transaction_base (self-join) | vp_prod_ops_transaction_account | LEFT JOIN self-join (pt.parent_id = parent.id), computed net_amount, gross_amount |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty(id) = 1 |
| 4 | reservation | Reservation | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1 |
| 5 | reservation_snapshot | ReservationSnapshot | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1 |
| 6 | pms_profile | PmsProfile | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1, computed full_name |
| 7 | folio | Folio | vp_prod_ops_transaction_account | Filter: excludeProperty(PropertyId) = 1 |
| 8 | pro_room | pro_room | vp_prod_pms_property | Filter: excludeProperty(hotelId) = 1, isDeleted = 0 |
| 9 | pro_room_type | pro_room_type | vp_prod_pms_room_management | Filter: excludeProperty(propertyId) = 1, isDeleted = 0 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| post_transaction | vp_prod_ops_transaction_account | PostTransaction |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| reservation | vp_prod_ops_front_office | Reservation |
| reservation_snapshot | vp_prod_ops_front_office | ReservationSnapshot |
| pms_profile (main_guest, company, travel_agent) | vp_prod_ops_front_office | PmsProfile |
| folio | vp_prod_ops_transaction_account | Folio |
| pro_room | vp_prod_pms_property | pro_room |
| pro_room_type | vp_prod_pms_room_management | pro_room_type |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | post_transaction | pro_hotel | LEFT | post_transaction.property_id = pro_hotel.id | YES |
| 2 | post_transaction | reservation | LEFT | post_transaction.reservation_id = binToString(reservation.reservation_id) | YES |
| 3 | post_transaction | reservation_snapshot | LEFT | post_transaction.reservation_id = binToString(reservation_snapshot.reservation_id) AND post_transaction.business_date = reservation_snapshot.biz_date_snapshot_at | YES |
| 4 | reservation | pms_profile (main_guest) | LEFT | reservation.main_guest_profile_id = main_guest_profile.id | NO |
| 5 | post_transaction | folio | LEFT | post_transaction.folio_id = folio.id | NO |
| 6 | post_transaction | pro_room | LEFT | post_transaction.property_id = pro_room.hotel_id AND post_transaction.room_number = pro_room.room_number | YES |
| 7 | pro_room | pro_room_type | LEFT | pro_room.room_type_id = pro_room_type.id | YES |
| 8 | reservation | pms_profile (company) | LEFT | reservation.company_profile_id = company_profile.id | NO |
| 9 | reservation | pms_profile (travel_agent) | LEFT | reservation.travel_agent_profile_id = travel_agent_profile.id | NO |

## Join Patterns

- **Total Main Query JOINs:** 9
- **INNER:** 0
- **LEFT:** 9
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 4 (JOINs 1, 2, 3, 6, 7)
- **Max Chain Depth:** 4 (post_transaction → reservation → pms_profile; post_transaction → pro_room → pro_room_type)

## Special Patterns

- **Self-JOIN CTE:** post_transaction LEFT JOIN post_transaction_base AS parent (parent_id = id)
- **binToString():** 2 JOINs sử dụng binToString() (JOINs 2, 3)
- **Date-range JOIN:** JOIN 3 có date condition (business_date = biz_date_snapshot_at)
- **Composite Key JOIN:** JOIN 6 (2-col: property_id + room_number)
- **Self-JOIN (multi-alias):** pms_profile CTE dùng 3 lần (main_guest, company, travel_agent)
- **Computed columns in CTE:** net_amount (multiIf with negative logic), gross_amount (multiIf with FEE/TAX logic)
- **Multi-Database:** 5 databases involved
- **All LEFT JOINs:** Không có INNER JOINs — view trả về tất cả post_transaction records

## Validation Queries

```sql
-- JOIN 1: post_transaction LEFT JOIN pro_hotel
SELECT pt.PropertyId, h.id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_pms_property.pro_hotel h ON pt.PropertyId = h.id WHERE excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 2: post_transaction LEFT JOIN reservation
SELECT pt.ReservationId, r.ReservationId FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_front_office.Reservation r ON pt.ReservationId = binToString(r.ReservationId) WHERE excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 3: post_transaction LEFT JOIN reservation_snapshot (date-range composite)
SELECT pt.ReservationId, pt.BusinessDate, rs.ReservationId, rs.BizDateSnapshotAt FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_front_office.ReservationSnapshot rs ON pt.ReservationId = binToString(rs.ReservationId) AND pt.BusinessDate = rs.BizDateSnapshotAt WHERE excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 4: reservation LEFT JOIN pms_profile (main_guest)
SELECT r.mainGuestProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.mainGuestProfileId = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 5: post_transaction LEFT JOIN folio
SELECT pt.FolioId, f.Id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.Folio f ON pt.FolioId = f.Id WHERE excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 6: post_transaction LEFT JOIN pro_room (composite key)
SELECT pt.PropertyId, pt.RoomNumber, pr.hotelId, pr.roomNumber FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_pms_property.pro_room pr ON pt.PropertyId = pr.hotelId AND pt.RoomNumber = pr.roomNumber WHERE excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 7: pro_room LEFT JOIN pro_room_type
SELECT pr.roomTypeId, prt.id FROM vp_prod_pms_property.pro_room pr LEFT JOIN vp_prod_pms_room_management.pro_room_type prt ON pr.roomTypeId = prt.id WHERE excludeProperty(pr.hotelId) = 1 AND pr.isDeleted = 0 LIMIT 100;

-- JOIN 8: reservation LEFT JOIN pms_profile (company)
SELECT r.CompanyProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.CompanyProfileId = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 9: reservation LEFT JOIN pms_profile (travel_agent)
SELECT r.TravelAgentProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.TravelAgentProfileId = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;
```
