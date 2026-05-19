---
name: view-join-analytis
description: |
  Phân tích các phép JOIN trong Bytehouse view DDL documentation.
  Đọc file .md chứa DDL của views, trích xuất và phân tích tất cả JOIN operations,
  CTEs, join patterns, cross-database joins, và phát hiện các vấn đề performance tiềm ẩn.
  Sử dụng khi cần: phân tích view complexity, audit JOIN patterns, tối ưu query performance,
  mapping view columns đến source tables.
license: MIT
metadata:
  author: Leader (DA3)
  version: "1.0.0"
  tags: [view, join, analysis, bytehouse, ddl, performance, cte, cross-database, datamart]
---

# View Join Analyzer

Phân tích các phép JOIN trong Bytehouse view DDL documentation để phát hiện patterns, cross-database joins, và các vấn đề performance tiềm ẩn.

## What This Skill Does

- Đọc DDL từ view documentation files (.md)
- Trích xuất TẤT CẢ phép JOIN (INNER, LEFT, RIGHT, CROSS)
- Phân tích CTEs (Common Table Expressions) và dependencies
- Phát hiện join patterns phổ biến (self-joins, chain joins, composite keys)
- Xác định cross-database JOINs
- Đánh giá rủi ro performance
- Tạo báo cáo join analysis chi tiết

## Scope

**Handles:** Reading view DDL docs, extracting JOINs, CTE analysis, pattern detection, cross-database mapping, performance risk assessment

**Does NOT handle:** Query execution, performance tuning recommendations, writing/modifying views

**Security:** Read-only analysis, no modifications

## Required Input

1. **View documentation path** — thư mục chứa các file .md với DDL (ví dụ: `output/bytehouse-doc/datamart_v2/views/simple/`)
2. **Số views cần phân tích** — có thể phân tích từng batch (Phase 1: 5 views, Phase 2: toàn bộ)

## Workflow

### Step 1: Discovery

Liệt kê tất cả file .md trong thư mục views. Đếm số lượng views.

```bash
ls <view_path>/*.md | wc -l
```

Chọn views cần phân tích (có thể theo độ phức tạp, alphabetical, hoặc batch size).

### Step 2: Read & Parse DDL

Với mỗi view file .md:

1. Đọc toàn bộ file
2. Trích xuất SQL DDL từ code block (CREATE VIEW ... AS SELECT ...)
3. Xác định:
   - Tên view
   - Số columns
   - Engine type

### Step 3: Extract CTEs

Phân tích CTEs (WITH ... AS):

| Thông tin | Cách trích xuất |
|-----------|------------------|
| CTE Name | Tên trước `AS (` |
| Source Table | FROM/JOIN clause trong CTE |
| Source Database | Prefix trước dấu `.` (ví dụ: `vp_prod_ops_front_office`) |
| Filter Conditions | WHERE clause trong CTE |
| Aggregations | GROUP BY, SUM, COUNT trong CTE |

Tạo bảng CTEs cho mỗi view:

```markdown
### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| reservation | Reservation | vp_prod_ops_front_office | Status NOT IN ('Canceled') |
| profiles | PmsProfile | vp_prod_ops_front_office | - |
```

### Step 4: Extract JOIN Operations

Với mỗi view, liệt kê TẤT CẢ phép JOIN:

| # | Join Type | Left Table | Right Table | Join Condition |
|---|-----------|------------|-------------|----------------|
| 1 | INNER JOIN | reservation | pro_hotel | binToString(reservation.PropertyId) = pro_hotel.bin_hotel_id |
| 2 | LEFT JOIN | reservation | profiles | reservation.ReservationId = profiles.ReservationId |

**Join Types cần phát hiện:**
- INNER JOIN
- LEFT JOIN (LEFT OUTER JOIN)
- RIGHT JOIN (RIGHT OUTER JOIN)
- CROSS JOIN
- Implicit joins (comma-separated tables trong FROM)
- JOIN trong CTEs (không chỉ main query)

### Step 5: Detect Join Patterns

Phân tích patterns xuất hiện xuyên suốt các views:

| Pattern | Dấu hiệu nhận biết | Ví dụ |
|---------|---------------------|-------|
| Self-join | Cùng 1 table với nhiều aliases | PmsProfile as c, d1, d2 |
| Chain JOIN | JOIN chain > 3 hops | A → B → C → D |
| Composite key JOIN | Nhiều columns trong ON clause | ON a.id = b.id AND a.date = b.date |
| Cross-database JOIN | Tables từ不同 databases | front_office JOIN pms_property |
| binToString conversion | Binary-to-string trong JOIN condition | binToString(reservation.PropertyId) = pro_hotel.id |
| String concatenation | CONCAT trong JOIN condition | concat(date, name) = concat(date, name) |
| Date-based JOIN | Date comparison trong JOIN | ON a.arrival_date = b.staying_date |

