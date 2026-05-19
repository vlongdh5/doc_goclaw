# View: v_arrival

## DDL

```sql
CREATE VIEW datamart_v2.v_arrival UUID '6e2cec11-94f5-44a2-b870-4d800929a621'
AS WITH
    reservation AS (SELECT * FROM vp_prod_ops_front_office.Reservation WHERE Status NOT IN ('Canceled', 'Noshow') AND excludeProperty(binToString(PropertyId)) = 1),
    room AS (SELECT * FROM vp_prod_ops_front_office.Room WHERE IsDeleted = 0),
    pro_hotel AS (SELECT id AS bin_hotel_id, code, id, organizationId FROM vp_prod_pms_property.pro_hotel),
    pro_block AS (SELECT * FROM vp_prod_pms_property.pro_block),
    profiles AS (SELECT *, trimBoth(concat(coalesce(LastName, ''), ' ', coalesce(FirstName, ''))) AS full_name FROM vp_prod_ops_front_office.PmsProfile),
    reservation_room_rate AS (SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate WHERE IsDeleted = 0),
    special_request AS (SELECT ReservationId, groupConcatDistinct(Name) AS spec FROM vp_prod_ops_front_office.SpecialRequest GROUP BY 1),
    runner_pre_order_enriches AS (SELECT * FROM vp_prod_ops_inventory.RunnerPreOrderEnriches),
    runner_pre_order_raw AS (SELECT * FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails),
    inventory_items AS (SELECT * FROM vp_prod_ops_inventory.Items),
    inventory_transactions AS (SELECT * FROM vp_prod_ops_inventory.Transactions WHERE TransactionStatus = 8),
    staying AS (SELECT * FROM vp_prod_ops_front_office.Staying),
    fixed_charge AS (SELECT ReservationId, sum(coalesce(Price * Quantity, 0)) AS fix_charge_amount FROM vp_prod_ops_transaction_account.FixedCharge WHERE State = 1 GROUP BY 1)
SELECT ...
FROM reservation
INNER JOIN pro_hotel ON binToString(reservation.PropertyId) = pro_hotel.bin_hotel_id
LEFT JOIN profiles AS c ON reservation.ReservationId = c.ReservationId
LEFT JOIN staying ON staying.ProfileId = c.Id
LEFT JOIN profiles AS d1 ON (reservation.ReservationId = d1.ReservationId) AND (d1.Id = reservation.CompanyProfileId)
LEFT JOIN profiles AS d2 ON (reservation.ReservationId = d2.ReservationId) AND (d2.Id = reservation.TravelAgentProfileId)
LEFT JOIN reservation_room_rate ON reservation_room_rate.ReservationId = reservation.ReservationId
LEFT JOIN special_request ON reservation.ReservationId = special_request.ReservationId
LEFT JOIN runner_pre_order_enriches ON reservation.ConfirmationNumber = runner_pre_order_enriches.ReservationCode
LEFT JOIN runner_pre_order_raw ON runner_pre_order_enriches.TransactionId = runner_pre_order_raw.TransactionId
LEFT JOIN inventory_items ON runner_pre_order_raw.ItemId = inventory_items.Id
LEFT JOIN inventory_transactions ON runner_pre_order_raw.TransactionId = inventory_transactions.Id
LEFT JOIN fixed_charge ON fixed_charge.ReservationId = binToString(reservation.ReservationId)
LEFT JOIN room ON reservation.AssignedRoomId = room.Id
LEFT JOIN pro_block ON binToString(room.BlockId) = pro_block.id
WHERE ((room.IsPsuedo = 0) OR isNull(room.IsPsuedo)) AND (c.ProfileType IN ('MainGuest', 'AccompanyGuest'))
```

## CTE Analysis

- **CTEs:** 14

