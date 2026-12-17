# SignOff — Competitive Moats (YC 7)

> Strategy reference. Not a build ticket. Maps what we want to build to
> Y Combinator’s 7 ways to build a moat.
>
> Product spine: Docs 1–2 (problem + vision). Stack: ADR 001.

---

## What is a moat?

A reason competitors struggle to take your customers — even if they copy the screens.

---

## How SignOff fits each moat

### 1. Process power
**Do a hard job so well a competitor would struggle to match your result.**

**Fit: strong (if we ship it well).**

Approvals + ordered chains + return/resume + permanent audit is hard to nail.
Most “easy” tools are chat, email, or bloated enterprise software. Doing the
boring workflow rules right (same commands for UI + agents, never lose history)
*is* the hard job.

### 2. Cornered resources
**Secure access to data, technology, or talent your competitors don't have.**

**Fit: weak today, possible later.**

We don’t own special data or secret tech yet. Later moats here: each org’s own
approval history, flow templates that work for their industry, and (if they
self-host) *their* data staying on *their* box. Talent/tech alone isn’t a moat yet.

### 3. Switching costs
**Build your product into customers’ daily work. Leaving means moving their data or teaching the whole team a new tool.**

**Fit: strong once they’re live.**

Flows, templates, people, tickets, and especially the **audit trail** become
daily work + compliance proof. Leaving means re-teaching the company and risking
“who approved what?” history. That’s sticky by design.

### 4. Counter-positioning
**Choose an offer a rival would lose money copying.**

**Fit: strong.**

Big rivals sell seats, modules, consultants. We offer: **free self-host core**,
cheap VPS, pay for managed/cloud/premium — not “tax every login.” A seat-based
giant copying “free forever on your server” would undercut their own model.
That’s the classic counter-position.

### 5. Branding
**Earn customers’ trust so they keep choosing you when someone else charges less.**

**Fit: not earned yet — build toward it.**

Trust brand = “this is where approvals are real.” Comes from: never lose audit,
security/GDPR as product rules, honest free→paid, agents that don’t cheat the
rules. Brand is a *result* of #1 + #4, not a logo.

### 6. Network effects
**Each new user makes the product more useful for others.**

**Fit: medium — only if templates/community land.**

One company using SignOff doesn’t make another company’s SignOff better *unless*
we get **shared/public templates**, a marketplace of flows, or multi-org patterns.
Inside one org, more users = more useful queues (weak network effect). Real
network effect is the template ecosystem in Doc 2.

### 7. Scale economies
**Lower the cost of serving each customer as you grow.**

**Fit: strong (stack choice).**

Go + Postgres + one small VPS + “shoebox” principle = cost per customer drops as
we grow (especially managed hosting). Self-host users cost us almost nothing.
That’s scale economy on *our* side; also makes free tier real.

---

## Scoreboard

| Moat | Fit now | How we win it |
|------|---------|----------------|
| Process power | Yes | Own the hard workflow + audit engine |
| Cornered resources | Not yet | Their data + templates over time |
| Switching costs | Yes | Daily work + compliance history |
| Counter-positioning | Yes | Free self-host vs seat-tax SaaS |
| Branding | Later | Trust from audit + honesty |
| Network effects | Later | Public templates / sharing |
| Scale economies | Yes | Cheap to run = cheap to grow |

---

## Bottom line

Strongest today: **4, 1, 3, 7** (counter-position, process power, switching costs, scale).

Weakest until they compound: **2 and 6** (cornered resources, network effects).

Don’t force all seven on day one. Build the engine so those two can grow later.
