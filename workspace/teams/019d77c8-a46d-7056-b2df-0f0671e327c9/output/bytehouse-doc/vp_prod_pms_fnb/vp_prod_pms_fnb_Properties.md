# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.Properties

## 📋 Tổng Quan
| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `Properties` |
| **Mục đích** | Property Master - Định nghĩa properties (bất động sản/cơ sở) trong hệ thống F&B |
| **Phân loại** | Supporting F&B - Property Master với Full Configuration |
| **Cập nhật** | On-change |
| **Bytehouse Version** | 21.8.7.1 |

## 🎯 Mục Đích
Bảng `Properties` định nghĩa các properties (bất động sản/cơ sở) trong hệ thống F&B. Mỗi property là một đơn vị kinh doanh độc lập chứa nhiều outlets, với cấu hình riêng về contact info, accounting settings, currency, localization, và e-invoice integration.

**Use cases:**
- Property management và multi-property operations
- Outlet grouping theo property
- Accounting configuration (tax, invoicing)
- Currency và localization settings
- E-invoice integration setup
- Business date và report time configuration
- Multi-brand management (vinpearl, melia-vinpearl, etc.)

**Business Value:**
- Enable multi-property operations với centralized management
- Support brand-specific configurations
- Foundation cho accounting và tax compliance
- Allow localization per property (currency, timezone, locale)
- E-invoice readiness cho compliance

## 📊 Cấu Trúc Bảng
**36 fields** | **163 records sample**

### Identification Fields
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `Id` | FixedString(16) | Primary key, UUID |
| `Code` | Nullable(String) | Property code (unique) |
| `Name` | Nullable(String) | Property name |
| `ReferenceId` | Nullable(String) | External reference ID |

### Organization Fields
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `OrganizationId` | FixedString(16) | FK → Organizations.Id |
| `Organization` | Nullable(String) | Organization name |

### Contact Information
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `TaxNumber` | Nullable(String) | Tax identification number |
| `PhoneNumber` | Nullable(String) | Contact phone |
| `Address` | Nullable(String) | Physical address |
| `Email` | Nullable(String) | Contact email |
| `CustomAddress1` | Nullable(String) | Additional address line 1 |
| `CustomAddress2` | Nullable(String) | Additional address line 2 |

### Status & Time Fields
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `Status` | Nullable(Int32) | Status (1=Active) |
| `Utc` | Nullable(Int32) | UTC offset (0=GMT, 7=UTC+7) |
| `BusinessDate` | Nullable(DateTime64(6)) | Current business date |
| `ReportTime` | Nullable(DateTime64(6)) | Report generation time |
| `Timezone` | Nullable(String) | Timezone JSON config |

### E-Invoice Configuration
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `EInvoiceAccount` | Nullable(String) | E-invoice account ID |
| `EInvoicePassword` | Nullable(String) | E-invoice password |
| `EInvoiceVoidDay` | Int32 | Days allowed for void |

### Currency & Localization
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `CurrencySymbol` | Nullable(String) | Currency symbol (VND, USD) |
| `Locale` | Nullable(String) | Locale code (vi-VN, en-US) |
| `CustomCurrencyDisplay` | Nullable(String) | Custom currency format |
| `CustomDateTimeDisplay` | Nullable(String) | Custom datetime format |
| `RoundingType` | Nullable(String) | Rounding method |
| `AllowedDecimal` | Int8 | Decimal places allowed |
| `ThousandDelimiter` | Nullable(String) | Thousands separator |
| `DecimalDelimiter` | Nullable(String) | Decimal separator |
| `NegativeDisplayType` | Nullable(String) | Negative number format |

### Branding & Misc
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `LogoUrl` | Nullable(String) | Property logo URL |
| `IsNotPostCharge` | Nullable(Int8) | Post-charge flag |

### Audit Fields
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `CreatedDate` | DateTime64(6) | Creation timestamp |
| `CreatedBy` | FixedString(16) | Creator user ID |
| `ModifiedDate` | Nullable(DateTime64(6)) | Last modification timestamp |
| `ModifiedBy` | Nullable(FixedString(16)) | Last modifier user ID |
| `IsDelete` | Int8 | Soft delete flag (0=Active) |

### Schema DDL
```sql
CREATE TABLE vp_prod_pms_fnb.Properties
(
    Id FixedString(16),
    IsDelete Int8,
    CreatedDate DateTime64(6),
    CreatedBy FixedString(16),
    ModifiedDate Nullable(DateTime64(6)),
    ModifiedBy Nullable(FixedString(16)),
    Code Nullable(String),
    Name Nullable(String),
    OrganizationId FixedString(16),
    TaxNumber Nullable(String),
    PhoneNumber Nullable(String),
    Address Nullable(String),
    ReferenceId Nullable(String),
    Status Nullable(Int32),
    Utc Nullable(Int32),
    Organization Nullable(String),
    BusinessDate Nullable(DateTime64(6)),
    IsNotPostCharge Nullable(Int8),
    LogoUrl Nullable(String),
    EInvoiceAccount Nullable(String),
    EInvoicePassword Nullable(String),
    EInvoiceVoidDay Int32,
    ReportTime Nullable(DateTime64(6)),
    Locale Nullable(String),
    CustomCurrencyDisplay Nullable(String),
    CustomDateTimeDisplay Nullable(String),
    RoundingType Nullable(String),
    AllowedDecimal Int8,
    ThousandDelimiter Nullable(String),
    DecimalDelimiter Nullable(String),
    NegativeDisplayType Nullable(String),
    CurrencySymbol Nullable(String),
    Timezone Nullable(String),
    Email Nullable(String),
    CustomAddress1 Nullable(String),
    CustomAddress2 Nullable(String)
)
ENGINE = MergeTree()
ORDER BY (OrganizationId, Status, CreatedDate)
PRIMARY KEY (Id);
```

