# SignOff

Open-source approvals + help-desk (MVP).

## Repo layout (Doc 14)

| Path | What it is |
|------|------------|
| `docs/` | Product docs + ADRs |
| `services/api/` | Go API (`cmd/`, `internal/`, `migrations/`) |
| `apps/web/` | Vite + React app (stub) |
| `docker-compose.yml` | Postgres + API for local run |

## Run (SO-01)

Needs [Docker Desktop](https://www.docker.com/products/docker-desktop/) (or Docker Engine + Compose).

```bash
docker compose up --build
```

Then check health:

```bash
curl http://localhost:8080/api/v1/health
```

Expected: `{"ok":true}`

Stop with `Ctrl+C`, or in another terminal: `docker compose down`.
