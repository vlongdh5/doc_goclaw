# View: v_folio_with_invoice

## DDL

```sql
CREATE VIEW datamart_v2.v_folio_with_invoice UUID '14840349-2122-4a69-90e2-d9866d76f485'
(
    `e_invoice_id` String,
    `invoice_no` Nullable(String),
    `invoice_date` Nullable(Date),
    `vat_serial` Nullable(String),
    `vat_template` Nullable(String),
    `search_key` Nullable(String),
    `payment_method` Nullable(String),
    `profile_name` Nullable(String),
    `company_name` Nullable(String),
    `address` Nullable(String),
    `tax_no` Nullable(String),
    `email` Nullable(String),
    `description` Nullable(String),
    `reference` Nullable(String),
    `folio_numbers` Nullable(String),
    `confirmation_numbers` Nullable(String),
    `posted_date` Nullable(Date),
    `posted_by` Nullable(String),
    `invoice_status` Nullable(String),
    `vat` Nullable(String),
    `net` Nullable(Decimal(38, 2)),
    `gross` Nullable(Decimal(19, 2)),
    `tax` Nullable(Decimal(19, 2)),
    `fee` Nullable(Decimal(19, 2)),
    `property` Nullable(String),
    `spec20_amount` Nullable(Decimal(19, 2)),
    `spec30_amount` Nullable(Decimal(19, 2)),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    e_invoice_summary AS
    (
        SELECT
            Id AS id,
            InvoiceNo AS invoice_no,
            InvoiceDate AS invoice_date,
            VatSerial AS vat_serial,
            VatTemplate AS vat_template,
            Password AS password,
            PaymentMethod AS payment_method,
            ProfileName AS profile_name,
            CompanyName AS company_name,
            Address AS address,
            TaxNo AS tax_no,
            Email AS email,
            Description AS description,
            Reference AS reference,
            FolioNumbers AS folio_numbers,
            ConfirmationNumbers AS confirmation_numbers,
            CreatedAt AS created_at,
            CreatedBy AS created_by,
            Status AS status,
            VatInfo AS vat_info,
            (NetAmount - coalesce(Spec20Amount, 0)) - coalesce(Spec30Amount, 0) AS net_amount_without_spec,
            GrossAmount AS gross_amount,
            TaxAmount AS tax_amount,
            FeeAmount AS fee_amount,
            PropertyId AS property_id,
            Spec20Amount AS spec20_amount,
            Spec30Amount AS spec30_amount
        FROM vp_prod_ops_transaction_account.EInvoiceSummary
        WHERE (Status != 'ERROR_PARAM') AND (excludeProperty(PropertyId) = 1)
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
        WHERE excludeProperty(id) = 1
    ),
    user AS
    (
        SELECT
            id,
            firstname
        FROM vp_prod_cts_customer.user
    )
SELECT
    e_invoice_summary.id AS e_invoice_id,
    e_invoice_summary.invoice_no AS invoice_no,
    toDate(e_invoice_summary.invoice_date) AS invoice_date,
    e_invoice_summary.vat_serial AS vat_serial,
    e_invoice_summary.vat_template AS vat_template,
    e_invoice_summary.password AS search_key,
    e_invoice_summary.payment_method AS payment_method,
    e_invoice_summary.profile_name AS profile_name,
    e_invoice_summary.company_name AS company_name,
    e_invoice_summary.address AS address,
    e_invoice_summary.tax_no AS tax_no,
    e_invoice_summary.email AS email,
    e_invoice_summary.description AS description,
    e_invoice_summary.reference AS reference,
    e_invoice_summary.folio_numbers AS folio_numbers,
    e_invoice_summary.confirmation_numbers AS confirmation_numbers,
    toDate(e_invoice_summary.created_at) AS posted_date,
    user.firstname AS posted_by,
    e_invoice_summary.status AS invoice_status,
    e_invoice_summary.vat_info AS vat,
    e_invoice_summary.net_amount_without_spec AS net,
    e_invoice_summary.gross_amount AS gross,
    e_invoice_summary.tax_amount AS tax,
    e_invoice_summary.fee_amount AS fee,
    pro_hotel.code AS property,
    e_invoice_summary.spec20_amount AS spec20_amount,
    e_invoice_summary.spec30_amount AS spec30_amount,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM e_invoice_summary
INNER JOIN pro_hotel ON pro_hotel.id = e_invoice_summary.property_id
LEFT JOIN user ON e_invoice_summary.created_by = user.id
LIMIT 1 BY e_invoice_summary.id
```

## Metadata

- **Engine:** View
- **Columns:** 30
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:32
