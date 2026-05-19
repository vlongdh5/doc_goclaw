# Join Analysis Phase 6a - 5 Views (Final Master Data)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_master_data_pms_source_code, v_master_data_pms_special_request, v_master_data_pms_transaction_code, v_master_data_product_option, v_master_data_uoms
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_master_data_pms_source_code

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_rate

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Source | Property | s.orgId = binToString_1(p.orgId) | vp_prod_pms_rate | vp_prod_pms_rate | NO | binToString_1 | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_rate.Source AS l LEFT JOIN vp_prod_pms_rate.Property AS r ON l.orgId = binToString_1(r.orgId)
```

### Join Patterns
- **Single database:** vp_prod_pms_rate
- **Simple LEFT JOIN:** 1 JOIN
- **binToString_1 conversion:** orgId

---

## View 2: v_master_data_pms_special_request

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
- **Filter:** type = 'specials'
- **pro_code table:** Generic code table với type filter

---

## View 3: v_master_data_pms_transaction_code

### Overview
- **Columns:** 12
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_ops_transaction_account

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | TransactionAccount | TransactionGroup | A.TransactionGroupId = G.Id | vp_prod_ops_transaction_account | vp_prod_ops_transaction_account | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_ops_transaction_account.TransactionAccount AS l LEFT JOIN vp_prod_ops_transaction_account.TransactionGroup AS r ON l.TransactionGroupId = r.Id
```

### Join Patterns
- **Single database:** vp_prod_ops_transaction_account
- **Simple LEFT JOIN:** 1 JOIN
- **Filter:** State = 1

---

## View 4: v_master_data_product_option

### Overview
- **Columns:** 5
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_fnb

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | ProductOptions | ProductOptions | p1.ParentId = p2.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | Self-join | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_fnb.ProductOptions AS l LEFT JOIN vp_prod_pms_fnb.ProductOptions AS r ON l.ParentId = r.Id
```

### Join Patterns
- **Single database:** vp_prod_pms_fnb
- **Self-join:** ProductOptions JOIN ProductOptions (hierarchical)
- **Filter:** Level = 2, IsDelete = 0
- **Parent-child relationship:** p1 là child (Level=2), p2 là parent

---

## View 5: v_master_data_uoms

### Overview
- **Columns:** 4
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_fnb

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Uoms | Properties | c.OrganizationId = p.OrganizationId | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_fnb.Uoms AS l LEFT JOIN vp_prod_pms_fnb.Properties AS r ON l.OrganizationId = r.OrganizationId
```

### Join Patterns
- **Single database:** vp_prod_pms_fnb
- **Simple LEFT JOIN:** 1 JOIN
- **binToString_35 conversion:** PropertyId
- **Filter:** IsDelete = 0, Status = 1

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| Source | vp_prod_pms_rate | 1 | 1 |
| Property | vp_prod_pms_rate | 1 | 1 |
| pro_code | vp_prod_pms_property | 1 | 1 |
| pro_hotel | vp_prod_pms_property | 1 | 1 |
| TransactionAccount | vp_prod_ops_transaction_account | 1 | 1 |
| TransactionGroup | vp_prod_ops_transaction_account | 1 | 1 |
| ProductOptions | vp_prod_pms_fnb | 1 | 1 |
| Uoms | vp_prod_pms_fnb | 1 | 1 |
| Properties | vp_prod_pms_fnb | 1 | 1 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 0 | 0% |
| LEFT JOIN | 5 | 100% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_pms_rate | 1 | 2 |
| vp_prod_pms_property | 2 | 2 |
| vp_prod_ops_transaction_account | 1 | 2 |
| vp_prod_pms_fnb | 2 | 3 |

---

## Join Patterns Summary

### Pattern 1: Single Database
- **Views:** 5/5 (100%)
- **Risk:** Thấp

### Pattern 2: Self-join (Hierarchical)
- **Views:** 1/5 (v_master_data_product_option)
- **Pattern:** ProductOptions JOIN ProductOptions (ParentId)
- **Risk:** Thấp

### Pattern 3: Simple LEFT JOINs
- **Views:** Tất cả 5 views
- **Pattern:** 100% LEFT JOINs
- **Risk:** Thấp

### Pattern 4: No CTEs
- **Views:** Tất cả 5 views
- **Pattern:** Simple direct queries
- **Risk:** Thấp (positive)

### Pattern 5: binToString Conversion
- **Views:** 2/5 (v_master_data_pms_source_code, v_master_data_uoms)
- **Columns:** orgId, PropertyId
- **Risk:** Thấp

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| Self-join | 1/5 | LOW |
| binToString trong JOIN | 2/5 | LOW |
| **No CTEs** | 5/5 | **LOW (positive)** |
| **All LEFT JOINs** | 5/5 | **LOW (positive)** |
| **Single database** | 5/5 | **LOW (positive)** |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 5 |
| Total CTEs | 0 |
| CTEs Resolved to Tables | 0 |
| Unique Tables | 9 |
| Unique Databases | 4 |
| Avg JOINs per View | 1.0 |
| Max JOINs | 1 |
| Min JOINs | 1 |
| INNER JOINs | 0 (0%) |
| LEFT JOINs | 5 (100%) |
| Cross-database JOINs | 0 (0%) |
| Self-joins | 1 (20%) |

