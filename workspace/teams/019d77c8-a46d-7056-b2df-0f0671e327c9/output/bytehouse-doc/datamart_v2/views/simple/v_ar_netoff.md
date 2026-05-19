# View: v_ar_netoff

## DDL

```sql
CREATE VIEW datamart_v2.v_ar_netoff UUID '3819064a-2d58-4440-ab14-9535425f2c4c'
(
    `account_number` Nullable(String),
    `account_name` Nullable(String),
    `batch_id` Nullable(String),
    `payment_note` Nullable(String),
    `batch_no` Nullable(Int32),
    `batch_date` Nullable(DateTime64(3)),
    `batch_reference_note` Nullable(String),
    `invoice_date` Nullable(Date),
    `invoice_no` Nullable(String),
    `card_number` Nullable(String),
    `confirmation_no` Nullable(String),
    `main_guest_name` Nullable(String),
    `folio_no` Nullable(String),
    `ta_rec_loc` Nullable(String),
    `transaction_number` Nullable(Int64),
    `transaction_code` Nullable(String),
    `amount` Nullable(Decimal(24, 4)),
    `property_code` Nullable(String),
    `transaction_name` Nullable(String),
    `date_created` Nullable(DateTime64(3)),
    `status` String,
    `id` String,
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    ar_invoice AS
    (
        SELECT *
        FROM vp_prod_ops_accounts_receivable.ARInvoice
        WHERE (Type IN (0, 1, 4)) AND (excludeProperty(PropertyId) = 1)
    ),
    pro_hotel AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_hotel
    ),
    accounts_receivable AS
    (
        SELECT *
        FROM vp_prod_ops_accounts_receivable.AccountsReceivable
    ),
    transaction_account AS
    (
        SELECT *
        FROM vp_prod_ops_transaction_account.TransactionAccount
    ),
    ar_invoice_2 AS
    (
        SELECT *
        FROM vp_prod_ops_accounts_receivable.ARInvoice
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

## Metadata

- **Engine:** View
- **Columns:** 25
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:28
