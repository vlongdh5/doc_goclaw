# View: v_activity_log

## DDL

```sql
CREATE VIEW datamart_v2.v_activity_log UUID '9baf8313-02ad-4413-8030-28de2ba0e6aa'
AS WITH
    activity_log AS
    (
        SELECT id, full_name, execution_time, activity_group_id, activity_type_id,
               created_at, modified_at, created_by, modified_by, confirmation_no,
               room_number, email, description, category, property_id, organization_id
        FROM vp_prod_ops_activity_log.activity_log
        WHERE toDate(created_at) = today()
    ),
    description_log AS
    (
        SELECT id, arrayStringConcat(groupArray(description_item), ', ') AS description
        FROM
        (
            SELECT id,
                   concat(JSONExtractString(des_json, 'label'), ':', JSONExtractString(des_json, 'value')) AS description_item
            FROM activity_log
            ARRAY JOIN JSONExtractArrayRaw(description) AS des_json
        )
        GROUP BY id
    ),
    activity_group AS
    (
        SELECT id, code, name
        FROM vp_prod_ops_activity_log.activity_group
    ),
    activity_type AS
    (
        SELECT id, code, name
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

## CTE Analysis

- **CTEs:** 4

| CTE Name | Source | Base Table | Notes |
|----------|--------|------------|-------|
| activity_log | `vp_prod_ops_activity_log.activity_log` | `vp_prod_ops_activity_log.activity_log` | Filter: `toDate(created_at) = today()` |
| description_log | `activity_log` CTE (subquery) | `vp_prod_ops_activity_log.activity_log` | ARRAY JOIN on JSON description, GROUP BY id |
| activity_group | `vp_prod_ops_activity_log.activity_group` | `vp_prod_ops_activity_log.activity_group` | Lookup table |
| activity_type | `vp_prod_ops_activity_log.activity_type` | `vp_prod_ops_activity_log.activity_type` | Lookup table |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| activity_log | vp_prod_ops_activity_log | activity_log |
| description_log | vp_prod_ops_activity_log | activity_log (same table, derived) |
| activity_group | vp_prod_ops_activity_log | activity_group |
| activity_type | vp_prod_ops_activity_log | activity_type |

## JOIN Operations

| # | Source Table | Target Table | Join Type | Condition |
|---|-------------|-------------|-----------|-----------|
| 1 | activity_log | activity_log (description_log) | LEFT | activity_log.id = description_log.id |
| 2 | activity_log | activity_group | LEFT | activity_log.activity_group_id = activity_group.id |
| 3 | activity_log | activity_type | LEFT | activity_log.activity_type_id = activity_type.id |

## Join Patterns

- **Total JOINs:** 3
- **INNER:** 0
- **LEFT:** 3
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1 (star schema — tất cả JOINs từ activity_log ra các lookup tables)

## Special Patterns

- **Self-JOIN (derived):** JOIN 1 là self-join trên cùng bảng `activity_log` — CTE `description_log` được derive từ `activity_log` qua ARRAY JOIN + GROUP BY để tổng hợp description items
- **ARRAY JOIN:** CTE `description_log` sử dụng `ARRAY JOIN JSONExtractArrayRaw(description)` để flatten JSON array thành rows
- **Star Schema:** activity_log là fact table, activity_group và activity_type là dimension/lookup tables

## WHERE Filters

- `toDate(created_at) = today()` — Chỉ lấy activity log của ngày hiện tại (trong CTE activity_log)

## Column Mapping

| View Column | Source Expression |
|-------------|------------------|
| log_date | DATE(activity_log.created_at + toIntervalHour(7)) |
| created_at | activity_log.created_at + toIntervalHour(7) |
| description | substring(description_log.description, 1, 32000) |
| activity_group_code | activity_group.code |
| activity_group_name | activity_group.name |
| activity_type_code | activity_type.code |
| activity_type_name | activity_type.name |
| id | binToString(activity_log.id) |
| full_name | activity_log.full_name |
| execution_time | activity_log.execution_time |
| activity_group_id | activity_log.activity_group_id |
| activity_type_id | activity_log.activity_type_id |
| modified_at | activity_log.modified_at |
| created_by | activity_log.created_by |
| modified_by | activity_log.modified_by |
| confirmation_no | activity_log.confirmation_no |
| room_number | activity_log.room_number |
| email | activity_log.email |
| category | activity_log.category |
| property_id | activity_log.property_id |
| organization_id | activity_log.organization_id |
| processing_time | now('Asia/Bangkok') |

## Validation Queries

```sql
-- JOIN 1: activity_log LEFT JOIN description_log (self-join derived)
SELECT * FROM vp_prod_ops_activity_log.activity_log al LEFT JOIN (SELECT id, arrayStringConcat(groupArray(description_item), ', ') AS description FROM (SELECT id, concat(JSONExtractString(des_json, 'label'), ':', JSONExtractString(des_json, 'value')) AS description_item FROM vp_prod_ops_activity_log.activity_log ARRAY JOIN JSONExtractArrayRaw(description) AS des_json) GROUP BY id) dl ON al.id = dl.id LIMIT 100;

-- JOIN 2: activity_log LEFT JOIN activity_group
SELECT * FROM vp_prod_ops_activity_log.activity_log al LEFT JOIN vp_prod_ops_activity_log.activity_group ag ON al.activity_group_id = ag.id LIMIT 100;

-- JOIN 3: activity_log LEFT JOIN activity_type
SELECT * FROM vp_prod_ops_activity_log.activity_log al LEFT JOIN vp_prod_ops_activity_log.activity_type at ON al.activity_type_id = at.id LIMIT 100;
```