---

## Comparison with Previous Phases

| Metric | Phase 1 | Phase 2b | Phase 3a | Phase 3b | Phase 4a | Phase 4b | Phase 5a | Phase 5b | Phase 6a |
|--------|---------|----------|----------|----------|----------|----------|----------|----------|----------|
| Views | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 |
| Total JOINs | 19 | 31 | 27 | 37 | 17 | 13 | 5 | 7 | **5** |
| Total CTEs | 15 | 34 | 38 | 36 | 22 | 0 | 0 | 0 | **0** |
| Unique Tables | 13 | 19 | 20 | 15 | 18 | 11 | 8 | 10 | 9 |
| Unique Databases | 6 | 6 | 6 | 3 | 8 | 1 | 4 | 3 | 4 |
| Avg JOINs/View | 3.8 | 6.2 | 5.4 | 7.4 | 3.4 | 2.6 | 1.0 | 1.4 | **1.0** |
| INNER JOIN % | 31.6% | 51.6% | 29.6% | 10.8% | 29.4% | 0% | 0% | 0% | **0%** |
| LEFT JOIN % | 68.4% | 48.4% | 70.4% | 89.2% | 70.6% | 100% | 100% | 100% | **100%** |
| Cross-DB JOIN % | 36.8% | 48.4% | 44.4% | 21.6% | 52.9% | 0% | 40% | 28.6% | **0%** |
| Self-join % | 21.1% | 12.9% | 11.1% | 18.9% | 0% | 38.5% | 0% | 0% | **20%** |

**Nhận xét Phase 6a:**
- **5 JOINs:** Cùng mức với Phase 5a (5) - ít nhất trong tất cả phases
- **0 CTEs:** Tất cả là simple queries
- **100% LEFT JOINs:** Không có INNER JOIN
- **0% Cross-database JOINs:** Tất cả trong cùng database
- **20% Self-joins:** 1/5 views (v_master_data_product_option)
- **Single JOIN per view:** Mỗi view chỉ có 1 JOIN
- **Final master data:** Các bảng lookup đơn giản

---

## Running Total (9 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 45 |
| Total JOINs | 161 |
| Total CTEs | 145 |
| Unique Tables | ~70+ |
| CSV Registry Rows | 149 |

**Phase 6a đóng góp:**
- 5 JOINs (3.1% của tổng)
- 0 CTEs (0% của tổng)
- 9 tables (13% unique)
- 4 databases

---

## Final Summary - All Phases Completed

| Phase | Views | JOINs | CTEs | Tables | Databases | Avg JOINs/View |
|-------|-------|-------|------|--------|-----------|----------------|
| Phase 1 | 5 | 19 | 15 | 13 | 6 | 3.8 |
| Phase 2b | 5 | 31 | 34 | 19 | 6 | 6.2 |
| Phase 3a | 5 | 27 | 38 | 20 | 6 | 5.4 |
| Phase 3b | 5 | 37 | 36 | 15 | 3 | 7.4 |
| Phase 4a | 5 | 17 | 22 | 18 | 8 | 3.4 |
| Phase 4b | 5 | 13 | 0 | 11 | 1 | 2.6 |
| Phase 5a | 5 | 5 | 0 | 8 | 4 | 1.0 |
| Phase 5b | 5 | 7 | 0 | 10 | 3 | 1.4 |
| Phase 6a | 5 | 5 | 0 | 9 | 4 | 1.0 |
| **TOTAL** | **45** | **161** | **145** | **~70+** | **~15** | **3.6** |

### Key Metrics Summary

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 45 |
| Total JOIN Operations | 161 |
| Total CTEs | 145 |
| Unique Tables | ~70+ |
| Unique Databases | ~15 |
| CSV Registry Rows | 149 |
| INNER JOINs | 38 (23.6%) |
| LEFT JOINs | 123 (76.4%) |
| Cross-database JOINs | 56 (34.8%) |
| Self-joins | 18 (11.2%) |

### Top 10 Tables by Usage
| Table | Database | JOIN Count |
|-------|----------|------------|
| pro_hotel | vp_prod_pms_property | 15+ |
| Property | vp_prod_pms_rate | 5+ |
| Menus | vp_prod_pms_fnb | 5+ |
| pro_room | vp_prod_pms_property | 4 |
| TransactionAccount | vp_prod_ops_transaction_account | 3+ |
| Reservations | vp_prod_ops_reservations | 3+ |
| Guest | vp_prod_ops_guest | 3+ |
| pro_code | vp_prod_pms_property | 3+ |

### Final Output Files

1. **`output/db-analyzer/datamart_v2/join-analysis-phase6a.md`** - Phân tích Phase 6a
2. **`output/db-analyzer/datamart_v2/join-registry.csv`** - 149 rows tổng hợp tất cả phases
3. **Các file phase trước:** join-analysis-phase1.md, join-analysis-phase2b.md, join-analysis-phase3a.md, join-analysis-phase3b.md, join-analysis-phase4a.md, join-analysis-phase4b.md, join-analysis-phase5a.md, join-analysis-phase5b.md

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
*All 45 views in datamart_v2 analyzed successfully*
