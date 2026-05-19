# View: v_stg__profile_total_tmp

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__profile_total_tmp UUID '7f66d7f4-0e22-45d2-9db7-50918243f5e3'
(
    `id` String,
    `profile_no` Nullable(Int64),
    `first_name` Nullable(String),
    `last_name` Nullable(String),
    `full_name` Nullable(String),
    `full_name_en` Nullable(String),
    `full_name_vn` Nullable(String),
    `id_card_number` Nullable(String),
    `address` Nullable(String),
    `address1` Nullable(String),
    `title` Nullable(String),
    `nationality` Nullable(String),
    `email` Nullable(String),
    `phone_number` Nullable(String),
    `id_card_issued_date` Nullable(Date32),
    `id_card_issued_place` Nullable(String),
    `dob` Nullable(Date32),
    `gender` Nullable(String),
    `country_code` Nullable(String),
    `vip_level` Nullable(String),
    `id_card_expired_date` Nullable(Date32),
    `id_card_type` String,
    `pearl_club_id` Nullable(String)
)
AS WITH
    profile AS
    (
        SELECT
            Id AS id,
            ProfileNo AS profile_no,
            FirstName AS first_name,
            LastName AS last_name,
            FullName AS full_name,
            IdCardNumber AS id_card_number,
            Address AS address,
            Address1 AS address1,
            Title AS title,
            NationalityCode AS nationality_code,
            Email AS email,
            PhoneNumber AS phone_number,
            IdCardIssuedDate AS id_card_issued_date,
            IdCardIssuedPlace AS id_card_issued_place,
            Dob AS dob,
            Gender AS gender,
            CountryCode AS country_code,
            VipLevel AS vip_level,
            IdCardExpiredDate AS id_card_expired_date,
            IdCardType AS id_card_type,
            pearlClubId AS pearl_club_id
        FROM vp_prod_ops_pms_profile.Profile
    ),
    pro_country AS
    (
        SELECT
            code,
            nationality
        FROM vp_prod_pms_property.pro_country
    )
SELECT
    profile.id AS id,
    profile.profile_no AS profile_no,
    profile.first_name AS first_name,
    profile.last_name AS last_name,
    profile.full_name AS full_name,
    profile.full_name AS full_name_en,
    profile.full_name AS full_name_vn,
    profile.id_card_number AS id_card_number,
    profile.address AS address,
    profile.address1 AS address1,
    profile.title AS title,
    coalesce(pro_country.nationality, profile.nationality_code) AS nationality,
    profile.email AS email,
    profile.phone_number AS phone_number,
    profile.id_card_issued_date AS id_card_issued_date,
    profile.id_card_issued_place AS id_card_issued_place,
    profile.dob AS dob,
    profile.gender AS gender,
    profile.country_code AS country_code,
    profile.vip_level AS vip_level,
    profile.id_card_expired_date AS id_card_expired_date,
    multiIf(id_card_type = 'PASSPORT_NUMBER', 'Hộ chiếu', id_card_type = 'passport-number', 'Hộ chiếu', id_card_type = 'birth-certificate-number', 'Giấy tờ khác', id_card_type = 'BIRTH_CERCATE', 'Giấy tờ khác', id_card_type = 'unknown', 'Giấy tờ khác', id_card_type = 'UNKNOWN', 'Giấy tờ khác', id_card_type = 'BL', 'Giấy bảo lãnh', id_card_type = 'DRIVER_LICENSE', 'Giấy phép lái xe', id_card_type = 'driver-license', 'Giấy phép lái xe', id_card_type = 'DOCUMENT_IDENTIFICATION_NUMBER', 'Căn cước công dân', id_card_type = 'document-identification-number', 'Căn cước công dân', 'Giấy tờ khác') AS id_card_type,
    profile.pearl_club_id AS pearl_club_id
FROM profile
LEFT JOIN pro_country ON profile.nationality_code = pro_country.code
```

## Metadata

- **Engine:** View
- **Columns:** 23
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:49
