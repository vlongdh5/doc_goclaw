---
name: full-bytehouse-documentation
description: Pipeline hoàn chỉnh tài liệu hóa database Bytehouse chuẩn doanh nghiệp. Tự động phân tích cấu trúc bảng, lấy mẫu dữ liệu thực tế, phân tích chất lượng, tạo tài liệu markdown chuẩn. Sử dụng skill này khi cần tạo tài liệu kỹ thuật cho bất kỳ database, schema hay bảng nào trên Bytehouse.
author: fox-spirit
version: 1.0.0
tags: bytehouse, database, documentation, schema, data-quality, da-team
---

# Full Bytehouse Documentation Pipeline

## Mục đích
Pipeline hoàn chỉnh, đã được kiểm tra và tinh chỉnh qua thực tế để tài liệu hóa bất kỳ database nào trên Bytehouse với chất lượng chuẩn doanh nghiệp.

## Quy trình chuẩn
1.  Liệt kê toàn bộ bảng trong schema / database
2.  Với mỗi bảng:
    - Chạy script chuẩn `bytehouse_describe.py`
    - Lấy cấu trúc đầy đủ tất cả các cột (không giới hạn)
    - Tải 10.000 dòng mẫu dữ liệu thực tế
    - Phân tích thống kê, tỷ lệ null, phân phối giá trị
    - Viết mô tả nghiệp vụ cho từng cột dựa trên dữ liệu thực tế
    - Đánh dấu trường nhạy cảm PII, Tài chính, Audit
    - Lưu file mẫu dữ liệu vào `output/bytehouse-doc/<database>/tmp/`
3.  Tạo file INDEX.md tổng hợp toàn bộ bảng, sơ đồ quan hệ, thống kê toàn bộ database

## Quy tắc bắt buộc
✅ Chỉ sử dụng script chuẩn duy nhất tại `script/common/bytehouse_describe.py`
✅ Không giới hạn số cột, không cắt bớt trường
✅ Không tạo tài liệu ảo, tất cả mô tả dựa trên dữ liệu thực tế
✅ Không hardcode credential, luôn load từ file .env chung team
✅ Tuân thủ tuyệt đối cấu trúc thư mục chuẩn của team

## Định dạng đầu ra chuẩn
Mỗi tài liệu bảng chứa:
- Tổng quan bảng: mục đích nghiệp vụ, số bản ghi, khoảng thời gian dữ liệu
- Bảng chi tiết tất cả các cột: Tên | Kiểu dữ liệu | Mô tả | NULL được phép
- Phân tích chất lượng dữ liệu: tỷ lệ null, giá trị phổ biến
- Đánh dấu trường nhạy cảm
- Ví dụ truy vấn mẫu chuẩn
- Ghi chú và cảnh báo về chất lượng dữ liệu

## Phạm vi
✅ Xử lý: Bytehouse (Clickhouse)
✅ Hỗ trợ database bất kỳ kích thước
❌ Không sửa đổi cấu trúc database
❌ Không chạy lệnh UPDATE, DELETE, INSERT

## Bảo mật
- Không bao gồm thông tin kết nối trong tài liệu
- Đánh dấu rõ các trường chứa dữ liệu cá nhân
- Chỉ phân tích thống kê tổng hợp, không xuất bản ghi cụ thể
