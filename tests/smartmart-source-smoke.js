const fs = require('node:fs');
const assert = require('node:assert/strict');
const app = fs.readFileSync('app.js', 'utf8');
const html = fs.readFileSync('index.html', 'utf8');
const workflow = fs.readFileSync('.github/workflows/business-suite-android.yml', 'utf8');
const pkg = JSON.parse(fs.readFileSync('package.json', 'utf8'));
const scanner = fs.readFileSync('scanner-entry.js', 'utf8');
assert.ok(scanner.includes('BarcodeScanner.requestPermissions()'), 'Native scanner must request camera permission before scanning');
assert.ok(scanner.includes("permission?.camera !== 'granted'"), 'Native scanner must stop when camera permission is denied');
assert.ok(scanner.includes('installGoogleBarcodeScannerModule()'), 'Native scanner must install the ML Kit scanner module when needed');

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

const entriesMarker = app.indexOf('const entries=') + 'const entries='.length;
const entriesStart = app.indexOf('[', entriesMarker);
let depth = 0, inString = false, escaped = false, entriesEnd = -1;
for (let i = entriesStart; i < app.length; i++) {
  const ch = app[i];
  if (inString) {
    if (escaped) escaped = false;
    else if (ch === '\\') escaped = true;
    else if (ch === '"') inString = false;
    continue;
  }
  if (ch === '"') inString = true;
  else if (ch === '[') depth++;
  else if (ch === ']' && --depth === 0) { entriesEnd = i + 1; break; }
}
assert.ok(entriesEnd > entriesStart, 'Could not read the catalogue seed');
const seedEntries = JSON.parse(app.slice(entriesStart, entriesEnd));
const uniqueSeed = new Map(seedEntries.map(x => [(x.category + '|' + x.name).toLowerCase(), x]));
const has = (name, category) => uniqueSeed.has((category + '|' + name).toLowerCase());
assert.ok(uniqueSeed.size >= 700, 'The full catalogue seed is unexpectedly small');
for (const [name, category] of [
  ['Riggs', 'Body Spray'], ['My Dear Body', 'Body Spray'], ['Nivea', 'Body Spray'],
  ['Enchantur All Day', 'Body Spray'], ['Nivea Roll-on', 'Deodorant'], ['Rollon', 'Deodorant'],
  ['Sitil Black', 'Shoe Polish'], ['Kids and More', 'Lotion & Skin Care'],
  ['Pure Skin', 'Lotion & Skin Care'], ["Dr Tearl's Lotion", 'Lotion & Skin Care'],
  ['Sanitot Soap', 'Bathing & Medicated Soap'], ['Crusader Soap', 'Bathing & Medicated Soap'],
  ['Fair Child Soap', 'Bathing & Medicated Soap'], ['Minimi Biscuits', 'Biscuits & Snacks'],
  ['Ovaltine', 'Breakfast & Beverages'], ['Checkers Plain Custard', 'Breakfast & Cereals'],
  ['Belleful', 'Noodles'],
  ['Milk Power Big', 'Milk & Dairy'], ['Milk Power Small', 'Milk & Dairy'],
  ['Golden Tiger', 'Alcoholic Drinks'], ['Calahari', 'Alcoholic Drinks'],
  ['King Kestrel Rum', 'Alcoholic Drinks'], ['King Kestrel Whiskey', 'Alcoholic Drinks'],
  ['King Kestrel Cream', 'Alcoholic Drinks'], ['Gbrfun', 'Alcoholic Drinks']
]) assert.ok(has(name, category), 'Missing catalogue item/category: ' + name + ' / ' + category);
assert.ok([...uniqueSeed.values()].some(x => x.category === 'Milk & Dairy' && x.name.startsWith('Hollandia Evaporated Milk')), 'Hollandia Evaporated Milk size variants are missing');
assert.equal([...uniqueSeed.values()].filter(x => x.category === 'Deodorant').length, 2, 'Only roll-ons belong in Deodorants');
for (const wrong of ['Kidz More', 'Purs Skin', "Dr Teal's", 'Sanit ol', 'Crusade Fail Child', 'Sitial Black', 'Calabarry', 'Kingkesterl Rum', 'Kingkesterl Whiskey', 'King Kesitel Cream', 'Rexoana', 'Doobai', 'Temptation', 'Tony Montana', 'Enchantur']) {
  assert.ok(![...uniqueSeed.values()].some(x => x.name === wrong), 'Incorrect spelling/category remains: ' + wrong);
}

function extractFunction(name, nextName) {
  const start = app.indexOf('function ' + name + '(');
  const end = app.indexOf('\nfunction ' + nextName + '(', start);
  assert.ok(start >= 0 && end > start, 'Could not extract ' + name);
  return app.slice(start, end).trim();
}

