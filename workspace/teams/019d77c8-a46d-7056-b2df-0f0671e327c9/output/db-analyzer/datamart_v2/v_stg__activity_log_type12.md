# View: v_stg__activity_log_type12

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__activity_log_type12 UUID 'f6f84d0a-01a5-4aa7-bb56-78e004fe4c04'
AS WITH
    activity_log AS (SELECT id, confirmation_no, full_name AS user, toTimezone(created_at, 'Asia/Bangkok') AS created_at, description FROM vp_prod_ops_activity_log.activity_log WHERE activity_type_id = 12 AND created_at >= addYears(getPreviousYear(today()), 1) AND excludeProperty(property_id) = 1),
    key_value AS (SELECT DISTINCT activity_log.id AS id, JSONExtractString(obj, 'key') AS key, JSONExtractString(obj, 'value') AS value FROM activity_log ARRAY JOIN JSONExtractArrayRaw(description) AS obj),
    key_value_rate AS (SELECT id, arrayJoin(JSONExtractKeys(value)) AS date, extract(...) AS from_rate, toFloat64OrNull(extract(...)) AS from_amount, extract(...) AS to_rate, toFloat64OrNull(extract(...)) AS to_amount FROM key_value WHERE [...] AND (value != '{}') LIMIT 1 BY id, date),
    log_reservationId AS (SELECT * EXCEPT value, multiIf([...]) AS value FROM key_value WHERE [...]),
    log_confirmationNumber AS (... FROM key_value WHERE [...]),
    log_itineraryNumber AS (... FROM key_value WHERE [...]),
    log_fromArrivalDate AS (... FROM key_value WHERE [...]),
    log_toArrivalDate AS (... FROM key_value WHERE [...]),
    log_fromDepartureDate AS (... FROM key_value WHERE [...]),
    log_toDepartureDate AS (... FROM key_value WHERE [...]),
    log_fromNumberOfAdult AS (... FROM key_value WHERE [...]),
    log_toNumberOfAdult AS (... FROM key_value WHERE [...]),
    log_fromNumberOfChild AS (... FROM key_value WHERE [...]),
    log_toNumberOfChild AS (... FROM key_value WHERE [...]),
    log_fromNumberOfInfant AS (... FROM key_value WHERE [...]),
    log_toNumberOfInfant AS (... FROM key_value WHERE [...]),
    result AS (
        SELECT binToString(activity_log.id) AS id, ...
        FROM activity_log
        LEFT JOIN key_value_rate ON activity_log.id = key_value_rate.id
        LEFT JOIN log_reservationId ON activity_log.id = log_reservationId.id
        LEFT JOIN log_fromArrivalDate ON activity_log.id = log_fromArrivalDate.id
        LEFT JOIN log_toArrivalDate ON activity_log.id = log_toArrivalDate.id
        LEFT JOIN log_fromDepartureDate ON activity_log.id = log_fromDepartureDate.id
        LEFT JOIN log_toDepartureDate ON activity_log.id = log_toDepartureDate.id
        LEFT JOIN log_fromNumberOfAdult ON activity_log.id = log_fromNumberOfAdult.id
        LEFT JOIN log_toNumberOfAdult ON activity_log.id = log_toNumberOfAdult.id
        LEFT JOIN log_fromNumberOfChild ON activity_log.id = log_fromNumberOfChild.id
        LEFT JOIN log_toNumberOfChild ON activity_log.id = log_toNumberOfChild.id
        LEFT JOIN log_fromNumberOfInfant ON activity_log.id = log_fromNumberOfInfant.id
        LEFT JOIN log_toNumberOfInfant ON activity_log.id = log_toNumberOfInfant.id
        LEFT JOIN log_itineraryNumber ON activity_log.id = log_itineraryNumber.id
        LEFT JOIN log_confirmationNumber ON activity_log.id = log_confirmationNumber.id
        LIMIT 1 BY activity_log.id
    )
