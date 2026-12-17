# SignOff — Requirements & User Stories

> Doc 5 of the pre-code chain. Depends on Docs 1–4.
> Plain language. These are **the "what"**, written from real personas. No tech.

**Format:** *As a `<persona>`, I want `<something>`, so that `<benefit>`.* Each has acceptance checks.
**Word:** the docs say **request**; the business says **memo** — same thing until Doc 6 locks the word.

---

## 1. Scope key

- **[MVP]** — must exist for the first usable version (the engine).
- **[NEXT]** — the module/platform layer, right after MVP.
- **[LATER]** — the long-term direction (Doc 2 §4). Listed so we don't design ourselves into a corner.

---

## 2. Requester stories (P1)

### R1 [MVP] Create a request
As a **member**, I want to create a request from a form, so I can ask for something the right way.
- The form is chosen from an available **memo type / flow**.
- Required fields are enforced before submit.
- I can save a draft and come back.

### R2 [MVP] See who it goes to
As a **member**, I want to see the approval steps before I submit, so I know what happens next.
- Shows each step (who/which role, in order).
- Shows who the *current* holder would be.

### R3 [MVP] Track status
As a **member**, I want to see where my request is, so I'm not chasing people.
- Status: draft → pending → approved / rejected / cancelled (a **return** keeps it live — Doc 8 §3a).
- Shows whose desk it's on right now.
- Full history visible (who did what, when).

### R4 [MVP] Get told when it moves
As a **member**, I want to be notified when my request is decided, so I can act.
- Notification on approve / reject / return / needs-info.
- Channel-agnostic (email first; chat later — Doc 2 §3.4).

### R5 [MVP] Cancel / withdraw
As a **member**, I want to withdraw my own request while it's still pending.

### R6 [NEXT] Reuse a request
As a **member**, I want to resubmit a previous request as a new one, so I don't refill everything.

---

## 3. Approver stories (P2)

### A1 [MVP] See my queue
As an **approver**, I want one list of only what's waiting on *me*, so I don't hunt across tools.
- Lists only items where I'm the current step (or one I'm eligible to claim).
- Sorted by oldest / most urgent.

### A2 [MVP] Decide in under a minute
As an **approver**, I want to approve, return, or reject with a comment, so decisions are fast.
- All actions available in one place.
- Return / reject **require a reason**; approve comment is optional.
- Works on a phone as easily as desktop.

### A2b [MVP] Choose where a return lands
As an **approver**, I want to send a request back to the right point, so it doesn't re-walk everyone.
- Options: **to the requester** (resumes at my step), **to an earlier step** (never forward), or **restart**.
- Every return is audited with its reason + resume point.

### A3 [MVP] See the context
As an **approver**, I want the full request + its history, so I decide with the facts.

### A4 [MVP] Act out of order? No by default
As a **flow admin**, I want ordered steps respected, so nobody approves before their turn.
- A step is only actionable when it's the current step. *(Parallel/optional steps = [NEXT].)*

### A5 [NEXT] Act from chat
As an **approver**, I want to approve from Slack / Teams / WhatsApp, so I can decide on the go.
- Same permission check as in-app (Doc 2 §3.3). No security shortcut.

### A6 [NEXT] Delegate / reassign
As an **approver**, I want to hand a step to someone else when I'm away, so it doesn't stall.
- Every delegation is audited.

---

## 4. Org Admin stories (P3)

### S1 [MVP] Manage members
As an **org admin**, I want to invite / remove members and give them roles, so the right people are in.
- Roles are **separable bundles** (Doc 4 §4): User / Flow / Audit / Billing can be granted apart.

### S2 [MVP] Build a flow
As an **org admin**, I want to define who approves what, in what order, so it matches our real process.
- Pick approvers per step from the org's members (person **or** role).
- Order the steps; require ≥1 step.

### S3 [MVP] Templates (own)
As an **org admin**, I want to save a flow as a **template**, so we reuse it.
- Internal templates, editable.
- Start a new flow from a template.

### S4 [MVP] Manage the audit trail
As an **audit/compliance** holder, I want to read and export the full history, so we can prove decisions.
- Read-only, tamper-evident record.
- Can be split away from user/flow admin (Doc 4 §4).

### S5 [NEXT] Turn modules on/off
As an **org admin**, I want to enable only the modules we use, so the app stays lean.
- Modules are off until switched on (Doc 2 §3.2).

### S6 [NEXT] Publish / copy a template
As an **org admin**, I want to publish a template publicly, or copy someone else's, so standards spread.
- Copy-on-import: the copy is mine, the original isn't touched.
- Public publish is opt-in and reviewable.

### S7 [LATER] Bring our own identity
As an **enterprise admin**, I want SSO / Azure AD login + import users, so we don't manage two logins.
- Users can exist without a local password (Doc 1 §10.6).

### S8 [LATER] Build a flow by chatting
As an **org admin**, I want to describe a flow in plain language and have it proposed for me to confirm.

---

## 5. Buyer / Operator constraints (P4, P5 — not features, but requirements)

- **C1 [MVP]** Self-hostable on **one small VPS**, cheap to run (Doc 2 §3.8).
- **C2 [MVP]** Backups that are actually restorable; near-zero data loss (Doc 3 §5).
- **C3 [MVP]** Encrypted in transit + at rest; data-protection ready (GDPR/UK/US — Doc 2 §3.9).
- **C4 [MVP]** Standard, portable tech — no vendor lock-in (Doc 2 §3.6).
- **C5 [NEXT]** Feature flags so one codebase serves free / freemium / premium (Doc 2 §3.7).

---

## 6. Non-functional requirements (thin here — full detail in Doc 16)

| Area | Requirement (MVP) |
|------|-------------------|
| Security | least privilege, audited, no plaintext secrets, patch SLAs |
| Privacy | data minimisation, retention + delete, lawful basis |
| Performance | approver action < 1 min; lists load fast on phone |
| Reliability | no lost approvals; recoverable from backup |
| Portability | runs on Postgres + one box; no cloud-only service required |
| Auditability | every state change has an actor + timestamp |

---

## 7. Out of scope (repeated so it stays dead)

- Real e-signature · payments · full HR/ERP · a marketplace · native mobile apps (web first).

---

*Next doc: **06 — Domain Glossary (ubiquitous language)**. Then 07 — Domain Model.*
