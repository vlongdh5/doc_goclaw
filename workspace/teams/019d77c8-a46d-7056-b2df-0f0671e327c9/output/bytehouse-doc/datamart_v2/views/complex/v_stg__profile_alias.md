# View: v_stg__profile_alias

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__profile_alias UUID 'fb79dbf1-9bd0-4d4a-9e33-3c435c6e5977'
(
    `reservation_id` String,
    `id` Nullable(String),
    `alias_name` Nullable(String),
    `profile_type` Nullable(String),
    `first_name` Nullable(String),
    `last_name` Nullable(String),
    `full_name` Nullable(String)
)
AS WITH
    reservation AS
    (
        SELECT ReservationId AS reservation_id
        FROM vp_prod_ops_front_office.Reservation
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            ReferenceId AS reference_id,
            ProfileType AS profile_type,
            FirstName AS first_name,
            LastName AS last_name,
            getFullName(LastName, FirstName) AS full_name
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    profile AS
    (
        SELECT
            Id AS id,
            AliasName AS alias_name,
            ProfileType AS profile_type
        FROM vp_prod_ops_pms_profile.Profile
    )
SELECT
    binToString(reservation.reservation_id) AS reservation_id,
    binToString(pms_profile.id) AS id,
    profile.alias_name AS alias_name,
    profile.profile_type AS profile_type,
    pms_profile.first_name AS first_name,
    pms_profile.last_name AS last_name,
    pms_profile.full_name AS full_name
FROM reservation
LEFT JOIN pms_profile ON (reservation.reservation_id = pms_profile.reservation_id) AND (pms_profile.profile_type IN ('Company', 'TravelAgent'))
LEFT JOIN profile ON pms_profile.reference_id = profile.id
LIMIT 1 BY pms_profile.id
```

## Metadata

- **Engine:** View
- **Columns:** 7
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:49
