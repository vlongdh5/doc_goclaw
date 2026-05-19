# All Tables Summary: vp_prod_ops_activity_log

## 📊 Database Overview

| Attribute | Value |
|-----------|-------|
| **Database** | `vp_prod_ops_activity_log` |
| **Domain** | Operations - Activity Logging |
| **Total Tables** | 3 |
| **Total Relationships** | 3 |
| **Data Quality** | **EXCELLENT** ✅ |
| **Validation Rate** | 100% |

---

## 🗂️ Tables Summary

### 1. ActivityLog

| Attribute | Value |
|-----------|-------|
| **Purpose** | Lưu trữ logs hoạt động hệ thống |
| **Sample Records** | 10,001 (estimated ~10M total) |
| **Columns** | 20 |
| **Primary Key** | `id` (FixedString(16)) |
| **Foreign Keys** | `activity_type_id`, `activity_group_id` |
| **Data Quality** | Excellent - 0% NULL FKs |

**Key Columns:**
- `id`: Binary UUID
- `execution_time`: Unix timestamp (ms)
- `description`: JSON activity details
- `activity_group_id`: FK → ActivityGroup
- `activity_type_id`: FK → ActivityType
- `created_at`, `modified_at`: Audit timestamps
- `property_id`, `organization_id`: Multi-tenant

**Top Activity Groups:**
| Group | % | Description |
|-------|---|-------------|
| Billing | 41.4% | Giao dịch thanh toán |
| Reservation | 38.6% | Đặt phòng, sửa đổi |
| Profile | 7.2% | Cập nhật thông tin khách |
| PCM | 4.9% | Complaint management |

---

### 2. ActivityType

| Attribute | Value |
|-----------|-------|
| **Purpose** | Danh mục các loại activity |
| **Total Records** | 410 |
| **Columns** | 4 |
| **Primary Key** | `id` (Int) |
| **Foreign Keys** | `activity_group_id` |
| **Data Quality** | Excellent - 100% valid FKs |

**Key Columns:**
- `id`: Sequential integer
- `code`: Short code (e.g., "Cancel", "Check_In")
- `name`: Display name
- `activity_group_id`: FK → ActivityGroup

**Top Activity Types:**
| Type ID | % | Description |
|---------|---|-------------|
| 130 | 31.7% | Posting transaction |
| 419 | 5.1% | Unknown |
| 168 | 4.4% | Reservation update |
| 198 | 3.6% | Unknown |
| 113 | 3.6% | Profile update |

---

### 3. ActivityGroup

| Attribute | Value |
|-----------|-------|
| **Purpose** | Nhóm activity theo chức năng |
| **Total Records** | 33 |
| **Columns** | 4 |
| **Primary Key** | `id` (Int) |
| **Foreign Keys** | None |
| **Data Quality** | Excellent - Reference table |

**Key Columns:**
- `id`: Sequential integer
- `code`: Short code (e.g., "Reservation", "Profile")
- `name`: Display name
- `category`: PMS, RATE, MICE, CiPOS, etc.

**Activity Groups by Category:**
| Category | Groups | Description |
|----------|--------|-------------|
| PMS | 22 | Property Management |
| RATE | 7 | Rate Management |
| MICE | 1 | Meetings/Events |
| CiPOS | 1 | Point of Sale |
| LOYALTY | 1 | Loyalty Program |
| PAYMENT_CARD | 1 | Payment Cards |

---

## 🔗 Relationships Summary

| # | Source | Target | Type | Status |
|---|--------|--------|------|--------|
| 1 | ActivityLog.activity_type_id | ActivityType.id | many-to-one | ✅ VALID |
| 2 | ActivityLog.activity_group_id | ActivityGroup.id | many-to-one | ✅ VALID |
| 3 | ActivityType.activity_group_id | ActivityGroup.id | many-to-one | ✅ VALID |

**Validation Metrics:**

| Relationship | Total | Valid | NULLs | Orphans | Rate |
|--------------|-------|-------|-------|---------|------|
| ActivityLog → ActivityType | 10,001 | 10,000 | 0 | 0 | 100% |
| ActivityLog → ActivityGroup | 10,001 | 10,000 | 0 | 0 | 100% |
| ActivityType → ActivityGroup | 410 | 410 | 0 | 0 | 100% |

---

## 📈 Data Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   ActivityLog (~10M)                     │
│  id | execution_time | description | activity_type_id   │
│       | activity_group_id | property_id | created_at    │
└─────────────────────────────────────────────────────────┘
                            │
              ┌─────────────┴─────────────┐
              │                           │
              ▼                           ▼
┌──────────────────────┐      ┌──────────────────────┐
│    ActivityType      │      │    ActivityGroup     │
│    (410 records)     │      │     (33 records)     │
│                      │      │                      │
│  id | code | name    │      │  id | code | name    │
│  activity_group_id ──┴─────▶│  category            │
└──────────────────────┘      └──────────────────────┘
```

---

## 💡 Business Capabilities

### What This Database Provides:

1. **Complete Audit Trail**: Track all system activities
2. **User Action Tracking**: Who did what, when, where
3. **Multi-Property Support**: Logs across all properties
4. **Activity Classification**: 410 types, 33 groups
5. **Multi-Category**: PMS, RATE, MICE, CiPOS, LOYALTY

### Use Cases:

- **Audit & Compliance**: Track all system changes
- **Troubleshooting**: Debug user issues
- **Performance Analysis**: Identify high-activity periods
- **User Behavior**: Understand usage patterns
- **Security**: Detect suspicious activities

---

## ⚠️ Data Quality Notes

### Strengths:
- ✅ 100% referential integrity
- ✅ Zero orphan records
- ✅ Zero NULL foreign keys
- ✅ Consistent naming conventions
- ✅ Complete audit trail

### Considerations:
- ~30% NULL in user name fields (expected for system activities)
- ~40% NULL in confirmation_no/room_number (not all activities have booking context)
- Binary UUID format for `id` (requires conversion for readability)

---

## 📁 Deliverables

| File | Description |
|------|-------------|
| `DEEP_RELATIONSHIP_ANALYSIS.md` | Relationship validation report |
| `COLUMN_PATTERN_ANALYSIS.md` | Column pattern analysis |
| `ALL_TABLES_SUMMARY.md` | This file - tables overview |
| `RELATIONSHIP_MATRIX.csv` | Relationships summary matrix |
| `validation_result_detailed/*.csv` | Detailed validation metrics |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-19*  
*Data source: Bytehouse - vp_prod_ops_activity_log*
