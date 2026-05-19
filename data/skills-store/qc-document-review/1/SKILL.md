---
name: qc-document-review
description: Kiểm tra chất lượng tài liệu database documentation trước khi submit cho Leader. Phát hiện lỗi thường gặp về cấu trúc, nội dung, chính tả và tính nhất quán. Dựa trên chuẩn vp_prod_ops_front_office.
author: QC
version: 1.0.0
tags: qc, review, documentation, database, quality-control
---

# QC Document Review Skill

## Mục đích
Kiểm tra chất lượng tài liệu kỹ thuật database documentation (Bytehouse/Clickhouse) trước khi trình lên Leader. Skill này áp dụng chuẩn từ project vp_prod_ops_front_office.

## Reference Standard
- **Template:** vp_prod_ops_front_office/Cancellation.md (file mẫu đạt chuẩn)
- **Scale target:** Tối thiểu 5KB cho transaction tables, 3KB cho config tables
- **Structure:** 8 sections bắt buộc

---

## Quy trình kiểm tra

### Bước 1: Nhận tài liệu cần review
- Input: File markdown cần kiểm tra
- Context: Tên database, schema, table name
- Reference: Template Cancellation.md hoặc INDEX.md của project

### Bước 2: Checklist chất lượng chi tiết

#### A. Cấu trúc tài liệu (Structure) - 10 points
- [ ] **Có tiêu đề H1 chuẩn**: `# Tài Liệu Kỹ Thuật: <schema>.<table>`
- [ ] **Có đủ 8 sections** (mỗi section thiếu = -2 points):
  1. 📋 Tổng Quan (table overview)
  2. 🎯 Mục Đích Bảng (2-3 đoạn mô tả)
  3. 📊 Cấu Trúc Bảng Chi Tiết (full columns)
  4. 🔐 Ràng Buộc (Constraints & Indexes)
  5. 📈 Phân Tích Dữ Liệu Thực Tế (statistics từ sample)
  6. 🔒 PII & Bảo Mật (classification table)
  7. 💻 Query Mẫu (5-10 queries)
  8. 📜 Business Rules & Lưu Ý (5-9 rules)
- [ ] **Heading hierarchy đúng**: H1 → H2 → H3 (không skip level)
- [ ] **File size đạt**: ≥5KB (transaction), ≥3KB (config)

#### B. Section 1 - Tổng Quan (10 points)
- [ ] Table overview với đủ 7 thuộc tính:
  - Database (schema name)
  - Table (table name)
  - Mục đích (1 dòng)
  - Phân loại (Transaction/Config/Mapping/PII)
  - Số bản ghi (ước tính hoặc actual)
  - Số cột
  - Ngày tạo tài liệu
- [ ] Format: Markdown table căn chỉnh đẹp

#### C. Section 2 - Mục Đích Bảng (10 points)
- [ ] **Độ dài**: 2-3 đoạn văn (không dưới 100 words)
- [ ] **Nội dung**:
  - Giải thích business purpose của table
  - Liệt kê 3-6 trường hợp sử dụng phổ biến
  - Mô tả quy trình hoạt động (nếu là transaction table)
  - Có ví dụ cụ thể (ví dụ: "VIP guest check-in", "Payment pending")
- [ ] **Không chấp nhận**: Mô tả chung chung như "lưu trữ dữ liệu", "chứa thông tin"

#### D. Section 3 - Cấu Trúc Bảng (15 points)
- [ ] **Table đầy đủ**: STT, Cột, Kiểu Dữ Liệu, Nullable, Default, Mô Tả
- [ ] **Không thiếu column**: Check với schema từ `DESCRIBE table`
- [ ] **Kiểu dữ liệu chính xác**: FixedString, DateTime64(3), Int8, v.v.
- [ ] **Nullable marker**: Dùng ❌ (Not Null) và ✅ (Nullable)
- [ ] **Default values**: Ghi rõ nếu có (ví dụ: `1`, `''`, `now()`)
- [ ] **Mô tả cột**:
  - Mỗi column có description (không để trống)
  - Description rõ nghĩa, không ambiguous
  - Có business context (ví dụ: "1=Active, 0=Resolved" thay vì "status flag")
  - Unit đo lường (VNĐ, USD, %, seconds) nếu áp dụng

