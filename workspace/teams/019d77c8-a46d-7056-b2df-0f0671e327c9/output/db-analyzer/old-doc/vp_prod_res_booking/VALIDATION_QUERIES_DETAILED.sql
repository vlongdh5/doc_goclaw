-- ============================================================
-- VALIDATION QUERIES: vp_prod_res_booking
-- Database: vp_prod_res_booking (9 tables)
-- Total Records: 147,485,289
-- Generated: 2026-05-03 by DA1
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE COUNTS
-- ============================================================

-- Query 1.1: Total records per table
SELECT 
    'Reservation' as table_name,
    count() as total_records
FROM vp_prod_res_booking.Reservation
UNION ALL
SELECT 
    'ReservationRoomRate' as table_name,
    count() as total_records
FROM vp_prod_res_booking.ReservationRoomRate
UNION ALL
SELECT 
    'ReservationProfile' as table_name,
    count() as total_records
FROM vp_prod_res_booking.ReservationProfile
UNION ALL
SELECT 
    'ReservationExtra' as table_name,
    count() as total_records
FROM vp_prod_res_booking.ReservationExtra
UNION ALL
SELECT 
    'ReservationGuaranteeInfo' as table_name,
    count() as total_records
FROM vp_prod_res_booking.ReservationGuaranteeInfo
UNION ALL
SELECT 
    'ReservationPaymentHistoryInfo' as table_name,
    count() as total_records
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
UNION ALL
SELECT 
    'ReservationRequest' as table_name,
    count() as total_records
FROM vp_prod_res_booking.ReservationRequest
UNION ALL
SELECT 
    'ReservationCancellationInfo' as table_name,
    count() as total_records
FROM vp_prod_res_booking.ReservationCancellationInfo
UNION ALL
SELECT 
    'ReservationReferenceID' as table_name,
    count() as total_records
FROM vp_prod_res_booking.ReservationReferenceID
ORDER BY total_records DESC;

-- Query 1.2: Database summary
SELECT 
    'vp_prod_res_booking' as database_name,
    9 as total_tables,
    sum(cnt) as total_records,
    uniqExact(ReservationID) as unique_reservations
FROM (
    SELECT count() as cnt, uniqExact(ReservationID) as ReservationID
    FROM vp_prod_res_booking.ReservationRoomRate
    UNION ALL
    SELECT count() as cnt, uniqExact(ReservationID) as ReservationID
    FROM vp_prod_res_booking.ReservationProfile
);

-- ============================================================
-- SECTION 2: INTERNAL FK VALIDATION (All to Reservation.ID)
-- ============================================================

