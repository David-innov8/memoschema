# SignOff — Workflows & State Diagrams

> Doc 8 of the pre-code chain. Depends on Docs 1–7.
> Turns Doc 7's model into **behaviour**: exactly what states things move through and what causes each
> move. No tech. Uses Doc 6's frozen words.

---

## 1. The three lifecycles (don't mix them)

| Lifecycle | The thing | Changes when… |
|-----------|-----------|---------------|
| **Request lifecycle** | One real submission | People act on it |
| **Step lifecycle** | One turn within a request | Its turn comes / the approver acts |
| **Flow lifecycle** | The reusable definition | An admin edits or publishes it |

---

## 2. Request lifecycle

```mermaid
stateDiagram-v2
    [*] --> draft: created
    draft --> cancelled: withdraw
    draft --> pending: submit
    pending --> approved: last step approved
    pending --> rejected: any step rejects (final)
    pending --> pending: return to earlier step
    pending --> draft: return to requester
    pending --> cancelled: withdraw
    approved --> [*]
    rejected --> [*]
    cancelled --> [*]
```

| From | Command (Doc 9) | To | Rules |
|------|-----------------|----|-------|
| — | `CreateRequestDraft` | `draft` | Requester + a Flow chosen |
| `draft` | `SubmitRequest` | `pending` | All required fields valid; **first Step activates** |
| `pending` | `ApproveRequestStep` (last step) | `approved` | Terminal ✅ |
| `pending` | `ApproveRequestStep` (more left) | `pending` | Next step activates |
| `pending` | `ReturnRequest` → earlier step | `pending` | Target step re-activates; steps after it reset to `waiting` |
| `pending` | `ReturnRequest` → requester | `draft` | Requester fixes + `ResubmitRequest` → **resumes at the same step** |
| `pending` | `RejectRequest` | `rejected` | Terminal ❌ — a *deliberate* choice, not the only option |
| `draft`/`pending` | `CancelRequest` | `cancelled` | Requester (or admin) only |

**Rules that must hold**
1. Only **one Step is `active`** at a time (MVP — Doc 5 A4).
2. A **Return** never kills the request — it lands at a **Resume Point** (earlier step or requester).
3. `approved` / `rejected` / `cancelled` are **terminal**. No resurrection — resubmit as a new request.
4. Every transition writes an **AuditEntry** (Doc 7 §3.6).

---

## 3. Step (RequestStep) lifecycle

```mermaid
stateDiagram-v2
    [*] --> waiting
    waiting --> active: previous step done
    active --> approved: approver approves
    active --> returned: approver returns (choose resume point)
    active --> rejected: approver rejects (final)
    approved --> [*]
    returned --> [*]
    rejected --> [*]
```

- `waiting` — its turn hasn't come.
- `active` — **exactly the one the request is on now**.
- Acting requires the actor to be the resolved approver (person, or holder of the named role) **and**
  to have permission (channel/API = same check — Doc 2 §3.3).
- A `Decision` is written on every `approved` / `returned` / `rejected`.
- **Return and reject require a comment.** Approve does not.

---

## 3a. Returns — the three options (the "6th of 10 approvers" problem)

**The problem:** with 10 approvers, if #6 returns it, re-walking steps 1–5 is painful and slow. So a
return is not one thing — the approver **chooses where it lands**. A return may **never go forward**.

```mermaid
stateDiagram-v2
    active --> back_to_requester: 1. return to requester
    active --> back_to_step: 2. return to an earlier step
    active --> restart: 3. restart
    active --> rejected: 4. reject (final)
    back_to_requester --> draft
    back_to_step --> pending
    restart --> pending
```

