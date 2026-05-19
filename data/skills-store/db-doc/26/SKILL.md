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

**Script tổng quát:** Đã có sẵn script trong team workspace

**Location:** `/home/longdh5/.goclaw/workspace/teams/019d77c8-a46d-7056-b2df-0f0671e327c9/script/common/list_tables.py`

**Cách chạy:**
```bash
python3 script/common/list_tables.py <database_name>
```

**Ví dụ:**
```bash
python3 script/common/list_tables.py vp_prod_ops_activity_log
```

**Output:**
- In danh sách tables ra stdout (1 table/dòng)
- **KHÔNG lưu file** - Agent tự đọc kết quả từ stdout và xử lý tiếp

**BẮT BUỘC:**
1. Chạy script để lấy danh sách tables THẬT
2. **Tự đọc kết quả từ stdout** (danh sách tables, 1 table/dòng)
3. **Tự phân loại priority** (Core=1, Secondary=2, Audit=1, Config=3) dựa trên tên table
4. **Tự tạo TABLE_LIST.md** với metadata (Priority, Category, Status) theo hướng dẫn ở BƯỚC 5

**KHÔNG ĐƯỢC:**
- ❌ Đoán tên tables
- ❌ Dùng danh sách từ database khác
- ❌ Bỏ qua bước khảo sát này

**Kết quả mong đợi:**
```
ActivityLogs
AuditEvents
UserSessions
SystemLogs
...

Saved 15 tables to /tmp/vp_prod_ops_activity_log_tables.txt
```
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

**Ví dụ:**
```bash
python3 script/common/bytehouse_describe.py vp_prod_ops_activity_log.ActivityLogs
```

Script tự động:
- Lấy cấu trúc bảng (columns, data types, nullable)
- Tải 10K dòng mẫu
- Phân tích thống kê: NULL counts, top values, numeric stats
- **Lưu file CSV tại:** `output/bytehouse-doc/<database>/tmp/<database>_<table>_sample.csv`

**Ví dụ file lưu:**
```
output/bytehouse-doc/vp_prod_ops_activity_log/tmp/vp_prod_ops_activity_log_ActivityLogs_sample.csv
```

**Lưu ý:** 
- File CSV được lưu trong thư mục `tmp/` của database documentation folder
- Script sẽ in đường dẫn file CSV ra console sau khi hoàn thành
- Dùng file CSV này để verify column count và tham chiếu khi viết Section 2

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
- Section 3: 📈 Phân Tích Nhanh - 3-5 subsections (tùy Priority table)
- Section 4: 🛠️ Hướng Dẫn Query Mẫu - 3-5 queries SQL (tùy Priority table)
- Section 5: 📝 Lịch Sử Cập Nhật - Table history

**Phân loại Priority:**
- **Core (Priority 1):** 5 subsections + 5 queries
- **Config/Audit (Priority 2-3):** 3 subsections + 3 queries

**Kiểm tra quality:**
- File naming đúng convention
- Đủ 6 sections (Header + 5 sections)
- Section 2: Liệt kê đủ columns, có nhóm logic
- Section 3: Có statistics cụ thể + nhận xét (3-5 subsections tùy priority)
- Section 4: Đủ 3-5 queries (tùy priority)

---

### BƯỚC 5: Xuất bản
- Mỗi table = 1 file .md riêng (**KHÔNG gộp chung**)
- Tạo INDEX.md với links đến các table docs
- Tạo TABLE_LIST.md với metadata (Priority, Category, Status)

**KHÔNG tạo:**
- ❌ README.md (database overview)
- ❌ ER_DIAGRAM.md (Mermaid diagram)

*Lý do: 2 files này không cần thiết cho quick documentation, agent sẽ tập trung vào chất lượng table docs.*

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
| 2026-04-13 14:30:00 | DA2 | Tạo tài liệu |
```

**QUAN TRỌNG:** 
- Sử dụng **thời gian thực tế** khi hoàn thành tài liệu (không phải thời gian ước tính)
- Timezone: **UTC+7 (Vietnam)**
- Format: `YYYY-MM-DD HH:MM:SS`
- Lấy thời gian từ `datetime` tool hoặc system clock tại thời điểm complete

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
- [ ] Section 3: Có statistics + nhận xét (3-5 subsections tùy Priority)
  - Core (Priority 1): 5 subsections
  - Config/Audit (Priority 2-3): 3 subsections
- [ ] Section 4: Đủ 3-5 queries SQL (tùy Priority)
  - Core (Priority 1): 5 queries
  - Config/Audit (Priority 2-3): 3 queries
- [ ] Section 5: Có table lịch sử cập nhật
- [ ] File size: Core: 5-20KB, Config/Audit: 2-10KB

---

## Anti-Patterns (TRÁNH)

❌ File naming sai (thiếu database prefix)
❌ Gộp nhiều tables vào 1 file
❌ Section 2: Liệt kê 1 table dài (không nhóm theo logic)
❌ Section 3: Statistics trống hoặc "unknown"
❌ Section 3: Thiếu nhận xét sau bảng thống kê
❌ Queries không đủ theo Priority (Core <5, Config/Audit <3)
❌ File <2KB hoặc >20KB (Core: 5-20KB, Config/Audit: 2-10KB)

---

## Phạm vi
✅ Bytehouse (Clickhouse)
✅ Chỉ SELECT, SHOW, DESCRIBE
❌ Không UPDATE, DELETE, INSERT, ALTER

## Bảo mật
- Không bao gồm credentials
- Đánh dấu PII rõ ràng (⚠️)
- Chỉ phân tích thống kê tổng hợp