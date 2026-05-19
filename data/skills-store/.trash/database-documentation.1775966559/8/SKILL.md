---
name: database-documentation
description: Tạo tài liệu kỹ thuật chuẩn cho cơ sở dữ liệu Bytehouse. Sử dụng skill này khi cần tạo tài liệu schema, mô tả bảng, danh sách trường, phân tích cấu trúc database.
author: DA1
version: 1.0.0
tags: database, documentation, schema, bytehouse, clickhouse, da1
---

# Database Documentation Skill

## Mục đích
Tạo tài liệu kỹ thuật đầy đủ và chuẩn hóa cho cơ sở dữ liệu Bytehouse (Clickhouse) hiện tại. Skill này chỉ dành riêng cho thành viên DA1.

## Quy trình thực hiện
1.  **Khảo sát database:**
    ```bash
    SHOW TABLES FROM <database>
    ```
    - List tất cả tables trong database
    - Tạo file TABLE_LIST.md với danh sách tables, phân loại theo priority

2.  **Chạy script chuẩn của team để lấy thông tin và phân tích bảng:**
    ```bash
    python3 script/common/bytehouse_describe.py <schema.table_name>
    ```
    Script này sẽ tự động:
    - Lấy cấu trúc đầy đủ bảng
    - Tải 10.000 dòng mẫu dữ liệu thực tế
    - Phân tích thống kê, tỷ lệ null, phân phối giá trị
    - **Giữ lại file mẫu dữ liệu tại /tmp/ để phân tích sâu hơn nếu cần**

3.  **Với mỗi bảng:**
    - Ghi mô tả mục đích của bảng
    - Liệt kê đầy đủ: tên trường, kiểu dữ liệu, ràng buộc, giá trị mặc định
    - Dựa trên kết quả phân tích mẫu dữ liệu để mô tả nội dung thực tế của từng cột
    - **Đánh dấu rõ: ✅ Verified (đã query thực tế) vs ⚠️ Assumed (dựa trên naming convention)**

4.  **Phân tích quan hệ (Relationships):**
    - Xác định primary keys, foreign keys giữa các tables
    - Query hệ thống để tìm foreign key constraints (nếu có)
    - Mô tả quan hệ: one-to-many, many-to-many
    - **Tạo ER diagram sử dụng Mermaid syntax** (file riêng: ER_DIAGRAM.md)

5.  **Thêm vào tài liệu các kết quả phân tích:** số bản ghi, khoảng dữ liệu, tỷ lệ null, giá trị phổ biến

6.  **Ghi chú các trường nhạy cảm (PII),** quy tắc kiểm tra dữ liệu và quy tắc kinh doanh áp dụng

7.  **Định dạng tài liệu theo chuẩn markdown,** tuân thủ chuẩn vp_prod_ops_front_office (nếu có)

8.  **Xuất mỗi bảng thành 1 file .md riêng biệt,** tạo file index tổng hợp (INDEX.md) liên kết tất cả bảng

## Định dạng đầu ra chuẩn

### File cho mỗi bảng (TABLE_NAME.md) - 8 SECTIONS BẮT BUỘC:

**Section 1: Table Format (Tổng quan)**
```markdown
## 📊 Table Format

| Attribute | Value |
|-----------|-------|
| **Table Name** | `table_name` |
| **Schema** | `vp_prod_ops_front_office` |
| **Engine** | MergeTree / ReplacingMergeTree / ... |
| **Total Records** | ~X,XXX (từ sample) |
| **Date Range** | YYYY-MM-DD to YYYY-MM-DD |
| **Update Frequency** | Real-time / Daily / ... |
| **Data Owner** | Team name |
| **Last Updated** | YYYY-MM-DD |
```

**Section 2: Mục Đích (2-3 đoạn)**
- Mô tả mục đích chính của table (1 đoạn)
- Vai trò trong hệ thống (1 đoạn)
- Use cases chính (1 đoạn)

**Section 3: Cấu Trúc Bảng (Chi tiết columns)**
```markdown
## 📐 Cấu Trúc Bảng

| # | Column Name | Data Type | Nullable | Default | Description | Sample Values |
|---|-------------|-----------|----------|---------|-------------|---------------|
| 1 | id | UUID | No | | Primary key | 550e8400-e29b... |
| 2 | created_at | DateTime | No | | Record creation time | 2026-04-12 09:00:00 |
...
```
- **Yêu cầu:** Liệt kê ALL columns, không bỏ sót
- **Description:** Dựa trên data analysis thực tế, không assume
- **Sample Values:** 2-3 giá trị điển hình từ CSV sample

