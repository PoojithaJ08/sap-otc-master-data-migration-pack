# SAP S/4HANA OTC & Master Data Migration Pack

**Poojitha Krishna Jonnalagadda** — Senior SAP Functional Consultant (SD/MM/PP) & Data Engineer
9 years of SAP experience · S/4HANA · Order-to-Cash / Procure-to-Pay · H4 EAD, no sponsorship required

> **Demonstration note:** This pack is a sample built from my real project experience. Company names are generalised ("a CPG manufacturer", "an automotive OEM") and no client-internal data is shown. The volumes and outcomes below are from my actual project work.

---

## Why I built this

People kept asking me in interviews, "so what does your data work on a programme actually look like?" It's hard to answer in the abstract. So I wrote down how I run it — the documents I produce, the checks I run, the order I do things in — using the same shape as my last few programmes, with sample artefacts instead of client ones.

## What's in the pack

The data side of an SAP S/4HANA programme: getting the customer, material, vendor and pricing master data that the Order-to-Cash cycle depends on into the new system, proving it's right with checks I can re-run, and carrying it through cutover to go-live without breaking the order flow.

| File | What it demonstrates |
|---|---|
| `discovery-and-configuration-notes.md` | The front end of the lifecycle — discovery, fit/gap analysis and blueprinting, plus my SPRO configuration notes for SD (and the MM/PP configuration my data work depends on) |
| `otc-process-and-data-flow.md` | The OTC cycle end to end — documents at each handoff, the master data each step depends on, and the failure points I have fixed |
| `validation-sql-samples.sql` | 10 SQL validation checks I use on customer / material / pricing data before and after a load |
| `pricing-and-aatp-notes.md` | Pricing design via the condition technique (incl. rebates) and availability checking — classic ATP and S/4HANA aATP (allocation, backorder processing) |
| `idoc-edi-troubleshooting.md` | Interface support for the external OTC/SD interfaces — IDoc status codes, the error patterns I clear, and my reprocessing discipline |
| `testing-and-defect-flow.md` | How I build and run integration test sets (250 / 200 scenarios) across SD, MM, PP and the interfaces, and the defect lifecycle I work to |
| `cutover-checklist.md` | The phased cutover checklist I work to — mock loads, validation, sign-off, go-live, hypercare |

This is the whole lifecycle, not a fragment. One programme, followed from discovery and blueprint through configuration, data migration and validation, integration testing, interface go-live, cutover and hypercare — the same sequence as my project work. One honest caveat: it documents and demonstrates with sample artefacts; it doesn't execute, because SAP configuration and transactions only run inside an SAP system.

## Architecture

```mermaid
flowchart TD
    A[Discovery and Blueprint] --> B[SPRO Configuration]
    B --> C[Master Data Migration - Migration Cockpit and LSMW]
    C --> D[Validation - SQL Checks]
    D --> E[Integration Testing]
    E --> F[Cutover]
    F --> G[Go-live and Hypercare]
    H[IDoc and EDI Interfaces] --> E
    I[Pricing and aATP] --> B
    I --> D
```

## The business problem

An OTC cycle is only as good as its master data. A missing pricing condition, a duplicated customer, or a material with no sales view doesn't fail loudly at load time — it fails later, as a blocked order, a wrong invoice, or a delivery that can't post goods issue. On every programme I've worked on, the expensive problems turned out to be data problems wearing a process costume. My job is to catch them in validation, not in production.

## My role

On my SAP projects I've owned the functional data workstream for SD/MM/PP. That means data extraction and mapping support, load preparation, validation and cleansing, reconciliation counts back to source, integration test execution, business sign-off, cutover support, and user training. The unglamorous parts, mostly — but they're the parts go-live depends on.

## Outcomes from my project work

**Infogain — Senior SAP Consultant (current)**
- Migrated and validated **25,000 master-data records** across **35 data objects** and **8 plants**
- Executed **250 integration test scenarios** across the OTC and P2P cycles
- Trained **~120 users** on the new processes
- Reduced repeat data-load errors by **~25%** by fixing root causes in the validation rules instead of re-running loads

**Clorox — SAP Consultant (CPG manufacturer)**
- Migrated **~4,800 master-data records** across **6 plants**
- Executed **200 integration test scenarios** for order-to-cash and procure-to-pay

**Hero MotoCorp — SAP Consultant (automotive OEM)**
- Cleansed and loaded **3,500 vendor records** spanning **4 sales organisations**

**Bata India — SAP Consultant (retail)**
- Migrated **~9,000 customer and material records** and **1,200 pricing condition records**

## Tools and skills

SAP S/4HANA · SAP SD / MM / PP · OTC & P2P process design · Master data migration & validation · SQL (9 yrs) · Python (9 yrs) · ETL (9 yrs) · AWS (5 yrs) · Jira and Splunk via REST APIs · GitLab / Jenkins (basic)

---

*Prepared by Poojitha Krishna Jonnalagadda · pkj08.work@gmail.com · 757-804-7949 · linkedin.com/in/poojithaj11*
