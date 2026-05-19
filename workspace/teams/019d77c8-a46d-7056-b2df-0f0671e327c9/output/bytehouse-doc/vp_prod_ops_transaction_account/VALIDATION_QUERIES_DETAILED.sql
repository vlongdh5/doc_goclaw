-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_ops_transaction_account
-- Generated: 2026-05-03
-- Total Relationships: 179

-- ============================================
-- Relationship #1: RoutingInstruction.ReservationId -> Reservation.id
-- Type: internal
-- ============================================

SELECT 
    'RoutingInstruction.ReservationId -> Reservation.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.RoutingInstruction s
LEFT JOIN vp_prod_ops_transaction_account.Reservation t ON s.ReservationId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #2: RoutingInstruction.FolioId -> Folio.id
-- Type: internal
-- ============================================

SELECT 
    'RoutingInstruction.FolioId -> Folio.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.FolioId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.RoutingInstruction s
LEFT JOIN vp_prod_ops_transaction_account.Folio t ON s.FolioId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #3: RoutingInstruction.DesReservationId -> Desreservation.id
-- Type: external
-- ============================================

-- External FK: Desreservation not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #4: TransactionGenerates.TransactionAccountId -> Transactionaccount.id
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #5: TransactionGenerates.TransactionAccountCode -> Transactionaccount.code
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #6: TransactionGenerates.ActionTransactionAccountId -> Actiontransactionaccount.id
-- Type: external
-- ============================================

-- External FK: Actiontransactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #7: TransactionGenerates.ActionTransactionAccountCode -> Actiontransactionaccount.code
-- Type: external
-- ============================================

-- External FK: Actiontransactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #8: TransactionGenerates.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #9: TransactionGenerates.MasterId -> Master.id
-- Type: external
-- ============================================

-- External FK: Master not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #10: TransactionGenerates.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #11: pos_transaction.property_id_source -> Property_.id
-- Type: external
-- ============================================

-- External FK: Property_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #12: pos_transaction.property_id_dest -> Property_.id
-- Type: external
-- ============================================

-- External FK: Property_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #13: pos_transaction.organization_id_source -> Organization_.id
-- Type: external
-- ============================================

-- External FK: Organization_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #14: pos_transaction.organization_id_dest -> Organization_.id
-- Type: external
-- ============================================

-- External FK: Organization_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #15: pos_transaction.outlet_id -> Outlet_.id
-- Type: external
-- ============================================

-- External FK: Outlet_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #16: pos_transaction.reservation_id_source -> Reservation_.id
-- Type: external
-- ============================================

-- External FK: Reservation_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #17: pos_transaction.reservation_id_dest -> Reservation_.id
-- Type: external
-- ============================================

-- External FK: Reservation_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #18: pos_transaction.profile_id_source -> Profile_.id
-- Type: external
-- ============================================

-- External FK: Profile_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #19: pos_transaction.profile_id_dest -> Profile_.id
-- Type: external
-- ============================================

-- External FK: Profile_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #20: PostTransaction.ParentId -> PostTransaction.id
-- Type: internal
-- ============================================

SELECT 
    'PostTransaction.ParentId -> PostTransaction.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ParentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.PostTransaction s
LEFT JOIN vp_prod_ops_transaction_account.PostTransaction t ON s.ParentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #21: PostTransaction.WrapperId -> Wrapper.id
-- Type: external
-- ============================================

-- External FK: Wrapper not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #22: PostTransaction.ReferenceId -> Reference.id
-- Type: external
-- ============================================

-- External FK: Reference not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #23: PostTransaction.UniqueReferenceId -> Uniquereference.id
-- Type: external
-- ============================================

-- External FK: Uniquereference not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #24: PostTransaction.PostTransactionNo -> Posttransaction.number
-- Type: external
-- ============================================

-- External FK: Posttransaction not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #25: PostTransaction.IsVoid -> Isvo.id
-- Type: external
-- ============================================

-- External FK: Isvo not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #26: PostTransaction.ReservationId -> Reservation.id
-- Type: internal
-- ============================================

SELECT 
    'PostTransaction.ReservationId -> Reservation.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.PostTransaction s
LEFT JOIN vp_prod_ops_transaction_account.Reservation t ON s.ReservationId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #27: PostTransaction.FolioId -> Folio.id
-- Type: internal
-- ============================================

SELECT 
    'PostTransaction.FolioId -> Folio.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.FolioId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.PostTransaction s
LEFT JOIN vp_prod_ops_transaction_account.Folio t ON s.FolioId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #28: PostTransaction.CashierId -> Cashiers.id
-- Type: external
-- ============================================