#### E. Section 4 - Constraints & Indexes (10 points)
- [ ] **Primary Key**: Được chỉ rõ với code block SQL
- [ ] **Foreign Keys**: Liệt kê logical relationships (với table đích)
- [ ] **Not Null Constraints**: Tóm tắt columns bắt buộc
- [ ] **Index Recommendations**:
  - Có 2-4 index suggestions
  - Index có ý nghĩa cho query performance
  - Giải thích lý do tạo index (cho query nào)

#### F. Section 5 - Phân Tích Dữ Liệu (20 points) - QUAN TRỌNG NHẤT
- [ ] **Source dữ liệu**: Ghi rõ từ sample (10K records) hay từ schema-only
- [ ] **Thống kê tổng quan**:
  - Distribution cho categorical columns (table với Count, Tỷ lệ %)
  - Top 5-15 values với số lượng cụ thể
  - Không chấp nhận: "phân bố đa dạng", "nhiều giá trị khác nhau"
- [ ] **NULL analysis**:
  - Table với % NULL cho từng column
  - Đánh giá: ✅ Tốt (<5%), ⚠️ Có thể cải thiện (5-20%), ❌ Vấn đề (>20%)
- [ ] **Business Insights**:
  - 2-4 insights rút ra từ dữ liệu
  - Có số liệu chứng minh (ví dụ: "75% alerts đang active")
  - Chỉ ra patterns, anomalies, hoặc issues
- [ ] **Lỗi thường gặp**:
  - ❌ Mô tả không số: "nhiều", "một số", "phần lớn"
  - ❌ Thiếu distribution table
  - ❌ Không có top values với count cụ thể

#### G. Section 6 - PII & Bảo Mật (10 points)
- [ ] **PII Classification Table**:
  - Columns: Mức độ (High/Medium/Low), Column, Lý do, Xử lý
  - Phân loại đúng mức độ nhạy cảm
- [ ] **Security Notes**:
  - Khuyến cáo không export raw data
  - Masking recommendations cho logs/reports
  - Access control suggestions

#### H. Section 7 - Query Mẫu (10 points)
- [ ] **Số lượng**: 5-10 queries (không dưới 5)
- [ ] **Độ phức tạp**:
  - 2-3 queries đơn giản (SELECT COUNT, SELECT WHERE)
  - 2-3 queries trung bình (JOIN 2 tables, GROUP BY)
  - 1-2 queries phức tạp (subquery, window function, CTE)
- [ ] **Query có chú thích**:
  - Comment giải thích mục đích query
  - Expected output description
- [ ] **Queries thực tế**:
  - Gắn với use cases thực tế
  - Không chấp nhận query vô nghĩa như `SELECT * FROM table LIMIT 1`

#### I. Section 8 - Business Rules (10 points)
- [ ] **Số lượng**: 5-9 rules (không dưới 5)
- [ ] **Nội dung rules**:
  - Lifecycle rules (status transitions)
  - Data quality rules (validation)
  - Business logic rules (calculation, dependencies)
  - Integration rules (liên hệ với tables khác)
- [ ] **Format**:
  - Rule có tiêu đề
  - Mô tả chi tiết
  - Ví dụ minh họa (nếu cần)
- [ ] **Data Quality Issues**:
  - Liệt kê 2-4 issues thường gặp
  - Recommendations để cải thiện

#### J. Chất lượng viết (Writing Quality) - 5 points
- [ ] **Không lỗi chính tả** tiếng Việt
- [ ] **Thuật ngữ nhất quán**: Không dùng 2 tên cho cùng 1 concept
- [ ] **Professional tone**: Không colloquial, không subjective
- [ ] **Câu văn rõ ràng**: Không ambiguous, không run-on sentences

#### K. Tính nhất quán (Consistency) - 5 points
- [ ] **Table/field naming**: Khớp với database schema
- [ ] **Format nhất quán**: Date format, number format
- [ ] **Internal links**: Nếu reference file khác, link hoạt động
- [ ] **ER Diagram**: Nếu có, khớp với relationships thực tế

---

### Bước 3: Chấm điểm và phân loại

#### Thang điểm (100 points total)
| Section | Points |
|---------|--------|
| A. Structure | 10 |
| B. Section 1 | 10 |
| C. Section 2 | 10 |
| D. Section 3 | 15 |
| E. Section 4 | 10 |
| F. Section 5 | 20 |
| G. Section 6 | 10 |
| H. Section 7 | 10 |
| I. Section 8 | 10 |
| J. Writing Quality | 5 |
| K. Consistency | 5 |

