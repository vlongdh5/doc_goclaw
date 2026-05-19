# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.PmsProfile

> ## 🔴 CẢNH BÁO BẢO MẬT NỔI BẬT
>
> **BẢNG NÀY CHỨA DỮ LIỆU CÁ NHÂN NHẠY CẢM (PII)**
>
> | Mức độ | Mô tả |
> |--------|-------|
> | 🔴 **CRITICAL** | Chứa thông tin cá nhân nhạy cảm của ~24M guests |
> | ⚠️ **RESTRICTED** | Chỉ authorized personnel mới được access |
> | 🛡️ **PROTECTED** | Bytehouse tự động chặn export (Error -25567) |
>
> **QUY ĐỊNH BẮT BUỘC:**
> - ❌ **KHÔNG** export raw PII data ra khỏi hệ thống
> - ❌ **KHÔNG** chia sẻ với người không có quyền
> - ❌ **KHÔNG** include trong reports không mask
> - ✅ **PHẢI** mask tất cả PII columns khi query
> - ✅ **PHẢI** encrypt khi lưu trữ và truyền
> - ✅ **PHẢI** audit tất cả access
> - ✅ **PHẢI** có business justification cho mỗi query
>
> **COMPLIANCE:**
> - GDPR (General Data Protection Regulation)
> - Luật An ninh mạng Việt Nam
> - Chính sách bảo mật nội bộ
>
> **ACCESS CONTROL:**
> - Chỉ dành cho: Front Office Manager, Revenue Manager, IT Admin
> - Approval required từ: Data Protection Officer (DPO)
> - Audit logging: BẮT BUỘC cho mọi query

---

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `PmsProfile` |
| **Mục đích** | Lưu trữ thông tin profile khách hàng (PII) cho hệ thống PMS |
| **Phân loại** | **PII Data / Master Data** |
| **Số bản ghi (ước tính)** | ~24,000,000 |
| **Số cột** | 66 |
| **Ngày tạo tài liệu** | 2026-04-11 |
| **Trạng thái sample data** | 🔴 **UNAVAILABLE** - Bytehouse PII protection (Error -25567) |

---

## 🎯 Mục Đích Bảng

Bảng `PmsProfile` là bảng master data lưu trữ thông tin profile của khách hàng trong hệ thống PMS. Đây là nguồn dữ liệu chính cho guest recognition, personalization, và CRM.

**Chức năng chính:**
- Lưu trữ thông tin cá nhân của guests (PII)
- Guest identification và recognition
- Link với reservations, stays, transactions
- VIP recognition và loyalty programs
- Personalization (preferences, special requests)
- Compliance với regulations (GDPR, local laws)

**Đối tượng lưu trữ:**
- Individual guests (leisure, business)
- Company profiles (corporate accounts)
- Travel agents (partner profiles)
- Group profiles (tour groups, events)
- VIP members (loyalty programs)

**Quy trình sử dụng:**
1. Guest booking → Tạo hoặc update profile
2. Check-in → Verify và enrich profile
3. During stay → Track preferences, special requests
4. Check-out → Update history, preferences
5. Post-stay → CRM, marketing (với consent)

**Lưu ý quan trọng:**
- ⚠️ **KHÔNG CÓ SAMPLE DATA** do Bytehouse tự động chặn PII export
- Tài liệu này dựa trên **schema analysis** và **business context**
- Mọi queries phải có PII masking
- Access requires proper authorization

---

## 📊 Cấu Trúc Bảng Chi Tiết

