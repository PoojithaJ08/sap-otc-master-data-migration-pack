# Discovery, Blueprint & Configuration Notes — The Front End of the Lifecycle

**Poojitha Krishna Jonnalagadda** — Senior SAP Functional Consultant (SD/MM/PP)

> **Demonstration note:** This file covers the phases of my SAP work that come *before* data migration and testing in the rest of this pack — discovery/blueprinting and SPRO configuration — generalised from my project experience: blueprinting, requirement gathering and gap analysis for sales processes in retail and at an automotive OEM, and hands-on SD/MM/PP configuration across four end-to-end implementations (two on S/4HANA). No client-specific configuration values are shown.

---

## Part 1 — Discovery & blueprinting, as I run it

1. **Process walkthroughs with the people who do the work** — not just managers. I map the as-is cycle on the wall (order in → cash posted) and mark where spreadsheets, emails and heroics are holding it together; those marks become requirements.
2. **Requirement capture in business language first** — "we promise key accounts a price for the quarter" becomes, later, a pricing requirement with validity and approval rules. Every requirement gets an owner and a fit decision.
3. **Fit/gap analysis against standard SAP.** Fit = standard configuration covers it. Gap = it doesn't, and each gap gets one of four dispositions, agreed with the business: change the business process · configure a standard variant (different document type, pricing condition, output) · enhance (workflow, user exit, form) · or accept and handle outside SAP. My bias is deliberate: most "gaps" I have assessed were fits wearing unfamiliar clothes, and every accepted enhancement is a permanent maintenance cost.
4. **Blueprint document** — to-be process flows per cycle, the configuration objects each flow needs, the master data each object depends on (this list becomes the migration scope — in my largest programme, 35 data objects), the interface list, and the open decisions log. Sign-off on the blueprint is the gate into configuration.

## Part 2 — Configuration notes (SPRO), SD core

The configuration objects I set up and test personally in SD, and the decisions each one carries:

| Object | What I configure | The decision that matters |
|---|---|---|
| Sales document types | Order, quotation, contract, scheduling agreement, returns types | Which business scenarios get their own document type vs. a variant of standard — fewer types, cleaner reporting |
| Item & schedule line categories | Relevance for delivery/billing/pricing, availability and requirements transfer | Whether an item checks stock, creates a requirement for MRP, and bills from order or delivery |
| Copy control | Header/item/schedule-line copy rules between document types | Which data re-determines at each handoff (pricing, partners) and which copies — the root of many "wrong value on the invoice" defects |
| Incompletion procedure | Mandatory fields per document, and the consequence of missing them | Block at save vs. block at delivery — strict enough to protect billing, loose enough not to stop order entry |
| Partner determination | Sold-to, ship-to, bill-to, payer; mandatory partners per account group | Who must exist before an order can save — and therefore what the customer master load must contain |
| Text determination | Header/item texts carried from customer/material master into documents | Which texts are operational (delivery instructions) vs. noise |
| Shipping point & route determination | Plant + shipping condition + loading group; route by transportation zone | Directly fed by material and customer master fields — a data dependency I flag to the migration stream |
| Pricing | Condition tables, access sequences, condition types, pricing procedures, determination | See `pricing-and-aatp-notes.md` |
| Credit management | Credit control area, risk categories, block/release rules | Exposure rules per customer segment; who can release and with what limit |
| Output determination | Output types and condition records for print/EDI outputs | Which customers get EDI vs. print — the switch that turns interfaces on (see `idoc-edi-troubleshooting.md`) |

**MM/PP configuration I work with alongside:** purchasing info records and source determination settings, release strategies for requisitions/POs, MRP types and lot-sizing procedures, production scheduling profiles and production version selection, work center and routing structures. In the data stream these matter because configuration defines the target shape of the master data I migrate — BOMs, routings, work centers and production versions (~4,800 records on one programme) only load cleanly when the configuration they reference already exists and is tested.

## Part 3 — How configuration is governed

- **Transports, in order.** Configuration moves dev → quality → production in customising transports, sequenced by dependency (organisational structure before document types before pricing). I keep a transport log per release: what moved, who approved, which test cycle validated it.
- **Configuration documents.** Every non-trivial object gets a short config doc: the business decision, the settings chosen, and the rejected alternative. Six months after go-live, "why is this set this way?" is answered by the document, not by memory.
- **Nothing configured twice.** A setting changed during testing is re-transported through the landscape, never re-keyed in production — re-keying is how "it worked in test" stops being true.

## Where this file sits in the pack

```
Discovery & blueprint (this file)
   → Configuration (this file + pricing-and-aatp-notes.md)
      → Data migration & validation (validation-sql-samples.sql, cutover-checklist.md)
         → Integration testing (testing-and-defect-flow.md) on migrated data
            → Interfaces live (idoc-edi-troubleshooting.md)
               → Cutover & go-live (cutover-checklist.md) → Hypercare (cutover-checklist.md, Phase 5)
```

---

*Prepared by Poojitha Krishna Jonnalagadda · Senior SAP Functional Consultant (SD/MM/PP), S/4HANA*
