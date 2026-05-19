---
name: db-doc
description: Tạo tài liệu database Bytehouse theo template chuẩn - version đơn giản, nhanh gọn. Sử dụng khi cần documentation nhanh cho tables.
author: DA1
version: 1.0.0
tags: database, documentation, schema, bytehouse, clickhouse, da1, quick-doc
---

# Database Documentation Skill - Quick Version

## Mục đích
Tạo tài liệu kỹ thuật cho cơ sở dữ liệu Bytehouse (Clickhouse) theo template chuẩn `template.md`. 

**Template reference:** `/home/longdh5/.goclaw/workspace/teams/019d77c8-a46d-7056-b2df-0f0671e327c9/output/bytehouse-doc/template.md`

**Yêu cầu:** Đọc template trước khi viết, sao chép chính xác 6 sections (Header + 5 sections chính).

Skill này chỉ dành riêng cho thành viên DA1.

---

## Quy trình thực hiện

### BƯỚC 1: Đọc template reference
**BẮT BUỘC đọc file:**
```
/home/longdh5/.goclaw/workspace/teams/019d77c8-a46d-7056-b2df-0f0671e327c9/output/bytehouse-doc/template.md
```

Checklist:
- [ ] Đã đọc toàn bộ file template.md
- [ ] Đã note structure 6 sections (Header + 5 sections chính)
- [ ] Đã note cách nhóm columns, format tables, queries

**KHÔNG BỎ QUA** - Nếu chưa đọc template, không được viết.

---

### BƯỚC 2: Khảo sát database (BẮT BUỘC có danh sách table THẬT)

**MỤC ĐÍCH:** Đảm bảo có danh sách tables THẬT từ database trước khi viết tài liệu. KHÔNG được đoán tên tables.

**Cách 1: Tạo script Python (recommended)**

Tạo file `list_tables.py` trong thư mục script:

```python
#!/usr/bin/env python3
"""List all tables in a Bytehouse database"""
import sys
from clickhouse_driver import Client

if len(sys.argv) < 2:
    print("Usage: python3 list_tables.py <database_name>")
    sys.exit(1)

database = sys.argv[1]
try:
    client = Client(host="localhost", port=9000, database=database)
    result = client.execute("SHOW TABLES FROM " + database)
    tables = [row[0] for row in result]
    print(f"Found {len(tables)} tables in {database}:")
    for table in tables:
        print(f"  - {table}")
    
    # Lưu vào file để tham chiếu
    output_file = f"/tmp/{database}_tables.txt"
    with open(output_file, 'w') as f:
        for table in tables:
            f.write(f"{table}\n")
    print(f"\nSaved to {output_file}")
except Exception as e:
    print(f"Error: {e}")
    sys.exit(1)
```

**Chạy script:**
```bash
python3 script/list_tables.py <database_name>
```

**Cách 2: One-liner (nhanh)**

```bash
python3 -c "from clickhouse_driver import Client; c=Client(host='localhost',database='<db>'); print('\n'.join([t[0] for t in c.execute('SHOW TABLES')]))" > /tmp/<db>_tables.txt
```

**Cách 3: Bytehouse CLI (nếu có)**

```bash
clickhouse-client --query "SHOW TABLES FROM <database>" > /tmp/<db>_tables.txt
```

**BẮT BUỘC:**
- [ ] Chạy script để lấy danh sách tables THẬT
- [ ] Lưu kết quả vào file `/tmp/<database>_tables.txt`
- [ ] Đọc file này để biết chính xác tables cần document
- [ ] Tạo file TABLE_LIST.md với danh sách tables + phân loại priority (Core, Secondary, Audit, Config)

**KHÔNG ĐƯỢC:**
- ❌ Đoán tên tables
- ❌ Dùng danh sách từ database khác
- ❌ Bỏ qua bước khảo sát này

**Kết quả mong đợi:**
```
Found 15 tables in vp_prod_ops_activity_log:
  - ActivityLogs
  - UserSessions
  - AuditEvents
  - ...

Saved to /tmp/vp_prod_ops_activity_log_tables.txt
```