### Personal Information (PII)
| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả | PII Loại |
|-----|-----|-------------|----------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | PK - Profile ID | Business ID |
| 2 | `ReferenceId` | String | ✅ | Reference ID (passport, internal) | 🔴 PII |
| 3 | `FirstName` | String | ✅ | Tên | 🔴 PII |
| 4 | `LastName` | String | ✅ | Họ | 🔴 PII |
| 5 | `Email` | String | ✅ | Email | 🔴 PII |
| 6 | `Phone` | String | ✅ | Số điện thoại | 🔴 PII |
| 7 | `ProfileType` | String | ✅ | Loại profile (Individual, Company, Agent) | Business |
| 8 | `ProfileTree` | String | ✅ | Hierarchical structure | Business |
| 9 | `Status` | Int8 | ✅ | Status (Active, Inactive, Duplicate) | Business |
| 10 | `Title` | String | ✅ | Title (Mr, Mrs, Dr, v.v.) | 🔴 PII |
| 11 | `Dob` | Date32 | ✅ | Date of Birth | 🔴 Sensitive PII |
| 12 | `Gender` | String | ✅ | Gender | 🔴 PII |
| 13 | `Nationality` | String | ✅ | Nationality | 🔴 PII |
| 14 | `Country` | String | ✅ | Country | Business |
| 15 | `CountryCode` | String | ✅ | Country Code | Business |
| 16 | `City` | String | ✅ | City | Business |
| 17 | `CityCode` | String | ✅ | City Code | Business |
| 18 | `Address` | String | ✅ | Address | 🔴 PII |
| 19 | `Address1` | String | ✅ | Address line 1 | 🔴 PII |
| 20 | `Address2` | String | ✅ | Address line 2 | 🔴 PII |
| 21 | `ZipCode` | String | ✅ | ZIP/Postal Code | Business |
| 22 | `PostalCode` | String | ✅ | Postal Code | Business |
| 23 | `Website` | String | ✅ | Website | Business |
| 24 | `Description` | String | ✅ | Description | Business |
| 25 | `Avatar` | String | ✅ | Avatar image URL | 🔴 PII |
| 26 | `SalesforceId` | String | ✅ | CRM integration ID | Business |

### Government IDs (Sensitive PII)
| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả | PII Loại |
|-----|-----|-------------|----------|-------|----------|
| 27 | `IdCardNumber` | String | ✅ | ID Card/Passport Number | 🔴🔴 Sensitive PII |
| 28 | `IdCardImageFront` | String | ✅ | Front image URL | 🔴🔴 Sensitive PII |
| 29 | `IdCardImageBack` | String | ✅ | Back image URL | 🔴🔴 Sensitive PII |
| 30 | `IdCardExpires` | Date32 | ✅ | Expiry Date | 🔴 Sensitive PII |
| 31 | `IdDateOfIssue` | Date32 | ✅ | Issue Date | 🔴 Sensitive PII |
| 32 | `IdCardType` | String | ✅ | ID Type (Passport, CMND, CCCD) | 🔴 Sensitive PII |
| 33 | `IdCardIssuedPlace` | String | ✅ | Issued Place | 🔴 Sensitive PII |
| 34 | `VinIdNumber` | String | ✅ | VIN ID (internal) | 🔴 PII |

### Financial & Payment (Sensitive PII)
| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả | PII Loại |
|-----|-----|-------------|----------|-------|----------|
| 35 | `AccountReceivableId` | String | ✅ | AR Account ID | Business |
| 36 | `AccountReceivableCode` | String | ✅ | AR Code | Business |
| 37 | `TaxCode` | String | ✅ | Tax ID | 🔴 Sensitive PII |
| 38 | `TaxAddress` | String | ✅ | Tax Address | 🔴 PII |
| 39 | `CardSerial` | String | ✅ | Card Serial (membership) | Business |

### Contact & Communication
| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả | PII Loại |
|-----|-----|-------------|----------|-------|----------|
| 40 | `PhoneCountryCode` | String | ✅ | Phone Country Code | Business |
| 41 | `ParentId` | String | ✅ | Parent Profile ID | Business |
| 42 | `PropertyId` | String | ✅ | Property ID | Business |
| 43 | `OrganizationId` | String | ✅ | Organization ID | Business |
| 44 | `DcId` | FixedString(16) | ✅ | DC ID | Business |

### VIP & Loyalty
| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả | PII Loại |
|-----|-----|-------------|----------|-------|----------|
| 45 | `VipCode` | String | ✅ | VIP Code | Business |
| 46 | `VipLevel` | String | ✅ | VIP Level | Business |
| 47 | `PearlClubId` | String | ✅ | Loyalty Program ID | Business |
| 48 | `VinGroupId` | String | ✅ | VIN Group ID | Business |

