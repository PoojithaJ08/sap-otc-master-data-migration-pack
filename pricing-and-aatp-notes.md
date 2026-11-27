# Pricing & Availability (ATP/aATP) — Concept and Configuration Notes

**Poojitha Krishna Jonnalagadda** — Senior SAP Functional Consultant (SD/MM/PP)

> **Demonstration note:** These notes summarise how I design and validate pricing and availability in SAP SD, generalised from my project work — pricing procedures and rebate agreements on multi-currency, multi-region sales at a CPG manufacturer; customer-specific pricing, discounts, surcharges and scales at an automotive OEM; and **1,200 pricing condition records** migrated and tested in retail. Standard SAP concepts only; no client pricing data.

---

## Part 1 — Pricing: the condition technique, as I work it

Pricing in SAP SD is one repeated pattern — the **condition technique** — and almost every pricing defect I have fixed traces back to one of its five moving parts:

```
Condition table  →  Access sequence  →  Condition type  →  Pricing procedure  →  Procedure determination
(what fields       (search order for     (PR00 price,       (ordered list of       (which procedure, for
 the price is        that condition        K004 discount,     condition types        this sales area +
 keyed on)           type)                 RA01 rebate…)      + step logic)          customer + document)
```

### How I build and check a pricing design

1. **Condition tables first.** The key decides everything: sold-to + material for customer-specific prices, material + sales org for list prices, material group for broad discounts. A price that "won't pull" is usually a record created on a different key combination than the access sequence searches.
2. **Access sequence order = specificity order.** Most specific access first (customer/material), most general last (material). If a general record sits above a specific one and is marked exclusive incorrectly, the specific price never wins.
3. **Condition types carry the behaviour:** calculation type (fixed amount, percentage, quantity-based), condition class (price, discount, surcharge, tax), plus/minus, and whether the value can be changed manually on the order. Rebate-relevant types need the rebate flag and a valid accrual setup, or the agreement settles at zero.
4. **Pricing procedure is the running order.** Steps, subtotals, requirements (e.g., "only if item is relevant for pricing"), and the print/account keys that decide what posts to FI (via VKOA account determination) and what prints on the invoice.
5. **Determination is sales-area driven:** sales org + distribution channel + division + document pricing procedure + customer pricing procedure. A new sales area with no determination row = orders priced with the wrong procedure or none — a classic migration miss I check for explicitly.

### Rebate processing, in brief

Rebate agreement (customer + material or hierarchy + validity) → condition records with accrual rate → sales volume accumulates from billing documents → periodic settlement creates the credit memo. My validation points: agreement condition records valid for the whole accrual period, billing documents actually updating the rebate index (a pricing procedure missing the rebate subtotal silently accrues nothing), and accrual postings reconciling to FI.

### The pricing defects I catch in validation (and where)

| Defect | Symptom | Caught by |
|---|---|---|
| No valid price for material/sales org | Zero-priced order lines | Project A SQL Check 8 |
| Overlapping validity on the same key | Different prices on identical orders | Project A SQL Check 9 |
| Condition record on wrong sales org | Price pulls in one region, zero in another | Check 8 run per sales org |
| Customer-specific price shadowed by list price | Contract price ignored | Access-sequence review at configuration test |
| Rebate accrual at zero | Settlement credit memo = 0 | Rebate index check after test billing |

For migrated pricing data my rule is simple: **condition records are master data, and they get the same mock-load, validation and reconciliation treatment as customers and materials** — counts by condition type and sales org, validity overlaps checked, and sample orders priced in the test system before sign-off.

---

## Part 2 — Availability check: ATP and aATP

### Classic ATP (ECC and S/4HANA)

When a sales order line is created, the availability check answers one question: *can I promise this quantity on this date?*

- **Checking group** (on the material master, e.g. daily requirements vs individual requirements) + **checking rule** (from the transaction) together select the **scope of check**.
- **Scope of check** decides what counts: which stock types are available, whether safety stock is touchable, and which receipts/requirements are included (purchase orders, production orders, planned orders, reservations, existing sales requirements).
- The confirmed quantity and date feed the delivery proposal; what can't be confirmed becomes a **backorder**.

The two configuration/data errors I see most: a material loaded with the **wrong checking group** (confirms zero despite stock — see the OTC pack, step 2), and **safety stock included in the scope** so ATP promises stock the planners intended as a buffer, creating backorders downstream.

### aATP (S/4HANA advanced ATP) — what changes

On S/4HANA programmes I work with the aATP components at the level the business adopts them:

- **Product Availability Check (PAC)** — the S/4HANA successor check, same promise question, with improved confirmation logic.
- **Product Allocation** — when supply is constrained, available quantity is allocated across customer groups/channels by time buckets, so one large order can't consume everything; orders confirm against the allocation, not just physical stock.
- **Backorder Processing (BOP)** — scheduled re-confirmation runs that re-promise the order book when supply changes: win/lose/re-distribute logic moves confirmed quantities to the orders the business prioritises, instead of first-come-first-served forever.
- **Release for Delivery** — a final check at delivery creation so only orders that still confirm (and meet the delivery priority rules) consume stock on the day.

My data-side responsibility for aATP is the same discipline as pricing: the material's checking group and allocation-relevant master data must be right in the load, allocation quantities are master data with owners and validity, and BOP results are part of integration testing — on one programme, applying ATP checks properly against planning data **cut backorder follow-ups by about 20%**, because the promises the system made were promises it could keep.

### ATP checks in my validation set

- Materials with a checking group that doesn't match their procurement type (purchased vs produced)
- Saleable materials with no availability check maintained at all (loaded blank)
- Safety stock values present in source but zero after load — the promise engine then behaves differently than planners expect
- Allocation objects (aATP) with validity gaps between mock load and go-live dates

---

*Prepared by Poojitha Krishna Jonnalagadda · Senior SAP Functional Consultant (SD/MM/PP), S/4HANA*