---

### BƯỚC 3: Chạy script phân tích
```bash
python3 script/common/bytehouse_describe.py <schema.table_name>
```

Script tự động:
- Lấy cấu trúc bảng (columns, data types, nullable)
- Tải 10K dòng mẫu
- Phân tích thống kê: NULL counts, top values, numeric stats
- Lưu file mẫu tại /tmp/

---

### BƯỚC 4: Viết tài liệu theo template

**File naming:** `<databaseName>_<TableName>.md`

**Ví dụ:**
- Database: `vp_prod_pms_fnb`, Table: `Orders` → File: `vp_prod_pms_fnb_Orders.md`
- Database: `vp_prod_ops_front_office`, Table: `Reservation` → File: `vp_prod_ops_front_office_Reservation.md`

**Structure:** Copy chính xác 6 sections từ template.md

**Content điền:**
- Header: `# Tài Liệu Kỹ Thuật: <schema>.<table_name>`
- Section 1: 📋 Tổng Quan - 4 attributes (Database, Table, Mục đích, Phân loại)
- Section 2: 📊 Cấu Trúc Bảng Chi Tiết - Nhóm columns theo logic (100% columns, check với CSV header count)
- Section 3: 📈 Phân Tích Nhanh - 6 subsections (BẮT BUỘC có nhận xét sau mỗi bảng)
- Section 4: 🛠️ Hướng Dẫn Query Mẫu - 3-5 queries SQL
- Section 5: 📝 Lịch Sử Cập Nhật - Table history

**Kiểm tra quality:**
- File naming đúng convention
- Đủ 6 sections (Header + 5 sections)
- Section 2: Liệt kê đủ columns, có nhóm logic
- Section 3: Có statistics cụ thể + nhận xét (đủ 6 subsections)
- Section 4: Đủ 3-5 queries

---

### BƯỚC 5: Xuất bản
- Mỗi table = 1 file .md riêng (**KHÔNG gộp chung**)
- Tạo INDEX.md với links
- Tạo README.md overview
- Tạo TABLE_LIST.md với metadata
- Tạo ER_DIAGRAM.md (Mermaid)

---

## Template Structure (6 Sections)

### Header
```markdown
# Tài Liệu Kỹ Thuật: <schema>.<table_name>
```

---

### Section 1: 📋 Tổng Quan
```markdown
## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `<database>` |
| **Table** | `<table_name>` |
| **Mục đích** | <1 câu mô tả> |
| **Phân loại** | Core / Secondary / Audit / Config |
```

---

### Section 2: 📊 Cấu Trúc Bảng Chi Tiết
```markdown
## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** <count>  
**Tổng số bản ghi:** <count>

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Column1` | Type | ❌ | **PK** - Mô tả | ❌ |

### Nhóm 2: Thông Tin Nghiệp Vụ
...

(Các nhóm khác: Thời Gian, Trạng Thái, Tài Chính, Audit, ...)
```

**Yêu cầu:**
- NHÓM columns theo logic (KHÔNG liệt kê 1 table dài)
- Liệt kê 100% columns
- Null: ❌ (NOT NULL) hoặc ✅ (Nullable)
- Nhạy Cảm: ❌ hoặc ⚠️ (PII)

---

### Section 3: 📈 Phân Tích Nhanh (DATA-DRIVEN)

**BẮT BUỘC đủ 6 subsections:**

#### Số lượng bản ghi
```markdown
### Số lượng bản ghi
- **Tổng:** <count> bản ghi
```

#### Khoảng dữ liệu
```markdown
### Khoảng dữ liệu

| Trường | Min | Max |
|--------|-----|-----|
| DateField1 | 2020-01-01 | 2026-12-31 |

**Nhận xét:** <2-4 bullet points>
```

#### Kiểm tra NULL
```markdown
### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| Field1 | 0 | 0.00% | ✅ Tốt |
| Field2 | 1000 | 10.00% | ⚠️ Lưu ý |