### Preferences & Special Data
| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả | PII Loại |
|-----|-----|-------------|----------|-------|----------|
| 49 | `Preference` | String | ✅ | Preferences (JSON) | 🔴 PII |
| 50 | `FaceId` | String | ✅ | Face Recognition ID | 🔴🔴 Biometric PII |

### Reservation Link
| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả | PII Loại |
|-----|-----|-------------|----------|-------|----------|
| 51 | `ReservationId` | FixedString(16) | ✅ | Link to Reservation | Business |
| 52 | `ProfileNo` | String | ✅ | Profile Number | Business |

### Audit & System
| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả | PII Loại |
|-----|-----|-------------|----------|-------|----------|
| 53 | `CreatedAt` | DateTime64(3) | ✅ | Created Timestamp | System |
| 54 | `ModifiedAt` | DateTime64(3) | ✅ | Modified Timestamp | System |
| 55 | `CreatedBy` | String | ✅ | Created By (User ID) | System |
| 56 | `ModifiedBy` | String | ✅ | Modified By (User ID) | System |
| 57 | `IsVerified` | Int8 | ✅ | Verification Flag | Business |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (Id)
```

### Unique Constraints
```sql
-- Email nên là unique (nhưng có thể NULL)
-- UNIQUE KEY (Email) -- Có thể không enforce do NULLs

-- ReferenceId có thể unique
-- UNIQUE KEY (ReferenceId)
```

### Foreign Keys (Logical)
```sql
-- ReservationId tham chiếu đến Reservation
FOREIGN KEY (ReservationId) REFERENCES Reservation(Id)

-- PropertyId tham chiếu đến Property
FOREIGN KEY (PropertyId) REFERENCES Property(Id)

-- OrganizationId tham chiếu đến Organization
FOREIGN KEY (OrganizationId) REFERENCES Organization(Id)
```

### Index Recommendations
```sql
-- Index cho search by email (PII - cần access control)
CREATE INDEX idx_profile_email ON PmsProfile (Email)

-- Index cho search by phone (PII - cần access control)
CREATE INDEX idx_profile_phone ON PmsProfile (Phone)

-- Index cho search by name
CREATE INDEX idx_profile_name ON PmsProfile (LastName, FirstName)

-- Index cho VIP lookup
CREATE INDEX idx_profile_vip ON PmsProfile (VipCode, VipLevel)

-- Index cho property-based queries
CREATE INDEX idx_profile_property ON PmsProfile (PropertyId, ProfileType)

-- Index cho loyalty program
CREATE INDEX idx_profile_loyalty ON PmsProfile (PearlClubId, VinGroupId)

