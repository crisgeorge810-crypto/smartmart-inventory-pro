# SmartMart Database Security Design

Status: design only — no live database changes authorized by this document.
Target repository: crisgeorge810-crypto/smartmart-inventory-pro
Target branch: security-hardening

## 1. Isolation and preservation
- All new database objects must use the `smartmart_` prefix and belong only to SmartMart.
- Do not alter, rename, drop, or repurpose Hotel Manager Pro tables, policies, storage, or functions.
- Preserve the existing localStorage key `smartmart_inventory_pro_v1` and provide a tested migration path before changing local data formats.
- Never place Supabase service-role or other secret keys in browser code, the Android package, or GitHub.

## 2. Identity and store membership
Use Supabase Auth as the identity provider. Store SmartMart-specific membership separately:
- `smartmart_stores`: one record per shop/business, with an owner user ID and timestamps.
- `smartmart_memberships`: store ID, auth user ID, role (owner/manager/cashier), active status, and timestamps.
- `smartmart_member_permissions`: explicit per-member permission overrides, controlled by the Owner.
- `smartmart_devices`: user/store association, device public identifier, trusted/revoked status, last seen, and audit timestamps. Never store device secrets in plaintext.

A user may access a store only through an active membership. All store-owned records must carry a store ID. Database policies must verify membership for the authenticated user and the requested store.

## 3. Role and permission enforcement
Enforce permissions in database policies and trusted server-side functions, not only by hiding buttons or checking JavaScript roles.
- Owner: full store control.
- Manager: receive stock and record expenses by default. Owner can independently disable either permission. Other elevated permissions require explicit delegation.
- Cashier: POS checkout and minimum product lookup needed to serve customers.
- Price changes: Owner by default; Manager only when explicitly delegated.
- Stock adjustments: Owner or explicitly permitted Manager.
- Staff roles, account security, trusted devices, backup restore, and recovery settings: Owner only.
- Sensitive actions require a recent step-up verification, even when the user has the underlying role.

Every write operation must check both active store membership and the specific permission at the server/database boundary.

## 4. OTP, trusted devices, and sessions
- Use Supabase Auth for sign-in; do not build a parallel password store.
- Require email OTP verification for new/unrecognized devices and suspicious sign-ins, subject to provider capabilities and a configured production email sender.
- Require step-up OTP for sensitive operations: price changes, stock adjustments, deleting records, changing staff permissions, restoring backups, and account-security changes.
- Trusted-device status must be revocable by the Owner and must not bypass step-up checks for sensitive actions.
- Use short-lived, revocable sessions and re-check authorization on the server for each sensitive operation.
- Provide secure recovery and one-time backup codes. Store only salted hashes of recovery codes; never log OTPs, passwords, access tokens, or recovery codes.
- Production email delivery is not ready until a verified custom SMTP sender/domain is configured and tested. Do not claim OTP delivery is production-ready before that.

## 5. Audit trail
Create a SmartMart-only append-oriented audit table such as `smartmart_audit_logs` containing store ID, actor user ID, action, affected record type/ID, timestamp, request/correlation ID, and safe metadata.
- Ordinary users must not be able to update or delete audit entries.
- Insert audit entries through trusted database functions/server-side operations.
- Do not include passwords, OTPs, tokens, secret keys, or unnecessary personal data in audit metadata.
- Audit critical actions including sign-in/security events, price changes, stock adjustments, receiving, expenses, staff/permission changes, backup creation/restoration, and exports.

## 6. Backup and restore
Use the private `smartmart-backups` storage bucket, with storage policies scoped to the authenticated user's authorized store path.
- Encrypt backup content before upload using a documented key-management design; do not treat a private bucket alone as encryption.
- Keep backup metadata in a SmartMart-only table such as `smartmart_backups`: store ID, owner ID, object path, creation time, format/version, size, checksum, and status.
- Never expose another store's backup paths or objects.
- Restore is Owner-only, requires step-up OTP, validates file integrity/schema/version, creates a pre-restore safety backup, and records an audit event.
- Test restore onto a replacement device before claiming disaster recovery works.

## 7. Offline operation and synchronization
- Keep the existing local-first workflow available when internet is unavailable.
- Queue permitted offline changes locally with unique operation IDs and timestamps; do not trust client timestamps or local role flags as authorization.
- On reconnect, authenticate and re-authorize each queued operation on the server. Reject or quarantine conflicts and unauthorized operations rather than silently overwriting server data.
- Define conflict handling for stock quantities, sales, expenses, and product prices before enabling multi-device writes.
- Show clear sync state and last successful backup/sync time.

## 8. Cashier and reporting defaults
Security-first defaults pending product-owner confirmation:
- Cashiers see their own current-shift sales and receipts, not all-store financial history.
- Managers can view operational reports needed for their duties, but report export is Owner-only unless the Owner explicitly grants export permission.
- One Owner account per store by default. Additional Owner-level access should require an explicit ownership transfer or controlled invitation flow, not a Manager role change.

## 9. Proposed SmartMart-only database objects
Proposed names only; verify the live schema before creating anything:
- `smartmart_stores`
- `smartmart_memberships`
- `smartmart_member_permissions`
- `smartmart_devices`
- `smartmart_audit_logs`
- `smartmart_backups`
- `smartmart_recovery_codes` (hashed one-time codes, if not handled by a secure Auth-supported alternative)

Existing `smartmart_devices`, `smartmart_backups`, and `smartmart-backups` bucket may already exist. Inspect their definitions, ownership, grants, and policies before deciding whether to reuse or adjust them.

## 10. Required validation before implementation
1. Read-only inventory of existing schemas, tables, columns, constraints, indexes, functions, triggers, grants, RLS status/policies, and storage bucket policies.
2. Confirm no Hotel Manager Pro object will be changed by each migration.
3. Write idempotent, narrowly scoped SQL migrations with explicit rollback notes.
4. Test RLS using Owner, Manager, Cashier, unauthenticated, and cross-store users.
5. Test OTP delivery only after custom SMTP is configured.
6. Test device revocation, session expiry, step-up expiry/replay resistance, recovery, audit immutability, encrypted backup, and restore.
7. Run app regression tests to confirm existing inventory, POS, receiving, expenses, reports, and offline workflows are preserved.

## 11. Release gates
Do not merge to `main`, modify production database objects, or distribute a security-updated APK until the owner has reviewed the change plan and the relevant tests pass. This design document does not itself implement or prove any security control.
