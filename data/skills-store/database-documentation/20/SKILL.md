---
name: database-documentation
description: Tạo tài liệu kỹ thuật chuẩn cho cơ sở dữ liệu Bytehouse theo template front_office (Reservation.md). Sử dụng skill này khi cần tạo tài liệu schema chi tiết với phân tích data-driven.
author: DA1
version: 2.0.0
tags: database, documentation, schema, bytehouse, clickhouse, da1, front-office
---

# Database Documentation Skill v2

## Mục đích
Tạo tài liệu kỹ thuật đầy đủ và chuẩn hóa cho cơ sở dữ liệu Bytehouse (Clickhouse), **tuân thủ 100% format template `vp_prod_ops_front_office_Reservation.md`**. 

**Template reference:** `/home/longdh5/.goclaw/workspace/teams/019d77c8-a46d-7056-b2df-0f0671e327c9/output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_Reservation.md`

**Yêu cầu bắt buộc:** Đọc và sao chép chính xác structure, format, styling từ Reservation.md trước khi viết bất kỳ table documentation nào.

Skill này chỉ dành riêng cho thành viên DA1.

## Quy trình thực hiện

### BƯỚC 0: ĐỌC TEMPLATE REFERENCE (BẮT BUỘC)
**Trước khi viết bất kỳ table documentation nào, PHẢI đọc template:**
```
/home/longdh5/.goclaw/workspace/teams/019d77c8-a46d-7056-b2df-0f0671e327c9/output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_Reservation.md
```

**Checklist xác nhận đã đọc template:**
- [ ] Đã đọc toàn bộ file Reservation.md
- [ ] Đã note lại structure 11 sections + footer
- [ ] Đã note cách nhóm columns trong Section 4 (Cấu Trúc Bảng)
- [ ] Đã note format của Section 6 (Phân Tích Nhanh) với 6 subsections
- [ ] Đã note style viết nhận xét sau mỗi bảng thống kê
- [ ] Đã note format queries với tiêu đề đánh số
- [ ] Đã note footer format

**KHÔNG BỎ QUA BƯỚC NÀY** - Nếu chưa đọc template, không được viết documentation.

---

### BƯỚC 1: Khảo sát database
```bash
SHOW TABLES FROM <database>
```
- List tất cả tables trong database
- Tạo file TABLE_LIST.md với danh sách tables, phân loại theo priority

---

### BƯỚC 2: Chạy script phân tích bảng
```bash
python3 script/common/bytehouse_describe.py <schema.table_name>
```
Script này sẽ tự động:
- Lấy cấu trúc đầy đủ bảng (column names, data types, nullable)
- Tải 10.000 dòng mẫu dữ liệu thực tế
- Phân tích thống kê: NULL counts, tỷ lệ %, top values, numeric stats
- **Giữ lại file mẫu dữ liệu tại /tmp/ để phân tích sâu hơn nếu cần**

**Output từ script:**
- Danh sách columns với data types
- Sample data 10K rows
- Statistics: NULL counts, percentages, top values, min/max/avg/median

---

### BƯỚC 3: Viết tài liệu theo TEMPLATE Reservation.md
- **File naming:** `vp_prod_ops_<domain>_<TableName>.md`
- **Structure:** Sao chép chính xác 11 sections + footer từ Reservation.md
- **Content:** Điền nội dung cụ thể của table đang viết
- **Style:** Giữ nguyên formatting, emoji, markdown style từ template
- **Đánh dấu:** ✅ Verified (từ query thực tế) vs ⚠️ Assumed (dựa trên naming convention)

**Quy trình viết chi tiết:**

1. **Copy structure từ Reservation.md:**
   - Tạo file mới với tên đúng convention
   - Copy toàn bộ headers, subheaders, table formats từ template
   - Giữ nguyên emoji (📋, 🎯, 📊, 🔐, 📈, 🔗, 💡, 🛠️, ⚠️, 📝)