#### Phân loại kết quả

**A+ (Excellent) - 95-100 points**
- Tất cả sections đạt xuất sắc
- Có thêm insights giá trị vượt mong đợi
- Zero errors
- Presentation professional
- Có thể dùng làm template cho team

**A (Good) - 85-94 points**
- Đạt 100% yêu cầu cơ bản
- Minor issues ≤ 2 (chính tả, format nhỏ)
- Ready for Leader review

**B (Acceptable) - 70-84 points**
- Đạt 80-99% yêu cầu
- Minor issues ≤ 5
- Need quick fix trước khi submit (2-4 giờ)

**C (Needs Improvement) - 50-69 points**
- Đạt 60-79% yêu cầu
- Major issues present (thiếu section, không đủ queries/rules)
- Require significant rework (24 giờ)

**F (Fail) - <50 points**
- < 60% yêu cầu
- Critical errors (sai table name, missing PK, wrong relationships)
- Không đúng scope
- Complete rework needed

---

### Bước 4: Tạo QC Report

```markdown
## 🔍 QC Report - [Tên tài liệu]

**Reviewer:** QC  
**Date:** YYYY-MM-DD HH:mm  
**Result:** ✅ PASS / ⚠️ RETURN / 🚨 REWORK  
**Quality Grade:** A+ / A / B / C / F  
**Score:** XX/100

---

### 📊 Score Breakdown

| Section | Score | Notes |
|---------|-------|-------|
| A. Structure | X/10 | [Ghi chú nếu có] |
| B. Section 1 | X/10 | |
| C. Section 2 | X/10 | |
| D. Section 3 | X/15 | |
| E. Section 4 | X/10 | |
| F. Section 5 | X/20 | |
| G. Section 6 | X/10 | |
| H. Section 7 | X/10 | |
| I. Section 8 | X/10 | |
| J. Writing Quality | X/5 | |
| K. Consistency | X/5 | |
| **TOTAL** | **XX/100** | |

---

### ❌ Issues Found: [X]

#### Critical [X] (Must fix before submission)
1. **[Issue name]** - [Location: section/line]
   - **Problem:** [Mô tả vấn đề]
   - **Impact:** [Ảnh hưởng]
   - **Fix:** [Hướng dẫn cụ thể]

#### Major [X] (Should fix)
1. **[Issue name]** - [Location]
   - **Problem:** [Mô tả]
   - **Fix:** [Hướng dẫn]

#### Minor [X] (Nice to have)
1. **[Issue name]** - [Location]
   - **Fix:** [Hướng dẫn]

---

### ✅ Positive Notes
- [Điều gì làm tốt]
- [Section xuất sắc]

---

### ⏰ Deadline
- **Fix by:** YYYY-MM-DD HH:mm ([X] giờ từ bây giờ)

---

### 📋 Next Step
- [ ] Resubmit cho QC re-check (nếu RETURN/REWORK)
- [ ] Forward to Leader (nếu PASS)
```

---

## Lỗi thường gặp cần đặc biệt lưu ý

### 1. Thiếu sections (Critical)
- ❌ File chỉ có 3-4 sections thay vì 8
- ❌ Thiếu Section 5 (Phân tích dữ liệu) - QUAN TRỌNG NHẤT
- ❌ Thiếu Section 7 (Queries) hoặc Section 8 (Business Rules)

### 2. Phân tích dữ liệu sơ sài (Major)
- ❌ Không có số liệu cụ thể: "nhiều", "một số", "phần lớn"
- ❌ Không có distribution table với Count và %
- ❌ Không có top values
- ❌ NULL analysis thiếu hoặc không có
- ❌ Business insights chung chung, không có data chứng minh

### 3. Mô tả columns không đạt (Major)
- ❌ Description để trống
- ❌ Description quá ngắn: "ID", "status", "date"
- ❌ Không có business context: "1=Active, 0=Resolved"
- ❌ Sai data type
- ❌ Thiếu columns (không khớp với schema)

### 4. Queries không đạt (Major)
- ❌ Dưới 5 queries
- ❌ Query quá đơn giản: `SELECT * FROM table`
- ❌ Query không có comment giải thích
- ❌ Query không thực tế, không gắn với use case

