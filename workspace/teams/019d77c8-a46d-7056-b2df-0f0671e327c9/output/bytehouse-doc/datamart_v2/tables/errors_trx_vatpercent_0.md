# Table: errors_trx_vatpercent_0

## DDL

```sql
CREATE TABLE datamart_v2.errors_trx_vatpercent_0 UUID 'e4cc981c-02d2-423c-87de-ad0263414c7f'
(
    `organization_id` Nullable(String),
    `property_id` String,
    `post_id` String,
    `tax_percentage` Nullable(Decimal(5, 2)),
    `created_at` Nullable(DateTime64(3)),
    `created_by` Nullable(String),
    `modified_at` Nullable(DateTime64(3)),
    `modified_by` Nullable(String),
    `state` Nullable(Int32),
    `Id` Nullable(String),
    `Amount` Nullable(Decimal(17, 2)),
    `ParentId` Nullable(String),
    `WrapperId` Nullable(String),
    `ReferenceId` Nullable(String),
    `UniqueReferenceId` Nullable(String),
    `CreatedAt` Nullable(DateTime64(3)),
    `ModifiedAt` Nullable(DateTime64(3)),
    `CreatedBy` Nullable(String),
    `State` Nullable(Int32),
    `TransactionAccountId` Nullable(String),
    `TransactionAccountCode` Nullable(String),
    `PostingText` Nullable(String),
    `ArticleId` Nullable(String),
    `ArticleCode` Nullable(String),
    `ArticleText` Nullable(String),
    `ReasonCode` Nullable(String),
    `FolioId` Nullable(String),
    `Quantity` Nullable(Int32),
    `ReservationId` Nullable(String),
    `AutomationPostingActivityId` Nullable(String),
    `TransactionType` Nullable(String),
    `VoidingReasonId` Nullable(String),
    `IsVoid` Nullable(Int8),
    `IncludeExclude` Nullable(Int32),
    `Price` Nullable(Decimal(17, 2)),
    `PropertyId` Nullable(String),
    `CategoryCode` Nullable(String),
    `OrganizationId` Nullable(String),
    `RoomId` Nullable(String),
    `RoomCode` Nullable(String),
    `RoomTypeId` Nullable(String),
    `RoomTypeCode` Nullable(String),
    `TransactionDate` Nullable(DateTime64(3)),
    `ReferenceText` Nullable(String),
    `CardNumber` Nullable(String),
    `ArNumber` Nullable(String),
    `PostTransactionNo` Nullable(Int64),
    `OriginalRoomNumber` Nullable(String),
    `OriginalConfirmationNumber` Nullable(String),
    `RoomNumber` Nullable(String),
    `ConfirmationNumber` Nullable(String),
    `Currency` Nullable(String),
    `OriginalCurrency` Nullable(String),
    `OriginalAmount` Nullable(Decimal(17, 2)),
    `IsDeposit` Nullable(Int8),
    `CashierId` Nullable(String),
    `CashierCode` Nullable(String),
    `CashierName` Nullable(String),
    `CategoryType` Nullable(String),
    `CashierClosurerId` Nullable(String),
    `IsWrapper` Nullable(Int8),
    `IsPayoff` Nullable(Int8),
    `IsExcludedVatFee` Nullable(Int8),
    `PackageInRateCode` Nullable(String),
    `RateCode` Nullable(String),
    `RateAmount` Nullable(Decimal(17, 2)),
    `TransactionChildType` Nullable(String),
    `TransactionReferenceType` Nullable(String),
    `TransactionRefId` Nullable(String),
    `Description` Nullable(String),
    `BusinessDate` Nullable(Date32),
    `CheckNo` Nullable(String),
    `OutletId` Nullable(String),
    `Shift` Nullable(String),
    `ReceiptNo` Nullable(String),
    `GroupId` Nullable(String),
    `RoomClassId` Nullable(String),
    `RoomClassCode` Nullable(String),
    `EInvoiceStatus` Nullable(Int8),
    `PostingSource` Nullable(String),
    `GenerateType` Nullable(String)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 81
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:15