2. **Điền nội dung cho từng section:**
   - Section 2: Điền 6 attributes cho table hiện tại
   - Section 3: Viết 2-3 đoạn mục đích (theo style template)
   - Section 4: Nhóm columns theo logic (như template đã làm)
   - Section 5: Điền PII classification
   - Section 6: Điền statistics từ script output (PHẢI có nhận xét)
   - Section 7: Vẽ relationship diagram
   - Section 8: Ghi chú nghiệp vụ
   - Section 9: Viết 5-7 queries (theo format template)
   - Section 10: 5+ lưu ý quan trọng
   - Section 11: Lịch sử cập nhật
   - Footer: Điền ngày, agent, data source

3. **Kiểm tra quality:**
   - Dùng Quality Checklist (15 items) bên dưới
   - So sánh side-by-side với Reservation.md
   - Check file size (20-60KB)

---

### BƯỚC 4: Phân tích quan hệ (Relationships)
- Xác định primary keys, foreign keys giữa các tables
- Query hệ thống để tìm foreign key constraints (nếu có)
- Tạo ER diagram sử dụng Mermaid syntax (file riêng: ER_DIAGRAM.md)
- **Style:** Theo đúng format tree diagram trong Reservation.md

---

### BƯỚC 5: Xuất bản
- Mỗi bảng thành 1 file .md riêng biệt (**KHÔNG gộp chung**)
- Tạo INDEX.md với links đúng file naming convention
- Tạo README.md overview database
- Tạo TABLE_LIST.md với metadata
- **Format INDEX.md:** Theo template trong Reservation.md

---

## Định dạng đầu ra chuẩn (TEMPLATE 11 SECTIONS + FOOTER)

### File naming convention
```
vp_prod_ops_<domain>_<TableName>.md
```

**Ví dụ:**
- `vp_prod_ops_front_office_Reservation.md` (TEMPLATE)
- `vp_prod_ops_transaction_account_PostTransaction.md`
- `vp_prod_ops_transaction_account_TransactionAccount.md`

---

### ⚠️ QUAN TRỌNG: ĐỌC TEMPLATE TRƯỚC KHI VIẾT

**Template reference:**
```
/home/longdh5/.goclaw/workspace/teams/019d77c8-a46d-7056-b2df-0f0671e327c9/output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_Reservation.md
```

**BẮT BUỘC:**
1. Mở file template trên
2. Copy toàn bộ structure (headers, subheaders, table formats)
3. Điền nội dung cụ thể của table đang viết
4. Giữ nguyên emoji, markdown style, formatting

**KHÔNG viết từ memory** - Luôn reference template trực tiếp.

---

### Section 1: Header (theo template)
```markdown
# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.Reservation
```

**Format:** `# Tài Liệu Kỹ Thuật: <schema>.<table_name>`

---

### Section 2: 📋 Tổng Quan (theo template)

**Template format (copy chính xác):**
```markdown
## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `Reservation` |
| **Mục đích** | Lưu trữ thông tin đặt phòng (booking) trước khi khách đến |
| **Phân loại** | Bảng nghiệp vụ Front Office (PMS) - Core |
| **Cập nhật** | Real-time/Near real-time |
| **Bytehouse Version** | 21.8.7.1 |
```

**Yêu cầu:**
- Đủ 6 attributes: Database, Table, Mục đích, Phân loại, Cập nhật, Bytehouse Version
- Mục đích: 1 câu ngắn gọn
- Phân loại: Core / Secondary / Audit / Config
- **Giữ nguyên format table với 2 columns** (Thuộc tính | Giá trị)

---

### Section 3: 🎯 Mục Đích Bảng (theo template)

