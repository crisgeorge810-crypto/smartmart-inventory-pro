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
