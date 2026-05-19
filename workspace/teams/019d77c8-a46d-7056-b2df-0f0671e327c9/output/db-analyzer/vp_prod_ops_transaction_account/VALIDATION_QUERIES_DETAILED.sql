-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_ops_transaction_account
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'PostTransaction' AS table_name, count(*) AS record_count FROM vp_prod_ops_transaction_account.PostTransaction
UNION ALL SELECT 'TransactionAccount', count(*) FROM vp_prod_ops_transaction_account.TransactionAccount
UNION ALL SELECT 'TransactionGroup', count(*) FROM vp_prod_ops_transaction_account.TransactionGroup
UNION ALL SELECT 'pos_transaction', count(*) FROM vp_prod_ops_transaction_account.pos_transaction
UNION ALL SELECT 'Folio', count(*) FROM vp_prod_ops_transaction_account.Folio
UNION ALL SELECT 'EInvoiceSummary', count(*) FROM vp_prod_ops_transaction_account.EInvoiceSummary
UNION ALL SELECT 'EInvoiceTransactionParty', count(*) FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
UNION ALL SELECT 'FixedCharge', count(*) FROM vp_prod_ops_transaction_account.FixedCharge
UNION ALL SELECT 'LoyaltyTransaction', count(*) FROM vp_prod_ops_transaction_account.LoyaltyTransaction
UNION ALL SELECT 'PostTransactionForecast', count(*) FROM vp_prod_ops_transaction_account.PostTransactionForecast
UNION ALL SELECT 'PostTransactionInhouseInfo', count(*) FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo
UNION ALL SELECT 'RoutingInstruction', count(*) FROM vp_prod_ops_transaction_account.RoutingInstruction
UNION ALL SELECT 'RoutingTransactionGroup', count(*) FROM vp_prod_ops_transaction_account.RoutingTransactionGroup
UNION ALL SELECT 'PostTransactionBlockingForecast', count(*) FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast
UNION ALL SELECT 'TransactionGenerates', count(*) FROM vp_prod_ops_transaction_account.TransactionGenerates
UNION ALL SELECT 'pos_transaction_ref', count(*) FROM vp_prod_ops_transaction_account.pos_transaction_ref
UNION ALL SELECT 'post_transaction_gross_info', count(*) FROM vp_prod_ops_transaction_account.post_transaction_gross_info
UNION ALL SELECT 'Reservation', count(*) FROM vp_prod_ops_transaction_account.Reservation
UNION ALL SELECT 'AutomationPostingActivity', count(*) FROM vp_prod_ops_transaction_account.AutomationPostingActivity;

-- ============================================================
-- SECTION 2: CORE RELATIONSHIPS (PostTransaction → ...)
-- ============================================================

-- 2.1 PostTransaction → TransactionAccount
SELECT 'PostTransaction → TransactionAccount (TransactionAccountId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount ta ON pt.TransactionAccountId = ta.Id WHERE ta.Id IS NULL AND pt.TransactionAccountId IS NOT NULL;

-- 2.2 PostTransaction → TransactionGroup
SELECT 'PostTransaction → TransactionGroup (TransactionGroupId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.TransactionGroup tg ON pt.TransactionGroupId = tg.Id WHERE tg.Id IS NULL AND pt.TransactionGroupId IS NOT NULL;

-- 2.3 PostTransaction → Folio
SELECT 'PostTransaction → Folio (FolioId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.Folio f ON pt.FolioId = f.Id WHERE f.Id IS NULL AND pt.FolioId IS NOT NULL;

-- 2.4 PostTransaction → Reservation
SELECT 'PostTransaction → Reservation (ReservationId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.Reservation r ON pt.ReservationId = r.Id WHERE r.Id IS NULL AND pt.ReservationId IS NOT NULL;

-- 2.5 PostTransaction → PostTransaction (ParentId - self-ref)
SELECT 'PostTransaction → PostTransaction (ParentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.PostTransaction parent ON pt.ParentId = parent.Id WHERE parent.Id IS NULL AND pt.ParentId IS NOT NULL;

-- ============================================================
-- SECTION 3: TRANSACTION ACCOUNT RELATIONSHIPS
-- ============================================================

-- 3.1 TransactionAccount → TransactionGroup
SELECT 'TransactionAccount → TransactionGroup (TransactionGroupId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.TransactionAccount ta LEFT JOIN vp_prod_ops_transaction_account.TransactionGroup tg ON ta.TransactionGroupId = tg.Id WHERE tg.Id IS NULL AND ta.TransactionGroupId IS NOT NULL;

-- ============================================================
-- SECTION 4: FOLIO RELATIONSHIPS
-- ============================================================

-- 4.1 Folio → Reservation
SELECT 'Folio → Reservation (ReservationId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.Folio f LEFT JOIN vp_prod_ops_transaction_account.Reservation r ON f.ReservationId = r.Id WHERE r.Id IS NULL AND f.ReservationId IS NOT NULL;