**Template format (copy chính xác từ Reservation.md):**
```markdown
## 🎯 Mục Đích Bảng

Bảng `Reservation` là bảng **nghiệp vụ cốt lõi** của hệ thống PMS, ghi nhận toàn bộ thông tin đặt phòng từ khi tạo booking đến khi hoàn tất lưu trú hoặc hủy. Đây là nguồn dữ liệu chính cho:

- **Booking management**: Quản lý đặt phòng, sửa đổi, hủy
- **Revenue forecasting**: Dự báo doanh thu từ các booking tương lai
- **Channel analysis**: Phân tích hiệu quả kênh bán (DR, OTA, Travel Agent)
- **Customer analytics**: Hành vi đặt phòng, lead time, length of stay
- **Operational planning**: Lập kế hoạch nhân sự, buồng phòng dựa trên occupancy forecast

**Khác biệt với bảng Staying:**
- `Reservation`: Đặt phòng (có thể chưa đến, đã hủy)
- `Staying`: Lưu trú thực tế (đã check-in hoặc đã checkout)
```

**Yêu cầu:**
- **Đoạn 1:** 3-4 câu mô tả mục đích chính, là gì, làm gì
- **Bullet points:** 3-5 use cases chính với **bold label** + mô tả ngắn
- **Nếu có:** Section so sánh với bảng liên quan (như "Khác biệt với bảng Staying")
- **Style:** Giữ nguyên cách dùng bold, italic, list từ template

---

### Section 4: 📊 Cấu Trúc Bảng Chi Tiết (theo template)

**Template format (copy chính xác từ Reservation.md):**
```markdown
## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 79  
**Tổng số bản ghi:** 5,583,931

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ReservationId` | FixedString(16) | ❌ | **PK** - ID duy nhất của reservation | ❌ |
| 2 | `Id` | FixedString(16) | ❌ | ID nội bộ, có thể trùng với ReservationId | ❌ |
| 3 | `ConfirmationNumber` | String | ❌ | Mã xác nhận đặt phòng (ví dụ: VPCOBFNT5856574) | ❌ |

### Thông Tin Phòng và Loại Phòng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `RoomTypeId` | FixedString(16) | ❌ | FK - ID loại phòng | ❌ |
| 6 | `RoomTypeCode` | String | ❌ | Mã loại phòng (ví dụ: DEL, SUI) | ❌ |

### Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
...

### Trạng Thái
...

### Định Danh Tổ Chức và Khách Hàng
...

### Kênh Bán và Phân Khúc
...

### Số Lượng Khách
...

### Tài Chính
...

### Block Booking và Group
...

### Audit và System
...

### Thông Tin Khác
...
```

**Yêu cầu BẮT BUỘC (theo template):**
- **NHÓM columns theo logic nghiệp vụ** (KHÔNG liệt kê tất cả vào 1 table dài)
- **Template groups:** Trường Khóa & Định Danh, Thông Tin Phòng, Thời Gian, Trạng Thái, Định Danh Tổ Chức & Khách Hàng, Kênh Bán & Phân Khúc, Số Lượng Khách, Tài Chính, Block Booking, Audit, Thông Tin Khác
- **Liệt kê 100% columns** - kiểm tra với CSV header count (không được thiếu)
- **Table format:** 6 columns (# | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm)
- **Null column:** Dùng ❌ (NOT NULL) hoặc ✅ (Nullable)
- **Nhạy Cảm column:** Dùng ❌ (không PII) hoặc ⚠️ (PII)
- **Mô tả:** Ngắn gọn 1 dòng, có thể thêm ví dụ trong ngoặc
- **Tổng số trường:** Phải khớp với column count
- **Tổng số bản ghi:** Từ sample analysis hoặc estimate
- **Group headers:** Dùng `### Tên Group` (không dùng bold trong table)

---

### Section 5: 🔐 Phân Loại Dữ Liệu Nhạy Cảm (theo template)

**Template format (copy chính xác từ Reservation.md):**
```markdown
## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `mainGuestProfileId` | Định danh khách hàng | Access control, mask khi export |
| **PII** | `MainGuestProfile`, `FirstName`, `LastName` | Thông tin cá nhân | Deprecated, luôn NULL |
| **PII** | `license_plate` | Biển số xe | Mask khi export |
| **Business** | `Total`, `Balance`, `CurrencyCode` | Thông tin tài chính | Internal use only |
| **Business** | `SourceCode`, `MarketCode`, `RateCode` | Chiến lược kinh doanh | Internal use only |
| **Audit** | `CreatedBy`, `ModifiedBy`, `CreatedByName` | Audit trail | Internal use only |
```

