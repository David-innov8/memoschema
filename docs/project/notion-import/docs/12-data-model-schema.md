# SignOff — Data Model / PostgreSQL Schema

> Doc 12 of the pre-code chain. Depends on Docs 1–11.
> Turns Doc 7 entities (+ Help Desk) into **tables**. Snake_case in the DB; Doc 6 words in the product.
> Not runnable SQL yet — enough to write migrations without guessing.

---

## 1. Conventions

| Rule | Choice |
|------|--------|
| IDs | `uuid` primary keys (`gen_random_uuid()`) |
| Time | `timestamptz`, UTC |
| Soft delete | **Users/memberships:** deactivate flags. **Audit:** never delete. Drafts may hard-delete. |
| Org boundary | Almost every row has `org_id` (except global `users` / `logins`) |
| Money / enums | Text / check constraints for statuses |
| Migrations | goose or golang-migrate (Doc 9) |

---

## 2. Enums (statuses)

| Name | Values |
|------|--------|
| `request_status` | `draft`, `pending`, `approved`, `rejected`, `cancelled` |
| `request_step_status` | `waiting`, `active`, `approved`, `returned`, `rejected` |
| `decision_outcome` | `approved`, `returned`, `rejected` |
| `resume_mode` | `current`, `step`, `restart` *(on return decisions)* |
| `flow_status` | `draft`, `published`, `archived` |
| `invite_status` | `pending`, `accepted`, `revoked`, `expired` |
| `ticket_status` | `open`, `in_progress`, `resolved`, `closed`, `reopened` |
| `ticket_priority` | `low`, `medium`, `high`, `urgent` |
| `login_provider` | `password` *(SSO later)* |

---

## 3. Identity & access

### `users`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `display_name` | text | |
| `primary_email` | citext unique | Login hint; not the only identity forever |
| `created_at` | timestamptz | |
| `updated_at` | timestamptz | |

### `logins`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `user_id` | uuid → users | |
| `provider` | login_provider | MVP: `password` |
| `email` | citext | For password provider |
| `password_hash` | text null | Null if SSO later |
| `created_at` | timestamptz | |

Unique `(provider, email)` where email is not null.

### `orgs`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `name` | text | |
| `logo_url` | text null | |
| `created_at` | timestamptz | |
| `updated_at` | timestamptz | |

### `memberships`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `user_id` | uuid → users | |
| `job_title` | text null | |
| `is_active` | boolean | Deactivate = false; never hard-delete |
| `created_at` | timestamptz | |

Unique `(org_id, user_id)`.

### `roles`
Seeded capability bundles per org **or** global codes reused per org.

| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid null → orgs | Null = system preset |
| `code` | text | e.g. `owner`, `user_admin`, `flow_admin`, `audit`, `member`, `agent`, `team_lead` |
| `name` | text | |

Unique `(org_id, code)`.

### `role_assignments`
| Column | Type | Notes |
|--------|------|-------|
| `membership_id` | uuid → memberships | |
| `role_id` | uuid → roles | |
| PK | `(membership_id, role_id)` | |

### `invites`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `email` | citext | |
| `token_hash` | text | Store hash, not raw token |
| `status` | invite_status | |
| `invited_by_user_id` | uuid → users | |
| `expires_at` | timestamptz | |
| `created_at` | timestamptz | |

### `departments` *(MVP lean — USR / admin)*
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `name` | text | |
| Unique | `(org_id, name)` | |

Optional on membership: `department_id` uuid null.

### `teams` *(Help Desk queues)*
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `name` | text | IT, Facilities, HR, … |
| Unique | `(org_id, name)` | |

### `team_members`
| Column | Type | Notes |
|--------|------|-------|
| `team_id` | uuid → teams | |
| `membership_id` | uuid → memberships | |
| PK | `(team_id, membership_id)` | |

---

## 4. Approval definition (Flow)

