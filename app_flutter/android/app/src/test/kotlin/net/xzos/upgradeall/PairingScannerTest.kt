package net.xzos.upgradeall

import com.google.zxing.BarcodeFormat
import com.google.zxing.BinaryBitmap
import com.google.zxing.RGBLuminanceSource
import com.google.zxing.common.HybridBinarizer
import com.google.zxing.qrcode.QRCodeReader
import com.google.zxing.qrcode.QRCodeWriter
import org.junit.Assert.assertEquals
import org.junit.Test

class PairingScannerTest {
    @Test
    fun onlyTheBarePublicFingerprintCrossesTheCameraBridge() {
        val fingerprint = "01abcdef".repeat(8)
        val matrix = QRCodeWriter().encode(fingerprint, BarcodeFormat.QR_CODE, 256, 256)
        val pixels = IntArray(256 * 256) { if (matrix[it % 256, it / 256]) 0 else 0xffffff }
        val image = BinaryBitmap(HybridBinarizer(RGBLuminanceSource(256, 256, pixels)))
        val result = QRCodeReader().decode(image)
        assertEquals(fingerprint, scannedFingerprint(result.barcodeFormat.name, result.text))
        assertEquals("", scannedFingerprint("CODE_128", fingerprint))
        for (invalid in listOf(null, fingerprint.uppercase(), "$fingerprint\n", "https://example.invalid/$fingerprint")) {
            assertEquals("", scannedFingerprint("QR_CODE", invalid))
        }
    }
}
