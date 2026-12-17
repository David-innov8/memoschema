# Signoff — Requirements

## Summary

**Signoff is an internal business tool that gives a company one place for every office request.**

Staff use it to send memos and requests that need approval (leave, purchases, expenses, contracts and more), and to raise support tickets and complaints (IT, facilities, HR). Every request goes to the right people, every decision and comment is recorded forever, and anyone can see where their request is stuck.

It can be **self-hosted** for free (run it on your own server with one command) or used as a **managed** service (we host it).

**One-liner:** *One place for every office request — approvals and support.*

---

## The problem

In most companies, getting a "yes" or getting something fixed is slow, messy and invisible:

- **Paper and email chaos.** Memos are printed and walked from office to office, or sent as email chains. Files get lost, buried in inboxes, or sit on someone's desk for weeks.
- **Nobody knows where it is.** "Has my leave been approved?" means calling or chasing people. The requester can't see who is holding it up.
- **Approvers are a bottleneck.** When a manager travels or goes on leave, everything waiting on them freezes.
- **Sending back means starting over.** One small correction often means the whole memo goes back through every approver again.
- **No record you can trust.** Who approved this purchase? When? Why was it rejected? Answers live in people's memories or deleted emails, which is a problem for audits and disputes.
- **Complaints disappear.** IT issues, broken equipment and staff complaints are raised by word of mouth or WhatsApp and get forgotten. Nobody owns them, nothing is tracked, and sensitive complaints aren't private.
- **Too many tools, or too expensive ones.** Companies either juggle email, spreadsheets and WhatsApp, or pay for big enterprise software they don't need — and often can't host it on their own servers.

## How Signoff solves it

| Problem | Signoff |
|---------|---------|
| Paper and email chaos | Every request is a digital form in one place |
| Nobody knows where it is | Live status: see exactly which step it's on and who has it |
| Approvers are a bottleneck | Reminders, and delegation when someone is away |
| Sending back means starting over | Approver chooses to resume from their step — earlier approvals stay |
| No record you can trust | Permanent audit trail: every action, comment and time, never deleted |
| Complaints disappear | Help desk: every ticket has an owner and a status until it's fixed; sensitive ones stay private |
| Too many / too expensive tools | One simple tool for approvals and support — free to self-host, or managed by us |

**Who it's for:** small and mid-sized companies, schools, NGOs, government agencies and banks — any organisation that still runs approvals on paper, email or WhatsApp.

---

## How to read this

| Priority | Meaning |
|----------|---------|
| **MVP** | Must ship in the first version |
| **v1** | Soon after MVP |
| **Later** | Roadmap / nice-to-have |

IDs (e.g. `APR-05`) let us refer to a requirement in issues and PRs.

---

## Architecture stance (commands, agents, AI)

Signoff is a **system of actions + audit trail**. Screens are one way in; APIs and agents are another.

| Rule | Meaning |
|------|---------|
| **Commands** | Every state change is an explicit command (e.g. `SubmitRequest`, `ApproveRequestStep`) with one handler |
| **Same door** | Web UI, HTTP API, and later agents all call the **same** commands with the **same** permissions |
| **Light events** | After a command succeeds, publish a domain event → audit log + email. Not full CQRS / event sourcing in MVP |
| **AI assists** | Summaries, policy flags, draft comments — helpful inside a step |
| **Humans decide** | Approve / reject / return stay explicit actions by an authorized person (or their delegate later) |

Full command catalog: `docs/sign-off/09-architecture-and-commands.md`.

---

## 1. Users and roles

| ID | Requirement | Priority |
|----|-------------|----------|
| USR-01 | Users have a name, email, department and job title | MVP |
| USR-02 | Users belong to one department and can be in multiple teams | MVP |
| USR-03 | Roles: **Staff**, **Approver**, **Agent** (handles tickets), **Team Lead**, **Admin** | MVP |
| USR-04 | A user can hold multiple roles | MVP |
| USR-05 | Each user has a line manager (used for routing) | v1 |
| USR-06 | Admin can invite, deactivate and reactivate users (never hard-delete; history must stay) | MVP |
| USR-07 | Bulk import users from CSV | v1 |

## 2. Login and access

