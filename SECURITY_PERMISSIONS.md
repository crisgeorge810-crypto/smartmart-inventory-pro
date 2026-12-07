# SmartMart Role and Sensitive-Action Permission Matrix

This is the approved target policy for server-enforced security. It does not change current app behavior by itself.

## Approved role defaults

| Capability | Owner | Manager | Cashier |
|---|---:|---:|---:|
| View dashboard and product catalogue | Yes | Yes | Yes |
| Register/edit products | Yes | Yes | No |
| Change selling prices or costs | Yes + step-up OTP | No by default; Owner may explicitly delegate with step-up OTP | No |
| Complete POS sales and print receipts | Yes | Yes | Yes |
| View sales history | Yes | Yes | Own shift / permitted store view |
| Receive supplier stock | Yes | **Yes by default; Owner may disable** | No |
| Apply stocktake adjustments | Yes + step-up OTP | Yes + step-up OTP | No |
| View suppliers | Yes | Yes | Read-only if needed for POS |
| Add/edit suppliers | Yes | Yes if delegated | No |
| Record expenses | Yes | **Yes by default; Owner may disable** | No |
| View reports | Yes | Yes | Shift summary only |
| Export ordinary reports | Yes | Yes if delegated | No |
| Create/disable staff accounts | Yes + step-up OTP for permission changes | No by default | No |
| Assign or change roles | Yes + step-up OTP | No | No |
| Restore a backup / overwrite records | Yes + step-up OTP | No | No |
| Manage trusted devices and recovery | Yes + step-up OTP | No | No |
| Change owner email/password/security settings | Yes + re-authentication/step-up OTP | No | No |
| View security audit history | Yes | Limited operational history | No |

## Sensitive operations requiring step-up verification
- Changing product selling prices or cost prices.
- Applying manual stock adjustments or stocktake variances.
- Deleting products, suppliers, sales, expenses, or other business records.
- Creating, disabling, or changing staff permissions.
- Restoring a backup or importing data that overwrites existing records.
- Changing owner email, password, recovery options, trusted devices, or security settings.
- Exporting a full backup containing sensitive business data.

Step-up verification must be checked by a trusted server-side function or database policy. A client-side modal or JavaScript role check is not sufficient.

## Current source-code observations
- The current UI exposes all navigation pages to every signed-in role.
- Product creation and editing have no role check in the current client code.
- POS checkout has no explicit role check in the current client code.
- Receiving stock has no explicit role check in the current client code.
- Expense entry, supplier creation, settings changes, and CSV/full backup export have no explicit role check in the current client code.
- Staff creation is shown to Owner and Manager; there is no separate permission delegation model.
- Applying stocktake changes checks Owner/Manager in the browser only. This can be bypassed by modifying client code or local data.
- There are no delete controls in the current UI for most records, but future delete endpoints must be protected before being added.
- The current local audit log is stored beside business data in localStorage and is not tamper-resistant.

## Implementation rules
1. Treat the Owner as the sole authority for store ownership and role assignment.
2. Manager receiving-stock and expense-recording permissions are enabled by default, but the Owner can disable either permission separately.
3. Keep Manager permissions explicit and configurable by the Owner; do not silently grant Owner-level access.
4. Keep Cashier permissions limited to checkout and the minimum product lookup needed for sales.
5. Enforce every permission on the server/database for online data. UI checks are for usability only.
6. For offline work, record the actor, device, timestamp, and queued operation; do not silently sync a high-risk action that lacks required server verification.
7. Use append-only server audit events for sensitive actions, including denied attempts.
8. Never store OTP values, recovery codes, or access tokens in plaintext in business records or logs.
9. Do not apply this policy to Hotel Manager Pro tables or shared non-SmartMart data.

## Remaining decisions before production
- Whether Cashiers may see only their own shift's sales or all store sales.
- Whether Managers may export ordinary reports by default or only when the Owner enables it.
- Whether the business will use one owner account per store or support multiple owners.