-- ============================================================
-- SECTION 5: FIXED CHARGE RELATIONSHIPS
-- ============================================================

-- 5.1 FixedCharge → Reservation
SELECT 'FixedCharge → Reservation (ReservationId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.FixedCharge fc LEFT JOIN vp_prod_ops_transaction_account.Reservation r ON fc.ReservationId = r.Id WHERE r.Id IS NULL AND fc.ReservationId IS NOT NULL;

-- 5.2 FixedCharge → Folio
SELECT 'FixedCharge → Folio (FolioId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.FixedCharge fc LEFT JOIN vp_prod_ops_transaction_account.Folio f ON fc.FolioId = f.Id WHERE f.Id IS NULL AND fc.FolioId IS NOT NULL;

-- ============================================================
-- SECTION 6: E-INVOICE RELATIONSHIPS
-- ============================================================

-- 6.1 EInvoiceTransactionParty → EInvoiceSummary
SELECT 'EInvoiceTransactionParty → EInvoiceSummary (EInvoiceSummaryId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty etp LEFT JOIN vp_prod_ops_transaction_account.EInvoiceSummary es ON etp.EInvoiceSummaryId = es.Id WHERE es.Id IS NULL AND etp.EInvoiceSummaryId IS NOT NULL;

-- 6.2 EInvoiceTransactionParty → PostTransaction
SELECT 'EInvoiceTransactionParty → PostTransaction (PostTransactionId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty etp LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt ON etp.PostTransactionId = pt.Id WHERE pt.Id IS NULL AND etp.PostTransactionId IS NOT NULL;

-- ============================================================
-- SECTION 7: ROUTING RELATIONSHIPS
-- ============================================================

-- 7.1 RoutingInstruction → RoutingTransactionGroup
SELECT 'RoutingInstruction → RoutingTransactionGroup (RoutingTransactionGroupId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.RoutingInstruction ri LEFT JOIN vp_prod_ops_transaction_account.RoutingTransactionGroup rtg ON ri.RoutingTransactionGroupId = rtg.Id WHERE rtg.Id IS NULL AND ri.RoutingTransactionGroupId IS NOT NULL;

-- 7.2 RoutingTransactionGroup → RoutingTransactionGroup (ParentId - self-ref)
SELECT 'RoutingTransactionGroup → RoutingTransactionGroup (ParentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.RoutingTransactionGroup rtg LEFT JOIN vp_prod_ops_transaction_account.RoutingTransactionGroup parent ON rtg.ParentId = parent.Id WHERE parent.Id IS NULL AND rtg.ParentId IS NOT NULL;

-- ============================================================
-- SECTION 8: POS RELATIONSHIPS
-- ============================================================

-- 8.1 pos_transaction_ref → pos_transaction
SELECT 'pos_transaction_ref → pos_transaction (pos_transaction_id)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.pos_transaction_ref ptr LEFT JOIN vp_prod_ops_transaction_account.pos_transaction pt ON ptr.pos_transaction_id = pt.id WHERE pt.id IS NULL AND ptr.pos_transaction_id IS NOT NULL;

-- 8.2 pos_transaction_ref → PostTransaction
SELECT 'pos_transaction_ref → PostTransaction (post_transaction_id)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.pos_transaction_ref ptr LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt ON ptr.post_transaction_id = pt.Id WHERE pt.Id IS NULL AND ptr.post_transaction_id IS NOT NULL;

-- ============================================================
-- SECTION 9: POST TRANSACTION DETAIL RELATIONSHIPS
-- ============================================================

-- 9.1 post_transaction_gross_info → PostTransaction
SELECT 'post_transaction_gross_info → PostTransaction (PostTransactionId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.post_transaction_gross_info ptgi LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt ON ptgi.PostTransactionId = pt.Id WHERE pt.Id IS NULL AND ptgi.PostTransactionId IS NOT NULL;

-- 9.2 TransactionGenerates → PostTransaction
SELECT 'TransactionGenerates → PostTransaction (PostTransactionId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.TransactionGenerates tg LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt ON tg.PostTransactionId = pt.Id WHERE pt.Id IS NULL AND tg.PostTransactionId IS NOT NULL;

-- 9.3 PostTransactionInhouseInfo → PostTransaction
SELECT 'PostTransactionInhouseInfo → PostTransaction (PostTransactionId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo ptii LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt ON ptii.PostTransactionId = pt.Id WHERE pt.Id IS NULL AND ptii.PostTransactionId IS NOT NULL;

-- ============================================================
-- SECTION 10: AUTOMATION POSTING RELATIONSHIPS
-- ============================================================

-- 10.1 AutomationPostingActivity → FixedCharge
SELECT 'AutomationPostingActivity → FixedCharge (FixedChargeId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.AutomationPostingActivity apa LEFT JOIN vp_prod_ops_transaction_account.FixedCharge fc ON apa.FixedChargeId = fc.Id WHERE fc.Id IS NULL AND apa.FixedChargeId IS NOT NULL;

