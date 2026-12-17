# SignOff — Domain Model

> Doc 7 of the pre-code chain. Depends on Docs 1–6.
> This is the **business shape** of the system — what exists and how it connects. **No code. No
> framework. No deployment.** It's true whether SignOff runs on one box or a hundred.

**Ground rule:** this doc uses the exact words from Doc 6 (Glossary). One concept, one word.

---

## 1. The one picture (entities + how they relate)

```mermaid
erDiagram
    ORG ||--o{ MEMBERSHIP : has
    USER ||--o{ MEMBERSHIP : joins
    MEMBERSHIP ||--o{ ROLE_ASSIGNMENT : holds
    USER ||--o{ LOGIN : "authenticates via"
    ORG ||--o{ INVITE : sends

    ORG ||--o{ FLOW : owns
    FLOW ||--o{ FLOW_VERSION : "versioned as"
    FLOW_VERSION ||--o{ STEP : "made of"
    STEP }o--o| USER : "may name"
    ORG ||--o{ TEMPLATE : saves
    FLOW_VERSION ||--o| TEMPLATE : "saved as"

    ORG ||--o{ REQUEST : contains
    FLOW_VERSION ||--o{ REQUEST : "governed by"
    USER ||--o{ REQUEST : "raised by"
    REQUEST ||--o{ REQUEST_STEP : "moves through"
    STEP ||--o{ REQUEST_STEP : "instantiated as"
    REQUEST_STEP ||--o{ DECISION : "decided by"
    USER ||--o{ DECISION : "acts as"

    ORG ||--o{ AUDIT_ENTRY : logs
    USER ||--o{ AUDIT_ENTRY : "performed by"
    ORG ||--o{ ORG_MODULE : enables
    MODULE ||--o{ ORG_MODULE : "switched on as"
    USER ||--o{ NOTIFICATION : receives
```

---

## 2. The entities in plain words

### Identity & access

| Entity | What it is | Key relationships |
|--------|------------|-------------------|
| **Org** | The business. Top container for everything. | owns flows, requests, members, settings |
| **User** | A person or machine actor. Exists **once**, can belong to **many** orgs. | joins orgs via Membership; has Logins |
| **Login** | *How* a user signs in (password now; SSO/AD later). 0..n per user. | → User |
| **Membership** | User ↔ Org link; carries that user's roles **in that org**. | → Org, → User, holds RoleAssignments |
| **RoleAssignment** | One permission bundle granted to a Membership (User Admin, Flow Admin, Audit, Billing, Owner). | → Membership |
| **Invite** | Offer to join an org; accept → creates Membership. | → Org, → User (later) |

> **The load-bearing bit:** Org, User, and Login are three different things (Doc 6 §1). This is what
> makes multi-org, SSO/AD, and "user with no password" possible without a rewrite.

### Approval definition (the "how it should work")

| Entity | What it is | Key relationships |
|--------|------------|-------------------|
| **Flow** | A named approval definition for a kind of request ("Leave", "Expense"). | belongs to Org; has versions |
| **FlowVersion** | An immutable snapshot of a flow's steps. Editing a flow makes a **new version**. | → Flow; has Steps |
| **Step** | One stage: *who* approves here, at *what* order. Approver = person **or** role/group. | → FlowVersion; names User/Role |
| **Template** | A saved, reusable FlowVersion. Internal, or published public to copy. | → Org (or public), → FlowVersion |

> **Why FlowVersion exists:** a request must be judged by the rules **at the time it was raised**.
> If we edit a live flow in place, old requests' history becomes a lie. Versions prevent that.
> This is a small design choice now and a huge audit/integrity win later.

### Approval reality (the "what actually happened")

| Entity | What it is | Key relationships |
|--------|------------|-------------------|
| **Request** (aka memo) | One real submission moving through a flow version. | → Org, → FlowVersion, → requester User |
| **RequestStep** | A step **instance** for one request: resolved approver, real status, real timing. | → Request, → Step |
| **Decision** | A record of an approver acting on a RequestStep: **approved / returned / rejected** + comment. A *return* carries a **Resume Point**. | → RequestStep, → actor User |

> **Definition vs instance:** `Step` is the *template line* ("Manager approves"); `RequestStep` is the
> *real thing* ("Bola must approve this specific request, now active"). Same idea, two lifecycles.

### Platform, trust, and glue

| Entity | What it is | Notes |
|--------|------------|-------|
| **AuditEntry** | Immutable "who did what, when, on what". | **Tamper-evident** (hash-chained) — Doc 3 §5 |
| **Module** | An optional feature area (support tickets, …). | Registry of what *could* be enabled |
| **OrgModule** | A module switched **on** for an org. | Off until enabled — Doc 2 §3.2 |
| **Notification** | A channel-agnostic message that something happened. | delivered via email/chat later |
| **FeatureFlag** | Maps a feature → edition (free/freemium/premium) + limits. | Pointed at editions — Doc 2 §3.7 |

### How the system speaks (not DB tables — Doc 9)

These are **runtime concepts**, not entities you store as the source of truth:

| Concept | What it is |
|---------|------------|
| **Command** | Intent to change state (e.g. `ApproveRequestStep`). UI, API, and agents all send these. |
| **Handler** | Owns rules + DB write for one Command. |
| **Domain Event** | Fact that a Command succeeded → drives AuditEntry + Notification. |
| **Query** | Read-only ask (lists, dashboards). |

> **Rule:** Channels never write business state themselves. They only dispatch Commands / run Queries.

---

## 3. Relationship rules (the ones that matter)

1. **Org is the boundary.** A User's power is always *per-org* through a Membership. Never global.
2. **A Request pins a FlowVersion**, not a live Flow. Editing a flow never rewrites history.
3. **Steps resolve approvers at runtime** — a step can name a *person* or a *role*; a role step routes
   to whoever holds it (Doc 4 §3).
4. **Positions, not roles** — `requester` and `approver` live on Request/RequestStep, never on Membership.
5. **Only one RequestStep is `active` at a time** in MVP (Doc 5 A4). Order is enforced by the flow version.
6. **Every state change writes an AuditEntry** — approvals with no audit entry are a bug, not a gap.
7. **Modules attach to the Org, not the code** — turning one on never changes the Core.
8. **Every state change is a Command** — if it isn't in the Doc 9 catalog (or an approved extension), it doesn't exist.

---

## 4. Lifecycles (detail in Doc 8)

```mermaid
stateDiagram-v2
    [*] --> draft
    draft --> pending: submit
    pending --> pending: step approved (next step)
    pending --> approved: all steps approved
    pending --> rejected: any step rejected
    pending --> pending: step returned to earlier step
    pending --> draft: step returned to requester
    draft --> cancelled: withdraw
    pending --> cancelled: withdraw
    approved --> [*]
    rejected --> [*]
    cancelled --> [*]
```

*(A **Return** puts the request back — to the requester, or to an earlier step — without killing it.
Only a **reject** is final. See Doc 8 §3a.)*

---

## 5. What this means for the build (forward links)

- **Doc 8** — draws the request + step lifecycles in full, and the flow-editing rules.
- **Doc 9** — Architecture & Command Catalog: every mutation is a named Command.
- **Doc 10–12 (C4 / API / DB)** — every table/route uses these names: `Org`, `User`, `Membership`,
  `Flow`, `FlowVersion`, `Step`, `Request`, `RequestStep`, `Decision`, `AuditEntry`.
- **Doc 14+ (ADRs)** — the FlowVersion decision, tamper-evident audit, and org/user/login split each
  deserve an ADR so the "why" survives.

---

*Next doc: **08 — Workflows / State Diagrams**.*
