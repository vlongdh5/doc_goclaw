# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.PostTransactionInhouseInfo

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `PostTransactionInhouseInfo` |
| **Mục đích** | Thông tin in-house guests cho transaction tracking |
| **Phân loại** | Bảng Analytics - Guest Tracking |
| **Cập nhật** | Real-time (check-in, check-out) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích

Bảng `PostTransactionInhouseInfo` lưu trữ **thông tin in-house guests** liên kết với transactions, cung cấp context về guest (room number, confirmation, profile) cho reporting và analysis.

**Use cases:**
- **In-house guest tracking**: Theo dõi khách đang lưu trú
- **Transaction context**: Link transactions với guest info
- **Operational reporting**: Reports theo room, guest type
- **Service personalization**: Guest preferences cho service

---

## 📊 Cấu Trúc Bảng

**Tổng số trường:** 12

### Khóa và Liên Kết
| # | Trường | Type | Null | Mô Tả | PII |
|---|--------|------|------|-------|-----|
| 1 | `PostTransactionId` | String | ❌ | **PK** - FK PostTransaction | ❌ |
| 2 | `RoomNumber` | String | ✅ | Số phòng hiện tại | ⚠️ |
| 3 | `ConfirmationNumber` | String | ✅ | Confirmation number | ❌ |
| 4 | `ProfileId` | String | ✅ | FK Profile guest | ⚠️ PII |
| 5 | `State` | Int32 | ✅ | Trạng thái | ❌ |

### Audit & System
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 6-9 | `CreatedAt`, `CreatedBy`, `ModifiedAt`, `OrganizationId` | Various | ✅ | Audit fields |
| 10-12 | `PropertyId`, `VinGroupID`, `PearlClubID` | Various | ✅ | Property & loyalty |

---

## 🔐 PII Classification

| Mức độ | Trường | Lý do | Xử lý |
|--------|--------|-------|-------|
| **PII** | `ProfileId` | Guest identifier | 🟠 Limit access |
| **Operational** | `RoomNumber` | Room assignment | 🟡 Internal only |
| **Audit** | `CreatedBy`, `CreatedAt` | Audit trail | 🟢 Standard |

---

## 📈 Phân Tích Nhanh

### Sample: 10,000 records

**NULL Analysis:**
| Trường | NULL % |
|--------|--------|
| PostTransactionId | 0% ✅ PK |
| RoomNumber | 0% ✅ |
| ConfirmationNumber | 0% ✅ |
| ProfileId | 0% ✅ |
| State | 0% ✅ |
| VinGroupID, PearlClubID | 90% ⚠️ Only loyalty members |

**State Distribution:**
| State | % | Mô tả |
|-------|---|-------|
| 1 | 100% | Active (in-house) |

**Numeric Stats:**
- Sample fully populated cho core fields
- VinGroupID/PearlClubID 90% NULL - expected (only loyalty members)

**NHẬN XÉT:**
- 100% State = 1 - chỉ active in-house guests
- Core fields (PostTransactionId, RoomNumber, ConfirmationNumber, ProfileId) always populated
- Small table (12 cols) - focused on essential info

---

## 🔗 Quan Hệ

```
PostTransactionInhouseInfo (PK: PostTransactionId)
   │
   ├───> PostTransaction (FK: PostTransactionId)
   ├───> PmsProfile (FK: ProfileId)
   ├───> Property (FK: PropertyId)
   └───> Organization (FK: OrganizationId)
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình
1. **Check-in**: Tạo record khi guest check-in
2. **Transaction linking**: Link với PostTransaction
3. **Check-out**: Update state hoặc archive

### Data Quality
- PostTransactionId luôn NOT NULL
- RoomNumber, ConfirmationNumber always populated
- State = 1 cho active in-house guests

---

## 🛠️ Query Mẫu

```sql
-- 1. Current in-house transactions
SELECT PostTransactionId, RoomNumber, ConfirmationNumber, ProfileId
FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo
WHERE State = 1 LIMIT 100;

-- 2. By property
SELECT PropertyId, count() as inhouse_count
FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo
WHERE State = 1 GROUP BY PropertyId ORDER BY inhouse_count DESC;

-- 3. By room number
SELECT RoomNumber, count() as txn_count
FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo
GROUP BY RoomNumber ORDER BY txn_count DESC LIMIT 20;

-- 4. Loyalty members in-house
SELECT countIf(VinGroupID IS NOT NULL) as vin_members,
       countIf(PearlClubID IS NOT NULL) as pearl_members,
       count() as total
FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo
WHERE State = 1;

-- 5. Join with PostTransaction
SELECT pii.RoomNumber, pt.Amount, pt.TransactionType
FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo pii
JOIN vp_prod_ops_transaction_account.PostTransaction pt 
  ON pii.PostTransactionId = pt.Id
WHERE pii.State = 1 LIMIT 100;

-- 6. By confirmation number
SELECT ConfirmationNumber, count() as txn_count, sum(pt.Amount) as total
FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo pii
JOIN vp_prod_ops_transaction_account.PostTransaction pt 
  ON pii.PostTransactionId = pt.Id
GROUP BY ConfirmationNumber ORDER BY total DESC LIMIT 20;

-- 7. PII-compliant: Masked profile
SELECT substring(ConfirmationNumber, 1, 4) || '***' as masked_conf,
       RoomNumber, PropertyId
FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo
WHERE State = 1 LIMIT 100;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **PII Handling:** ProfileId là guest identifier - limit access to authorized roles
2. **Data Quality:** 100% State = 1 trong sample - chỉ active in-house guests
3. **Business Logic:** PostTransactionId là PK và FK - one-to-one với PostTransaction
4. **Performance:** Index `PropertyId`, `RoomNumber`, `State`
5. **Lifecycle:** Records nên được archive/update khi guest check-out

---

## 📝 Lịch Sử Cập Nhật

| Ngày | Người | Nội dung |
|------|-------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu |
| 2026-04-12 | DA1 | Phân tích 10K sample, 12 cols, PII flagged |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.PostTransactionInhouseInfo*
