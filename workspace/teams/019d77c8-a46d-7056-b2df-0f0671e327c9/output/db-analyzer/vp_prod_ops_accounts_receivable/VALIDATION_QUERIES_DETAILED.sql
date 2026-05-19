-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_ops_accounts_receivable
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'AccountsReceivable' AS table_name, count(*) AS record_count FROM vp_prod_ops_accounts_receivable.AccountsReceivable
UNION ALL
SELECT 'ARInvoice', count(*) FROM vp_prod_ops_accounts_receivable.ARInvoice
UNION ALL
SELECT 'ARCreditLimit', count(*) FROM vp_prod_ops_accounts_receivable.ARCreditLimit
UNION ALL
SELECT 'ProfileLinkAR', count(*) FROM vp_prod_ops_accounts_receivable.ProfileLinkAR
UNION ALL
SELECT 'CurrencyRate', count(*) FROM vp_prod_ops_accounts_receivable.CurrencyRate;

-- ============================================================
-- SECTION 2: WITHIN-DATABASE RELATIONSHIPS
-- ============================================================

-- 2.1 ARInvoice.ARId → AccountsReceivable.Id
-- Purpose: Validate all AR invoices reference valid AR accounts
-- Expected: 0 rows
SELECT 
    'ARInvoice → AccountsReceivable (ARId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ARInvoice ai
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable ar ON ai.ARId = ar.Id
WHERE ar.Id IS NULL AND ai.ARId IS NOT NULL
HAVING count(*) > 0;

-- 2.2 ARCreditLimit.ARId → AccountsReceivable.Id
-- Purpose: Validate all credit limits reference valid AR accounts
-- Expected: 0 rows
SELECT 
    'ARCreditLimit → AccountsReceivable (ARId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ARCreditLimit acl
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable ar ON acl.ARId = ar.Id
WHERE ar.Id IS NULL AND acl.ARId IS NOT NULL
HAVING count(*) > 0;

-- 2.3 ProfileLinkAR.ARId → AccountsReceivable.Id
-- Purpose: Validate all profile links reference valid AR accounts
-- Expected: 0 rows
SELECT 
    'ProfileLinkAR → AccountsReceivable (ARId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR pla
LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable ar ON pla.ARId = ar.Id
WHERE ar.Id IS NULL AND pla.ARId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 ARInvoice → Invoice (InvoiceId)
-- Purpose: Validate invoice references
SELECT 
    'ARInvoice → Invoice (InvoiceId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ARInvoice ai
LEFT JOIN vp_prod_ops_front_office.Invoice i ON ai.InvoiceId = i.Id
WHERE i.Id IS NULL AND ai.InvoiceId IS NOT NULL
HAVING count(*) > 0;

-- 3.2 ARInvoice → Reservation (ReservationId)
-- Purpose: Validate reservation references
SELECT 
    'ARInvoice → Reservation (ReservationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ARInvoice ai
LEFT JOIN vp_prod_res_booking.Reservation r ON ai.ReservationId = r.ID
WHERE r.ID IS NULL AND ai.ReservationId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 ProfileLinkAR → Profile (ProfileId)
-- Purpose: Validate profile references
SELECT 
    'ProfileLinkAR → Profile (ProfileId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR pla
LEFT JOIN vp_prod_ops_pms_profile.Profile p ON pla.ProfileId = p.Id
WHERE p.Id IS NULL AND pla.ProfileId IS NOT NULL
HAVING count(*) > 0;

-- 3.4 AccountsReceivable → pro_hotel (PropertyId)
SELECT 
    'AccountsReceivable → pro_hotel (PropertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.AccountsReceivable ar
LEFT JOIN vp_prod_pms_property.pro_hotel h ON ar.PropertyId = h.id
WHERE h.id IS NULL AND ar.PropertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.5 ARInvoice → pro_hotel (PropertyId)
SELECT 
    'ARInvoice → pro_hotel (PropertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ARInvoice ai
LEFT JOIN vp_prod_pms_property.pro_hotel h ON ai.PropertyId = h.id
WHERE h.id IS NULL AND ai.PropertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.6 ARCreditLimit → pro_hotel (PropertyId)
SELECT 
    'ARCreditLimit → pro_hotel (PropertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ARCreditLimit acl
