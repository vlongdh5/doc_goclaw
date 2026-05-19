# Column Pattern Analysis: vp_prod_ops_transaction_account

## Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Tables** | 19 |
| **Total FKs** | 179 |
| **Internal FKs** | 19 |
| **External FKs** | 160 |

## FK Patterns Detected

| Pattern | Count | Example |
|---------|-------|----------|
| `(\w+)Id` | 103 | propertyId, userId |
| `(\w+)Code` | 45 | propertyId, userId |
| `(\w+)id` | 17 | propertyId, userId |
| `(\w+)No` | 14 | propertyId, userId |

## Tables Summary

### AutomationPostingActivity

- Columns: 36
- Internal FKs: 2
- External FKs: 12

### EInvoiceSummary

- Columns: 54
- Internal FKs: 0
- External FKs: 12

### EInvoiceTransactionParty

- Columns: 24
- Internal FKs: 1
- External FKs: 10

### FixedCharge

- Columns: 20
- Internal FKs: 2
- External FKs: 5

### Folio

- Columns: 21
- Internal FKs: 2
- External FKs: 8

### LoyaltyTransaction

- Columns: 19
- Internal FKs: 1
- External FKs: 6

### PostTransaction

- Columns: 69
- Internal FKs: 3
- External FKs: 31

### PostTransactionBlockingForecast

- Columns: 51
- Internal FKs: 3
- External FKs: 22

### PostTransactionForecast

- Columns: 5
- Internal FKs: 1
- External FKs: 2

### PostTransactionInhouseInfo

- Columns: 5
- Internal FKs: 0
- External FKs: 2

### Reservation

- Columns: 53
- Internal FKs: 1
- External FKs: 16

### RoutingInstruction

- Columns: 14
- Internal FKs: 2
- External FKs: 1

### RoutingTransactionGroup

- Columns: 9
- Internal FKs: 0
- External FKs: 1

### TransactionAccount

- Columns: 32
- Internal FKs: 1
- External FKs: 7

### TransactionGenerates

- Columns: 18
- Internal FKs: 0
- External FKs: 7

### TransactionGroup

- Columns: 13
- Internal FKs: 0
- External FKs: 4

### pos_transaction

- Columns: 29
- Internal FKs: 0
- External FKs: 9

### pos_transaction_ref

- Columns: 3
- Internal FKs: 0
- External FKs: 2

### post_transaction_gross_info

- Columns: 9
- Internal FKs: 0
- External FKs: 3

