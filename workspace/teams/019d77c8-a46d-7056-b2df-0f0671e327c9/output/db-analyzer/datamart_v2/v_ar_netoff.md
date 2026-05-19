# View: v_ar_netoff

## DDL

```sql
CREATE VIEW datamart_v2.v_ar_netoff UUID '3819064a-2d58-4440-ab14-9535425f2c4c'
AS WITH
    ar_invoice AS
    (
        SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice
        WHERE (Type IN (0, 1, 4)) AND (excludeProperty(PropertyId) = 1)
    ),
    pro_hotel AS
    (
        SELECT * FROM vp_prod_pms_property.pro_hotel
    ),
    accounts_receivable AS
    (
        SELECT * FROM vp_prod_ops_accounts_receivable.AccountsReceivable
    ),
    transaction_account AS
    (
        SELECT * FROM vp_prod_ops_transaction_account.TransactionAccount
    ),
    ar_invoice_2 AS
    (
        SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice
        WHERE (Type = 2) AND (excludeProperty(PropertyId) = 1)
    )
SELECT
    accounts_receivable.AccountNumber AS account_number,
    accounts_receivable.AccountName AS account_name,
    ar_invoice.BatchId AS batch_id,
    ar_invoice.PaymentNote AS payment_note,
    ar_invoice.BatchNo AS batch_no,
    ar_invoice_2.DateCreated AS batch_date,
    ar_invoice.BatchReferenceNote AS batch_reference_note,
    DATE(ar_invoice.InvoiceDate) AS invoice_date,
    ar_invoice.InvoiceNo AS invoice_no,
    ar_invoice.CardNumber AS card_number,
    ar_invoice.ConfirmationNo AS confirmation_no,
    ar_invoice.GuestName AS main_guest_name,
    ar_invoice.FolioNo AS folio_no,
    ar_invoice.TARecLoc AS ta_rec_loc,
    ar_invoice.ARInvoiceNo AS transaction_number,
    ar_invoice.TransactionCode AS transaction_code,
    ar_invoice.Amount AS amount,
    pro_hotel.code AS property_code,
    transaction_account.PostingText AS transaction_name,
    ar_invoice.DateCreated AS date_created,
    multiIf(ar_invoice.Status = 0, 'Un-Batched', 'Batched') AS status,
    ar_invoice.Id AS id,
    pro_hotel.id AS property_id,
    ar_invoice.OrganizationId AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM ar_invoice
LEFT JOIN pro_hotel ON ar_invoice.PropertyId = pro_hotel.id
LEFT JOIN accounts_receivable ON ar_invoice.ARId = accounts_receivable.Id
LEFT JOIN transaction_account ON (ar_invoice.TransactionCode = transaction_account.Code) AND (ar_invoice.PropertyId = transaction_account.PropertyId)
LEFT JOIN ar_invoice_2 ON ar_invoice.BatchId = ar_invoice_2.Id
WHERE ar_invoice.Type IN (0, 1, 4)
```

## CTE Analysis

- **CTEs:** 5

| CTE Name | Source | Base Table | Notes |
|----------|--------|------------|-------|
| ar_invoice | `vp_prod_ops_accounts_receivable.ARInvoice` | `vp_prod_ops_accounts_receivable.ARInvoice` | Filter: Type IN (0, 1, 4), excludeProperty(PropertyId) = 1 |
| pro_hotel | `vp_prod_pms_property.pro_hotel` | `vp_prod_pms_property.pro_hotel` | Lookup table — no filter |
| accounts_receivable | `vp_prod_ops_accounts_receivable.AccountsReceivable` | `vp_prod_ops_accounts_receivable.AccountsReceivable` | Lookup table — no filter |
| transaction_account | `vp_prod_ops_transaction_account.TransactionAccount` | `vp_prod_ops_transaction_account.TransactionAccount` | Lookup table — no filter |
| ar_invoice_2 | `vp_prod_ops_accounts_receivable.ARInvoice` | `vp_prod_ops_accounts_receivable.ARInvoice` | Filter: Type = 2, excludeProperty(PropertyId) = 1 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| ar_invoice | vp_prod_ops_accounts_receivable | ARInvoice |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| accounts_receivable | vp_prod_ops_accounts_receivable | AccountsReceivable |
| transaction_account | vp_prod_ops_transaction_account | TransactionAccount |
| ar_invoice_2 | vp_prod_ops_accounts_receivable | ARInvoice (same table as ar_invoice, different filter) |

## JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | ARInvoice (ar_invoice) | pro_hotel | LEFT | ar_invoice.PropertyId = pro_hotel.id | YES |
| 2 | ARInvoice (ar_invoice) | AccountsReceivable | LEFT | ar_invoice.ARId = accounts_receivable.Id | NO |
| 3 | ARInvoice (ar_invoice) | TransactionAccount | LEFT | ar_invoice.TransactionCode = transaction_account.Code AND ar_invoice.PropertyId = transaction_account.PropertyId | YES |
| 4 | ARInvoice (ar_invoice) | ARInvoice (ar_invoice_2) | LEFT | ar_invoice.BatchId = ar_invoice_2.Id | NO |

## Join Patterns

- **Total JOINs:** 4
- **INNER:** 0
- **LEFT:** 4
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOIN 1: vp_prod_ops_accounts_receivable → vp_prod_pms_property; JOIN 3: vp_prod_ops_accounts_receivable → vp_prod_ops_transaction_account)
- **Max Chain Depth:** 1 (star schema — tất cả JOINs từ ar_invoice)

## Special Patterns

- **Self-JOIN (filtered):** JOIN 4 là self-join trên cùng bảng `ARInvoice` — ar_invoice (Type IN 0,1,4) JOIN ar_invoice_2 (Type = 2) qua BatchId = Id. Dùng để lấy batch_date từ record Type=2
- **Composite Key JOIN:** JOIN 3 sử dụng 2-column condition (TransactionCode + PropertyId)
- **Star Schema:** ARInvoice là fact table, các bảng còn lại là dimension/lookup tables

## Column Mapping

| View Column | Source Expression |
|-------------|------------------|
| account_number | accounts_receivable.AccountNumber |
| account_name | accounts_receivable.AccountName |
| batch_id | ar_invoice.BatchId |
| payment_note | ar_invoice.PaymentNote |
| batch_no | ar_invoice.BatchNo |
| batch_date | ar_invoice_2.DateCreated |
| batch_reference_note | ar_invoice.BatchReferenceNote |
| invoice_date | DATE(ar_invoice.InvoiceDate) |
| invoice_no | ar_invoice.InvoiceNo |
| card_number | ar_invoice.CardNumber |
| confirmation_no | ar_invoice.ConfirmationNo |
| main_guest_name | ar_invoice.GuestName |
| folio_no | ar_invoice.FolioNo |
| ta_rec_loc | ar_invoice.TARecLoc |
| transaction_number | ar_invoice.ARInvoiceNo |
| transaction_code | ar_invoice.TransactionCode |
| amount | ar_invoice.Amount |
| property_code | pro_hotel.code |
| transaction_name | transaction_account.PostingText |
| date_created | ar_invoice.DateCreated |
| status | multiIf(ar_invoice.Status = 0, 'Un-Batched', 'Batched') |
| id | ar_invoice.Id |
| property_id | pro_hotel.id |
| organization_id | ar_invoice.OrganizationId |
| processing_time | now('Asia/Bangkok') |

## Validation Queries

```sql
-- JOIN 1: ar_invoice LEFT JOIN pro_hotel
SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice ai LEFT JOIN vp_prod_pms_property.pro_hotel h ON ai.PropertyId = h.id WHERE ai.Type IN (0, 1, 4) AND ai.excludeProperty(ai.PropertyId) = 1 LIMIT 100;

-- JOIN 2: ar_invoice LEFT JOIN accounts_receivable
SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice ai LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable ar ON ai.ARId = ar.Id WHERE ai.Type IN (0, 1, 4) LIMIT 100;

-- JOIN 3: ar_invoice LEFT JOIN transaction_account (composite key)
SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice ai LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount ta ON ai.TransactionCode = ta.Code AND ai.PropertyId = ta.PropertyId WHERE ai.Type IN (0, 1, 4) LIMIT 100;

-- JOIN 4: ar_invoice LEFT JOIN ar_invoice_2 (self-join)
SELECT ai.Id, ai.BatchId, ai2.DateCreated FROM vp_prod_ops_accounts_receivable.ARInvoice ai LEFT JOIN vp_prod_ops_accounts_receivable.ARInvoice ai2 ON ai.BatchId = ai2.Id WHERE ai.Type IN (0, 1, 4) AND ai2.Type = 2 LIMIT 100;
```
