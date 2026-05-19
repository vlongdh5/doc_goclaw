# View: v_mvp_fb_statistics

## DDL

```sql
CREATE VIEW datamart_v2.v_mvp_fb_statistics UUID '7e8c859a-8d6e-4ce6-b8e3-5715b4623123'
(
    `property_id` String,
    `business_date` Nullable(Date),
    `outlet_name` Nullable(String),
    `c_all` Nullable(Int64),
    `c_ex_bf` Nullable(Int64),
    `c_ex_ln` Nullable(Int64),
    `c_ex_dn` Nullable(Int64),
    `c_ih` Nullable(Int64),
    `t_all` Nullable(UInt64),
    `t_ex_bf` Nullable(UInt64),
    `t_ex_ln` Nullable(UInt64),
    `t_ex_dn` Nullable(UInt64),
    `t_ih_bf` Nullable(UInt64),
    `t_ih_ln` Nullable(UInt64),
    `t_ih_dn` Nullable(UInt64),
    `f_total_rev` Nullable(Decimal(38, 2)),
    `f_ex_bf` Nullable(Decimal(38, 2)),
    `f_ex_ln` Nullable(Decimal(38, 2)),
    `f_ex_dn` Nullable(Decimal(38, 2)),
    `f_ih_bb` Nullable(Decimal(38, 2)),
    `f_ih_hb` Nullable(Decimal(38, 2)),
    `f_ih_fb` Nullable(Decimal(38, 2)),
    `f_ih_all` Nullable(Decimal(38, 2)),
    `f_ih_fit` Nullable(Decimal(38, 2)),
    `b_total_rev` Nullable(Decimal(38, 2)),
    `b_ex_bf` Nullable(Decimal(38, 2)),
    `b_ex_ln` Nullable(Decimal(38, 2)),
    `b_ex_dn` Nullable(Decimal(38, 2)),
    `b_ih_bb` Nullable(Decimal(38, 2)),
    `b_ih_hb` Nullable(Decimal(38, 2)),
    `b_ih_fb` Nullable(Decimal(38, 2)),
    `b_ih_all` Nullable(Decimal(38, 2)),
    `b_ih_fit` Nullable(Decimal(38, 2)),
    `other_rev` Nullable(Decimal(38, 2)),
    `fb_total_rev` Nullable(Decimal(38, 2)),
    `svc` Nullable(Decimal(38, 2)),
    `tax` Nullable(Decimal(38, 2)),
    `grand_total` Nullable(Decimal(38, 2)),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    fb_order AS
    (
        SELECT
            property_id,
            business_date,
            outlet_name,
            toString(check_no) AS check_no,
            period,
            cover,
            ticket,
            is_inhouse
        FROM datamart_v2.v_stg__mvp_fb_order
    ),
    fb_order_agg AS
    (
        SELECT
            property_id,
            business_date,
            outlet_name,
            sum(cover) AS c_all,
            sum(multiIf((is_inhouse = 0) AND (period = 'Breakfast'), cover, 0)) AS c_ex_bf,
            sum(multiIf((is_inhouse = 0) AND (period = 'Lunch'), cover, 0)) AS c_ex_ln,
            sum(multiIf((is_inhouse = 0) AND (period = 'Dinner'), cover, 0)) AS c_ex_dn,
            sum(multiIf(is_inhouse = 1, cover, 0)) AS c_ih,
            sum(ticket) AS t_all,
            sum(multiIf((is_inhouse = 0) AND (period = 'Breakfast'), ticket, 0)) AS t_ex_bf,
            sum(multiIf((is_inhouse = 0) AND (period = 'Lunch'), ticket, 0)) AS t_ex_ln,
            sum(multiIf((is_inhouse = 0) AND (period = 'Dinner'), ticket, 0)) AS t_ex_dn,
            sum(multiIf((is_inhouse = 1) AND (period = 'Breakfast'), ticket, 0)) AS t_ih_bf,
            sum(multiIf((is_inhouse = 1) AND (period = 'Lunch'), ticket, 0)) AS t_ih_ln,
            sum(multiIf((is_inhouse = 1) AND (period = 'Dinner'), ticket, 0)) AS t_ih_dn
        FROM fb_order
        GROUP BY
            1,
            2,
            3
        ORDER BY
            1 ASC,
            2 ASC,
            3 ASC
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
            Amount AS amount,
            OriginalConfirmationNumber AS original_confirmation_number,
            TransactionType AS transaction_type,
            GenerateType AS generate_type,
            PostingSource AS posting_source,
            IncludeExclude AS include_exclude,
            ParentId AS parent_id,
            State AS state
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
        LEFT JOIN fb_order ON (post_transaction.property_id = fb_order.property_id) AND (post_transaction.check_no = fb_order.check_no)
        WHERE 1 AND (bitAnd(post_transaction.include_exclude, 2) = 2) AND (post_transaction.transaction_type = 'FOOD_BEVERAGE')
    ),
    pt_net AS
    (
        SELECT
            post_transaction.property_id AS property_id,
            post_transaction.business_date AS business_date,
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
            pt_gross.period AS period,
            coalesce(pt_gross.is_inhouse, 1) AS is_inhouse,
            multiIf(reservation.rate_code LIKE '%BB%', 'BB', reservation.rate_code LIKE '%FB%', 'FB', reservation.rate_code LIKE '%HB%', 'HB', reservation.rate_code LIKE '%ALL%', 'ALL', 'Other') AS rate_type
        FROM post_transaction
        INNER JOIN pt_gross ON post_transaction.parent_id = pt_gross.id
        LEFT JOIN reservation ON post_transaction.original_confirmation_number = reservation.confirmation_number
        WHERE 1 AND (bitAnd(post_transaction.include_exclude, 1) = 1)
    ),
    pt AS
    (
        SELECT
            property_id,
            business_date,
            outlet_name,
            sum(multiIf((fb_type = 'FOOD') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS f_total_rev,
            sum(multiIf((fb_type = 'FOOD') AND (is_inhouse = 0) AND (period = 'Breakfast') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS f_ex_bf,
            sum(multiIf((fb_type = 'FOOD') AND (is_inhouse = 0) AND (period = 'Lunch') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS f_ex_ln,
            sum(multiIf((fb_type = 'FOOD') AND (is_inhouse = 0) AND (period = 'Dinner') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS f_ex_dn,
            sum(multiIf((fb_type = 'FOOD') AND (is_inhouse = 1) AND (rate_type = 'BB') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS f_ih_bb,
            sum(multiIf((fb_type = 'FOOD') AND (is_inhouse = 1) AND (rate_type = 'HB') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS f_ih_hb,
            sum(multiIf((fb_type = 'FOOD') AND (is_inhouse = 1) AND (rate_type = 'FB') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS f_ih_fb,
            sum(multiIf((fb_type = 'FOOD') AND (is_inhouse = 1) AND (rate_type = 'ALL') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS f_ih_all,
            sum(multiIf((fb_type = 'FOOD') AND (is_inhouse = 1) AND (rate_type = 'Other') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS f_ih_fit,
            sum(multiIf((fb_type = 'BEVERAGE') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS b_total_rev,
            sum(multiIf((fb_type = 'BEVERAGE') AND (is_inhouse = 0) AND (period = 'Breakfast') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS b_ex_bf,
            sum(multiIf((fb_type = 'BEVERAGE') AND (is_inhouse = 0) AND (period = 'Lunch') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS b_ex_ln,
            sum(multiIf((fb_type = 'BEVERAGE') AND (is_inhouse = 0) AND (period = 'Dinner') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS b_ex_dn,
            sum(multiIf((fb_type = 'BEVERAGE') AND (is_inhouse = 1) AND (rate_type = 'BB') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS b_ih_bb,
            sum(multiIf((fb_type = 'BEVERAGE') AND (is_inhouse = 1) AND (rate_type = 'HB') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS b_ih_hb,
            sum(multiIf((fb_type = 'BEVERAGE') AND (is_inhouse = 1) AND (rate_type = 'FB') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS b_ih_fb,
            sum(multiIf((fb_type = 'BEVERAGE') AND (is_inhouse = 1) AND (rate_type = 'ALL') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS b_ih_all,
            sum(multiIf((fb_type = 'BEVERAGE') AND (is_inhouse = 1) AND (rate_type = 'Other') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS b_ih_fit,
            sum(multiIf((fb_type = 'OTHER') AND (generate_type IN ('BASE', 'NET')), amount, 0)) AS other_rev,
            sum(multiIf(generate_type IN ('BASE', 'NET'), amount, 0)) AS fb_total_rev,
            sum(multiIf(generate_type = 'FEE', amount, 0)) AS svc,
            sum(multiIf(generate_type = 'TAX', amount, 0)) AS tax,
            sum(amount) AS grand_total
        FROM pt_net
        GROUP BY
            1,
            2,
            3
        ORDER BY
            1 ASC,
            2 ASC,
            3 ASC
    )
SELECT
    coalesce(fb_order_agg.property_id, pt.property_id) AS property_id,
    toDate(coalesce(fb_order_agg.business_date, pt.business_date)) AS business_date,
    coalesce(fb_order_agg.outlet_name, pt.outlet_name) AS outlet_name,
    fb_order_agg.c_all AS c_all,
    fb_order_agg.c_ex_bf AS c_ex_bf,
    fb_order_agg.c_ex_ln AS c_ex_ln,
    fb_order_agg.c_ex_dn AS c_ex_dn,
    fb_order_agg.c_ih AS c_ih,
    fb_order_agg.t_all AS t_all,
    fb_order_agg.t_ex_bf AS t_ex_bf,
    fb_order_agg.t_ex_ln AS t_ex_ln,
    fb_order_agg.t_ex_dn AS t_ex_dn,
    fb_order_agg.t_ih_bf AS t_ih_bf,
    fb_order_agg.t_ih_ln AS t_ih_ln,
    fb_order_agg.t_ih_dn AS t_ih_dn,
    pt.f_total_rev AS f_total_rev,
    pt.f_ex_bf AS f_ex_bf,
    pt.f_ex_ln AS f_ex_ln,
    pt.f_ex_dn AS f_ex_dn,
    pt.f_ih_bb AS f_ih_bb,
    pt.f_ih_hb AS f_ih_hb,
    pt.f_ih_fb AS f_ih_fb,
    pt.f_ih_all AS f_ih_all,
    pt.f_ih_fit AS f_ih_fit,
    pt.b_total_rev AS b_total_rev,
    pt.b_ex_bf AS b_ex_bf,
    pt.b_ex_ln AS b_ex_ln,
    pt.b_ex_dn AS b_ex_dn,
    pt.b_ih_bb AS b_ih_bb,
    pt.b_ih_hb AS b_ih_hb,
    pt.b_ih_fb AS b_ih_fb,
    pt.b_ih_all AS b_ih_all,
    pt.b_ih_fit AS b_ih_fit,
    pt.other_rev AS other_rev,
    pt.fb_total_rev AS fb_total_rev,
    pt.svc AS svc,
    pt.tax AS tax,
    pt.grand_total AS grand_total,
    now('Asia/Bangkok') AS processing_time
FROM pt
LEFT JOIN fb_order_agg ON (pt.property_id = fb_order_agg.property_id) AND (pt.business_date = fb_order_agg.business_date) AND (pt.outlet_name = fb_order_agg.outlet_name)
ORDER BY
    1 ASC,
    2 ASC,
    3 ASC
```

## Metadata

- **Engine:** View
- **Columns:** 39
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:42
