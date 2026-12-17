# SignOff — Personas & Roles

> Doc 4 of the pre-code chain. Depends on Docs 1–3.
> Plain language. This separates **people** (personas) from **permission bundles** (roles) —
> a distinction the whole domain model depends on.

---

## 1. Why two lists

- **Personas** = *people with a job to do.* They tell us what to build and why.
- **Roles** = *what a user is allowed to do* in the system. They're permission sets, not people.

One person can wear several roles (the business owner is often also an approver). Don't merge them.

---

## 2. Personas

### P1 — The Requester (the "asker")
- **Job:** get something approved without chasing people around.
- **Context:** staff / employee, on desktop mostly, in a hurry.
- **Needs:** a clear form, know who's next, know the status, get told when it's decided.
- **Pain today:** fills a form, has no idea where it went.
- **Wins when:** submits and forgets — the system tracks it for them.
- **Success metric tie-in:** time-to-first-approval, request-never-stuck.

> Note: "Requester" and "Approver" personas are **positions on a request**, not fixed identities —
> anyone can be either depending on the memo. See §3.

### P2 — The Approver (the "decider")
- **Job:** act on what's waiting on them, correctly and fast, and not become a bottleneck.
- **Context:** busy, **on the go**, phone-first (Doc 3: ≥50% from phone).
- **Needs:** see just what needs *them*, the context, and approve / return / reject in one tap + comment.
- **Pain today:** approvals buried in chat and email; no single queue.
- **Wins when:** approves in < 1 minute and never loses the thread.
- **Edge case:** an approver can be a **role** (e.g. "HR") so it routes to *whoever holds it*, not one person.

### P3 — The Org Admin (the "setter-upper")
- **Job:** make SignOff match how *this* business actually works.
- **Context:** office admin / ops / IT, semi-technical, sets things up once.
- **Needs:** manage users + roles, build/edit **flows**, save **templates**, turn **modules** on/off,
  manage settings + (later) SSO/AD. *(The audit trail is one of the bundles they can hold — but it can
  be split to a separate **Audit / Compliance** role; see §4.)*
- **Pain today:** every tool forces *its* idea of process.
- **Wins when:** they built a flow in minutes and never needed support.

### P4 — The Business Owner / Buyer (the "payer")
- **Job:** pick a tool that the business will actually adopt, without big cost or lock-in.
- **Context:** signs the cheque; small/mid business owner or a department head.
- **Needs:** trust (security, data protection), low/zero cost to start, self-host option, upgrade when ready.
- **Wins when:** they see it being used and can justify the spend (or self-host it).
- **Success metric tie-in:** cost per active org, premium conversion.

### P5 — The Platform Operator (the "runner")
- **Job:** run and keep SignOff healthy — either **us** (cloud) or a **self-hosting customer**.
- **Context:** dev/ops, different companies in the self-host case.
- **Needs:** one-box deploy, low footprint, backups/restore, monitoring, upgrades, no vendor lock-in.
- **Wins when:** it runs cheap and quiet on a small VPS; incidents are rare and recoverable.
- **This persona is why Doc 2 §3.6/§3.8 exist.**

### P6 — Non-human actors (future)
Not people, but they act and they must be governed like anyone else:
- **Chat channels** (Slack / Teams / WhatsApp) — act *as* a user, same rights (Doc 2 §3.3).
- **AI setup** — helps *build* flows, doesn't get to approve on its own.
- **Integrations / API clients** — scoped, revocable, audited.

---

## 3. Requester / Approver is a *position*, NOT a role

This is the single most important thing in this doc.

"Requester" and "Approver" are **not** things a person *is* — they're a **position someone holds on one
particular request**. Who approves is **chosen when the memo/flow is set up** (picked from a list of people).

Consequences:
- **The same person is both, at different times.** A HOP writes to a teller → the HOP is the *requester*.
  That same HOP later raises a leave request → still a *requester*. A teller sends something up to the HOP
  → now the HOP is the *approver*. Nothing about the person changed; the *request* did.
- **Approvers are selected, per flow, from a list** — a specific person, or a group/role, resolved at runtime.
- So "requester" / "approver" are **fields on a request**, not membership roles.

> Terminology: this doc says **request**; the business often says **memo**. Treat them as the same thing
> for now — one shared word gets locked down in Doc 6 (Glossary).

Everyone in an org is, by default, a plain **Member** who can raise requests *and* be picked as an approver.

---

## 4. Roles (permission bundles)

Roles are assigned **within an org** (power is per-org, never global). Roles are **separable** — never one
monolithic "Admin". An org can grant *any* combination of these capability bundles. Exact matrix = Doc 16.

| Role / capability bundle | Unless separated, grants | Separable? |
|--------------------------|--------------------------|-----------|
| **Owner** | Everything, incl. transfer + delete org | One per org; only the *transfer* is fixed |
| **User Admin** | Manage users, invites, memberships | ✅ Standalone |
| **Flow Admin** | Build/edit flows, memos, templates, modules | ✅ Standalone |
| **Audit / Compliance** | Read the full audit trail, exports, retention | ✅ Standalone (read-only, no edits) |
| **Billing Admin** | Plan, payment, package limits | ✅ Standalone (later) |
| **Member** | Raise requests, be picked as an approver | Everyone has this |
| **Integration** | Act via API/chat, scoped + revocable | Machine account, audited |

**The Admin role is a *preset*, not a prison.** "Org Admin" is simply the bundle where User Admin + Flow
Admin + Audit are all turned on at once. A business that wants its **auditor** to see everything *except*
manage users — or its **HR lead** to build flows but *not* read the audit log — just splits the bundles.
Which bundles exist and who holds which is **configurable per org** (custom roles later; Doc 16).

**Rules that must hold:**
1. Roles are **per-org** — the same human can be an Admin in one org and a plain Member in another.
2. Least privilege by default — a new member starts as **Member** (raise + be-approver), nothing more.
3. Capabilities are **composable** — audit, user-mgmt, and flow-mgmt can each be granted independently.
4. Approving via a **channel or API uses the same permission check** as in-app (Doc 2 §3.3) — no shortcuts.
5. Every privileged action is **audited** (who, what, when) — Doc 3 §5.
6. A user is not a login method: a user can exist before/without an email+password (SSO/AD later — Doc 1 §10.6).

---

## 4. Maps to (for the next docs)

- **Doc 5 (User Stories)** — write stories from **P1–P3** first; P4/P5 are constraints, not features.
- **Doc 7 (Domain Model)** — model **Org, User, Membership(role per org), Flow, Template, Request, Step,
  Approval, AuditEntry** — notice org/user/role are separate (§3.1, §3.5).
- **Doc 8 (Workflows)** — the request lifecycle and the flow (template) lifecycle.
- **Doc 16 (NFR/Security)** — the real permission matrix + compliance.

---

*Next doc: **05 — Requirements / User Stories**. Then 06 — Domain Glossary.*
