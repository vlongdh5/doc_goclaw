# View: v_trx_with_invoice

## DDL

```sql
CREATE VIEW datamart_v2.v_trx_with_invoice UUID 'd2c52460-eb76-49a6-8c74-4af02de1dd99'
AS WITH
    post_transaction AS (SELECT ... FROM vp_prod_ops_transaction_account.PostTransaction WHERE ...),
    gross_info AS (SELECT post_id, tax_percentage FROM vp_prod_ops_transaction_account.post_transaction_gross_info WHERE post_id IN (SELECT parent_id FROM post_transaction WHERE isNotNull(parent_id))),
    folio AS (SELECT ... FROM vp_prod_ops_transaction_account.Folio WHERE Id IN (SELECT folio_id FROM post_transaction)),
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE ConfirmationNumber IN (SELECT confirmation_number FROM post_transaction WHERE isNotNull(confirmation_number))),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE id IN (SELECT property_id FROM post_transaction)),
    check_in AS (SELECT ... FROM vp_prod_ops_front_office.CheckIn WHERE ReservationId IN (SELECT reservation_id FROM reservation WHERE isNotNull(reservation_id))),
    einvoice_transaction_party AS (SELECT DISTINCT EInvoiceSummaryId, PostTransactionId FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty WHERE PostTransactionId IN (SELECT id FROM post_transaction)),
    einvoice_summary AS (SELECT ... FROM vp_prod_ops_transaction_account.EInvoiceSummary WHERE Id IN (SELECT e_invoice_summary_id FROM einvoice_transaction_party) AND Status NOT IN ('REPLACE_SUCCESS', 'CANCEL_SUCCESS')),
    einvoice AS (SELECT ... FROM einvoice_transaction_party INNER JOIN einvoice_summary ON einvoice_transaction_party.e_invoice_summary_id = einvoice_summary.id)
SELECT ...
FROM post_transaction
LEFT JOIN gross_info ON post_transaction.parent_id = gross_info.post_id
LEFT JOIN folio ON post_transaction.folio_id = folio.id
LEFT JOIN reservation ON post_transaction.confirmation_number = reservation.confirmation_number
LEFT JOIN pro_hotel ON post_transaction.property_id = pro_hotel.id
LEFT JOIN check_in ON (check_in.reservation_id = reservation.reservation_id) AND isNotNull(check_in.actual_checkout_date)
LEFT JOIN einvoice ON post_transaction.id = einvoice.post_transaction_id
```

## CTE Analysis

- **CTEs:** 9 (trong đó 1 có INNER JOIN: einvoice)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | post_transaction | PostTransaction | vp_prod_ops_transaction_account | Filter: nhiều điều kiện (State=1, Amount!=0, CategoryType='SERVICE', excludeProperty, date) |
| 2 | gross_info | post_transaction_gross_info | vp_prod_ops_transaction_account | Subquery filter: post_id IN parent_id |
| 3 | folio | Folio | vp_prod_ops_transaction_account | Subquery filter: Id IN folio_id |
| 4 | reservation | Reservation | vp_prod_ops_front_office | Subquery filter: ConfirmationNumber IN confirmation_number |
| 5 | pro_hotel | pro_hotel | vp_prod_pms_property | Subquery filter: id IN property_id |
| 6 | check_in | CheckIn | vp_prod_ops_front_office | Subquery filter: ReservationId IN reservation.reservation_id |
| 7 | einvoice_transaction_party | EInvoiceTransactionParty | vp_prod_ops_transaction_account | Subquery filter: PostTransactionId IN post_transaction.id |
| 8 | einvoice_summary | EInvoiceSummary | vp_prod_ops_transaction_account | Subquery filter: Id IN einvoice_transaction_party, Status NOT IN ('REPLACE_SUCCESS', 'CANCEL_SUCCESS') |
| 9 | einvoice | einvoice_transaction_party + einvoice_summary | vp_prod_ops_transaction_account | INNER JOIN giữa 2 CTEs |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| post_transaction | vp_prod_ops_transaction_account | PostTransaction |
| gross_info | vp_prod_ops_transaction_account | post_transaction_gross_info |
| folio | vp_prod_ops_transaction_account | Folio |
| reservation | vp_prod_ops_front_office | Reservation |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| check_in | vp_prod_ops_front_office | CheckIn |
| einvoice | vp_prod_ops_transaction_account | EInvoiceTransactionParty, EInvoiceSummary |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | post_transaction | gross_info | LEFT | post_transaction.parent_id = gross_info.post_id | NO |
| 2 | post_transaction | folio | LEFT | post_transaction.folio_id = folio.id | NO |
| 3 | post_transaction | reservation | LEFT | post_transaction.confirmation_number = reservation.confirmation_number | YES |
| 4 | post_transaction | pro_hotel | LEFT | post_transaction.property_id = pro_hotel.id | YES |
| 5 | check_in | reservation | LEFT | check_in.reservation_id = reservation.reservation_id AND isNotNull(check_in.actual_checkout_date) | YES |
| 6 | post_transaction | einvoice | LEFT | post_transaction.id = einvoice.post_transaction_id | NO |

