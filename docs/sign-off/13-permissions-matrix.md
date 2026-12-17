# SignOff — Permission Matrix (MVP)

> Doc 13 of the pre-code chain. Depends on Docs 1–12 (especially 04 Roles, 09 Commands, 11 HTTP API, 12 Schema).
> Expands Doc 11 §9 ("Who may call what") into a full role × action matrix.
> This doc is **not code** — it is the spec the Go handlers/middleware in Doc 14 (Go layout) must enforce.

---

## 1. Principles

| Rule | Meaning |
|------|---------|
| **Least privilege by default** | A new member starts as `Member` (raise requests, be picked as approver) — nothing more. |
| **Power is per-org** | Roles are scoped to an org. The same human can be `Owner` in org A and `Member` in org B. |
| **Roles are composable bundles** | `Owner` = User Admin + Flow Admin + Audit bundled. A business can split them (e.g. auditor sees audit only, cannot manage users). |
| **Requester / Approver are positions, not roles** | Who approves is chosen per request/flow at runtime. Approving requires being the **current step approver** (resolved person), not just holding a role. |
| **One door** | Web UI, API, chat, and agents all use the same permission checks. No agent shortcuts. |
| **Audit always** | Every privileged action writes an `AuditEntry` (who, what, when, comment). |
---

## 2. Role × Action matrix

Legend: `✅` allowed, `⚠️` allowed with condition, `❌` not allowed, `—` not applicable.

| Action | Resource | Owner | User Admin | Flow Admin | Audit/Compliance | Member | Integration |
|--------|----------|-------|------------|------------|------------------|--------|-------------|
| **Invite user** | Org / membership | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| **Accept invite** | Org / membership | ✅ (as invitee) | ✅ (as invitee) | ✅ (as invitee) | ✅ (as invitee) | ✅ (as invitee) | ❌ |
| **Deactivate membership** | Membership | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| **Reactivate membership** | Membership | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| **Assign roles** | Membership | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| **Update org profile** | Org | ✅ | ⚠️ (name only) | ❌ | ❌ | ❌ | ❌ |
| **Update SMTP settings** | Org | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| **Enable/disable modules** | Org | ✅ | ❌ | ✅ | ❌ | ❌ | ❌ |
| **Build / edit flows** | Flow | ✅ | ❌ | ✅ | ❌ | ❌ | ❌ |
| **Publish flow** | Flow | ✅ | ❌ | ✅ | ❌ | ❌ | ❌ |
| **Save / use template** | Template | ✅ | ❌ | ✅ | ❌ | ✅ (use) | ❌ |
| **Create request draft** | Request | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ (scoped) |
| **Edit / delete own draft** | Request | ✅ | ✅ | ✅ | ✅ | ✅ (own only) | ⚠️ (scoped) |
| **Set approver chain** | Request | ✅ | ✅ | ✅ | ✅ | ✅ (owner of draft) | ⚠️ (scoped) |
| **Submit request** | Request | ✅ | ✅ | ✅ | ✅ | ✅ (owner) | ⚠️ (scoped) |
| **Approve current step** | Request step | ⚠️ (if current approver) | ⚠️ (if current approver) | ⚠️ (if current approver) | ⚠️ (if current approver) | ⚠️ (if current approver) | ❌ |
| **Reject request** | Request | ⚠️ (if current approver) | ⚠️ (if current approver) | ⚠️ (if current approver) | ⚠️ (if current approver) | ⚠️ (if current approver) | ❌ |
| **Return request** | Request step | ⚠️ (if current approver) | ⚠️ (if current approver) | ⚠️ (if current approver) | ⚠️ (if current approver) | ⚠️ (if current approver) | ❌ |
| **Resubmit request** | Request | ✅ | ✅ | ✅ | ✅ | ✅ (requester) | ⚠️ (scoped) |
| **Add comment** | Request / ticket | ✅ | ✅ | ✅ | ✅ | ✅ (involved) | ⚠️ (scoped) |
| **Cancel own request** | Request | ✅ | ✅ | ✅ | ✅ | ✅ (requester, draft/pending) | ⚠️ (scoped) |
| **View own requests** | Request | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ (scoped) |
| **View all org requests** | Request | ✅ | ✅ | ✅ | ✅ | ❌ | ⚠️ (scoped) |
| **Create ticket** | Ticket | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ (scoped) |
| **Pickup ticket** | Ticket | ✅ | ❌ | ❌ | ❌ | ⚠️ (if agent/team_lead on team) | ❌ |
| **Assign ticket** | Ticket | ✅ | ❌ | ❌ | ❌ | ⚠️ (if team_lead on team) | ❌ |
| **Resolve ticket** | Ticket | ✅ | ❌ | ❌ | ❌ | ⚠️ (if assignee/team_lead) | ⚠️ (scoped) |
| **Close ticket** | Ticket | ✅ | ❌ | ❌ | ❌ | ✅ (reporter) | ⚠️ (scoped) |
| **Reopen ticket** | Ticket | ✅ | ❌ | ❌ | ❌ | ⚠️ (reporter/agent) | ⚠️ (scoped) |
| **Comment on ticket** | Ticket | ✅ | ✅ | ✅ | ✅ | ✅ (reporter/assignee/team) | ⚠️ (scoped) |
| **View team queue** | Ticket | ✅ | ❌ | ❌ | ❌ | ⚠️ (if agent/team_lead on team) | ❌ |
| **View own tickets** | Ticket | ✅ | ✅ | ✅ | ✅ | ✅ | ⚠️ (scoped) |
| **Read audit trail** | AuditEntry | ✅ | ❌ | ❌ | ✅ | ❌ | ⚠️ (scoped) |
| **Export audit** | AuditEntry | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ |

---

## 3. Resource-level rules

### 3.1 Requests (Core)

- **Create / edit / delete / submit / cancel**: only the requester (owner) of the draft, while status is `draft` (cancel allowed in `pending` too).
- **Set approver chain**: requester of the draft; max 15 approvers, ordered.
- **Approve / reject / return**: must be the **resolved `approver_user_id`** on the active `request_step`. Being an `Owner` or `User Admin` does **not** let you approve someone else's step unless you are the current step approver.
  - Reject and Return require a non-empty `comment`. Approve does not.
- **Resubmit**: requester only, on a returned request.
- **View**: members see their own requests; `Owner`/`User Admin`/`Flow Admin`/`Audit` see all org requests.

### 3.2 Help Desk tickets (module)

- **Create**: any member in the org (if `helpdesk` module enabled).
- **Pickup**: agent or `team_lead` on the ticket's team, from the team queue.
- **Assign / Reassign**: `team_lead` on the team (or `Owner`).
- **Resolve**: assignee or `team_lead`.
- **Close**: reporter (confirms resolution).
- **Reopen**: reporter or assignee/team lead.
- **Comment**: reporter, assignee, team members; `is_internal` default false (internal notes v1).
- **View**: members see own tickets; agents/team leads see their team queue; `Owner`/admins see all.

### 3.3 Org & membership

- `Owner` can do everything including transfer/delete org (transfer is fixed to one per org).
- `User Admin`: invites, deactivate/reactivate, assign roles, org profile (name), SMTP.
- `Flow Admin`: flows, templates, modules on/off.
- `Audit/Compliance`: read-only audit trail + exports. Cannot edit anything.
- Roles are composable — an org can grant any subset independently.

### 3.4 Flows & templates

- Build/edit/publish flows: `Owner`, `Flow Admin`.
- Save/use template: `Owner`/`Flow Admin` save; any `Member` use.
- MVP ships with one built-in "Internal memo" flow; custom builder is v1.

---

## 4. Hard rules that must hold

1. **Roles are per-org.** `memberships` carry `role_assignments`; nothing is global.
2. **Approving is a position.** `Owner` ≠ automatic approver. The current step approver is resolved on `request_steps.approver_user_id`.
3. **Return never forward.** `resume_mode` ∈ {`current`, `step`, `restart`}; `step` ≤ current position.
4. **Comment required.** Reject and Return decisions require `decisions.comment` non-null.
5. **Every privileged action audited.** `AuditEntry` written in the same transaction as the command.
6. **No agent shortcuts.** Agents/API clients use the same routes and same permission checks as the UI.
7. **Soft delete only.** Users/memberships deactivate via `is_active = false`; audit rows never deleted.

---

## 5. Maps to (forward links)

- **Doc 11 §9** — this matrix expands that sketch into the full spec.
- **Doc 12** — tables enforced: `roles`, `role_assignments`, `memberships`, `request_steps.approver_user_id`, `audit_entries`.
- **Doc 14 (Go layout)** — handler authorization middleware + per-command permission checks implement this matrix.
- **Doc 11 §3** — handlers return `403 FORBIDDEN` when a row above is `❌`/`⚠️` unmet.
- **ADR 001** — stack locked; this matrix is stack-agnostic but enforced in Go.
- **Project board** — `docs/project/` (Notion-ready tickets).

---

*Previous: **12 — Data model / PostgreSQL schema**. Next: **14 — Go package layout** (done). Pre-code spine complete.*

