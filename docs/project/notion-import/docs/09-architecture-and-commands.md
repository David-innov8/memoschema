# SignOff — Architecture & Command Catalog

> Doc 9 of the pre-code chain. Depends on Docs 1–8.
> This is the first **tech-shaped** doc: how the engine is arranged, and the exact **commands** MVP
> must support. Still no code. Uses Doc 6's frozen words.

---

## 1. Stance (what we agreed)

1. **SignOff is a system of actions + proof**, not just screens.
2. Every meaningful change is a **Command**. The web UI, API, chat, and agents all call the **same**
   commands with the **same** permission checks and the **same** audit rules.
3. After a command succeeds, the system may publish a **Domain Event** (something that *happened*).
   Events drive audit writes and notifications — not a second source of truth.
4. We use a **light command/handler + events** style in **Go** (MediatR *idea*, plain Go packages —
   no heavy mediator framework required in MVP).
   We do **not** do full CQRS (no separate read DB, no event store as source of truth) in MVP.
5. **AI assists inside steps**; it does not silently replace human sign-off on money or policy.

---

## 2. How a request moves (one picture)

```
Channel (Web UI · HTTP API · later Chat / Agent)
        │
        ▼
   Command  ──►  Handler  ──►  PostgreSQL (one DB)
                     │
                     ▼
              Domain Event  ──►  AuditEntry
                            ──►  Notification (email now)
```

| Piece | Job |
|-------|-----|
| **Channel** | How someone *asks* (button, API call, agent tool) |
| **Command** | The intent: "Approve this request" |
| **Handler** | The only place that checks rules and writes the DB |
| **Domain Event** | "It happened" — listeners write audit / send email |
| **Query** | Read-only: lists, dashboards, timelines (plain services for MVP) |

---

## 3. What we are *not* doing yet

| Skip for MVP | Why |
|--------------|-----|
| Separate read/write databases | One Postgres is enough |
| Event sourcing (events as the DB) | Tables + append-only AuditEntry are enough |
| Saga / process managers everywhere | Handlers own the transition; keep it boring |
| Auto-approve by AI | Assist only (summaries, flags, suggestions) |

---

## 4. Agent & AI principles

| Rule | Meaning |
|------|---------|
| **Same door** | An agent never gets a secret shortcut around handlers |
| **Audit always** | If a command ran, an AuditEntry exists — including when an agent ran it |
| **AI assists** | Summarize attachments, suggest resume points, draft comments, flag policy risks |
| **Humans decide** | Approve / reject / return stay explicit commands by an authorized actor |
| **Tools = commands** | Later agent tools map 1:1 to this catalog |

---

## 5. MVP command catalog

Each row = one Command + one Handler. IDs are stable for issues/PRs.

### 5.1 Identity & org

| ID | Command | Does | Emits (examples) |
|----|---------|------|------------------|
| CMD-ORG-01 | `InviteUser` | Admin invites a person into the Org | `UserInvited` |
| CMD-ORG-02 | `AcceptInvite` | Invitee joins → Membership | `MembershipCreated` |
| CMD-ORG-03 | `DeactivateMembership` | Turn off access; never hard-delete User | `MembershipDeactivated` |
| CMD-ORG-04 | `ReactivateMembership` | Turn access back on | `MembershipReactivated` |
| CMD-ORG-05 | `AssignRoles` | Set RoleAssignments on a Membership | `RolesChanged` |
| CMD-ORG-06 | `UpdateOrgProfile` | Name, logo | `OrgProfileUpdated` |
| CMD-ORG-07 | `UpdateSmtpSettings` | Email delivery config | `SmtpSettingsUpdated` |

### 5.2 Auth (Login)

| ID | Command | Does | Emits |
|----|---------|------|-------|
| CMD-AUTH-01 | `LoginWithPassword` | Email + password → session | *(session only; audit optional)* |
| CMD-AUTH-02 | `RequestPasswordReset` | Send reset link | `PasswordResetRequested` |
| CMD-AUTH-03 | `ResetPassword` | Set new password from token | `PasswordResetCompleted` |

### 5.3 Requests (Core)