LEFT JOIN vp_prod_pms_property.pro_hotel h ON acl.PropertyId = h.id
WHERE h.id IS NULL AND acl.PropertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.7 ProfileLinkAR → pro_hotel (PropertyId)
SELECT 
    'ProfileLinkAR → pro_hotel (PropertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR pla
LEFT JOIN vp_prod_pms_property.pro_hotel h ON pla.PropertyId = h.id
WHERE h.id IS NULL AND pla.PropertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.8 CurrencyRate → pro_hotel (propertyId)
SELECT 
    'CurrencyRate → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.CurrencyRate cr
LEFT JOIN vp_prod_pms_property.pro_hotel h ON cr.propertyId = h.id
WHERE h.id IS NULL AND cr.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.9 AccountsReceivable → Organization (OrganizationId)
SELECT 
    'AccountsReceivable → Organization (OrganizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.AccountsReceivable ar
LEFT JOIN vp_prod_ops_front_office.Organization o ON ar.OrganizationId = o.Id
WHERE o.Id IS NULL AND ar.OrganizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.10 ARInvoice → Organization (OrganizationId)
SELECT 
    'ARInvoice → Organization (OrganizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ARInvoice ai
LEFT JOIN vp_prod_ops_front_office.Organization o ON ai.OrganizationId = o.Id
WHERE o.Id IS NULL AND ai.OrganizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.11 ARCreditLimit → Organization (OrganizationId)
SELECT 
    'ARCreditLimit → Organization (OrganizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ARCreditLimit acl
LEFT JOIN vp_prod_ops_front_office.Organization o ON acl.OrganizationId = o.Id
WHERE o.Id IS NULL AND acl.OrganizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.12 ProfileLinkAR → Organization (OrganizationId)
SELECT 
    'ProfileLinkAR → Organization (OrganizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR pla
LEFT JOIN vp_prod_ops_front_office.Organization o ON pla.OrganizationId = o.Id
WHERE o.Id IS NULL AND pla.OrganizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.13 CurrencyRate → Organization (organizationId)
SELECT 
    'CurrencyRate → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_accounts_receivable.CurrencyRate cr
LEFT JOIN vp_prod_ops_front_office.Organization o ON cr.organizationId = o.Id
WHERE o.Id IS NULL AND cr.organizationId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: DATA QUALITY CHECKS
-- ============================================================

-- 4.1 AccountsReceivable Id uniqueness
SELECT 
    'AccountsReceivable Id Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT Id, count(*) AS cnt
    FROM vp_prod_ops_accounts_receivable.AccountsReceivable
    GROUP BY Id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 4.2 AccountsReceivable Status valid values
SELECT 
    'AccountsReceivable Status Values' AS check_name,
    Status,
    count(*) AS count
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
WHERE Status IS NOT NULL
  AND Status NOT IN (0, 1)
GROUP BY Status;

-- 4.3 AccountsReceivable ARType valid values
SELECT 
    'AccountsReceivable ARType Values' AS check_name,
    ARType,
    count(*) AS count
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
WHERE ARType IS NOT NULL
  AND ARType NOT IN ('CO', 'TA', 'IN', 'GO', 'CC')
GROUP BY ARType;

-- 4.4 AccountsReceivable AccountType valid values
SELECT 
    'AccountsReceivable AccountType Values' AS check_name,
    AccountType,
    count(*) AS count
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
WHERE AccountType IS NOT NULL
  AND AccountType NOT IN ('DEBTOR', 'CC')
GROUP BY AccountType;

-- 4.5 ARInvoice Status valid values
SELECT 
    'ARInvoice Status Values' AS check_name,
    Status,
    count(*) AS count
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE Status IS NOT NULL
  AND Status NOT IN (0, 1)
GROUP BY Status;

-- 4.6 ARInvoice Type valid values
SELECT 
    'ARInvoice Type Values' AS check_name,
    Type,
    count(*) AS count
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE Type IS NOT NULL
  AND Type NOT IN (0, 1, 2, 5, 6)
GROUP BY Type;

