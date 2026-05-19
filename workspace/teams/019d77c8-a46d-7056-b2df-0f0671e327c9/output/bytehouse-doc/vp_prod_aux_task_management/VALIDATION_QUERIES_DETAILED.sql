-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_aux_task_management
-- Generated: 2026-05-03
-- Total Relationships: 24

-- ============================================
-- Relationship #1: task.tmId -> Tm.id
-- Type: external
-- ============================================

-- External FK: Tm not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #2: task.tmCode -> Tm.code
-- Type: external
-- ============================================

-- External FK: Tm not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #3: task.guestId -> Guest.id
-- Type: external
-- ============================================

-- External FK: Guest not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #4: task.groupId -> Group.id
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #5: task.nationalityId -> Nationality.id
-- Type: external
-- ============================================

-- External FK: Nationality not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #6: task.reservationId -> Reservation.id
-- Type: external
-- ============================================

-- External FK: Reservation not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #7: task.confirmationNo -> Confirmation.number
-- Type: external
-- ============================================

-- External FK: Confirmation not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #8: task.serviceId -> task_service.id
-- Type: external
-- ============================================

-- External FK: task_service not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #9: task.planId -> Plan.id
-- Type: external
-- ============================================

-- External FK: Plan not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #10: task.orderCode -> Orders.id
-- Type: external
-- ============================================

-- External FK: Orders not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #11: task.roomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #12: task.areaId -> Areas.id
-- Type: external
-- ============================================

-- External FK: Areas not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #13: task.assigneedId -> Assigneed.id
-- Type: external
-- ============================================

-- External FK: Assigneed not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #14: task.reporterId -> Reporter.id
-- Type: external
-- ============================================

-- External FK: Reporter not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #15: task.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #16: task.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #17: task.cancelReasonId -> Cancelreason.id
-- Type: external
-- ============================================

-- External FK: Cancelreason not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #18: task.taskTemplateId -> Tasktemplate.id
-- Type: external
-- ============================================

-- External FK: Tasktemplate not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #19: task.linkTaskId -> Linktask.id
-- Type: external
-- ============================================

-- External FK: Linktask not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #20: department.defaultAssigneeId -> Defaultassignee.id
-- Type: external
-- ============================================

-- External FK: Defaultassignee not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #21: department.defaultCashierCode -> Defaultcashier.code
-- Type: external
-- ============================================

-- External FK: Defaultcashier not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #22: department.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #23: department.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_task_management - cannot validate

-- ============================================
-- Relationship #24: department.applicationCode -> Application.code
-- Type: external
-- ============================================

-- External FK: Application not in vp_prod_aux_task_management - cannot validate

