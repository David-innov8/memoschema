---
name: security-code-review
description: >-
  Security code review for banking-style APIs using Bankly training
  (design/threat modeling, components, OWASP layers). Use when the user asks
  for a security code review; building or reviewing auth, accounts, transfers,
  beneficiaries, webhooks, middleware, RLS, JWT; reviewing large diffs, PRs,
  or multi-file changes for security issues; or mentions Bankly, threat model,
  BOLA, maker-checker, or secure coding for payments.
---

# Security code review

Training from Sessions 1–3. Apply before writing or reviewing money-moving code.

## Model (required)

**DeepSeek Flash only** — `deepseek/deepseek-v4.1-flash`.

- Skills cannot pin a model. Reviews must run via the **`security-code-review` subagent** (`.cursor/agents/security-code-review.md`), which sets that model.
- Parent agents: **delegate** this work to that subagent. Do not run the review yourself on another model.
- Manual invoke: `/security-code-review` (or ask for the security-code-review agent). Confirm the task card shows DeepSeek Flash.

## Workflow (review → fix → verify, no endless loop)

```
/security-code-review  →  report
        ↓ (if findings + can_fix)
/security-fix        →  propose → YOU approve → apply  (max 1 round)
        ↓
/security-code-review  →  verify-only → stamp → commit/push
```

**Loop break:** at most **one** `security-fix` round per cycle. The second review is verify-only and must not spawn the fixer again. Extra rounds only if you say “another fix round”.

State: `python3 .cursor/hooks/security-workflow.py status`  
Report file: `.cursor/security-review-report.md`

## Commit / push gate

Agent `git commit` / `git push` stay **denied** until `verified` (or `bash .cursor/hooks/mark-security-review.sh`).

Prefer: `python3 .cursor/hooks/security-workflow.py verified` after a clean/accepted verify pass.

Emergency only (ask the user first): `SECURITY_REVIEW_BYPASS=1`

## Before any function (8 questions)

1. Who may call this, and how do I know?
2. Which inputs are untrusted, and what is valid?
3. What state changes, and must it be atomic?
4. What if it runs twice, or two run at once?
5. What if a dependency fails halfway?
6. What gets logged, and what never does?
7. What does the caller see on error?
8. What would an attacker try here?

## Design rules (Session 1)

- Ask what could go wrong **before** coding.
- One function, one task. Minimum data across each trust boundary.
- Validate at every crossing (edge → app → DB → provider). Write input/output contracts first.
- Identity comes from the **token only** — never trust client-supplied user/account IDs.
- Threats include banks, providers, customers, and insiders — not just bugs in our code.

Trust boundaries: TB-1 internet→edge, TB-2 edge→app, TB-3 app→data, TB-4 providers, TB-5 customer↔admin.

Controllers: C1 Auth, C2 Account, C3 Transfer, C4 Beneficiary, C5 Webhook.

## Layer ownership (Session 2)

| Layer | Owns | Must never |
|-------|------|------------|
| Frontend | UX only | Be a security control |
| Middleware | rate, authN, authZ, validate, idempotency, audit, safe errors | Business rules |
| Controller | HTTP in/out, call one service | SQL or business rules |
| Service | Rules, ownership, orchestration | HTTP details |
| Helper | Small pure utils | Hidden I/O / state |
| Repository | DB access only | Business rules |
| Database + RLS | Last guard on rows | Blind trust of the app |

Middleware order: rate → authN → authZ → validate → idempotency → handler → safe errors.

### Hard no's from the bad examples

- No `JWT_SECRET || 'dev-secret'`; pin algorithm; check iss/aud/exp; plan revocation.
- No `req.query.userId || req.user.sub` — token subject wins.
- No string-built SQL; parameterize; allow-list fields (no mass assignment).
- Money as integers/decimals — never floats.
- Webhooks: HMAC on raw body, timestamp window, dedupe event ID, ack fast + queue, reconcile with provider API.
- Unknown provider result = **pending**, never paid.

### Transfer must cover

Identity + ownership · amount/currency/limits · verified beneficiary · idempotency · velocity/OTP/maker-checker · atomic debit/ledger · provider call with timeout + key · success/fail/reconcile · audit + alert.

## Defense in depth (Session 3)

Stop each risk at **several** layers (edge, code, data, platform, pipeline, detect). Edge buys time; code + data give the guarantee; if you cannot detect it, you cannot respond.

Map work to OWASP Top 10:2025 + API Top 10 + SSRF under A01. Prefer:

- A01/API1/API5: token identity, ownership checks, deny-by-default, RLS, separate admin plane
- A05: parameterized queries + schema validation
- A06: atomic ledger, idempotency, server-side limits, maker-checker
- A07: MFA, rate limit/lockout, short tokens + refresh rotation
- A08: webhook HMAC/dedupe/state machine; signed pipeline artifacts
- A09: structured logs, redact secrets/PII, SIEM + tested alerts
- A10: fail closed; timeouts; unknown = pending

## How to use this skill

When implementing or reviewing:

1. Run the 8 questions on the change.
2. Name the controller/flow (C1–C5 / DF-1–DF-6) and trust boundaries crossed.
3. Check each layer’s “owns / must never.”
4. List mitigations at ≥2 layers; say what detection looks like.
5. Flag anything that trusts the client, skips authZ, uses floats for money, or treats timeouts as success.

## Big-diff / PR security review

Use this when the user asks to review a large change, PR, or multi-file diff. **Find first — do not rewrite everything unless asked.**

### Steps

1. Scope the diff (changed paths, new routes, money/auth/webhook touchpoints).
2. Map each hot path to C1–C5 / DF-* and trust boundaries crossed.
3. Walk the checklist below against the **diff only** (and directly called code if needed).
4. Report findings in the format below. Stop after the report unless the user says fix.

### Checklist (tick in the report)

- [ ] Identity from token only (no client userId/accountId trusted)
- [ ] AuthN + authZ on every new/changed route; deny by default
- [ ] Ownership / object-level checks; admin plane not reachable from customer
- [ ] Inputs validated (schema); no mass assignment
- [ ] No string-built SQL; queries parameterized; fields allow-listed
- [ ] Money as int/decimal; limits + idempotency on state-changing money ops
- [ ] Concurrent / double-submit / retry: atomic or safe; unknown provider = pending
- [ ] Webhooks: HMAC, timestamp window, dedupe, state machine
- [ ] Errors generic; no secrets/OTPs/PII in logs or responses
- [ ] Detection: audit / alert hooks for denied access, money moves, signature fails

### Report format

```markdown
# Security code review

**Scope:** <paths / PR / summary of what changed>
**Flows touched:** <C# / DF-#>
**Boundaries:** <TB-#>

## Checklist
- [x] / [ ] … (copy items above)

## Findings

### Blocking
- **[A0x / API#]** `path:symbol` — what is wrong
  - Missing control: …
  - Attacker can: …
  - Fix direction: … (one line; no full rewrite)

### Should-fix
- …

### Nit
- …

## What’s solid
- <1–3 things done right>

## Suggested next fix order
1. …
```

Severity: **Blocking** = money loss, auth bypass, injection, forged webhook success. **Should-fix** = weak defense-in-depth, missing detect, design smell. **Nit** = style/clarity that helps security review.

## References

- [Design & threat modeling](references/session-1-design.md)
- [Components & code smells](references/session-2-components.md)
- [OWASP across layers](references/session-3-owasp.md)
- Source decks: `references/Session 1.pptx`, `Session 2.pptx`, `Session 3.pptx`
