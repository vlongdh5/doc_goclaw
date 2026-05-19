-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_ops_pms_vinid
-- Table: VinIDInvoice
-- Generated: 2026-05-03

-- ============================================
-- SECTION 1: EXTERNAL FK VALIDATION
-- ============================================
-- Note: All FKs reference external tables - cannot validate match rates
-- Only checking data quality and cardinality

-- 1.1 PropertyId FK Analysis
SELECT 
    'propertyId FK' as check_name,
    count() as total_records,
    countIf(propertyId IS NULL) as null_count,
    count(DISTINCT propertyId) as unique_properties,
    'EXTERNAL' as status,
    'Reference to Property table (vp_prod_pms_property.pro_hotel)' as notes
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- 1.2 OrganizationId FK Analysis
SELECT 
    'organizationId FK' as check_name,
    count() as total_records,
    countIf(organizationId IS NULL) as null_count,
    count(DISTINCT organizationId) as unique_orgs,
    'EXTERNAL' as status,
    'Reference to Organization table' as notes
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- 1.3 UserId FK Analysis
SELECT 
    'userId FK' as check_name,
    count() as total_records,
    countIf(userId IS NULL) as null_count,
    count(DISTINCT userId) as unique_users,
    'EXTERNAL' as status,
    'Reference to User table' as notes
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- 1.4 ReservationId FK Analysis (Optional FK)
SELECT 
    'reservationId FK' as check_name,
    count() as total_records,
    countIf(reservationId IS NULL) as null_count,
    round(countIf(reservationId IS NULL) * 100.0 / count(), 2) as null_rate_pct,
    count(DISTINCT reservationId) as unique_reservations,
    'EXTERNAL' as status,
    'Optional FK - links to Reservation when booking exists' as notes
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- ============================================
-- SECTION 2: DATA QUALITY CHECKS
-- ============================================

-- 2.1 Primary Key Uniqueness
SELECT 
    'PK Uniqueness' as check_name,
    count() as total_records,
    count(DISTINCT id) as unique_ids,
    count() - count(DISTINCT id) as duplicate_count,
    CASE WHEN count() = count(DISTINCT id) THEN 'VALID' ELSE 'INVALID' END as status
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- 2.2 InvoiceNo Uniqueness
SELECT 
    'InvoiceNo Uniqueness' as check_name,
    count() as total_records,
    count(DISTINCT invoiceNo) as unique_invoice_nos,
    count() - count(DISTINCT invoiceNo) as duplicate_count,
    CASE WHEN count() = count(DISTINCT invoiceNo) THEN 'VALID' ELSE 'DUPLICATES_EXIST' END as status
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- 2.3 Status Distribution
SELECT 
    status,
    count() as record_count,
    round(count() * 100.0 / sum(count()) OVER (), 2) as percentage
FROM vp_prod_ops_pms_vinid.VinIDInvoice
GROUP BY status
ORDER BY count() DESC;

-- 2.4 LoyaltySystem Distribution
SELECT 
    loyaltySystem,
    count() as record_count,
    round(count() * 100.0 / sum(count()) OVER (), 2) as percentage
FROM vp_prod_ops_pms_vinid.VinIDInvoice
GROUP BY loyaltySystem
ORDER BY count() DESC;

-- 2.5 GrossAmount Statistics
SELECT 
    'grossAmount Stats' as check_name,
    count() as total_records,
    countIf(grossAmount IS NULL) as null_count,
    min(grossAmount) as min_amount,
    max(grossAmount) as max_amount,
    avg(grossAmount) as avg_amount,
    count(DISTINCT grossAmount) as unique_values
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- 2.6 RedeemPoint Statistics
SELECT 
    'redeemPoint Stats' as check_name,
    count() as total_records,
    countIf(redeemPoint IS NULL) as null_count,
    round(countIf(redeemPoint IS NULL) * 100.0 / count(), 2) as null_rate_pct,
    countIf(redeemPoint != '') as has_points,
    count(DISTINCT redeemPoint) as unique_values
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- ============================================
-- SECTION 3: CARD NUMBER ANALYSIS
-- ============================================

