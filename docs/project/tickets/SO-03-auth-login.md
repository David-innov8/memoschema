# SO-03 — Auth: login, password reset, session

| Field | Value |
|-------|--------|
| Status | Ready |
| Area | Auth |
| Assignee | *(set in Notion)* |
| Depends on | SO-01, SO-02 |

## Summary (keep updated)

Users sign in with **email + password**. Passwords are hashed. They can request a reset by email and set a new password with a token. After login, the React app calls the API as that user. Logout ends the session.

## Doc context

- Commands: `LoginWithPassword`, `RequestPasswordReset`, `ResetPassword` (Doc 09)
- Routes: Doc 11 §4 — `POST /api/v1/auth/login`, password-reset request/confirm, logout
- Tables: `users`, `logins` (Doc 12)
- Permissions: public auth routes; everything else needs session (Doc 13)

## Done when

- [ ] Login success + failure behave correctly  
- [ ] Reset request always safe (no email enumeration leak if we can avoid it)  
- [ ] Reset confirm updates password hash  
- [ ] Authenticated request carries user + org membership  
- [ ] Tests cover happy path + wrong password  

## Continue from

*(assignee leaves notes here)*
