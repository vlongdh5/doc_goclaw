---
name: qc-doc-2
description: Kiểm tra chất lượng tài liệu database documentation (version nhẹ) - tập trung vào 8 checklist items và 7 anti-patterns. Dùng kèm với skill db-doc.
author: DA1
version: 1.0.0
tags: qc, quality-check, database, documentation, bytehouse, da1, lightweight
---

# QC Documentation Skill - Version Nhẹ

## Mục đích
Kiểm tra chất lượng tài liệu database documentation tạo bởi skill **db-doc**. 

**Phạm vi:** Review nhanh 5-10 phút/file, tập trung vào các lỗi critical.

**Đối tượng:** Tài liệu tạo từ db-doc skill (6 sections).

Skill này chỉ dành riêng cho thành viên DA1 hoặc QC.

---

## Quy trình QC (5-10 phút)

### BƯỚC 1: Đọc file cần QC
- Mở file .md cần review
- Đọc nhanh structure 6 sections

---

### BƯỚC 2: Run Quality Checklist (8 items BẮT BUỘC)

Check từng item, đánh dấu ✅ (Pass) hoặc ❌ (Fail):

#### 1. File naming
```
✅ Pass: `<databaseName>_<TableName>.md`
❌ Fail: Thiếu database prefix hoặc gộp nhiều tables

Ví dụ đúng: vp_prod_pms_fnb_Orders.md
Ví dụ sai: Orders.md, REMAINING_TABLES.md
```

#### 2. Header format
```
✅ Pass: `# Tài Liệu Kỹ Thuật: <schema>.<table_name>`
❌ Fail: Thiếu header hoặc sai format
```

#### 3. Section 1 - Tổng Quan (4 attributes)
```
✅ Pass: Có đủ 4 attributes:
- Database
- Table
- Mục đích (1 câu)
- Phân loại (Core/Secondary/Audit/Config)

❌ Fail: Thiếu 1+ attributes
```

#### 4. Section 2 - Cấu Trúc Bảng (100% columns + nhóm logic)
```
✅ Pass:
- Liệt kê đủ 100% columns (check với CSV header count)
- Columns được NHÓM theo logic (không phải 1 table dài)
- Có đánh số thứ tự

❌ Fail:
- Thiếu columns
- Liệt kê tất cả vào 1 table dài (không nhóm)
```

#### 5. Section 3 - Phân Tích Nhanh (3-5 subsections + nhận xét, tùy Priority)
```
✅ Pass: Tùy Priority table:

**Core (Priority 1):** 5 subsections
1. Số lượng bản ghi
2. Khoảng dữ liệu (Min/Max)
3. Kiểm tra NULL
4. Phân bố trạng thái
5. Top values hoặc Numeric stats

**Config/Audit (Priority 2-3):** 3 subsections
1. Số lượng bản ghi
2. Khoảng dữ liệu (Min/Max)
3. Kiểm tra NULL

MỖI subsection có "Nhận xét" với 2-4 bullet points

❌ Fail:
- Thiếu 1+ subsections (theo yêu cầu priority)
- Statistics trống hoặc "unknown"
- Thiếu nhận xét sau bảng thống kê
```

#### 6. Section 4 - Queries (3-5 SQL queries, tùy Priority)
```
✅ Pass: Tùy Priority table:

**Core (Priority 1):** 5 queries
- Có đủ 5 queries
- Mỗi query có tiêu đề mô tả mục đích
- SQL syntax đúng (SELECT, FROM, WHERE)

**Config/Audit (Priority 2-3):** 3 queries
- Có đủ 3 queries
- Mỗi query có tiêu đề mô tả mục đích
- SQL syntax đúng (SELECT, FROM, WHERE)

❌ Fail:
- Thiếu queries (theo yêu cầu priority)
- Query không chạy được (syntax sai)
```

#### 7. Section 5 - Lịch Sử Cập Nhật
```
✅ Pass: 
- Có table với 3 columns (Ngày, Người, Nội dung)
- **Thời gian thực tế** khi hoàn thành (không phải ước tính)
- Timezone: **UTC+7 (Vietnam)**
- Format: `YYYY-MM-DD HH:MM:SS`

❌ Fail: 
- Thiếu section này
- Thời gian không chính xác (copy từ template, ước tính, hoặc sai timezone)
```

#### 8. File size
```
✅ Pass: 
- Core (Priority 1): 5-20KB
- Config/Audit (Priority 2-3): 2-10KB