-- 3.1 CardNumber Format Check
SELECT 
    'cardNumber Format' as check_name,
    count() as total_records,
    countIf(cardNumber IS NULL) as null_count,
    countIf(length(cardNumber) >= 8 AND length(cardNumber) <= 16) as valid_format,
    count(DISTINCT cardNumber) as unique_cards,
    'VinID card numbers are 8-16 digits' as notes
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- 3.2 Top Card Numbers by Transaction Count
SELECT 
    cardNumber,
    count() as transaction_count,
    sum(grossAmount) as total_amount
FROM vp_prod_ops_pms_vinid.VinIDInvoice
WHERE cardNumber IS NOT NULL
GROUP BY cardNumber
ORDER BY transaction_count DESC
LIMIT 20;

-- ============================================
-- SECTION 4: PROPERTY & ORGANIZATION ANALYSIS
-- ============================================

-- 4.1 Top Properties by Transaction Count
SELECT 
    propertyId,
    propertyCode,
    count() as transaction_count,
    sum(grossAmount) as total_amount,
    count(DISTINCT cardNumber) as unique_cards
FROM vp_prod_ops_pms_vinid.VinIDInvoice
GROUP BY propertyId, propertyCode
ORDER BY transaction_count DESC
LIMIT 20;

-- 4.2 Organizations Summary
SELECT 
    organizationId,
    count() as transaction_count,
    count(DISTINCT propertyId) as properties,
    sum(grossAmount) as total_amount
FROM vp_prod_ops_pms_vinid.VinIDInvoice
GROUP BY organizationId
ORDER BY transaction_count DESC;

-- ============================================
-- SECTION 5: TRANSACTION TIMING ANALYSIS
-- ============================================

-- 5.1 Transactions by Date
SELECT 
    dateTransaction,
    count() as transaction_count,
    sum(grossAmount) as total_amount
FROM vp_prod_ops_pms_vinid.VinIDInvoice
GROUP BY dateTransaction
ORDER BY dateTransaction DESC
LIMIT 30;

-- 5.2 Transactions by Hour (from timeTransaction)
SELECT 
    substring(timeTransaction, 1, 2) as hour,
    count() as transaction_count
FROM vp_prod_ops_pms_vinid.VinIDInvoice
GROUP BY hour
ORDER BY hour;

-- ============================================
-- SECTION 6: REFUND/VOID ANALYSIS
-- ============================================

-- 6.1 Refund/Void Transactions
SELECT 
    id,
    invoiceNo,
    invoiceNoOriginal,
    status,
    grossAmount,
    cardNumber,
    updatedAt
FROM vp_prod_ops_pms_vinid.VinIDInvoice
WHERE status IN ('REFUND', 'VOID')
ORDER BY updatedAt DESC;

-- 6.2 Refund/Void by Property
SELECT 
    propertyCode,
    status,
    count() as count,
    sum(grossAmount) as total_amount
FROM vp_prod_ops_pms_vinid.VinIDInvoice
WHERE status IN ('REFUND', 'VOID')
GROUP BY propertyCode, status
ORDER BY count DESC;

-- ============================================
-- SECTION 7: RESERVATION LINKAGE ANALYSIS
-- ============================================

-- 7.1 Transactions with Reservation Link
SELECT 
    'Reservation Linkage' as check_name,
    count() as total_records,
    countIf(reservationId IS NOT NULL) as linked_count,
    round(countIf(reservationId IS NOT NULL) * 100.0 / count(), 2) as link_rate_pct,
    count(DISTINCT reservationId) as unique_reservations,
    count(DISTINCT confirmationNumber) as unique_confirmations
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- 7.2 Transactions with ConfirmationNumber but no ReservationId
SELECT 
    'Missing ReservationId' as check_name,
    countIf(confirmationNumber IS NOT NULL AND reservationId IS NULL) as has_confirmation_no_reservation,
    countIf(confirmationNumber IS NOT NULL) as has_confirmation,
    round(countIf(confirmationNumber IS NOT NULL AND reservationId IS NULL) * 100.0 / countIf(confirmationNumber IS NOT NULL), 2) as mismatch_rate_pct
FROM vp_prod_ops_pms_vinid.VinIDInvoice;

-- ============================================
-- END OF VALIDATION QUERIES
-- ============================================