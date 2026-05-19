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

### Step 6: Validate JOINs via Bytehouse

Sau khi tạo file `master_join.csv`, sử dụng script `bytehouse_query.py` để thực thi từng câu `join_sql` và xác thực tính hợp lệ của phép JOIN.

**Quy trình:**
1. Đọc file `master_join.csv`
2. Với mỗi dòng, lấy giá trị cột `join_sql`
3. Thực thi query qua `bytehouse_query.py`:
   ```bash
   python bytehouse_query.py --query "<join_sql>"
   ```
4. Ghi nhận kết quả:
   - Query chạy thành công (trả về kết quả) → `status = valid`
   - Query lỗi (syntax error, table not found, permission denied, timeout, v.v.) → `status = not_valid`
   - Lỗi chi tiết ghi vào cột `error_message` (nếu có)
5. Update file `master_join.csv`:
   - Thêm cột `status` (valid / not_valid)
   - Thêm cột `error_message` (để trống nếu valid)
   - Ghi đè file với dữ liệu đã update (giữ nguyên các dòng cũ, chỉ thêm cột mới)

**Lưu ý:**
- Nếu `bytehouse_query.py` không tồn tại hoặc không chạy được → đánh dấu tất cả là `not_valid` với error_message = "bytehouse_query.py unavailable"
- Timeout query: set timeout phù hợp (ví dụ 30s per query)
- Không sửa đổi `join_sql` — thực thi nguyên văn

## Output Files

**Output 1: Markdown Report**
- File: `output/db-analyzer/<database>/<view_name>.md`
- Nội dung: Báo cáo chi tiết theo cấu trúc Step 5

**Output 2: Master Join Registry (CSV)**
- File: `output/db-analyzer/master_join.csv`
- Nội dung: Bảng tổng hợp TẤT CẢ phép JOIN từ tất cả các views đã phân tích
- **Append mode** — mỗi lần chạy, ghi thêm dòng mới vào file (không ghi đè)

```
IF file exists:
    Append new rows (skip header)
ELSE:
    Create file with header, then write rows
```

**CSV Columns:**
| Column | Mô tả |
|--------|-------|
| view_name | Tên view đang phân tích |
| source_db | Database của bảng bên trái JOIN |
| source_table | Bảng bên trái JOIN (base table sau khi trace CTE) |
| source_column | Column bên trái trong điều kiện JOIN |
| target_db | Database của bảng bên phải JOIN |
| target_table | Bảng bên phải JOIN (base table sau khi trace CTE) |
| target_column | Column bên phải trong điều kiện JOIN |
| condition | Điều kiện JOIN đầy đủ (ON clause) |
| join_sql | Câu SQL tái hiện phép join hoàn chỉnh (LIMIT 100) |
| status | Kết quả validation: `valid` hoặc `not_valid` |
| error_message | Chi tiết lỗi (nếu not_valid, để trống nếu valid) |

**Ví dụ CSV:**
```csv
view_name,source_db,source_table,source_column,target_db,target_table,target_column,condition,join_sql
v_alerts,vp_prod_ops_front_office,ReservationAlert,CodeId,vp_prod_ops_front_office,AlertConfig,Id,reservation_alert.CodeId = alert_config.Id,"SELECT * FROM ReservationAlert ra INNER JOIN AlertConfig ac ON ra.CodeId = ac.Id LIMIT 100"
```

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
