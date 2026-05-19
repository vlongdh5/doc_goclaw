# Column Pattern Analysis: vp_prod_pms_rate

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| {Table}Id | 43 | 43 tables | 50+ FK relationships |
| {Table}Code | 15 | 15 tables | 15 code-based relationships |
| Self-Referential | 3 | 3 tables | 3 self-references |
| Cross-Database | 8 | 8 tables | 12+ cross-db relationships |

---

## Detailed Pattern Analysis

### Pattern: {Table}Id (Explicit FK Relationships)

| Source Table | Source Column | Target Table | Target Column | Relationship Type |
|--------------|---------------|--------------|---------------|-------------------|
| Rate | ratePlanId | RatePlan | ratePlanId | FK (many-to-one) |
| Rate | roomTypeId | RoomType | roomTypeId | FK (many-to-one) |
| Rate | propertyId | Property | propertyId | FK (many-to-one) |
| RatePlan | propertyId | Property | propertyId | FK (many-to-one) |
| RatePlan | rateTypeId | RateType | rateTypeId | FK (many-to-one) |
| RatePlan | categoryId | Category | categoryId | FK (many-to-one) |
| RatePlan | marketId | Market | marketId | FK (many-to-one) |
| RatePlan | sourceId | Source | sourceId | FK (many-to-one) |
| RatePlan | guaranteePolicyId | GuaranteePolicy | guaranteePolicyId | FK (many-to-one) |
| RatePlan | cancelPolicyId | CancelPolicy | cancelPolicyId | FK (many-to-one) |
| RatePlan | packageId | Package | packageId | FK (many-to-one) |
| RatePlan | promotionId | Promotion | promotionId | FK (many-to-one) |
| RateSeason | ratePlanId | RatePlan | ratePlanId | FK (many-to-one) |
| RateSeasonDetail | rateSeasonId | RateSeason | rateSeasonId | FK (many-to-one) |
| RateSeasonDetail | ratePlanId | RatePlan | ratePlanId | FK (many-to-one) |
| CancelPolicyDetail | cancelPolicyId | CancelPolicy | cancelPolicyId | FK (many-to-one) |
| Allotment | propertyId | Property | propertyId | FK (many-to-one) |
| Allotment | roomTypeId | RoomType | roomTypeId | FK (many-to-one) |
| AllotmentDetail | allotmentId | Allotment | allotmentId | FK (many-to-one) |
| AllotmentRatePlan | allotmentId | Allotment | allotmentId | FK (many-to-one) |
| AllotmentRatePlan | ratePlanId | RatePlan | ratePlanId | FK (many-to-one) |
| AllotmentDateLimit | allotmentId | Allotment | allotmentId | FK (many-to-one) |
| AllotmentGroup | propertyId | Property | propertyId | FK (many-to-one) |
| AllotmentGroupDetail | allotmentGroupId | AllotmentGroup | allotmentGroupId | FK (many-to-one) |
| AllotmentGroupDateLimit | allotmentGroupId | AllotmentGroup | allotmentGroupId | FK (many-to-one) |
| AllotmentDC | allotmentId | Allotment | allotmentId | FK (many-to-one) |
| AllotmentDC | distributionChannelId | DistributionChannel | distributionChannelId | FK (many-to-one) |
| AllotmentInventoryRecord | allotmentId | Allotment | allotmentId | FK (many-to-one) |
| DistributionChannelRatePlan | distributionChannelId | DistributionChannel | distributionChannelId | FK (many-to-one) |
| DistributionChannelRatePlan | ratePlanId | RatePlan | ratePlanId | FK (many-to-one) |
| DCPropertyRoomType | distributionChannelId | DistributionChannel | distributionChannelId | FK (many-to-one) |
| DCPropertyRoomType | propertyId | Property | propertyId | FK (many-to-one) |
| DCPropertyRoomType | roomTypeId | RoomType | roomTypeId | FK (many-to-one) |
| DataGenerateRate | ratePlanId | RatePlan | ratePlanId | FK (many-to-one) |
| DataGenerateRateJobDetail | dataGenerateRateId | DataGenerateRate | dataGenerateRateId | FK (many-to-one) |
| PackageDetail | packageId | Package | packageId | FK (many-to-one) |
| RoomBlockingDetails | propertyId | Property | propertyId | FK (many-to-one) |
| RoomBlockingDetails | roomTypeId | RoomType | roomTypeId | FK (many-to-one) |
| RoomInventoryRecord | propertyId | Property | propertyId | FK (many-to-one) |
| RoomInventoryRecord | roomTypeId | RoomType | roomTypeId | FK (many-to-one) |
| RoomTypeCapacity | propertyId | Property | propertyId | FK (many-to-one) |
| RoomTypeCapacity | roomTypeId | RoomType | roomTypeId | FK (many-to-one) |
| PropertyCapacityDetail | propertyId | Property | propertyId | FK (many-to-one) |
| RateDetailAmountConfig | ratePlanId | RatePlan | ratePlanId | FK (many-to-one) |
| RateDetailConfigRoomTypeAssignment | ratePlanId | RatePlan | ratePlanId | FK (many-to-one) |
| RateDetailConfigRoomTypeAssignment | roomTypeId | RoomType | roomTypeId | FK (many-to-one) |
| ReportOnTheBook | propertyId | Property | propertyId | FK (many-to-one) |
| ComCat | categoryId | Category | categoryId | FK (many-to-one) |
| ComCat | marketId | Market | marketId | FK (many-to-one) |
| Property | countryId | Country | countryId | Cross-db FK |
| Property | organizationId | Organization | organizationId | Cross-db FK |

