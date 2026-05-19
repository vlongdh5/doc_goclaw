# Join Analysis Phase 4b - 5 Views (Master Data F&B)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_master_data_fb_category, v_master_data_fb_menu_list, v_master_data_fb_product_list, v_master_data_fb_table, v_master_data_menu_detail
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_master_data_fb_category

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_fnb

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Categories | Properties | c.OrganizationId = p.OrganizationId | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_fnb.Categories AS l LEFT JOIN vp_prod_pms_fnb.Properties AS r ON l.OrganizationId = r.OrganizationId
```

### Join Patterns
- **Single database:** vp_prod_pms_fnb
- **Simple LEFT JOIN:** 1 JOIN
- **No CTEs:** Query đơn giản
- **binToString_35:** Trong SELECT (không phải JOIN)
- **ORDER BY:** LevelTree

---

## View 2: v_master_data_fb_menu_list

### Overview
- **Columns:** 8
- **CTEs:** 0
- **Main JOINs:** 2
- **Databases:** vp_prod_pms_fnb

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Menus (m1) | Menus (m2) | m2.ParentId = m1.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | Self-join | No CTE |
| 2 | LEFT JOIN | Menus (m2) | Menus (m3) | m3.ParentId = m2.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | Self-join + Chain | No CTE |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Menus self-join level 1-2
SELECT * FROM vp_prod_pms_fnb.Menus AS l LEFT JOIN vp_prod_pms_fnb.Menus AS r ON r.ParentId = l.Id

-- JOIN 2: Menus self-join level 2-3 (chain)
SELECT * FROM vp_prod_pms_fnb.Menus AS l LEFT JOIN vp_prod_pms_fnb.Menus AS r ON r.ParentId = l.Id
```

### Join Patterns
- **Single database:** vp_prod_pms_fnb
- **Self-join Menus:** 3 aliases (m1, m2, m3) cho 3 levels
- **Chain JOIN:** m1 → m2 → m3 (2-hop chain)
- **Hierarchical data:** Menu levels (Level = 1, ParentId relationships)
- **No CTEs:** Query đơn giản

---

## View 3: v_master_data_fb_product_list

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_fnb

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Products | Categories | pr.CategoryId = c.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_fnb.Products AS l LEFT JOIN vp_prod_pms_fnb.Categories AS r ON l.CategoryId = r.Id
```

### Join Patterns
- **Single database:** vp_prod_pms_fnb
- **Simple LEFT JOIN:** 1 JOIN
- **No CTEs:** Query đơn giản
- **binToString_35:** Trong SELECT (không phải JOIN)

---

## View 4: v_master_data_fb_table

### Overview
- **Columns:** 5
- **CTEs:** 0
- **Main JOINs:** 3
- **Databases:** vp_prod_pms_fnb

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Tables | Areas | t.AreaId = a.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | No CTE |
| 2 | LEFT JOIN | Areas | Floors | a.FloorId = f.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | Chain | No CTE |
| 3 | LEFT JOIN | Floors | Outlets | f.OutletId = o.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | Chain | No CTE |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Tables to Areas
SELECT * FROM vp_prod_pms_fnb.Tables AS l LEFT JOIN vp_prod_pms_fnb.Areas AS r ON l.AreaId = r.Id

-- JOIN 2: Areas to Floors (chain)
SELECT * FROM vp_prod_pms_fnb.Areas AS l LEFT JOIN vp_prod_pms_fnb.Floors AS r ON l.FloorId = r.Id

-- JOIN 3: Floors to Outlets (chain)
SELECT * FROM vp_prod_pms_fnb.Floors AS l LEFT JOIN vp_prod_pms_fnb.Outlets AS r ON l.OutletId = r.Id
```

### Join Patterns
- **Single database:** vp_prod_pms_fnb
- **Chain JOIN:** Tables → Areas → Floors → Outlets (3-hop chain)
- **All LEFT JOINs:** 3 LEFT, 0 INNER
- **No CTEs:** Query đơn giản
- **GROUP BY:** 4 columns
- **arrayStringConcat:** groupArray aggregation