**Yêu cầu (theo template):**
- **Table format:** 4 columns (Mức độ | Trường | Lý do | Yêu cầu xử lý)
- **Phân loại:** PII / Business / Audit (dùng **bold** cho mức độ)
- **Liệt kê:** Tất cả columns nhạy cảm, có thể group nhiều columns vào 1 row
- **Lý do:** Ngắn gọn, giải thích tại sao nhạy cảm
- **Yêu cầu xử lý:** Cụ thể (access control, mask, encrypt, internal only)

---

### Section 6: 📈 Phân Tích Nhanh (theo template - DATA-DRIVEN)

**Template format (copy chính xác từ Reservation.md):**

**BẮT BUỘC có đủ 6 subsections sau (theo đúng thứ tự):**

#### 6.1. Số lượng bản ghi
```markdown
### Số lượng bản ghi
- **Tổng:** 5,583,931 bản ghi
```

#### 6.2. Khoảng dữ liệu
```markdown
### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| ArrivalDate | 2019-12-31 | 2027-12-27 |
| DepartureDate | 2020-01-01 | 2028-01-01 |
| BookingDate | 2019-10-12 13:50:01 | 2026-04-10 15:55:10 |

**Nhận xét:** Dữ liệu booking có từ trước ngày arrival sớm nhất ~2.5 tháng (lead time)
```

#### 6.3. Kiểm tra NULL các trường quan trọng
```markdown
### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ReservationId | 0 | 0.00% | ✅ Tốt |
| Id | 0 | 0.00% | ✅ Tốt |
| ArrivalDate | 0 | 0.00% | ✅ Tốt |
| DepartureDate | 0 | 0.00% | ✅ Tốt |
| Status | 0 | 0.00% | ✅ Tốt |
| PropertyId | 0 | 0.00% | ✅ Tốt |
| RoomTypeId | 0 | 0.00% | ✅ Tốt |
| mainGuestProfileId | 0 | 0.00% | ✅ Tốt |
| Total | 0 | 0.00% | ✅ Tốt |
| CurrencyCode | 0 | 0.00% | ✅ Tốt |
| FirstName | 5,583,931 | 100.00% | ⚠️ Expected (deprecated) |
| LastName | 5,583,931 | 100.00% | ⚠️ Expected (deprecated) |
| MainGuestProfile | 5,583,931 | 100.00% | ⚠️ Expected (deprecated) |
| CompanyProfileId | 3,634,070 | 65.08% | ⚠️ Cá nhân đặt nhiều hơn công ty |
| Balance | 2,454,912 | 43.96% | ⚠️ Đã thanh toán hết |
| TravelAgentProfileId | 2,000,957 | 35.83% | ⚠️ Không qua đại lý |
| SourceCode | 13,288 | 0.24% | ✅ Tốt |
| MarketCode | 24,314 | 0.44% | ✅ Tốt |
| RateCode | 46 | 0.00% | ✅ Tốt |

**Nhận xét:**
- Các trường khóa và tài chính quan trọng đều có dữ liệu đầy đủ
- `FirstName`, `LastName`, `MainGuestProfile` luôn NULL - hệ thống dùng `mainGuestProfileId` để link sang bảng Profile
- 65% không có CompanyProfileId - đa số là khách lẻ
- 44% Balance NULL - có thể đã thanh toán hết hoặc chưa phát sinh balance
```

#### 6.4. Phân bố trạng thái
```markdown
### Phân bố trạng thái

| Status | Số bản ghi | Tỷ lệ | Mô tả |
|--------|-----------|-------|-------|
| Checkout | 4,376,760 | 78.38% | Đã hoàn tất lưu trú |
| Canceled | 1,028,388 | 18.42% | Đã hủy |
| Reserved | 131,025 | 2.35% | Đặt trước, chưa đến |
| Noshow | 36,215 | 0.65% | Không đến |
| Inhouse | 11,519 | 0.21% | Đang lưu trú |
| Precheckin | 24 | 0.00% | Sắp check-in |

**Nhận xét:**
- 78.38% đã checkout - dữ liệu lịch sử
- 18.42% hủy - **tỷ lệ hủy cao**, cần phân tích nguyên nhân theo kênh, market code
- 2.35% reserved - booking tương lai
- 0.21% inhouse - ~11.5k booking đang active
```