-- External FK: Cashiers not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #29: PostTransaction.CashierCode -> Cashiers.id
-- Type: external
-- ============================================

-- External FK: Cashiers not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #30: PostTransaction.CashierClosurerId -> Cashierclosurer.id
-- Type: external
-- ============================================

-- External FK: Cashierclosurer not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #31: PostTransaction.CheckNo -> Check.number
-- Type: external
-- ============================================

-- External FK: Check not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #32: PostTransaction.TransactionAccountId -> Transactionaccount.id
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #33: PostTransaction.TransactionAccountCode -> Transactionaccount.code
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #34: PostTransaction.CategoryCode -> Categories.id
-- Type: external
-- ============================================

-- External FK: Categories not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #35: PostTransaction.ReasonCode -> Reasons.id
-- Type: external
-- ============================================

-- External FK: Reasons not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #36: PostTransaction.VoidingReasonId -> Voidingreason.id
-- Type: external
-- ============================================

-- External FK: Voidingreason not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #37: PostTransaction.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #38: PostTransaction.RoomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #39: PostTransaction.RoomCode -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #40: PostTransaction.RoomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #41: PostTransaction.RoomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #42: PostTransaction.RoomClassId -> Roomclass.id
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #43: PostTransaction.RoomClassCode -> Roomclass.code
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #44: PostTransaction.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #45: PostTransaction.GroupId -> Group.id
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #46: PostTransaction.ArticleId -> Article.id
-- Type: external
-- ============================================

-- External FK: Article not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #47: PostTransaction.ArticleCode -> Article.code
-- Type: external
-- ============================================

-- External FK: Article not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #48: PostTransaction.PackageInRateCode -> Packageinrate.code
-- Type: external
-- ============================================

-- External FK: Packageinrate not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #49: PostTransaction.RateCode -> Rate.id
-- Type: external
-- ============================================

-- External FK: Rate not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #50: PostTransaction.OutletId -> Outlets.id
-- Type: external
-- ============================================

-- External FK: Outlets not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #51: PostTransaction.ReceiptNo -> Receipt.number
-- Type: external
-- ============================================

-- External FK: Receipt not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #52: PostTransaction.AutomationPostingActivityId -> Automationpostingactivity.id
-- Type: external
-- ============================================

-- External FK: Automationpostingactivity not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #53: PostTransaction.TransactionRefId -> Transactionref.id
-- Type: external
-- ============================================

-- External FK: Transactionref not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #54: Folio.FolioNo -> Folio.id
-- Type: internal
-- ============================================

SELECT 
    'Folio.FolioNo -> Folio.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.FolioNo IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.Folio s
LEFT JOIN vp_prod_ops_transaction_account.Folio t ON s.FolioNo = t.id
LIMIT 1000;

-- ============================================
-- Relationship #55: Folio.SeqNo -> Seq.number
-- Type: external
-- ============================================

-- External FK: Seq not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #56: Folio.ReservationId -> Reservation.id
-- Type: internal
-- ============================================

SELECT 
    'Folio.ReservationId -> Reservation.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.Folio s
LEFT JOIN vp_prod_ops_transaction_account.Reservation t ON s.ReservationId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #57: Folio.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #58: Folio.ConfirmationNo -> Confirmation.number
-- Type: external
-- ============================================

-- External FK: Confirmation not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #59: Folio.ProfileId -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #60: Folio.CustomerId -> Customer.id
-- Type: external
-- ============================================

-- External FK: Customer not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #61: Folio.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #62: Folio.ProfileReferenceId -> Profilereference.id
-- Type: external
-- ============================================

-- External FK: Profilereference not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #63: Folio.InvoiceNo -> Invoice.id
-- Type: external
-- ============================================

-- External FK: Invoice not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #64: PostTransactionForecast.ReservationId -> Reservation.id
-- Type: internal
-- ============================================

SELECT 
    'PostTransactionForecast.ReservationId -> Reservation.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.PostTransactionForecast s
LEFT JOIN vp_prod_ops_transaction_account.Reservation t ON s.ReservationId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #65: PostTransactionForecast.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #66: PostTransactionForecast.TransactionAccountCode -> Transactionaccount.code
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #67: TransactionGroup.CategoryCode -> Categories.id
-- Type: external
-- ============================================

-- External FK: Categories not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #68: TransactionGroup.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #69: TransactionGroup.MasterId -> Master.id
-- Type: external
-- ============================================

-- External FK: Master not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #70: TransactionGroup.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #71: FixedCharge.ReservationId -> Reservation.id
-- Type: internal
-- ============================================