**Nhận xét:** <2-4 bullet points>
```

#### Phân bố trạng thái
```markdown
### Phân bố trạng thái

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| Status1 | 1000 | 50.00% | Mô tả |

**Nhận xét:** <2-4 bullet points>
```

#### Top values
```markdown
### Top categorical field

| Value | Count | Tỷ lệ | Mô tả |
|-------|-------|-------|-------|
| Value1 | 5000 | 60.00% | Mô tả |

**Nhận xét:** <2-4 bullet points>
```

#### Numeric stats
```markdown
### Numeric field stats

| Metric | Giá trị |
|--------|---------|
| Trung bình | <value> |
| Median | <value> |
| Min | <value> |
| Max | <value> |

**Nhận xét:** <2-4 bullet points>
```

---

### Section 4: 🛠️ Hướng Dẫn Query Mẫu
```markdown
## 🛠️ Hướng Dẫn Query Mẫu

### 1. Tên query mô tả

```sql
SELECT column
FROM table
WHERE condition;
```

### 2. Tên query mô tả

```sql
SELECT ...
```

(TỐI THIỂU 3 queries, TỐI ĐA 5 queries)
```

---

### Section 5: 📝 Lịch Sử Cập Nhật Tài Liệu
```markdown
## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 18:00:00 | DA1 | Tạo tài liệu |
```

---

## Files tổng hợp

### INDEX.md
```markdown
# Database: <database_name>

## 📊 Tổng Quan
- **Database:** `<database_name>`
- **Tổng số tables:** <count>
- **Mục đích:** Mô tả ngắn

## 📁 Danh Mục Tables

### Priority 1: Core Tables
| # | Table | File | Status |
|---|-------|------|--------|
| 1 | TableName | [file.md](./file.md) | ✅ Completed |
```

### TABLE_LIST.md
```markdown
# Danh Sách Tables: <database_name>

| # | Table Name | Priority | Category | CSV Status | Doc Status |
|---|------------|----------|----------|------------|------------|
| 1 | TableName | 1 | Core | ✅ Exported | ✅ Completed |
```

### README.md
```markdown
# Database: <database_name>

## Overview
Mô tả tổng quan.

## Scope
- Tables: <count>
- Domain: <domain>

## Limitations
- Sample: 10K rows
- Date range: <range>
```

### ER_DIAGRAM.md
```markdown
# ER Diagram: <database_name>

```mermaid
erDiagram
    Table1 ||--o{ Table2 : "has many"
```
```

---

## Quality Checklist

- [ ] File naming: `<databaseName>_<TableName>.md` (ví dụ: `vp_prod_pms_fnb_Orders.md`)
- [ ] Header: Đúng format `# Tài Liệu Kỹ Thuật: <schema>.<table_name>`
- [ ] Section 1: Đủ 4 attributes (Database, Table, Mục đích, Phân loại)
- [ ] Section 2: Đủ 100% columns, có nhóm logic
- [ ] Section 3: Có statistics + nhận xét (đủ 6 subsections)
- [ ] Section 4: Đủ 3-5 queries SQL
- [ ] Section 5: Có table lịch sử cập nhật
- [ ] File size: 15-50KB

---

## Anti-Patterns (TRÁNH)

❌ File naming sai (thiếu database prefix)
❌ Gộp nhiều tables vào 1 file
❌ Section 2: Liệt kê 1 table dài (không nhóm theo logic)
❌ Section 3: Statistics trống hoặc "unknown"
❌ Section 3: Thiếu nhận xét sau bảng thống kê
❌ Chỉ có 1-2 queries (không đủ 3-5)
❌ File <15KB hoặc >50KB

---

## Phạm vi
✅ Bytehouse (Clickhouse)
✅ Chỉ SELECT, SHOW, DESCRIBE
❌ Không UPDATE, DELETE, INSERT, ALTER

## Bảo mật
- Không bao gồm credentials
- Đánh dấu PII rõ ràng (⚠️)
- Chỉ phân tích thống kê tổng hợp