**Section 4: Data Analysis (Thống kê từ sample)**
```markdown
## 📈 Data Analysis (Sample: 10,000 records)

### NULL Analysis
| Column | NULL Count | NULL % | Notes |
|--------|------------|--------|-------|
| column_a | 0 | 0% | Never null |
| column_b | 1,234 | 12.34% | Optional field |

### Top Values (cho categorical columns)
| column_a | Count | % |
|----------|-------|---|
| Value1 | 5,000 | 50% |
| Value2 | 3,000 | 30% |

### Numeric Stats (cho numeric columns)
| column_b | Min | Max | Avg | Median | StdDev |
|----------|-----|-----|-----|--------|--------|
| amount | 0 | 10,000 | 450 | 300 | 250 |
```

**Section 5: Relationships (PK/FK)**
```markdown
## 🔗 Relationships

### Primary Keys
- `id` (UUID) - Unique identifier

### Foreign Keys
| FK Column | References Table | References Column | Relationship | Confidence |
|-----------|------------------|-------------------|--------------|------------|
| user_id | users | id | many-to-one | ✅ Verified |
| order_id | orders | id | many-to-one | ⚠️ Inferred |

### Referenced By
- Table B.column_x → this table.id (one-to-many)
```

**Section 6: PII & Sensitive Data**
```markdown
## 🔒 PII & Sensitive Data

| Column | PII Type | Sensitivity | Handling Notes |
|--------|----------|-------------|----------------|
| email | Personal Contact | High | Encrypt at rest |
| phone | Personal Contact | High | Mask in logs |
| id_number | Government ID | Critical | Never export |
```

**Section 7: Sample Queries (5-7 queries)**
```markdown
## 🔍 Sample Queries

### Query 1: [Mục đích query]
```sql
SELECT ...
FROM table_name
WHERE ...
LIMIT 100;
```

### Query 2: [Mục đích query]
...

**Yêu cầu:** Tối thiểu 5 queries, tối đa 7 queries
- Query 1-2: Basic SELECT với filters phổ biến
- Query 3-4: JOIN với related tables
- Query 5-6: Aggregation (GROUP BY, COUNT, SUM)
- Query 7: Advanced (window functions, subqueries)
```

**Section 8: Business Rules (5-8 rules)**
```markdown
## 📋 Business Rules

### Rule 1: [Tên rule]
**Description:** Mô tả rule  
**Validation:** `column_x > 0`  
**Severity:** Must have / Should have / Nice to have  
**Source:** Business requirement doc / Interview / Observation

### Rule 2: ...

**Yêu cầu:** Tối thiểu 5 rules, tối đa 8 rules
- Rule 1-2: Data integrity rules (NOT NULL, unique)
- Rule 3-4: Business logic rules (amount > 0, dates valid)
- Rule 5-6: Cross-table consistency rules
- Rule 7-8: Compliance/regulatory rules (nếu có)
```

---

### File tổng hợp:
- **INDEX.md:** Danh mục tất cả tables với links, phân loại priority
- **TABLE_LIST.md:** Danh sách tables với metadata cơ bản
- **ER_DIAGRAM.md:** Mermaid diagram thể hiện quan hệ giữa các tables
- **README.md:** Overview về database, scope, limitations, assumptions

### File tổng hợp:
- **INDEX.md:** Danh mục tất cả tables với links, phân loại priority
- **TABLE_LIST.md:** Danh sách tables với metadata cơ bản
- **ER_DIAGRAM.md:** Mermaid diagram thể hiện quan hệ giữa các tables
- **README.md:** Overview về database, scope, limitations, assumptions

### Transparency Requirements:
- Mọi khẳng định phải có ✅ (verified từ query) hoặc ⚠️ (assumption)
- Nếu không thể verify do thiếu access, ghi rõ trong section "⚠️ Limitations"
- ER diagram đánh dấu rõ relationships nào là confirmed vs inferred

### Quality Checklist (trước khi submit):
- [ ] Đủ 8 sections cho mỗi table
- [ ] Section 3: Liệt kê đủ 100% columns (kiểm tra với CSV header)
- [ ] Section 4: Có NULL % counts cụ thể từ sample data
- [ ] Section 7: Đủ 5-7 queries với comments rõ ràng
- [ ] Section 8: Đủ 5-8 business rules với severity
- [ ] PII table: Đã identify all sensitive columns
- [ ] Relationships: Đã verify hoặc mark là ⚠️ Inferred
- [ ] File size: Mỗi file 15-50KB (không quá ngắn, không quá dài)

## Phạm vi
✅ Xử lý: Bytehouse (Clickhouse)
✅ Chỉ được phép thực thi lệnh SELECT, SHOW, DESCRIBE
❌ Không sửa đổi cấu trúc database. Tuyệt đối không chạy UPDATE, DELETE, INSERT, ALTER
❌ Không xuất dữ liệu thực tế nhạy cảm

## Bảo mật
- Không bao gồm mật khẩu, thông tin kết nối trong tài liệu
- Đánh dấu rõ các trường chứa dữ liệu cá nhân
- Chỉ phân tích thống kê tổng hợp, không xuất bản ghi cụ thể
