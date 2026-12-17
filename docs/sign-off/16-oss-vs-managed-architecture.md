# SignOff — OSS vs Managed Architecture

> Doc 16. Depends on Docs 9–14, ADR 001, Doc 15 (moats).
> Answers: **how folders + builds keep the open-source core open, and managed-only
> stuff only on managed** — without forking the product into two apps.

---

## 1. The rule (one sentence)

**One product spine (commands + audit + Postgres).**  
Open-source ships the core. Managed adds **private packages** on top.  
We do **not** maintain two products. We do **not** put secret paid logic in the public repo behind a flag anyone can flip.

---

## 2. Three layers (don’t mix them up)

| Layer | What it is | Who gets it | Example |
|-------|------------|-------------|---------|
| **Core** | Approvals, routing, audit, auth, org | Everyone (OSS + managed) | `ApproveRequestStep`, audit trail |
| **Product modules** | Optional feature areas an *org* turns on | Usually OSS; org flag | Help Desk tickets |
| **Managed / edition** | Things we only run when *we* host | Managed cloud only | Multi-tenant billing, SSO broker, usage metering, hosted backups UI |

**Org module ≠ edition.**  
- Module = “this company turned Help Desk on.”  
- Edition = “this deployment is OSS self-host vs our paid cloud.”

Glossary said “flag, not fork.” That still means: **same APIs, same commands, same DB ideas.**  
It does **not** mean every line of paid code sits in GitHub public with `if managed { … }`.

---

## 3. Approach we use in Go (light CQRS — unchanged)

Same as Docs 9 + 14:

```text
HTTP / agent
   → Command or Query
   → Handler (rules + DB + audit in one place)
   → Domain Event → listeners (audit, mail)
```

**Managed features are just more commands/queries/listeners** registered only in the managed build.  
They still go through the same door. No secret back door.

---

## 4. Repo / folder shape

```text
SignOff/                          # PUBLIC (open source)
  docs/
  apps/
    web/                          # Vite app — core screens (OSS)
    marketing/                    # Next — can stay public or private later
  services/
    api/                          # Go module: github.com/.../signoff/services/api
      cmd/
        signoff/                  # OSS binary entry
      internal/
        config/
        httpapi/
        auth/
        authz/
        commands/                 # CORE + OSS modules only
          org/
          auth/
          request/
          ticket/                 # Help Desk (OSS module)
        queries/
        domain/
        events/
        listeners/
        postgres/
        mail/
        worker/
        seed/
        # NO billing/, NO cloud-tenant/, NO managed-only here
      migrations/                 # Core + OSS module tables
      go.mod

SignOff-cloud/                    # PRIVATE (managed only) — separate repo
  go.mod                          # requires the public api module
  cmd/
    signoff-cloud/                # managed binary
  internal/
    billing/                      # commands: UpdatePlan, RecordUsage…
    tenancy/                      # multi-tenant routing, isolation helpers
    sso/                          # enterprise IdP glue (if paid)
    backups/                      # hosted backup APIs
    httpapi/                      # extra routes mounted on the same router
    listeners/                    # e.g. usage metering on events
  migrations/                     # ONLY extra tables for managed (billing_…)
```

### Why a second repo (not one folder with flags)?

| Option | Verdict |
|--------|---------|
| All code public + `FEATURE_PREMIUM=true` | **Reject for secrets.** Self-hosters can turn it on. Undercuts paid. |
| Same public repo, `internal/managed` gitignored | Messy; easy to leak; bad for contributors. |
| **Public core + private cloud repo that imports core** | **Choose this.** Clear license line. OSS stays OSS. |

MVP can live **only** in the public repo. Add `SignOff-cloud` when the first paid-only feature is real.

---

## 5. How the managed binary plugs in

OSS `cmd/signoff` wires:

```text
registerCore(commands, queries, routes)
registerModuleHelpdesk(...)   // if compiled / enabled
```

Managed `cmd/signoff-cloud` does:

```text
registerCore(...)             // same as OSS
registerModuleHelpdesk(...)
registerManagedBilling(...)
registerManagedSSO(...)
```

**Pattern:** small `Register(router, bus, db)` functions per package.  
Managed imports OSS packages; OSS never imports managed packages.

```text
        ┌─────────────────────┐
        │  SignOff-cloud      │  private
        │  billing, SSO, …    │
        └──────────┬──────────┘
                   │ imports
                   ▼
        ┌─────────────────────┐
        │  services/api       │  public OSS
        │  core + helpdesk    │
        └─────────────────────┘
```

---

## 6. Frontend split

| App | OSS? | Notes |
|-----|------|--------|
| `apps/web` | Yes | Core + module screens. Hide managed menus unless API says edition allows. |
| Managed-only screens | Private package or `apps/web-cloud` | Billing portal, tenant admin — not in OSS UI |
| `apps/marketing` | Usually public | SEO site; can advertise managed |

UI talks to the **same** `/api/v1` commands. Managed UI only adds routes the managed API exposes.

---

## 7. Database

- **One Postgres per deployment** (Doc 12).  
- OSS migrations = core + OSS modules.  
- Managed migrations = extra tables (`plans`, `usage_events`, …) applied only by cloud deploy.  
- Never require managed tables for core commands to run.

Self-host: `docker compose up` → OSS binary + OSS migrations only.

---

## 8. What goes where (cheat sheet)

| Feature | Layer | Repo |
|---------|-------|------|
| Login, org, flows, requests, audit | Core | Public |
| Help Desk tickets | Product module | Public (org can disable) |
| Chat/Slack approve channel | Module or later core | Prefer public if it helps adoption |
| AI assist *inside* a step (call-out) | Core or module | Prefer public; model keys = deployer config |
| Hosted multi-tenant control plane | Managed | Private |
| Billing / seats / invoices | Managed | Private |
| “We back up your DB for you” | Managed | Private |
| SSO / Azure AD enterprise glue | Managed (or premium package) | Private until policy says otherwise |
| Public template marketplace | Later — often managed ops + public catalog API | Split: catalog may be public; hosting private |

---

## 9. Editions (product language)

| Edition | Binary | Hosting |
|---------|--------|---------|
| **Open source** | `signoff` | Customer’s box |
| **Managed** | `signoff-cloud` | Our box; may bill |
| **Self-managed premium** (later) | OSS + optional licensed plugin | Customer’s box, paid plugin | 

“Freemium” on managed = same managed binary, plan limits in `billing` — not a third codebase.

---

## 10. What we are *not* doing

- Two different approval engines (OSS vs cloud).  
- Putting paid checks only in the React app (anyone can call the API).  
- Microservices per module in MVP.  
- Full CQRS / event store.  
- Copy-pasting the repo into a closed fork that drifts forever.

---

## 11. MVP build order (practical)

**Locked:** MVP is **pure public OSS**. One public repo. No private cloud repo yet. No paid-only packages in MVP.

1. Public monorepo only (`services/api` + `apps/web`) — everything is OSS.  
2. Keep packages **registerable** (`Register` functions) so cloud can plug in later.  
3. After MVP, when first paid-only feature exists → create private `SignOff-cloud` that imports OSS.  
4. Don’t invent billing tables until a real paid feature needs them.

---

## 12. Maps to

| Doc | Link |
|-----|------|
| 09 | Commands stay the spine |
| 14 | Folders for OSS `internal/` |
| 15 | Counter-position = free self-host core |
| ADR 001 | Go + Vite + Postgres |
| Glossary | Core / Module / Edition — Edition ≠ product fork |

---

*Previous: **15 — Competitive moats**. Next: Help Desk domain add-on (if still thin) or start SO-01 scaffold.*