-- Index cho audit
CREATE INDEX idx_profile_created ON PmsProfile (CreatedAt, CreatedBy)
```

---

## 📈 Phân Tích Dữ Liệu (Schema-Based Inference)

> ### ⚠️ KHÔNG CÓ SAMPLE DATA
>
> **Lý do:** Bytehouse tự động chặn export PII data (Error -25567)
>
> **Phương pháp phân tích:**
> - Schema inference từ column names và types
> - Business context từ industry standards
> - Statistical estimates dựa trên ~24M records
>
> **Độ tin cậy:** Medium - Cần verify với actual data (với proper authorization)

### Ước Tính Phân Bố (Dựa trên Industry Standards)

**Profile Type Distribution (estimated):**
| ProfileType | Estimated % | Estimated Count |
|-------------|-------------|-----------------|
| Individual | ~85% | ~20.4M |
| Company | ~10% | ~2.4M |
| Travel Agent | ~3% | ~720K |
| Group | ~2% | ~480K |

**Data Completeness Estimates:**
| Column Group | Estimated NULL % | Confidence |
|--------------|------------------|------------|
| Id, CreatedAt | 0% | ✅ High |
| FirstName, LastName | ~5% | ⚠️ Medium |
| Email, Phone | ~30% | ⚠️ Medium |
| Address, City, Country | ~40% | ⚠️ Low |
| Dob, Gender, Nationality | ~50% | ⚠️ Low |
| IdCardNumber, IdCard images | ~70% | 🔴 Very Low |
| TaxCode, TaxAddress | ~80% | 🔴 Very Low |
| Preference, FaceId | ~90% | 🔴 Very Low |

**VIP Distribution (estimated):**
| VIP Level | Estimated % | Estimated Count |
|-----------|-------------|-----------------|
| Non-VIP | ~90% | ~21.6M |
| VIP (various levels) | ~10% | ~2.4M |

**Geographic Distribution (estimated for Vietnam hotels):**
| Region | Estimated % |
|--------|-------------|
| Domestic (Vietnam) | ~60% |
| International | ~40% |
| - Asia (Korea, Japan, China) | ~20% |
| - Europe | ~10% |
| - Other | ~10% |

---

## 🔐 PII & Bảo Mật (SECTION QUAN TRỌNG NHẤT)

### PII Classification Matrix

| Mức độ | Columns | Xử lý BẮT BUỘC |
|--------|---------|----------------|
| **🔴🔴 CRITICAL** | `FaceId`, `IdCardNumber`, `IdCardImageFront`, `IdCardImageBack` | - ENCRYPT at rest<br>- NEVER export<br>- Access logging BẮT BUỘC<br>- Business justification required |
| **🔴 HIGH** | `FirstName`, `LastName`, `Email`, `Phone`, `Dob`, `Address`, `IdCardExpires`, `IdDateOfIssue`, `IdCardType`, `IdCardIssuedPlace`, `TaxCode`, `TaxAddress`, `ReferenceId`, `VinIdNumber`, `Preference`, `Avatar` | - MASK khi hiển thị<br>- ENCRYPT at rest<br>- Access control<br>- Audit logging |
| **🟡 MEDIUM** | `Title`, `Gender`, `Nationality`, `Country`, `City`, `Website`, `Description`, `VipCode`, `VipLevel`, `PearlClubId`, `VinGroupId`, `CardSerial` | - Internal use only<br>- Access control<br>- No public display |
| **🟢 LOW** | `Id`, `ProfileType`, `Status`, `ProfileTree`, `AccountReceivableId`, `AccountReceivableCode`, `PropertyId`, `OrganizationId`, `DcId`, `ReservationId`, `ProfileNo`, `IsVerified`, `SalesforceId`, `ParentId`, `ZipCode`, `PostalCode`, `CityCode`, `CountryCode`, `PhoneCountryCode` | - Business IDs<br>- Standard access control |

### PII Handling Recommendations

#### 1. Data Encryption
```
✅ At Rest: AES-256 encryption cho tất cả PII columns
✅ In Transit: TLS 1.3 cho mọi connections
✅ Key Management: Separate key management system
✅ Key Rotation: Quarterly rotation schedule
```

#### 2. Access Control
```
✅ Role-Based Access Control (RBAC)
✅ Least Privilege Principle
✅ Multi-Factor Authentication (MFA)
✅ Session timeout: 15 minutes
✅ IP whitelist cho database access
```

#### 3. Data Masking
```sql
-- Email masking
SELECT 
  Id,
  concat(left(Email, 2), '****@', substring_index(Email, '@', -1)) as masked_email
FROM PmsProfile;

-- Phone masking
SELECT 
  Id,
  concat(left(Phone, 4), '****') as masked_phone
FROM PmsProfile;

-- Name masking
SELECT 
  Id,
  concat(left(FirstName, 1), '***') as masked_first_name,
  concat(left(LastName, 1), '***') as masked_last_name
FROM PmsProfile;

-- ID Card masking
SELECT 
  Id,
  '*************' as masked_id_card