---

## View 5: v_master_data_menu_detail

### Overview
- **Columns:** 12
- **CTEs:** 0
- **Main JOINs:** 6
- **Databases:** vp_prod_pms_fnb

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | MenuItems | Menus | m.Id = mi.MenuId | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | No CTE |
| 2 | LEFT JOIN | Menus | MenuAvailables | m.RootId = ma.MenuId | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | No CTE |
| 3 | LEFT JOIN | MenuAvailables | Menus (m1) | ma.MenuId = m1.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | Self-join | No CTE |
| 4 | LEFT JOIN | MenuAvailables | Outlets | ma.OutletId = o.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | No CTE |
| 5 | LEFT JOIN | MenuItems | Products | mi.ItemId = pd.Id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | No CTE |
| 6 | LEFT JOIN | MenuItems | Prices | mi.ItemId = p.ItemId | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: MenuItems to Menus
SELECT * FROM vp_prod_pms_fnb.MenuItems AS l LEFT JOIN vp_prod_pms_fnb.Menus AS r ON r.Id = l.MenuId

-- JOIN 2: Menus to MenuAvailables
SELECT * FROM vp_prod_pms_fnb.Menus AS l LEFT JOIN vp_prod_pms_fnb.MenuAvailables AS r ON l.RootId = r.MenuId

-- JOIN 3: MenuAvailables to Menus (self-join)
SELECT * FROM vp_prod_pms_fnb.MenuAvailables AS l LEFT JOIN vp_prod_pms_fnb.Menus AS r ON l.MenuId = r.Id

-- JOIN 4: MenuAvailables to Outlets
SELECT * FROM vp_prod_pms_fnb.MenuAvailables AS l LEFT JOIN vp_prod_pms_fnb.Outlets AS r ON l.OutletId = r.Id

-- JOIN 5: MenuItems to Products
SELECT * FROM vp_prod_pms_fnb.MenuItems AS l LEFT JOIN vp_prod_pms_fnb.Products AS r ON l.ItemId = r.Id

