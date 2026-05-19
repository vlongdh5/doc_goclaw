---
name: database-relationship-analyzer
description: |
  Phân tích và tìm hiểu mối quan hệ giữa các bảng trong một database.
  
  **Khi nào dùng skill này:**
  - Cần hiểu cấu trúc quan hệ giữa các bảng trong database
  - Muốn vẽ ER diagram hoặc mapping relationships
  - Cần phân tích foreign keys, one-to-many, many-to-many relationships
  - Chuẩn bị tài liệu kiến trúc dữ liệu
  
  **Input cần có:**
  - Tên database cần phân tích
  - Đường dẫn đến thư mục chứa tài liệu các bảng (thường là output/bytehouse-doc/<database_name>/)
  
  **Output:**
  - Báo cáo phân tích relationships chi tiết
  - ER diagram (Mermaid format)
  - Mapping table liệt kê tất cả relationships

version: 1.0.0
author: Leader
skill_type: analysis
tags: [database, relationship, er-diagram, analysis, documentation]
---

# Database Relationship Analyzer

## Overview

Skill này giúp phân tích và hiểu rõ mối quan hệ giữa các bảng trong một database thông qua việc đọc và phân tích tài liệu kỹ thuật.

## Workflow

```
1. Input: Tên database + đường dẫn tài liệu
2. Discovery: Liệt kê tất cả file tài liệu .md
3. Read: Đọc sample từng file để hiểu cấu trúc
4. Analyze: Trích xuất thông tin relationships
5. Output: Báo cáo + ER diagram
```

## Step-by-Step Instructions

### Bước 1: Khởi động và Input Collection

**Yêu cầu người dùng cung cấp:**
1. Tên database cần phân tích (ví dụ: `vp_prod_ops_front_office`)
2. Đường dẫn đến thư mục tài liệu (thường là `output/bytehouse-doc/<database_name>/`)

**Action:**
```python
# Lưu thông tin vào memory
analysis_config = {
    "database_name": "<tên_database>",
    "doc_path": "<đường_dẫn>",
    "tables": [],
    "relationships": []
}
```

### Bước 2: Discovery - Liệt Kê Tất Cả Tables

**Action:**
```bash
# Liệt kê tất cả file .md (trừ INDEX, TABLE_LIST, QC_REPORT, README)
ls <doc_path>/*.md | grep -v INDEX | grep -v TABLE_LIST | grep -v QC_REPORT | grep -v README
```

**Lưu danh sách:**
- Tổng số tables
- Tên mỗi table (từ tên file)

### Bước 3: Read Sample - Đọc Mẫu Từ Mỗi Table

**Action:**

Với mỗi table, đọc file .md và trích xuất:

```python
# Cấu trúc cần trích xuất cho mỗi table
table_info = {
    "name": "<table_name>",
    "file": "<filename>",
    "sections": [],  # Danh sách các section headers
    "columns": [],   # Danh sách columns với data type
    "primary_keys": [],
    "foreign_keys": [],  # QUAN TRỌNG: FK relationships
    "referenced_by": [], # Tables khác tham chiếu đến table này
    "indexes": []
}
```

**Chi tiết cần đọc:**

1. **Header/Tổng Quan section:**
   - Table name, database name
   - Mục đích table
   - Classification (Core/Config/Audit...)

2. **Cấu Trúc Bảng section:**
   - Danh sách tất cả columns
   - Data type của mỗi column
   - Nullable constraints
   - Default values
   - **Primary Key** indicators

3. **Ràng Buộc (Constraints) section:**
   - **Foreign Keys** (QUAN TRỌNG NHẤT)
   - Unique constraints
   - Check constraints

4. **Relationships section (nếu có):**
   - Liên kết đến tables khác
   - One-to-many, many-to-one relationships

5. **Indexes section:**
   - Index names và columns

### Bước 4: Analyze - Phân Tích Relationships

**Action:**

Sau khi đọc tất cả tables, phân tích:

```python
# Cấu trúc relationship
relationship = {
    "type": "<one-to-many|many-to-one|many-to-many|one-to-one>",
    "from_table": "<source_table>",
    "from_column": "<source_column>",
    "to_table": "<target_table>",
    "to_column": "<target_column>",
    "description": "<mô tả relationship>",
    "constraint_name": "<tên FK constraint (nếu có)>"
}
```

