# SmartMart Security Audit Findings

Inspection date: 2026-12-07
Target branch: `security-hardening`
Supabase project status at inspection: `ACTIVE_HEALTHY`

## Scope and safety

- Read-only inspection only; no database schema, data, Auth settings, storage objects, or production configuration were changed.
- The existing Hotel Manager Pro tables and policies were not modified.
- All application source changes remain isolated to the GitHub `security-hardening` branch.
- The current application data key remains `smartmart_inventory_pro_v1`.

## Existing application findings

The current application is a plain JavaScript offline-first PWA. It stores the store's users, products, suppliers, sales, expenses, receipts, stock counts, receiving records, audit entries, and settings in browser localStorage.

- The first Owner account and staff accounts are local browser records.
- Passwords are salted and PBKDF2-SHA-256 hashed in the browser.
- Login and role checks execute in client-side JavaScript.
- The current browser session is represented by an in-memory `user` variable; it is not a Supabase Auth session.
- Navigation and several write operations are not consistently guarded by role checks.
- Local records and local audit history can be changed by anyone able to alter browser storage or client code.
- There is no cloud business-data synchronization or server-side inventory authorization in the current application.

## Existing SmartMart database objects

The inspected public schema currently contains two SmartMart-specific tables:

### `public.smartmart_devices`

- RLS is enabled.
- SELECT and INSERT policies require `user_id = auth.uid()`.
- UPDATE policy requires both the existing and resulting row to belong to `auth.uid()`.
- No SmartMart-specific database triggers were found.

### `public.smartmart_backups`

- RLS is enabled.
- SELECT, INSERT, and DELETE policies are scoped to `user_id = auth.uid()`.
- The table enforces `encrypted = true`.
- A composite foreign key ties the backup's device and user together.
- No SmartMart-specific database triggers were found.

### Storage

- The `smartmart-backups` bucket exists and is private.
- SELECT, INSERT, UPDATE, and DELETE object policies scope access to the authenticated user's UUID folder in the bucket.
- These policies are a useful foundation, but actual encrypted upload/download/restore has not yet been implemented or tested in the app.

## Important gaps before a secure release

1. There are no SmartMart store, membership, staff-role, permission, product, sale, receiving, expense, stock-count, or server-side audit tables yet.
2. Existing inventory and staff data remain browser-local. Supabase Auth alone would authenticate a person but would not make local records server-protected or safely shared across devices.
3. The existing local Owner/Manager/Cashier roles cannot be trusted for authorization. Roles and sensitive permissions must be represented and enforced server-side through carefully designed RLS policies and trusted operations.
4. Email OTP delivery must be tested. Custom SMTP was reported as not configured; do not promise reliable production OTP delivery until a verified sender/domain is configured and tested.
5. Backup metadata and a private bucket exist, but encryption, automatic backup, integrity checks, restore, and device replacement recovery are not implemented or verified.
6. The app currently offers CSV exports, not a genuine XLSX workbook.

## Existing project warning — leave untouched

The Supabase Security Advisor reported a warning for the existing Hotel Manager Pro function `public.is_hotel_member(uuid)`, which is callable by anon and authenticated roles as a SECURITY DEFINER function. It also reported the existing `btree_gist` extension in the public schema.

These are pre-existing shared-project findings. They are outside SmartMart scope and must not be changed as part of this work without a separate review and explicit approval. Do not change Hotel Manager Pro tables, functions, policies, or extension configuration.

## Recommended implementation order

1. Keep the current local-first app and its existing storage key intact.
2. Add Supabase Auth registration, email verification/OTP, login, session restoration, sign-out, and protected app entry.
3. Design SmartMart-only store and membership tables before moving business records to the cloud. Preserve the local data and provide a tested migration/import path.
4. Enforce Owner, Manager, and Cashier permissions at the database/server boundary, including the agreed Manager stock-receiving and expense permissions with separate Owner-controlled switches.
5. Add trusted-device checks, step-up verification for sensitive actions, recovery, immutable/append-only server audit events, encrypted backup, and restore.
6. Test offline behavior, reconnect/sync conflict handling, multi-user isolation, recovery, and Android/browser behavior before release.

## Release blockers

- Production email OTP requires a verified email sender and delivery test.
- The database schema for SmartMart stores and business records requires review before any production migration.
- Existing local data needs a safe export/import and reconciliation plan before cloud migration.
- No security feature should be described as complete until tested end to end.
