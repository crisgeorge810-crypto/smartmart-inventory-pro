# SmartMart email OTP integration — staged foundation

## Files added
- `supabase-config.js`: project URL and browser-safe publishable key only.
- `supabase-auth.js`: Supabase JS email OTP, OTP verification, session restoration, verified-user lookup, sign-out, and auth-state listener.

## Confirmed store owner
- Intended Owner email: `godfavourbusiness@proton.me`.
- This is the designated address for the initial Owner identity and security notifications. It is not yet provisioned as a Supabase Auth user, and no OTP has been sent.

## Security notes
- The publishable key is intended for client applications. It is not a service-role key.
- Never place a Supabase service-role/secret key in browser JavaScript, GitHub Pages, or an APK.
- Email OTP uses Supabase Auth. Successful OTP verification establishes an Auth session, but it does not by itself authorize a person to access SmartMart store data.
- SmartMart store membership and role checks must be performed by trusted server-side operations and database RLS.
- Do not remove the existing local storage key `smartmart_inventory_pro_v1` or migrate/delete local records as part of the authentication rollout.

## Not yet enabled
The helper is intentionally not connected to the current login screen yet. The current app still authenticates against local browser records. Wiring an OTP screen before defining which email owns the existing store could lock the owner out or let an unrelated verified email pass the first gate.

## Required before UI activation
1. Configure a verified SMTP sender and test delivery to `godfavourbusiness@proton.me` (do not send any password or OTP to the developer/chat).
2. Configure a verified SMTP sender and a six-digit OTP email template in Supabase Auth.
3. Implement and test a trusted server-side store bootstrap/claim flow that binds the verified Auth user to the existing SmartMart store.
4. Implement staff invitations and role mapping, including Owner, Manager and Cashier.
5. Add a deliberate migration/transition path preserving all existing local records.
6. Test on the GitHub Pages site and Android wrapper, including sign-out, expired sessions, offline use, and recovery.

## Supabase JavaScript API used
- `auth.signInWithOtp({ email, options: { shouldCreateUser: true } })`
- `auth.verifyOtp({ email, token, type: 'email' })`
- `auth.getSession()`, `auth.getUser()`, `auth.signOut()`, and `auth.onAuthStateChange()`

See the official Supabase passwordless email documentation:
https://supabase.com/docs/guides/auth/auth-email-passwordless