-- JOIN 6: MenuItems to Prices
SELECT * FROM vp_prod_pms_fnb.MenuItems AS l LEFT JOIN vp_prod_pms_fnb.Prices AS r ON l.ItemId = r.ItemId
```

### Join Patterns
- **Single database:** vp_prod_pms_fnb
- **All LEFT JOINs:** 6 LEFT, 0 INNER
- **Self-join Menus:** 2 aliases (m, m1)
- **Complex aggregation:** SUM với multiIf conditions
- **GROUP BY:** 8 columns
- **Price calculation:** Type IN (2, 3, 4, 5) cho price, svc, sct, vat

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| Categories | vp_prod_pms_fnb | 2 | 2 |
| Properties | vp_prod_pms_fnb | 1 | 1 |
| Menus | vp_prod_pms_fnb | 3 | 3 |
| Products | vp_prod_pms_fnb | 2 | 2 |
| Tables | vp_prod_pms_fnb | 1 | 1 |
| Areas | vp_prod_pms_fnb | 1 | 1 |
| Floors | vp_prod_pms_fnb | 1 | 1 |
| Outlets | vp_prod_pms_fnb | 2 | 2 |
| MenuItems | vp_prod_pms_fnb | 1 | 1 |
| MenuAvailables | vp_prod_pms_fnb | 1 | 1 |
| Prices | vp_prod_pms_fnb | 1 | 1 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 0 | 0% |
| LEFT JOIN | 13 | 100% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_pms_fnb | 5 | 11 |

---

## Join Patterns Summary

### Pattern 1: Single Database
- **Views:** Tất cả 5 views
- **Database:** vp_prod_pms_fnb
- **Risk:** Thấp - Không có cross-database overhead

### Pattern 2: Self-Join Menus
- **Views:** v_master_data_fb_menu_list, v_master_data_menu_detail
- **Aliases:** Tối đa 3 (m1, m2, m3)
- **Purpose:** Hierarchical menu levels
- **Risk:** Thấp

### Pattern 3: Chain JOINs
- **Views:** v_master_data_fb_menu_list, v_master_data_fb_table
- **Chain depth:** Tối đa 3 hops (Tables → Areas → Floors → Outlets)
- **Risk:** Thấp

### Pattern 4: No CTEs
- **Views:** Tất cả 5 views
- **Pattern:** Simple direct queries
- **Risk:** Thấp

### Pattern 5: All LEFT JOINs
- **Views:** v_master_data_fb_menu_list (2), v_master_data_fb_table (3), v_master_data_menu_detail (6)
- **Pattern:** 100% LEFT JOINs
- **Risk:** Thấp

### Pattern 6: GROUP BY Aggregation
- **Views:** v_master_data_fb_table, v_master_data_menu_detail
- **Pattern:** groupArray, arrayStringConcat, SUM với multiIf
- **Risk:** Trung bình

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| Self-join Menus | 2/5 | LOW |
| Chain JOINs | 2/5 | LOW |
| GROUP BY aggregation | 2/5 | MEDIUM |
| No CTEs | 5/5 | LOW (positive) |
| Single database | 5/5 | LOW (positive) |
| All LEFT JOINs | 3/5 | LOW |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 13 |
| Total CTEs | 0 |
| CTEs Resolved to Tables | 0 |
| Unique Tables | 11 |
| Unique Databases | 1 |
| Avg JOINs per View | 2.6 |
| Max JOINs (v_master_data_menu_detail) | 6 |
| Min JOINs (v_master_data_fb_category, v_master_data_fb_product_list) | 1 |
| INNER JOINs | 0 (0%) |
| LEFT JOINs | 13 (100%) |
| Cross-database JOINs | 0 (0%) |
| Self-joins | 5 (38.5%) |

---

## Comparison with Previous Phases

| Metric | Phase 1 | Phase 2b | Phase 3a | Phase 3b | Phase 4a | Phase 4b |
|--------|---------|----------|----------|----------|----------|----------|
| Views | 5 | 5 | 5 | 5 | 5 | 5 |
| Total JOINs | 19 | 31 | 27 | 37 | 17 | 13 |
| Total CTEs | 15 | 34 | 38 | 36 | 22 | 0 |
| Unique Tables | 13 | 19 | 20 | 15 | 18 | 11 |
| Unique Databases | 6 | 6 | 6 | 3 | 8 | 1 |
| Avg JOINs/View | 3.8 | 6.2 | 5.4 | 7.4 | 3.4 | 2.6 |
| INNER JOIN % | 31.6% | 51.6% | 29.6% | 10.8% | 29.4% | 0% |
| LEFT JOIN % | 68.4% | 48.4% | 70.4% | 89.2% | 70.6% | 100% |
| Cross-DB JOIN % | 36.8% | 48.4% | 44.4% | 21.6% | 52.9% | 0% |
| Self-join % | 21.1% | 12.9% | 11.1% | 18.9% | 0% | 38.5% |

**Nhận xét Phase 4b:**
- **Đơn giản nhất:** Chỉ 1 database (vp_prod_pms_fnb), 0 CTEs
- **100% LEFT JOINs:** Không có INNER JOIN nào
- **0% Cross-database JOINs:** Tất cả trong cùng database
- **Nhiều self-joins nhất:** 38.5% (Menus hierarchy)
- **Ít JOINs nhất:** Chỉ 13 JOINs (trung bình 2.6/view)
- **Master data F&B:** Các bảng lookup đơn giản

---

## Running Total (6 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 30 |
| Total JOINs | 144 |
| Total CTEs | 145 |
| Unique Tables | ~55+ |
| CSV Registry Rows | 132 |

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
