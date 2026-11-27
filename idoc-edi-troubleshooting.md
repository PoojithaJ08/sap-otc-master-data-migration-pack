# IDoc / EDI Troubleshooting — Interface Support Notes for SAP OTC/SD

**Poojitha Krishna Jonnalagadda** — Senior SAP Functional Consultant (SD/MM/PP)

> **Demonstration note:** These notes are generalised from my interface support work — including supporting **3 external interfaces in SAP OTC/SD** through integration testing and go-live on my current S/4HANA programme. Message types, status codes and transactions are standard SAP; no client system details, partner names or payloads are included.

---

## The interfaces I have supported in OTC/SD

| Direction | Typical message | Business purpose | What breaks when it fails |
|---|---|---|---|
| Inbound | ORDERS (PurchaseOrder) | Customer EDI orders create sales orders automatically | Orders never reach SAP — the customer thinks they ordered, the warehouse sees nothing |
| Outbound | ORDRSP (OrderResponse) | Order confirmation back to the customer / portal | Customer chases confirmations manually; duplicate orders get placed "just in case" |
| Outbound | DESADV (DeliveryMessage) | Advance shipping notice to the customer or 3PL | Goods arrive unannounced; receiving dock can't plan |
| Outbound | INVOIC (Invoice) | Electronic invoice to the customer / AP portal | Billing posts in SAP but the customer never receives an invoice — payment clock never starts |

The functional consultant's job on an interface is not the middleware — it is owning the SAP side: partner profiles, output determination, the master data the messages depend on, and the error queue every morning after go-live.

## IDoc status codes I work with

**Outbound (SAP → partner):**

| Status | Meaning | My action |
|---|---|---|
| 01 | IDoc generated | Normal — wait for dispatch |
| 03 | Passed to port (dispatched) | Normal end state for the SAP side; if the partner didn't receive it, the problem is downstream (middleware/port) — escalate with the IDoc number and timestamp |
| 02 | Error passing to port | Check the port/RFC destination; usually a connection or authorisation issue for the technical team |
| 30 | Ready for dispatch (not yet sent) | IDoc is held — check output processing job / dispatch time in the partner profile |
| 31 | Error in ALE service | Reprocess after the underlying error is fixed; check the application log for the real cause |

**Inbound (partner → SAP):**

| Status | Meaning | My action |
|---|---|---|
| 50 | IDoc added (received, not processed) | Normal transient state |
| 51 | **Application document not posted** — the error I live in | Read the status record's message: it names the exact validation that failed (missing material, unknown partner, blocked customer). Fix the cause in master data or the document, then reprocess — never just reprocess and hope |
| 53 | Application document posted | Success — spot-check the created sales order against the source message |
| 56 | IDoc with errors added | Structural/segment problem — the message itself is malformed; back to the sender/middleware with the segment and field named |
| 64 | Ready to be processed | Waiting on the inbound processing job or a locked object |

## The error patterns I see most, and how I clear them

1. **Inbound order fails: "Material not maintained for sales org"** — the customer ordered a material that was never extended to the sales area in the load. Fix the material sales view, reprocess the IDoc (BD87). Root cause goes back into the migration validation set (Project A, SQL Check 6 exists precisely because of this pattern).
2. **Inbound order fails: partner not identified** — the EDI sender ID doesn't match any partner profile / partner function mapping. Check the partner profile (WE20) and the sold-to's EDI identification; usually a new ship-to or a changed sender ID after a customer system change.
3. **Outbound invoice IDoc never created** — the billing document exists but output determination didn't propose the EDI output type: condition record missing for that customer/output, or the customer master lacks the EDI partner assignment. Fix output condition data, re-trigger output from the billing document.
4. **Outbound IDocs stuck at status 30** — dispatch is set to "collect" and the collection job isn't running, or the partner profile was changed to collect during testing and never set back. Check the partner profile dispatch mode before touching anything else.
5. **DESADV quantity mismatch** — the shipping notice carries the ordered quantity instead of the picked quantity because the delivery wasn't updated after a partial pick. Fix the delivery, cancel and re-issue the ASN; then check whether the pattern repeats for one warehouse (process issue) or one interface (mapping issue).
6. **Duplicate inbound orders** — the customer re-sent an order file after a timeout and both copies posted. Prevention is the external order-number check on the sales order (PO number duplicate check); cleanup is cancelling the duplicate order with the customer's agreement, never deleting documents.

## My working routine on a live interface

- **Daily (hypercare):** WE02/WE05 error list per interface, sorted by status 51/56 first — every red IDoc has an owner and a same-day disposition: fixed-and-reprocessed, fixed-in-source-and-resent, or escalated with evidence.
- **Reprocessing discipline (BD87):** never reprocess before the cause is fixed — a blind reprocess of 200 IDocs just creates 200 fresh errors and buries the original message. Fix one, reprocess one, confirm status 53, then batch the rest.
- **Testing:** interface scenarios sit inside the integration test set (the 250 scenarios on my current programme include the OTC interface flows — order in, confirmation out, ASN out, invoice out — tested end to end with the actual partner message formats, including deliberate error cases: unknown material, blocked customer, duplicate PO).
- **Monitoring split:** functional errors (master data, partner, pricing) are mine; transport/middleware errors (port, RFC, mapping syntax) go to the technical team — with the IDoc number, status history and the exact status-record text attached, so the handoff takes minutes, not a meeting.

## Transactions I use

`WE02` / `WE05` IDoc lists and statistics · `WE19` test tool (copy an IDoc, correct it, re-inject — test systems only) · `BD87` reprocess after fix · `WE20` partner profiles · `WE21` ports · `SM58` transactional RFC errors · `SLG1` application log · `VA02`/`VL02N`/`VF02` to verify the application documents the IDoc created or failed to create.

---

*Prepared by Poojitha Krishna Jonnalagadda · Senior SAP Functional Consultant (SD/MM/PP), S/4HANA*