### `flows`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `name` | text | e.g. Internal memo |
| `status` | flow_status | |
| `created_at` | timestamptz | |

### `flow_versions`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `flow_id` | uuid → flows | |
| `version_number` | int | Monotonic per flow |
| `published_at` | timestamptz null | |
| Unique | `(flow_id, version_number)` | |

### `steps` *(definition lines on a version)*
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `flow_version_id` | uuid → flow_versions | |
| `position` | int | 0-based order |
| `approver_user_id` | uuid null → users | Person **or** |
| `approver_role_id` | uuid null → roles | Role — exactly one set in MVP |
| Check | one of user/role not both null | |

Unique `(flow_version_id, position)`.

### `templates`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `name` | text | |
| `flow_version_id` | uuid → flow_versions | Snapshot saved as template |
| `is_public` | boolean | Default false |

> MVP can ship with one built-in “Internal memo” flow; custom builder = v1.

---

## 5. Approval reality (Request)

### `requests`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `number` | text | Human ref, e.g. `REQ-1042`; unique per org |
| `flow_version_id` | uuid → flow_versions | Pinned rules |
| `requester_user_id` | uuid → users | |
| `title` | text | |
| `body` | text | |
| `status` | request_status | |
| `current_step_position` | int null | Convenience for “who has it” |
| `submitted_at` | timestamptz null | |
| `completed_at` | timestamptz null | |
| `created_at` | timestamptz | |
| `updated_at` | timestamptz | |

Indexes: `(org_id, status)`, `(org_id, requester_user_id)`, `(org_id, number)`.

### `request_steps`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `request_id` | uuid → requests | |
| `step_id` | uuid null → steps | Null if ad-hoc chain from `SetApproverChain` |
| `position` | int | |
| `approver_user_id` | uuid → users | **Resolved** person for this instance |
| `status` | request_step_status | |
| `activated_at` | timestamptz null | |
| `decided_at` | timestamptz null | |

Unique `(request_id, position)`.  
Partial unique optional: one `active` per request (enforce in handler + index if desired).

### `decisions`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `request_step_id` | uuid → request_steps | |
| `actor_user_id` | uuid → users | |
| `outcome` | decision_outcome | |
| `comment` | text null | Required for return/reject in app layer |
| `resume_mode` | resume_mode null | Only for `returned` |
| `resume_step_position` | int null | When `resume_mode = step` |
| `created_at` | timestamptz | |

Append-only. Never update/delete.

### `request_comments` *(optional separate from decisions)*
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `request_id` | uuid → requests | |
| `author_user_id` | uuid → users | |
| `body` | text | |
| `created_at` | timestamptz | |

Append-only.

---

## 6. Help Desk (module)

### `ticket_categories`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `name` | text | |
| `team_id` | uuid → teams | Queue mapping |
| Unique | `(org_id, name)` | |

### `tickets`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `number` | text | e.g. `TKT-88`; unique per org |
| `reporter_user_id` | uuid → users | |
| `category_id` | uuid → ticket_categories | |
| `team_id` | uuid → teams | Denormalized from category at create |
| `assignee_user_id` | uuid null → users | |
| `title` | text | |
| `description` | text | |
| `priority` | ticket_priority | |
| `status` | ticket_status | |
| `created_at` | timestamptz | |
| `updated_at` | timestamptz | |
| `resolved_at` | timestamptz null | |
| `closed_at` | timestamptz null | |

Indexes: `(org_id, team_id, status)`, `(org_id, reporter_user_id)`, `(assignee_user_id, status)`.

### `ticket_comments`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `ticket_id` | uuid → tickets | |
| `author_user_id` | uuid → users | |
| `body` | text | |
| `is_internal` | boolean | Default false; internal notes = v1 |
| `created_at` | timestamptz | |

Append-only.

---

## 7. Audit, notifications, settings, mail outbox

