# View: v_folio_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_folio_detail UUID '45dfdf27-cd79-45e5-9ed8-bb8f04555541'
AS WITH
    reservation AS (SELECT * FROM vp_prod_ops_front_office.Reservation WHERE Status IN ('Checkout', 'Canceled', 'Noshow')),
    check_in AS (SELECT * FROM vp_prod_ops_front_office.CheckIn),
    reservation1 AS (SELECT ... FROM reservation LEFT JOIN check_in ON reservation.ReservationId = check_in.ReservationId WHERE gen_date >= getPreviousYear(today())),
    post_transaction AS (SELECT ... FROM vp_prod_ops_transaction_account.PostTransaction WHERE ... AND ConfirmationNumber IN (SELECT ConfirmationNumber FROM reservation1)),
    post_transaction1 AS (SELECT FolioId, sum(debit), sum(credit) FROM post_transaction GROUP BY 1),
    pro_hotel AS (SELECT * FROM vp_prod_pms_property.pro_hotel),
    folio AS (SELECT * FROM vp_prod_ops_transaction_account.Folio WHERE Balance = 0),
    profile AS (SELECT * FROM vp_prod_ops_pms_profile.Profile),
    pms_profile AS (SELECT * FROM vp_prod_ops_front_office.PmsProfile),
    folio_profile AS (SELECT ... FROM folio LEFT JOIN profile ON folio.ProfileReferenceId = profile.Id)
SELECT DISTINCT ...
FROM reservation1
LEFT JOIN post_transaction ON reservation1.ConfirmationNumber = post_transaction.ConfirmationNumber
LEFT JOIN pro_hotel ON post_transaction.PropertyId = pro_hotel.id
LEFT JOIN folio_profile ON post_transaction.FolioId = folio_profile.id
LEFT JOIN pms_profile ON reservation1.reservation_id = pms_profile.ReservationId AND reservation1.mainGuestProfileId = pms_profile.Id
LEFT JOIN post_transaction1 ON post_transaction.FolioId = post_transaction1.FolioId
```

## CTE Analysis

- **CTEs:** 10

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation | Reservation | vp_prod_ops_front_office | Filter: Status IN ('Checkout', 'Canceled', 'Noshow') |
| 2 | check_in | CheckIn | vp_prod_ops_front_office | |
| 3 | reservation1 | reservation + check_in | vp_prod_ops_front_office | LEFT JOIN, computed gen_date, filter getPreviousYear |
| 4 | post_transaction | PostTransaction | vp_prod_ops_transaction_account | Subquery IN reservation1, computed debit/credit |
| 5 | post_transaction1 | post_transaction | vp_prod_ops_transaction_account | Aggregated: sum(debit), sum(credit) GROUP BY FolioId |
| 6 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 7 | folio | Folio | vp_prod_ops_transaction_account | Filter: Balance = 0 |
| 8 | profile | Profile | vp_prod_ops_pms_profile | |
| 9 | pms_profile | PmsProfile | vp_prod_ops_front_office | |
| 10 | folio_profile | folio + profile | Multiple | LEFT JOIN, computed folio_name, profile_type |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation1 | vp_prod_ops_front_office | Reservation, CheckIn |
| post_transaction | vp_prod_ops_transaction_account | PostTransaction |
| post_transaction1 | vp_prod_ops_transaction_account | PostTransaction (aggregated) |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| folio_profile | vp_prod_ops_transaction_account, vp_prod_ops_pms_profile | Folio, Profile |
| pms_profile | vp_prod_ops_front_office | PmsProfile |

## CTE-level JOINs

| # | Source CTE | Target CTE | Join Type | Condition | Cross-DB |
|---|-----------|-----------|-----------|-----------|----------|
| 1 | reservation | check_in | LEFT | reservation.ReservationId = check_in.ReservationId | NO |
| 2 | folio | profile | LEFT | folio.ProfileReferenceId = profile.Id | YES |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 3 | reservation1 | post_transaction | LEFT | reservation1.ConfirmationNumber = post_transaction.ConfirmationNumber | YES |
| 4 | post_transaction | pro_hotel | LEFT | post_transaction.PropertyId = pro_hotel.id | YES |
| 5 | post_transaction | folio_profile | LEFT | post_transaction.FolioId = folio_profile.id | NO |
| 6 | reservation1 | pms_profile | LEFT | reservation1.reservation_id = pms_profile.ReservationId AND reservation1.mainGuestProfileId = pms_profile.Id | NO |
| 7 | post_transaction | post_transaction1 | LEFT | post_transaction.FolioId = post_transaction1.FolioId | NO |

## Join Patterns

- **Total JOINs:** 7 (2 CTE-level + 5 main query)
- **INNER:** 0
- **LEFT:** 7
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 3, 4)
- **Max Chain Depth:** 3 (reservation1 → post_transaction → folio_profile/pro_hotel/post_transaction1)

## Special Patterns

- **Subquery Filter:** post_transaction CTE uses IN (SELECT ConfirmationNumber FROM reservation1)
- **Computed Columns:** gen_date (multiIf + coalesce), debit/credit (multiIf), folio_name (multiIf + concat), profile_type (multiIf), guestname (concat)
- **Aggregated CTEs:** post_transaction1 (sum debit/credit GROUP BY FolioId)
- **Self-Reference:** post_transaction and post_transaction1 from same base table
- **SELECT DISTINCT:** Main query uses DISTINCT
- **Multi-Database:** 4 databases (vp_prod_ops_front_office, vp_prod_ops_transaction_account, vp_prod_pms_property, vp_prod_ops_pms_profile)

## Validation Queries

```sql
-- JOIN 1: reservation LEFT JOIN check_in (CTE-level)
SELECT r.ReservationId, ci.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.CheckIn ci ON r.ReservationId = ci.ReservationId WHERE r.Status IN ('Checkout', 'Canceled', 'Noshow') LIMIT 100;

