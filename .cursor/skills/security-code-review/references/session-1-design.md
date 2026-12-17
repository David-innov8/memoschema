# Session 1 — Think before you code

Design and threat modeling with the Bankly prototype.

## Why design first

Security failures often begin at design:

- Missing approval → transfers skip review
- Limit nobody enforced → no limit checked
- Retry that pays twice → one request, two payments

The system did exactly what it was designed to do.

## Bankly map (keep in view)

- **Clients:** FE-1 customer app, FE-2 admin portal (TB-5 separates planes)
- **Edge:** EDGE-1 WAF, EDGE-2 Nginx
- **App:** MW-1…7 (rate, authN, authZ, validate, idempotency, audit, errors); C1–C5; SVC helpers
- **Data:** DB-1 Postgres/RLS, DB-2 Redis, DB-3 object store, Q-1 queue
- **Platform:** secrets vault, logs→SIEM, CI/CD
- **External:** EXT-1 provider API, EXT-2 webhook, EXT-3 KYC/OTP
- **Flows:** DF-1 login+MFA, DF-2 balance, DF-3 add payee, DF-4 transfer+approval, DF-5 provider webhook, DF-6 statement

## Five controllers

| Controller | Job | Used by |
|------------|-----|---------|
| C1 Auth | Login, MFA, refresh, logout | Customer, admin |
| C2 Account | Balances and statements | Customer |
| C3 Transfer | Initiate, approve, status | Maker / checker |
| C4 Beneficiary | Add, list, remove payees | Customer |
| C5 Webhook | Inbound payment status | Payment provider |

Before building each: input data, data model, output data, who uses it — and what could go wrong.

### Per-controller risks

- **C1:** brute force, user enumeration, tokens that never expire
- **C2:** another user’s account ID accepted, response over-shares
- **C3:** double send, tampered amount, self-approval
- **C4:** payee swapped before transfer, account-name enumeration
- **C5:** forged, replayed, or duplicate events

### Layers around them

- **FE:** client-supplied IDs trusted, secrets in the bundle
- **MW:** one route skipped, wrong order, errors that leak
- **SVC/HLP:** rules duplicated, one function doing many jobs
- **DB:** app account with admin rights, missing RLS

## Trust boundaries

| Boundary | Crossing | What changes |
|----------|----------|--------------|
| TB-1 | Internet → edge | Untrusted callers meet first control |
| TB-2 | Edge → application | Only filtered traffic reaches code |
| TB-3 | Application → data | Code gains power over records; RLS last guard |
| TB-4 | App ↔ external providers | Third parties we do not control |
| TB-5 | Customer plane ↔ admin plane | Higher privilege, separate origin, approvals |

## Scoping data to boundaries

1. One function, one task
2. Minimum data per crossing (client sends token; server derives the rest)
3. Check at every crossing
4. Clear contracts (owner, input, output) before coding

## Threat model DF-4 (transfer + approval)

| Threat | In Bankly | Design mitigation |
|--------|-----------|-------------------|
| Spoofing | Stolen token starts transfer | Step-up OTP, short-lived tokens |
| Tampering | Amount/payee altered | TLS, server recalculation, schema checks |
| Repudiation | “I never sent that” | Audit: who, what, when, device, approver |
| Info disclosure | Errors reveal account existence | Generic errors, field-level access |
| DoS | Transfer flood, slow provider | Rate limits, timeouts, queue |
| Elevation | Customer calls approval | Function-level authZ, separate admin plane |

Beyond our code: receiving bank issues, provider/rails outages & duplicates, race/limit/retry bugs, compromised devices & SIM swap, insider self-approval and log tampering.

## DF-5 webhook — what could go wrong + scope

Forged / replayed / duplicate / out-of-order / malformed / wrong transfer / leaked secret / retry storm.

Mitigations: HMAC on raw body, timestamp window, dedupe on event ID, state machine, size+schema limits, ack fast + queue, one secret per provider rotated, reconcile with provider status API.

## Takeaways

1. Ask what could go wrong before anything is built.
2. Scope data to boundaries; one clear task per function.
3. Threats reach beyond our code.