| Option | Where it lands | What happens | Resume behaviour |
|--------|----------------|--------------|------------------|
| **1. Back to requester** | The original requester | They fix the memo and resubmit | **Resumes at the same step (#6)** — no re-walking |
| **2. Back to an earlier step** | Any step **2..#5** (current or earlier only) | That step re-activates | Steps after the target reset to `waiting` |
| **3. Restart** | Step 1 | Whole approval begins again | All steps reset to `waiting` |
| **4. Reject (final)** | Nowhere — it's dead | Explicit, terminal | ❌ |

**Rules**
1. A return is **always non-terminal** — it can come back. Only **reject** kills the request.
2. A return may target the **current step or earlier** — **never forward**.
3. Every return is **audited**, with the reason and the chosen resume point.
4. Returning to an earlier step **resets the steps after it** to `waiting` (they get re-approved).
5. Returning to the requester does **not** reset earlier approved steps — it resumes at the step that returned it.

*(All four are MVP-scoped in spirit, but 1 and 2 are the must-haves; the "earlier step" picker can lag behind.)*

---

## 4. Flow lifecycle (definition + editing — the important one)

```mermaid
stateDiagram-v2
    [*] --> draft_flow: new / from template
    draft_flow --> published: publish
    published --> published: edit ⇒ NEW version
    published --> archived: archive
    archived --> [*]
```

### The version rule (why history never lies)
- A **Flow** is always edited as a **versioned snapshot**.
- Publishing an edit **creates a new FlowVersion**; the old one is frozen forever.
- **A Request pins the version that was live when it was submitted** (Doc 7 §3.2).
- So editing a flow **cannot** alter any in-flight or finished request.

### Worked example
```
Leave  v1: Manager → HR            (requests #1..#40 pinned here)
Leave  v2: Manager → HR → MD       (requests #41+ pinned here)
```
Edit v1 → you get v2. #1–#40 still show the *old* path and outcomes. Always.

### Open questions to settle here
1. **Live requests on an old version** — do they finish on their old version, or migrate to the new one
   *only if not yet started*? *Recommended:* finish on the version they started on.
2. **Can a version be deleted?** *Recommended:* no — archive only.

---

## 5. Template lifecycle

```mermaid
stateDiagram-v2
    [*] --> draft_tpl: save as template
    draft_tpl --> internal: keep private
    internal --> published_public: publish (opt-in)
    published_public --> [*]
```

- **Internal** — only this org sees it.
- **Published** — anyone can **copy** it. Copy-on-import: the copy is independent; the original is untouched.
- Publishing is **opt-in** and **reviewable** (Doc 5 S6).
- A template is **never** a locked process — always copyable/editable (Doc 2 §3.5).

---

## 6. Flow-editing rules (cheat-sheet)

| Rule | Why |
|------|-----|
| Edit = new version, never in-place | Old requests must stay truthful |
| A Request is judged by its pinned version | Audit integrity |
| Archived ≠ deleted | The record must survive |
| A step names a person **or** a role | Role routes to whoever holds it at runtime |
| Reordering/adding steps doesn't touch live requests | Only new submissions see the change |

---

## 6a. Change tracking (what actually changed in the memo)

Because requests get returned and edited, we must be able to answer **"what changed?"** — not just "who
touched it".

- Every meaningful edit to a request's content creates a **Revision** (a frozen snapshot).
- The **Change Set** between two revisions is a field-level diff — e.g. `amount: 5,000 → 7,000`.
- The audit trail links each resume/return to the revision it acted on.
- Rule: **history is append-only.** You never edit a past revision; you add a new one.

**Note for the model:** this is a *deferred* decision — flagged here so the Request entity can be built
to allow revisions later without a rewrite (keep request content separable from request lifecycle).

---

## 7. Edge cases (write these as tests later)

- Approver is the **same person as the requester** → block, or auto-approve? *Recommended:* flag it, don't silently pass.
- The resolved approver **left the org** → route to a fallback role/admin. *(Delegation = Doc 5 A6, NEXT.)*
- Two approvers click **at once** → first decision wins; second is rejected as already-decided (idempotency).
- Flow has **0 steps** → not publishable.
- Request submitted, then flow **archived** → in-flight request continues on its pinned version.
- Sent-back, requester **never fixes** → stays `draft`; reminder/expiry is a later concern.

---

## 8. Maps to (forward links)

- **Doc 9** — each transition above is a **Command**; Domain Events feed audit + email.
- **Doc 10–12** — C4, API, DB: these states become enums/columns and route guards.
- **Wireframes** — the approver's "queue" is the `active` RequestSteps for that user.

---

*Next doc: **09 — Architecture & Command Catalog**. Then 10 — C4 Context / Containers.*