**Loại relationships cần identify:**

1. **Explicit FK Relationships:**
   - Có Foreign Key constraint rõ ràng
   - Ví dụ: `Reservation.RoomTypeId` → `RoomType.Id`

2. **Logical Relationships:**
   - Không có FK constraint nhưng có ý nghĩa logic
   - Ví dụ: `Reservation.ProfileId` → `Profile.Id` (thường là PII nên không FK cứng)

3. **Parent-Child Relationships:**
   - Self-referencing: `Employee.ManagerId` → `Employee.Id`
   - Hierarchical data

4. **Many-to-Many (via Junction Table):**
   - `CategoryOutlets` nối `Categories` và `Outlets`
   - `RolePermissions` nối `Roles` và `Permissions`

### Bước 5: Output - Tạo Báo Cáo và ER Diagram

**Action:**

Tạo output gồm:

1. **Relationship Analysis Report (Markdown):**
```markdown
# Database Relationship Analysis Report

## Executive Summary
- Database: `<database_name>`
- Total Tables: `<count>`
- Total Relationships Found: `<count>`
- One-to-Many: `<count>`
- Many-to-One: `<count>`
- Many-to-Many: `<count>`
- One-to-One: `<count>`

## Table Inventory
| Table | Columns | PK | FKs | Referenced By |
|-------|---------|-----|-----|---------------|
| ... | ... | ... | ... | ... |

## Relationship Details

### 1. <Relationship Name>
- **Type:** <one-to-many|many-to-many|...>
- **From:** `<table>.<column>`
- **To:** `<table>.<column>`
- **Description:** ...
- **Constraint:** `<FK name>`

... (list all)

## ER Diagram (Mermaid)

```mermaid
erDiagram
    TABLE1 ||--o{ TABLE2 : "relationship"
    TABLE1 {
        int id PK
        string name
    }
    TABLE2 {
        int id PK
        int table1_id FK
        string data
    }
```

## Recommendations
1. ...
2. ...
```

2. **Mermaid ER Diagram File:**
- Tạo file `.mermaid` hoặc embed trong markdown
- Sử dụng `erDiagram` syntax

3. **Mapping Table (CSV/Excel):**
- Export danh sách relationships dạng bảng
- Columns: From Table, From Column, To Table, To Column, Type, Description

## Edge Cases & Error Handling

### Case 1: Không Tìm Thấy Tài Liệu
- **Symptom:** Folder tồn tại nhưng không có file .md
- **Action:** Báo cáo "No documentation found", dừng analysis

### Case 2: Tài Liệu Không Đầy Đủ
- **Symptom:** Thiếu sections quan trọng (Constraints, Relationships...)
- **Action:** Note trong báo cáo, tiếp tục với thông tin có sẵn

### Case 3: Circular References
- **Symptom:** A → B → C → A
- **Action:** Detect và break cycle trong ER diagram, note trong báo cáo

### Case 4: Junction Tables Không Rõ Ràng
- **Symptom:** Table có 2+ FKs nhưng không rõ là junction table hay entity
- **Action:** Phân tích naming convention, columns để determine type

## Tools & Commands Reference

### List Files
```bash
ls <path>/*.md | grep -v INDEX | grep -v TABLE_LIST | grep -v QC_REPORT | grep -v README
```

### Count Sections
```bash
grep -c "^## " <filename>    # Main sections
grep -c "^### " <filename>   # Subsections
```

### Extract Column Info
```bash
grep -E "^\|.*\|.*\|" <filename> | head -20  # Table rows
```

## Success Criteria

✅ **Hoàn thành khi:**
1. Đã đọc và phân tích tất cả tables trong database
2. Đã identify tất cả relationships (FK, logical, hierarchical)
3. Đã tạo Relationship Analysis Report đầy đủ
4. Đã tạo Mermaid ER diagram
5. Đã export Mapping Table (CSV/Excel)
6. Có recommendations cho việc optimize schema

## Notes

- **Consistency:** Luôn sử dụng tên table/column từ file gốc, không tự ý đổi
- **Completeness:** Nếu thiếu thông tin, note rõ trong báo cáo chứ không bịa
- **Clarity:** Sử dụng diagram khi có thể để minh họa complex relationships
- **Version Control:** Nếu schema thay đổi, cần version báo cáo tương ứng