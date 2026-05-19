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
1.  Truy cập database, lấy thông tin thực tế toàn bộ bảng, schema hiện có
2.  Với mỗi bảng:
    - Ghi mô tả mục đích của bảng
    - Liệt kê đầy đủ: tên trường, kiểu dữ liệu, ràng buộc, giá trị mặc định
    - Bổ sung mô tả ngắn nội dung thực tế của từng cột
3.  Thực hiện phân tích nhanh trên mỗi bảng: số bản ghi, khoảng dữ liệu, kiểm tra giá trị null
4.  Ghi chú các trường nhạy cảm (PII), quy tắc kiểm tra dữ liệu và quy tắc kinh doanh áp dụng
5.  Định dạng tài liệu theo chuẩn markdown
6.  Xuất mỗi bảng thành 1 file .md riêng biệt, tạo file index tổng hợp liên kết tất cả bảng

## Định dạng đầu ra chuẩn
Mỗi file bảng chứa:
- Tên bảng + mô tả chung
- Bảng chi tiết trường: `Tên | Kiểu dữ liệu | Mô tả | NULL được phép | Giá trị mặc định`
- Thống kê nhanh bảng
- Ghi chú đặc biệt

## Phạm vi
✅ Xử lý: Bytehouse (Clickhouse)
✅ Chỉ được phép thực thi lệnh SELECT, SHOW, DESCRIBE
❌ Không sửa đổi cấu trúc database. Tuyệt đối không chạy UPDATE, DELETE, INSERT, ALTER
❌ Không xuất dữ liệu thực tế nhạy cảm

## Bảo mật
- Không bao gồm mật khẩu, thông tin kết nối trong tài liệu
- Đánh dấu rõ các trường chứa dữ liệu cá nhân
- Chỉ phân tích thống kê tổng hợp, không xuất bản ghi cụ thể