| # | CTE Name | Base Table | Database | Notes |
|---|----------|-----------|----------|-------|
| 1 | reservation | Reservation | vp_prod_ops_front_office | Filter: Status NOT IN ('Canceled','Noshow'), excludeProperty |
| 2 | room | Room | vp_prod_ops_front_office | Filter: IsDeleted = 0 |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | Alias: bin_hotel_id = id |
| 4 | pro_block | pro_block | vp_prod_pms_property | Lookup table |
| 5 | profiles | PmsProfile | vp_prod_ops_front_office | Computed: full_name |
| 6 | reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | Filter: IsDeleted = 0 |
| 7 | special_request | SpecialRequest | vp_prod_ops_front_office | Aggregated: groupConcatDistinct(Name) |
| 8 | runner_pre_order_enriches | RunnerPreOrderEnriches | vp_prod_ops_inventory | Lookup table |
| 9 | runner_pre_order_raw | RunnerPreOrderRawDetails | vp_prod_ops_inventory | Lookup table |
| 10 | inventory_items | Items | vp_prod_ops_inventory | Lookup table |
| 11 | inventory_transactions | Transactions | vp_prod_ops_inventory | Filter: TransactionStatus = 8 |
| 12 | staying | Staying | vp_prod_ops_front_office | Lookup table |
| 13 | fixed_charge | FixedCharge | vp_prod_ops_transaction_account | Aggregated: sum(Price*Quantity) GROUP BY ReservationId |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation | vp_prod_ops_front_office | Reservation |
| room | vp_prod_ops_front_office | Room |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| pro_block | vp_prod_pms_property | pro_block |
| profiles (c, d1, d2) | vp_prod_ops_front_office | PmsProfile |
| reservation_room_rate | vp_prod_ops_front_office | ReservationRoomRate |
| special_request | vp_prod_ops_front_office | SpecialRequest |
| runner_pre_order_enriches | vp_prod_ops_inventory | RunnerPreOrderEnriches |
| runner_pre_order_raw | vp_prod_ops_inventory | RunnerPreOrderRawDetails |
| inventory_items | vp_prod_ops_inventory | Items |
| inventory_transactions | vp_prod_ops_inventory | Transactions |
| staying | vp_prod_ops_front_office | Staying |
| fixed_charge | vp_prod_ops_transaction_account | FixedCharge |

## JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Reservation | pro_hotel | INNER | binToString(reservation.PropertyId) = pro_hotel.bin_hotel_id | YES |
| 2 | Reservation | PmsProfile (c) | LEFT | reservation.ReservationId = c.ReservationId | NO |
| 3 | PmsProfile (c) | Staying | LEFT | staying.ProfileId = c.Id | NO |
| 4 | Reservation | PmsProfile (d1) | LEFT | reservation.ReservationId = d1.ReservationId AND d1.Id = reservation.CompanyProfileId | NO |
| 5 | Reservation | PmsProfile (d2) | LEFT | reservation.ReservationId = d2.ReservationId AND d2.Id = reservation.TravelAgentProfileId | NO |
| 6 | Reservation | ReservationRoomRate | LEFT | reservation_room_rate.ReservationId = reservation.ReservationId | NO |
| 7 | Reservation | SpecialRequest | LEFT | reservation.ReservationId = special_request.ReservationId | NO |
| 8 | Reservation | RunnerPreOrderEnriches | LEFT | reservation.ConfirmationNumber = runner_pre_order_enriches.ReservationCode | YES |
| 9 | RunnerPreOrderEnriches | RunnerPreOrderRawDetails | LEFT | runner_pre_order_enriches.TransactionId = runner_pre_order_raw.TransactionId | NO |
| 10 | RunnerPreOrderRawDetails | Items | LEFT | runner_pre_order_raw.ItemId = inventory_items.Id | NO |
| 11 | RunnerPreOrderRawDetails | Transactions | LEFT | runner_pre_order_raw.TransactionId = inventory_transactions.Id | NO |
| 12 | Reservation | FixedCharge | LEFT | fixed_charge.ReservationId = binToString(reservation.ReservationId) | YES |
| 13 | Reservation | Room | LEFT | reservation.AssignedRoomId = room.Id | NO |
| 14 | Room | pro_block | LEFT | binToString(room.BlockId) = pro_block.id | YES |

## Join Patterns

- **Total JOINs:** 14
- **INNER:** 1
- **LEFT:** 13
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 4 (JOINs 1, 8, 12, 14)
- **Max Chain Depth:** 4 (Reservation → RunnerPreOrderEnriches → RunnerPreOrderRawDetails → Items/Transactions)

## Special Patterns

- **Star Schema (primary):** Reservation là fact table, JOIN trực tiếp với 9 tables
- **Chain (inventory):** Reservation → RunnerPreOrderEnriches → RunnerPreOrderRawDetails → Items/Transactions (depth 3)
- **Chain (room):** Reservation → Room → pro_block (depth 2)
- **Chain (guest):** Reservation → PmsProfile(c) → Staying (depth 2)
- **Self-JOIN (multi-alias):** profiles CTE được dùng 3 lần (c, d1, d2) với điều kiện khác nhau
- **binToString():** 3 JOINs sử dụng binToString() để convert binary IDs (JOINs 1, 12, 14)
- **Composite Key JOINs:** JOINs 4, 5 sử dụng 2-column conditions

## WHERE Filters

- `(room.IsPsuedo = 0) OR isNull(room.IsPsuedo)` — Loại bỏ pseudo rooms
- `c.ProfileType IN ('MainGuest', 'AccompanyGuest')` — Chỉ lấy guest profiles chính

