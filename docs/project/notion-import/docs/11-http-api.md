# SignOff — HTTP API

> Doc 11 of the pre-code chain. Depends on Docs 1–10.
> Maps every Doc 9 **Command** and **Query** to an HTTP route.
> The Vite/React app and later agents use **this same API**. No OpenAPI file yet — that comes at build time.

---

## 1. Rules (read once)

1. **One route → one Command or Query.** Controllers stay thin; handlers own rules.
2. **JSON in / JSON out.** `Content-Type: application/json`.
3. **Auth required** except the few public auth routes marked below.
4. **Org-scoped.** After login, every call runs in the actor's current **Org** (Membership).
5. **Errors are boring and stable:** `400` validation, `401` not logged in, `403` not allowed, `404` missing, `409` wrong state (e.g. approve when not active), `500` server fault.
6. **Idempotency (MVP light):** action routes may accept `Idempotency-Key` header later; double-submit on approve/reject must not double-apply (Doc 8 edge case).
7. **Version:** prefix `/api/v1`. Breaking changes → `/api/v2`.

Base URL (local): `https://api.localhost` or `http://localhost:8080` — exact host is env config.

---

## 2. Auth model (MVP)

| Piece | Choice |
|-------|--------|
| Login | Email + password → **session cookie** (HTTP-only) *or* bearer token — pick one in implementation ADR; cookie is fine for the React app |
| Actor | Resolved User + Membership + roles for the Org |
| Agents (later) | API keys / service identity hitting the **same** routes |

Public (no session):

- `POST /api/v1/auth/login`
- `POST /api/v1/auth/password-reset/request`
- `POST /api/v1/auth/password-reset/confirm`
- `POST /api/v1/invites/{token}/accept`

Everything else: authenticated.

---

## 3. Response shape (convention)

**Success (command):**

```json
{
  "ok": true,
  "data": { }
}
```

**Success (query):** `data` holds the resource or list.

**Error:**

```json
{
  "ok": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "Only the current approver can act"
  }
}
```

Lists may include `{ "items": [], "total": 0 }` inside `data` when we add paging (v1).

---

## 4. Auth routes ↔ commands

| Method | Path | Command | Body (main fields) |
|--------|------|---------|-------------------|
| POST | `/api/v1/auth/login` | `LoginWithPassword` | `email`, `password` |
| POST | `/api/v1/auth/password-reset/request` | `RequestPasswordReset` | `email` |
| POST | `/api/v1/auth/password-reset/confirm` | `ResetPassword` | `token`, `newPassword` |
| POST | `/api/v1/auth/logout` | *(session end — no Doc 9 cmd)* | — |

---

## 5. Org & membership ↔ commands

| Method | Path | Command | Body (main fields) |
|--------|------|---------|-------------------|
| POST | `/api/v1/invites` | `InviteUser` | `email`, `roleIds[]` |
| POST | `/api/v1/invites/{token}/accept` | `AcceptInvite` | `name`, `password` (if needed) |
| POST | `/api/v1/memberships/{id}/deactivate` | `DeactivateMembership` | — |
| POST | `/api/v1/memberships/{id}/reactivate` | `ReactivateMembership` | — |
| PUT | `/api/v1/memberships/{id}/roles` | `AssignRoles` | `roleIds[]` |
| PATCH | `/api/v1/org` | `UpdateOrgProfile` | `name`, `logoUrl?` |
| PUT | `/api/v1/org/smtp` | `UpdateSmtpSettings` | SMTP fields (host, port, user, …) |

> Prefer **POST for actions** (deactivate, accept) so agents and UI share clear verbs. CRUD-ish updates use PUT/PATCH.

---

## 6. Requests (Core) ↔ commands

| Method | Path | Command | Body (main fields) |
|--------|------|---------|-------------------|
| POST | `/api/v1/requests` | `CreateRequestDraft` | `flowId` or type, `title`, `body` |
| PATCH | `/api/v1/requests/{id}` | `UpdateRequestDraft` | `title?`, `body?`, … |
| DELETE | `/api/v1/requests/{id}` | `DeleteRequestDraft` | — (draft only) |
| PUT | `/api/v1/requests/{id}/approvers` | `SetApproverChain` | `approverUserIds[]` (max 15, order = chain) |
| POST | `/api/v1/requests/{id}/submit` | `SubmitRequest` | — |
| POST | `/api/v1/requests/{id}/approve` | `ApproveRequestStep` | `comment?` |
| POST | `/api/v1/requests/{id}/reject` | `RejectRequest` | `comment` **required** |
| POST | `/api/v1/requests/{id}/return` | `ReturnRequest` | `comment` **required**, `resume`: `current` \| `step` \| `restart`, `resumeStepIndex?` |
| POST | `/api/v1/requests/{id}/resubmit` | `ResubmitRequest` | — (content already patched while draft) |
| POST | `/api/v1/requests/{id}/comments` | `AddRequestComment` | `body` |
| POST | `/api/v1/requests/{id}/cancel` | `CancelRequest` | `comment?` |

