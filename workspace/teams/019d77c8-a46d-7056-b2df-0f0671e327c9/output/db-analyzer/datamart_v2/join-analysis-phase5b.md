# Join Analysis Phase 5b - 5 Views (Master Data PMS - Continued)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_master_data_pms_ooo_oos_reason, v_master_data_pms_room, v_master_data_pms_room_feature, v_master_data_pms_room_move_reason, v_master_data_pms_routing
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_master_data_pms_ooo_oos_reason

### Overview
- **Columns:** 3
- **CTEs:** 0
- **Main JOINs:** 1 (trong UNION ALL)
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | BlockReasonConfig | pro_hotel | binToString(c.OrganizationId) = h.organizationId | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_ops_front_office.BlockReasonConfig AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.OrganizationId) = r.organizationId
```

### Join Patterns
- **UNION ALL pattern:** 2 SELECT statements
- **Cross-database JOIN:** front_office JOIN pms_property
- **binToString conversion:** OrganizationId
- **Branch 1:** Không có JOIN, dùng PropertyId trực tiếp
- **Branch 2:** Có JOIN với pro_hotel

---

## View 2: v_master_data_pms_room

### Overview
- **Columns:** 14
- **CTEs:** 0
- **Main JOINs:** 4
- **Databases:** vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | pro_room | pro_room_class | pro_room.roomClassId = pro_room_class.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |
| 2 | LEFT JOIN | pro_room | pro_room_type | pro_room.roomTypeId = pro_room_type.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |
| 3 | LEFT JOIN | pro_room | pro_floor | pro_room.floorId = pro_floor.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |
| 4 | LEFT JOIN | pro_room | pro_block | pro_room.blockId = pro_block.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_property.pro_room AS l LEFT JOIN vp_prod_pms_property.pro_room_class AS r ON l.roomClassId = r.id
```

### Join Patterns
- **Single database:** vp_prod_pms_property
- **Chain JOINs:** pro_room → pro_room_class, pro_room_type, pro_floor, pro_block
- **4 LEFT JOINs:** Tất cả từ bảng pro_room
- **Room entity:** Master data room với các thuộc tính liên kết

---

## View 3: v_master_data_pms_room_feature

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | pro_code | pro_hotel | c.organizationId = p.organizationId | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_property.pro_code AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON l.organizationId = r.organizationId
```

### Join Patterns
- **Single database:** vp_prod_pms_property
- **Simple LEFT JOIN:** 1 JOIN
- **Filter:** type = 'room-features'
- **pro_code table:** Generic code table với type filter

---

## View 4: v_master_data_pms_room_move_reason

### Overview
- **Columns:** 3
- **CTEs:** 0
- **Main JOINs:** 1 (trong UNION ALL)
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | MoveRoomReason | pro_hotel | binToString(c.OrganizationId) = h.organizationId | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_ops_front_office.MoveRoomReason AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.OrganizationId) = r.organizationId
```

### Join Patterns
- **UNION ALL pattern:** 2 SELECT statements
- **Cross-database JOIN:** front_office JOIN pms_property
- **binToString conversion:** OrganizationId
- **Branch 1:** Không có JOIN, dùng PropertyId trực tiếp
- **Branch 2:** Có JOIN với pro_hotel

---