#### 6.5. Top values
```markdown
### Top kênh đặt phòng (SourceCode)

| SourceCode | Số bản ghi | Tỷ lệ | Mô tả |
|------------|-----------|-------|-------|
| DR | 3,167,592 | 56.73% | Direct - đặt trực tiếp |
| OT | 781,139 | 13.99% | Online Travel Agency |
| 74 | 638,776 | 11.44% | OTA cụ thể (cần mapping) |
| 60-OTA | 498,923 | 8.93% | OTA khác |
| 80 | 261,487 | 4.68% | Channel khác |
| 44 | 149,054 | 2.67% | Channel khác |
| 45 | 37,483 | 0.67% | Channel khác |

**Nhận xét:**
- 56.73% đặt trực tiếp (DR) - tốt, giảm commission
- ~23% qua OTA (OT + 74 + 60-OTA) - cần kiểm tra hoa hồng
- Nhiều kênh mã số (74, 80, 44, 45) - cần documentation mapping
```

#### 6.6. Numeric stats
```markdown
### Số đêm lưu trú

| Metric | Giá trị |
|--------|---------|
| Trung bình | 2.19 đêm |
| Median | 1.0 đêm |
| Min | 1 đêm |
| Max | 1,251 đêm (~3.4 năm) |

**Nhận xét:**
- Median = 1 đêm - đa số booking 1 đêm (day use hoặc transit)
- Max 1,251 đêm - có thể là dữ liệu lỗi hoặc long-stay đặc biệt
- Cần filter outlier khi phân tích
```

**Yêu cầu BẮT BUỘC (theo template):**
- **Đủ 6 subsections** theo thứ tự: Số lượng → Khoảng dữ liệu → NULL analysis → Phân bố → Top values → Numeric stats
- **Table formats:** Giữ nguyên số columns và headers từ template
- **NULL analysis:** Liệt kê 15-20 fields quan trọng, có ✅ Tốt hoặc ⚠️ Expected
- **Phân bố:** Liệt kê tất cả categories với count, %, mô tả
- **Top values:** Liệt kê top 5-10 values với count, %, mô tả
- **Numeric stats:** Có Trung bình, Median, Min, Max
- **NHẬN XÉT:** BẮT BUỘC có sau MỖI bảng thống kê (2-4 bullet points)
- **Style:** Dùng ✅ cho tốt, ⚠️ cho lưu ý, **bold** cho điểm quan trọng

---

### Section 7: 🔗 Quan Hệ Với Các Bảng Khác (theo template)

**Template format (copy chính xác từ Reservation.md):**
```markdown
## 🔗 Quan Hệ Với Các Bảng Khác

```
Reservation (PK: ReservationId)
   │
   ├───< Staying (FK: ReservationId)
   │
   ├───< ReservationRoomRate (FK: ReservationId)
   │
   ├───< ReservationPayment (FK: ReservationId)
   │
   ├───< Cancellation (FK: ReservationId)
   │
   ├───> PmsProfile (FK: mainGuestProfileId)
   │
   ├───> Property (FK: PropertyId)
   │
   ├───> RoomType (FK: RoomTypeId)
   │
   ├───> RatePlan (FK: RatePlanId)
   │
   └───> BlockBookingV2 (FK: BlockBookingV2Id)
```
```

**Yêu cầu (theo template):**
- **Tree diagram format:** Dùng ASCII art với `│`, `├───<`, `└───>`
- **PK notation:** `(PK: ColumnName)` sau tên table
- **FK notation:** `(FK: ColumnName)` sau tên table
- **Relationship direction:**
  - `├───<` : one-to-many (table này là "one", child là "many")
  - `└───>` : many-to-one (table này là "many", parent là "one")