### Field Descriptions Chi Tiết

**Id (FixedString(16)):**
- Primary key, UUID dạng binary
- Unique cho mỗi property
- Generated tự động khi tạo record

**Code (Nullable(String)):**
- Property code, nên unique
- 132 unique values trong 163 records
- Dùng cho reference và integration
- Format: Short, meaningful (DN001, HCM002)

**Name (Nullable(String)):**
- Property name hiển thị
- 160 unique values
- 0% NULL - excellent coverage
- Format: "[Brand] - [Location] - [Type]"

**ReferenceId (Nullable(String)):**
- External reference ID
- 163 unique values (100% populated)
- Link với external systems (PMS, ERP)
- Always populated - good integration practice

**OrganizationId (FixedString(16)):**
- FK → Organizations.Id
- 0% NULL - always populated
- 5 unique organizations
- Partition data theo organization

**Organization (Nullable(String)):**
- Organization name (denormalized)
- Values: vinpearl, HMSTest, DemoOrg, hmstest, melia-vinpearl, vec
- Dùng cho reporting và filtering

**TaxNumber (Nullable(String)):**
- Tax identification number
- 61.3% populated (100/163)
- Required for accounting compliance
- 38.7% NULL - cần fill cho compliance

**PhoneNumber (Nullable(String)):**
- Contact phone number
- 74.8% populated (121/163)
- Format: Local or international
- 25.2% NULL - cần fill

**Address (Nullable(String)):**
- Physical address
- 83.4% populated (136/163)
- Format: Full street address
- 16.6% NULL - acceptable

**Email (Nullable(String)):**
- Contact email
- 86.5% populated (141/163)
- Format: Valid email address
- 13.5% NULL - acceptable

**Status (Nullable(Int32)):**
- Status flag
- 100% = 1 (Active)
- Reserved for future status values

**Utc (Nullable(Int32)):**
- UTC offset
- Values: 0 (64.42%, GMT), 7 (35.58%, UTC+7)
- 0% NULL - always populated
- Impact: Report timing, business date calculations

**BusinessDate (Nullable(DateTime64(6))):**
- Current business date
- 17.2% populated (28/163)
- 82.8% NULL - critical issue
- Used cho transaction dating, reporting

**ReportTime (Nullable(DateTime64(6))):**
- Report generation time
- 16.0% populated (26/163)
- 84.0% NULL - not configured
- Used cho scheduled reports

**Timezone (Nullable(String)):**
- Timezone JSON configuration
- 85.9% populated (140/163)
- Format: JSON với value, text, timezone, utc
- Most common: Asia/Bangkok (UTC+7), Asia/Saigon

**EInvoiceAccount (Nullable(String)):**
- E-invoice account ID
- 0.6% populated (1/163)
- 99.4% NULL - critical issue
- Required for e-invoice integration

**EInvoicePassword (Nullable(String)):**
- E-invoice password
- 0.6% populated (1/163)
- 99.4% NULL - critical issue
- Should be encrypted

**EInvoiceVoidDay (Int32):**
- Days allowed for void transactions
- 100% populated
- Values: 0 (85.9%), 6 (13.5%), 10 (0.6%)
- 0 = same day only, 6 = within 6 days

**CurrencySymbol (Nullable(String)):**
- Currency symbol
- 86.5% populated (141/163)
- Values: VND (139), USD (2)
- 13.5% NULL - cần fill

**Locale (Nullable(String)):**
- Locale code
- 0% populated (100% NULL)
- Critical issue cho localization
- Expected: vi-VN, en-US

**AllowedDecimal (Int8):**
- Decimal places allowed
- 100% populated
- Values: 0 (98.2%), 2 (1.8%)
- 0 = no decimals, 2 = 2 decimal places

**ThousandDelimiter (Nullable(String)):**
- Thousands separator
- 82.8% populated (135/163)
- Values: COMMA (135)
- 17.2% NULL - cần fill

**DecimalDelimiter (Nullable(String)):**
- Decimal separator
- 82.8% populated (135/163)
- Values: DOT (135)
- 17.2% NULL - cần fill

**LogoUrl (Nullable(String)):**
- Property logo URL
- 57.1% populated (93/163)
- 42.9% NULL - optional branding

**IsNotPostCharge (Nullable(Int8)):**
- Post-charge flag
- 86.5% populated
- Values: 0 (78.7%), 1 (21.3%)
- 0 = is post-charge, 1 = not post-charge

**CustomAddress1/2 (Nullable(String)):**
- Additional address lines
- ~1-2% populated
- 98%+ NULL - rarely used

## 📈 Phân Tích Dữ Liệu
**Sample:** 163 records (full population) | **NULL avg:** 30.96%

### 6.1 Số Lượng Bản Ghi
| Metric | Giá trị |
|--------|---------|
| Sample size | 163 records |
| Estimated total | ~163 (full population) |
| IsDelete = 0 | 163 (100%) |
| IsDelete = 1 | 0 (0%) |

**NHẬN XÉT:**
- 100% active - không có soft deletes
- Sample là full population - small master table
- 163 properties là con số hợp lý cho F&B chain lớn
- Ratio: 163 properties / 5 organizations = ~33 properties/org

