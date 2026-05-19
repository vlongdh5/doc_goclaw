# View: v_stg__mvp_trxcode_mapping

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__mvp_trxcode_mapping UUID '92378b0e-1534-4c08-b9af-87b42a7e9114'
(
    `property_id` Nullable(String),
    `id` String,
    `code` String,
    `posting_text` Nullable(String),
    `type` Nullable(String),
    `generate_type` Nullable(String),
    `transaction_group_id` String,
    `fb_type` String,
    `outlet_code` String,
    `outlet_name` String
)
AS WITH
    transaction_account AS
    (
        SELECT
            Id AS id,
            Code AS code,
            PostingText AS posting_text,
            Type AS type,
            GenerateType AS generate_type,
            TransactionGroupId AS transaction_group_id,
            OrganizationId AS organization_id,
            PropertyId AS property_id,
            State AS state
        FROM vp_prod_ops_transaction_account.TransactionAccount
    ),
    transaction_group AS
    (
        SELECT
            Id AS id,
            Code AS code
        FROM vp_prod_ops_transaction_account.TransactionGroup
    ),
    outlet AS
    (
        SELECT
            Id AS id,
            PropertyId AS property_id,
            Code AS code,
            Name AS name
        FROM vp_prod_pms_fnb.Outlets
    ),
    category_outlet AS
    (
        SELECT
            OutletId AS outlet_id,
            TransactionId AS transaction_id,
            Organization AS organization,
            IsDelete AS is_delete
        FROM vp_prod_pms_fnb.CategoryOutlets
        WHERE 1 AND isNotNull(TransactionId) AND (Organization = 'melia-vinpearl') AND (IsDelete = 0)
    ),
    ta AS
    (
        SELECT
            PropertyId AS property_id,
            Id AS id,
            Code AS code,
            PostingText AS posting_text,
            Type AS type,
            GenerateType AS generate_type,
            TransactionGroupId AS transaction_group_id,
            multiIf((lower(PostingText) LIKE '%food%') OR (lower(PostingText) LIKE '%package%') OR (lower(PostingText) LIKE '%gala%'), 'FOOD', (lower(PostingText) LIKE '%bev%') OR (lower(PostingText) LIKE '%drink%') OR (lower(PostingText) LIKE '%cocktail pkg%'), 'BEVERAGE', 'OTHER') AS fb_type
        FROM vp_prod_ops_transaction_account.TransactionAccount
        WHERE 1 AND (OrganizationId = '206e6567-5056-452e-b791-b0da17a28441') AND (Type = 'FOOD_BEVERAGE') AND ((GenerateType != 'FEE') OR isNull(GenerateType)) AND isNotNull(PropertyId) AND (State = 1)
    ),
    outlet_mapping AS
    (
        SELECT DISTINCT
            outlet.property_id AS property_id,
            outlet.code AS code,
            outlet.name AS name,
            transaction_group.code AS gcode,
            transaction_group.id AS group_id
        FROM category_outlet
        LEFT JOIN outlet ON category_outlet.outlet_id = outlet.id
        LEFT JOIN transaction_account ON binToString_35(category_outlet.transaction_id) = transaction_account.id
        LEFT JOIN transaction_group ON transaction_account.transaction_group_id = transaction_group.id
        WHERE 1 AND (outlet.code = substring(transaction_group.code, 1, 2))
        ORDER BY
            1 ASC,
            2 ASC,
            3 ASC,
            4 ASC
    ),
    trxcode_mapping AS
    (
        SELECT
            ta.property_id,
            ta.id,
            ta.code,
            ta.posting_text,
            ta.type,
            ta.generate_type,
            ta.transaction_group_id,
            ta.fb_type,
            coalesce(outlet_mapping.code, 'XX') AS outlet_code,
            coalesce(outlet_mapping.name, 'Other') AS outlet_name
        FROM ta
        LEFT JOIN outlet_mapping ON ta.transaction_group_id = outlet_mapping.group_id
    )
SELECT
    property_id,
    id,
    code,
    posting_text,
    type,
    generate_type,
    transaction_group_id,
    fb_type,
    outlet_code,
    outlet_name
FROM trxcode_mapping
```

## Metadata

- **Engine:** View
- **Columns:** 10
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:48
