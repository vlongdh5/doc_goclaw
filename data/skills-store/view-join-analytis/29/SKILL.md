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
- Tạo báo cáo join analysis chi tiết

## Scope

**Handles:** Reading view DDL docs, extracting JOINs, CTE analysis, pattern detection, cross-database mapping

**Does NOT handle:** Query execution, performance tuning recommendations, writing/modifying views

**Security:** Read-only analysis, no modifications

## Required Input

1. **View documentation path** — thư mục chứa các file .md với DDL (ví dụ: `output/bytehouse-doc/datamart_v2/views/simple/`)

## Workflow

### Step 1: Read & Parse DDL

Với mỗi view file .md:

1. Đọc toàn bộ file
2. Trích xuất SQL DDL từ code block (CREATE VIEW ... AS SELECT ...)
3. Xác định:
   - Tên view
   - Số columns
   - Engine type

### Step 2: Extract CTEs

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

### Step 2b: Trace CTEs to Base Tables

Với mỗi CTE, truy vết ngược tới bảng gốc (base table) — tức là bảng vật lý cuối cùng mà CTE tham chiếu đến (không phải CTE khác).

Mục tiêu: Nếu không có CTE, có thể viết lại phép JOIN trực tiếp với các bảng gốc, kèm theo các điều kiện filter/aggregation đã có trong CTE.

Quy trình:
1. Với mỗi CTE, xác định source table trong FROM/JOIN clause
2. Nếu source table là CTE khác → tiếp tục truy vết xuống CTE đó
3. Lặp lại cho tới khi gặp bảng vật lý (không phải CTE)
4. Ghi nhận toàn bộ chain: CTE → CTE trung gian → Base Table
5. Thu thập tất cả filter conditions và aggregations dọc chain

Tạo bảng CTE Tracing cho mỗi view:

```markdown
### CTE Tracing (Base Table Resolution)
| CTE Name | Chain | Base Table | Base Database | Accumulated Filters |
|----------|-------|------------|---------------|---------------------|
| reservation | reservation → Reservation | Reservation | vp_prod_ops_front_office | Status NOT IN ('Canceled') |
| cte_filtered | cte_filtered → reservation → Reservation | Reservation | vp_prod_ops_front_office | Status NOT IN ('Canceled') AND date > '2024-01-01' |
```

### Step 3: Extract JOIN Operations

Với mỗi view, liệt kê TẤT CẢ phép JOIN:


- INNER JOIN
- LEFT JOIN (LEFT OUTER JOIN)
- RIGHT JOIN (RIGHT OUTER JOIN)
- CROSS JOIN
- Implicit joins (comma-separated tables trong FROM)
- JOIN trong CTEs (không chỉ main query)

### Step 4: Detect Join Patterns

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

### Step 5: Generate Output

Tạo file output:

**Markdown Report** — `output/db-analyzer/<database>/<view_name>.md`

Tạo file báo cáo với cấu trúc:

```markdown
# Join Analysis - [view_name]

## Database: [database_name]
## Analysis Date: [date]
## Views Analyzed: [views]

---

## View 1: [view_name]

### Overview
- **Columns:** [count]
- **Tables in CTEs:** [count] tables
- **Main JOINs:** [count] JOIN operations
- **Databases:** [list of databases]

### CTEs (Common Table Expressions)
[Bảng CTEs]

### CTE Tracing (Base Table Resolution)
[Bảng CTE Tracing]

### JOIN Analysis
[Bảng JOINs chi tiết]

### Join Patterns
- Pattern 1
- Pattern 2

---

[Bảng tổng kết]
```

## Output Files

**Markdown Report**
- File: `output/db-analyzer/<database>/<view_name>.md`
- Nội dung: Báo cáo chi tiết theo cấu trúc Step 5

## Error Handling

- **No DDL found:** Report error, check file format
- **Cannot parse SQL:** Mark view as UNPARSEABLE, continue với views khác
- **Empty view file:** Skip, report trong summary

## Best Practices

1. ✅ Phân tích TẤT CẢ JOINs — bao gồm cả trong CTEs, không chỉ main query
2. ✅ Phát hiện self-joins — count số aliases của cùng table
3. ✅ Xác định cross-database JOINs
4. ✅ Phát hiện binToString conversions trong JOIN conditions
5. ✅ Không đưa recommendations — analysis only
6. ✅ Mỗi view → 1 file output riêng: `output/db-analyzer/<database>/<view_name>.md`



---

**Scope:** Read-only DDL analysis. No query execution. No modifications.