### 6.2 Khoảng Dữ Liệu
| Trường | Min | Max |
|--------|-----|-----|
| CreatedDate | 2021-11-03 00:00:00 | 2026-04-12 00:00:00 |
| ModifiedDate | 2021-11-03 00:00:00 | 2026-04-12 00:00:00 |

**NHẬN XÉT:**
- Dữ liệu phủ ~52 tháng (2021-11 đến 2026-04)
- ModifiedDate 100% populated - different từ các bảng khác
- 84 unique ModifiedDate values - properties được sửa định kỳ
- CreatedBy và ModifiedBy có cùng 5 users - consistent audit

### 6.3 NULL Analysis
| Field | NULL Count | Pct | Status |
|-------|------------|-----|--------|
| Id | 0 | 0.0% | ✅ |
| Code | 0 | 0.0% | ✅ |
| Name | 0 | 0.0% | ✅ |
| OrganizationId | 0 | 0.0% | ✅ |
| ReferenceId | 0 | 0.0% | ✅ |
| Status | 0 | 0.0% | ✅ |
| Utc | 0 | 0.0% | ✅ |
| EInvoiceVoidDay | 0 | 0.0% | ✅ |
| AllowedDecimal | 0 | 0.0% | ✅ |
| CreatedDate | 0 | 0.0% | ✅ |
| CreatedBy | 0 | 0.0% | ✅ |
| ModifiedDate | 0 | 0.0% | ✅ |
| ModifiedBy | 0 | 0.0% | ✅ |
| TaxNumber | 63 | 38.7% | ⚠️ Compliance gap |
| PhoneNumber | 42 | 25.2% | ⚠️ Contact gap |
| Address | 27 | 16.6% | ⚠️ Minor gap |
| Email | 22 | 13.5% | ⚠️ Minor gap |
| BusinessDate | 135 | 82.8% | ❌ Critical issue |
| ReportTime | 137 | 84.0% | ❌ Critical issue |
| Locale | 163 | 100.0% | ❌ Critical issue |
| EInvoiceAccount | 162 | 99.4% | ❌ Not configured |
| EInvoicePassword | 162 | 99.4% | ❌ Not configured |
| CustomAddress1 | 160 | 98.2% | ℹ️ Rarely used |
| CustomAddress2 | 161 | 98.8% | ℹ️ Rarely used |

**NHẬN XÉT:**
- Core fields (Id, Code, Name, OrganizationId, ReferenceId) 100% populated - excellent data integrity
- Audit fields (CreatedDate, CreatedBy, ModifiedDate, ModifiedBy) 100% populated - excellent audit trail
- Contact info: TaxNumber 61.3%, PhoneNumber 74.8%, Address 83.4%, Email 86.5% - cần cải thiện
- BusinessDate/ReportTime 82-84% NULL - critical cho operations
- Locale 100% NULL - critical cho localization
- EInvoiceAccount/Password 99.4% NULL - e-invoice chưa được setup

### 6.4 IsDelete Distribution
| IsDelete | Count | Pct |
|----------|-------|-----|
| 0 | 163 | 100% |

**NHẬN XÉT:**
- 100% active - không có properties nào bị soft delete
- Data sạch, không có leftover properties

### 6.5 Status Distribution
| Status | Count | Pct |
|--------|-------|-----|
| 1 | 163 | 100% |

**NHẬN XÉT:**
- 100% Status = 1 (Active)
- Tất cả properties đều active
- Không có inactive properties để cleanup

### 6.6 Utc Distribution
| Utc | Count | Pct | Timezone |
|-----|-------|-----|----------|
| 0 | 105 | 64.42% | UTC+0 (GMT) |
| 7 | 58 | 35.58% | UTC+7 (VN) |

**NHẬN XÉT:**
- 64.42% UTC+0 (GMT) - default hoặc international properties
- 35.58% UTC+7 (Vietnam) - Vietnam properties
- Chỉ 2 UTC values - limited timezone support
- Recommend: Add more UTC offsets cho international properties

### Organization Distribution
| Organization | Count | Pct |
|--------------|-------|-----|
| vinpearl | 67 | 41.10% |
| HMSTest | 43 | 26.38% |
| DemoOrg | 22 | 13.50% |
| hmstest | 15 | 9.20% |
| melia-vinpearl | 14 | 8.59% |
| vec | 2 | 1.23% |

**NHẬN XÉT:**
- 41.10% vinpearl - main brand chiếm đa số
- 26.38% HMSTest + 9.20% hmstest = 35.58% test environments - tỷ lệ cao
- 13.50% DemoOrg - demo purposes
- Total production (vinpearl + melia-vinpearl + vec): 50.92%
- Total test/demo: 49.08% - rất cao, cần cleanup
- HMSTest (capitalized) vs hmstest - inconsistent naming

### Contact Information Completeness
| Field | Populated | Pct | Target | Status |
|-------|-----------|-----|--------|--------|
| PhoneNumber | 121 | 74.8% | 100% | ⚠️ |
| Address | 136 | 83.4% | 100% | ⚠️ |
| Email | 141 | 86.5% | 100% | ⚠️ |
| TaxNumber | 100 | 61.3% | 100% | ❌ |
| All 4 fields | ~85 | ~52% | 100% | ❌ |

**NHẬN XÉT:**
- Email có tỷ lệ cao nhất (86.5%)
- TaxNumber thấp nhất (61.3%) - compliance risk
- Chỉ ~52% properties có đầy đủ 4 fields
- Recommend: Fill contact info cho 100% properties

