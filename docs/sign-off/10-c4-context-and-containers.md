# SignOff — C4 Context & Containers

> Doc 10 of the pre-code chain. Depends on Docs 1–9.
> Shows **where SignOff sits in the world** (Context) and **the main deployable pieces**
> (Containers). Stack is locked: **Go API + Vite/React app + Next.js marketing/docs + PostgreSQL**.
> No class-level code here.

---

## 1. System Context (Level 1)

Who talks to SignOff, and what else it talks to.

```mermaid
C4Context
    title SignOff — System Context

    Person(member, "Member", "Raises requests and tickets; tracks status")
    Person(approver, "Approver", "Acts on the active step")
    Person(agent, "Help-desk agent", "Works team ticket queue")
    Person(admin, "Org admin", "Users, roles, SMTP, modules")
    Person(machine, "Agent / integration", "Same commands via API (later tools)")

    System(signoff, "SignOff", "Commands + audit for approvals and internal help desk")

    System_Ext(email, "Email (SMTP)", "Notifications")
    System_Ext(browser, "Web browser", "Marketing (Next.js) + App (Vite/React)")

    Rel(member, browser, "Uses")
    Rel(approver, browser, "Uses")
    Rel(agent, browser, "Uses")
    Rel(admin, browser, "Uses")
    Rel(browser, signoff, "HTTPS — UI channels")
    Rel(machine, signoff, "HTTPS — API / tools")
    Rel(signoff, email, "Sends mail")
```

**In plain words**
- **Public site** (landing, docs, pricing): **Next.js** — needs SEO.
- **Product app** (after login): **Vite + React** — lean/fast; **no SEO** needed.
- Later, **bots/agents** call the **same API** (same Commands from Doc 9).
- SignOff sends **email** when something needs action or finished.
- Chat (Slack/Teams) and SSO are **later channels** — not drawn as required for MVP.

---

## 2. Containers (Level 2)

What you actually run with `docker compose up`.

```mermaid
C4Container
    title SignOff — Containers (MVP)

    Person(user, "User", "Browser")

    Container_Boundary(public, "Public site (SEO)") {
        Container(marketing, "Marketing & Docs", "Next.js", "Landing, docs, pricing — SSG/SSR for SEO")
    }

    Container_Boundary(signoff, "SignOff product deployment") {
        Container(web, "App UI", "Vite + React", "Logged-in screens; Commands / Queries over HTTP")
        Container(api, "API", "Go", "HTTP + command handlers + domain events + auth")
        ContainerDb(db, "Database", "PostgreSQL", "Org, users, requests, tickets, audit")
        Container(worker, "Worker (optional same binary)", "Go", "Email send / retries from outbox or queue")
    }

    System_Ext(smtp, "SMTP server", "Org-configured mail")

    Rel(user, marketing, "HTTPS — public pages")
    Rel(marketing, web, "CTA links to app (e.g. app.signoff… /login)")
    Rel(user, web, "HTTPS — product")
    Rel(web, api, "HTTPS JSON — Commands & Queries")
    Rel(api, db, "SQL")
    Rel(api, worker, "Domain events / outbox rows")
    Rel(worker, smtp, "Send email")
    Rel(worker, db, "Mark mail sent / retry")
```

### Container cheat-sheet

| Container | Tech | Responsibility |
|-----------|------|----------------|
| **Marketing & Docs** | Next.js | Public SEO pages only. Links into the app. **No** business Commands. |
| **App UI** | Vite + React | Logged-in product. Lean/fast. Calls the Go API only. |
| **API** | Go | Auth, permission checks, **Command handlers**, Queries, write AuditEntry, emit events. |
| **Database** | PostgreSQL | Single source of truth for MVP. |
| **Worker** | Go (same codebase; can be same process at first) | Deliver email after events; retries. May start **in-process** then split if needed. |

**Rules**
1. App UI never writes approval/ticket state itself — only the API does.
2. Next.js does **not** become a second backend — marketing/docs only.
3. Typical routing: `www` / docs → Next.js · `app` → Vite React · `api` → Go.

---

## 3. How a Command flows (across containers)

Example: approver clicks **Approve**.

```text
Browser → Next.js → POST /commands/approve-request-step
                         → Go handler (rules + DB write)
                         → Domain event RequestStepApproved
                         → AuditEntry row
                         → Worker sends email to next person / requester
```

Same path if an external agent calls the API with a token — **no special lane**.

---

## 4. MVP deployment shape

```text
Public (can deploy separately):
  www / docs  →  Next.js  (SEO)

Product (docker compose / self-host core):
┌─────────────────────────────────────────┐
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  │
│  │  app    │  │  api    │  │  db     │  │
│  │ Vite+   │──│   Go    │──│ Postgres│  │
│  │ React   │  │         │  │         │  │
│  └─────────┘  └─────────┘  └─────────┘  │
│                  │                      │
│                  └── SMTP (external)    │
└─────────────────────────────────────────┘
```

Self-hosters may skip the Next.js marketing site entirely and only run **app + api + db**.

- All config via **environment variables** (Doc requirements HST-02).
- Health check on the API (HST-08).
- Migrations run on API startup or a one-shot migrate container (HST-05).

---

## 5. What is explicitly out of this diagram (for now)

| Later | Why not MVP |
|-------|-------------|
| Slack / Teams bots | Extra Channel container |
| Object storage for attachments | v1 (APR-08 / TKT-04) |
| Separate read replicas | Full CQRS — skipped |
| Multi-tenant control plane | Managed hosting (HST-06) = v1 |
| AI helper service | Optional sidecar later; assist only |

---

## 6. Trust boundaries (short)

1. **Browser → Web** — normal HTTPS session / cookies as designed.
2. **Web → API** — authenticated; server enforces who can run which Command.
3. **Agent → API** — API keys / service identity later; still hits the same handlers.
4. **API → DB** — private network in compose; not exposed publicly.
5. **AuditEntry** — append-only from handlers/listeners; UI cannot edit history.

---

## 7. Maps to (forward links)

- **Doc 11** — HTTP API: routes ↔ Doc 9 Commands / Queries.
- **Doc 12** — PostgreSQL schema from Doc 7 (+ Help Desk tables).
- **Doc 13** — Permissions matrix.
- **Doc 14** — Go package layout (`cmd/`, `internal/commands/`, …).
- **ADR 001** — Go + Vite/React + Next marketing + Postgres.

---

*Previous: **09**. Chain through **14 + ADR 001** is done. Implementation: `docs/project/`.*