| ID | Command | Does | Emits |
|----|---------|------|-------|
| CMD-REQ-01 | `CreateRequestDraft` | New Request in `draft` | `RequestCreated` |
| CMD-REQ-02 | `UpdateRequestDraft` | Edit content while `draft` | `RequestDraftUpdated` |
| CMD-REQ-03 | `DeleteRequestDraft` | Remove a `draft` only | `RequestDraftDeleted` |
| CMD-REQ-04 | `SetApproverChain` | Ordered approvers (max 15) while `draft` | `ApproverChainSet` |
| CMD-REQ-05 | `SubmitRequest` | `draft` → `pending`; first RequestStep → `active` | `RequestSubmitted` |
| CMD-REQ-06 | `ApproveRequestStep` | Current approver approves active step | `RequestStepApproved` / `RequestApproved` |
| CMD-REQ-07 | `RejectRequest` | Final reject (comment required) | `RequestRejected` |
| CMD-REQ-08 | `ReturnRequest` | Return + Resume Point (comment required) | `RequestReturned` |
| CMD-REQ-09 | `ResubmitRequest` | Requester sends a returned request again | `RequestResubmitted` |
| CMD-REQ-10 | `AddRequestComment` | Comment tied to an action / timeline | `RequestCommentAdded` |
| CMD-REQ-11 | `CancelRequest` | Withdraw → `cancelled` (v1 in requirements; include hook now) | `RequestCancelled` |

> **Return options** (Doc 8 §3a) live *inside* `ReturnRequest` as a field: resume at current step,
> earlier step, or restart from step 1 — never forward.

### 5.4 Help Desk module (MVP — tickets)

Tickets are a **Module**, not the Core Request. Same command style.

| ID | Command | Does | Emits |
|----|---------|------|-------|
| CMD-TKT-01 | `CreateTicket` | Staff raises a ticket | `TicketCreated` |
| CMD-TKT-02 | `PickupTicket` | Agent claims from team queue | `TicketPickedUp` |
| CMD-TKT-03 | `AssignTicket` | Team lead assigns | `TicketAssigned` |
| CMD-TKT-04 | `ReassignTicket` | Move agent or team | `TicketReassigned` |
| CMD-TKT-05 | `CommentOnTicket` | Public comment (reporter ↔ agent) | `TicketCommented` |
| CMD-TKT-06 | `ResolveTicket` | Mark resolved | `TicketResolved` |
| CMD-TKT-07 | `CloseTicket` | Reporter confirms / close | `TicketClosed` |
| CMD-TKT-08 | `ReopenTicket` | Not fixed → reopen | `TicketReopened` |

---

## 6. MVP queries (reads — not CQRS)

Plain query services for now. Same permission rules as commands.

| ID | Query | For |
|----|-------|-----|
| QRY-01 | `GetWaitingOnMe` | Approvals + tickets the actor must act on |
| QRY-02 | `GetMyRequests` | Requester's requests + status + current holder |
| QRY-03 | `GetMyTickets` | Reporter's tickets |
| QRY-04 | `GetRequestDetail` | Request + steps + timeline |
| QRY-05 | `GetTicketDetail` | Ticket + comments + timeline |
| QRY-06 | `GetTeamTicketQueue` | Open tickets for an agent's team |
| QRY-07 | `GetAuditTimeline` | Ordered AuditEntries for a request/ticket |

---

## 7. Event listeners (MVP)

| On event… | Then… |
|-----------|--------|
| Any successful command that changes state | Append **AuditEntry** (who, what, when, comment) |
| `RequestSubmitted` / step becomes active | Email current approver |
| `RequestApproved` / `RequestRejected` / `RequestReturned` | Email requester |
| `TicketAssigned` / `TicketPickedUp` / `TicketCommented` / `TicketResolved` | Email the relevant people |

Listeners must be **safe to retry** (idempotent where possible). Failures in email must not undo the command.

---

## 8. Stack choices (locked for build)

| Part | Choice | Note |
|------|--------|------|
| Backend language | **Go** | Stable, self-host friendly, small binary |
| App UI | **Vite + React** (TypeScript) | Logged-in product — lean/fast; talks to the API |
| Marketing / docs | **Next.js** (TypeScript) | Public SEO pages only; links to the app |
| Commands / events | Plain Go handlers + in-process events | MediatR *pattern*, not a Nest-style framework |
| Database | PostgreSQL | One DB |
| DB access | `pgx` + SQL (sqlc optional) | Explicit queries; migrations via goose or golang-migrate |
| Tests | Go `testing` | Especially every request/ticket transition |
| Deploy | Docker + compose | `docker compose up` |

---

## 9. Maps to (forward links)

- **Doc 10** — C4 context / containers (Go API + Vite app + Next marketing + Postgres).
- **Doc 11** — HTTP API: each route maps to one Command or Query above.
- **Doc 12** — Data model / schema from Doc 7, plus Ticket entities for the module.
- **Doc 13** — Permissions matrix.
- **Doc 14** — Go package layout.
- **ADR 001** — Go + Vite/React + Next marketing + Postgres.
- **Project board** — `docs/project/` tickets (Notion-ready).
- **Wireframes** — every button calls a Command; lists call Queries.

---

*Previous: **08 — Workflows & State Diagrams**. Next: **10 — C4** … through **14** (pre-code spine done).*