| ID | Requirement | Priority |
|----|-------------|----------|
| AUTH-01 | Email + password login | MVP |
| AUTH-02 | Password reset by email | MVP |
| AUTH-03 | Sign in with Microsoft / Google (SSO) | v1 |
| AUTH-04 | Two-factor authentication | Later |
| AUTH-05 | Users only see requests/tickets they are allowed to see (see each module) | MVP |

---

## 3. Approvals (Memos and Requests)

The core engine. A **request** is a filled-in form that walks through a chain of approvers in order. A **memo** is the simplest request type (free text + approvers).

### 3.1 Creating a request

| ID | Requirement | Priority |
|----|-------------|----------|
| APR-01 | Create a request as a **Draft** (title, body, request type) | MVP |
| APR-02 | Edit or delete a request while it is still a Draft | MVP |
| APR-03 | Add approvers in order (a **concurrence chain**) | MVP |
| APR-04 | Maximum **15** approvers per request | MVP |
| APR-05 | Reorder or remove approvers while in Draft | MVP |
| APR-06 | Templates can pre-fill the approver chain (e.g. "Line Manager → HR") | v1 |
| APR-07 | Add CC / "for information" people who can view but not approve | v1 |
| APR-08 | Attach files (PDF, images, documents) | v1 |
| APR-09 | Mark a request as **Urgent** | v1 |

### 3.2 Approval flow

| ID | Requirement | Priority |
|----|-------------|----------|
| APR-10 | **Submit** moves a Draft to *Pending* and sends it to approver #1 | MVP |
| APR-11 | Only the **current** approver can act on a request | MVP |
| APR-12 | Approver can **Approve** → moves to the next approver, or the request becomes *Approved* after the last one | MVP |
| APR-13 | Approver can **Reject** → request becomes *Rejected* (final) | MVP |
| APR-14 | Approver can **Return** (send back for fixes) with a required comment | MVP |
| APR-15 | On Return, the approver chooses what happens on resubmit: **Resume here**, **Restart from step N**, or **Full restart** | MVP |
| APR-16 | Requester edits and **Resubmits** a returned request; earlier approvals stay unless a restart was chosen | MVP |
| APR-17 | Requester can **Withdraw** a pending request | v1 |
| APR-18 | Approvers can add a comment on any action | MVP |
| APR-19 | Reject and Return require a comment | MVP |

**Request statuses:** `Draft → Pending → Approved` · `Pending → Returned → Pending` · `Pending → Rejected` · `Pending → Withdrawn`

### 3.3 Smarter routing

| ID | Requirement | Priority |
|----|-------------|----------|
| APR-20 | Route to a **role** instead of a person (e.g. "Finance Manager") | v1 |
| APR-21 | Route to the requester's **line manager** automatically | v1 |
| APR-22 | **Delegation**: an approver on leave hands approvals to someone else for a date range | v1 |
| APR-23 | Conditional routing (e.g. purchases over ₦1,000,000 also go to the CFO) | Later |
| APR-24 | Parallel approval (several people approve at the same step, all or any one) | Later |
| APR-25 | Auto-reminder if an approver hasn't acted after X days | v1 |
| APR-26 | Escalate to the approver's manager after Y days | Later |

### 3.4 Request templates (built-in)

Each template is a form (fields) + a default approver chain. Admins can enable/disable them.

| Area | Templates | Priority |
|------|-----------|----------|
| **General** | Internal memo, Board/management paper | MVP |
| **HR** | Leave request, Overtime, Remote work, Training request, Hiring request, Salary change / promotion, Exit clearance | v1 |
| **Finance** | Purchase request, Expense claim, Travel request, Petty cash, Payment/invoice approval, Budget request, Staff loan / salary advance | v1 |
| **Operations** | Asset request, Supply request, Vehicle/room booking, Visitor pass | Later |
| **IT** | System access request, New software request, Change request | Later |
| **Legal** | Contract sign-off, Policy approval, Vendor onboarding | Later |
| **Sales** | Discount approval, Quote sign-off, Credit limit request | Later |