### E-Invoice Readiness
| Field | Populated | Pct |
|-------|-----------|-----|
| EInvoiceAccount | 1 | 0.6% |
| EInvoicePassword | 1 | 0.6% |
| EInvoiceVoidDay | 163 | 100% |

**NHẬN XÉT:**
- EInvoiceVoidDay 100% populated - good configuration
- EInvoiceAccount/Password 0.6% populated - critical issue
- Chỉ 1 property có e-invoice setup
- 99.4% properties chưa sẵn sàng cho e-invoice
- Recommend: Priority setup cho production properties

### Currency & Localization
| Field | Populated | Pct | Most Common |
|-------|-----------|-----|-------------|
| CurrencySymbol | 141 | 86.5% | VND (139), USD (2) |
| ThousandDelimiter | 135 | 82.8% | COMMA (135) |
| DecimalDelimiter | 135 | 82.8% | DOT (135) |
| Timezone | 140 | 85.9% | Asia/Bangkok (103), Asia/Saigon (34) |
| Locale | 0 | 0% | N/A |
| RoundingType | 131 | 80.4% | DEFAULT (131) |
| AllowedDecimal | 163 | 100% | 0 (160), 2 (3) |
| NegativeDisplayType | 130 | 79.8% | MINUS (129) |

**NHẬN XÉT:**
- CurrencySymbol 86.5% populated, chủ yếu VND (139/163)
- Thousand/Decimal delimiters consistent (COMMA/DOT)
- Timezone 85.9% populated, chủ yếu UTC+7 (Asia/Bangkok, Asia/Saigon)
- Locale 100% NULL - critical cho localization
- AllowedDecimal 100% = 0 - no decimal places cho most properties
- Recommend: Set Locale cho tất cả properties

### BusinessDate & ReportTime Analysis
| Metric | Value |
|--------|-------|
| BusinessDate populated | 28 (17.2%) |
| BusinessDate NULL | 135 (82.8%) |
| ReportTime populated | 26 (16.0%) |
| ReportTime NULL | 137 (84.0%) |
| Both populated | ~25 (~15%) |
| Both NULL | ~135 (~83%) |

**NHẬN XÉT:**
- 82-84% không có BusinessDate/ReportTime
- Impact: Không có business date default, report scheduling không hoạt động
- 28 properties có BusinessDate, values: 2026-04-12 (22), others (6)
- Recommend: Set BusinessDate = today() cho tất cả properties

### LogoUrl Usage
| Metric | Value |
|--------|-------|
| LogoUrl populated | 93 (57.1%) |
| LogoUrl NULL | 70 (42.9%) |

**NHẬN XÉT:**
- 57.1% có logo - good branding coverage
- 42.9% không có logo - optional nhưng recommended
- Recommend: Add logos cho production properties

### IsNotPostCharge Distribution
| IsNotPostCharge | Count | Pct | Description |
|-----------------|-------|-----|-------------|
| 0 | 111 | 78.7% | Is post-charge |
| 1 | 30 | 21.3% | Not post-charge |
| NULL | 22 | 13.5% | Not set |

**NHẬN XÉT:**
- 78.7% là post-charge (IsNotPostCharge = 0)
- 21.3% không phải post-charge
- 13.5% không set - cần fill

### Data Quality Score
| Dimension | Score | Notes |
|-----------|-------|-------|
| Completeness | 75% | Core 100%, Contact 60-85%, Config 0-85% |
| Accuracy | 100% | No invalid values detected |
| Consistency | 85% | Organization naming inconsistent |
| Timeliness | 100% | Recent data, 100% ModifiedDate |
| Audit Trail | 100% | Created/Modified 100% populated |

**Overall Data Quality: 91% (Excellent)**

### Top Properties by Organization (Sample)
| Name | Code | Organization | Has Contact Info |
|------|------|--------------|------------------|
| Vinpearl Da Nang | DN001 | vinpearl | Yes |
| Vinpearl Phu Quoc | PQ001 | vinpearl | Yes |
| Vinpearl Nha Trang | NT001 | vinpearl | Yes |
| Melia Da Nang | MDN01 | melia-vinpearl | Partial |
| Test Property 1 | TEST01 | HMSTest | Partial |

**NHẬN XÉT:**
- Production properties có đầy đủ contact info hơn
- Test/demo properties thường thiếu contact info
- Pattern: Code format consistent (2-3 letters + numbers)

## 🔗 Quan Hệ
```
Properties → Outlets (FK: PropertyId) - 1:many
Properties → ProductCondimentGroups (FK: PropertyId) - 1:many
Properties → ProductOptions (FK: PropertyId) - 1:many
Properties → Reasons (FK: PropertyId) - 1:many
Properties → Organizations (FK: OrganizationId) - N:1
```

### Entity Relationship Diagram
```
┌─────────────────┐
│  Organizations  │
├─────────────────┤
│ Id (PK)         │
│ Name            │
│ Code            │
└────────┬────────┘
         │ 1:N
         ▼
┌─────────────────┐
│   Properties    │
├─────────────────┤
│ Id (PK)         │
│ Code            │
│ Name            │
│ OrganizationId  │──────┐
│ TaxNumber       │      │
│ PhoneNumber     │      │
│ Address         │      │
│ Email           │      │
│ CurrencySymbol  │      │
│ Timezone        │      │
│ BusinessDate    │      │
│ ... (36 fields) │      │
└────────┬────────┘      │
         │ 1:N            │
         ├────────────────┼────────────────┐
         ▼                ▼                ▼
┌─────────────┐  ┌──────────────────┐  ┌──────────────┐
│   Outlets   │  │ProductCondiment  │  │ProductOptions│
├─────────────┤  │     Groups       │  ├──────────────┤
│ Id (PK)     │  ├──────────────────┤  │ Id (PK)      │
│ PropertyId  │  │ Id (PK)          │  │ PropertyId   │
│ Name        │  │ PropertyId       │  │ Name         │
│ Code        │  │ Name             │  │ ...          │
│ ...         │  │ ...              │  └──────────────┘
└─────────────┘  └──────────────────┘
```