## View 5: v_master_data_pms_routing

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 0
- **Databases:** vp_prod_ops_transaction_account

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| - | - | - | - | - | - | - | - | - | - |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_ops_transaction_account.RoutingTransactionGroup
```

### Join Patterns
- **Single table:** Không có JOIN
- **ARRAY JOIN:** JSONExtractArrayRaw(TransactionAccounts)
- **GROUP BY:** 5 columns
- **Aggregation:** arrayStringConcat(groupArray(JSONExtractString(json, 'code')))
- **Complex transformation:** JSON extraction và aggregation

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| BlockReasonConfig | vp_prod_ops_front_office | 1 | 1 |
| MoveRoomReason | vp_prod_ops_front_office | 1 | 1 |
| RoutingTransactionGroup | vp_prod_ops_transaction_account | 1 | 1 |
| pro_room | vp_prod_pms_property | 1 | 1 |
| pro_room_class | vp_prod_pms_property | 1 | 1 |
| pro_room_type | vp_prod_pms_property | 1 | 1 |
| pro_floor | vp_prod_pms_property | 1 | 1 |
| pro_block | vp_prod_pms_property | 1 | 1 |
| pro_code | vp_prod_pms_property | 1 | 1 |
| pro_hotel | vp_prod_pms_property | 3 | 3 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 0 | 0% |
| LEFT JOIN | 7 | 100% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_ops_front_office | 2 | 2 |
| vp_prod_ops_transaction_account | 1 | 1 |
| vp_prod_pms_property | 3 | 7 |

---

## Join Patterns Summary

### Pattern 1: Chain JOINs (Room Entity)
- **Views:** 1/5 (v_master_data_pms_room)
- **Pattern:** pro_room → pro_room_class, pro_room_type, pro_floor, pro_block
- **Risk:** Thấp

### Pattern 2: Cross-Database JOINs
- **Views:** 2/5 (v_master_data_pms_ooo_oos_reason, v_master_data_pms_room_move_reason)
- **Databases:** front_office ↔ pms_property
- **Risk:** Trung bình

### Pattern 3: UNION ALL Pattern
- **Views:** 2/5 (v_master_data_pms_ooo_oos_reason, v_master_data_pms_room_move_reason)
- **Pattern:** 2 SELECT statements - một có JOIN, một không
- **Risk:** Thấp

### Pattern 4: No JOINs (Single Table)
- **Views:** 1/5 (v_master_data_pms_routing)
- **Pattern:** ARRAY JOIN + GROUP BY + aggregation
- **Risk:** Thấp

### Pattern 5: No CTEs
- **Views:** Tất cả 5 views
- **Pattern:** Simple direct queries
- **Risk:** Thấp (positive)

### Pattern 6: All LEFT JOINs
- **Views:** 4/5 views có JOIN
- **Pattern:** 100% LEFT JOINs
- **Risk:** Thấp

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| Chain JOINs (4 JOINs) | 1/5 | MEDIUM |
| Cross-database JOINs | 2/5 | MEDIUM |
| binToString trong JOIN | 2/5 | MEDIUM |
| UNION ALL | 2/5 | LOW |
| ARRAY JOIN + GROUP BY | 1/5 | MEDIUM |
| **No CTEs** | 5/5 | **LOW (positive)** |
| **All LEFT JOINs** | 4/5 | **LOW (positive)** |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 7 |
| Total CTEs | 0 |
| CTEs Resolved to Tables | 0 |
| Unique Tables | 10 |
| Unique Databases | 3 |
| Avg JOINs per View | 1.4 |
| Max JOINs | 4 |
| Min JOINs | 0 |
| INNER JOINs | 0 (0%) |
| LEFT JOINs | 7 (100%) |
| Cross-database JOINs | 2 (28.6%) |
| Self-joins | 0 (0%) |

---

## Comparison with Previous Phases

| Metric | Phase 1 | Phase 2b | Phase 3a | Phase 3b | Phase 4a | Phase 4b | Phase 5a | Phase 5b |
|--------|---------|----------|----------|----------|----------|----------|----------|----------|
| Views | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 |
| Total JOINs | 19 | 31 | 27 | 37 | 17 | 13 | 5 | **7** |
| Total CTEs | 15 | 34 | 38 | 36 | 22 | 0 | 0 | **0** |
| Unique Tables | 13 | 19 | 20 | 15 | 18 | 11 | 8 | 10 |
| Unique Databases | 6 | 6 | 6 | 3 | 8 | 1 | 4 | 3 |
| Avg JOINs/View | 3.8 | 6.2 | 5.4 | 7.4 | 3.4 | 2.6 | 1.0 | **1.4** |
| INNER JOIN % | 31.6% | 51.6% | 29.6% | 10.8% | 29.4% | 0% | 0% | **0%** |
| LEFT JOIN % | 68.4% | 48.4% | 70.4% | 89.2% | 70.6% | 100% | 100% | **100%** |
| Cross-DB JOIN % | 36.8% | 48.4% | 44.4% | 21.6% | 52.9% | 0% | 40% | **28.6%** |
| Self-join % | 21.1% | 12.9% | 11.1% | 18.9% | 0% | 38.5% | 0% | **0%** |

**Nhận xét Phase 5b:**
- **7 JOINs:** Nhiều hơn Phase 5a nhưng ít hơn các phases trước
- **0 CTEs:** Tất cả là simple queries
- **100% LEFT JOINs:** Không có INNER JOIN
- **28.6% Cross-database JOINs:** 2/7 JOINs
- **Chain JOINs:** v_master_data_pms_room với 4 JOINs
- **No JOIN:** v_master_data_pms_routing (ARRAY JOIN + GROUP BY)
- **Master data PMS:** Các bảng lookup đơn giản

---

## Running Total (8 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 40 |
| Total JOINs | 156 |
| Total CTEs | 145 |
| Unique Tables | ~65+ |
| CSV Registry Rows | 144 |

**Phase 5b đóng góp:**
- 7 JOINs (4.5% của tổng)
- 0 CTEs (0% của tổng)
- 10 tables (15% unique)
- 3 databases

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
