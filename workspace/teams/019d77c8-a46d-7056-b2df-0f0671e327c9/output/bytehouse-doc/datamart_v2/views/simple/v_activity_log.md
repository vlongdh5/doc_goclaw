# View: v_activity_log

## DDL

```sql
CREATE VIEW datamart_v2.v_activity_log UUID '9baf8313-02ad-4413-8030-28de2ba0e6aa'
(
    `log_date` Date,
    `created_at` DateTime64(3),
    `description` Nullable(String),
    `activity_group_code` Nullable(String),
    `activity_group_name` Nullable(String),
    `activity_type_code` Nullable(String),
    `activity_type_name` Nullable(String),
    `id` String,
    `full_name` Nullable(String),
    `execution_time` Int64,
    `activity_group_id` Int32,
    `activity_type_id` Int32,
    `modified_at` Nullable(DateTime64(3)),
    `created_by` Nullable(String),
    `modified_by` Nullable(String),
    `confirmation_no` Nullable(String),
    `room_number` Nullable(String),
    `email` Nullable(String),
    `category` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    activity_log AS
    (
        SELECT
            id,
            full_name,
            execution_time,
            activity_group_id,
            activity_type_id,
            created_at,
            modified_at,
            created_by,
            modified_by,
            confirmation_no,
            room_number,
            email,
            description,
            category,
            property_id,
            organization_id
        FROM vp_prod_ops_activity_log.activity_log
        WHERE toDate(created_at) = today()
    ),
    description_log AS
    (
        SELECT
            id,
            arrayStringConcat(groupArray(description_item), ', ') AS description
        FROM
        (
            SELECT
                id,
                concat(JSONExtractString(des_json, 'label'), ':', JSONExtractString(des_json, 'value')) AS description_item
            FROM activity_log
ARRAY JOIN JSONExtractArrayRaw(description) AS des_json
        )
        GROUP BY id
    ),
    activity_group AS
    (
        SELECT
            id,
            code,
            name
        FROM vp_prod_ops_activity_log.activity_group
    ),
    activity_type AS
    (
        SELECT
            id,
            code,
            name
        FROM vp_prod_ops_activity_log.activity_type
    )
SELECT
    DATE(activity_log.created_at + toIntervalHour(7)) AS log_date,
    activity_log.created_at + toIntervalHour(7) AS created_at,
    substring(description_log.description, 1, 32000) AS description,
    activity_group.code AS activity_group_code,
    activity_group.name AS activity_group_name,
    activity_type.code AS activity_type_code,
    activity_type.name AS activity_type_name,
    binToString(activity_log.id) AS id,
    activity_log.full_name AS full_name,
    activity_log.execution_time AS execution_time,
    activity_log.activity_group_id AS activity_group_id,
    activity_log.activity_type_id AS activity_type_id,
    activity_log.modified_at AS modified_at,
    activity_log.created_by AS created_by,
    activity_log.modified_by AS modified_by,
    activity_log.confirmation_no AS confirmation_no,
    activity_log.room_number AS room_number,
    activity_log.email AS email,
    activity_log.category AS category,
    activity_log.property_id AS property_id,
    activity_log.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM activity_log
LEFT JOIN description_log ON activity_log.id = description_log.id
LEFT JOIN activity_group ON activity_log.activity_group_id = activity_group.id
LEFT JOIN activity_type ON activity_log.activity_type_id = activity_type.id
```

## Metadata

- **Engine:** View
- **Columns:** 22
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:28