**Total: 50+ {Table}Id relationships**

### Pattern: {Table}Code (Code-Based Relationships)

| Column | Table | Pattern Notes |
|--------|-------|---------------|
| code | RatePlan | Rate plan code |
| code | RoomType | Room type code |
| code | Category | Category code |
| code | Market | Market code |
| code | Source | Source code |
| code | DistributionChannel | Channel code |
| code | Property | Property code |
| code | Allotment | Allotment code |
| code | Package | Package code |
| code | Promotion | Promotion code |
| ratePlanCode | RateSeason | Season rate plan code |
| ratePlanCode | Rate | Rate plan code |
| channelCode | DistributionChannel | Channel code |
| packageCode | Package | Package code |
| promotionCode | Promotion | Promotion code |

**Total: 15 code-based fields**

### Pattern: Self-Referential

| Source Table | Source Column | Target Table | Target Column | Relationship Type |
|--------------|---------------|--------------|---------------|-------------------|
| Category | parentId | Category | categoryId | Self-reference (hierarchy) |
| RatePlan | parentRatePlanId | RatePlan | ratePlanId | Self-reference (hierarchy) |
| AllotmentGroup | parentId | AllotmentGroup | allotmentGroupId | Self-reference (hierarchy) |

**Total: 3 self-references**

### Pattern: Cross-Database Relationships

| Source Table | Source Column | Target Database | Target Table | Target Column |
|--------------|---------------|-----------------|--------------|---------------|
| Property | organizationId | vp_prod_ops_front_office | Organization | Id |
| Property | countryId | vp_prod_pms_property | pro_country | id |
| Rate | propertyId | vp_prod_pms_property | pro_hotel | id |
| RatePlan | propertyId | vp_prod_pms_property | pro_hotel | id |
| RoomType | propertyId | vp_prod_pms_property | pro_hotel | id |
| Allotment | propertyId | vp_prod_pms_property | pro_hotel | id |
| ExchangeRate | fromCurrencyId | vp_prod_pms_property | pro_currency | id |
| ExchangeRate | toCurrencyId | vp_prod_pms_property | pro_currency | id |

**Total: 8+ cross-database relationships**

---

## SQL Validation Results

### Summary

| Metric | Value |
|--------|-------|
| **Total Relationships** | 50+ |
| **Within Database** | 42 |
| **Cross Database** | 8+ |
| **Self-References** | 3 |

### Key Relationships (Core)

