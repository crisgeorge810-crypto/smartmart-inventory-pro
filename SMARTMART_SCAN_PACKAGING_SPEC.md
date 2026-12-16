# SmartMart Business Suite — Scan-first catalogue and packaging requirements

## Product principle
Most products in the working SmartMart catalogue do not have manufacturer barcodes. A manufacturer barcode is optional, never a requirement for registration, receiving, stocktaking, POS, returns, or other inventory functions.

Every product must have a unique SmartMart-generated internal identifier. The app must support printing a QR/barcode label for that identifier. A product may also have multiple external scan aliases (for example, carton barcode, inner-pack barcode, and single-item barcode), all linked to the same product and packaging unit.

## One product record, multiple packaging units
Keep one canonical product record and define configurable packaging units for it:
- Base stock/sale unit (examples: bar, tablet, bottle, sachet, piece, strip).
- Optional pack, dozen, box, and carton units.
- Each larger unit has a user-entered conversion to the base unit. Never assume all cartons contain the same quantity.
- Example only: 1 carton = 72 bars. Receiving 2 cartons adds 144 base units. Selling 5 bars deducts 5. Remaining stock is always stored/calculated consistently in base units.
- Support receiving and selling by any configured unit, with clear quantity and price per selected unit.
- Keep cost and selling price handling explicit for each unit; derive unit price only when the user chooses that behavior.

## Scanner behavior
All scanner workflows must resolve manufacturer barcodes, SmartMart internal codes, and registered packaging aliases to the same product:
1. Product registration: optional manufacturer scan; generate SmartMart ID when absent; allow additional carton/pack/item scan aliases.
2. Receiving: scan or select product, choose packaging unit, enter quantity, preview base-unit equivalent, then confirm.
3. POS: scan or select product, choose sale unit, show available stock in understandable units, validate availability, then checkout.
4. Stocktaking: scan/select product and count in chosen unit; convert to base units and show variance before applying.
5. Returns and adjustments: use the same conversion and audit rules.
6. Manual category/product selection must remain available for every workflow so no-barcode products are fully usable.

## Camera and hardware compatibility
- Camera scanning must support QR and common retail barcode formats on Android.
- Do not depend solely on the browser BarcodeDetector API because Android WebView support varies.
- Evaluate a maintained Capacitor-compatible scanner plugin for native Android camera scanning, with a browser fallback.
- USB/Bluetooth keyboard-wedge scanners should work by entering their scanned text into the focused scan field.
- Scanner must not silently create stock changes; require review/confirmation for receiving, stocktake adjustments, and checkout.

## Voice commands
Voice should assist all relevant workflows, not only sales:
- Registration: capture product name/category and packaging details.
- Receiving: examples: "Receive 3 cartons of Sanitot Soap, 72 bars in each carton."
- POS: examples: "Sell 5 bars of Sanitot Soap."
- Stock inquiry: examples: "How many bars of Sanitot Soap are in stock?"
- Stocktake: examples: "Count 2 cartons and 6 bars of Sanitot Soap."
- Parse product names against the catalogue; if no unique match or quantity/unit is unclear, ask the user to choose or confirm. Never guess a product or silently apply a transaction.
- Voice commands prepare a reviewable action; they must not bypass permissions, stock checks, or transaction confirmation.

## Data safety and migration
- Preserve existing product IDs, stock quantities, sales, receiving records, counts, and audit history.
- Existing products without packaging metadata should remain valid and default to one base unit per item until an Owner/Manager configures packaging.
- Do not infer carton quantities from product category or brand.
- Store quantities in a consistent base unit; retain transaction unit and conversion snapshot in each transaction so historical receipts/reports remain correct if packaging is later changed.
- Add packaging metadata without deleting or rewriting existing transaction history.
- Offline-first operation is required; scanner, product lookup, and unit conversion must work without internet once the app is installed.

## Acceptance tests
1. Register a no-barcode product and generate a SmartMart label; scan that label and resolve the exact product.
2. Add carton, pack, and single-item aliases to one product; all resolve to the same product.
3. Configure a sample carton as 72 bars; receive 2 cartons; stock increases by 144 bars.
4. Sell 5 bars; stock decreases to 139 bars.
5. Receive 1 carton and 6 bars by voice; review the parsed quantities and confirm before stock changes.
6. Attempt to sell more than available; block checkout with a clear message.
7. Count mixed cartons and loose units during stocktake; show correct base-unit total and variance.
8. Confirm no-barcode products remain selectable in every scanner workflow.
9. Verify keyboard-wedge scanner input works.
10. Verify scanning and unit conversion work offline.
11. Verify all existing product and transaction records remain intact after upgrade.