SELECT 
    'FixedCharge.ReservationId -> Reservation.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.FixedCharge s
LEFT JOIN vp_prod_ops_transaction_account.Reservation t ON s.ReservationId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #72: FixedCharge.FolioId -> Folio.id
-- Type: internal
-- ============================================

SELECT 
    'FixedCharge.FolioId -> Folio.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.FolioId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.FixedCharge s
LEFT JOIN vp_prod_ops_transaction_account.Folio t ON s.FolioId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #73: FixedCharge.TransactionAccountId -> Transactionaccount.id
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #74: FixedCharge.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #75: FixedCharge.ArticleId -> Article.id
-- Type: external
-- ============================================

-- External FK: Article not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #76: FixedCharge.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #77: FixedCharge.ApplyAllInItnId -> Applyallinitn.id
-- Type: external
-- ============================================

-- External FK: Applyallinitn not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #78: EInvoiceSummary.InvoiceNo -> Invoice.id
-- Type: external
-- ============================================

-- External FK: Invoice not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #79: EInvoiceSummary.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #80: EInvoiceSummary.PropertyTaxNo -> Propertytax.number
-- Type: external
-- ============================================

-- External FK: Propertytax not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #81: EInvoiceSummary.TaxNo -> Tax.number
-- Type: external
-- ============================================

-- External FK: Tax not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #82: EInvoiceSummary.PropertyCode -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #83: EInvoiceSummary.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #84: EInvoiceSummary.ProfileId -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #85: EInvoiceSummary.AdjustForInvoiceId -> Adjustforinvoice.id
-- Type: external
-- ============================================

-- External FK: Adjustforinvoice not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #86: EInvoiceSummary.ReplaceForInvoiceId -> Replaceforinvoice.id
-- Type: external
-- ============================================

-- External FK: Replaceforinvoice not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #87: EInvoiceSummary.OrganizationCode -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #88: EInvoiceSummary.requestInvoiceId -> Requestinvoice.id
-- Type: external
-- ============================================

-- External FK: Requestinvoice not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #89: EInvoiceSummary.e_invoice_template_id -> E_invoice_template_.id
-- Type: external
-- ============================================

-- External FK: E_invoice_template_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #90: Reservation.ReservationId -> Reservation.id
-- Type: internal
-- ============================================

SELECT 
    'Reservation.ReservationId -> Reservation.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.Reservation s
LEFT JOIN vp_prod_ops_transaction_account.Reservation t ON s.ReservationId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #91: Reservation.RoomCode -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #92: Reservation.RoomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #93: Reservation.RoomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #94: Reservation.RoomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #95: Reservation.RoomClassId -> Roomclass.id
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #96: Reservation.RoomClassCode -> Roomclass.code
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #97: Reservation.MainGuestProfileId -> Mainguestprofile.id
-- Type: external
-- ============================================

-- External FK: Mainguestprofile not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #98: Reservation.SourceCode -> Source.id
-- Type: external
-- ============================================

-- External FK: Source not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #99: Reservation.MarketCode -> Market.id
-- Type: external
-- ============================================

-- External FK: Market not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #100: Reservation.OrganizationCode -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #101: Reservation.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #102: Reservation.CreditCardNo -> Creditcard.number
-- Type: external
-- ============================================

-- External FK: Creditcard not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #103: Reservation.ApprovalCode -> Approval.code
-- Type: external
-- ============================================

-- External FK: Approval not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #104: Reservation.BlockBookingId -> Blockbooking.id
-- Type: external
-- ============================================

-- External FK: Blockbooking not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #105: Reservation.BlockBookingCode -> Blockbooking.code
-- Type: external
-- ============================================

-- External FK: Blockbooking not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #106: Reservation.VipProfileIds -> Vipprofile.id
-- Type: external
-- ============================================

-- External FK: Vipprofile not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #107: LoyaltyTransaction.FolioId -> Folio.id
-- Type: internal
-- ============================================

SELECT 
    'LoyaltyTransaction.FolioId -> Folio.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.FolioId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.LoyaltyTransaction s
LEFT JOIN vp_prod_ops_transaction_account.Folio t ON s.FolioId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #108: LoyaltyTransaction.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #109: LoyaltyTransaction.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #110: LoyaltyTransaction.PostTransactionId -> Posttransaction.id
-- Type: external
-- ============================================

-- External FK: Posttransaction not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #111: LoyaltyTransaction.CardId -> Card.id
-- Type: external
-- ============================================

