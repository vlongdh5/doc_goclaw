# View: v_folio_without_invoice

## DDL

```sql
CREATE VIEW datamart_v2.v_folio_without_invoice UUID '7ffff454-59b6-4bec-bbf3-f414a2b297f6'
AS WITH
    post_transaction AS (SELECT ... FROM vp_prod_ops_transaction_account.PostTransaction WHERE TransactionAccountCode != '9983' AND BusinessDate >= getPreviousYear(today()) AND excludeProperty(PropertyId) = 1),
    folio AS (SELECT ... FROM vp_prod_ops_transaction_account.Folio),
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile),
    check_in AS (SELECT ... FROM vp_prod_ops_front_office.CheckIn),
    staging_tmp AS (SELECT ... FROM post_transaction LEFT JOIN folio ... LEFT JOIN reservation ... LEFT JOIN pro_hotel ... LEFT JOIN pms_profile ... LEFT JOIN check_in ... WHERE ... GROUP BY ... HAVING ...),
    staging AS (SELECT ... FROM staging_tmp)
SELECT ... FROM staging
```

## CTE Analysis

- **CTEs:** 8

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | post_transaction | PostTransaction | vp_prod_ops_transaction_account | Filter: TransactionAccountCode != '9983', BusinessDate >= getPreviousYear |
| 2 | folio | Folio | vp_prod_ops_transaction_account | Computed: profile_full_name (getFullName) |
| 3 | reservation | Reservation | vp_prod_ops_front_office | |
| 4 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 5 | pms_profile | PmsProfile | vp_prod_ops_front_office | |
| 6 | check_in | CheckIn | vp_prod_ops_front_office | Computed: checkout_date (multiIf) |
| 7 | staging_tmp | post_transaction + folio + reservation + pro_hotel + pms_profile + check_in | Multiple | 5 LEFT JOINs, aggregated, MD5 hash id |
| 8 | staging | staging_tmp | - | Computed: vat, ttdb, gross_amount |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| post_transaction | vp_prod_ops_transaction_account | PostTransaction |
| folio | vp_prod_ops_transaction_account | Folio |
| reservation | vp_prod_ops_front_office | Reservation |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| pms_profile | vp_prod_ops_front_office | PmsProfile |
| check_in | vp_prod_ops_front_office | CheckIn |

## staging_tmp CTE JOIN Operations (5 JOINs)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | post_transaction | folio | LEFT | post_transaction.folio_id = folio.id | NO |
| 2 | post_transaction | reservation | LEFT | post_transaction.confirmation_number = reservation.confirmation_number | YES |
| 3 | post_transaction | pro_hotel | LEFT | post_transaction.property_id = pro_hotel.id | YES |
| 4 | reservation | pms_profile | LEFT | reservation.main_guest_profile_id = pms_profile.id | NO |
| 5 | reservation | check_in | LEFT | check_in.reservation_id = reservation.reservation_id | NO |

## Join Patterns

- **Total JOINs:** 5 (all in staging_tmp CTE)
- **INNER:** 0
- **LEFT:** 5
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 2, 3)
- **Max Chain Depth:** 2 (post_transaction → reservation → pms_profile/check_in)

## Special Patterns

- **Aggregated CTE:** staging_tmp với GROUP BY 15 columns + HAVING clause
- **Computed Columns:** id (MD5 hash of 17 concatenated fields), vat (multiIf), ttdb (multiIf), gross_amount (sum formula)
- **Complex Aggregation:** net_amount, service_charge, tax, tax_ttdb với multiIf conditions
- **Filter Chain:** bitAnd(include_exclude, 1) = 1, category_type = 'SERVICE', category_code != 'PAIDOUT', posting_source NOT IN ('VINID', 'VINPEARL_CL'), state = 1, e_invoice_status IS NULL OR 0
- **Multi-Database:** 3 databases (vp_prod_ops_transaction_account, vp_prod_ops_front_office, vp_prod_pms_property)
- **Chain Pattern:** post_transaction → folio, reservation, pro_hotel; reservation → pms_profile, check_in

## Validation Queries

```sql
-- JOIN 1: post_transaction LEFT JOIN folio
SELECT pt.FolioId, f.Id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.Folio f ON pt.FolioId = f.Id WHERE pt.TransactionAccountCode != '9983' AND pt.BusinessDate >= getPreviousYear(today()) AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 2: post_transaction LEFT JOIN reservation
SELECT pt.ConfirmationNumber, r.ConfirmationNumber FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_front_office.Reservation r ON pt.ConfirmationNumber = r.ConfirmationNumber WHERE pt.TransactionAccountCode != '9983' AND pt.BusinessDate >= getPreviousYear(today()) AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 3: post_transaction LEFT JOIN pro_hotel
SELECT pt.PropertyId, h.id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_pms_property.pro_hotel h ON pt.PropertyId = h.id WHERE pt.TransactionAccountCode != '9983' AND pt.BusinessDate >= getPreviousYear(today()) AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 4: reservation LEFT JOIN pms_profile
SELECT r.mainGuestProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.mainGuestProfileId = p.Id LIMIT 100;

-- JOIN 5: reservation LEFT JOIN check_in
SELECT r.ReservationId, ci.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.CheckIn ci ON r.ReservationId = ci.ReservationId LIMIT 100;
```