SELECT * FROM result
```

## CTE Analysis

- **CTEs:** 17 (tất cả derived từ activity_log base table)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | activity_log | activity_log | vp_prod_ops_activity_log | Filter: activity_type_id=12, date >= addYears, excludeProperty |
| 2 | key_value | activity_log CTE | vp_prod_ops_activity_log | ARRAY JOIN (intra-row), JSON extraction |
| 3 | key_value_rate | key_value CTE | vp_prod_ops_activity_log | JSON key/value extraction, rate parsing |
| 4-15 | log_reservationId, log_confirmationNumber, ..., log_toNumberOfInfant | key_value CTE | vp_prod_ops_activity_log | 12 CTEs, mỗi CTE filter theo 1 key cụ thể |
| 16 | result | activity_log + 13 derived CTEs | vp_prod_ops_activity_log | Main query với 13 LEFT JOINs |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| activity_log | vp_prod_ops_activity_log | activity_log |

## Main Query JOIN Operations (result CTE)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | activity_log | key_value_rate | LEFT | activity_log.id = key_value_rate.id | NO |
| 2 | activity_log | log_reservationId | LEFT | activity_log.id = log_reservationId.id | NO |
| 3 | activity_log | log_fromArrivalDate | LEFT | activity_log.id = log_fromArrivalDate.id | NO |
| 4 | activity_log | log_toArrivalDate | LEFT | activity_log.id = log_toArrivalDate.id | NO |
| 5 | activity_log | log_fromDepartureDate | LEFT | activity_log.id = log_fromDepartureDate.id | NO |
| 6 | activity_log | log_toDepartureDate | LEFT | activity_log.id = log_toDepartureDate.id | NO |
| 7 | activity_log | log_fromNumberOfAdult | LEFT | activity_log.id = log_fromNumberOfAdult.id | NO |
| 8 | activity_log | log_toNumberOfAdult | LEFT | activity_log.id = log_toNumberOfAdult.id | NO |
| 9 | activity_log | log_fromNumberOfChild | LEFT | activity_log.id = log_fromNumberOfChild.id | NO |
| 10 | activity_log | log_toNumberOfChild | LEFT | activity_log.id = log_toNumberOfChild.id | NO |
| 11 | activity_log | log_fromNumberOfInfant | LEFT | activity_log.id = log_fromNumberOfInfant.id | NO |
| 12 | activity_log | log_toNumberOfInfant | LEFT | activity_log.id = log_toNumberOfInfant.id | NO |
| 13 | activity_log | log_itineraryNumber | LEFT | activity_log.id = log_itineraryNumber.id | NO |
| 14 | activity_log | log_confirmationNumber | LEFT | activity_log.id = log_confirmationNumber.id | NO |

## Join Patterns

- **Total Main Query JOINs:** 14
- **INNER:** 0
- **LEFT:** 14
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1 (tất cả JOINs đều từ activity_log → derived CTEs, cùng base table)

## Special Patterns

- **Single base table:** Tất cả CTEs và JOINs đều từ cùng 1 table (activity_log)
- **ARRAY JOIN (intra-row):** key_value CTE sử dụng ARRAY JOIN để explode JSON array — không phải relational JOIN
- **12 key-specific CTEs:** Mỗi CTE (log_reservationId, log_confirmationNumber, ...) filter key_value theo 1 key cụ thể
- **All LEFT JOINs on same key:** Tất cả 14 JOINs đều ON `activity_log.id = <cte>.id`
- **Star pattern:** activity_log → {14 derived CTEs}
- **JSON parsing:** key_value_rate sử dụng extract(), JSONExtractKeys(), JSONExtractString() để parse JSON
- **LIMIT 1 BY:** result CTE sử dụng LIMIT 1 BY activity_log.id để deduplicate
- **binToString():** SELECT clause sử dụng binToString(activity_log.id)
- **Same database:** Tất cả cùng vp_prod_ops_activity_log

## Validation Queries

```sql
-- JOIN 1: activity_log LEFT JOIN key_value_rate
SELECT al.id, kvr.id FROM vp_prod_ops_activity_log.activity_log al LEFT JOIN (SELECT DISTINCT activity_log.id FROM vp_prod_ops_activity_log.activity_log ARRAY JOIN JSONExtractArrayRaw(description) AS obj) kv ON al.id = kv.id LIMIT 100;

-- JOIN 2-14: Tất cả đều cùng pattern — activity_log LEFT JOIN <log_*> ON id = id
-- Vì tất cả CTEs đều derived từ cùng 1 base table, validate bằng cách kiểm tra:
SELECT al.id FROM vp_prod_ops_activity_log.activity_log al WHERE al.activity_type_id = 12 LIMIT 100;
```