const products = [
  { id: 'soap', name: 'Sanitot Soap', code: 'SM-SOAP', barcode: '', brand: '', cartonSize: 72, packSize: 12, baseUnit: 'bar', qty: 200, price: 50 },
  { id: 'milk', name: 'Peak Milk Tin 400g', code: 'SM-MILK', barcode: '', brand: '', cartonSize: 24, packSize: 6, baseUnit: 'tin', qty: 100, price: 1000 },
  { id: 'sachet', name: 'Milk Powder Sachet', code: 'SM-SACHET', barcode: '', brand: '', cartonSize: 0, packSize: 0, baseUnit: 'sachet', qty: 50, price: 100 }
];
const data = { products };
const findCandidates = new Function('data', 'return (' + extractFunction('smartScanCandidates', 'parseSmartScanLines') + ')')(data);
const parseLines = new Function('smartScanCandidates', 'return (' + extractFunction('parseSmartScanLines', 'smartScanBaseQuantity') + ')')(findCandidates);
const toBase = new Function('return (' + extractFunction('smartScanBaseQuantity', 'openSmartScan') + ')')();

const carton = parseLines('2 cartons of Sanitot Soap')[0];
const pack = parseLines('3 packs of Peak Milk Tin 400g')[0];
const baseUnit = parseLines('2 Peak Milk Tin 400g')[0];
const reverse = parseLines('Peak Milk Tin 400g x 4')[0];
const reverseCarton = parseLines('Sanitot Soap x 2 cartons')[0];
const sachets = parseLines('2 sachets of Milk Powder Sachet')[0];
assert.equal(carton.name, 'Sanitot Soap');
assert.equal(toBase(carton, products[0]), 144, '2 configured cartons must convert to 144 base units');
assert.equal(toBase(pack, products[1]), 18, '3 configured packs must convert to 18 base units');
assert.equal(toBase(baseUnit, products[1]), 2, 'Unspecified quantity must use the product base unit');
assert.equal(toBase(reverse, products[1]), 4, 'Product x quantity syntax must parse');
assert.equal(toBase(reverseCarton, products[0]), 144, 'Product x quantity plus carton unit must convert');
assert.equal(toBase(sachets, products[2]), 2, 'Sachets must match a sachet base unit');
assert.equal(toBase({ qty: 2, unit: 'cartons' }, { ...products[0], cartonSize: 0 }), 0, 'Unknown carton size must block conversion');

function runCheckout(method, customerId, amount, role = 'Manager') {
  const alerts = [];
  const data = {
    products: [{ id: 'p1', qty: 5, cost: 40, price: 100 }],
    customers: customerId ? [{ id: 'c1', name: 'Customer A', balance: 25, ledger: [] }] : [],
    sales: [],
    receipts: []
  };
  const basket = [{ id: 'p1', name: 'Product A', qty: 1, price: 100 }];
  const selectors = {
    '[name=discount]': { value: '0' },
    '[name=payment]': { value: method },
    '[name=customerId]': { value: customerId || '' },
    '[name=amountPaid]': { value: String(amount ?? 0) }
  };
  const checkout = new Function('basket', 'data', 'user', 'money', 'alert', 'save', 'log', 'printReceipt', 'render', 'crypto', 'selectors',
    'const $ = selector => selectors[selector] || null; const can = (...roles) => roles.includes(user.role); return (' + extractFunction('checkout', 'printReceipt') + ')')(
      basket, data, { name: 'Test Staff', role }, String, message => alerts.push(message),
      () => {}, () => {}, () => {}, () => {}, { randomUUID: () => 'test-id' }, selectors
    );
  checkout();
  return { alerts, stock: data.products[0].qty, sales: data.sales, customerBalance: data.customers[0]?.balance };
}

const creditSale = runCheckout('Credit', 'c1', 0);
assert.equal(creditSale.stock, 4);
assert.equal(creditSale.customerBalance, 125);
assert.equal(creditSale.sales[0].balance, 100);
const cashierCredit = runCheckout('Credit', 'c1', 0, 'Cashier');
assert.equal(cashierCredit.stock, 5, 'Cashiers must not authorize customer credit');
assert.equal(cashierCredit.sales.length, 0);
const noAccount = runCheckout('Credit', '', 0);
assert.equal(noAccount.stock, 5, 'Credit without a customer must not deduct stock');
assert.equal(noAccount.sales.length, 0);
const splitSale = runCheckout('Split', 'c1', 40);
assert.equal(splitSale.sales[0].paidNow, 40);
assert.equal(splitSale.sales[0].balance, 60);
assert.equal(splitSale.customerBalance, 85);
const overpayment = runCheckout('Split', 'c1', 120);
assert.equal(overpayment.stock, 5, 'Overpayment must be blocked before stock deduction');
assert.equal(overpayment.sales.length, 0);

console.log('SmartMart source, Smart Scan, and customer credit tests passed.');