-- 4.7 ProfileLinkAR Type valid values
SELECT 
    'ProfileLinkAR Type Values' AS check_name,
    Type,
    count(*) AS count
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR
WHERE Type IS NOT NULL
  AND Type NOT IN ('PROFILE', 'PAYMENT_METHOD')
GROUP BY Type;

-- 4.8 ProfileLinkAR Status valid values
SELECT 
    'ProfileLinkAR Status Values' AS check_name,
    Status,
    count(*) AS count
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR
WHERE Status IS NOT NULL
  AND Status NOT IN ('ACTIVE')
GROUP BY Status;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 AccountsReceivable CreditLimit NULL rate
SELECT 
    'AccountsReceivable CreditLimit NULL' AS check_name,
    countIf(CreditLimit IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_accounts_receivable.AccountsReceivable;

-- 5.2 AccountsReceivable Email NULL rate
SELECT 
    'AccountsReceivable Email NULL' AS check_name,
    countIf(Email IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_accounts_receivable.AccountsReceivable;

-- 5.3 AccountsReceivable PhoneNumber NULL rate
SELECT 
    'AccountsReceivable PhoneNumber NULL' AS check_name,
    countIf(PhoneNumber IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_accounts_receivable.AccountsReceivable;

-- 5.4 ARCreditLimit CreditLimit NULL rate
SELECT 
    'ARCreditLimit CreditLimit NULL' AS check_name,
    countIf(CreditLimit IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_accounts_receivable.ARCreditLimit;

-- 5.5 ARCreditLimit DueDate NULL rate
SELECT 
    'ARCreditLimit DueDate NULL' AS check_name,
    countIf(DueDate IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_accounts_receivable.ARCreditLimit;

-- 5.6 ProfileLinkAR FirstName NULL rate
SELECT 
    'ProfileLinkAR FirstName NULL' AS check_name,
    countIf(FirstName IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR;

-- ============================================================
-- SECTION 6: STATISTICS QUERIES
-- ============================================================

-- 6.1 AccountsReceivable by ARType
SELECT 
    ARType,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
GROUP BY ARType
ORDER BY count DESC;

-- 6.2 AccountsReceivable by AccountType
SELECT 
    AccountType,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
GROUP BY AccountType
ORDER BY count DESC;

-- 6.3 AccountsReceivable by Status
SELECT 
    Status,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
GROUP BY Status
ORDER BY Status;

-- 6.4 ARInvoice by Status
SELECT 
    Status,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_accounts_receivable.ARInvoice
GROUP BY Status
ORDER BY Status;

-- 6.5 ARInvoice by Type
SELECT 
    Type,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_accounts_receivable.ARInvoice
GROUP BY Type
ORDER BY count DESC;

-- 6.6 ARInvoice Currency distribution
SELECT 
    Currency,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_accounts_receivable.ARInvoice
GROUP BY Currency
ORDER BY count DESC;

-- 6.7 ARInvoice PaidOffDate stats
SELECT 
    'ARInvoice PaidOffDate Stats' AS metric,
    countIf(PaidOffDate IS NOT NULL) AS paid_count,
    countIf(PaidOffDate IS NULL) AS unpaid_count,
    round(paid_count * 100.0 / (paid_count + unpaid_count), 2) AS paid_percentage
FROM vp_prod_ops_accounts_receivable.ARInvoice;

-- 6.8 ProfileLinkAR by Type
SELECT 
    Type,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_accounts_receivable.ProfileLinkAR
GROUP BY Type
ORDER BY count DESC;

-- 6.9 CurrencyRate toCode distribution
SELECT 
    toCode,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_accounts_receivable.CurrencyRate
GROUP BY toCode
ORDER BY count DESC;

-- 6.10 AccountsReceivable Aging stats
SELECT 
    'AccountsReceivable Aging Stats' AS metric,
    countIf(AgingTotal > 0) AS with_aging,
    countIf(AgingTotal IS NULL OR AgingTotal = 0) AS no_aging,
    max(AgingTotal) AS max_aging,
    avg(AgingTotal) AS avg_aging
FROM vp_prod_ops_accounts_receivable.AccountsReceivable;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