-- ============================================================
-- SECTION 11: FORECAST RELATIONSHIPS
-- ============================================================

-- 11.1 PostTransactionForecast → Reservation
SELECT 'PostTransactionForecast → Reservation (ReservationId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.PostTransactionForecast ptf LEFT JOIN vp_prod_ops_transaction_account.Reservation r ON ptf.ReservationId = r.Id WHERE r.Id IS NULL AND ptf.ReservationId IS NOT NULL;

-- 11.2 PostTransactionBlockingForecast → Reservation
SELECT 'PostTransactionBlockingForecast → Reservation (ReservationId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast ptbf LEFT JOIN vp_prod_ops_transaction_account.Reservation r ON ptbf.ReservationId = r.Id WHERE r.Id IS NULL AND ptbf.ReservationId IS NOT NULL;

-- ============================================================
-- SECTION 12: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 12.1 PostTransaction → pro_hotel (PropertyId)
SELECT 'PostTransaction → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_pms_property.pro_hotel h ON pt.PropertyId = h.id WHERE h.id IS NULL AND pt.PropertyId IS NOT NULL;

-- 12.2 Folio → pro_hotel (PropertyId)
SELECT 'Folio → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.Folio f LEFT JOIN vp_prod_pms_property.pro_hotel h ON f.PropertyId = h.id WHERE h.id IS NULL AND f.PropertyId IS NOT NULL;

-- 12.3 Reservation → pro_hotel (PropertyId)
SELECT 'Reservation → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.Reservation r LEFT JOIN vp_prod_pms_property.pro_hotel h ON r.PropertyId = h.id WHERE h.id IS NULL AND r.PropertyId IS NOT NULL;

-- 12.4 pos_transaction → pro_outlet (outlet_id)
SELECT 'pos_transaction → pro_outlet (outlet_id)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.pos_transaction pt LEFT JOIN vp_prod_pms_property.pro_outlet o ON pt.outlet_id = o.id WHERE o.id IS NULL AND pt.outlet_id IS NOT NULL;

-- 12.5 EInvoiceSummary → pro_hotel (PropertyId)
SELECT 'EInvoiceSummary → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_ops_transaction_account.EInvoiceSummary es LEFT JOIN vp_prod_pms_property.pro_hotel h ON es.PropertyId = h.id WHERE h.id IS NULL AND es.PropertyId IS NOT NULL;

-- ============================================================
-- SECTION 13: DATA QUALITY CHECKS
-- ============================================================

-- 13.1 PostTransaction State distribution
SELECT State, count(*) AS count FROM vp_prod_ops_transaction_account.PostTransaction GROUP BY State ORDER BY count DESC;

-- 13.2 PostTransaction IsVoid distribution
SELECT IsVoid, count(*) AS count FROM vp_prod_ops_transaction_account.PostTransaction GROUP BY IsVoid ORDER BY count DESC;

-- 13.3 PostTransaction TransactionType distribution
SELECT TransactionType, count(*) AS count FROM vp_prod_ops_transaction_account.PostTransaction GROUP BY TransactionType ORDER BY count DESC;

-- 13.4 PostTransaction date range
SELECT 'PostTransaction DateRange' AS metric, min(TransactionDate) AS min_date, max(TransactionDate) AS max_date, dateDiff('day', min_date, max_date) AS days_span FROM vp_prod_ops_transaction_account.PostTransaction;

-- 13.5 Folio Balance stats
SELECT 'Folio Balance Stats' AS metric, min(Balance) AS min_balance, max(Balance) AS max_balance, avg(Balance) AS avg_balance FROM vp_prod_ops_transaction_account.Folio WHERE Balance IS NOT NULL;

-- 13.6 TransactionAccount by AccountType
SELECT AccountType, count(*) AS count FROM vp_prod_ops_transaction_account.TransactionAccount GROUP BY AccountType ORDER BY count DESC;

-- 13.7 TransactionGroup count
SELECT count(*) AS total_transaction_groups FROM vp_prod_ops_transaction_account.TransactionGroup;

-- 13.8 pos_transaction date range
SELECT 'pos_transaction DateRange' AS metric, min(business_date) AS min_date, max(business_date) AS max_date, dateDiff('day', min_date, max_date) AS days_span FROM vp_prod_ops_transaction_account.pos_transaction;

-- 13.9 EInvoiceSummary by EInvoiceStatus
SELECT EInvoiceStatus, count(*) AS count FROM vp_prod_ops_transaction_account.EInvoiceSummary GROUP BY EInvoiceStatus ORDER BY count DESC;

-- 13.10 LoyaltyTransaction count
SELECT count(*) AS total_loyalty_transactions FROM vp_prod_ops_transaction_account.LoyaltyTransaction;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
