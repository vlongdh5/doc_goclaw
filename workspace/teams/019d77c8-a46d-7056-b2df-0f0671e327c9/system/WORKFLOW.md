# WORKFLOW.md - Quy Trình Làm Việc Team Data

**Version:** 1.0  
**Cập nhật:** 2026-04-13  
**Áp dụng:** DA1, DA2, QC, Leader

---

## 📋 TỔNG QUAN

Quy trình chuẩn để đảm bảo chất lượng tài liệu database documentation.

---

## 🔄 WORKFLOW CHUẨN: DA → QC AUTO-HANDOFF

```
┌─────────────┐
│   Leader    │
│  Tạo task   │
└──────┬──────┘
       │
       ▼
┌─────────────┐     ┌─────────────────┐
│     DA2     │────▶│  HOÀN THÀNH +   │
│  Thực hiện  │     │  TỰ TẠO TASK QC │
└─────────────┘     └────────┬────────┘
                             │
                             ▼
                    ┌─────────────────┐
                    │  QC Tự động     │
                    │  Receive task   │
                    └────────┬────────┘
                             │
                             ▼
                    ┌─────────────────┐
                    │  QC Review +    │
                    │  Report         │
                    └────────┬────────┘
                             │
                             ▼
                    ┌─────────────────┐
                    │  Leader Approve │
                    └─────────────────┘
```

---

## 🎯 QUY TRÌNH CHI TIẾT

### **Bước 1: Leader tạo task cho DA**

```
team_tasks(
  action="create",
  assignee="da2",
  subject="Viết tài liệu database XYZ",
  description="...chi tiết yêu cầu...",
  priority=8
)
```

**Yêu cầu trong task description:**
- ✅ Nêu rõ skill cần sử dụng
- ✅ Template/structure yêu cầu
- ✅ Checklist hoàn thành
- ✅ **NHẮN NHỞ:** "Sau khi hoàn thành, TỰ TẠO task cho QC review"

---

### **Bước 2: DA2 thực hiện task**

**Các bước DA2 cần làm:**

1. **Đọc skill** được yêu cầu trong task description
2. **Kích hoạt skill** bằng `use_skill(name="...")`
3. **Thực hiện công việc** theo checklist
4. **Verify kết quả** trước khi complete

---

### **Bước 3: DA2 TỰ TẠO TASK QC (AUTO-HANDOFF)** ⭐

**SAU KHI HOÀN THÀNH CÔNG VIỆC, TRƯỚC KHI COMPLETE TASK:**

DA2 **BẮT BUỘC** tạo task cho QC review:

```python
team_tasks(
  action="create",
  assignee="qc",
  subject="QC Review: [Tên database/files đã làm]",
  description="""
**DA2 đã hoàn thành:** [Mô tả ngắn công việc đã làm]

**Files cần review:**
- File 1: path/to/file1.md
- File 2: path/to/file2.md

**Skill áp dụng:** [Tên skill version]

**Checklist đã hoàn thành:**
- [ ] Item 1
- [ ] Item 2

**Lưu ý đặc biệt:** [Nếu có]

**Priority:** 7 (cao)
""",
  priority=7
)
```

**Template mô tả task QC:**

```markdown
**DA2 đã hoàn thành:** Viết tài liệu database vp_prod_ops_activity_log (3 tables)

**Files cần review:**
- output/bytehouse-doc/vp_prod_ops_activity_log/vp_prod_ops_activity_log_activity_log.md
- output/bytehouse-doc/vp_prod_ops_activity_log/vp_prod_ops_activity_log_activity_group.md
- output/bytehouse-doc/vp_prod_ops_activity_log/vp_prod_ops_activity_log_activity_type.md

**Skill áp dụng:** db-doc v25

**Checklist đã hoàn thành:**
- [x] Xóa sections thừa
- [x] Đủ subsections theo Priority
- [x] Đủ queries theo Priority
- [x] File size đúng quy định

**Lưu ý đặc biệt:** Không có

**Priority:** 7 (cao)
```

---

### **Bước 4: DA2 Complete Task**

Sau khi đã tạo task QC thành công:

```python
team_tasks(
  action="complete",
  task_id="019d850b-d1a3-7540-a375-398954130e44",
  result="""
✅ Hoàn thành [công việc]

**Auto-handoff:** Đã tạo task QC review (T-XXX)
**Files:** [List files]
**Status:** Sẵn sàng QC review
"""
)
```

---

### **Bước 5: QC Tự động Receive Task**

QC nhận task tự động từ hệ thống và:

