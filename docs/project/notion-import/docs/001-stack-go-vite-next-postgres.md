# ADR 001 — Stack: Go + Vite/React + Next (marketing) + PostgreSQL

| Field | Value |
|-------|--------|
| Status | **Accepted** |
| Date | 2026-12-13 |
| Decides | Backend, app UI, marketing site, database |

---

## Context

SignOff needs a self-hostable approvals + help-desk product: command-based API, permanent audit trail, lean logged-in UI, and SEO for public landing/docs. NestJS/Node was rejected for the API. Next.js alone was rejected for the whole product UI (too heavy for the app). We still need SEO for marketing.

## Decision

| Layer | Choice |
|-------|--------|
| API / workers | **Go** |
| Logged-in app | **Vite + React + TypeScript** |
| Marketing / docs (SEO) | **Next.js** (separate deploy) |
| Database | **PostgreSQL** (one DB in MVP) |
| Commands | Plain Go handlers + light domain events (MediatR *idea*, no heavy framework) |
| Deploy | Docker Compose (`app` + `api` + `db`; marketing optional) |

## Why

1. **Go** — stable, small binary, cheap self-host, clear HTTP APIs for UI and future agents.
2. **Vite/React** — fastest lean UI for an authenticated product; no Node server required in prod.
3. **Next.js only for public pages** — SEO where it matters; CTAs link to `app.*`.
4. **Postgres** — reliable, free, everywhere; matches audit + relational workflows.
5. **One command door** — Web and agents hit the same Go API (Docs 9–11, 13).

## Consequences

- Two frontends to maintain (marketing vs app) — intentional split.
- Self-hosters can skip Next and run only app + api + db.
- No NestJS CQRS module; handlers live as Go packages (Doc 14).
- Auth for MVP: session/cookie or bearer — pick in implementation; same permission matrix (Doc 13).

## Rejected alternatives

| Option | Why not |
|--------|---------|
| NestJS / Express API | Bottom of preference list; weaker “enterprise spine” fit for us |
| Next.js for the whole product | Extra weight; discourages lean app; blurs API boundary with Go |
| Full CQRS / event sourcing | Overkill for MVP |
| .NET | Strong option; we locked **Go** for binary/self-host simplicity |

## References

- Doc 09 Architecture & Commands  
- Doc 10 C4 Context & Containers  
- Doc 11 HTTP API  
- Doc 12 Schema  
- Doc 13 Permissions  
- Doc 14 Go layout  