## Join Patterns

- **Total Main Query JOINs:** 6
- **INNER:** 0
- **LEFT:** 6
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 3, 4, 5)
- **Max Chain Depth:** 3 (post_transaction → reservation → check_in; post_transaction → einvoice)

## Special Patterns

- **CTE INNER JOIN:** einvoice CTE có INNER JOIN giữa einvoice_transaction_party và einvoice_summary
- **Subquery-filtered CTEs:** 7/9 CTEs sử dụng subquery IN (...) để filter dữ liệu
- **Composite Key + NOT NULL:** JOIN 5 có 2 conditions (reservation_id match + isNotNull check)
- **Multi-Database:** 4 databases involved
- **All LEFT JOINs:** Không có INNER JOINs trong main query
- **Chain pattern:** post_transaction → reservation → check_in

## Validation Queries

```sql
-- JOIN 1: post_transaction LEFT JOIN gross_info
SELECT pt.ParentId, gi.post_id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.post_transaction_gross_info gi ON pt.ParentId = gi.post_id WHERE pt.TransactionAccountCode != '9983' AND bitAnd(pt.IncludeExclude, 1) = 1 AND pt.CategoryType = 'SERVICE' AND pt.CategoryCode != 'PAIDOUT' AND pt.PostingSource NOT IN ('VINID', 'VINPEARL_CLUB') AND pt.State = 1 AND pt.Amount != 0 AND excludeProperty(pt.PropertyId) = 1 AND pt.BusinessDate >= getPreviousYear(today()) AND isNotNull(pt.ParentId) LIMIT 100;

-- JOIN 2: post_transaction LEFT JOIN folio
SELECT pt.FolioId, f.Id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.Folio f ON pt.FolioId = f.Id WHERE pt.TransactionAccountCode != '9983' AND bitAnd(pt.IncludeExclude, 1) = 1 AND pt.CategoryType = 'SERVICE' AND pt.State = 1 AND pt.Amount != 0 AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 3: post_transaction LEFT JOIN reservation
SELECT pt.ConfirmationNumber, r.ConfirmationNumber FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_front_office.Reservation r ON pt.ConfirmationNumber = r.ConfirmationNumber WHERE pt.TransactionAccountCode != '9983' AND pt.State = 1 AND pt.Amount != 0 AND excludeProperty(pt.PropertyId) = 1 AND isNotNull(pt.ConfirmationNumber) LIMIT 100;

-- JOIN 4: post_transaction LEFT JOIN pro_hotel
SELECT pt.PropertyId, h.id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_pms_property.pro_hotel h ON pt.PropertyId = h.id WHERE pt.TransactionAccountCode != '9983' AND pt.State = 1 AND pt.Amount != 0 AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 5: check_in LEFT JOIN reservation (composite + not null)
SELECT ci.ReservationId, r.ReservationId FROM vp_prod_ops_front_office.CheckIn ci LEFT JOIN vp_prod_ops_front_office.Reservation r ON ci.ReservationId = r.ReservationId WHERE excludeProperty(binToString(ci.PropertyId)) = 1 AND isNotNull(ci.ActualCheckoutDate) LIMIT 100;

-- JOIN 6: post_transaction LEFT JOIN einvoice (via EInvoiceTransactionParty)
SELECT pt.Id, eitp.PostTransactionId FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.EInvoiceTransactionParty eitp ON pt.Id = eitp.PostTransactionId WHERE pt.TransactionAccountCode != '9983' AND pt.State = 1 AND pt.Amount != 0 AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;
```
