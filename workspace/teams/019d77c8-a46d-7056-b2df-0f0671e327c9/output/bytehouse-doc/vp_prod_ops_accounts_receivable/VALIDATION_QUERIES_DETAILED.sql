-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_ops_accounts_receivable
-- Generated: 2026-05-03
-- Total Relationships: 42

-- ============================================
-- Relationship #1: CurrencyRate.fromCode -> From.code
-- Type: external
-- ============================================

-- External FK: From not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #2: CurrencyRate.toCode -> To.code
-- Type: external
-- ============================================

-- External FK: To not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #3: CurrencyRate.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #4: CurrencyRate.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #5: CurrencyRate.currencyId -> Currency.id
-- Type: external
-- ============================================

-- External FK: Currency not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #6: AccountsReceivable.FlaggedNote -> Flagged.number
-- Type: external
-- ============================================

-- External FK: Flagged not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #7: AccountsReceivable.PostalCode -> Postal.code
-- Type: external
-- ============================================

-- External FK: Postal not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #8: AccountsReceivable.TaxIdNumber -> Tax.id
-- Type: external
-- ============================================

-- External FK: Tax not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #9: AccountsReceivable.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #10: AccountsReceivable.ProfileId -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #11: AccountsReceivable.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #12: ARCreditLimit.ARId -> AccountsReceivable.id
-- Type: internal
-- ============================================

SELECT 
    'ARCreditLimit.ARId -> AccountsReceivable.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ARId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_accounts_receivable.ARCreditLimit s
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable t ON s.ARId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #13: ARCreditLimit.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #14: ARCreditLimit.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #15: ProfileLinkAR.ProfileId -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #16: ProfileLinkAR.ARId -> AccountsReceivable.id
-- Type: internal
-- ============================================

SELECT 
    'ProfileLinkAR.ARId -> AccountsReceivable.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ARId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR s
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable t ON s.ARId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #17: ProfileLinkAR.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #18: ProfileLinkAR.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #19: ARInvoice.InvoiceId -> Invoice.id
-- Type: external
-- ============================================

-- External FK: Invoice not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #20: ARInvoice.ARId -> AccountsReceivable.id
-- Type: internal
-- ============================================

SELECT 
    'ARInvoice.ARId -> AccountsReceivable.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ARId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_accounts_receivable.ARInvoice s
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable t ON s.ARId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #21: ARInvoice.InvoiceNo -> Invoice.id
-- Type: external
-- ============================================

-- External FK: Invoice not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #22: ARInvoice.ARInvoiceNo -> Arinvoice.number
-- Type: external
-- ============================================

-- External FK: Arinvoice not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #23: ARInvoice.PaidOffDate -> Pa.id
-- Type: external
-- ============================================

-- External FK: Pa not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #24: ARInvoice.PaymentNote -> Payment.number
-- Type: external
-- ============================================

-- External FK: Payment not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #25: ARInvoice.PaymentMethodId -> Paymentmethod.id
-- Type: external
-- ============================================

-- External FK: Paymentmethod not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #26: ARInvoice.RefPaidOffId -> Refpaidoff.id
-- Type: external
-- ============================================

-- External FK: Refpaidoff not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #27: ARInvoice.RefPaidOffForInvoiceId -> Refpaidoffforinvoice.id
-- Type: external
-- ============================================

-- External FK: Refpaidoffforinvoice not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #28: ARInvoice.FolioId -> Folio.id
-- Type: external
-- ============================================

-- External FK: Folio not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #29: ARInvoice.FolioNo -> Folio.id
-- Type: external
-- ============================================

-- External FK: Folio not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #30: ARInvoice.BatchId -> Batch.id
-- Type: external
-- ============================================

-- External FK: Batch not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #31: ARInvoice.BatchNo -> Batch.number
-- Type: external
-- ============================================

-- External FK: Batch not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #32: ARInvoice.BatchReferenceNote -> Batchreference.number
-- Type: external
-- ============================================

-- External FK: Batchreference not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #33: ARInvoice.InvoiceNote -> Invoice.id
-- Type: external
-- ============================================

-- External FK: Invoice not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #34: ARInvoice.ProfileId -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #35: ARInvoice.ReservationId -> Reservation.id
-- Type: external
-- ============================================

-- External FK: Reservation not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #36: ARInvoice.ConfirmationNo -> Confirmation.number
-- Type: external
-- ============================================

-- External FK: Confirmation not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #37: ARInvoice.CashierId -> Cashiers.id
-- Type: external
-- ============================================

-- External FK: Cashiers not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #38: ARInvoice.CashierCode -> Cashiers.id
-- Type: external
-- ============================================

-- External FK: Cashiers not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #39: ARInvoice.CashierClosurerId -> Cashierclosurer.id
-- Type: external
-- ============================================

-- External FK: Cashierclosurer not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #40: ARInvoice.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #41: ARInvoice.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_accounts_receivable - cannot validate

-- ============================================
-- Relationship #42: ARInvoice.TransactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_ops_accounts_receivable - cannot validate

