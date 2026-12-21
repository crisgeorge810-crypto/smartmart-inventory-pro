import { BarcodeScanner } from '@capacitor-mlkit/barcode-scanning';
import { registerPlugin } from '@capacitor/core';

const SmartMartFiles = registerPlugin('SmartMartFiles');

window.SmartMartNativeScanner = {
  async scan() {
    // Android 6+ requires an explicit camera permission request before ML Kit opens.
    const permission = await BarcodeScanner.requestPermissions();
    if (permission?.camera !== 'granted') {
      throw new Error('Camera permission was not granted. Allow camera access in Android Settings and try again.');
    }

    let status = await BarcodeScanner.isGoogleBarcodeScannerModuleAvailable();
    if (!status?.available) {
      await BarcodeScanner.installGoogleBarcodeScannerModule();
      status = await BarcodeScanner.isGoogleBarcodeScannerModuleAvailable();
    }
    if (!status?.available) {
      throw new Error('Google barcode scanner module is not available on this device.');
    }

    const result = await BarcodeScanner.scan();
    return result?.barcodes?.[0]?.rawValue || '';
  }
};

window.SmartMartNativeFiles = {
  async saveBackup(json, filename) {
    return await SmartMartFiles.saveBackup({ json, filename });
  }
};
