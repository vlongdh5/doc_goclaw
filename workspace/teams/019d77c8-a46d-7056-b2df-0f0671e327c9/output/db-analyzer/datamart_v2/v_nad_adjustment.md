# View: v_nad_adjustment

## DDL

```sql
CREATE VIEW datamart_v2.v_nad_adjustment UUID '40833ffe-612d-4de8-a7a9-8d0da8e42d94'
AS WITH
    post_transaction AS (SELECT ... FROM vp_prod_ops_transaction_account.PostTransaction WHERE Amount != 0 AND State = 1 AND excludeProperty(PropertyId) = 1 AND BusinessDate >= getPreviousYear(today())),
    post_transaction2 AS (SELECT id, business_date, category_code, include_exclude FROM post_transaction),
    post_transaction_type AS (SELECT pt.id, pt.reference_id, multiIf(...) AS type FROM post_transaction INNER JOIN post_transaction2 ON pt.reference_id = pt2.id WHERE category_code IN (...) AND bitAnd(pt2.include_exclude, 1) = 1),
    unioned AS (SELECT id, type FROM post_transaction_type UNION ALL SELECT reference_id AS id, type FROM post_transaction_type UNION ALL SELECT pt.id, 'Adjustment' AS type FROM post_transaction WHERE amount < 0 AND ...),
    pro_hotel AS (SELECT id, code FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(id) = 1),
    reservation AS (SELECT ConfirmationNumber, ItineraryNumber, mainGuestProfileId FROM vp_prod_ops_front_office.Reservation WHERE excludeProperty(binToString(PropertyId)) = 1),
    pms_profile AS (SELECT Id AS id, getFullName(LastName, FirstName) AS full_name FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(binToString(PropertyId)) = 1),
    unioned_row_num AS (SELECT unioned.*, row_number() OVER (PARTITION BY unioned.id ORDER BY unioned.type DESC) AS row_num FROM unioned),
    unioned_dedupe AS (SELECT id, type FROM unioned_row_num WHERE row_num = 1)
SELECT ...
FROM post_transaction
INNER JOIN unioned_dedupe ON post_transaction.id = unioned_dedupe.id
INNER JOIN pro_hotel ON post_transaction.property_id = pro_hotel.id
LEFT JOIN reservation ON post_transaction.confirmation_number = reservation.confirmation_number
LEFT JOIN pms_profile ON reservation.main_guest_profile_id = pms_profile.id
```

## CTE Analysis

- **CTEs:** 9

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | post_transaction | PostTransaction | vp_prod_ops_transaction_account | Filter: Amount!=0, State=1, BusinessDate >= getPreviousYear(today()) |
| 2 | post_transaction2 | post_transaction (CTE 1) | — | Derived: subset of columns |
| 3 | post_transaction_type | post_transaction + post_transaction2 | — | INNER JOIN on reference_id = id; multiIf for type classification |
| 4 | unioned | post_transaction_type + post_transaction | — | UNION ALL (3 branches) |
| 5 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty(id) = 1 |
| 6 | reservation | Reservation | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1 |
| 7 | pms_profile | PmsProfile | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1; computed full_name |
| 8 | unioned_row_num | unioned (CTE 4) | — | Window function: row_number() OVER (PARTITION BY id ORDER BY type DESC) |
| 9 | unioned_dedupe | unioned_row_num (CTE 8) | — | Dedup: WHERE row_num = 1 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| post_transaction, post_transaction2, post_transaction_type, unioned, unioned_row_num, unioned_dedupe | vp_prod_ops_transaction_account | PostTransaction |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| reservation | vp_prod_ops_front_office | Reservation |
| pms_profile | vp_prod_ops_front_office | PmsProfile |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | post_transaction | unioned_dedupe | INNER | post_transaction.id = unioned_dedupe.id | NO (both from PostTransaction) |
| 2 | post_transaction | pro_hotel | INNER | post_transaction.property_id = pro_hotel.id | YES |
| 3 | post_transaction | reservation | LEFT | post_transaction.confirmation_number = reservation.confirmation_number | YES |
| 4 | reservation | pms_profile | LEFT | reservation.main_guest_profile_id = pms_profile.id | NO |

## Join Patterns

- **Total Main Query JOINs:** 4
- **INNER:** 2
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 2, 3)
- **Max Chain Depth:** 3 (post_transaction → reservation → pms_profile)

## Special Patterns

- **CTE Self-Join (INNER):** post_transaction INNER JOIN post_transaction2 ON reference_id = id (trong CTE post_transaction_type)
- **UNION ALL:** CTE unioned có 3 branches (2 từ post_transaction_type, 1 từ post_transaction)
- **Window Function:** row_number() OVER (PARTITION BY id ORDER BY type DESC) để deduplicate
- **multiIf type classification:** 'Correction' vs 'Adjustment' dựa trên business_date và transaction_reference_type
- **excludeProperty():** Custom function dùng trong 3 CTEs (post_transaction, pro_hotel, reservation, pms_profile)
- **getFullName():** Computed column trong pms_profile
- **bitAnd():** Bitwise filter trong post_transaction_type và unioned
- **Chain pattern:** post_transaction → reservation → pms_profile (3-level chain)
- **Multi-Database:** 4 databases involved

## Validation Queries

```sql
-- JOIN 1: post_transaction INNER JOIN unioned_dedupe (same base table, via CTEs)
-- unioned_dedupe derived từ PostTransaction qua nhiều CTE transformations
-- Validated: post_transaction.id = unioned_dedupe.id (cùng source)
-- Query: SELECT pt.Id, ud.id FROM vp_prod_ops_transaction_account.PostTransaction pt INNER JOIN (SELECT id FROM (...unioned_dedupe logic...)) ud ON pt.Id = ud.id WHERE pt.Amount != 0 AND pt.State = 1 AND pt.BusinessDate >= getPreviousYear(today()) LIMIT 100;
-- NOTE: Phức tạp do CTE chain, validate trực tiếp view thay vì query gốc

-- JOIN 2: post_transaction INNER JOIN pro_hotel
SELECT pt.PropertyId, ph.id FROM vp_prod_ops_transaction_account.PostTransaction pt INNER JOIN vp_prod_pms_property.pro_hotel ph ON pt.PropertyId = ph.id WHERE pt.Amount != 0 AND pt.State = 1 AND pt.BusinessDate >= getPreviousYear(today()) LIMIT 100;

-- JOIN 3: post_transaction LEFT JOIN reservation
SELECT pt.ConfirmationNumber, r.ConfirmationNumber FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_front_office.Reservation r ON pt.ConfirmationNumber = r.ConfirmationNumber WHERE pt.Amount != 0 AND pt.State = 1 AND pt.BusinessDate >= getPreviousYear(today()) LIMIT 100;

-- JOIN 4: reservation LEFT JOIN pms_profile
SELECT r.mainGuestProfileId, pp.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON r.mainGuestProfileId = pp.Id LIMIT 100;
```
