# SmartMart Security Audit and Implementation Status

Updated: 2026-12-07
Target branch: `security-hardening`
Supabase project status: `ACTIVE_HEALTHY`

## Scope and preservation

- The SmartMart-only core database migration has now been applied to the existing Supabase project after owner approval.
- No Hotel Manager Pro tables, functions, policies, storage buckets, or extensions were changed.
- Existing localStorage key `smartmart_inventory_pro_v1` remains unchanged.
- No existing local inventory records were migrated, deleted, or overwritten.
- Application source changes remain isolated to the GitHub `security-hardening` branch.
- No service-role key has been placed in client code or the repository.

## Database work completed

The migration added 16 new SmartMart-specific public tables, bringing the total to 18 SmartMart tables when the two pre-existing device/backup tables are included:

- `smartmart_stores`
- `smartmart_memberships`
- `smartmart_member_permissions`
- `smartmart_products`
- `smartmart_product_prices`
- `smartmart_suppliers`
- `smartmart_sales`
- `smartmart_sale_items`
- `smartmart_receivings`
- `smartmart_receiving_items`
- `smartmart_expenses`
- `smartmart_stock_movements`
- `smartmart_stocktakes`
- `smartmart_stocktake_items`
- `smartmart_audit_logs`
- `smartmart_recovery_codes`

The migration also added private authorization helper functions and a private store-creation function. The store-creation function was moved out of the exposed public schema after the first security-advisor check.

### Verification

- Supabase confirmed the migration succeeded.
- Database verification confirmed RLS is enabled on all 18 SmartMart public tables.
- Database verification found 28 SmartMart RLS policies.
- Security Advisor no longer reports a public SmartMart SECURITY DEFINER function.
- The remaining reported SECURITY DEFINER warning and the `btree_gist` extension warning concern pre-existing Hotel Manager Pro/shared-project objects. They were intentionally left untouched.

### Important implementation limits

The database foundation is not yet a complete working cloud application:

- No real Owner/Manager/Cashier RLS test accounts have yet been used to test cross-store isolation.
- Store creation and sensitive workflows still need a trusted backend path; the private helper is not exposed as a public client RPC.
- Direct client writes for membership/permission changes, product pricing, sales/receivings transaction flows, stock movements, audit writes, and recovery codes are intentionally withheld until safe server-side transaction/step-up functions are implemented.
- Data API exposure settings for the new tables have not yet been enabled or verified. RLS and SQL table creation alone do not prove that the app can access tables over the REST API.
- OTP delivery remains dependent on verified custom SMTP configuration and end-to-end testing.

## Existing application findings

The current application is a plain JavaScript offline-first PWA. It stores users, products, suppliers, sales, expenses, receipts, stock counts, receiving records, audit entries, and settings in browser localStorage.

- The first Owner account and staff accounts are local browser records.
- Passwords are salted and PBKDF2-SHA-256 hashed in the browser.
- Login and role checks execute in client-side JavaScript.
- The current browser session is represented by an in-memory `user` variable; it is not a Supabase Auth session.
- Navigation and several write operations are not consistently guarded by role checks.
- Local records and local audit history can be changed by anyone able to alter browser storage or client code.
- There is no cloud business-data synchronization in the current application.
- The app source has not yet been connected to the newly created SmartMart cloud tables.
- The current app offers CSV exports, not a genuine XLSX workbook.

## Existing SmartMart backup foundation

- The private `smartmart-backups` bucket exists.
- Existing `smartmart_devices` and `smartmart_backups` tables retain their prior RLS and user-scoped policies.
- Actual encrypted upload/download/restore, integrity checks, automatic backup, and replacement-device recovery have not yet been implemented or tested in the app.

## Existing project warning — leave untouched

Supabase Security Advisor still reports a warning for the existing Hotel Manager Pro function `public.is_hotel_member(uuid)`, callable by anon and authenticated roles as a SECURITY DEFINER function. It also reports the existing `btree_gist` extension in the public schema.

These are pre-existing shared-project findings. They are outside SmartMart scope and must not be changed as part of this work without a separate review and explicit approval. Do not change Hotel Manager Pro tables, functions, policies, or extension configuration.

## Next implementation order

1. Inspect the full current app source and preserve all working screens and the local data key.
2. Add Supabase Auth registration, verified email/OTP, login, session restoration, sign-out, and protected app entry without deleting the local-first mode.
3. Add trusted server-side store creation and membership invitation/role management.
4. Add atomic, permission-checked backend operations for POS checkout, receiving stock, expenses, product price changes, stocktake adjustments, and audit events.
5. Test RLS with Owner, Manager, Cashier, unauthenticated, and cross-store test users.
6. Configure and test production email sender/OTP.
7. Implement safe local-data import, offline sync, conflict handling, encrypted backup, restore, and Android/browser regression testing.

## Release blockers

- Production email OTP requires a verified sender and delivery test.
- Role and cross-store RLS behavior needs real test-account validation.
- The app still uses local browser authentication and local business data; the new cloud schema is not connected to it yet.
- Safe local-data migration/import and offline synchronization are not implemented.
- Backup encryption and restore are not end-to-end tested.
- Do not merge to `main` or distribute a security-updated APK until these gates pass.