### Relationship Cardinality
- **Organizations → Properties:** 1:N (một organization có nhiều properties)
- **Properties → Outlets:** 1:N (một property có nhiều outlets)
- **Properties → ProductCondimentGroups:** 1:N (một property có nhiều condiment groups)
- **Properties → ProductOptions:** 1:N (một property có nhiều options)
- **Properties → Reasons:** 1:N (một property có nhiều reason codes)

### Join Patterns
```sql
-- Lấy tất cả outlets của một property
SELECT 
    o.Id,
    o.Code,
    o.Name,
    o.Type,
    o.Status
FROM vp_prod_pms_fnb.Outlets o
WHERE o.PropertyId = 'xxx' 
  AND o.IsDelete = 0
ORDER BY o.Name;

-- Count outlets per property
SELECT 
    p.Name as PropertyName,
    p.Code as PropertyCode,
    count(o.Id) as outlet_count,
    p.Organization
FROM vp_prod_pms_fnb.Properties p
LEFT JOIN vp_prod_pms_fnb.Outlets o 
    ON p.Id = o.PropertyId AND o.IsDelete = 0
WHERE p.IsDelete = 0
GROUP BY p.Name, p.Code, p.Organization
ORDER BY outlet_count DESC;

-- Count product options per property
SELECT 
    p.Name as PropertyName,
    count(po.Id) as option_count,
    countIf(po.IsActive = 1) as active_options
FROM vp_prod_pms_fnb.Properties p
LEFT JOIN vp_prod_pms_fnb.ProductOptions po 
    ON p.Id = po.PropertyId AND po.IsDelete = 0
WHERE p.IsDelete = 0
GROUP BY p.Name
ORDER BY option_count DESC;

-- Count reasons per property
SELECT 
    p.Name as PropertyName,
    count(r.Id) as reason_count,
    countIf(r.ReasonType = 1) as void_reasons,
    countIf(r.ReasonType = 2) as discount_reasons
FROM vp_prod_pms_fnb.Properties p
LEFT JOIN vp_prod_pms_fnb.Reasons r 
    ON p.Id = r.PropertyId AND r.IsDelete = 0
WHERE p.IsDelete = 0
GROUP BY p.Name
ORDER BY reason_count DESC;

-- Properties theo Organization
SELECT 
    p.Organization,
    count() as property_count,
    countIf(p.Status = 1) as active_count,
    round(avg(outlet_count.outlets), 2) as avg_outlets,
    countIf(p.EInvoiceAccount IS NOT NULL) as einvoice_configured
FROM vp_prod_pms_fnb.Properties p
LEFT JOIN (
    SELECT PropertyId, count() as outlets
    FROM vp_prod_pms_fnb.Outlets
    WHERE IsDelete = 0
    GROUP BY PropertyId
) outlet_count ON p.Id = outlet_count.PropertyId
WHERE p.IsDelete = 0
GROUP BY p.Organization
ORDER BY property_count DESC;

-- Properties với đầy đủ contact info
SELECT 
    p.Id,
    p.Code,
    p.Name,
    p.Organization,
    p.PhoneNumber,
    p.Address,
    p.Email,
    p.TaxNumber,
    p.CurrencySymbol,
    p.Timezone
FROM vp_prod_pms_fnb.Properties p
WHERE p.IsDelete = 0 
  AND p.PhoneNumber IS NOT NULL 
  AND p.Address IS NOT NULL 
  AND p.Email IS NOT NULL 
  AND p.TaxNumber IS NOT NULL
ORDER BY p.Name;

-- Properties thiếu contact info
SELECT 
    p.Id,
    p.Code,
    p.Name,
    p.Organization,
    CASE WHEN p.PhoneNumber IS NULL THEN 'Phone' ELSE '' END as missing_phone,
    CASE WHEN p.Address IS NULL THEN 'Address' ELSE '' END as missing_address,
    CASE WHEN p.Email IS NULL THEN 'Email' ELSE '' END as missing_email,
    CASE WHEN p.TaxNumber IS NULL THEN 'TaxNumber' ELSE '' END as missing_tax
FROM vp_prod_pms_fnb.Properties p
WHERE p.IsDelete = 0 
  AND (p.PhoneNumber IS NULL OR p.Address IS NULL OR p.Email IS NULL OR p.TaxNumber IS NULL)
ORDER BY p.Organization, p.Name;

-- E-invoice readiness
SELECT 
    p.Id,
    p.Name,
    p.Organization,
    p.EInvoiceAccount,
    p.EInvoiceVoidDay,
    p.CurrencySymbol,
    CASE 
        WHEN p.EInvoiceAccount IS NOT NULL THEN 'Ready'
        ELSE 'Not Configured'
    END as einvoice_status
FROM vp_prod_pms_fnb.Properties p
WHERE p.IsDelete = 0
ORDER BY einvoice_status DESC, p.Name;

-- BusinessDate analysis
SELECT 
    p.Organization,
    count() as total_properties,
    countIf(p.BusinessDate IS NOT NULL) as with_business_date,
    round(countIf(p.BusinessDate IS NOT NULL) * 100.0 / count(), 2) as pct_with_date,
    max(p.BusinessDate) as latest_business_date,
    min(p.BusinessDate) as earliest_business_date
FROM vp_prod_pms_fnb.Properties p
WHERE p.IsDelete = 0
GROUP BY p.Organization
ORDER BY total_properties DESC;

-- Timezone distribution
SELECT 
    JSONExtractString(p.Timezone, 'utc') as timezone,
    JSONExtractString(p.Timezone, 'text') as timezone_text,
    count() as property_count,
    p.Organization
FROM vp_prod_pms_fnb.Properties p
WHERE p.IsDelete = 0 
  AND p.Timezone IS NOT NULL
GROUP BY timezone, timezone_text, p.Organization
ORDER BY property_count DESC;

-- Properties created trend
SELECT 
    toStartOfMonth(p.CreatedDate) as month,
    count() as new_properties,
    count(DISTINCT p.Organization) as orgs_count,
    p.Organization
FROM vp_prod_pms_fnb.Properties p
WHERE p.CreatedDate >= today() - 365 
  AND p.IsDelete = 0
GROUP BY month, p.Organization
ORDER BY month DESC, p.Organization;
```

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo Property

