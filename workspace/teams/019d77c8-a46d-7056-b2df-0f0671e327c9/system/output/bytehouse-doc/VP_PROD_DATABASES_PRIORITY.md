# Danh sách Databases vp_prod_ - Thứ tự ưu tiên Documentation

## 📊 Tổng quan

**Tổng số databases:** 19  
**Tổng số tables:** ~193  
**Đã hoàn thành:** 4 databases (42 tables)  
**Còn lại:** 15 databases (~151 tables)

---

## ✅ Đã hoàn thành

| # | Database | Tables | Status | Documentation |
|---|----------|--------|--------|---------------|
| 1 | vp_prod_ops_front_office | 25 | ✅ Complete | 365KB |
| 2 | vp_prod_ops_accounts_receivable | 5 | ✅ Complete | 66KB |
| 3 | vp_prod_aux_task_laundry | 7 | ✅ Complete | (đã làm) |
| 4 | vp_prod_aux_transportation | 5 | ✅ Complete | (đã làm) |

---

## 📋 Thứ tự ưu tiên còn lại

### Priority 1: Core Operations (quan trọng nhất)

| # | Database | Tables | Lý do ưu tiên |
|---|----------|--------|---------------|
| 5 | **vp_prod_pms_rate** | 43 | ⭐ LARGEST - Rate management, pricing core |
| 6 | **vp_prod_pms_fnb** | 30 | ⭐ F&B operations, revenue significant |
| 7 | **vp_prod_ops_transaction_account** | 19 | ⭐ Financial transactions core |
| 8 | **vp_prod_pms_property** | 17 | ⭐ Property master data |

### Priority 2: Important Operations

| # | Database | Tables | Lý do |
|---|----------|--------|-------|
| 9 | **vp_prod_ops_inventory** | 11 | Inventory management |
| 10 | **vp_prod_res_booking** | 9 | Reservation/booking system |
| 11 | **vp_prod_pms_house_keeping** | 7 | Housekeeping operations |
| 12 | **vp_prod_ops_activity_log** | 5 | Audit trail, logging |

### Priority 3: Support/Secondary

| # | Database | Tables | Lý do |
|---|----------|--------|-------|
| 13 | **vp_prod_aux_task_management** | 2 | Task management辅助 |
| 14 | **vp_prod_cts_customer** | 2 | Customer data (may link to front_office) |
| 15 | **vp_prod_ops_end_of_day** | 2 | EOD processing |
| 16 | **vp_prod_ops_pms_profile** | 2 | Profile master (may duplicate with front_office) |
| 17 | **vp_prod_pms_room_management** | 3 | Room management |
| 18 | **vp_prod_ptn_ta** | 3 | Travel agency integration |
| 19 | **vp_prod_ops_pms_vinid** | 1 | VinID integration (small) |

---

## 🎯 Đề xuất thứ tự thực hiện

### Phase 1: Core PMS (Priority 1)
1. **vp_prod_pms_rate** (43 tables) - Largest, complex pricing
2. **vp_prod_pms_fnb** (30 tables) - F&B revenue
3. **vp_prod_ops_transaction_account** (19 tables) - Financial core
4. **vp_prod_pms_property** (17 tables) - Property master

### Phase 2: Operations (Priority 2)
5. **vp_prod_ops_inventory** (11 tables)
6. **vp_prod_res_booking** (9 tables)
7. **vp_prod_pms_house_keeping** (7 tables)
8. **vp_prod_ops_activity_log** (5 tables)

### Phase 3: Support (Priority 3)
9-15. Các databases nhỏ (1-3 tables mỗi cái)

---

## 📈 Thống kê chi tiết

### Theo category

| Category | Databases | Tables | % Total |
|----------|-----------|--------|---------|
| **ops** (Operations) | 8 | 76 | 39.4% |
| **pms** (PMS Core) | 5 | 100 | 51.8% |
| **aux** (Auxiliary) | 3 | 14 | 7.3% |
| **cts** (Customer) | 1 | 2 | 1.0% |
| **ptn** (Partner) | 1 | 3 | 1.6% |
| **res** (Reservation) | 1 | 9 | 4.7% |

### Theo size

| Size | Databases | Count |
|------|-----------|-------|
| Large (30+ tables) | pms_rate, pms_fnb | 2 |
| Medium (10-29 tables) | transaction_account, property, inventory, res_booking | 4 |
| Small (5-9 tables) | activity_log, house_keeping, booking | 3 |
| Tiny (1-4 tables) | 6 databases | 6 |

---

## 🔜 Database tiếp theo

**Đề xuất:** `vp_prod_pms_rate` (43 tables)

**Lý do:**
- ✅ Largest database (43 tables)
- ✅ Core pricing/rate management
- ✅ Complex data structure
- ✅ High business impact

**Estimated time:** ~4-6 giờ cho toàn bộ database

---

## 📝 Ghi chú

- **front_office** và **accounts_receivable** đã được document chi tiết
- **aux_task_laundry** và **aux_transportation** đã hoàn thành
- Các databases **ops_*** thường chứa transactional data
- Các databases **pms_*** thường chứa master/config data
- **activity_log** có thể cần special handling (log data, high volume)

---

**Generated:** 2026-04-11  
**Total Databases:** 19  
**Completed:** 4  
**Remaining:** 15