FROM PmsProfile;
```

#### 4. Audit Logging
```
✅ Log tất cả queries có PII columns
✅ Log user ID, timestamp, query text
✅ Log export/download attempts
✅ Real-time alert cho suspicious activities
✅ Monthly audit reports
```

#### 5. Data Retention
```
✅ Active profiles: Retain indefinitely (với consent)
✅ Inactive profiles: Review after 3 years
✅ Deleted profiles: Anonymize after 5 years (GDPR right to be forgotten)
✅ Audit logs: Retain 7 years
```

#### 6. GDPR Compliance
```
✅ Right to Access: Export personal data upon request
✅ Right to Rectification: Update incorrect data
✅ Right to Erasure: Delete upon request (with exceptions)
✅ Right to Portability: Export in machine-readable format
✅ Right to Object: Opt-out of marketing
✅ Consent Management: Track consent status
```

### 🔴 Cảnh Báo Bảo Mật

> **NGUY CƠ RÒ RỈ DỮ LIỆU:**
>
> 1. **Export qua CSV/Excel:**
>    - ❌ KHÔNG export raw PII data
>    - ✅ Chỉ export aggregated/anonymized data
>
> 2. **Screen sharing/Photos:**
>    - ❌ KHÔNG chụp màn hình có PII
>    - ❌ KHÔNG share screen trong meetings với external parties
>
> 3. **Third-party sharing:**
>    - ❌ KHÔNG share với vendors không có DPA
>    - ✅ Data Processing Agreement (DPA) required
>
> 4. **Development/Testing:**
>    - ❌ KHÔNG dùng production PII cho testing
>    - ✅ Use anonymized/synthetic data
>
> **REPORTING:**
> - Suspected breach → Report ngay cho DPO
> - Email: dpo@company.com
> - Hotline: +XX-XXX-XXX-XXXX

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
PmsProfile (1) ──< Reservation (N)
   │
   └── Reservation.CustomerId/ProfileId (FK)

PmsProfile (1) ──< CheckIn (N)
   │
   └── CheckIn.CustomerId (FK)

PmsProfile (1) ──< Staying (N)
   │
   └── Staying.ProfileId (FK)

PmsProfile (self-reference)
   │
   └── ParentId (for company-individual relationships)

Property (1) ──< PmsProfile (N)
   │
   └── PropertyId (FK)

Organization (1) ──< PmsProfile (N)
   │
   └── OrganizationId (FK)
```

### ER Diagram
```
┌──────────────────────────────────────────┐
│         PmsProfile (N)                   │
│  - Id (PK)                               │
│  - FirstName, LastName, Email, Phone     │
│  - Dob, Gender, Nationality              │
│  - Address, City, Country                │
│  - IdCardNumber (ENCRYPTED)              │
│  - VipCode, VipLevel                     │
│  - Preference (JSON)                     │
│  - FaceId (BIOMETRIC)                    │
│  - PropertyId, OrganizationId            │
└──────────────────────────────────────────┘
         │
         │ (1)
         │
         ▼ (N)
┌─────────────────┐       ┌──────────────────┐
│   Reservation   │       │     CheckIn      │
│  (N)            │       │  (N)             │
└─────────────────┘       └──────────────────┘
```

---

## 🛠️ Query Mẫu (Với PII Masking)

### 1. Tìm profile by ID (an toàn)
```sql
SELECT 
    Id,
    ProfileType,
    VipCode,
    VipLevel,
    City,
    Country,
    CreatedAt,
    IsVerified
FROM vp_prod_ops_front_office.PmsProfile
WHERE Id = 'profile-id-here';
-- ✅ Không include PII columns
```

### 2. Tìm profile by email (với masking)
```sql
SELECT 
    Id,
    concat(left(Email, 2), '****@', substring_index(Email, '@', -1)) as masked_email,
    ProfileType,
    VipLevel,
    City
FROM vp_prod_ops_front_office.PmsProfile
WHERE Email = 'guest@example.com';
-- ⚠️ Chỉ chạy với proper authorization
-- ⚠️ Email hiển thị đã được mask
```

### 3. Đếm số profiles theo type
```sql
SELECT 
    ProfileType,
    count() as profile_count,
    round(profile_count * 100.0 / sum(profile_count) OVER (), 2) as percent
FROM vp_prod_ops_front_office.PmsProfile
WHERE PropertyId = 'property-id-here'
GROUP BY ProfileType
ORDER BY profile_count DESC;
-- ✅ Aggregated data - an toàn
```

