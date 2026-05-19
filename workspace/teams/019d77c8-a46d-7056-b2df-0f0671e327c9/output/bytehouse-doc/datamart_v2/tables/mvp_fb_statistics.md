# Table: mvp_fb_statistics

## DDL

```sql
CREATE TABLE datamart_v2.mvp_fb_statistics UUID '1a9f69c0-a534-498f-a839-01ff2740c3fa'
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
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 39
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:21
