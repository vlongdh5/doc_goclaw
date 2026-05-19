# View: v_journal_by_cashier_and_article_code

## DDL

```sql
CREATE VIEW datamart_v2.v_journal_by_cashier_and_article_code UUID 'd5e1072a-c137-43f5-bc21-56484454c42f'
AS WITH
    post_transaction AS (SELECT ... FROM vp_prod_ops_transaction_account.PostTransaction WHERE State = 1 AND isNotNull(ArticleCode) AND excludeProperty(PropertyId) = 1),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(id) = 1),
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE excludeProperty(binToString(PropertyId)) = 1),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(binToString(PropertyId)) = 1),
    pro_room_type AS (SELECT ... FROM vp_prod_pms_property.pro_room_type)
SELECT ...
FROM post_transaction
INNER JOIN pro_hotel ON post_transaction.property_id = pro_hotel.id
LEFT JOIN reservation ON post_transaction.original_confirmation_number = reservation.confirmation_number
LEFT JOIN pms_profile ON reservation.main_guest_profile_id = pms_profile.id
LEFT JOIN pro_room_type ON post_transaction.room_type_id = pro_room_type.id
```

## CTE Analysis

- **CTEs:** 5

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | post_transaction | PostTransaction | vp_prod_ops_transaction_account | Filter: State = 1, isNotNull(ArticleCode), excludeProperty; Computed: debit, credit (multiIf) |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty(id) = 1 |
| 3 | reservation | Reservation | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1 |
| 4 | pms_profile | PmsProfile | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1; Computed: full_name (getFullName) |
| 5 | pro_room_type | pro_room_type | vp_prod_pms_property | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| post_transaction | vp_prod_ops_transaction_account | PostTransaction |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| reservation | vp_prod_ops_front_office | Reservation |
| pms_profile | vp_prod_ops_front_office | PmsProfile |
| pro_room_type | vp_prod_pms_property | pro_room_type |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | post_transaction | pro_hotel | INNER | post_transaction.property_id = pro_hotel.id | YES |
| 2 | post_transaction | reservation | LEFT | post_transaction.original_confirmation_number = reservation.confirmation_number | YES |
| 3 | reservation | pms_profile | LEFT | reservation.main_guest_profile_id = pms_profile.id | NO |
| 4 | post_transaction | pro_room_type | LEFT | post_transaction.room_type_id = pro_room_type.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 4
- **INNER:** 1
- **LEFT:** 3
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 3 (JOINs 1, 2, 4)
- **Max Chain Depth:** 2 (post_transaction → reservation → pms_profile; post_transaction → pro_hotel, pro_room_type)

## Special Patterns

- **Chain Pattern:** post_transaction → reservation → pms_profile
- **Star Pattern:** post_transaction → pro_hotel, pro_room_type
- **Computed Columns:** debit/credit (multiIf), cashier (concat), gross_net_ind (multiIf), full_name (getFullName)
- **Filter:** State = 1, isNotNull(ArticleCode), excludeProperty() on multiple CTEs
- **Multi-Database:** 3 databases (vp_prod_ops_transaction_account, vp_prod_pms_property, vp_prod_ops_front_office)

## Validation Queries

```sql
-- JOIN 1: post_transaction INNER JOIN pro_hotel
SELECT pt.PropertyId, h.id FROM vp_prod_ops_transaction_account.PostTransaction pt INNER JOIN vp_prod_pms_property.pro_hotel h ON pt.PropertyId = h.id WHERE pt.State = 1 AND isNotNull(pt.ArticleCode) AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 2: post_transaction LEFT JOIN reservation
SELECT pt.OriginalConfirmationNumber, r.ConfirmationNumber FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_front_office.Reservation r ON pt.OriginalConfirmationNumber = r.ConfirmationNumber WHERE pt.State = 1 AND isNotNull(pt.ArticleCode) AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 3: reservation LEFT JOIN pms_profile
SELECT r.mainGuestProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.mainGuestProfileId = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 4: post_transaction LEFT JOIN pro_room_type
SELECT pt.RoomTypeId, prt.id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_pms_property.pro_room_type prt ON pt.RoomTypeId = prt.id WHERE pt.State = 1 AND isNotNull(pt.ArticleCode) AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;
```
