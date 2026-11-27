# SAP S/4HANA OTC & Master Data Migration Pack

**Poojitha Krishna Jonnalagadda** — Senior SAP Functional Consultant (SD/MM/PP) & Data Engineer
9 years of SAP experience · S/4HANA · Order-to-Cash / Procure-to-Pay · H4 EAD, no sponsorship required

> **Demonstration note:** This pack is a sample built from my real project experience. Company names are generalised ("a CPG manufacturer", "an automotive OEM") and no client-internal data is shown. The volumes and outcomes below are from my actual project work.

---

## What this pack shows

How I run the data side of an SAP S/4HANA programme: migrating and validating the customer, material, vendor and pricing master data that the Order-to-Cash (OTC) cycle depends on, proving it with repeatable validation checks, and carrying it through cutover to go-live without breaking the order flow.

| File | What it demonstrates |
|---|---|
| `otc-process-and-data-flow.md` | The OTC cycle end to end — documents at each handoff, the master data each step depends on, and the failure points I have fixed |
| `validation-sql-samples.sql` | 10 SQL validation checks I use on customer / material / pricing data before and after a load |
| `cutover-checklist.md` | The phased cutover checklist I work to — mock loads, validation, sign-off, go-live, hypercare |

## The business problem

An OTC cycle is only as good as its master data. A missing pricing condition, a duplicated customer, or a material with no sales view doesn't fail loudly at load time — it fails later, as a blocked order, a wrong invoice, or a delivery that can't post goods issue. On every programme I have worked on, the expensive problems were data problems wearing a process costume. My job is to catch them in validation, not in production.

## My role

Across my SAP projects I have owned the functional data workstream for SD/MM/PP: data extraction and mapping support, load preparation, validation and cleansing, reconciliation counts back to source, integration test execution, business sign-off, cutover support, and user training.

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