| ID | Requirement | Priority |
|----|-------------|----------|
| TPL-01 | Admin can create custom templates (form fields + approver chain) without code | v1 |
| TPL-02 | Field types: text, long text, number, money, date, date range, dropdown, file, user picker | v1 |
| TPL-03 | Leave requests track a leave balance per user | Later |

---

## 4. Help Desk (Support Tickets and Complaints)

Internal for now. A **ticket** is a problem report that goes to a team, gets assigned to one person, and is worked until resolved.

### 4.1 Raising a ticket

| ID | Requirement | Priority |
|----|-------------|----------|
| TKT-01 | Any staff member can raise a ticket: title, description, category | MVP |
| TKT-02 | Categories map to a team queue (IT, Facilities, HR, Admin, Feedback) | MVP |
| TKT-03 | Priority: Low, Medium, High, Urgent | MVP |
| TKT-04 | Attach files / screenshots | v1 |
| TKT-05 | **Anonymous** option for sensitive categories (e.g. HR complaints) — the reporter's identity is hidden from agents | v1 |
| TKT-06 | Admin can add/edit categories and which team they go to | v1 |

### 4.2 Handling a ticket

| ID | Requirement | Priority |
|----|-------------|----------|
| TKT-10 | Each team has a **queue** of its tickets | MVP |
| TKT-11 | An agent can **pick up** a ticket, or a team lead can **assign** it | MVP |
| TKT-12 | Statuses: `Open → In Progress → Resolved → Closed`, plus `Reopened` | MVP |
| TKT-13 | Agent and reporter can comment back and forth | MVP |
| TKT-14 | **Internal notes** visible only to the team, not the reporter | v1 |
| TKT-15 | Reporter confirms the fix (→ Closed) or **reopens** it | MVP |
| TKT-16 | Auto-close Resolved tickets after X days with no reply | v1 |
| TKT-17 | Reassign a ticket to another agent or team | MVP |
| TKT-18 | Convert a ticket into an approval request (e.g. "need a new laptop" → Purchase request) | Later |
| TKT-19 | Response/resolution time targets (SLA) per priority, with breach warnings | Later |
| TKT-20 | Reporter satisfaction rating after closing | Later |

### 4.3 Who sees what

| ID | Requirement | Priority |
|----|-------------|----------|
| TKT-30 | Staff see only tickets they raised | MVP |
| TKT-31 | Agents see tickets in their team's queue | MVP |
| TKT-32 | Admins see all tickets | MVP |
| TKT-33 | **Restricted categories** (e.g. HR complaints) are visible only to specifically named people — not the whole team, not general admins | v1 |

---

## 5. Notifications

| ID | Requirement | Priority |
|----|-------------|----------|
| NTF-01 | Email when a request reaches you for approval | MVP |
| NTF-02 | Email the requester when their request is approved, rejected or returned | MVP |
| NTF-03 | Email when a ticket is assigned to you, commented on, or resolved | MVP |
| NTF-04 | In-app notification bell | v1 |
| NTF-05 | Users choose which notifications they get | v1 |
| NTF-06 | Slack / Microsoft Teams notifications | Later |
| NTF-07 | Approve/reject directly from the email or chat message | Later |

## 6. Dashboard and search