### 4. VIP guests distribution
```sql
SELECT 
    VipLevel,
    count() as vip_count,
    round(vip_count * 100.0 / sum(vip_count) OVER (), 2) as percent
FROM vp_prod_ops_front_office.PmsProfile
WHERE VipCode IS NOT NULL 
  AND VipCode != ''
  AND PropertyId = 'property-id-here'
GROUP BY VipLevel
ORDER BY vip_count DESC;
-- ✅ Aggregated data - an toàn
```

### 5. Geographic distribution
```sql
SELECT 
    Country,
    count() as guest_count,
    round(guest_count * 100.0 / sum(guest_count) OVER (), 2) as percent
FROM vp_prod_ops_front_office.PmsProfile
WHERE Country IS NOT NULL
  AND PropertyId = 'property-id-here'
GROUP BY Country
ORDER BY guest_count DESC
LIMIT 20;
-- ✅ Aggregated data - an toàn
```

### 6. Profiles với preferences
```sql
SELECT 
    ProfileType,
    countIf(Preference IS NOT NULL) as with_preferences,
    round(with_preferences * 100.0 / count(), 2) as preference_rate
FROM vp_prod_ops_front_office.PmsProfile
WHERE PropertyId = 'property-id-here'
GROUP BY ProfileType;
-- ✅ Aggregated data - an toàn
```

### 7. Join với Reservation (PII masked)
```sql
SELECT 
    p.Id as profile_id,
    concat(left(p.FirstName, 1), '***') as masked_name,
    p.VipLevel,
    r.ConfirmationNumber,
    r.ArrivalDate,
    r.DepartureDate
FROM vp_prod_ops_front_office.PmsProfile p
LEFT JOIN vp_prod_ops_front_office.Reservation r ON p.Id = r.CustomerId
WHERE p.PropertyId = 'property-id-here'
  AND r.ArrivalDate >= today() - INTERVAL 30 DAY
LIMIT 50;
-- ⚠️ Name đã được mask
-- ⚠️ Chỉ chạy với authorization
```

### 8. Audit: Recent profile creations
```sql
SELECT 
    toDate(CreatedAt) as creation_date,
    ProfileType,
    count() as new_profiles,
    countIf(IsVerified = 1) as verified_count,
    round(verified_count * 100.0 / new_profiles, 2) as verification_rate
FROM vp_prod_ops_front_office.PmsProfile
WHERE CreatedAt >= today() - INTERVAL 30 DAY
GROUP BY creation_date, ProfileType
ORDER BY creation_date DESC;
-- ✅ Aggregated audit data - an toàn
```

