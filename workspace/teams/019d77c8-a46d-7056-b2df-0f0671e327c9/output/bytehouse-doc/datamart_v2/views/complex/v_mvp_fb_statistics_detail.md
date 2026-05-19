# View: v_mvp_fb_statistics_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_mvp_fb_statistics_detail UUID 'e12819c4-a535-403a-8c84-7df0ea1e5a35'
(
    `property_id` String,
    `business_date` Nullable(Date),
    `id` String,
    `transaction_account_id` Nullable(String),
    `transaction_account_code` String,
    `amount` Nullable(Decimal(17, 2)),
    `original_confirmation_number` Nullable(String),
    `transaction_type` Nullable(String),
    `generate_type` Nullable(String),
    `posting_source` Nullable(String),
    `fb_type` Nullable(String),
    `outlet_code` Nullable(String),
    `outlet_name` Nullable(String),
    `check_no` Nullable(String),
    `cover` Nullable(Int32),
    `ticket` Nullable(UInt8),
    `period` Nullable(String),
    `is_inhouse` UInt8,
    `rate_code` Nullable(String),
    `rate_type` String,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    fb_order AS
    (
        SELECT
            property_id,
            business_date,
            toString(check_no) AS check_no,
            period,
            cover,
            ticket,
            is_inhouse
        FROM datamart_v2.v_stg__mvp_fb_order
    ),
    trxcode_mapping AS
    (
        SELECT
            id,
            fb_type,
            outlet_code,
            outlet_name
        FROM datamart_v2.v_stg__mvp_trxcode_mapping
    ),
    reservation AS
    (
        SELECT
            ConfirmationNumber AS confirmation_number,
            RateCode AS rate_code
        FROM vp_prod_ops_front_office.Reservation
    ),
    post_transaction AS
    (
        SELECT
            Id AS id,
            PropertyId AS property_id,
            BusinessDate AS business_date,
            TransactionAccountId AS transaction_account_id,
            TransactionAccountCode AS transaction_account_code,
            CheckNo AS check_no,
            IncludeExclude AS include_exclude,
            TransactionType AS transaction_type,
            ParentId AS parent_id,
            Amount AS amount,
            OriginalConfirmationNumber AS original_confirmation_number,
            GenerateType AS generate_type,
            PostingSource AS posting_source
        FROM vp_prod_ops_transaction_account.PostTransaction
        WHERE 1 AND (OrganizationId = '206e6567-5056-452e-b791-b0da17a28441') AND ((BusinessDate >= (today() - 35)) AND (BusinessDate <= today())) AND (State = 1) AND (Amount != 0)
    ),
    pt_gross AS
    (
        SELECT
            post_transaction.id AS id,
            post_transaction.transaction_account_id AS transaction_account_id,
            post_transaction.transaction_account_code AS transaction_account_code,
            post_transaction.check_no AS check_no,
            trxcode_mapping.fb_type AS fb_type,
            trxcode_mapping.outlet_code AS outlet_code,
            trxcode_mapping.outlet_name AS outlet_name,
            fb_order.period AS period,
            fb_order.cover AS cover,
            fb_order.ticket AS ticket,
            fb_order.is_inhouse AS is_inhouse
        FROM post_transaction
        LEFT JOIN trxcode_mapping ON post_transaction.transaction_account_id = trxcode_mapping.id
        LEFT JOIN fb_order ON (post_transaction.property_id = fb_order.property_id) AND (post_transaction.check_no = fb_order.check_no) AND (post_transaction.business_date = fb_order.business_date)
        WHERE 1 AND (bitAnd(post_transaction.include_exclude, 2) = 2) AND (post_transaction.transaction_type = 'FOOD_BEVERAGE')
    ),
    pt_net AS
    (
        SELECT
            post_transaction.property_id AS property_id,
            toDate(post_transaction.business_date) AS business_date,
            post_transaction.id AS id,
            post_transaction.transaction_account_id AS transaction_account_id,
            post_transaction.transaction_account_code AS transaction_account_code,
            post_transaction.amount AS amount,
            post_transaction.original_confirmation_number AS original_confirmation_number,
            post_transaction.transaction_type AS transaction_type,
            post_transaction.generate_type AS generate_type,
            post_transaction.posting_source AS posting_source,
            pt_gross.fb_type AS fb_type,
            pt_gross.outlet_code AS outlet_code,
            pt_gross.outlet_name AS outlet_name,
            pt_gross.check_no AS check_no,
            pt_gross.cover AS cover,
            pt_gross.ticket AS ticket,
            pt_gross.period AS period,
            reservation.rate_code AS rate_code,
            coalesce(pt_gross.is_inhouse, 1) AS is_inhouse,
            multiIf(reservation.rate_code LIKE '%BB%', 'BB', reservation.rate_code LIKE '%FB%', 'FB', reservation.rate_code LIKE '%HB%', 'HB', reservation.rate_code LIKE '%ALL%', 'ALL', 'Other') AS rate_type,
            now('Asia/Bangkok') AS processing_time
        FROM post_transaction
        INNER JOIN pt_gross ON post_transaction.parent_id = pt_gross.id
        LEFT JOIN reservation ON post_transaction.original_confirmation_number = reservation.confirmation_number
        WHERE 1 AND (bitAnd(post_transaction.include_exclude, 1) = 1)
    )
SELECT
    property_id,
    business_date,
    id,
    transaction_account_id,
    transaction_account_code,
    amount,
    original_confirmation_number,
    transaction_type,
    generate_type,
    posting_source,
    fb_type,
    outlet_code,
    outlet_name,
    check_no,
    cover,
    ticket,
    period,
    is_inhouse,
    rate_code,
    rate_type,
    processing_time
FROM pt_net
```

## Metadata

- **Engine:** View
- **Columns:** 21
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:42