- **Liệt kê:** Tất cả FK relationships (cả incoming và outgoing)
- **Grouping:** Có thể group theo loại quan hệ nếu nhiều

---

### Section 8: 💡 Ghi Chú Nghiệp Vụ

```markdown
## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo Reservation

1. **Tạo booking**: Người dùng tạo reservation qua kênh (DR, OTA, TA)
2. **Xác nhận**: Hệ thống sinh `ConfirmationNumber`, `ReservationId`
3. **Pre-arrival**: Có thể sửa đổi (room type, dates, guest info)
4. **Check-in**: Chuyển status sang `Inhouse`
5. **Check-out**: Chuyển status sang `Checkout`

### Trạng Thái

| Status | Mô tả | Transition |
|--------|-------|------------|
| `Reserved` | Đặt trước, chưa đến | → Inhouse / Canceled / Noshow |
| `Inhouse` | Đang lưu trú | → Checkout |
| `Checkout` | Đã hoàn tất | (terminal) |

### Data Quality Notes

1. **FirstName/LastName luôn NULL**: Hệ thống dùng `mainGuestProfileId`
2. **Balance NULL**: Có thể là đã thanh toán hết HOẶC chưa phát sinh
3. **Max nights = 1,251**: Có thể là dữ liệu lỗi, cần filter outlier
```

---

### Section 9: 🛠️ Hướng Dẫn Query Mẫu (theo template)

**Template format (copy chính xác từ Reservation.md):**
```markdown
## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách booking chưa đến (Reserved)

```sql
SELECT 
    ReservationId,
    ConfirmationNumber,
    ArrivalDate,
    DepartureDate,
    SourceCode,
    MarketCode,
    Total,
    numberOfAdult
FROM vp_prod_ops_front_office.Reservation
WHERE Status = 'Reserved'
  AND ArrivalDate >= today()
ORDER BY ArrivalDate;
```

### 2. Số booking theo ngày arrival (30 ngày tới)

```sql
SELECT 
    ArrivalDate,
    count() as cnt,
    countIf(Status = 'Canceled') * 100.0 / count() as cancel_rate
FROM vp_prod_ops_front_office.Reservation
WHERE ArrivalDate BETWEEN today() AND today() + 30
GROUP BY ArrivalDate
ORDER BY ArrivalDate;
```

### 3. Tỷ lệ hủy theo kênh

```sql
SELECT 
    SourceCode,
    count() as total,
    countIf(Status = 'Canceled') as canceled,
    canceled * 100.0 / total as cancel_rate
FROM vp_prod_ops_front_office.Reservation
WHERE ArrivalDate >= '2025-01-01'
GROUP BY SourceCode
HAVING total > 1000
ORDER BY cancel_rate DESC;
```

### 4. Lead time trung bình theo kênh

```sql
SELECT 
    SourceCode,
    avg(dateDiff('day', BookingDate, ArrivalDate)) as avg_lead_time,
    median(dateDiff('day', BookingDate, ArrivalDate)) as median_lead_time
FROM vp_prod_ops_front_office.Reservation
WHERE Status IN ('Checkout', 'Inhouse', 'Reserved')
  AND ArrivalDate >= '2025-01-01'
GROUP BY SourceCode
ORDER BY avg_lead_time DESC;
```

### 5. Doanh thu forecast theo tháng

```sql
SELECT 
    toStartOfMonth(ArrivalDate) as month,
    count() as bookings,
    sum(Total) as total_revenue,
    avg(Total) as avg_booking_value
FROM vp_prod_ops_front_office.Reservation
WHERE Status IN ('Reserved', 'Inhouse')
  AND ArrivalDate >= '2026-04-01'
GROUP BY month
ORDER BY month;
```

### 6. Top 10 market code theo volume

```sql
SELECT 
    MarketCode,
    count() as cnt,
    sum(Total) as total_revenue,
    avg(dateDiff('day', ArrivalDate, DepartureDate)) as avg_nights
