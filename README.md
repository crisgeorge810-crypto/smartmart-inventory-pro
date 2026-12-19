# SmartMart Business Suite

Offline-first supermarket and pharmacy business management app.

## Current source features
- Owner, Manager and Cashier accounts with local password hashing
- Product catalogue, categories, brands, variants, SKU and barcode
- POS basket, checkout, receipt printing and sales history
- Separate receiving, stocktaking and product-registration workflows
- Camera barcode scanning where supported, manual scan entry and SmartMart internal product codes
- Suppliers, expenses, reports and CSV exports
- Local browser storage and offline PWA caching
- SmartMart packaging-unit requirements and scan alias design in `SMARTMART_SCAN_PACKAGING_SPEC.md`

## Planned Smart Scan list-import feature
The `SMARTMART_LIST_TO_INVOICE_SPEC.md` document defines two additional workflows:
- Customer shopping list image/text → OCR → reviewed POS draft → normal checkout
- Supplier delivery note image/text → OCR → reviewed receiving draft → verified receipt

**Important:** the list-import/OCR workflow is specified but is not yet implemented in the app. Do not treat this document as evidence that photo recognition is already available. OCR must use a no-paid-API approach, disclose any initial language-data download, and preserve a manual text-entry fallback.

## Deployment and data limitations
This source is an offline-first PWA with a Capacitor Android packaging path. Store data is currently local to the device/browser profile. Multi-device cloud sync, production accounting validation, certified fiscal receipt integration, and a fully tested signed APK must be completed and tested before commercial deployment. Back up store data regularly. Camera access in browser builds requires HTTPS or localhost.

## Android build
The repository contains GitHub Actions workflows for Android packaging. A green workflow means the build job completed; it does not by itself prove successful installation or correct operation on every device. Test the resulting APK on the target Android devices before distribution.

## Security
Use device lock and sign out when appropriate. Local browser storage is not a substitute for a production cloud security architecture or independent security audit.