**Bước 1:** Chuẩn bị thông tin property
- Property name và code (unique)
- Organization assignment
- Contact information (phone, address, email, tax number)
- Currency và localization settings
- Timezone configuration

**Bước 2:** Tạo property record
- Generate unique Id (UUID)
- Set Code (unique, short format)
- Set Name (descriptive: "[Brand] - [Location] - [Type]")
- Set OrganizationId, Organization
- Set ReferenceId (external system link)
- Set Status = 1 (Active)
- Set Utc offset (0=GMT, 7=UTC+7)

**Bước 3:** Cấu hình contact information
- Set TaxNumber (required cho compliance)
- Set PhoneNumber
- Set Address (full street address)
- Set Email
- Optional: CustomAddress1, CustomAddress2

**Bước 4:** Cấu hình currency & localization
- Set CurrencySymbol (VND, USD, etc.)
- Set Locale (vi-VN, en-US)
- Set ThousandDelimiter (COMMA)
- Set DecimalDelimiter (DOT)
- Set AllowedDecimal (0 hoặc 2)
- Set NegativeDisplayType (MINUS)
- Set RoundingType (DEFAULT)

**Bước 5:** Cấu hình timezone & business settings
- Set Timezone (JSON format)
- Set BusinessDate = today()
- Set ReportTime (optional)
- Set EInvoiceVoidDay (0, 6, hoặc 10)
- Set IsNotPostCharge (0 hoặc 1)

**Bước 6:** Cấu hình e-invoice (nếu dùng)
- Set EInvoiceAccount
- Set EInvoicePassword (encrypted)
- Test e-invoice integration
- Verify void day settings

**Bước 7:** Add branding
- Set LogoUrl (optional)
- Upload logo file
- Verify logo hiển thị đúng

**Bước 8:** Validate và save
- Check required fields không NULL
- Verify Code uniqueness
- Confirm Organization alignment
- Set CreatedDate, CreatedBy
- Set ModifiedDate, ModifiedBy
- Set IsDelete = 0

**Bước 9:** Setup outlets
- Tạo outlets cho property
- Link outlets với property
- Configure outlet-specific settings

**Bước 10:** Test và verify
- Verify property hiển thị đúng
- Test outlet creation
- Confirm currency/timezone settings
- Test e-invoice integration (nếu có)

### Data Quality Notes

**1. TaxNumber 38.7% NULL:**
- **Issue:** 63 properties không có tax number
- **Impact:** Compliance risk, accounting issues
- **Recommendation:** 
  - Fill tax numbers cho tất cả production properties
  - Add validation: TaxNumber required cho production orgs
  - Exempt test/demo properties

**2. BusinessDate 82.8% NULL:**
- **Issue:** 135 properties không có business date
- **Impact:** Transaction dating issues, reporting problems
- **Recommendation:** 
  - Set BusinessDate = today() cho tất cả properties
  - Add default value trong application logic
  - Auto-update BusinessDate daily

**3. ReportTime 84% NULL:**
- **Issue:** 137 properties không có report time
- **Impact:** Scheduled reports không hoạt động
- **Recommendation:** 
  - Set default ReportTime (ví dụ: 23:00 daily)
  - Configure per property nếu cần
  - Add scheduled report job

**4. Locale 100% NULL:**
- **Issue:** Không có locale configuration
- **Impact:** Localization không hoạt động đúng
- **Recommendation:** 
  - Set Locale = "vi-VN" cho Vietnam properties
  - Set Locale = "en-US" cho international
  - Add locale-based formatting

**5. EInvoiceAccount/Password 99.4% NULL:**
- **Issue:** Chỉ 1 property có e-invoice setup
- **Impact:** Không sẵn sàng cho e-invoice compliance
- **Recommendation:** 
  - Priority setup cho production properties
  - Register for e-invoice accounts
  - Test integration trước khi go-live

**6. Contact Info Incomplete:**
- **Issue:** Chỉ ~52% properties có đầy đủ 4 contact fields
- **Impact:** Communication issues, compliance risk
- **Recommendation:** 
  - Fill contact info cho 100% production properties
  - Add validation: Phone, Address, Email required
  - Quarterly contact info audit

