# Cutover Checklist — SAP Master Data & OTC Readiness

**Poojitha Krishna Jonnalagadda** — Senior SAP Functional Consultant (SD/MM/PP)

> **Demonstration note:** This is the phased checklist structure I work to when supporting data cutover on SAP programmes, generalised from my project experience (including an 8-plant, 35-data-object migration scope). It contains no client-internal information.

---

## Phase 0 — Preparation (weeks before first mock load)

- [ ] Data object list frozen and agreed with the business (in my largest scope: **35 data objects**)
- [ ] Source extracts received and profiled — record counts per object, per plant, logged as the reconciliation baseline
- [ ] Mapping and conversion rules documented and signed off (field by field, incl. defaults for legacy blanks)
- [ ] Validation rule set agreed (see `validation-sql-samples.sql`) — every rule has an owner and a fix path
- [ ] Exclusion criteria agreed in writing (inactive customers, obsolete materials) — exclusions are counted, never silently dropped
- [ ] Load sequence defined by dependency: configuration → customer → material → vendor → pricing → production master data (BOMs, routings, work centers, production versions) → open items/stock
- [ ] Load tooling agreed per object: S/4HANA **Migration Cockpit** (LTMC/LTMOM) for S/4HANA targets, LSMW-style batch input recordings where the object or source system calls for them
- [ ] Cutover plan with task durations, owners, and a named decision-maker for go/no-go

## Phase 1 — Mock Load 1 (structure & mapping proof)

- [ ] Load executed in the test environment in dependency sequence (mock loads run in the Migration Cockpit, errors worked from its error log with the business)
- [ ] Load error log reviewed — every error categorised (mapping / source data / configuration)
- [ ] Reconciliation counts compared to baseline: source − exclusions = loaded, variance explained line by line
- [ ] Validation checks run on loaded data; failures assigned to owners with fix dates
- [ ] Sample business transactions executed on loaded data (create order → delivery → billing on real migrated records)
- [ ] Mock 1 report issued: error rate, root causes, fixes required before Mock 2

## Phase 2 — Mock Load 2 (quality & volume proof)

- [ ] Full-volume load (in my largest scope: **25,000 master-data records** across **8 plants**)
- [ ] All Phase 1 fixes re-validated — a fix is only closed when the check that caught it now passes
- [ ] Duplicate, orphan, and pricing-gap checks (Checks 1–9) return clean or business-accepted results
- [ ] Integration test scenarios executed on migrated data (I have run **250 scenarios** on one programme, **200** on another)
- [ ] Timing measured against the cutover window — the load must fit the freeze period with margin
- [ ] Business data owners review samples from their own plant/area and confirm quality

## Phase 3 — Validation & Business Sign-Off

- [ ] Final validation pack produced per object: counts, check results, known-issue list with business impact
- [ ] Open issues triaged: go-live blockers vs fix-in-hypercare, agreed with the business
- [ ] Sign-off obtained per data object from the named business owner (no verbal sign-offs)
- [ ] Rollback criteria defined: what result in the final load would stop go-live, decided in advance
- [ ] User readiness confirmed — key users trained (I have trained **~120 users** on new processes)

## Phase 4 — Go-Live Weekend (final load)

- [ ] Legacy freeze confirmed — no new master data created in the source after the cut-off timestamp
- [ ] Final extracts taken and counts re-baselined against the freeze timestamp
- [ ] Final load executed in dependency sequence; error log worked in real time
- [ ] Post-load validation checks run; reconciliation variance = 0 or explained and accepted
- [ ] Smoke test: one full OTC cycle per plant on production data (order → delivery → goods issue → billing → FI posting confirmed)
- [ ] Go/no-go decision recorded with the named decision-maker before business release

## Phase 5 — Hypercare (first 2–4 weeks)

- [ ] Daily data-issue log reviewed — new master-data defects triaged by business impact
- [ ] Repeat load errors tracked against the pre-go-live baseline (target: root-cause fixes, not workarounds — on my current programme repeat load errors are down **~25%**)
- [ ] Pricing and partner-function defects prioritised — they block orders, so they jump the queue
- [ ] Corrections applied through governed change (no direct production fixes without approval)
- [ ] Hypercare exit criteria met: defect rate at steady state, open issues handed to BAU support with documentation

---

*Prepared by Poojitha Krishna Jonnalagadda · Senior SAP Functional Consultant (SD/MM/PP), S/4HANA*
