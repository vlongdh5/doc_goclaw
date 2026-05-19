---
name: database-er-diagram
description: Phân tích tài liệu database, suy luận quan hệ giữa các bảng, validate bằng query và sinh ER diagram (Mermaid)
author: fox-spirit
version: 1.0.0
tags: database, er-diagram, relationship, validation, documentation, bytehouse, clickhouse
---

# Database ER Diagram Generator Skill

## Mục Đích

Skill này tự động tạo ER diagram từ tài liệu markdown của database, bao gồm:
1. Đọc và phân tích tài liệu của tất cả bảng trong database
2. Suy luận mối quan hệ giữa các bảng (FK, naming conventions, business context)
3. Viết validation queries để kiểm tra mỗi quan hệ
4. Chạy validation với script tổng quát (LIMIT để đánh giá nhanh)
5. Sinh ER diagram (Mermaid format) tổng hợp tất cả quan hệ

## Chính Sách PII

- ✅ **LUÔN INCLUDE** tất cả tables, bao gồm PII tables
- ✅ **KHÔNG exclude** bất kỳ table nào vì lý do PII
- ✅ **KHÔNG mask** data trong validation queries
- ⚠️ **CẢNH BÁO** rõ ràng trong output về PII presence
- ⚠️ **KHUYẾN NGHỊ** access control và compliance trong báo cáo

**Lý do:** Skill dùng cho internal analysis. User đã có database access → đã có quyền truy cập. Responsibility thuộc về user về compliance.

## Cách Dùng

### Cách 1: Sử dụng trong conversation

```
use_skill('database-er-diagram', {
    'database_path': 'output/bytehouse-doc/vp_prod_ops_front_office/',
    'database_name': 'vp_prod_ops_front_office',
    'output_path': 'output/er-diagram/vp_prod_ops_front_office/',
    'limit': 1000
})
```

### Cách 2: Chạy script trực tiếp

```bash
# Generate ER diagram
python3 skills/database-er-diagram/scripts/generate_er_diagram.py \
    --database-path output/bytehouse-doc/vp_prod_ops_front_office/ \
    --database-name vp_prod_ops_front_office \
    --output-path output/er-diagram/vp_prod_ops_front_office/ \
    --limit 1000

# Run validation queries
python3 skills/database-er-diagram/scripts/validate_relationships.py \
    --database vp_prod_ops_front_office \
    --queries output/er-diagram/vp_prod_ops_front_office/validation_queries.sql \
    --limit 1000
```

## Input Parameters

| Parameter | Type | Required | Default | Mô Tả |
|-----------|------|----------|---------|-------|
| `database_path` | string | ✅ | - | Path đến thư mục chứa tài liệu database (.md files) |
| `database_name` | string | ✅ | - | Tên database/schema (ví dụ: `vp_prod_ops_front_office`) |
| `output_path` | string | ❌ | `output/er-diagram/<database_name>/` | Path lưu kết quả output |
| `limit` | integer | ❌ | 1000 | Số dòng tối đa khi chạy validation queries |

## Output Files

| File | Mô Tả |
|------|-------|
| `ER_DIAGRAM.md` | Mermaid ER diagram + danh sách quan hệ + PII warning |
| `validation_queries.sql` | Tất cả validation queries (1 per relationship) |
| `validation_results.json` | Kết quả chạy validation (JSON format) |
| `validation_report.md` | Báo cáo chi tiết: valid/invalid relationships, issues, recommendations |
| `scripts/validate_relationships.py` | Script tổng quát để chạy validation queries |

## Quy Trình Thực Hiện

### Bước 1: Đọc tài liệu markdown
- Tìm tất cả file `.md` trong `database_path`
- Parse mỗi file để extract: table_name, columns, primary_key, foreign_keys, relationships, record_count, pii_columns
- Build TableInfo objects

### Bước 2: Suy luận quan hệ
- **Từ FK declarations:** Đọc từ section "Constraints & Indexes" và "Quan hệ với bảng khác"
- **Từ naming conventions:** Columns ending với 'Id' (CustomerId → Customer.Id)
- **Từ business context:** Reservation → CheckIn, CheckIn → RoomAssignment, v.v.
- Assign confidence levels: high (FK declared), medium (naming), low (heuristic)

### Bước 3: Viết validation queries
Sử dụng 3 templates:
1. **FK Validity (orphan check):** % records có FK valid
2. **Cardinality check:** one-to-many, many-to-one, one-to-one
3. **Null rate check:** % NULL trong FK columns

### Bước 4: Chạy validation
- Execute mỗi query với LIMIT (default 1000)
- Parse results: match_percent, orphan_count, null_rate
- Determine status: valid (>95%), warning (80-95%), invalid (<80%)

### Bước 5: Sinh ER Diagram
- Generate Mermaid ER diagram syntax
- Include table names, columns, PK/FK indicators
- Add relationship lines với labels
- Add PII indicators (🔴) cho sensitive columns

### Bước 6: Viết output files
- Write tất cả files vào `output_path`
- Include PII warning ở đầu ER_DIAGRAM.md

## Validation Query Templates