## Validation Queries

```sql
-- JOIN 1: Reservation INNER JOIN pro_hotel
SELECT * FROM vp_prod_ops_front_office.Reservation r INNER JOIN vp_prod_pms_property.pro_hotel h ON binToString(r.PropertyId) = h.id WHERE r.Status NOT IN ('Canceled', 'Noshow') LIMIT 100;

-- JOIN 2: Reservation LEFT JOIN PmsProfile (c)
SELECT * FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile c ON r.ReservationId = c.ReservationId WHERE r.Status NOT IN ('Canceled', 'Noshow') LIMIT 100;

-- JOIN 3: PmsProfile LEFT JOIN Staying
SELECT * FROM vp_prod_ops_front_office.PmsProfile c LEFT JOIN vp_prod_ops_front_office.Staying s ON s.ProfileId = c.Id LIMIT 100;

-- JOIN 4: Reservation LEFT JOIN PmsProfile (d1 - Company)
SELECT * FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile d1 ON r.ReservationId = d1.ReservationId AND d1.Id = r.CompanyProfileId WHERE r.Status NOT IN ('Canceled', 'Noshow') AND isNotNull(r.CompanyProfileId) LIMIT 100;

-- JOIN 5: Reservation LEFT JOIN PmsProfile (d2 - TravelAgent)
SELECT * FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile d2 ON r.ReservationId = d2.ReservationId AND d2.Id = r.TravelAgentProfileId WHERE r.Status NOT IN ('Canceled', 'Noshow') AND isNotNull(r.TravelAgentProfileId) LIMIT 100;

-- JOIN 6: Reservation LEFT JOIN ReservationRoomRate
SELECT * FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.ReservationRoomRate rrr ON rrr.ReservationId = r.ReservationId WHERE r.Status NOT IN ('Canceled', 'Noshow') LIMIT 100;

-- JOIN 7: Reservation LEFT JOIN SpecialRequest
SELECT * FROM vp_prod_ops_front_office.Reservation r LEFT JOIN (SELECT ReservationId, groupConcatDistinct(Name) AS spec FROM vp_prod_ops_front_office.SpecialRequest GROUP BY 1) sr ON r.ReservationId = sr.ReservationId WHERE r.Status NOT IN ('Canceled', 'Noshow') LIMIT 100;

-- JOIN 8: Reservation LEFT JOIN RunnerPreOrderEnriches
SELECT * FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_inventory.RunnerPreOrderEnriches rpe ON r.ConfirmationNumber = rpe.ReservationCode WHERE r.Status NOT IN ('Canceled', 'Noshow') LIMIT 100;

-- JOIN 9: RunnerPreOrderEnriches LEFT JOIN RunnerPreOrderRawDetails
SELECT * FROM vp_prod_ops_inventory.RunnerPreOrderEnriches rpe LEFT JOIN vp_prod_ops_inventory.RunnerPreOrderRawDetails rpr ON rpe.TransactionId = rpr.TransactionId LIMIT 100;

-- JOIN 10: RunnerPreOrderRawDetails LEFT JOIN Items
SELECT * FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails rpr LEFT JOIN vp_prod_ops_inventory.Items ii ON rpr.ItemId = ii.Id LIMIT 100;

-- JOIN 11: RunnerPreOrderRawDetails LEFT JOIN Transactions
SELECT * FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails rpr LEFT JOIN vp_prod_ops_inventory.Transactions it ON rpr.TransactionId = it.Id WHERE it.TransactionStatus = 8 LIMIT 100;

-- JOIN 12: Reservation LEFT JOIN FixedCharge
SELECT * FROM vp_prod_ops_front_office.Reservation r LEFT JOIN (SELECT ReservationId, sum(coalesce(Price * Quantity, 0)) AS fix_charge_amount FROM vp_prod_ops_transaction_account.FixedCharge WHERE State = 1 GROUP BY 1) fc ON fc.ReservationId = binToString(r.ReservationId) WHERE r.Status NOT IN ('Canceled', 'Noshow') LIMIT 100;

-- JOIN 13: Reservation LEFT JOIN Room
SELECT * FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.Room rm ON r.AssignedRoomId = rm.Id WHERE r.Status NOT IN ('Canceled', 'Noshow') LIMIT 100;

-- JOIN 14: Room LEFT JOIN pro_block
SELECT * FROM vp_prod_ops_front_office.Room rm LEFT JOIN vp_prod_pms_property.pro_block pb ON binToString(rm.BlockId) = pb.id WHERE rm.IsDeleted = 0 LIMIT 100;
```
