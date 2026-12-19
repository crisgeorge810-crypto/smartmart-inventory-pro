# SmartMart Business Suite — Smart Scan: List to Invoice & Receiving

> **Implementation status (19 Dec 2026):** First-stage image/text import is now wired into POS and Receiving on the `smartmart-completion-work` branch. It uses Tesseract.js English OCR for images, with a manual paste/type fallback. This is not yet the full acceptance-tested implementation described below. PDF OCR, persistent draft records, confidence scoring, attachment retention, Android runtime verification, and full offline OCR verification remain outstanding.

## Goal
Allow staff to turn a handwritten or printed customer shopping list or supplier delivery note into a reviewable SmartMart transaction. This feature complements the existing barcode scanner; it does not replace normal product search, manual selection, voice entry, or barcode scanning.

## Two independent workflows

### A. Customer shopping list → draft sale
1. Cashier opens POS and chooses **Import shopping list**.
2. Capture a photo with the device camera or select an image. PDF OCR is not included; pasted or typed text is the fallback for PDF content.
3. English OCR extracts candidate lines and quantities. The selected image is previewed during the current session; the source image is not stored as a persistent draft attachment.
4. Parse each line into product description, requested quantity, and any written unit/size.
5. Match against the existing catalogue using normalized product names, brand/name text, SKU/SmartMart code, or manufacturer barcode. Exact product-name matches may be preselected for review; other matches require manual selection from the catalogue.
6. Show each line with the source text, catalogue product selector, requested quantity/unit, and a basic exact-name/needs-confirmation status. Confidence scoring and inline available-stock display are not yet implemented.
7. Cashier must resolve every unmatched or ambiguous line, confirm unit/packaging conversion, and correct quantities before adding lines to the POS basket.
8. Use the current POS pricing, discount, payment, receipt, and permission rules.
9. Deduct stock and create Sales History/Reports records only when the existing checkout succeeds.

### B. Supplier list → draft receiving
1. Staff opens Receiving and chooses **Import delivery list**.
2. Capture/select a supplier invoice or delivery-note image, or paste/type its text. PDF OCR is not included.
3. OCR and parse item descriptions, quantities, and supported units. OCR does not extract unit costs; existing receiving cost fields remain editable after adding the draft lines.
4. Match each line to the existing catalogue. Do not automatically create products or assume carton sizes.
5. Review delivered quantities against the supplier document; staff can edit, remove, or add lines and select supplier.
6. Convert configured packaging units to base stock units using the product's saved conversion. If conversion is missing or unclear, require the user to configure/confirm it.
7. Save as a draft until the physical delivery is checked.
8. Increase stock and create the receiving record only after an authorised user confirms the verified delivery.

## OCR and capture requirements
- Provide camera capture and gallery/file selection on Android and supported browsers.
- Current implementation supports image files only; PDF text must be pasted/typed.
- OCR must be usable without a paid API or account key. Prefer an open-source, locally executed OCR engine and package/cache its language data where practical.
- The English language model is downloaded on first OCR use and cached by Tesseract.js. The image is processed locally; the image itself is not uploaded by this feature.
- Keep a text-entry/paste fallback for poor lighting, handwriting, unsupported formats, or OCR failure.
- Do not claim handwriting accuracy. Show extracted text and require human review.
- Never treat OCR output as trusted commands or transaction approval.

## Matching and safety rules
- Match only to existing products by default. A missing item is marked **Not found**; product creation is a separate authorised action.
- Exact unique SKU/barcode/SmartMart code match may be suggested automatically. Fuzzy name matches must be visibly labelled as suggestions and confirmed by staff.
- If multiple products match, require selection. Do not silently choose by first result.
- Check stock availability for sales; block checkout if requested quantity exceeds available stock unless an authorised stock/credit workflow explicitly permits it.
- Never infer carton, pack, bottle, sachet, tablet, or piece conversions. Use configured packaging or require explicit confirmation.
- Draft creation, OCR, matching, editing, and cancellation must not change stock, sales totals, customer balances, or supplier balances.
- Completed sales and confirmed receiving must use the existing transaction functions so reports, receipts, audit history, and stock remain consistent.
- Respect Manager/Cashier permissions and audit sensitive actions.
- Preserve offline-first operation for catalogue matching and manual text entry. OCR engine and language data should be locally cached for offline use after first setup.

## Data model and lifecycle
- Current implementation keeps the reviewed POS basket and receiving list in memory only; it does not yet persist draft IDs, draft status, or source-file metadata. Closing the dialog discards the unsubmitted review. Persistent draft lifecycle and attachment handling remain outstanding.
- Keep customer list drafts separate from supplier receiving drafts.
- Draft metadata: id, createdAt, createdBy, sourceType, sourceFileName, extractedText, status, and reviewed line items.
- Each line: sourceText, productId (nullable until matched), suggestedProductId, quantity, transactionUnit, baseUnitQuantity, conversionSnapshot, unitPrice or unitCost when applicable, matchStatus, and review status.
- Draft statuses: draft, reviewed, completed, cancelled.
- Completed transactions reference the source draft ID for traceability.
- Do not overwrite or delete the original image/document as part of transaction processing. Avoid retaining sensitive customer documents longer than necessary; allow authorised deletion of the draft attachment after completion.

## Acceptance tests
1. Photograph a typed customer list with several known products; extracted lines are editable and can be matched to catalogue products.
2. Photograph a handwritten list; uncertain text is flagged for manual correction rather than guessed.
3. A misspelled/ambiguous product name produces candidate matches and requires cashier confirmation.
4. A product not in the catalogue is flagged and is not silently added.
5. Customer draft creation and cancellation do not alter stock or Sales History.
6. Completed POS checkout reduces stock exactly once and creates one sale/receipt.
7. Repeated checkout taps cannot create duplicate sales or double-deduct stock.
8. Supplier delivery draft does not increase stock.
9. Receiving 2 configured cartons of 72 base units creates 144 base units only after verified receipt confirmation.
10. Unknown packaging conversion blocks confirmation until clarified.
11. Edit/remove/add lines before completion; saved transaction matches the final reviewed list.
12. Verify manual text entry works offline; verify OCR works offline after its engine and language assets are cached.
13. Verify role permissions and audit events for completion, cancellation, and product creation.
14. Verify existing products, stock, sales, receiving, counts, and audit records remain unchanged by the upgrade.

## Remaining delivery sequence
1. Add persistent draft IDs, saved/reopen/cancel states, and source-document retention/deletion controls.
2. Add richer match suggestions, confidence indicators, available-stock display, and line-level remove/add controls.
3. Add PDF text extraction if a suitable local implementation can be packaged safely.
4. Verify the OCR engine and language model work offline after first download on the target Android device.
5. Run the full acceptance suite on Android and browser, including stock invariance, duplicate-submit, and role checks.
