# Import into Notion (3 minutes)

The agent **cannot** use your Notion login. This folder is ready — you finish import once.

## Steps

1. In Notion (app or browser where you’re **already logged in**):
   - **Settings** → **Import** → **Markdown**
   - Choose folder: `docs/project/notion-import/docs`
   - Import into workspace (creates pages from all `.md` files)

2. **Import HQ page**
   - Import `00-SignOff-HQ.md` as the top-level page (or paste into new page **SignOff HQ**).

3. **Board**
   - New database → **Board** view, name **Build Board**
   - `⋯` → **Import** → **CSV** → `TICKETS.csv`
   - Map columns: Name → title, Status → Select, Area → Select, Assignee → Person, Doc links + Summary → text

4. **Ticket details** (optional): import `tickets/*.md` as child pages or paste into card descriptions.

5. **Invite team**: Settings → Members (2–3 people).

6. **Share HQ link** in chat so the agent can reference it in future local chats with Notion plugin enabled.

After import, delete this file from Notion if you want.