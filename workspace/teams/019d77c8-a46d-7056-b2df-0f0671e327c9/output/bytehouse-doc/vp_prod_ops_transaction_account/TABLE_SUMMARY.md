# 📊 Tables: vp_prod_ops_transaction_account (19 Tables Summary)

## Overview

**Database:** `vp_prod_ops_transaction_account`  
**Total Tables:** 19  
**Documentation Status:** ✅ Complete (2026-04-12)  
**CSV Samples:** 19 files × 10,000 records each

---

## Quick Reference

| # | Table Name | Columns | Priority | PII/PCI | Doc Status |
|---|------------|---------|----------|---------|------------|
| 1 | AutomationPostingActivity | 37 | 1 | No | ✅ Full |
| 2 | PostTransaction | 72 | 1 | 🔴 PCI | ✅ Full |
| 3 | Folio | 24 | 1 | 🟠 PII | ✅ Full |
| 4 | Reservation | 54 | 1 | 🟠 PII | ✅ Full |
| 5 | TransactionAccount | 33 | 1 | No | ✅ Full |
| 6 | TransactionGroup | 13 | 1 | No | ✅ Full |
| 7 | EInvoiceSummary | 52 | 1 | 🔴 PII | ✅ Full |
| 8 | EInvoiceTransactionParty | 24 | 1 | No | ✅ Full |
| 9 | FixedCharge | 21 | 2 | No | ✅ Full |
| 10 | LoyaltyTransaction | 26 | 2 | 🟡 Medium | ✅ Full |
| 11 | PostTransactionForecast | 25 | 2 | No | ✅ Full |
| 12 | PostTransactionBlockingForecast | 26 | 2 | No | ✅ Full |
| 13 | PostTransactionInhouseInfo | 12 | 2 | No | ✅ Full |
| 14 | RoutingInstruction | 26 | 2 | No | ✅ Full |
| 15 | RoutingTransactionGroup | 9 | 2 | No | ✅ Full |
| 16 | TransactionGenerates | 21 | 2 | No | ✅ Full |
| 17 | pos_transaction | 39 | 1 | 🔴 PCI | ✅ Full |
| 18 | pos_transaction_ref | 3 | 2 | No | ✅ Full |
| 19 | post_transaction_gross_info | 9 | 2 | No | ✅ Full |

---

## File Naming Convention

All files follow: `vp_prod_ops_transaction_account_<TableName>.md`

**Example:** `vp_prod_ops_transaction_account_AutomationPostingActivity.md`

---

## PII/PCI Summary

| Sensitivity | Tables | Count |
|-------------|--------|-------|
| 🔴 Critical (PCI) | PostTransaction, pos_transaction | 2 |
| 🔴 Critical (PII) | EInvoiceSummary, Reservation | 2 |
| 🟠 High (PII) | Folio, EInvoiceTransactionParty | 2 |
| 🟡 Medium | LoyaltyTransaction, PostTransactionInhouseInfo | 2 |
| 🟢 Low | 11 remaining tables | 11 |

---

## ER Diagram Summary

```
Reservation → Folio → PostTransaction → EInvoiceSummary
              ↓           ↑
        FixedCharge      AutomationPostingActivity
              ↓           ↓
        TransactionAccount ← TransactionGroup
              ↓
        pos_transaction → pos_transaction_ref
```

---

**Status:** ✅ Complete | **Date:** 2026-04-12 | **Prepared by:** DA1
