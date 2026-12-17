# SignOff — Domain Glossary (Ubiquitous Language)

> Doc 6 of the pre-code chain. Depends on Docs 1–5.
> **One concept = one word.** This doc freezes the vocabulary so the model, the API, the DB, and the UI
> all use the *same* words. If code and business disagree here, everything built on top is wrong.

**How to use it:** every later doc and every line of code uses these terms exactly. New word? Add it here.

---

## 1. Word-lock decisions (resolving earlier clashes)

| Clash | Decision | Why |
|-------|----------|-----|
| **request** vs **memo** | Canonical = **Request**. "Memo" survives only as a **per-org display label**. | The model must be generic across businesses; but a bank that says "memo" sees "memo" in the UI. Same object, renameable label. |
| Person vs account | Always say **User** for a human/actor, **Login** for how they authenticate. | Doc 4 §3: a user ≠ a login. Keeps SSO/AD possible later. |
| Role vs position | **Role** = permission bundle. **Requester/Approver** = position on a request. | Prevents the §3/§4 confusion in Doc 4. |
| Tenant vs workspace | Canonical = **Organization (Org)**. | One word everywhere. |

---

## 2. Core terms

| Term | Definition | Is NOT |
|------|-----------|--------|
| **Organization (Org)** | The business using SignOff. The top container: owns users, flows, requests, settings. | A user. A login. A plan. |
| **User** | A person or machine actor with an identity in the system. Exists once, can belong to many orgs. | An email or password (that's a Login). |
| **Login / Identity** | *How* a user authenticates (password, OAuth, SSO/AD later). A user may have 0, 1, or many. | The user. |
| **Membership** | The link between a **User** and an **Org**; carries that user's roles *in that org*. | A role itself. |
| **Member** | A user in an org with the baseline ability to raise requests and be picked as an approver. | An admin. |
| **Role** | A **separable permission bundle** (User Admin, Flow Admin, Audit, Billing, Owner…). Composable. | A position on a request. |
| **Invite** | An offer to join an org, accepted → creates a Membership. | A user. |
| **Flow** | The **definition** of how a type of request gets approved: an ordered list of steps. | A specific request. |
| **Step** | One stage in a Flow; names who approves there (a person or a role/group, resolved at runtime). | An approval action. |
| **Template** | A saved, reusable **Flow** (internal to an org, or published publicly to copy). | A locked-in process — always copyable/editable. |
| **Request** (aka memo) | One actual submission moving through a Flow. Has a requester, current step, status, and history. | A Flow (that's the definition). |
| **Requester** | The user who raised a **Request** (a *position*, chosen per request). | A role. |
| **Approver** | The user (or group/role holder) who must act on a **Step** (a *position*, chosen per request). | A role. |
| **Approval / Decision** | The recorded outcome of an approver acting on a step: **approved / rejected / returned**. | The request itself. |
| **Return** | A **non-terminal** decision: send a request *back* to a chosen **Resume Point** with a reason. The opposite of terminal reject. | Starting a new request. |
| **Resume Point** | **Where a returned request restarts.** Can only be **the current step or earlier** — never forward. | A new flow. |
| **Revision** | A frozen snapshot of a request's **content** each time it changes, so we can show *what changed*. | The request's current state. |
| **Change Set** | The **diff** between two revisions (field-level: "amount 5,000 → 7,000"). | A comment. |
| **Audit Entry** | An immutable record of "who did what, when, on what". Tamper-evident. | An editable log. |
| **Audit Trail** | The full, ordered set of Audit Entries for an org/request. | A report you can quietly edit. |

---

## 3. Statuses (freeze the words now)

**Request status:** `draft` → `pending` → (`approved` \| `rejected` \| `cancelled`).
- A **Return** is a **step** outcome, not a request status. It sends the request back to a **Resume
  Point** (an earlier step, or the requester) — the request stays `pending` (or returns to `draft` if it
  went to the requester). See Doc 8 §3a.

**Step status:** `waiting` → `active` → (`approved` \| `returned` \| `rejected`).

*(One active step at a time in MVP — Doc 5 A4.)*

---

## 4. Platform & lifecycle terms

| Term | Definition | Is NOT |
|------|-----------|--------|
| **Module** | An optional feature area (e.g. support tickets) an org switches on/off. | Part of the core. |
| **Core** | Approvals + routing + audit trail. Always on, always present. | A module. |
| **Feature Flag** | A switch that turns a feature on/off and points it at an **edition/package**. | A user permission. |
| **Edition / Package** | Open-source · Freemium · Premium — **same product spine** (commands, API, audit). OSS ships core; managed may add **private packages**. Not a second product. | A full fork that drifts. All paid logic in public code behind a flag anyone can flip. |
| **Channel** | An external front door (web UI, HTTP API, email, Slack, Teams, WhatsApp, agent tools) to the same actions. | A separate app with its own rules. |
| **Notification** | A message that something happened; channel-agnostic. | An action. |
| **Command** | An explicit intent to *change* something ("Approve this Request"). One handler owns the rules + write. | A UI button. A free-form chat reply. |
| **Handler** | The single place that executes a Command (permissions, state change, DB write). | A controller full of business logic. |
| **Domain Event** | A fact that a Command succeeded ("RequestSubmitted"). Used for audit + notifications. | The source of truth. A Command. |
| **Query** | A read-only ask ("Waiting on me"). No state change. | A Command. |

---

## 5. Reserved / avoid (don't invent synonyms)

- Don't say "task", "ticket", "form", "case", "document" for a Request — those are **modules** or fields.
- Don't say "admin" without saying *which* bundle (User / Flow / Audit / Billing).
- Don't say "account" without specifying **User** vs **Org** vs **Login**.
- Don't say "workflow" loosely — use **Flow** (definition) vs **Request** (instance).

---

## 6. Maps to (for the next docs)

- **Doc 7 (Domain Model)** — turns this list into entities + relationships (Org, User, Membership, Flow,
  Step, Template, Request, Approval, AuditEntry).
- **Doc 8 (Workflows)** — uses the frozen **statuses** in §3.
- **Doc 9** — Architecture & Command Catalog (Commands / Events / Queries).
- **Doc 10–12** — C4, API + DB use these exact names (e.g. `Org`, `Request`, `Flow`, `Step`).

---

*Next doc: **07 — Domain Model Diagram**. Then 08 — Workflows / State Diagrams.*