### Template 1: FK Validity
```sql
SELECT 
    '{from_table}.{from_col} → {to_table}.{to_col}' as relationship,
    COUNT(*) as total,
    COUNT(t2.{to_col}) as matched,
    ROUND(matched * 100.0 / total, 2) as match_pct,
    COUNT(*) - COUNT(t2.{to_col}) as orphans
FROM {db}.{from_table} t1
LEFT JOIN {db}.{to_table} t2 ON t1.{from_col} = t2.{to_col}
LIMIT {limit};
```

### Template 2: Cardinality
```sql
SELECT 
    COUNT(DISTINCT from_col) as unique_from,
    COUNT(DISTINCT to_col) as unique_to,
    ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT from_col), 2) as avg_per_from
FROM {db}.{from_table}
WHERE from_col IS NOT NULL
LIMIT {limit};
```

### Template 3: Null Rate
```sql
SELECT 
    COUNT(*) as total,
    COUNT({col}) as not_null,
    ROUND(not_null * 100.0 / total, 2) as not_null_pct
FROM {db}.{table}
LIMIT {limit};
```

## Mermaid ER Diagram Format

```mermaid
erDiagram
    RESERVATION ||--o{ CHECKIN : "has"
    RESERVATION }o--|| CUSTOMER : "belongs to"
    CHECKIN ||--o{ ROOMASSIGNMENT : "assigns"
    
    RESERVATION {
        FixedString(16) Id PK
        FixedString(16) CustomerId FK
        DateTime64(3) CreatedAt
    }
    
    PMSPROFILE {
        FixedString(16) Id PK
        String email 🔴
        String phone 🔴
        String name 🔴
    }
```

## Output Format Example

### ER_DIAGRAM.md
```markdown
# ER Diagram: vp_prod_ops_front_office

## 🔴 CẢNH BÁO PII

Diagram này bao gồm các tables chứa PII:
- PmsProfile (24M records, 66 columns với PII)

**Lưu ý:** Chỉ sử dụng cho internal analysis. Tuân thủ GDPR.

## 📊 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| Database | vp_prod_ops_front_office |
| Số bảng | 25 |
| Số quan hệ | 52 |
| Ngày tạo | 2026-04-11 |

## 🔗 Danh Sách Quan Hệ

| # | From | To | Type | Confidence | Validation |
|---|------|-----|------|------------|------------|
| 1 | Reservation.CustomerId | Customer.Id | many-to-one | high | ✅ 99.8% |
| 2 | CheckIn.RoomAssignmentId | RoomAssignment.Id | many-to-one | high | ✅ 85.2% ⚠️ |

## 📈 ER Diagram

```mermaid
erDiagram
    ...
```

## ⚠️ Issues Phát Hiện

| Issue | Mức độ | Khuyến nghị |
|-------|--------|-------------|
| 15% CheckIn không có RoomAssignment | Medium | Investigate business process |
```

## Dependencies

| Package | Version | Mục Đích |
|---------|---------|----------|
| bytehouse-driver | latest | Kết nối Bytehouse |
| python-dotenv | latest | Load config từ .env |
| argparse | builtin | CLI parsing |
| json | builtin | Output results |
| glob | builtin | Find .md files |
| re | builtin | Parse markdown |

## Lưu Ý Quan Trọng

1. **PII Handling:** Tất cả tables được include. User chịu trách nhiệm compliance.
2. **LIMIT:** Validation queries giới hạn 1000 dòng để đánh giá nhanh, không phải toàn bộ data.
3. **Confidence Levels:**
   - **high:** FK declared trong tài liệu
   - **medium:** Naming convention (CustomerId → Customer)
   - **low:** Heuristic/business context
4. **Validation Status:**
   - **valid:** >95% match
   - **warning:** 80-95% match
   - **invalid:** <80% match
5. **Bytehouse Connection:** Cần .env file với BYTEHOUSE_HOST, BYTEHOUSE_PORT, BYTEHOUSE_USER, BYTEHOUSE_PASSWORD

## Test Cases

### Test 1: Database nhỏ (transportation)
```bash
python3 scripts/generate_er_diagram.py \
    --database-path output/bytehouse-doc/vp_prod_aux_transportation/ \
    --database-name vp_prod_aux_transportation \
    --output-path output/er-diagram/vp_prod_aux_transportation/
```

### Test 2: Database lớn (front_office)
```bash
python3 scripts/generate_er_diagram.py \
    --database-path output/bytehouse-doc/vp_prod_ops_front_office/ \
    --database-name vp_prod_ops_front_office \
    --output-path output/er-diagram/vp_prod_ops_front_office/
```

## Troubleshooting

| Lỗi | Nguyên nhân | Giải pháp |
|-----|-------------|-----------|
| Connection refused | Sai .env config | Kiểm tra BYTEHOUSE_* variables |
| No .md files found | Sai database_path | Kiểm tra path tồn tại |
| Permission denied | Thiếu quyền database | Request access từ DBA |
| Memory error | LIMIT quá lớn | Giảm limit xuống 100-500 |

## License

Internal use only. Không distribute ra ngoài organization.

## Changelog

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2026-04-11 | Initial release |