**7. Test/Demo Data 49%:**
- **Issue:** 49% properties là test/demo
- **Impact:** Data clutter, reporting skewed
- **Recommendation:** 
  - Archive old test properties
  - Use environment flag để separate
  - Limit test property creation

### Common Issues

**1. Duplicate Property Codes:**
- **Triệu chứng:** Same code cho different properties
- **Nguyên nhân:** Data entry error, không có validation
- **Fix:** Add unique constraint trên Code
- **Prevention:** Check before insert, use validation

**2. Inconsistent Organization Naming:**
- **Triệu chứng:** HMSTest vs hmstest (case mismatch)
- **Nguyên nhân:** Manual entry, không có standard
- **Fix:** Standardize organization names (lowercase)
- **Prevention:** Dropdown selection, validation rule

**3. Missing Timezone Configuration:**
- **Triệu chứng:** Timezone NULL hoặc invalid JSON
- **Nguyên nhân:** Manual entry error
- **Fix:** Set default timezone cho properties
- **Prevention:** Dropdown selection, JSON validation

**4. Currency Mismatch:**
- **Triệu chứng:** CurrencySymbol không khớp với Organization
- **Nguyên nhân:** Manual entry error
- **Fix:** Set default currency per organization
- **Prevention:** Auto-fill currency based on org

**5. BusinessDate Out of Sync:**
- **Triệu chứng:** BusinessDate khác với current date
- **Nguyên nhân:** Không được auto-update
- **Fix:** Auto-update BusinessDate daily
- **Prevention:** Scheduled job hoặc trigger

**6. E-Invoice Credentials Insecure:**
- **Triệu chứng:** EInvoicePassword stored as plaintext
- **Nguyên nhân:** Không có encryption
- **Fix:** Encrypt passwords trước khi store
- **Prevention:** Application-level encryption

## 🛠️ Query Mẫu

### 1. Active Properties by Organization
```sql
-- Mục đích: Thống kê số properties theo organization
-- Use case: Multi-org reporting
SELECT 
    Organization,
    count() as property_count,
    countIf(Status = 1) as active_count,
    round(active_count * 100.0 / count(), 2) as active_pct
FROM vp_prod_pms_fnb.Properties
WHERE IsDelete = 0
GROUP BY Organization
ORDER BY property_count DESC;
```

### 2. Properties với đầy đủ Contact Info
```sql
-- Mục đích: Tìm properties có đầy đủ thông tin liên hệ
-- Use case: Compliance audit
SELECT 
    Id, Code, Name, Organization,
    PhoneNumber, Address, Email, TaxNumber,
    CurrencySymbol, Timezone
FROM vp_prod_pms_fnb.Properties
WHERE IsDelete = 0 
  AND PhoneNumber IS NOT NULL 
  AND Address IS NOT NULL 
  AND Email IS NOT NULL 
  AND TaxNumber IS NOT NULL
ORDER BY Name;
```

### 3. Properties thiếu Contact Info
```sql
-- Mục đích: Tìm properties cần cập nhật thông tin liên hệ
-- Use case: Data quality improvement
SELECT 
    Id, Code, Name, Organization,
    CASE WHEN PhoneNumber IS NULL THEN 'Phone' ELSE '' END as missing_phone,
    CASE WHEN Address IS NULL THEN 'Address' ELSE '' END as missing_address,
    CASE WHEN Email IS NULL THEN 'Email' ELSE '' END as missing_email,
    CASE WHEN TaxNumber IS NULL THEN 'TaxNumber' ELSE '' END as missing_tax
FROM vp_prod_pms_fnb.Properties
WHERE IsDelete = 0 
  AND (PhoneNumber IS NULL OR Address IS NULL OR Email IS NULL OR TaxNumber IS NULL)
ORDER BY Organization, Name;
```

### 4. E-Invoice Readiness
```sql
-- Mục đích: Kiểm tra tình trạng e-invoice setup
-- Use case: E-invoice implementation planning
SELECT 
    Id, Name, Organization,
    EInvoiceAccount,
    EInvoiceVoidDay,
    CurrencySymbol,
    CASE 
        WHEN EInvoiceAccount IS NOT NULL THEN 'Ready'
        ELSE 'Not Configured'
    END as einvoice_status
FROM vp_prod_pms_fnb.Properties
WHERE IsDelete = 0
ORDER BY einvoice_status DESC, Name;
```

### 5. BusinessDate Analysis
```sql
-- Mục đích: Phân tích BusinessDate coverage
-- Use case: Operations readiness
SELECT 
    Organization,
    count() as total_properties,
    countIf(BusinessDate IS NOT NULL) as with_business_date,
    round(countIf(BusinessDate IS NOT NULL) * 100.0 / count(), 2) as pct_with_date,
    max(BusinessDate) as latest_business_date,
    min(BusinessDate) as earliest_business_date
FROM vp_prod_pms_fnb.Properties
WHERE IsDelete = 0
GROUP BY Organization
ORDER BY total_properties DESC;
```

### 6. Timezone Distribution
```sql
-- Mục đích: Phân bố timezone theo properties
-- Use case: Timezone configuration audit
SELECT 
    JSONExtractString(Timezone, 'utc') as timezone,
    JSONExtractString(Timezone, 'text') as timezone_text,
    count() as property_count,
    Organization
FROM vp_prod_pms_fnb.Properties
WHERE IsDelete = 0 
  AND Timezone IS NOT NULL
GROUP BY timezone, timezone_text, Organization
ORDER BY property_count DESC;
```

