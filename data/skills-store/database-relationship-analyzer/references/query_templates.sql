# Relationship Analysis Query Templates

## Extract FK Columns
```sql
SELECT table, name, type
FROM system.columns
WHERE database = 'your_database'
AND (name LIKE '%Id' OR name LIKE '%_id')
AND name != 'Id'
ORDER BY table, name
```

## Get Table Statistics
```sql
SELECT name, total_rows
FROM system.tables
WHERE database = 'your_database'
ORDER BY total_rows DESC
```

## Validate Relationship (Full Check)
```sql
-- NULL rate
SELECT 
    COUNT(*) as total,
    COUNT(fk_column) as non_null,
    round((COUNT(*) - COUNT(fk_column)) * 100.0 / COUNT(*), 2) as null_rate
FROM source_table;

-- Referential integrity (for small tables)
SELECT 
    COUNT(*) as total,
    COUNT(t.id) as matched,
    round(COUNT(t.id) * 100.0 / COUNT(*), 2) as integrity_rate
FROM source_table s
LEFT JOIN target_table t ON s.fk_column = t.id;
```

## Validate Relationship (Sample-based for Large Tables)
```sql
-- Sample 1000 distinct values
SELECT 
    COUNT(*) as sample_total,
    COUNT(t.id) as matched,
    round(COUNT(t.id) * 100.0 / COUNT(*), 2) as integrity_rate
FROM (
    SELECT DISTINCT fk_column as col
    FROM source_table
    WHERE fk_column IS NOT NULL AND fk_column != ''
    ORDER BY rand()
    LIMIT 1000
) s
LEFT JOIN target_table t ON s.col = t.id;
```

## Find Orphan Records
```sql
SELECT s.fk_column, COUNT(*) as orphan_count
FROM source_table s
LEFT JOIN target_table t ON s.fk_column = t.id
WHERE t.id IS NULL
GROUP BY s.fk_column
ORDER BY orphan_count DESC
LIMIT 100;
```

## Cardinality Analysis
```sql
-- Average children per parent
SELECT 
    round(avg(child_count), 2) as avg_children,
    median(child_count) as median_children,
    max(child_count) as max_children
FROM (
    SELECT parent_id, COUNT(*) as child_count
    FROM child_table
    GROUP BY parent_id
);
```

## Group Relationships by Target
```sql
-- Find which tables reference a specific table
SELECT 
    table as source_table,
    name as fk_column,
    type as column_type
FROM system.columns
WHERE database = 'your_database'
AND (name LIKE '%Id' OR name LIKE '%_id')
AND name != 'Id'
AND (
    -- Pattern matching for target table inference
    name LIKE '%ReservationId%' OR
    name LIKE '%RoomId%' OR
    name LIKE '%ProfileId%'
)
ORDER BY table, name;
```

## Common Relationship Patterns

### Guest → Reservation
```sql
SELECT 
    COUNT(*) as total_reservations,
    COUNT(mainGuestProfileId) as with_profile,
    round(COUNT(mainGuestProfileId) * 100.0 / COUNT(*), 2) as profile_rate
FROM Reservation;
```

### Reservation → RoomAssignment
```sql
SELECT 
    COUNT(*) as total_assignments,
    COUNT(DISTINCT ReservationId) as unique_reservations,
    round(COUNT(*) * 1.0 / COUNT(DISTINCT ReservationId), 2) as avg_per_reservation
FROM RoomAssignment;
```

### Snapshot vs Base Table
```sql
SELECT 
    'Base' as table_type,
    COUNT(*) as row_count
FROM Reservation
UNION ALL
SELECT 
    'Snapshot',
    COUNT(*)
FROM ReservationSnapshot;
```