-- External FK: Card not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #112: LoyaltyTransaction.TransactionAccountCode -> Transactionaccount.code
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #113: LoyaltyTransaction.reference_id -> Reference_.id
-- Type: external
-- ============================================

-- External FK: Reference_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #114: PostTransactionInhouseInfo.PostTransactionId -> Posttransaction.id
-- Type: external
-- ============================================

-- External FK: Posttransaction not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #115: PostTransactionInhouseInfo.ProfileId -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #116: AutomationPostingActivity.ReservationId -> Reservation.id
-- Type: internal
-- ============================================

SELECT 
    'AutomationPostingActivity.ReservationId -> Reservation.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.AutomationPostingActivity s
LEFT JOIN vp_prod_ops_transaction_account.Reservation t ON s.ReservationId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #117: AutomationPostingActivity.FolioId -> Folio.id
-- Type: internal
-- ============================================

SELECT 
    'AutomationPostingActivity.FolioId -> Folio.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.FolioId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.AutomationPostingActivity s
LEFT JOIN vp_prod_ops_transaction_account.Folio t ON s.FolioId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #118: AutomationPostingActivity.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #119: AutomationPostingActivity.SourceId -> Source.id
-- Type: external
-- ============================================

-- External FK: Source not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #120: AutomationPostingActivity.TransactionAccountId -> Transactionaccount.id
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #121: AutomationPostingActivity.TransactionAccountCode -> Transactionaccount.code
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #122: AutomationPostingActivity.PackageInRateCode -> Packageinrate.code
-- Type: external
-- ============================================

-- External FK: Packageinrate not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #123: AutomationPostingActivity.PackageTransactionAccountCode -> Packagetransactionaccount.code
-- Type: external
-- ============================================

-- External FK: Packagetransactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #124: AutomationPostingActivity.PackageTransactionAccountId -> Packagetransactionaccount.id
-- Type: external
-- ============================================

-- External FK: Packagetransactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #125: AutomationPostingActivity.RateCode -> Rate.id
-- Type: external
-- ============================================

-- External FK: Rate not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #126: AutomationPostingActivity.RoomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #127: AutomationPostingActivity.RoomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #128: AutomationPostingActivity.ArticleId -> Article.id
-- Type: external
-- ============================================

-- External FK: Article not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #129: AutomationPostingActivity.ArticleCode -> Article.code
-- Type: external
-- ============================================

-- External FK: Article not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #130: PostTransactionBlockingForecast.ParentId -> PostTransactionBlockingForecast.id
-- Type: internal
-- ============================================

SELECT 
    'PostTransactionBlockingForecast.ParentId -> PostTransactionBlockingForecast.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ParentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast s
LEFT JOIN vp_prod_ops_transaction_account.PostTransactionBlockingForecast t ON s.ParentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #131: PostTransactionBlockingForecast.WrapperId -> Wrapper.id
-- Type: external
-- ============================================

-- External FK: Wrapper not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #132: PostTransactionBlockingForecast.ReferenceId -> Reference.id
-- Type: external
-- ============================================

-- External FK: Reference not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #133: PostTransactionBlockingForecast.UniqueReferenceId -> Uniquereference.id
-- Type: external
-- ============================================

-- External FK: Uniquereference not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #134: PostTransactionBlockingForecast.TransactionAccountId -> Transactionaccount.id
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #135: PostTransactionBlockingForecast.TransactionAccountCode -> Transactionaccount.code
-- Type: external
-- ============================================

-- External FK: Transactionaccount not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #136: PostTransactionBlockingForecast.FolioId -> Folio.id
-- Type: internal
-- ============================================

SELECT 
    'PostTransactionBlockingForecast.FolioId -> Folio.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.FolioId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast s
LEFT JOIN vp_prod_ops_transaction_account.Folio t ON s.FolioId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #137: PostTransactionBlockingForecast.ReservationId -> Reservation.id
-- Type: internal
-- ============================================

SELECT 
    'PostTransactionBlockingForecast.ReservationId -> Reservation.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast s
LEFT JOIN vp_prod_ops_transaction_account.Reservation t ON s.ReservationId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #138: PostTransactionBlockingForecast.ReasonCode -> Reasons.id
-- Type: external
-- ============================================

-- External FK: Reasons not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #139: PostTransactionBlockingForecast.ArticleId -> Article.id
-- Type: external
-- ============================================

-- External FK: Article not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #140: PostTransactionBlockingForecast.ArticleCode -> Article.code
-- Type: external
-- ============================================

