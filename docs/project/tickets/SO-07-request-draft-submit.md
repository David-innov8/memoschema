# SO-07 — Request: draft, approver chain, submit

| Field | Value |
|-------|--------|
| Status | Ready |
| Area | Approvals |
| Assignee | *(set in Notion)* |
| Depends on | SO-03, SO-04, SO-06 |

## Summary (keep updated)

Requester creates a **draft** request (title, body), sets an ordered **approver chain** (max 15), then **submits**. Status becomes `pending`; first `request_step` becomes `active`. Audit + email to approver #1.

## Doc context

- Commands: `CreateRequestDraft`, `UpdateRequestDraft`, `DeleteRequestDraft`, `SetApproverChain`, `SubmitRequest` (Doc 09)
- Routes: Doc 11 §6  
- States: Doc 08 request lifecycle  
- Permissions: owner of draft only (Doc 13)  
- Tables: `requests`, `request_steps` (Doc 12)

## Done when

- [ ] Draft CRUD works  
- [ ] Max 15 approvers enforced  
- [ ] Submit activates step 0 only  
- [ ] AuditEntry + mail_outbox row on submit  
- [ ] Tests for chain + submit  

## Continue from

*(assignee leaves notes here)*
