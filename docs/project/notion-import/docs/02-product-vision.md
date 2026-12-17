# SignOff — Product Vision & Goals

> Doc 2 of the pre-code chain. Depends on Doc 1 (Problem Statement).
> Plain language. Still no tech. This doc answers: *where are we going, and how do we know we're on track?*

---

## 1. Vision (the one sentence)

**Any business can describe how work should be approved, and SignOff makes it happen — on the web, in
their chat apps, or by just asking.** One small, honest engine for "who must sign off on what", that
grows into whatever the business actually needs — and nothing it doesn't.

---

## 2. Mission (how we get there)

Start with the smallest useful truth: **a request, routed to the right people in order, with a record.**
Get that engine right and everything else is a new front door or a new module bolted onto the same spine.

---

## 3. Product principles (the rules we don't break)

1. **Core stays small.** Approvals, routing, audit trail. Everything else is a module.
2. **On by choice, not by default.** A business turns on only what it uses. No bloat.
3. **Every action is a command, not a button.** If you can approve it, it can be triggered from
   anywhere (web, chat, AI) with the same rules and permissions.
4. **Org, user, and login are three different things.** Never assume "a user = an email + password".
5. **Templates are starting points, not cages.** Copy it, edit it, save your own, or publish it.
6. **Portable and self-hostable by default.** The core must run on one box, on standard tech.
7. **The line between free and paid is a flag, not a fork.** Same product, features gated.
8. **Runs on a shoebox.** Optimize hard for cost: the whole thing should run comfortably on a cheap
   small VPS. No bloated deps, no idle resource hogs, no fan-out that needs a cluster to survive.
   Cheap to run is a feature — it's what makes free and self-host real.
9. **Security and data protection are not optional.** User data must never be lost or breached, and
   we follow data-protection law wherever we operate (EU/GDPR, UK, US). This is a first-class product
   requirement, not a late hardening pass — it shapes the domain model, hosting, and every front door.
10. **Agents use the same spine as humans.** The product value is trusted workflow + permanent audit.
    Screens are one channel; APIs/tools are another. No secret back doors for bots.
11. **AI assists; it does not silently decide.** Summaries, policy flags, and draft text are welcome.
    Money and policy sign-off stay explicit commands by an authorized actor.

---

## 4. The long-term arc (design toward — not built yet)

| Horizon | What it adds |
|---------|--------------|
| **Now (MVP)** | Requests, ordered multi-party approval, audit trail, custom flows + templates |
| **Next** | Modules (support tickets, etc.), per-org module toggles |
| **Later** | Chat channels (Slack / Teams / WhatsApp) — approve without opening the app |
| **Later** | AI setup — describe a flow in chat, SignOff builds it |
| **Later** | Enterprise identity — SSO / Azure AD, import users, manage controls from AD |
| **Later** | Editions — open-source core, managed cloud, self-managed, premium features |
| **Later** | Public template sharing — copy another company's standard into your own site |

Each horizon must be reachable **without rewriting the last one.** If it can't be, the model is wrong.

---

## 5. Goals (what we're actually trying to achieve)

### Product goals
- A business can model how *they* approve things — not how a rigid tool thinks they should.
- An approver can act in **under a minute**, from wherever they are.
- Every decision is **traceable**: who, what, when, why (comment).
- Onboarding a new org's first flow takes **minutes**, not a consulting project.

### Business goals
- A free, self-hostable core that earns trust and adoption.
- Clear, honest upgrade path to paid (cloud, modules, premium features).
- A template ecosystem that makes SignOff *more useful the more people use it*.

### Engineering goals
- One engine, many front doors (web, chat, API, AI) — all front doors call the same **commands**.
- Modules plug in without touching the core.
- Same codebase, feature-flagged into editions.
- **Cheap to run:** the default deployment must fit on a small VPS; every choice is judged partly on
  its resource footprint. Optimize before it's a problem, not after the bill arrives.
- **Secure by default and privacy-compliant:** encrypted in transit and at rest, no data loss, least
  privilege, and built to meet **GDPR / UK / US** data-protection rules from the start.

---

## 6. Non-goals (v1 explicitly does NOT)

- Real legal e-signature.
- Being a full HR / ERP / project-management suite.
- Replacing chat — it meets people *in* chat, it isn't a chat app.
- Owning your data hostage — self-host is a first-class path.
- A marketplace or billing engine (later, maybe).

---

## 7. Success signals (qualitative — hard numbers live in Doc 3)

- A new business gets a real approval flowing the same day they sign up.
- Approvers act on time because the request *found them* where they already are.
- Orgs build their own templates and stop asking us "can it do X?".
- The core has been extended by a module without breaking approvals.
- Someone self-hosts it and never talks to us — and that's a win, not a loss.

---

## 8. What this means for the docs that follow

- **Doc 3** turns the signals above into numbers.
- **Doc 4** (personas) details requester / approver / org admin.
- **Docs 7–8** must model **org, user, and login separately** (§3.4) and **flows + templates** (§3.5).
- **Doc 9** locks the **command catalog** and light command/event architecture (§3.3, §3.10, §3.11).
- **Docs 14+ (ADRs)** must pick **portable, self-hostable** tech (§3.6), a **feature-flag** strategy
  (§3.7), defend a **low running cost / small footprint** (§3.8), and a concrete **security + data
  protection plan** (§3.9) covering GDPR / UK / US obligations.

---

*Next doc: **03 — Success Metrics**. Then 04 — Personas / Roles.*
