# SignOff — Go Package Layout

> Doc 14 of the pre-code chain. Depends on Docs 9–13 + ADR 001.
> Last major pre-code doc: **where code will live**. Still no implementation — folders and rules only.

---

## 1. Goals

1. One place per Command / Query (Doc 9 / 11).
2. HTTP stays thin; **handlers** own rules + DB + audit (Doc 13).
3. Easy for someone new to Go to find “approve request” in under a minute.
4. Same binary can run API + worker at first (`cmd/signoff`).

---

## 2. Top-level repo shape (monorepo)

```text
SignOff/
  docs/                         # product + ADR (already exists)
  apps/
    web/                        # Vite + React (app UI)
    marketing/                  # Next.js (SEO site) — optional for self-host
  services/
    api/                        # Go module root
      cmd/
        signoff/                # main: HTTP server (+ worker flag)
        migrate/                # optional one-shot migrations
      internal/
        ...                     # see §3
      migrations/               # goose / golang-migrate SQL
      go.mod
  docker-compose.yml
  README.md
```

> MVP can start with only `services/api` + `apps/web`. Add `marketing` when landing/docs ship.

---

## 3. `internal/` layout (the important part)

```text
internal/
  config/           # env loading (DB, SMTP, URL, secrets)
  httpapi/          # chi/echo/stdlib router, middleware, route → command
    router.go
    middleware/
      auth.go
      org.go
    handlers/       # thin: decode JSON → call command/query → write JSON
  auth/             # password hash, session/token issue & parse
  commands/         # one file (or folder) per Command
    org/
    auth/
    request/
    ticket/
  queries/          # one file per Query
  domain/           # small types: RequestStatus, ResumeMode, errors
  events/           # event types + in-process bus
  listeners/        # audit writer, mail outbox enqueue
  postgres/         # pgx pool, repositories, SQL (or sqlc out/)
  mail/             # SMTP send used by worker
  worker/           # poll mail_outbox / run listeners if separate process
  seed/             # MVP roles, default flow, teams/categories
```

### Naming

| Doc 9 command | Go symbol (example) |
|---------------|---------------------|
| `ApproveRequestStep` | `commands/request.ApproveStep` |
| `CreateTicket` | `commands/ticket.Create` |
| `GetWaitingOnMe` | `queries.WaitingOnMe` |

HTTP path stays as Doc 11; Go names stay short inside the package.

---

## 4. Request flow inside the API

```text
HTTP handlers/
    → auth middleware (who)
    → org middleware (which Membership)
    → commands.X.Handle(ctx, cmd)
         → permission check (Doc 13)
         → postgres write (transaction)
         → events.Publish(...)
         → listeners: audit_entries + mail_outbox
    → JSON response (Doc 11 shape)
```

**Rule:** `httpapi/handlers` must not contain approval/ticket business rules.

---

## 5. Permissions in code

- Shared helper: `internal/authz` (or under `commands`) implementing Doc 13.
- Every command calls authz first; on fail return error mapped to `403 FORBIDDEN`.
- Approver checks use `request_steps.approver_user_id` + `status = active`, not “is Owner”.

---

## 6. Database access

| Choice | Use |
|--------|-----|
| `pgx` pool | Connections |
| SQL in `postgres/` or **sqlc** | Queries |
| goose / golang-migrate | `migrations/*.sql` from Doc 12 |
| Transactions | Command handler opens tx; audit + outbox in **same** tx |

---

## 7. Events (light)

```text
internal/events/bus.go     # Sync in-process Publish for MVP
internal/listeners/audit.go
internal/listeners/mail.go # Insert mail_outbox row
```

No Kafka/NATS in MVP. Worker may be `signoff --worker` or a goroutine in the same process.

---

## 8. Tests

```text
internal/commands/request/approve_test.go
internal/commands/request/return_test.go
internal/commands/ticket/...
```

Prefer table-driven tests for Doc 8 transitions + Doc 13 denies. Use testcontainers Postgres or a dedicated test DB.

---

## 9. What not to invent yet

- Separate microservice per module  
- Full mediator library (extract later only if it hurts)  
- Hexagonal folder explosion (`ports/adapters` everywhere) — keep `commands` + `postgres` until size forces it  

---

## 10. Maps to

- Doc 9 catalog → `internal/commands`, `internal/queries`  
- Doc 11 routes → `internal/httpapi`  
- Doc 12 tables → `migrations` + `internal/postgres`  
- Doc 13 matrix → `authz` inside each command  
- ADR 001 → this layout  

---

*Previous: **13 — Permissions**. Next: **16 — OSS vs managed** (how public core and private cloud packages split). MVP coding starts at SO-01 after Doc 16.*