-- JOIN 2: folio LEFT JOIN profile (CTE-level)
SELECT f.ProfileReferenceId, p.Id FROM vp_prod_ops_transaction_account.Folio f LEFT JOIN vp_prod_ops_pms_profile.Profile p ON f.ProfileReferenceId = p.Id WHERE f.Balance = 0 LIMIT 100;

-- JOIN 3: reservation1 LEFT JOIN post_transaction
SELECT r.ConfirmationNumber, pt.ConfirmationNumber FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt ON r.ConfirmationNumber = pt.ConfirmationNumber WHERE r.Status IN ('Checkout', 'Canceled', 'Noshow') AND pt.Amount != 0 AND pt.State = 1 LIMIT 100;

-- JOIN 4: post_transaction LEFT JOIN pro_hotel
SELECT pt.PropertyId, h.id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_pms_property.pro_hotel h ON pt.PropertyId = h.id WHERE pt.Amount != 0 AND pt.State = 1 LIMIT 100;

-- JOIN 5: post_transaction LEFT JOIN folio_profile (via Folio)
SELECT pt.FolioId, f.Id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.Folio f ON pt.FolioId = f.Id WHERE pt.Amount != 0 AND pt.State = 1 AND f.Balance = 0 LIMIT 100;

-- JOIN 6: reservation1 LEFT JOIN pms_profile (2-col composite)
SELECT r.ReservationId, r.mainGuestProfileId, p.ReservationId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.ReservationId = p.ReservationId AND r.mainGuestProfileId = p.Id WHERE r.Status IN ('Checkout', 'Canceled', 'Noshow') LIMIT 100;

-- JOIN 7: post_transaction LEFT JOIN post_transaction1 (aggregated)
SELECT pt.FolioId, pt1.FolioId FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN (SELECT FolioId, sum(multiIf((CategoryType = 'SERVICE') OR (CategoryType = 'WRAPPER'), Amount, 0)) AS sum_debit, sum(multiIf(CategoryType = 'PAYMENT', Amount, 0)) AS sum_credit FROM vp_prod_ops_transaction_account.PostTransaction WHERE Amount != 0 AND State = 1 AND bitAnd(IncludeExclude, 4) = 4 GROUP BY FolioId) pt1 ON pt.FolioId = pt1.FolioId WHERE pt.Amount != 0 AND pt.State = 1 LIMIT 100;
```