### `audit_entries`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `actor_user_id` | uuid null → users | Null = system |
| `action` | text | Command name or event, e.g. `ApproveRequestStep` |
| `resource_type` | text | `request`, `ticket`, `membership`, … |
| `resource_id` | uuid | |
| `comment` | text null | |
| `payload` | jsonb null | Small structured context |
| `prev_hash` | text null | Tamper-evident chain (Doc 3) — can start null, add soon |
| `entry_hash` | text null | |
| `created_at` | timestamptz | |

Index: `(org_id, resource_type, resource_id, created_at)`. **No updates. No deletes.**

### `notifications`
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `user_id` | uuid → users | |
| `channel` | text | `email` MVP |
| `subject` | text | |
| `body` | text | |
| `read_at` | timestamptz null | In-app later |
| `created_at` | timestamptz | |

### `org_smtp_settings`
| Column | Type | Notes |
|--------|------|-------|
| `org_id` | uuid PK → orgs | One row per org |
| `host` | text | |
| `port` | int | |
| `username` | text null | |
| `password_encrypted` | text null | Encrypt at rest |
| `from_address` | text | |
| `use_tls` | boolean | |

### `org_modules`
| Column | Type | Notes |
|--------|------|-------|
| `org_id` | uuid → orgs | |
| `module_code` | text | e.g. `helpdesk` |
| `enabled` | boolean | |
| PK | `(org_id, module_code)` | |

### `mail_outbox` *(worker)*
| Column | Type | Notes |
|--------|------|-------|
| `id` | uuid PK | |
| `org_id` | uuid → orgs | |
| `to_address` | text | |
| `subject` | text | |
| `body` | text | |
| `status` | text | `pending`, `sent`, `failed` |
| `attempts` | int | |
| `next_attempt_at` | timestamptz | |
| `last_error` | text null | |
| `created_at` | timestamptz | |

Command commits DB + outbox row in **one transaction**; worker sends mail (Doc 10).

---

## 8. ER sketch (core + tickets)

```mermaid
erDiagram
    orgs ||--o{ memberships : has
    users ||--o{ memberships : joins
    users ||--o{ logins : has
    memberships ||--o{ role_assignments : holds
    orgs ||--o{ flows : owns
    flows ||--o{ flow_versions : versions
    flow_versions ||--o{ steps : defines
    orgs ||--o{ requests : contains
    flow_versions ||--o{ requests : pins
    requests ||--o{ request_steps : walks
    request_steps ||--o{ decisions : records
    orgs ||--o{ teams : has
    teams ||--o{ tickets : queues
    tickets ||--o{ ticket_comments : has
    orgs ||--o{ audit_entries : logs
```

---

## 9. MVP seed data (on first boot)

1. System role presets: `owner`, `user_admin`, `flow_admin`, `audit`, `member`, `agent`, `team_lead`
2. For new org: enable Core; optionally enable `helpdesk`
3. Default flow “Internal memo” → flow_version `1` with steps filled at submit via `SetApproverChain` (ad-hoc approvers OK for MVP)
4. Default teams + categories: IT, Facilities, HR, Admin, Feedback

---

## 10. Explicitly deferred columns / tables

| Later | Why |
|-------|-----|
| Attachments / object storage keys | v1 |
| Anonymous ticket reporter hiding | v1 |
| Revisions / change sets on request body | flagged in Doc 8 §6a |
| Line manager on membership | v1 routing |
| Feature flags / editions table | when packaging needs it |
| Sessions table | if not using signed cookies only |

---

## 11. Maps to (forward links)

- **Doc 11** — routes read/write these tables via Commands/Queries.
- **Doc 13** — Go packages: `internal/postgres`, migrations, sqlc/pgx.
- **Migrations** — one folder; auto-apply on upgrade (HST-05).

---

*Previous: **11 — HTTP API**. Next: **13 — Permissions** → **14 — Go layout** + **ADR 001** (done).*
