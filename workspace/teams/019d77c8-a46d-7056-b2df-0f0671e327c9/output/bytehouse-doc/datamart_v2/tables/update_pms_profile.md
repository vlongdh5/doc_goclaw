# Table: update_pms_profile

## DDL

```sql
CREATE TABLE datamart_v2.update_pms_profile UUID 'a4809e0e-0ccb-4831-88b7-920cc638ce6e'
(
    `Id` String,
    `ReferenceId` String,
    `FirstName` String,
    `LastName` String,
    `Email` Nullable(String),
    `Phone` Nullable(String),
    `ProfileType` String,
    `ProfileTree` String,
    `Status` String,
    `AccountReceivableId` String,
    `AccountReceivableCode` Nullable(String),
    `ParentId` String,
    `CreatedAt` DateTime,
    `ModifiedAt` DateTime,
    `CreatedBy` String,
    `PropertyId` String,
    `OrganizationId` String,
    `TaxCode` Nullable(String),
    `TaxAddress` Nullable(String),
    `Address` Nullable(String),
    `Address1` String,
    `Address2` String,
    `Title` Nullable(String),
    `Dob` String,
    `IdCardNumber` Nullable(String),
    `IdCardImageFront` Nullable(String),
    `IdCardImageBack` Nullable(String),
    `IdCardExpires` String,
    `IdDateOfIssue` String,
    `IdCardType` String,
    `ZipCode` String,
    `CityCode` Nullable(String),
    `City` Nullable(String),
    `Gender` String,
    `SalesforceId` String,
    `Avatar` Nullable(String),
    `CountryCode` Nullable(String),
    `Country` Nullable(String),
    `Description` Nullable(String),
    `Nationality` Nullable(String),
    `VinIdNumber` String,
    `VipCode` Nullable(String),
    `ReservationId` String,
    `IsVerified` String,
    `PostalCode` Nullable(String),
    `Website` String,
    `VipLevel` Nullable(String),
    `PhoneCountryCode` String,
    `FaceId` String,
    `CardSerial` String,
    `Preference` Map(String, String),
    `ProfileNo` String,
    `DcId` String,
    `ModifiedBy` String,
    `VinGroupId` String,
    `PearlClubId` Nullable(String),
    `IdCardIssuedPlace` Nullable(String)
)
ENGINE = CnchMergeTree
PRIMARY KEY Id
ORDER BY Id
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
COMMENT 'update pms profile 31122025 - 01012025'
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 57
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:25
