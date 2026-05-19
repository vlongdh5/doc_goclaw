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

### File cho mỗi bảng (TABLE_NAME.md):
- Tên bảng + mô tả chung
- **Validation status:** ✅ Verified / ⚠️ Assumed
- Bảng chi tiết trường: `Tên | Kiểu dữ liệu | Mô tả | NULL được phép | Giá trị mặc định | Status`
- Thống kê nhanh bảng (số bản ghi, tỷ lệ null, giá trị phổ biến)
- Relationships: FK đến tables nào, PK được reference ở đâu
- Ghi chú đặc biệt (PII, business rules)

### File tổng hợp:
- **INDEX.md:** Danh mục tất cả tables với links, phân loại priority
- **TABLE_LIST.md:** Danh sách tables với metadata cơ bản
- **ER_DIAGRAM.md:** Mermaid diagram thể hiện quan hệ giữa các tables
- **README.md:** Overview về database, scope, limitations, assumptions

### Transparency Requirements:
- Mọi khẳng định phải có ✅ (verified từ query) hoặc ⚠️ (assumption)
- Nếu không thể verify do thiếu access, ghi rõ trong section "⚠️ Limitations"
- ER diagram đánh dấu rõ relationships nào là confirmed vs inferred

## Phạm vi
✅ Xử lý: Bytehouse (Clickhouse)
✅ Chỉ được phép thực thi lệnh SELECT, SHOW, DESCRIBE
❌ Không sửa đổi cấu trúc database. Tuyệt đối không chạy UPDATE, DELETE, INSERT, ALTER
❌ Không xuất dữ liệu thực tế nhạy cảm

## Bảo mật
- Không bao gồm mật khẩu, thông tin kết nối trong tài liệu
- Đánh dấu rõ các trường chứa dữ liệu cá nhân
- Chỉ phân tích thống kê tổng hợp, không xuất bản ghi cụ thể
