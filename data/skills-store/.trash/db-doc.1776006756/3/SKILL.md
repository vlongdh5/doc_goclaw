---
name: db-doc
description: Tạo tài liệu database Bytehouse theo template chuẩn - version đơn giản, nhanh gọn. Sử dụng khi cần documentation nhanh cho tables.
author: DA1
version: 2.0.0
tags: database, documentation, schema, bytehouse, clickhouse, da1, quick-doc
---

# Database Documentation Skill - Quick Version

## Mục đích
Tạo tài liệu kỹ thuật cho cơ sở dữ liệu Bytehouse (Clickhouse) theo template chuẩn `template.md`. 

**Template reference:** `/home/longdh5/.goclaw/workspace/teams/019d77c8-a46d-7056-b2df-0f0671e327c9/output/bytehouse-doc/template.md`

**Yêu cầu:** Đọc template trước khi viết, sao chép chính xác 11 sections + footer.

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
- [ ] Đã note structure 11 sections + footer
- [ ] Đã note cách nhóm columns, format tables, queries

**KHÔNG BỎ QUA** - Nếu chưa đọc template, không được viết.

---

### BƯỚC 2: Khảo sát database
```bash
SHOW TABLES FROM <database>
```
- List tất cả tables
- Tạo file TABLE_LIST.md với danh sách tables, phân loại priority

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

**Structure:** Copy chính xác 7 sections từ template.md

**Content điền:**
- Section 2: 4 attributes (Database, Table, Mục đích, Phân loại)
- Section 3: 1 đoạn mô tả mục đích
- Section 4: Nhóm columns theo logic (100% columns, check với CSV header count)
- Section 5: Statistics từ script (BẮT BUỘC có nhận xét sau mỗi bảng) (tối đã 5 phân tích)
- Section 6: 3-5 queries mẫu
- Section 7: Lịch sử cập nhật


**Kiểm tra quality:**
- File naming đúng convention
- Đủ 8 sections
- Section 4: Liệt kê đủ columns, có nhóm logic
- Section 5: Có statistics cụ thể + nhận xét
- Section 6: Đủ 3-5 queries

---

### BƯỚC 5: Xuất bản
- Mỗi table = 1 file .md riêng (**KHÔNG gộp chung**)
- Tạo INDEX.md với links
- Tạo README.md overview
- Tạo TABLE_LIST.md với metadata

---

## Template Structure (7 Sections)

### Section 1: Header
```markdown
# Tài Liệu Kỹ Thuật: <schema>.<table_name>
```

---

### Section 2: 📋 Tổng Quan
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

### Section 3: 🎯 Mục Đích Bảng
```markdown
## 🎯 Mục Đích Bảng

<1 đoạn mô tả mục đích chính>
```

---

### Section 4: 📊 Cấu Trúc Bảng Chi Tiết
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

---

### Section 5: 📈 Phân Tích Nhanh (DATA-DRIVEN)

**BẮT BUỘC đủ 5 subsections:**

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

---

### Section 9: 🛠️ Hướng Dẫn Query Mẫu
```markdown
## 🛠️ Hướng Dẫn Query Mẫu

### 1. Tên query

```sql
SELECT column
FROM table
WHERE condition;
```

### 2. Tên query

```sql
SELECT ...
```

(TỐI THIỂU 3 queries, TỐI ĐA 5)
```

---

### Section 11: 📝 Lịch Sử Cập Nhật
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


---

## Quality Checklist

- [ ] File naming: `<databaseName>_<TableName>.md`
- [ ] Section 2: Đủ 4 attributes
- [ ] Section 3: 1 đoạn
- [ ] Section 4: Đủ 100% columns, có nhóm logic
- [ ] Section 5: Có statistics + nhận xét
- [ ] Section 6: Đủ 5-7 queries

---

## Anti-Patterns (TRÁNH)

❌ File naming sai (thiếu prefix)
❌ Gộp nhiều tables vào 1 file
❌ Section 4: Liệt kê 1 table dài (không nhóm)
❌ Section 5: Statistics trống hoặc "unknown"


---

## Phạm vi
✅ Bytehouse (Clickhouse)
✅ Chỉ SELECT, SHOW, DESCRIBE
❌ Không UPDATE, DELETE, INSERT, ALTER

## Bảo mật
- Không bao gồm credentials
- Chỉ phân tích thống kê tổng hợp