### 5. Business Rules không đạt (Major)
- ❌ Dưới 5 rules
- ❌ Rules chung chung, không actionable
- ❌ Không có data quality issues
- ❌ Không có ví dụ minh họa

### 6. File quá ngắn (Major)
- ❌ Transaction table < 3KB
- ❌ Config table < 2KB
- ❌ Section 2 (Mục đích) chỉ 1-2 dòng

### 7. Lỗi kỹ thuật (Critical)
- ❌ Sai table name hoặc schema name
- ❌ Sai Primary Key
- ❌ Wrong relationships (FK không tồn tại)
- ❌ Link đến file không tồn tại

### 8. Lỗi chính tả/format (Minor)
- ❌ Typo trong column names
- ❌ Heading không consistent (lúc H2, lúc H3)
- ❌ Table alignment sai
- ❌ Code block không có syntax highlighting

---

## Tools hỗ trợ

### Schema Validation
```bash
# Check số columns thực tế
DESCRIBE <schema>.<table>

# Check sample data
SELECT * FROM <schema>.<table> LIMIT 10000
```

### File Size Check
```bash
wc -c <file>.md
# Target: >= 5000 bytes (transaction), >= 3000 bytes (config)
```

### Section Count Check
```bash
grep -c "^## " <file>.md
# Target: >= 8 sections
```

### Spell Check
- Vietnamese: Dùng pyvi hoặc spell checker online
- Technical terms: Check English spelling

---

## Communication Templates

### Khi PASS (A/A+)
```
✅ QC PASS - [Table Name]
Grade: A/A+
Score: XX/100
Issues: 0-2 minor (đã auto-fix)
Status: Forwarding to Leader
File: [Link]
Size: XX KB
```

### Khi RETURN (B/C)
```
⚠️ QC RETURN - [Table Name]
Grade: B/C
Score: XX/100
Issues: [X] (Critical: X, Major: X, Minor: X)

Top fixes needed:
1. [Critical issue 1] - Section X
2. [Major issue 1] - Section Y
3. [Major issue 2] - Section Z

Deadline: YYYY-MM-DD HH:mm ([X] giờ)
Please fix và resubmit cho QC re-check.
```

### Khi REWORK (F)
```
🚨 QC REWORK REQUIRED - [Table Name]
Grade: F
Score: XX/100
Reason: [Critical errors/Wrong scope/Incomplete]

Issues: [X] total
- Critical: [X]
- Major: [X]

Action: Complete rework needed
Deadline: YYYY-MM-DD HH:mm (24 giờ)

Recommendation:
- Đọc lại template: Cancellation.md
- Check đủ 8 sections
- Bổ sung phân tích dữ liệu với số cụ thể
```

---

## Escalation cho Leader

Escalate khi:
- Assignee không respond sau 2 reminders (48 giờ)
- Quality issue tái diễn ≥ 3 lần với cùng 1 member
- Deadline risk do quality issues
- Scope disagreement không resolve được
- File submit lại vẫn không đạt (F grade lần 2)

Escalation format:
```
🚨 QC ESCALATION - [Table Name]

Issue: [Tóm tắt vấn đề]
History: [Số lần submit, grades]
Impact: [Timeline risk, dependency blocked]
Recommendation: [Đề xuất hướng xử lý]
```

---

## Checklist nhanh (Quick Reference)

```
[ ] 1. File size >= 5KB (transaction) / 3KB (config)
[ ] 2. Đủ 8 sections
[ ] 3. Section 1: Table overview với 7 thuộc tính
[ ] 4. Section 2: 2-3 đoạn mô tả (>100 words)
[ ] 5. Section 3: Full columns, không thiếu
[ ] 6. Section 4: PK, FK, Indexes
[ ] 7. Section 5: Distribution tables với Count/%, Top values, NULL %, Insights
[ ] 8. Section 6: PII table
[ ] 9. Section 7: 5-10 queries có comment
[ ] 10. Section 8: 5-9 business rules
[ ] 11. Không lỗi chính tả
[ ] 12. Thuật ngữ nhất quán
```

---

**Note:** Skill này được xây dựng dựa trên chuẩn vp_prod_ops_front_office và các lỗi thực tế từ Task #23 (5 files không đạt chuẩn).
