import { BarcodeScanner } from '@capacitor-mlkit/barcode-scanning';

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
