# SignOff — Success Metrics

> Doc 3 of the pre-code chain. Turns Doc 2's "signals" into things we can actually count.
> Plain language. No tech. Rule: if a metric can't change a decision, it doesn't belong here.

---

## 1. How to read this

Two kinds of goals:
- **MVP goals** — proves the *engine* works. Optimize for these now.
- **Long-term goals** — proves the *product* works. Direction, not this sprint.

Also: some metrics are **leading** (things we control, early signal) and some are **lagging**
(outcomes). We steer on leading, we report on lagging.

---

## 2. North Star (the one number that matters)

**Approvals completed per week, per active org.**

Why this one: it can only go up if a business keeps real work running through SignOff. It captures
activation *and* retention *and* usefulness in a single number. Vanity metrics (sign-ups, downloads)
can rise while this dies — so this is the one we watch.

---

## 3. MVP goals (engine is right)

### Activation — "they got it working"
| Metric | Target | Why |
|--------|--------|-----|
| Time to first approval completed | **< 1 day** from sign-up | Onboarding must be minutes, not a project |
| Orgs that complete ≥1 approval in week 1 | **≥ 60%** | If they never finish one, nothing else matters |
| Steps to create a first flow | **≤ ~5 min**, no help/docs | The flow builder must be obvious |
| Support "how do I..." contacts in first week | **trending down** | Ramp is self-serve, not hand-held |

### The core job — "approvals actually flow"
| Metric | Target | Why |
|--------|--------|-----|
| Approver acts in **< 1 minute** | median | This is the promise from Doc 2 |
| Requests stuck / never decided | **< 10%** | Dead requests = dead product |
| Multi-step requests that complete fully | **≥ 90%** | The ordered multi-party path is the point |
| Approvals done from a **phone** | **≥ 50%** | "On the go" must be real, not a slogan |

### Trust — "the record is believable"
| Metric | Target | Why |
|--------|--------|-----|
| Requests with a full audit trail (actor + time + comment) | **100%** | Non-negotiable for approvals |
| Orgs that export / read their history | **> 0 and rising** | Proves the record has value to them |

### Templates — "they make it theirs"
| Metric | Target | Why |
|--------|--------|-----|
| Orgs that save ≥1 custom template | **≥ 30%** | Custom, not template-locked (§9.2 Doc 1) |
| Orgs that start from a template | **≥ 50%** | Templates must be the fast path, not a detour |

### Cost — "runs on a shoebox" (§3.8 Doc 2)
| Metric | Target | Why |
|--------|--------|-----|
| Default deploy fits a **small VPS** | must | Free + self-host only works if it's cheap |
| Idle footprint (memory / CPU) | **low, flat** | No idle resource hogs |
| Cost per active org | **trending to near-zero** | Margin lives here |

---

## 4. Long-term goals (product is right)

| Goal | Metric | Direction |
|------|--------|-----------|
| Modules get used | % orgs with ≥1 extra module on | rising |
| Modules don't break core | core approval success rate flat as modules grow | must hold |
| Chat channels land | % of approvals done from Slack/Teams/WhatsApp | rising |
| AI setup lands | % flows created via chat/AI | rising |
| Enterprise lands | % orgs using SSO/AD | rising |
| Editions land | self-host installs, cloud sign-ups, premium conversions | rising |
| Template network | public templates published / copied | rising |

---

## 5. Security & compliance (must-hold — never "trade off")

These aren't goals to hit and move on from; they're **floors**. Breaching any one is a failure, no
matter what the other numbers say. (Doc 2 §3.9.)

| Metric | Target | Why |
|--------|--------|-----|
| **Data breaches** | **0** | User data must never be breached |
| **Data loss (RPO)** | **near-zero**, with tested backups | Approved means *safely recorded* |
| **Restore test (RTO)** | proven, on a schedule | An untested backup isn't a backup |
| **Encryption in transit + at rest** | **100%** of user data | Baseline, not a feature |
| **Critical vulnerabilities open** | **0 past SLA** | Patch fast; the clock is the metric |
| **Audit trail integrity** | tamper-evident, 100% | Approvals are worthless if the record lies |
| **Data-protection requests (access/delete/export) handled in legal window** | **100% on time** | GDPR / UK / US legal deadlines |

**Compliance targets (direction, per doc 2 §3.9):**
- **GDPR (EU/UK)** — lawful basis, data-subject rights (access, delete, port), breach notification,
  data-processing agreements, and **self-hosting so data can stay in-region**.
- **US** — per-state privacy laws (CCPA-style rights) and sector rules where they apply.
- **By design** — data minimisation, retention limits, and "delete means delete" — so compliance is a
  property of the model, not a document bolted on.

---

## 6. Anti-metrics (things we refuse to optimize)

- **Total sign-ups.** A flood of empty accounts is noise. We care about *active orgs*.
- **Features shipped.** More surface = more bloat, which breaks §3.1/§3.2 of Doc 2.
- **Time in app.** Success is approval *in under a minute* — less time is *better* here.
- **Self-host installs we can monetize.** A free self-hoster is a win (Doc 2 §6), not a leak.

---

## 7. Instrumentation note (for the build docs)

Do not build all of this at once. But decide **now** that metrics must be *emittable from the core*
as events (approval.created, approval.acted, template.saved, flow.created) — or they'll be impossible
to reconstruct later. *(This is a build-doc concern; noted here so the domain model leans that way.)*

---

*Next doc: **04 — Personas / Roles**. Then 05 — Requirements / User Stories.*