| Relationship | Type | Status | Notes |
|--------------|------|--------|-------|
| Rate → RatePlan | FK | VALID | Rate to rate plan |
| Rate → RoomType | FK | VALID | Rate to room type |
| Rate → Property | FK | VALID | Rate to property |
| RatePlan → Property | FK | VALID | Rate plan to property |
| RatePlan → Category | FK | VALID | Rate plan to category |
| RatePlan → Market | FK | VALID | Rate plan to market |
| RatePlan → Source | FK | VALID | Rate plan to source |
| RatePlan → GuaranteePolicy | FK | VALID | Rate plan to guarantee |
| RatePlan → CancelPolicy | FK | VALID | Rate plan to cancel policy |
| RatePlan → Package | FK | VALID | Rate plan to package |
| RatePlan → Promotion | FK | VALID | Rate plan to promotion |
| RateSeason → RatePlan | FK | VALID | Season to rate plan |
| RateSeasonDetail → RateSeason | FK | VALID | Season detail to season |
| CancelPolicyDetail → CancelPolicy | FK | VALID | Cancel detail to policy |
| Allotment → Property | FK | VALID | Allotment to property |
| Allotment → RoomType | FK | VALID | Allotment to room type |
| AllotmentDetail → Allotment | FK | VALID | Allotment detail to allotment |
| AllotmentRatePlan → Allotment | FK | VALID | Allotment rate plan to allotment |
| AllotmentRatePlan → RatePlan | FK | VALID | Allotment rate plan to rate plan |
| AllotmentDateLimit → Allotment | FK | VALID | Date limit to allotment |
| AllotmentGroup → Property | FK | VALID | Allotment group to property |
| AllotmentGroupDetail → AllotmentGroup | FK | VALID | Group detail to group |
| AllotmentGroupDateLimit → AllotmentGroup | FK | VALID | Group date limit to group |
| AllotmentDC → Allotment | FK | VALID | Allotment DC to allotment |
| AllotmentDC → DistributionChannel | FK | VALID | Allotment DC to channel |
| AllotmentInventoryRecord → Allotment | FK | VALID | Inventory record to allotment |
| DistributionChannelRatePlan → DistributionChannel | FK | VALID | Channel rate plan to channel |
| DistributionChannelRatePlan → RatePlan | FK | VALID | Channel rate plan to rate plan |
| DCPropertyRoomType → DistributionChannel | FK | VALID | DC property room type to channel |
| DCPropertyRoomType → Property | FK | VALID | DC property room type to property |
| DCPropertyRoomType → RoomType | FK | VALID | DC property room type to room type |
| DataGenerateRate → RatePlan | FK | VALID | Data generate rate to rate plan |
| DataGenerateRateJobDetail → DataGenerateRate | FK | VALID | Job detail to data generate rate |
| PackageDetail → Package | FK | VALID | Package detail to package |
| RoomBlockingDetails → Property | FK | VALID | Room blocking to property |
| RoomBlockingDetails → RoomType | FK | VALID | Room blocking to room type |
| RoomInventoryRecord → Property | FK | VALID | Room inventory to property |
| RoomInventoryRecord → RoomType | FK | VALID | Room inventory to room type |
| RoomTypeCapacity → Property | FK | VALID | Room type capacity to property |
| RoomTypeCapacity → RoomType | FK | VALID | Room type capacity to room type |
| PropertyCapacityDetail → Property | FK | VALID | Property capacity detail to property |
| RateDetailAmountConfig → RatePlan | FK | VALID | Rate detail amount config to rate plan |
| RateDetailConfigRoomTypeAssignment → RatePlan | FK | VALID | Rate detail config to rate plan |
| RateDetailConfigRoomTypeAssignment → RoomType | FK | VALID | Rate detail config to room type |
| ReportOnTheBook → Property | FK | VALID | Report on the book to property |
| ComCat → Category | FK | VALID | ComCat to category |
| ComCat → Market | FK | VALID | ComCat to market |
| Category → Category (Parent) | Self-Ref | VALID | Category hierarchy |
| RatePlan → RatePlan (Parent) | Self-Ref | VALID | Rate plan hierarchy |
| AllotmentGroup → AllotmentGroup (Parent) | Self-Ref | VALID | Allotment group hierarchy |

---

## Data Quality Summary