FROM vp_prod_ops_front_office.Reservation
WHERE MarketCode IS NOT NULL
  AND ArrivalDate >= '2025-01-01'
GROUP BY MarketCode
ORDER BY cnt DESC
LIMIT 10;
```
```

**Yêu cầu (theo template):**
- **TỐI THIỂU 5 queries, TỐI ĐA 7 queries**
- **Tiêu đề:** `### N. Tên query mô tả mục đích` (ví dụ: `### 1. Danh sách booking chưa đến (Reserved)`)
- **SQL format:** Dùng ```sql code block
- **Query types:** Bao phủ Basic SELECT, Aggregation, JOIN, Time series, Business metrics
- **Style:** Giữ nguyên formatting từ template (indentation, line breaks)

---

### Section 10: ⚠️ Lưu Ý Quan Trọng (theo template)

**Template format (copy chính xác từ Reservation.md):**
```markdown
## ⚠️ Lưu Ý Quan Trọng

1. **PII Handling**: `mainGuestProfileId`, `license_plate` là PII - cần access control và mask khi export
2. **Data Quality**:
   - `FirstName`, `LastName`, `MainGuestProfile` luôn NULL - dùng `mainGuestProfileId`
   - Filter `BookingDate` với `toYear(BookingDate) >= 2000` để tránh year 0
   - Filter length of stay < 30 ngày để loại outlier
3. **Performance**:
   - Index: `ArrivalDate`, `Status`, `PropertyId`, `SourceCode`, `MarketCode`
   - Partition theo `ArrivalDate` (year/month)
4. **Business Logic**:
   - Balance NULL ≠ đã thanh toán hết, có thể chưa phát sinh balance (chưa check-in)
   - Status transition cần theo dõi qua `PrevStatus` và các trường `*At`
5. **Financial Data**: `Total`, `Balance`, `total_payment`, `total_charge` cần hiểu ngữ cảnh trước khi tính toán
```

**Yêu cầu (theo template):**
- **5 điểm chính:** PII Handling, Data Quality, Performance, Business Logic, Financial Data
- **Format:** Numbered list với **bold** cho category
- **Sub-bullets:** Dùng `-` cho chi tiết trong mỗi điểm
- **Code:** Dùng `code` cho column names, function names
- **Style:** Giữ nguyên formatting từ template

---

### Section 11: 📝 Lịch Sử Cập Nhật Tài Liệu (theo template)

**Template format (copy chính xác từ Reservation.md):**
```markdown
## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-10 | DA1 | Tạo tài liệu kỹ thuật đầy đủ |
| 2026-04-10 | DA1 | Phân tích 5.58M bản ghi, 79 trường |
| 2026-04-10 | DA1 | Bổ sung query mẫu và lưu ý nghiệp vụ |
```

**Yêu cầu (theo template):**
- **Table format:** 3 columns (Ngày | Người cập nhật | Nội dung)
- **Ngày:** YYYY-MM-DD format
- **Người cập nhật:** DA1, DA2, QC, Leader
- **Nội dung:** Mô tả ngắn gọn thay đổi

---

### Footer (theo template)

**Template format (copy chính xác từ Reservation.md):**
```markdown
*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-10*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_front_office.Reservation*
```

**Yêu cầu (theo template):**
- **3 dòng:** Generated by | Last updated | Data source
- **Format:** *italic* cho toàn bộ footer
- **Data source:** Bytehouse version + schema.table
- **Style:** Giữ nguyên formatting từ template

---

## Files tổng hợp

### INDEX.md
```markdown
# Database: <database_name>

## 📊 Tổng Quan
- **Database:** `<database_name>`
- **Tổng số tables:** 19
- **Mục đích:** Mô tả ngắn

## 📁 Danh Mục Tables

### Priority 1: Core Tables
| # | Table | File | Status |
|---|-------|------|--------|
| 1 | TransactionAccount | [vp_prod_ops_transaction_account_TransactionAccount.md](./vp_prod_ops_transaction_account_TransactionAccount.md) | ✅ Completed |

