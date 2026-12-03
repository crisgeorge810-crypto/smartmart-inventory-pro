# SmartMart Inventory Pro

Offline-first supermarket management PWA source package.

## Included in this release
- First-run Owner account with PBKDF2 password hash; Manager and Cashier accounts
- Product catalogue, categories, brands, variants, SKU and barcode
- Separate POS, receiving, stocktaking and product-registration scanner screens
- Camera barcode scanning where the browser supports `BarcodeDetector`; manual barcode/SKU entry fallback
- POS basket, quantity aggregation, discounts, payment methods, checkout, receipt printing
- Receiving with supplier and unit cost; stock increases only after confirmation
- Stock count with variance review and approval before applying adjustments
- Supplier records, expenses, sales history and summary reports
- CSV exports for products, sales, stock and expenses
- Local browser storage and offline PWA caching

## Important deployment notes
This app stores data on the device/browser. It does not yet provide multi-device cloud sync, a verified production-grade accounting system, a certified fiscal receipt integration, or tested Play Store APK. Back up data regularly using Settings > Export backup. Camera access requires HTTPS (or localhost). Camera barcode support depends on the Android browser/device; a USB/Bluetooth keyboard-wedge scanner can type into the barcode field.

## Run as website
Publish the folder to GitHub Pages (Settings > Pages > Deploy from branch, `main`, `/root`). Use HTTPS.

## Android wrapper
On a computer with Node.js and Android Studio:
1. `npm install`
2. `npx cap add android`
3. `npx cap sync android`
4. `npx cap open android`
Build a signed APK in Android Studio. A phone-only GitHub Actions workflow can be added after the source is uploaded; APK signing and device testing are still required.

## Data and security
Passwords are salted and PBKDF2-hashed using Web Crypto. Store records remain local to this browser profile. Anyone with device access may access the store while signed in; use device lock and sign out. This is a practical small-store starter release, not a substitute for a security audit or tested commercial POS deployment.
