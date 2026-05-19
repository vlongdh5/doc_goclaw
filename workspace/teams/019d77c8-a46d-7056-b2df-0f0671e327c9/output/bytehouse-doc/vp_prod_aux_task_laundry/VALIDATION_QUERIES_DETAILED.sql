-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_aux_task_laundry
-- Generated: 2026-05-03
-- Total Relationships: 27

-- ============================================
-- Relationship #1: task_item.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #2: task_item.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #3: task_cancel_reason.cancelReasonId -> Cancelreason.id
-- Type: external
-- ============================================

-- External FK: Cancelreason not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #4: task_cancel_reason.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #5: task_cancel_reason.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #6: task_service.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #7: task_service.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #8: task_discount.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #9: task_discount.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #10: task_job.transactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #11: task_job.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #12: task_job.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #13: task_group.parentGroupId -> Parentgroup.id
-- Type: external
-- ============================================

-- External FK: Parentgroup not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #14: task_group.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #15: task_group.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #16: task.guestId -> Guest.id
-- Type: external
-- ============================================

-- External FK: Guest not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #17: task.reservationId -> Reservation.id
-- Type: external
-- ============================================

-- External FK: Reservation not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #18: task.serviceId -> task_service.id
-- Type: internal
-- ============================================

SELECT 
    'task.serviceId -> task_service.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.serviceId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_aux_task_laundry.task s
LEFT JOIN vp_prod_aux_task_laundry.task_service t ON s.serviceId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #19: task.assigneedId -> Assigneed.id
-- Type: external
-- ============================================

-- External FK: Assigneed not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #20: task.reporterId -> Reporter.id
-- Type: external
-- ============================================

-- External FK: Reporter not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #21: task.roomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #22: task.areaId -> Areas.id
-- Type: external
-- ============================================

-- External FK: Areas not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #23: task.cancelReasonId -> Cancelreason.id
-- Type: external
-- ============================================

-- External FK: Cancelreason not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #24: task.parentTaskId -> Parenttask.id
-- Type: external
-- ============================================

-- External FK: Parenttask not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #25: task.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #26: task.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_task_laundry - cannot validate

-- ============================================
-- Relationship #27: task.tmCode -> Tm.code
-- Type: external
-- ============================================

-- External FK: Tm not in vp_prod_aux_task_laundry - cannot validate