### Priority 2: Secondary Tables
...
```

### TABLE_LIST.md
```markdown
# Danh Sách Tables: <database_name>

| # | Table Name | Priority | Category | CSV Status | Documentation Status |
|---|------------|----------|----------|------------|---------------------|
| 1 | TransactionAccount | 1 | Core | ✅ Exported | ✅ Completed |
```

### README.md
```markdown
# Database: <database_name>

## Overview
Mô tả tổng quan về database, mục đích, scope.

## Scope
- Tables included: 19
- Domain: Transaction, Account, Payment

## Limitations
- Sample data: 10K rows per table
- Date range: 2025-01-01 to 2026-04-12

## Assumptions
- Relationships marked ⚠️ là inferred từ naming convention
```

### ER_DIAGRAM.md
```markdown
# ER Diagram: <database_name>

```mermaid
erDiagram
    TransactionAccount ||--o{ PostTransaction : "has many"
    PostTransaction ||--o{ AutomationPostingActivity : "generates"
```
```

---

## Quality Checklist (BẮT BUỘC CHECK TRƯỚC KHI SUBMIT)

MỖI file phải pass checklist này:

- [ ] **File naming:** `vp_prod_ops_<domain>_<TableName>.md`
- [ ] **Section 2:** Đủ 6 attributes trong Tổng Quan
- [ ] **Section 3:** 2-3 đoạn chi tiết (không viết sơ sài)
- [ ] **Section 4:** Liệt kê đủ 100% columns (check với CSV header count)
- [ ] **Section 4:** Columns được NHÓM theo logic nghiệp vụ (không phải 1 table dài)
- [ ] **Section 5:** PII table với sensitivity levels
- [ ] **Section 6:** Có NULL % counts CỤ THỂ từ sample (không để trống)
- [ ] **Section 6:** Có top values cho categorical columns
- [ ] **Section 6:** Có numeric stats (min/max/avg/median) cho numeric columns
- [ ] **Section 6:** Có NHẬN XÉT sau mỗi bảng thống kê
- [ ] **Section 7:** Relationships với confidence marker (✅/⚠️)
- [ ] **Section 9:** Đủ 5-7 queries với comments Purpose rõ ràng
- [ ] **Section 10:** Đủ 5 điểm lưu ý quan trọng
- [ ] **Footer:** Có document generated by + last updated + data source
- [ ] **File size:** 20-60KB (không quá ngắn <15KB, không quá dài >70KB)

---

## Anti-Patterns (TUYỆT ĐỐI TRÁNH)

❌ **File naming sai:**
- `AutomationPostingActivity.md` (thiếu prefix)
- `REMAINING_TABLES.md` (gộp chung nhiều tables)

❌ **Chất lượng sơ sài:**
- Section 3 chỉ có 1 đoạn ngắn
- Section 4 liệt kê tất cả columns vào 1 table dài (không nhóm)
- Section 6 để NULL % = "unknown" hoặc trống
- Chỉ có 2-3 queries (không đủ 5-7)
- Chỉ có 2-3 lưu ý (không đủ 5)
- File <15KB (quá ngắn)

❌ **Data không cụ thể:**
- Không có số bản ghi cụ thể
- Không có NULL counts
- Không có top values percentages
- Không có numeric stats (min/max/avg)

---

## Phạm vi
✅ Xử lý: Bytehouse (Clickhouse)
✅ Chỉ được phép thực thi lệnh SELECT, SHOW, DESCRIBE
❌ Không sửa đổi cấu trúc database. Tuyệt đối không chạy UPDATE, DELETE, INSERT, ALTER
❌ Không xuất dữ liệu thực tế nhạy cảm

## Bảo mật
- Không bao gồm mật khẩu, thông tin kết nối trong tài liệu
- Đánh dấu rõ các trường chứa dữ liệu cá nhân (PII)
- Chỉ phân tích thống kê tổng hợp, không xuất bản ghi cụ thể