-- External FK: Article not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #141: PostTransactionBlockingForecast.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #142: PostTransactionBlockingForecast.RoomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #143: PostTransactionBlockingForecast.RoomCode -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #144: PostTransactionBlockingForecast.RoomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #145: PostTransactionBlockingForecast.RoomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #146: PostTransactionBlockingForecast.CategoryCode -> Categories.id
-- Type: external
-- ============================================

-- External FK: Categories not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #147: PostTransactionBlockingForecast.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #148: PostTransactionBlockingForecast.PackageInRateCode -> Packageinrate.code
-- Type: external
-- ============================================

-- External FK: Packageinrate not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #149: PostTransactionBlockingForecast.RateCode -> Rate.id
-- Type: external
-- ============================================

-- External FK: Rate not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #150: PostTransactionBlockingForecast.TransactionRefId -> Transactionref.id
-- Type: external
-- ============================================

-- External FK: Transactionref not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #151: PostTransactionBlockingForecast.ReceiptNo -> Receipt.number
-- Type: external
-- ============================================

-- External FK: Receipt not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #152: PostTransactionBlockingForecast.GroupId -> Group.id
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #153: PostTransactionBlockingForecast.RoomClassId -> Roomclass.id
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #154: PostTransactionBlockingForecast.RoomClassCode -> Roomclass.code
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #155: EInvoiceTransactionParty.EInvoiceSummaryId -> Einvoicesummary.id
-- Type: external
-- ============================================

-- External FK: Einvoicesummary not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #156: EInvoiceTransactionParty.PostTransactionId -> Posttransaction.id
-- Type: external
-- ============================================

-- External FK: Posttransaction not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #157: EInvoiceTransactionParty.PostTransactionNo -> Posttransaction.number
-- Type: external
-- ============================================

-- External FK: Posttransaction not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #158: EInvoiceTransactionParty.EInvoiceTransactionId -> Einvoicetransaction.id
-- Type: external
-- ============================================

-- External FK: Einvoicetransaction not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #159: EInvoiceTransactionParty.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #160: EInvoiceTransactionParty.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #161: EInvoiceTransactionParty.PropertyCode -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #162: EInvoiceTransactionParty.OrganizationCode -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #163: EInvoiceTransactionParty.TransactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #164: EInvoiceTransactionParty.ReservationId -> Reservation.id
-- Type: internal
-- ============================================

SELECT 
    'EInvoiceTransactionParty.ReservationId -> Reservation.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty s
LEFT JOIN vp_prod_ops_transaction_account.Reservation t ON s.ReservationId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #165: EInvoiceTransactionParty.PostParentTransactionId -> Postparenttransaction.id
-- Type: external
-- ============================================

-- External FK: Postparenttransaction not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #166: RoutingTransactionGroup.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #167: TransactionAccount.TransactionGroupId -> Transactiongroup.id
-- Type: external
-- ============================================

-- External FK: Transactiongroup not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #168: TransactionAccount.CategoryCode -> Categories.id
-- Type: external
-- ============================================

-- External FK: Categories not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #169: TransactionAccount.ParentCode -> TransactionAccount.id
-- Type: internal
-- ============================================

SELECT 
    'TransactionAccount.ParentCode -> TransactionAccount.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ParentCode IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_transaction_account.TransactionAccount s
LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount t ON s.ParentCode = t.id
LIMIT 1000;

-- ============================================
-- Relationship #170: TransactionAccount.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #171: TransactionAccount.MasterId -> Master.id
-- Type: external
-- ============================================

-- External FK: Master not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #172: TransactionAccount.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #173: TransactionAccount.ArId -> AccountsReceivable.id
-- Type: external
-- ============================================

-- External FK: AccountsReceivable not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #174: TransactionAccount.ArNo -> AccountsReceivable.id
-- Type: external
-- ============================================

-- External FK: AccountsReceivable not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #175: pos_transaction_ref.pos_item_id -> Pos_item_.id
-- Type: external
-- ============================================

-- External FK: Pos_item_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #176: pos_transaction_ref.post_transaction_id -> Post_transaction_.id
-- Type: external
-- ============================================

-- External FK: Post_transaction_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #177: post_transaction_gross_info.post_id -> Post_.id
-- Type: external
-- ============================================

-- External FK: Post_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #178: post_transaction_gross_info.property_id -> Property_.id
-- Type: external
-- ============================================

-- External FK: Property_ not in vp_prod_ops_transaction_account - cannot validate

-- ============================================
-- Relationship #179: post_transaction_gross_info.organization_id -> Organization_.id
-- Type: external
-- ============================================

-- External FK: Organization_ not in vp_prod_ops_transaction_account - cannot validate