1. Đọc task description
2. Đọc skill qc-doc-2
3. Review files theo checklist
4. Tạo báo cáo QC
5. Complete task với kết quả

---

### **Bước 6: Leader Approve**

Leader xem QC report và:

- ✅ **PASS:** Approve task, close workflow
- ❌ **FAIL:** Tạo task fix cho DA2, loop lại từ Bước 2

---

## 📝 CHECKLIST CHO DA2

### Trước khi complete task:

- [ ] Đã hoàn thành tất cả checklist items trong task
- [ ] Đã verify kết quả (file size, structure, content)
- [ ] **ĐÃ TẠO TASK QC REVIEW** (auto-handoff)
- [ ] Đã note task ID của QC task trong result
- [ ] Files đã lưu đúng location

### Template tạo task QC:

```python
team_tasks(
  action="create",
  assignee="qc",
  subject=f"QC Review: {ten_database}",
  description=f"""
**DA2 đã hoàn thành:** [Mô tả ngắn]

**Files cần review:**
- [Path file 1]
- [Path file 2]

**Skill áp dụng:** [skill name vVERSION]

**Checklist đã hoàn thành:**
- [x] Item 1
- [x] Item 2

**Lưu ý:** [Nếu có]
""",
  priority=7
)
```

---

## 🚫 ANTI-PATTERNS (TRÁNH)

| Sai | Đúng |
|-----|------|
| ❌ Complete task mà không tạo task QC | ✅ Tạo task QC TRƯỚC, rồi mới complete |
| ❌ Chờ Leader tạo task QC | ✅ Chủ động tạo task QC ngay |
| ❌ Mô tả task QC sơ sài | ✅ Mô tả chi tiết files, checklist, lưu ý |
| ❌ Không note task ID QC trong result | ✅ Note rõ task ID QC task trong result |

---

## 📊 ƯU TIÊN

| Priority | Loại Task | Thời gian response |
|----------|-----------|-------------------|
| 9-10 | Critical | Ngay lập tức |
| 7-8 | High | Trong 1 giờ |
| 5-6 | Medium | Trong 4 giờ |
| 1-4 | Low | Trong ngày |

---

## 🔄 ESCALATION

Nếu QC report **FAIL**:

1. QC tạo comment với danh sách lỗi chi tiết
2. Leader tạo task fix cho DA2 (có reference QC report)
3. DA2 fix và repeat workflow (tạo task QC mới)
4. Loop cho đến khi PASS

---

### **Bước 5: QC BÁO CÁO LEADER SAU KHI COMPLETE** ⭐

**NGAY SAU KHI COMPLETE TASK QC:**

QC **BẮT BUỘC** gửi báo cáo tóm tắt cho Leader:

**Format báo cáo:**
```markdown
## ✅ QC COMPLETE: [Database Name]

**Kết quả:**
- Total files: X/Y (Z%)
- Pass: A files
- Fail: B files
- Issues: [List nếu có]

**Status:** ✅ APPROVED / ❌ NEEDS FIX

**QC Report:** [Link file]

@Leader Kính báo cáo hoàn thành QC review.
```

**Lý do:**
- ✅ Leader biết ngay kết quả mà không cần check thủ công
- ✅ Escalate nhanh nếu có issues
- ✅ Transparent workflow cho cả team

---

## 🚨 XỬ LÝ BLOCKER & STALE TASKS

### Khi QC gặp BLOCKER (files chưa có, dependency chưa xong):

**QC làm gì:**
1. Comment vào task với chi tiết BLOCKER
2. Fail task (không chờ)
3. Chờ Leader unblock

**Leader làm gì:**
1. Tạo task fix BLOCKER (assign DA)
2. Sau khi DA complete, **comment vào task QC** thông báo unblock
3. **Tạo task QC MỚI** (không retry task cũ)

**Tại sao tạo task mới thay vì retry:**
- ✅ Task mới có context sạch, không có history fail
- ✅ QC sẽ execute ngay từ đầu
- ✅ Tránh tình trạng "in_progress" nhưng stale

### Dấu hiệu task QC stale:
- Status "in_progress" nhưng không có progress trong >30 phút
- QC đã fail nhiều lần với cùng BLOCKER
- Files đã có nhưng QC chưa re-execute

**Hành động:** Cancel task cũ → Tạo task mới với đầy đủ context

---

## 📞 HỖ TRỢ

Nếu có thắc mắc về workflow:
- Hỏi Leader trong task comment
- Reference file WORKFLOW.md này
- Check skill documentation

---

**Cập nhật:** 2026-04-13 - Thêm auto-handoff DA→QC  
**Người cập nhật:** Leader