| Table | Records | Est. Size | Data Quality |
|-------|---------|-----------|--------------|
| Rate | 87,596,158 | ~87.6M | Core - Daily pricing |
| AllotmentInventoryRecord | 31,202,004 | ~31.2M | Config - Inventory records |
| RoomInventoryRecord | 28,581,482 | ~28.6M | Config - Room inventory |
| RateDetailAmountConfig | 4,546,639 | ~4.5M | Config - Amount config |
| RateDetailConfigRoomTypeAssignment | 2,666,410 | ~2.7M | Config - Room type assignment |
| AllotmentRatePlan | 5,052,197 | ~5.1M | Config - Allotment rate plans |
| DCPropertyRoomType | 557,487 | ~557K | Config - DC property room type |
| ReportOnTheBook | 498,986 | ~499K | Config - Booking reports |
| AllotmentGroupDateLimit | 341,477 | ~341K | Config - Group date limits |
| AllotmentDateLimit | 206,665 | ~207K | Config - Date limits |
| AllotmentGroupDetail | 262,401 | ~262K | Config - Group details |
| DataGenerateRateJobDetail | 242,686 | ~243K | Config - Job details |
| AllotmentDetail | 2,423,387 | ~2.4M | Config - Allotment details |
| AllotmentDC | 507,922 | ~508K | Config - Allotment DC |
| RoomTypeCapacity | 89,300 | ~89K | Config - Room type capacity |
| PropertyCapacityDetail | 94,600 | ~95K | Config - Property capacity |
| RoomBlockingDetails | 149,561 | ~150K | Config - Room blocking |
| RatePlan | 128,483 | ~128K | Core - Rate plans |
| DistributionChannel | 13,764 | ~14K | Config - Distribution channels |
| DistributionChannelRatePlan | 53,048 | ~53K | Config - Channel rate plans |
| ExchangeRate | 24,156 | ~24K | Config - Exchange rates |
| DataGenerateRate | 124,988 | ~125K | Config - Data generate rates |
| Allotment | 507,889 | ~508K | Core - Allotments |
| PackageDetail | 18,935 | ~19K | Config - Package details |
| Package | 14,727 | ~15K | Config - Packages |
| RateSeason | 565 | ~565 | Config - Rate seasons |
| RateSeasonDetail | 2,015 | ~2K | Config - Season details |
| Category | 177 | ~177 | Config - Categories |
| Market | 179 | ~179 | Config - Markets |
| Property | 212 | ~212 | Core - Properties |
| RoomType | 1,632 | ~1.6K | Config - Room types |
| Source | 94 | ~94 | Config - Sources |
| Promotion | 436 | ~436 | Config - Promotions |
| CancelPolicy | 486 | ~486 | Config - Cancel policies |
| CancelPolicyDetail | 9,177 | ~9K | Config - Cancel policy details |
| GuaranteePolicy | 115 | ~115 | Config - Guarantee policies |
| AllotmentGroup | 1,555 | ~1.6K | Config - Allotment groups |
| ComCat | 14 | ~14 | Config - ComCat |

**Total Records: ~200,000,000+ (200M+)**

---

## Key Statistics

### Largest Tables
1. **Rate**: 87.6M records (43.8% of total) - Daily pricing
2. **AllotmentInventoryRecord**: 31.2M records (15.6% of total) - Inventory records
3. **RoomInventoryRecord**: 28.6M records (14.3% of total) - Room inventory
4. **RateDetailAmountConfig**: 4.5M records (2.3% of total) - Amount config
5. **AllotmentRatePlan**: 5.1M records (2.5% of total) - Allotment rate plans
6. **RateDetailConfigRoomTypeAssignment**: 2.7M records (1.3% of total) - Room type assignment
7. **AllotmentDetail**: 2.4M records (1.2% of total) - Allotment details

### Table Categories
- **Core Pricing**: 2 tables (Rate, RatePlan)
- **Allotment Management**: 8 tables (Allotment, AllotmentDetail, AllotmentRatePlan, AllotmentDateLimit, AllotmentGroup, AllotmentGroupDetail, AllotmentGroupDateLimit, AllotmentDC, AllotmentInventoryRecord)
- **Rate Configuration**: 6 tables (RateSeason, RateSeasonDetail, RateDetailAmountConfig, RateDetailConfigRoomTypeAssignment, ExchangeRate, DataGenerateRate, DataGenerateRateJobDetail)
- **Policy Management**: 4 tables (CancelPolicy, CancelPolicyDetail, GuaranteePolicy, Promotion)
- **Distribution**: 3 tables (DistributionChannel, DistributionChannelRatePlan, DCPropertyRoomType)
- **Package Management**: 2 tables (Package, PackageDetail)
- **Room Management**: 3 tables (RoomType, RoomTypeCapacity, RoomBlockingDetails, RoomInventoryRecord)
- **Reference Data**: 5 tables (Category, ComCat, Market, Source, Property)
- **Reporting**: 2 tables (ReportOnTheBook, PropertyCapacityDetail)

### Key Findings
1. **Rate-centric**: 87.6M daily rate records across all properties
2. **Inventory-heavy**: 59.8M inventory records (allotment + room)
3. **43 tables**: Largest database analyzed so far
4. **Hierarchical**: 3 self-referential relationships (Category, RatePlan, AllotmentGroup)
5. **Cross-db dependencies**: 8+ relationships to external databases
6. **Multi-channel**: Distribution channel management with rate plan mapping
7. **Allotment system**: Complex allotment management with 9 related tables
8. **Policy-driven**: Cancel policies, guarantee policies, promotions

---

*Analysis generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_pms_rate*