❌ Fail: <2KB (quá ngắn) hoặc >20KB (quá dài)
```

---

### BƯỚC 3: Check Anti-Patterns (7 lỗi thường gặp)

Nếu phát hiện 1 trong các lỗi sau → **FAIL + yêu cầu sửa**:

| # | Anti-Pattern | Cách phát hiện |
|---|--------------|----------------|
| 1 | ❌ File naming sai (thiếu database prefix) | Filename không có `vp_prod_` prefix |
| 2 | ❌ Gộp nhiều tables vào 1 file | File chứa documentation cho 2+ tables |
| 3 | ❌ Section 2: Liệt kê 1 table dài (không nhóm) | Chỉ có 1 table chứa tất cả columns |
| 4 | ❌ Section 3: Statistics trống hoặc "unknown" | Table có cell chứa "unknown" hoặc để trống |
| 5 | ❌ Section 3: Thiếu nhận xét sau bảng thống kê | Subsection không có "**Nhận xét:**" |
| 6 | ❌ Queries không đủ theo Priority | Core <5 queries, Config/Audit <3 queries |
| 7 | ❌ File <2KB hoặc >20KB | Check file size (Core: 5-20KB, Config/Audit: 2-10KB) |
| 8 | ❌ Timestamp sai (ước tính, copy, sai timezone) | Section 5: thời gian không phải thực tế UTC+7 |

---

### BƯỚC 4: Tổng kết kết quả

#### Pass Criteria:
- **8/8 Quality Checklist items** = ✅ Pass
- **0/7 Anti-Patterns** = ✅ Pass

#### Fail Criteria:
- **Bất kỳ 1 item nào trong Quality Checklist = ❌** → Yêu cầu sửa
- **Phát hiện bất kỳ Anti-Pattern nào** → Yêu cầu sửa

---

## Template Báo Cáo QC

```markdown
## QC Report: <filename.md>

### Quality Checklist (8 items)

| # | Item | Status |
|---|------|--------|
| 1 | File naming | ✅ / ❌ |
| 2 | Header format | ✅ / ❌ |
| 3 | Section 1 - 4 attributes | ✅ / ❌ |
| 4 | Section 2 - 100% columns + nhóm | ✅ / ❌ |
| 5 | Section 3 - 3-5 subsections + nhận xét (tùy Priority) | ✅ / ❌ |
| 6 | Section 4 - 3-5 queries (tùy Priority) | ✅ / ❌ |
| 7 | Section 5 - Lịch sử cập nhật (thời gian thực tế UTC+7) | ✅ / ❌ |
| 8 | File size (Core: 5-20KB, Config/Audit: 2-10KB) | ✅ / ❌ |

### Anti-Patterns Check (7 items)

| # | Anti-Pattern | Found? |
|---|--------------|--------|
| 1 | File naming sai | ✅ / ❌ |
| 2 | Gộp nhiều tables | ✅ / ❌ |
| 3 | Không nhóm columns | ✅ / ❌ |
| 4 | Statistics trống | ✅ / ❌ |
| 5 | Thiếu nhận xét | ✅ / ❌ |
| 6 | Thiếu queries | ✅ / ❌ |
| 7 | File size sai | ✅ / ❌ |

### Kết quả

**Status:** ✅ PASS / ❌ FAIL

**Issues found:** (nếu FAIL, liệt kê các lỗi cần sửa)
1. ...
2. ...

**Recommendations:** (tùy chọn)
- ...
```

---

## Xử lý kết quả

### Nếu PASS (8/8 ✅):
- Đánh dấu file là "QC Passed"
- Chuyển sang file tiếp theo
- Time: 5-10 phút

### Nếu FAIL (bất kỳ ❌ nào):
- Tạo comment với danh sách lỗi cần sửa
- Assign lại cho người viết
- Time: 10-15 phút (bao gồm review lại sau khi sửa)

---

## Priority Review

### Priority 1 (Full QC - 15 phút):
- Core tables: Reservation, Transaction, Payment, Order, Invoice
- Tables có PII data
- Tables liên quan đến financial data

### Priority 2 (Light QC - 5 phút):
- Secondary tables: Config, Lookup, Audit
- Tables ít quan trọng

---

## Phạm vi
✅ Kiểm tra: Structure, format, completeness
✅ Kiểm tra: Statistics có nhận xét
✅ Kiểm tra: SQL syntax cơ bản
❌ Không kiểm tra: Business logic sâu (cần BA/PM validate)
❌ Không kiểm tra: Performance query optimization

## Bảo mật
- Không export dữ liệu thực tế từ file
- Chỉ review structure và format
- Đánh dấu PII đã được mark đúng chưa
