# SmartMart Security Hardening Plan

## Safety rules
- Work only on the `security-hardening` branch until reviewed and explicitly approved for merge.
- Do not change or delete the existing `main` branch.
- Preserve the current app's features and all existing local records.
- Never expose Supabase service-role keys or other server secrets in browser code, the repository, or an APK.
- Do not claim a security feature is complete until it has been implemented and tested.

## Current security baseline (source review)
- Passwords are salted and PBKDF2-hashed in the browser with Web Crypto.
- Login verification and role checks run in client-side JavaScript.
- Business records and the audit log are stored in browser localStorage.
- The current app has local JSON backup/restore and CSV exports.
- There is no verified server-side authorization boundary, email OTP flow, trusted-device system, secure account recovery, or integrated encrypted cloud backup/synchronization.
- A browser-side role check cannot protect records from a user who can modify the client or local storage.

## Target architecture
1. Keep the existing offline-first interface and local workflows.
2. Use Supabase Auth for account identity and sessions.
3. Put business data access behind Supabase Row Level Security (RLS) and narrowly scoped database policies. The database, not the UI, must enforce tenant/store membership and roles.
4. Keep privileged operations in trusted server-side functions. Never put a service-role key in the app.
5. Require email OTP for new/unrecognized devices and risk-based sign-ins; require step-up verification for sensitive operations.
6. Add trusted-device registration with revocation, session expiry, recovery codes, and a safe account-recovery process.
7. Add encrypted off-device backups and controlled restore, then offline sync with explicit conflict handling.
8. Preserve a local offline mode. Define which actions may be queued offline and which high-risk actions must wait for server verification.

## Implementation phases
### Phase 1 — Security design and data inventory
- Map every role and sensitive action.
- Define store ownership, staff membership, device identity, session, and backup records.
- Review existing SmartMart-specific Supabase objects and policies before changing anything.
- Do not modify Hotel Manager Pro tables or policies.

### Phase 2 — Server-enforced identity and permissions
- Integrate Supabase Auth without breaking first-run onboarding.
- Create/verify SmartMart-only membership and role records.
- Apply and test RLS for every SmartMart table and storage path.
- Enforce permissions in the database/server layer, not only in JavaScript.

### Phase 3 — OTP, device trust, and recovery
- Configure a client-owned SMTP provider before relying on production email delivery.
- Implement OTP verification, expiry, attempt limits, rate limits, and new-device checks.
- Add trusted-device management, revocation, recovery codes, and step-up verification.

### Phase 4 — Audit, encrypted backup, and restore
- Make security-sensitive audit events server-verified and tamper-resistant.
- Encrypt backup data before upload; restrict each user's storage folder with policies.
- Test restore on a separate device/account without overwriting the original data.
- Show backup status and last successful backup time.

### Phase 5 — Offline sync and release validation
- Add a durable sync queue, idempotency, and conflict review.
- Test offline/online transitions, account isolation, role bypass attempts, OTP abuse, device revocation, backup recovery, and migration from existing local data.
- Run a full regression test of POS, receiving, stocktaking, products, reports, and exports.
- Only propose merging to `main` after review and explicit approval.

## Important dependencies and release gates
- Production OTP email requires a verified SMTP sender/domain and delivery testing.
- Backend policies and server functions must be tested against real user roles and multiple stores.
- Existing local data needs a non-destructive migration/export path and a tested rollback plan.
- No production-readiness claim should be made until security tests and full app regression tests pass.