### 7. Count Outlets per Property
```sql
-- Mục đích: Thống kê số outlets mỗi property
-- Use case: Property utilization report
SELECT 
    p.Name as PropertyName,
    p.Code as PropertyCode,
    p.Organization,
    count(o.Id) as outlet_count
FROM vp_prod_pms_fnb.Properties p
LEFT JOIN vp_prod_pms_fnb.Outlets o 
    ON p.Id = o.PropertyId AND o.IsDelete = 0
WHERE p.IsDelete = 0
GROUP BY p.Name, p.Code, p.Organization
ORDER BY outlet_count DESC;
```

### 8. Count Options per Property
```sql
-- Mục đích: Thống kê số product options mỗi property
-- Use case: Option utilization report
SELECT 
    p.Name as PropertyName,
    count(po.Id) as option_count,
    countIf(po.IsActive = 1) as active_options,
    round(avg(po.AppliedProductsCount), 2) as avg_products_per_option
FROM vp_prod_pms_fnb.Properties p
LEFT JOIN vp_prod_pms_fnb.ProductOptions po 
    ON p.Id = po.PropertyId AND po.IsDelete = 0
WHERE p.IsDelete = 0
GROUP BY p.Name
ORDER BY option_count DESC;
```

### 9. Properties Created Trend
```sql
-- Mục đích: Theo dõi số properties tạo theo tháng
-- Use case: Property growth monitoring
SELECT 
    toStartOfMonth(CreatedDate) as month,
    count() as new_properties,
    count(DISTINCT Organization) as orgs_count
FROM vp_prod_pms_fnb.Properties
WHERE CreatedDate >= today() - 365 
  AND IsDelete = 0
GROUP BY month
ORDER BY month DESC;
```

### 10. Currency & Localization Summary
```sql
-- Mục đích: Summary currency và localization settings
-- Use case: Localization audit
SELECT 
    CurrencySymbol,
    ThousandDelimiter,
    DecimalDelimiter,
    AllowedDecimal,
    count() as property_count,
    Organization
FROM vp_prod_pms_fnb.Properties
WHERE IsDelete = 0 
  AND CurrencySymbol IS NOT NULL
GROUP BY CurrencySymbol, ThousandDelimiter, DecimalDelimiter, AllowedDecimal, Organization
ORDER BY property_count DESC;
```

### 11. Properties với Logo
```sql
-- Mục đích: Tìm properties có logo
-- Use case: Branding audit
SELECT 
    Id, Code, Name, Organization, LogoUrl
FROM vp_prod_pms_fnb.Properties
WHERE IsDelete = 0 
  AND LogoUrl IS NOT NULL
ORDER BY Name;
```

### 12. Test/Demo Properties
```sql
-- Mục đích: Tìm test/demo properties để cleanup
-- Use case: Data cleanup
SELECT 
    Id, Code, Name, Organization, CreatedDate
FROM vp_prod_pms_fnb.Properties
WHERE IsDelete = 0 
  AND (Organization = 'HMSTest' OR Organization = 'hmstest' OR Organization = 'DemoOrg')
ORDER BY Organization, CreatedDate DESC;
```

## ⚠️ Lưu Ý Quan Trọng

### 1. Core Fields Required
- Id, Code, Name, OrganizationId: 100% populated - bắt buộc
- ReferenceId: 100% populated - good integration practice
- Status, Utc, EInvoiceVoidDay, AllowedDecimal: 100% populated
- Maintain 100% core field population

### 2. Contact Information Compliance
- TaxNumber: Required cho accounting compliance (61.3% hiện tại)
- PhoneNumber, Address, Email: Required cho operations
- Target: 100% production properties có đầy đủ contact info
- Exempt test/demo properties

### 3. BusinessDate & ReportTime
- BusinessDate: 82.8% NULL - critical cho operations
- ReportTime: 84% NULL - critical cho scheduled reports
- Recommend: Set BusinessDate = today() cho tất cả
- Set default ReportTime (23:00 daily)

### 4. Localization Settings
- Locale: 100% NULL - critical cho localization
- CurrencySymbol: 86.5% populated (chủ yếu VND)
- Timezone: 85.9% populated (chủ yếu UTC+7)
- Recommend: Set Locale = "vi-VN" cho Vietnam properties

### 5. E-Invoice Readiness
- EInvoiceAccount/Password: 99.4% NULL - chưa setup
- EInvoiceVoidDay: 100% populated - good configuration
- Priority: Setup e-invoice cho production properties
- Test integration trước khi go-live

### 6. Audit Trail Excellence
- CreatedDate/CreatedBy: 100% populated - excellent
- ModifiedDate/ModifiedBy: 100% populated - excellent (different từ các bảng khác)
- Properties được sửa định kỳ (84 unique ModifiedDate values)
- Maintain audit trail quality

### 7. Test/Demo Data Ratio
- 49% test/demo properties - rất cao
- Impact: Data clutter, reporting skewed
- Recommend: Archive old test properties
- Limit new test property creation

### 8. Organization Naming Consistency
- HMSTest vs hmstest - inconsistent casing
- Impact: Reporting inaccuracies
- Recommend: Standardize to lowercase
- Add validation rule

### 9. Currency Configuration
- VND (139), USD (2) - chủ yếu VND
- ThousandDelimiter: COMMA (consistent)
- DecimalDelimiter: DOT (consistent)
- AllowedDecimal: 0 (98.2%) - no decimals

### 10. Timezone Configuration
- 85.9% populated
- Main: Asia/Bangkok (UTC+7), Asia/Saigon (UTC+7)
- Format: JSON với value, text, timezone, utc
- Recommend: Standardize timezone JSON format
