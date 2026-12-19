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
  'data.products.find(p=>p.id===x.id)'
]) assert.ok(app.includes(marker), 'Missing expected app feature: ' + marker);
assert.ok(html.includes('assets/tesseract.min.js'), 'OCR engine is not loaded by the app shell');
assert.ok(pkg.dependencies['tesseract.js'] === '6.0.1', 'OCR dependency must remain pinned');
assert.ok(workflow.includes('tesseract-worker.min.js'), 'Android build must package the OCR worker');
assert.ok(workflow.includes('tesseract-core'), 'Android build must package the OCR core');
assert.ok(workflow.includes('com.smartmart.businesssuite'), 'Android package identity is missing');
console.log('SmartMart source smoke checks passed.');
