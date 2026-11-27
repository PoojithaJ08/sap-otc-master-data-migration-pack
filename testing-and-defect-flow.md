# Integration Testing & Defect Flow — How I Run the Test Cycles

**Poojitha Krishna Jonnalagadda** — Senior SAP Functional Consultant (SD/MM/PP)

> **Demonstration note:** Generalised from my project work — **250 integration test scenarios** executed across SD, MM and PP on my current S/4HANA programme (including the OTC interface flows), and **200 cross-module scenarios** on a CPG manufacturer's programme covering order-to-cash and plan-to-produce. Scenario titles below are representative of the set structure; no client test data is included.

---

## What "integration testing" means in my work

Unit testing proves a configuration object works. Integration testing proves the **business cycle** works — that a sales order becomes a delivery, a billing document and an FI posting with the right values at every handoff, on **migrated data**, with the interfaces connected. Every scenario I write runs end to end and names the document expected at each step, so a failure tells us exactly which handoff broke.

## How the scenario set is built

Scenarios are derived from the process design, not invented at test time. For each cycle I cover the happy path, the variants the business actually uses, and the failure cases that production will find if testing doesn't:

**Order-to-Cash (SD)** — standard order → delivery → PGI → billing → FI posting verified · partial delivery and split delivery · backorder after stock change · make-to-order and make-to-stock variants · project/milestone billing · returns and credit/debit memos · credit-blocked order: block, release, re-check · rebate accrual from a test billing run · pricing: customer-specific price, discount + surcharge stacking, multi-currency order.

**Procure-to-Pay (MM)** — purchase requisition → PO → goods receipt → invoice verification · subcontracting issue and receipt · vendor consignment consumption · stock transport order between plants · release strategy: PO held until approval, posting blocked before release.

**Plan-to-Produce (PP)** — MRP run creates planned orders from demand · planned order → production order conversion · order release, confirmation, goods receipt of finished product · capacity check flags an overloaded work center · production version selection picks the intended BOM/routing.

**Interfaces (OTC/SD)** — inbound EDI order posts a sales order · order confirmation returns to the customer · ASN generated from the delivery · electronic invoice issued · deliberate error cases: unknown material, blocked customer, duplicate PO number (see `idoc-edi-troubleshooting.md`).

**Data scenarios** — the same cycles executed on migrated master data in the mock-load environments, because a scenario that passes on hand-made test data and fails on migrated data has tested nothing (see `cutover-checklist.md`, Phases 1–2).

## A scenario, written the way I write them

| Field | Example |
|---|---|
| ID / cycle | ITC-OTC-014 — Order-to-Cash |
| Title | Standard order with customer-specific pricing, partial delivery |
| Preconditions | Migrated customer + material loaded; customer price condition valid; stock ≥ order qty in the delivering plant |
| Steps | 1. Create order (VA01) for 100 units → 2. Confirm availability and price → 3. Create delivery for 60 (partial) → 4. Pick + PGI → 5. Bill the delivery → 6. Verify FI posting |
| Expected results | Price = customer condition, not list · delivery proposes 60 with 40 remaining open · billing value = 60 × price · accounting doc: receivable on payer, revenue + tax lines match billing |
| Evidence | Document numbers for order/delivery/billing/accounting + document flow screenshot |

## Defect flow

```
Found → Logged (steps, data, expected vs actual, evidence)
      → Triaged daily: severity by business impact, owner assigned (config / data / development / business)
      → Fixed in the owning stream
      → Retested by the scenario owner — the exact scenario, plus the neighbouring scenarios the fix could touch
      → Closed only with evidence; regression pack re-run before each test cycle exit
```

Rules I hold to:

- **A data defect is not a test defect.** If a scenario fails because migrated data is wrong, the defect goes to the data stream and the fix is validated by the SQL check that should have caught it — and that check joins the permanent validation set. This loop is how repeat load errors fell ~25% on my current programme.
- **Severity is business impact, not finder frustration.** "Billing not released to accounting" is critical; "output prints in the wrong font" is not — the daily triage with the business keeps the critical list honest.
- **No silent workarounds.** If testers bypass a defect with a manual trick, the trick gets logged with the defect; otherwise the defect reappears at go-live wearing a different hat.
- **Exit criteria are agreed before the cycle starts:** all critical/high defects closed or formally accepted by the business, regression pack green, and the open-defect list reviewed at the same table as the cutover go/no-go.

## Tracking

Defects and test execution are tracked in the programme's ALM tooling (Jira on my recent work — the same Jira I query via its REST API for extraction and reporting, see Project B, `jira-splunk-extraction.py`). My daily view during a cycle: scenarios executed vs planned, pass rate, defects by severity and age, and the retest queue — reported to the business in counts, not adjectives.

---

*Prepared by Poojitha Krishna Jonnalagadda · Senior SAP Functional Consultant (SD/MM/PP), S/4HANA*