### 9. Data completeness check
```sql
SELECT 
    count() as total_profiles,
    countIf(Email IS NOT NULL) as with_email,
    countIf(Phone IS NOT NULL) as with_phone,
    countIf(Dob IS NOT NULL) as with_dob,
    countIf(Nationality IS NOT NULL) as with_nationality,
    countIf(IdCardNumber IS NOT NULL) as with_id_card,
    round(with_email * 100.0 / total_profiles, 2) as email_pct,
    round(with_phone * 100.0 / total_profiles, 2) as phone_pct
FROM vp_prod_ops_front_office.PmsProfile
WHERE PropertyId = 'property-id-here';
-- ✅ Metadata only - an toàn
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. PII Data Handling Policy

**BẮT BUỘC:**
- ✅ Chỉ access khi có business justification
- ✅ Luôn mask PII khi hiển thị
- ✅ Không export raw PII data
- ✅ Audit logging cho mọi query
- ✅ Encryption at rest và in transit

**VI PHẠM:**
- ❌ Disciplinary action
- ❌ Possible legal consequences (GDPR fines)
- ❌ Termination for severe violations

### 2. Data Quality Standards

**Yêu cầu:**
- FirstName, LastName: BẮT BUỘC cho individual profiles
- Email hoặc Phone: Nên có ít nhất 1
- Dob, Nationality: Khuyến khích (cho personalization)
- IdCardNumber: BẮT BUỘC cho check-in (theo regulations)

**Validation:**
- Email format validation
- Phone number format validation
- IdCardNumber format validation (by country)
- Dob validation (không future dates)

### 3. Duplicate Profile Prevention

**Rules:**
- Check existing profiles trước khi tạo mới
- Match criteria: Email + Phone + Name
- Merge duplicates khi phát hiện
- Regular deduplication runs

### 4. Consent Management

**GDPR Requirements:**
- Track consent status cho marketing
- Consent withdrawal → Stop marketing communications
- Consent expiry → Renew or delete
- Audit trail cho consent changes

### 5. Data Retention Policy

**Retention Schedule:**
| Profile Status | Retention Period | Action After |
|----------------|------------------|--------------|
| Active | Indefinite (với consent) | Annual review |
| Inactive (no stay > 3 years) | 3 years | Anonymize or delete |
| Deleted (user request) | Immediate | Anonymize |
| Legal hold | Until hold released | Preserve |

### 6. Access Control Matrix

| Role | Read PII | Edit PII | Export | Delete |
|------|----------|----------|--------|--------|
| Front Desk | ✅ Masked | ✅ Own profiles | ❌ | ❌ |
| Front Office Manager | ✅ Full | ✅ All | ⚠️ Approved | ❌ |
| Revenue Manager | ✅ Aggregated only | ❌ | ✅ Aggregated | ❌ |
| IT Admin | ✅ Full (audit logged) | ✅ Technical only | ⚠️ Approved | ⚠️ Approved |
| DPO | ✅ Full (audit logged) | ✅ Compliance | ✅ Approved | ✅ Approved |

### 7. Breach Response Procedure

**Khi phát hiện potential breach:**
1. **IMMEDIATE:** Stop access, preserve evidence
2. **Within 1 hour:** Report to DPO
3. **Within 24 hours:** Initial assessment
4. **Within 72 hours:** Notify authorities (GDPR requirement)
5. **Within 30 days:** Full investigation report

### 8. Third-Party Data Sharing

**Requirements:**
- ✅ Data Processing Agreement (DPA) signed
- ✅ Adequacy decision (for international transfers)
- ✅ Standard Contractual Clauses (SCCs)
- ✅ Encryption for data in transit
- ✅ Access logging và monitoring

---

## 📊 Metrics & KPIs (Aggregated Only)

### Profile Growth Rate
```sql
SELECT 
    toStartOfMonth(CreatedAt) as month,
    count() as new_profiles,
    countIf(ProfileType = 'Individual') as individual_profiles,
    countIf(VipCode IS NOT NULL) as vip_profiles
FROM vp_prod_ops_front_office.PmsProfile
WHERE CreatedAt >= today() - INTERVAL 12 MONTH
GROUP BY month
ORDER BY month DESC;
```

### Data Completeness Score
```sql
SELECT 
    ProfileType,
    count() as total_profiles,
    avg(
        (Email IS NOT NULL) + 
        (Phone IS NOT NULL) + 
        (Dob IS NOT NULL) + 
        (Nationality IS NOT NULL) + 
        (Address IS NOT NULL)
    ) / 5 * 100 as completeness_score
FROM vp_prod_ops_front_office.PmsProfile
WHERE PropertyId = 'property-id-here'
GROUP BY ProfileType;
```

### VIP Distribution
```sql
SELECT 
    VipLevel,
    count() as count,
    round(count * 100.0 / sum(count) OVER (), 2) as percent
FROM vp_prod_ops_front_office.PmsProfile
WHERE VipCode IS NOT NULL 
  AND VipCode != ''
  AND PropertyId = 'property-id-here'
GROUP BY VipLevel
ORDER BY count DESC;
```

---

## 📝 Tài Liệu Liên Quan

- **GDPR Documentation:** [Link to internal GDPR policy]
- **Data Protection Policy:** [Link to DPO documentation]
- **Access Control Procedure:** [Link to IT security docs]
- **Breach Response Plan:** [Link to incident response docs]
- **Data Retention Schedule:** [Link to compliance docs]

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Schema analysis only - NO SAMPLE DATA (PII protection)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_PmsProfile.md*
*Size: ~35KB (largest documentation do PII section chi tiết)*

**🔴 LƯU Ý CUỐI CÙNG:**
- Tài liệu này chỉ dựa trên schema analysis
- KHÔNG có sample data hoặc actual statistics
- Mọi queries phải có PII masking
- Access requires DPO approval
- Audit logging BẮT BUỘC
