# SmartMart Business Suite

Offline-first supermarket and pharmacy business management app.

## Current source features
- Owner, Manager and Cashier accounts with local password hashing
- Product catalogue with 710 unique seeded name/category entries across 35 categories, including separate Body Spray and Deodorant groups; categories, brands, variants, SKU and barcode
- POS basket, checkout, receipt printing, sales history, customer credit balances and repayment records
- Separate receiving, stocktaking and product-registration workflows
- Camera barcode scanning where supported, manual scan entry and SmartMart internal product codes
- Suppliers, expenses, reports and CSV exports
- Supermarket and pharmacy product categories
- Local browser storage and offline PWA caching
- SmartMart packaging-unit requirements and scan alias design in `SMARTMART_SCAN_PACKAGING_SPEC.md`

## Smart Scan list-import feature
- Customer shopping list photo or pasted text → on-device English OCR (image only) → editable product/quantity review → POS basket → normal checkout.
- Supplier delivery-note photo or pasted text → OCR → editable product/quantity review → receiving draft → verified receipt.
- OCR uses Tesseract.js locally; the English language model is downloaded on first use and cached by the OCR engine. The photo is processed on-device. Handwriting may be misread, so every line must be checked. PDF OCR is not included; paste/type the text from a PDF instead.
- Importing, matching, editing, and cancelling drafts do not change stock. Stock changes only through normal POS checkout or confirmed receiving.

## Deployment and data limitations
This source is an offline-first PWA with a Capacitor Android packaging path. Store data is currently local to the device/browser profile. Multi-device cloud sync, production accounting validation, certified fiscal receipt integration, and a fully tested signed APK must be completed and tested before commercial deployment. Back up store data regularly. Camera access in browser builds requires HTTPS or localhost.

## Android build
The repository contains GitHub Actions workflows for Android packaging. A green workflow means the build job completed; it does not by itself prove successful installation or correct operation on every device. Test the resulting APK on the target Android devices before distribution.

## Security
Use device lock and sign out when appropriate. Local browser storage is not a substitute for a production cloud security architecture or independent security audit.


## Production items still requiring completion
- Current sign-in and role restrictions are local-device controls. They are not a substitute for server-enforced role policies, device registration, or email OTP.
- The current database is local-first. Supabase cloud backup, multi-device synchronization, conflict handling, and restore verification are not active in this branch.
- Password reset/change by email and OTP approval for sensitive actions still require a healthy Supabase project, verified SMTP, and deployed database policies/functions.
- Pharmacy categories are available, but medicine batch/lot tracking, expiry alerts, prescription controls, and pharmacy-specific reports are not yet implemented.
- Customer credit balances and repayments are recorded locally; Owner/Manager approval is required for unpaid balances, but these records do not yet synchronize across devices.
- OCR is English image OCR only. Handwritten text can be inaccurate and must be reviewed. PDF OCR is not included.
