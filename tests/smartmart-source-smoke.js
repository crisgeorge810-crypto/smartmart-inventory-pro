const fs = require('node:fs');
const assert = require('node:assert/strict');
const app = fs.readFileSync('app.js', 'utf8');
const html = fs.readFileSync('index.html', 'utf8');
const workflow = fs.readFileSync('.github/workflows/business-suite-android.yml', 'utf8');
const pkg = JSON.parse(fs.readFileSync('package.json', 'utf8'));
for (const marker of [
  'function openSmartScan(kind)',
  'function parseSmartScanLines(raw)',
  'function smartScanBaseQuantity(line,product)',
  'function pageAllowed(p)',
  'data.excludedCatalogueKeys',
  'p.catalogueOnly=false',
  'if(sale){for(const x of proposed)',
  'customer.balance=Number(customer.balance||0)+balance',
  'data.customerPayments.unshift(payment)',
  'function customers()',
  'Pharmacy & Medicines'
]) assert.ok(app.includes(marker), 'Missing expected app feature: ' + marker);
assert.ok(html.includes('assets/tesseract.min.js'), 'OCR engine is not loaded by the app shell');
assert.ok(pkg.dependencies['tesseract.js'] === '6.0.1', 'OCR dependency must remain pinned');
assert.ok(workflow.includes('tesseract-worker.min.js'), 'Android build must package the OCR worker');
assert.ok(workflow.includes('tesseract-core'), 'Android build must package the OCR core');
assert.ok(workflow.includes('com.smartmart.businesssuite'), 'Android package identity is missing');

function extractFunction(name, nextName) {
  const start = app.indexOf('function ' + name + '(');
  const end = app.indexOf('\\nfunction ' + nextName + '(', start);
  assert.ok(start >= 0 && end > start, 'Could not extract ' + name);
  return app.slice(start, end).trim();
}
const products = [
  { id: 'soap', name: 'Sanitot Soap', code: 'SM-SOAP', barcode: '', brand: '', cartonSize: 72, packSize: 12, baseUnit: 'bar', qty: 200, price: 50 },
  { id: 'milk', name: 'Peak Milk Tin 400g', code: 'SM-MILK', barcode: '', brand: '', cartonSize: 24, packSize: 6, baseUnit: 'tin', qty: 100, price: 1000 }
];
const data = { products };
const findCandidates = new Function('data', 'return (' + extractFunction('smartScanCandidates', 'parseSmartScanLines') + ')')(data);
const parseLines = new Function('smartScanCandidates', 'return (' + extractFunction('parseSmartScanLines', 'smartScanBaseQuantity') + ')')(findCandidates);
const toBase = new Function('return (' + extractFunction('smartScanBaseQuantity', 'openSmartScan') + ')')();
const carton = parseLines('2 cartons of Sanitot Soap')[0];
const pack = parseLines('3 packs of Peak Milk Tin 400g')[0];
const baseUnit = parseLines('2 Peak Milk Tin 400g')[0];
const reverse = parseLines('Peak Milk Tin 400g x 4')[0];
assert.equal(carton.name, 'Sanitot Soap');
assert.equal(toBase(carton, products[0]), 144, '2 configured cartons must convert to 144 base units');
assert.equal(toBase(pack, products[1]), 18, '3 configured packs must convert to 18 base units');
assert.equal(toBase(baseUnit, products[1]), 2, 'Unspecified quantity must use the product base unit');
assert.equal(toBase(reverse, products[1]), 4, 'Product x quantity syntax must parse');
assert.equal(toBase({ qty: 2, unit: 'cartons' }, { ...products[0], cartonSize: 0 }), 0, 'Unknown carton size must block conversion');
console.log('SmartMart source and Smart Scan quantity tests passed.');