**Return body example**

```json
{
  "comment": "Fix the amount",
  "resume": "current"
}
```

`resume: "step"` requires `resumeStepIndex` (0-based, ≤ current). Never forward (Doc 8 §3a).

---

## 7. Help Desk (tickets) ↔ commands

| Method | Path | Command | Body (main fields) |
|--------|------|---------|-------------------|
| POST | `/api/v1/tickets` | `CreateTicket` | `title`, `description`, `categoryId`, `priority` |
| POST | `/api/v1/tickets/{id}/pickup` | `PickupTicket` | — |
| POST | `/api/v1/tickets/{id}/assign` | `AssignTicket` | `assigneeUserId` |
| POST | `/api/v1/tickets/{id}/reassign` | `ReassignTicket` | `assigneeUserId?`, `teamId?` |
| POST | `/api/v1/tickets/{id}/comments` | `CommentOnTicket` | `body` |
| POST | `/api/v1/tickets/{id}/resolve` | `ResolveTicket` | `comment?` |
| POST | `/api/v1/tickets/{id}/close` | `CloseTicket` | — |
| POST | `/api/v1/tickets/{id}/reopen` | `ReopenTicket` | `comment?` |

Priorities (MVP): `low` \| `medium` \| `high` \| `urgent`.

---

## 8. Queries ↔ GET routes

| Method | Path | Query | Notes |
|--------|------|-------|-------|
| GET | `/api/v1/me/waiting` | `GetWaitingOnMe` | Requests + tickets needing action |
| GET | `/api/v1/me/requests` | `GetMyRequests` | Optional `?status=` |
| GET | `/api/v1/me/tickets` | `GetMyTickets` | Optional `?status=` |
| GET | `/api/v1/requests/{id}` | `GetRequestDetail` | Includes steps + recent timeline |
| GET | `/api/v1/tickets/{id}` | `GetTicketDetail` | Includes comments + timeline |
| GET | `/api/v1/teams/{teamId}/tickets` | `GetTeamTicketQueue` | Queue for agents |
| GET | `/api/v1/requests/{id}/audit` | `GetAuditTimeline` | Request audit only |
| GET | `/api/v1/tickets/{id}/audit` | `GetAuditTimeline` | Ticket audit only |

> Same Query `GetAuditTimeline` with two URLs keeps paths obvious for the UI.

**Health (ops):** `GET /api/v1/health` → `{ "ok": true }` (HST-08). No auth.

---

## 9. Who may call what (MVP sketch)

Full matrix = later permissions doc. Minimum:

| Area | Who |
|------|-----|
| Invite / roles / org / SMTP | Org admin capability |
| Create / edit / submit / resubmit / cancel request | Requester (owner) |
| Approve / reject / return | **Current** step approver only |
| Create ticket | Any member |
| Pickup / assign / resolve | Agent / team lead on that team |
| Close / reopen | Reporter (and maybe agent — settle in permissions doc) |
| Team queue | Agents on that team |
| Audit on a resource | Anyone already allowed to **see** that resource |

Handlers enforce this — routes do not trust the UI.

---

## 10. Agent readiness (no extra API)

When agents show up:

- Same `/api/v1/...` paths
- Same JSON bodies
- Auth via API key / service user
- Every call still writes **AuditEntry** with the acting identity

Do **not** invent `/api/agent/...` duplicates.

---

## 11. Out of scope for this doc

- Exact JSON schemas / OpenAPI file (generate when coding)
- File upload endpoints (attachments = v1)
- SSO routes (v1)
- Webhooks outbound (later)

---

## 12. Maps to (forward links)

- **Doc 12** — Postgres schema these IDs point at (`requests`, `request_steps`, …).
- **Doc 13** — Go HTTP router → command dispatch layout.
- **Permissions doc** — expand §9 into a full matrix.
- **React app** — each button = one row in §§4–8.

---

*Previous: **10 — C4 Context & Containers**. Next: **12 → 13 → 14 + ADR 001** (done). Implementation: `docs/project/`.*
