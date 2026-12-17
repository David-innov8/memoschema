# SignOff — Project room (Notion-ready)

**Ready-to-import bundle:** `notion-import/` (all docs + CSV + HQ). See `notion-import/IMPORT-NOW.md`.

The cloud agent often **cannot** call Notion MCP; use **local Agent chat** with **notion Plugin** enabled after import.

## What you get

| Piece | Path | Notion use |
|-------|------|------------|
| Doc index | `DOC-INDEX.md` | Page: **Docs** |
| Implementation board | `tickets/` + `TICKETS.csv` | Database: **Board** (import CSV) |
| How to import | this file | Follow § Setup |

## Setup (you — once)

1. Go to [notion.so](https://www.notion.so) → New workspace → name it **SignOff**.
2. Invite 2–3 people (Settings → Members).
3. Create a page **SignOff HQ**.
4. Under it, create:
   - **Docs** (empty page)
   - **Board** (full-page database: Board view)
5. **Import docs:** for each file in `docs/sign-off/*.md` and `docs/sign-off/adr/*.md`, create a Notion page and paste the markdown (or drag `.md` in if your plan supports import).
6. **Import tickets:** on **Board** → `⋯` → Import → **CSV** → choose `TICKETS.csv`.
7. Add properties if missing: Status, Assignee, Area, Doc links, Summary.
8. Paste the workspace invite link into chat so everyone (and the agent) can use the same board.

## Ticket rules (how we work)

1. One ticket = one shippable slice (e.g. Login, Approve step).
2. **Summary** on the ticket stays updated — how it works + what “done” means.
3. **Doc links** point at Doc 09–14 / ADR (context never lives only in chat).
4. **Assignee** = person implementing.
5. When continuing work: comment “Continue from …” on the **same** ticket — don’t scatter context.

## Status values

`Backlog` → `Ready` → `In progress` → `Review` → `Done`
