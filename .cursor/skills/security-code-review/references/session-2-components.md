# Session 2 — Components: what and why

Know the component. Know the risk it removes.

## Frontend (FE-1, FE-2)

- Usability only — **never** a security control.
- Treat client as hostile; server re-validates everything.
- Auto-escaping, CSP, no secrets in bundle, admin on separate origin.
- Mistake: “we validate in the frontend, so the backend is safe.”

## The request: only a JWT

Balance example: `GET /api/accounts/balance` with `Authorization: Bearer …` only.  
No user ID, no account number, no body. Token is the only input (`sub`, `role`, `iat`, `exp`).

## Request path

Request → Middleware → Controller → Service (→ Helper) → Repository → Database

## Routes and middleware (MW-1…7)

- Routes = attack surface. Deny by default. GET never changes state.
- Order: rate limit → authN → authZ → validate → idempotency → handler → safe errors.
- Mistake: one forgotten route without auth, leftover debug route.

### Bad auth middleware smells

| Issue | Smell |
|-------|--------|
| Missing JWT secret | `JWT_SECRET \|\| 'dev-secret'` |
| Weak verify | No pinned alg / iss / aud |
| No revoke | Token works until exp only |
| Stale roles | Role only from token |
| Leaky errors | `error: e.message` |
| No detect | No throttle / failure logs |

## Auth mechanisms

Sessions (browser), JWT (APIs/mobile), OAuth2/OIDC (SSO), API keys (server-server), mTLS (partners), MFA (login + sensitive actions).  
Passwords: Argon2/bcrypt, throttle, safe reset. Proven libs only.

### JWT payload

- **Put in:** sub, iss, aud, exp, jti, scope/role  
- **Keep out:** balances, PII, secrets (encoded ≠ encrypted)  
- Pin algorithm; reject `none`; short expiry + refresh rotation; plan revocation

## Controllers / services / helpers

- Thin controllers; rules in services; small pure helpers.
- Money as integers/decimals — never floats. No homemade crypto.
- Mistake: same rule copied into two controllers.

### Bad balance controller

`req.query.userId || req.user.sub` → query wins → BOLA.  
`authorize('customer')` alone ≠ ownership of this account.

### Bad service

Trusts given userId; spreads whole DB row; error `"No account for user " + userId`; no audit log.

### Bad money helper

`parseFloat` → floating money / `NaN`; no currency/sign checks.

## ORM / repository / RLS

- Parameterize always; allow-list create/update fields; least-privilege DB roles.
- String concat SQL = injection. ORM ≠ protection; raw escape hatches and mass assignment still bite.
- **RLS:** second line of defense for BOLA. Complements app authZ — does not replace it.

## Webhooks (C5)

HMAC raw body, constant-time compare, timestamp window, dedupe event ID. Ack fast, process via queue. One secret per provider.  
Mistake: “only the provider knows the URL.”

## Outside the code

Timeouts/backoff, restricted egress, vault + rotation, structured logs + correlation IDs, redact tokens/OTPs/PII.  
Mistake: committed `.env`, logging full bodies.

## Transfer function must do

**Who/what:** token identity · owns source · amount/currency/limits · verified beneficiary · idempotency key  

**Risk:** velocity · step-up OTP for new device/payee · maker-checker over threshold · fraud/sanctions  

**Move money:** atomic reserve · debit+ledger one txn · provider with timeout+idempotency · unknown = pending  

**Outcome:** complete/notify · reverse on fail · bank returns · reconcile · audit · alert  

## Takeaways

1. Each component removes a specific risk; none removes them all.
2. Frontend = experience, backend = truth, database = last guard.
3. The eight questions apply to every function.
