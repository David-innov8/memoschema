# Session 3 — OWASP across every layer

Every risk has controls at several layers. Edge buys time; code and data give the guarantee. If we cannot detect it, we cannot respond.

## Defense-in-depth matrix

For each risk, plan controls in: **Edge · Code · Data · Platform · Pipeline · Detect**. Prefer ≥2 layers; never trust one alone.

## OWASP Top 10:2025 in Bankly

### A01 Broken Access Control

Bankly: C2, C3, C4, FE-2. Attack: `/balance?userId=102`.  
Stop: separate admin host; identity from token + ownership; deny by default; RLS; least-privilege DB; egress allow-list; alert multi-ID probes.

### A02 Security Misconfiguration

Nginx/Redis/storage defaults. Attack: `/.git`, backups, directory listing.  
Stop: autoindex off, hide version, deny dotfiles/backups, no debug, no default passwords, hardened images, config drift alerts.

### A03 Software Supply Chain Failures

Deps, containers, CI/CD. Attack: poisoned package steals deploy secrets.  
Stop: pin + lockfiles, SCA/SBOM/signed builds, least-privilege CI creds, advisory alerts.

### A04 Cryptographic Failures

TLS, hashing, backups, keys. Attack: stolen backup with weak hashes.  
Stop: TLS+HSTS; Argon2/bcrypt; encrypt fields/backups; keys in vault; cert/key alerts.

### A05 Injection

Repos queries, logs, FE output. Attack: crafted userId returns every row.  
Stop: parameterized queries; schema validation; output encoding; limited DB role + RLS; SAST; SQL-error alerts.

### A06 Insecure Design

Limits, approvals, concurrency. Attack: parallel drain; self-approval.  
Stop: rate limits; atomic ledger; idempotency; server limits; maker-checker; DB constraints; threat model + abuse tests; near-limit alerts.

### A07 Authentication Failures

C1, JWT, MFA. Attack: stuffing + OTP brute force.  
Stop: rate/lockout/bots; MFA; uniform errors; short tokens + refresh rotation; pinned JWT alg; revocable refresh; vault keys; failure/device/travel alerts.

### A08 Software or Data Integrity Failures

Webhooks, pipeline, deserialization. Attack: forged “paid” webhook.  
Stop: source IP extra; HMAC + timestamp + dedupe; valid state transitions; reconcile; signed artifacts; signature-fail alerts.

### A09 Logging and Alerting Failures

Audit, SIEM. Attack: secrets in logs; slow fraud unseen.  
Stop: request IDs; structured logs; redact secrets/PII; tamper-evident money audits; SIEM + tested alerts + runbooks.

### A10 Mishandling of Exceptional Conditions

Errors, timeouts, provider failures. Attack: timeout treated as success; stack to client.  
Stop: custom error pages; fail closed; central handler; backoff; unknown = pending; clean rollback; circuit breakers; stuck-pending alerts.

### SSRF (under A01)

Webhook callbacks, document fetches, provider calls. Attack: callback to cloud metadata.  
Stop: block internal ranges at proxy; avoid user URLs / allow-list + resolve-then-check IP; least privilege; egress filter + block metadata; review outbound from user input; alert internal destinations.

## Edge hardening (Nginx examples)

- `server_tokens off` — hide version (not app vulns)
- `autoindex off` — no listing
- `client_max_body_size` — size cap
- `limit_req` on login — throttle (not auth bypass)
- deny `/\.(git|env|…)` and `*.bak|zip|sql` — stop casual dumps
- `nosniff` + HSTS — browser hardening

Ask: what does each line stop, and what does it **not** stop?

## OWASP API Security Top 10

| ID | Risk | Bankly example |
|----|------|----------------|
| API1 | Broken object authZ | `?userId` on balance |
| API2 | Broken authentication | Weak tokens, no login throttle |
| API3 | Broken property authZ | Whole row / mass assignment |
| API4 | Unrestricted resource use | Huge exports, no rate limits |
| API5 | Broken function authZ | Customer hits approve |
| API6 | Sensitive business flows | Scripted transfers, OTP flood |
| API7 | SSRF | Callbacks into the network |
| API8 | Misconfiguration | Verbose errors, open CORS |
| API9 | Improper inventory | Old API version still live |
| API10 | Unsafe API consumption | Blind trust of provider |

## Beyond the Top 10

Excessive logging · business logic · race conditions · CORS/CSRF/headers · enumeration · file handling · insiders/privilege · non-production data / secrets in chat.

## Takeaways

1. Every risk has multi-layer controls — use more than one.
2. Edge buys time; code and data give the guarantee.
3. If we cannot detect it, we cannot respond.
