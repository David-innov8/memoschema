# SO-08 — Approve, reject, return, resubmit

| Field | Value |
|-------|--------|
| Status | Ready |
| Area | Approvals |
| Assignee | *(set in Notion)* |
| Depends on | SO-07 |

## Summary (keep updated)

Only the **current step approver** can act. **Approve** advances or completes. **Reject** is final (comment required). **Return** sends back with resume mode `current` | `step` | `restart` (never forward; comment required). Requester **resubmits** after fixing a returned draft.

## Doc context

- Commands: `ApproveRequestStep`, `RejectRequest`, `ReturnRequest`, `ResubmitRequest`, `AddRequestComment`, `CancelRequest` (Doc 09)
- Return rules: Doc 08 §3a  
- Permissions: position-based approver, not Owner override (Doc 13)  
- API: Doc 11 §6  

## Done when

- [ ] Non-approver gets 403  
- [ ] Return modes behave per Doc 08  
- [ ] Reject/return require comment  
- [ ] Double-submit safe (first wins)  
- [ ] Table-driven tests for all transitions  

## Continue from

*(assignee leaves notes here)*
