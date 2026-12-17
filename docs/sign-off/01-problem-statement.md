# SignOff — Problem Statement (One-Pager)

> Doc 1 of the pre-code chain. Working name "SignOff", to be renamed.
> Plain language. No tech in here on purpose — that comes at step 11+.

---

## 1. The one-liner

Businesses run on "someone has to approve this before it moves" — and today that happens in
WhatsApp chats, emails, and paper. **SignOff is the place where those approvals live:** you send
something to the people who must approve it, they sign off, and everyone can see who approved what,
when, and what happens next.

---

## 2. The pain (why this exists)

- Approvals get lost in chat threads. Nobody knows who is still holding the ball.
- There is no record. "I never approved that" / "You never asked me" — no proof either way.
- Real workflows need **several people in order** (a manager, then finance, then the boss), and chat
  cannot model that.
- Small/mid businesses cannot afford big enterprise approval software, so they use nothing.

---

## 3. Who has this pain

| Who | What they need |
|-----|----------------|
| Small / mid business admin | Send requests for approval and track them |
| Approvers / managers | See what is waiting on them, approve or reject with a reason |
| Finance / ops staff | A record of what was approved, by whom, when |
| Whole team | Stop losing decisions in chat |

**Primary buyer:** the business itself — small, medium, or large. The practical floor is **~2 people**
(one requester, one approver); below that there's nobody to approve.

*(Persona detail goes in Doc 4 — this is just who they are.)*

---

## 4. What SignOff is (MVP)

The smallest thing that is actually useful and demo-able:

1. A user creates a **request** (leave, expense, purchase, whatever) — a form with fields.
2. The request is routed to **one or more approvers, in order**.
3. Each approver **approves, rejects, or sends back** with a comment.
4. Everyone sees the current status and a full **history / audit trail**.
5. When all approvals are done, the request is **complete** (and can trigger a next action later).

A request is never locked to a fixed shape — the org defines the **flow** it follows (who approves,
in what order), and can save that flow as a **reusable template** (see §9).

MVP = **approval workflows + multi-party (ordered) sign-off.** Nothing more.

---

## 5. The bigger picture (NOT MVP — the direction)

The approval engine is the foundation. Over time SignOff becomes a **modular business platform**:
support tickets, and other business functions, live as **modules**.

**Key product principle: users turn ON only the modules they want.**
You don't get a bloated app — you get the pieces your business actually uses, and nothing else.

| Layer | What it is | MVP? |
|-------|-----------|------|
| Core | Approvals + multi-party sign-off + audit trail | ✅ Yes |
| AI | Chat to set up approvals; start from templates; AI helps build the workflow | ❌ Later |
| Enterprise | SSO / Azure AD login; import users from AD; manage users + controls from AD | ❌ Later |
| Channels | Chat integrations (Slack, Teams, WhatsApp) — notify, review, approve without opening the app | ❌ Later |
| Modules | Support tickets, requests, HR, procurement, etc. | ❌ Later |
| Platform | Turn modules on/off per organization | ❌ Later |
| Editions | Open-source core anyone can self-host; paid cloud/self-managed; premium features | ❌ Later |

### Two big directions to design *toward* (not build yet)

**1. AI-assisted setup.** Instead of filling long forms, a user chats — "when someone takes leave,
their manager approves, then HR" — and SignOff builds the approval for them. Templates are the shortcut
version of the same thing. (Later; but the domain model must allow "build an approval" to be a thing a
machine can drive, not just a click path.)

**2. Enterprise / identity.** Big orgs want to just plug in their existing login (SSO / Azure AD),
pull their people in from AD, and manage users + permissions from AD — not re-create everyone by hand.
(Later; but the domain model must not assume "one person signs up with email + password" is the only
way in. Org, user, and login must be separate ideas from day one.)

**3. Open-core + self-host.** The core is **open source and self-hostable** by anyone. On top of that:
a managed cloud version, a "we run it for you" self-managed version, and **premium features** that are
paid. (Later; but this decides real things early — the core must be cleanly separable from premium,
and "runs on one box for one team" must be a supported, easy path. It also nudges every choice toward
portable, self-hostable tech: Postgres, no hard dependency on a single cloud's locked-in service.)

**4. Chat channels.** The app should be reachable where people already are — **Slack, Teams, WhatsApp**.
Not just notifications: review a request and approve straight from the chat, on the go. (Later; but it
forces one rule early — **the act of approving must be a thing you can trigger from outside the web app**,
i.e. every real action needs a clean API/command behind it, not just a button on a page. Also decides the
notification model must be channel-agnostic, not "email only".)

The list of directions will keep growing — the Core is what must stay small and right.

---

## 6. Why now / why us

- Small businesses are already drowning in chat approvals today — the pain is real and daily.
- Building the approval engine first means every future module plugs into the same spine.
- Code is cheap; getting the *model* right once means new modules are wiring, not rebuilding.

---

## 7. What "winning" looks like (first version)

- A business signs up, creates an approval request, and it reaches the right people.
- An approver approves it in under a minute from their phone.
- At the end, there is a clear, trustworthy record of who approved what and when.
- No one has to ask "where is that request?" in a chat again.

*(Hard numbers / targets go in Doc 3 — Success Metrics.)*

---

## 8. Out of scope (for now)

- Payments / money movement
- Being a full HR or ERP system
- Module marketplace
- Mobile apps (web first)
- Real legal e-signature (approve/reject in-app only, for now — §9.4)
- Anything that is not "route it, approve it, record it"

---

## 9. Decisions so far (were open questions — now settled)

1. **Primary buyer = businesses of any size** (small → large). Not tied to headcount.
   The realistic floor is a business with **at least ~2 people**: a **requester** and an **approver**.
   A business of one has nobody to approve them, so that's the natural lower bound.
2. **Flows are fully customizable, not template-locked.** A template (built-in or shared by another
   company) is only a *starting point* — every org can edit, extend, and save its own version.
   Users build their own **flows, memos, and structures**, then save them as **internal templates**.
3. **Templates can be shared publicly.** A company can publish a template as **open-source**, and
   another org can **copy it and replicate it** in their own workspace. (Comes with the open-core story.)
4. **No real e-signature now.** "Sign-off" means in-app approve/reject with trust + audit trail.
   A true legal signature may be needed later — deliberately out of scope for now.

## 10. Still open (to resolve in later docs)

5. How do modules relate to orgs — per-org on/off, per-user, or per-plan?
6. Identity: is a "user" always a person who signs up, or can a user exist only in the org's AD?
7. Where is the **core / freemium / premium** line, and what limits does each package have?
   **Agreed direction:** every feature sits behind a **feature flag**; a flag can be pointed at
   open-source, freemium, or premium, and each package has its own limits. Exact edges still TBD.
8. Which chat channel is first, and does approving from chat need the *same* permissions as in-app
   (it must — channels are just another front door, never a security shortcut). Approach TBD.

---

*Next doc: **02 — Product Vision & Goals**, then 03 — Success Metrics.*