| ID | Requirement | Priority |
|----|-------------|----------|
| DSH-01 | **Waiting on me** — approvals and tickets I need to act on | MVP |
| DSH-02 | **My requests** and **My tickets**, with current status and who has it now | MVP |
| DSH-03 | Visual progress for each request (which step it's on) | MVP |
| DSH-04 | Search by title, number, requester, status, type, date | v1 |
| DSH-05 | Filter and sort lists | v1 |
| DSH-06 | **Stuck items** view for admins (waiting longest) | v1 |

## 7. Audit trail and history

| ID | Requirement | Priority |
|----|-------------|----------|
| AUD-01 | Every action is logged: who, what, when, and comment | MVP |
| AUD-02 | Comments and decisions are **never deleted or edited** after posting | MVP |
| AUD-03 | Full timeline view on every request and ticket | MVP |
| AUD-04 | Export a request with its full history as PDF | v1 |
| AUD-05 | Admin action log (user changes, settings changes) | v1 |

## 8. Reports

| ID | Requirement | Priority |
|----|-------------|----------|
| RPT-01 | Number of requests by type and status | v1 |
| RPT-02 | Average approval time, and slowest approval steps | v1 |
| RPT-03 | Tickets by category, average resolution time, per team / agent | v1 |
| RPT-04 | Export reports to CSV / Excel | v1 |
| RPT-05 | Most common problems (ticket categories trending up) | Later |

## 9. Admin and settings

| ID | Requirement | Priority |
|----|-------------|----------|
| ADM-01 | Company profile: name, logo | MVP |
| ADM-02 | Manage departments and teams | MVP |
| ADM-03 | Manage users and roles | MVP |
| ADM-04 | Enable/disable modules (Approvals, Help Desk) | v1 |
| ADM-05 | Manage templates and ticket categories | v1 |
| ADM-06 | Email (SMTP) settings | MVP |
| ADM-07 | Public holidays / working days (for reminders and SLAs) | Later |

---

## 10. Hosting: self-hosted and managed

| ID | Requirement | Priority |
|----|-------------|----------|
| HST-01 | **Self-hosted**: runs with one command (`docker compose up`) | MVP |
| HST-02 | All settings via environment variables (database, email, URL) | MVP |
| HST-03 | No dependency on any specific cloud provider | MVP |
| HST-04 | Clear README: install, configure, upgrade, back up | MVP |
| HST-05 | Database migrations run automatically on upgrade | MVP |
| HST-06 | **Managed**: same codebase, hosted by us, one company per isolated tenant | v1 |
| HST-07 | Paid features ship as add-on modules on the same core (no separate fork) | Later |
| HST-08 | Health check endpoint for monitoring | MVP |

## 11. Non-functional requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| NFR-01 | Works on desktop and mobile browsers | MVP |
| NFR-02 | Pages load in under 2 seconds for normal use | MVP |
| NFR-03 | Handles 1,000 users per company without slowing down | v1 |
| NFR-04 | Passwords hashed; data encrypted in transit (HTTPS) | MVP |
| NFR-05 | Automated tests on all approval and ticket rules | MVP |
| NFR-06 | Accessible (keyboard navigation, readable contrast) | v1 |
| NFR-07 | Daily backup guide for self-hosters | v1 |

## 12. Tech stack

| Part | Choice | Why |
|------|--------|-----|
| Backend | **Go** | Stable, enterprise-usable, cheap to self-host (single binary) |
| App UI | **Vite + React** (TypeScript) | Logged-in product — lean/fast; calls the same API agents will use |
| Marketing / docs | **Next.js** (TypeScript) | Landing + docs for SEO; links to the app (not a second backend) |
| Commands / events | Plain Go command handlers + light domain events | MediatR *idea* without a heavy framework; not full CQRS |
| Database | PostgreSQL | Reliable, free, runs anywhere; **one** DB in MVP |
| DB access | `pgx` + SQL (sqlc optional); goose/golang-migrate | Explicit queries and versioned migrations |
| Tests | Go `testing` | Fast, simple; cover approval + ticket rules |
| Deploy | Docker + docker-compose | One-command self-host |

---

## 13. Release plan

**MVP — "Memos and Tickets work end to end"**
- Users, roles, departments, email login
- Memo requests: draft, approvers (max 15), submit, approve, reject, return (with resume/restart choice), resubmit
- Help desk: raise ticket, team queue, pick up/assign, comment, resolve, reopen
- Email notifications, "Waiting on me" dashboard, full audit trail
- Self-host with `docker compose up`

**v1 — "Real office use"**
- HR and Finance templates, custom template builder
- Role/line-manager routing, delegation, reminders
- Attachments, anonymous and restricted tickets, internal notes
- SSO, search, reports, managed hosting

**Later**
- Conditional and parallel routing, SLAs, escalations
- Slack/Teams, approve-from-email, mobile polish
- Ticket → request conversion, leave balances, paid add-ons, external customer tickets

## 14. Out of scope (for now)

- Payroll or accounting (we integrate later, we don't replace them)
- Public/external customer support portal
- Document editing (like Word or Google Docs)
- Native mobile apps (mobile web only)

---

## Naming

**Signoff** — because that's what every request needs. Check domain and trademark availability before public launch.