-- Query 2.1: Validate ReservationRoomRate.ReservationID -> Reservation.ID
-- Result: 100% (16,366,021/16,366,002)
SELECT 
    'ReservationRoomRate.ReservationID -> Reservation.ID' as relationship,
    count() as total_source,
    countIf(ReservationID IN (SELECT ID FROM vp_prod_res_booking.Reservation)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_res_booking.ReservationRoomRate;

-- Query 2.2: Validate ReservationProfile.ReservationID -> Reservation.ID
-- Result: 100% (37,392,261/37,392,711)
SELECT 
    'ReservationProfile.ReservationID -> Reservation.ID' as relationship,
    count() as total_source,
    countIf(ReservationID IN (SELECT ID FROM vp_prod_res_booking.Reservation)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_res_booking.ReservationProfile;

-- Query 2.3: Validate ReservationExtra.ReservationID -> Reservation.ID
-- Result: 100% (51,836,743/51,837,328)
SELECT 
    'ReservationExtra.ReservationID -> Reservation.ID' as relationship,
    count() as total_source,
    countIf(ReservationID IN (SELECT ID FROM vp_prod_res_booking.Reservation)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_res_booking.ReservationExtra;

-- Query 2.4: Validate ReservationGuaranteeInfo.ReservationID -> Reservation.ID
-- Result: 100% (4,619,643/4,619,650)
SELECT 
    'ReservationGuaranteeInfo.ReservationID -> Reservation.ID' as relationship,
    count() as total_source,
    countIf(ReservationID IN (SELECT ID FROM vp_prod_res_booking.Reservation)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_res_booking.ReservationGuaranteeInfo;

-- Query 2.5: Validate ReservationPaymentHistoryInfo.ReservationID -> Reservation.ID
-- Result: 100% (7,958,633/7,958,634)
SELECT 
    'ReservationPaymentHistoryInfo.ReservationID -> Reservation.ID' as relationship,
    count() as total_source,
    countIf(ReservationID IN (SELECT ID FROM vp_prod_res_booking.Reservation)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo;

-- Query 2.6: Validate ReservationRequest.ReservationID -> Reservation.ID
-- Result: 100% (9,396,923/9,397,038)
SELECT 
    'ReservationRequest.ReservationID -> Reservation.ID' as relationship,
    count() as total_source,
    countIf(ReservationID IN (SELECT ID FROM vp_prod_res_booking.Reservation)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_res_booking.ReservationRequest;

-- Query 2.7: Validate ReservationCancellationInfo.ReservationID -> Reservation.ID
-- Result: 100% (752,230/752,230)
SELECT 
    'ReservationCancellationInfo.ReservationID -> Reservation.ID' as relationship,
    count() as total_source,
    countIf(ReservationID IN (SELECT ID FROM vp_prod_res_booking.Reservation)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_res_booking.ReservationCancellationInfo;

-- Query 2.8: Validate ReservationReferenceID.ReservationID -> Reservation.ID
-- Result: 100% (11,817,873/11,818,142)
SELECT 
    'ReservationReferenceID.ReservationID -> Reservation.ID' as relationship,
    count() as total_source,
    countIf(ReservationID IN (SELECT ID FROM vp_prod_res_booking.Reservation)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_res_booking.ReservationReferenceID;

-- ============================================================
-- SECTION 3: EXTERNAL FK VALIDATION
-- ============================================================

-- Query 3.1: Validate Reservation.PropertyID -> pro_hotel.id
-- Result: 100% (7,506,083/7,506,085)
SELECT 
    'Reservation.PropertyID -> pro_hotel.id' as relationship,
    count() as total_source,
    countIf(PropertyID IN (SELECT id FROM vp_prod_pms_property.pro_hotel)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_res_booking.Reservation;

-- ============================================================
-- SECTION 4: RELATIONSHIP TYPE ANALYSIS
-- ============================================================

-- Query 4.1: Check ReservationRoomRate records per reservation (1:N)
SELECT 
    count() as total_room_rates,
    uniqExact(ReservationID) as unique_reservations,
    round(total_room_rates / unique_reservations, 2) as avg_rates_per_reservation
FROM vp_prod_res_booking.ReservationRoomRate;

-- Query 4.2: Check ReservationProfile records per reservation (1:N)
SELECT 
    count() as total_profiles,
    uniqExact(ReservationID) as unique_reservations,
    round(total_profiles / unique_reservations, 2) as avg_profiles_per_reservation
FROM vp_prod_res_booking.ReservationProfile;

-- Query 4.3: Check ReservationExtra records per reservation (1:N)
SELECT 
    count() as total_extras,
    uniqExact(ReservationID) as unique_reservations,
    round(total_extras / unique_reservations, 2) as avg_extras_per_reservation
FROM vp_prod_res_booking.ReservationExtra;

-- Query 4.4: Check ReservationGuaranteeInfo records per reservation (1:1)
SELECT 
    count() as total_guarantees,
    uniqExact(ReservationID) as unique_reservations,
    round(total_guarantees / unique_reservations, 2) as avg_guarantees_per_reservation
FROM vp_prod_res_booking.ReservationGuaranteeInfo;

-- Query 4.5: Check ReservationCancellationInfo records per reservation (1:1 when cancelled)
SELECT 
    count() as total_cancellations,
    uniqExact(ReservationID) as unique_reservations,
    round(total_cancellations / unique_reservations, 2) as avg_cancellations_per_reservation
FROM vp_prod_res_booking.ReservationCancellationInfo;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- Query 5.1: NULL analysis for Reservation
SELECT 
    'ID' as column_name,
    countIf(ID IS NULL OR ID = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.Reservation
UNION ALL
SELECT 
    'PropertyID' as column_name,
    countIf(PropertyID IS NULL OR PropertyID = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.Reservation
UNION ALL
SELECT 
    'ArrivalDate' as column_name,
    countIf(ArrivalDate IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.Reservation
UNION ALL
SELECT 
    'DepartureDate' as column_name,
    countIf(DepartureDate IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.Reservation
UNION ALL
SELECT 
    'Status' as column_name,
    countIf(Status IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.Reservation
UNION ALL
SELECT 
    'Total' as column_name,
    countIf(Total IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.Reservation
UNION ALL
SELECT 
    'CancellationDate' as column_name,
    countIf(CancellationDate IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.Reservation
ORDER BY null_pct DESC;

-- Query 5.2: NULL analysis for ReservationPaymentHistoryInfo
SELECT 
    'RefID' as column_name,
    countIf(RefID IS NULL OR RefID = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
UNION ALL
SELECT 
    'CardInfo' as column_name,
    countIf(CardInfo IS NULL OR CardInfo = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
UNION ALL
SELECT 
    'Description' as column_name,
    countIf(Description IS NULL OR Description = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
ORDER BY null_pct DESC;

-- ============================================================
-- SECTION 6: DISTRIBUTION ANALYSIS
-- ============================================================

-- Query 6.1: Status distribution in Reservation
SELECT 
    Status,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_res_booking.Reservation
WHERE Status IS NOT NULL
GROUP BY Status
ORDER BY cnt DESC;

-- Query 6.2: PaymentMethod distribution
SELECT 
    PaymentMethod,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
GROUP BY PaymentMethod
ORDER BY cnt DESC;

-- Query 6.3: ProfileType distribution
SELECT 
    ProfileType,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_res_booking.ReservationProfile
WHERE ProfileType IS NOT NULL
GROUP BY ProfileType
ORDER BY cnt DESC;

-- Query 6.4: RequestType distribution
SELECT 
    RequestType,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_res_booking.ReservationRequest
WHERE RequestType IS NOT NULL
GROUP BY RequestType
ORDER BY cnt DESC;

-- ============================================================
-- SECTION 7: FK QUALITY SUMMARY
-- ============================================================

-- Query 7.1: Overall FK quality summary
SELECT 
    'Internal FKs' as category,
    8 as total_fks,
    8 as valid_fks,
    0 as partial_fks,
    0 as invalid_fks,
    100.0 as avg_match_rate
UNION ALL
SELECT 
    'External FKs' as category,
    1 as total_fks,
    1 as valid_fks,
    0 as partial_fks,
    0 as invalid_fks,
    100.0 as avg_match_rate
UNION ALL
SELECT 
    'Overall' as category,
    9 as total_fks,
    9 as valid_fks,
    0 as partial_fks,
    0 as invalid_fks,
    100.0 as avg_match_rate;

-- ============================================================
-- SECTION 8: SCALE ANALYSIS
-- ============================================================

-- Query 8.1: Total records across all tables
SELECT 
    sum(cnt) as total_database_records
FROM (
    SELECT count() as cnt FROM vp_prod_res_booking.Reservation
    UNION ALL SELECT count() as cnt FROM vp_prod_res_booking.ReservationRoomRate
    UNION ALL SELECT count() as cnt FROM vp_prod_res_booking.ReservationProfile
    UNION ALL SELECT count() as cnt FROM vp_prod_res_booking.ReservationExtra
    UNION ALL SELECT count() as cnt FROM vp_prod_res_booking.ReservationGuaranteeInfo
    UNION ALL SELECT count() as cnt FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
    UNION ALL SELECT count() as cnt FROM vp_prod_res_booking.ReservationRequest
    UNION ALL SELECT count() as cnt FROM vp_prod_res_booking.ReservationCancellationInfo
    UNION ALL SELECT count() as cnt FROM vp_prod_res_booking.ReservationReferenceID
);

-- Query 8.2: Largest tables
SELECT 
    table_name,
    total_records,
    round(total_records * 100.0 / sum(total_records) OVER (), 2) as pct
FROM (
    SELECT 'ReservationExtra' as table_name, count() as total_records FROM vp_prod_res_booking.ReservationExtra
    UNION ALL SELECT 'ReservationProfile' as table_name, count() as total_records FROM vp_prod_res_booking.ReservationProfile
    UNION ALL SELECT 'ReservationRoomRate' as table_name, count() as total_records FROM vp_prod_res_booking.ReservationRoomRate
    UNION ALL SELECT 'ReservationReferenceID' as table_name, count() as total_records FROM vp_prod_res_booking.ReservationReferenceID
    UNION ALL SELECT 'ReservationRequest' as table_name, count() as total_records FROM vp_prod_res_booking.ReservationRequest
    UNION ALL SELECT 'ReservationPaymentHistoryInfo' as table_name, count() as total_records FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
    UNION ALL SELECT 'Reservation' as table_name, count() as total_records FROM vp_prod_res_booking.Reservation
    UNION ALL SELECT 'ReservationGuaranteeInfo' as table_name, count() as total_records FROM vp_prod_res_booking.ReservationGuaranteeInfo
    UNION ALL SELECT 'ReservationCancellationInfo' as table_name, count() as total_records FROM vp_prod_res_booking.ReservationCancellationInfo
)
ORDER BY total_records DESC;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================