### Step 6: Assess Performance Risks

Đánh giá rủi ro cho mỗi view:

| Risk Factor | Severity | Dấu hiệu |
|-------------|----------|----------|
| Self-joins (nhiều aliases) | HIGH | ≥ 3 aliases của cùng table |
| binToString trong JOIN | MEDIUM | Chuyển đổi binary trong ON clause |
| String concatenation trong JOIN | MEDIUM | CONCAT/|| trong điều kiện JOIN |
| Chain JOINs (>3 tables) | MEDIUM | Path dài từ table A → B → C → D |
| Composite key JOINs | MEDIUM | Nhiều columns trong ON |
| Cross-database JOINs | MEDIUM | Tables từ ≥ 2 databases |
| GROUP BY nhiều columns | MEDIUM | ≥ 10 columns trong GROUP BY |
| UNION ALL với large datasets | MEDIUM | UNION ALL giữa 2+ result sets lớn |
| LIMIT 1 BY | LOW | Deduplication trên large dataset |
| No index hints | LOW | Không có index specification |

### Step 7: Cross-View Analysis

Tổng hợp patterns xuyên suốt tất cả views đã phân tích:

1. **Common Join Patterns** — patterns xuất hiện trong nhiều views
2. **Tables Used Across Views** — frequency table usage
3. **Join Type Distribution** — tỷ lệ INNER vs LEFT vs RIGHT vs CROSS
4. **Database Cross-reference** — mapping nào databases nào hay JOIN với nhau
5. **Recommended Indexes** — gợi ý indexes dựa trên patterns phổ biến

### Step 8: Generate Output

Tạo file báo cáo với cấu trúc:

```markdown
# Join Analysis Phase [N] - [X] Views

## Database: [database_name]
## Analysis Date: [date]
## Views Analyzed: [list of views]

---

## View 1: [view_name]

### Overview
- **Columns:** [count]
- **Tables in CTEs:** [count] tables
- **Main JOINs:** [count] JOIN operations
- **Databases:** [list of databases]

### CTEs (Common Table Expressions)
[Bảng CTEs]

### JOIN Analysis
[Bảng JOINs chi tiết]

### Join Patterns
- Pattern 1
- Pattern 2

### Potential Issues
1. Issue 1
2. Issue 2

---

[Repeat for each view]

---

## Cross-View Analysis

### Common Join Patterns
[Bảng patterns]

### Tables Used Across Views
[Bảng frequency]

### Join Type Distribution
[Bảng distribution]

### Performance Risk Factors
[Bảng risks]

### Recommended Indexes
[Bảng indexes]

---

## Summary Statistics
[Bảng tổng kết]
```

## Output Files

**File duy nhất:** `output/db-analyzer/<agent>/join-analysis-phase[N].md`

## Error Handling

- **No DDL found:** Report error, check file format
- **Cannot parse SQL:** Mark view as UNPARSEABLE, continue với views khác
- **Empty view file:** Skip, report trong summary

## Best Practices

1. ✅ Phân tích TẤT CẢ JOINs — bao gồm cả trong CTEs, không chỉ main query
2. ✅ Phát hiện self-joins — count số aliases của cùng table
3. ✅ Xác định cross-database JOINs — quan trọng cho performance
4. ✅ Đánh giá binToString conversions — overhead đáng kể
5. ✅ Không đưa recommendations — analysis only (trừ Recommended Indexes trong cross-view)
6. ✅ Phân tích theo batches — Phase 1: 5 views phức tạp nhất, Phase 2: toàn bộ
7. ✅ Cross-view analysis — patterns xuyên suốt nhiều views có giá trị cao nhất

## Example

**User:** "Phân tích 5 views đơn giản nhất trong bytehouse-doc/datamart_v2/views/simple/"

**Agent:** "Analyzing view JOINs using view-join-analytis skill...

Step 1: Found 78 view files
Step 2: Selected 5 most complex views for Phase 1
Step 3: Extracting CTEs...
Step 4: Extracting JOIN operations...
Step 5: Detecting join patterns...
Step 6: Assessing performance risks...
Step 7: Cross-view analysis...
Step 8: Generating report...

## Results
- Total Views Analyzed: 5
- Total JOINs: 50
- INNER JOINs: 4 (8%)
- LEFT JOINs: 46 (92%)
- Cross-database JOINs: 4 databases
- Performance Risks: 8 factors identified

Generated: output/db-analyzer/DA3/join-analysis-phase1.md"

---

**Scope:** Read-only DDL analysis. No query execution. No modifications.
