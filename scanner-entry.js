import { BarcodeScanner } from '@capacitor-mlkit/barcode-scanning';
import { registerPlugin } from '@capacitor/core';
const SmartMartFiles = registerPlugin('SmartMartFiles');

window.SmartMartNativeScanner = {
  async scan() {
    const status = await BarcodeScanner.isGoogleBarcodeScannerModuleAvailable();
    if (!status.available) {
      await BarcodeScanner.installGoogleBarcodeScannerModule();
    }
    const result = await BarcodeScanner.scan();
    return result?.barcodes?.[0]?.rawValue || '';
  }
};

window.SmartMartNativeFiles = { async saveBackup(json, filename) { return await SmartMartFiles.saveBackup({ json, filename }); } };
