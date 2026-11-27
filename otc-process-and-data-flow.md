# The OTC Cycle, End to End — Documents, Master Data, and Failure Points

**Poojitha Krishna Jonnalagadda** — Senior SAP Functional Consultant (SD/MM/PP)

> **Demonstration note:** This is a sample written from my project experience on SAP ECC and S/4HANA programmes. It describes the standard SAP Order-to-Cash flow and the data dependencies I validate in my migration and testing work. No client-internal data is included.

---

## The cycle at a glance

```
Inquiry → Quotation → Sales Order → Delivery → Goods Issue → Billing → FI Posting
  (IN)       (QT)         (OR)         (LF)        (PGI)        (F2)      (Accounting doc)
```

Every arrow is a handoff where one document creates the next by copying data forward. If the master data behind a step is wrong, the error doesn't stay in that step — it is copied into every document after it. That is why I validate the data *before* the cycle runs, not after it breaks.

---

## Step by step

### 1. Inquiry (document type IN) and Quotation (QT)
A customer asks for price and availability; the quotation commits a price for a validity period.

- **Master data it depends on:** Customer master (sold-to party, general + company code + sales area data), material master (sales views), pricing conditions (condition type PR00 and any customer-specific conditions).
- **Failure points I have fixed:**
  - Quotation created but price pulls as zero — the pricing condition record exists for the wrong sales organisation / distribution channel, or its validity dates don't cover the quotation date.
  - Customer can't be selected — the customer master was loaded without the sales area view for that sales org.

### 2. Sales Order (OR)
The quotation (or a direct customer PO) becomes a binding order. Availability check (ATP) and credit check run here.

- **Master data it depends on:** Everything above, plus customer credit data, material availability settings (checking group), item category and schedule line determination, partner functions (ship-to, bill-to, payer).
- **Failure points I have fixed:**
  - Order saves with an **incompletion log** — a mandatory field (e.g., PO number, payment terms, incoterms) missing because the customer master load left it blank.
  - Wrong partner on the order — partner determination fails when the sold-to's partner functions weren't loaded with the customer.
  - Availability confirms zero despite stock existing — material loaded without the correct availability checking group or plant assignment.

### 3. Delivery (LF)
The order becomes a delivery document; picking and packing happen against it.

- **Master data it depends on:** Shipping point determination (plant + shipping condition + loading group on the material), route determination, warehouse/picking data on the material.
- **Failure points I have fixed:**
  - Delivery won't create — no shipping point determined because the material's loading group or the customer's shipping condition was missing from the load.
  - Delivery created for the wrong plant — plant determination follows the customer-material info record or customer master, and a stale record from migration overrides the order.

### 4. Goods Issue (PGI)
Stock leaves the warehouse; inventory and COGS postings are generated in FI.

- **Master data it depends on:** Material valuation and movement settings, batch/serial data where applicable, account determination for inventory postings.
- **Failure points I have fixed:**
  - PGI blocked by a posting-period or stock discrepancy — stock existed in the legacy system but the initial stock load quantity or unit of measure didn't reconcile, so the delivery quantity exceeds available stock.
  - Unit-of-measure conversion missing on the material — order in cases, stock in eaches, no conversion factor loaded.

### 5. Billing (F2)
The delivery (or order) is invoiced; revenue and receivables post.

- **Master data it depends on:** Pricing conditions (final check), tax determination (customer and material tax classifications, tax codes), billing relevance on the item category, account determination (VKOA).
- **Failure points I have fixed:**
  - Billing document created but **not released to accounting** — account determination error because the account assignment group on the customer or material master was blank in the load.
  - Wrong tax on the invoice — customer tax classification migrated with the legacy default instead of the validated value.

### 6. FI Posting (accounting document)
The billing document releases to accounting: debit to the customer (receivable), credit to revenue, tax posted. This is the handoff where SD ends and FI begins — and where I always confirm the cycle is truly complete, documents named at each step, rather than stopping at "invoice created."

- **What I check:** The accounting document exists, the receivable sits on the right customer (payer), revenue and tax lines match the billing values, and the document flow from order → delivery → billing → accounting is unbroken.

---

## The principle behind my validation work

Each failure above has the same shape: a master-data gap that was cheap to catch at load time and expensive to find in production. The SQL checks in `validation-sql-samples.sql` are built to catch exactly these — duplicates, missing mandatory fields, orphan records, and pricing gaps — before the first test order is ever created.

*Prepared by Poojitha Krishna Jonnalagadda · Senior SAP Functional Consultant (SD/MM/PP), S/4HANA*
