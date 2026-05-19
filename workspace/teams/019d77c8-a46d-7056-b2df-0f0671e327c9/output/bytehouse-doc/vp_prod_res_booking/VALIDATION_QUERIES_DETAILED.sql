-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_res_booking
-- Generated: 2026-05-03
-- Total Relationships: 19

-- ============================================
-- Relationship #1: ReservationProfile.MiddleName -> M.id
-- Type: external
-- ============================================

-- External FK: M not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #2: ReservationProfile.TravelAgentCode -> Travelagent.code
-- Type: external
-- ============================================

-- External FK: Travelagent not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #3: Reservation.PropertyCode -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #4: Reservation.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #5: Reservation.RoomTypeCodes -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #6: Reservation.RatePlanCodes -> Rateplan.code
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #7: Reservation.CurrencyCode -> Currency.id
-- Type: external
-- ============================================

-- External FK: Currency not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #8: Reservation.PromotionCode -> Promotion.id
-- Type: external
-- ============================================

-- External FK: Promotion not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #9: Reservation.MarketCode -> Market.id
-- Type: external
-- ============================================

-- External FK: Market not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #10: Reservation.SourceCode -> Source.id
-- Type: external
-- ============================================

-- External FK: Source not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #11: Reservation.SourceCodeRef -> Source.id
-- Type: external
-- ============================================

-- External FK: Source not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #12: ReservationExtra.DataVersioningId -> Dataversioning.id
-- Type: external
-- ============================================

-- External FK: Dataversioning not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #13: ReservationExtra.ExtraCode -> Extra.code
-- Type: external
-- ============================================

-- External FK: Extra not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #14: ReservationRoomRate.RoomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #15: ReservationRoomRate.RatePlanCode -> Rateplan.code
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #16: ReservationRoomRate.AllotmentId -> Allotment.id
-- Type: external
-- ============================================

-- External FK: Allotment not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #17: ReservationRoomRate.AllotmentCode -> Allotment.id
-- Type: external
-- ============================================

-- External FK: Allotment not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #18: ReservationRoomRate.CampaignId -> Campaign.id
-- Type: external
-- ============================================

-- External FK: Campaign not in vp_prod_res_booking - cannot validate

-- ============================================
-- Relationship #19: ReservationRoomRate.DeductedRoomTypeCode -> Deductedroomtype.code
-- Type: external
-- ============================================

-- External FK: Deductedroomtype not in vp_prod_res_booking - cannot validate

