/*package com.checkdocs.service;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.WriterException;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.UUID;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.image.BufferedImage;

@Service
public class QRCodeService {
    
    public String generateQRId() {
        return UUID.randomUUID().toString();
    }
    
    public byte[] generateQRCode(String qrId) throws WriterException, IOException {
        String qrText = "CHECKDOCS_VERIFY:" + qrId;
        System.out.println("Generating QR code with text: " + qrText);
        
        QRCodeWriter qrCodeWriter = new QRCodeWriter();
        BitMatrix bitMatrix = qrCodeWriter.encode(qrText, BarcodeFormat.QR_CODE, 200, 200);
        
        // Create a BufferedImage with white background
        BufferedImage qrImage = new BufferedImage(200, 200, BufferedImage.TYPE_INT_RGB);
        Graphics2D graphics = qrImage.createGraphics();
        graphics.setColor(Color.WHITE);
        graphics.fillRect(0, 0, 200, 200);
        graphics.setColor(Color.BLACK);
        
        // Draw the QR code
        for (int x = 0; x < 200; x++) {
            for (int y = 0; y < 200; y++) {
                if (bitMatrix.get(x, y)) {
                    graphics.fillRect(x, y, 1, 1);
                }
            }
        }
        graphics.dispose();
        
        ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
        javax.imageio.ImageIO.write(qrImage, "PNG", outputStream);
        
        System.out.println("QR code generated successfully, size: " + outputStream.size() + " bytes");
        
        return outputStream.toByteArray();
    }
    
    public String extractQRId(String qrText) {
        if (qrText != null && qrText.startsWith("CHECKDOCS_VERIFY:")) {
            return qrText.substring("CHECKDOCS_VERIFY:".length());
        }
        return null;
    }
    
    public boolean isValidQRFormat(String qrText) {
        return qrText != null && qrText.startsWith("CHECKDOCS_VERIFY:");
    }
}
    */

package com.checkdocs.service;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.WriterException;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.UUID;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.image.BufferedImage;

@Service
public class QRCodeService {

    // Your base URL for verification (adjust this to your actual domain)
    private static final String VERIFY_BASE_URL = "https://checkdocs.com/verify/";

    public String generateQRId() {
        return UUID.randomUUID().toString();
    }

    public byte[] generateQRCode(String qrId) throws WriterException, IOException {
        // Embed the full verification URL inside the QR
        String qrText = VERIFY_BASE_URL + qrId;
        System.out.println("Generating QR code with text: " + qrText);

        QRCodeWriter qrCodeWriter = new QRCodeWriter();
        BitMatrix bitMatrix = qrCodeWriter.encode(qrText, BarcodeFormat.QR_CODE, 200, 200);

        // Create a BufferedImage with white background
        BufferedImage qrImage = new BufferedImage(200, 200, BufferedImage.TYPE_INT_RGB);
        Graphics2D graphics = qrImage.createGraphics();
        graphics.setColor(Color.WHITE);
        graphics.fillRect(0, 0, 200, 200);
        graphics.setColor(Color.BLACK);

        // Draw the QR code
        for (int x = 0; x < 200; x++) {
            for (int y = 0; y < 200; y++) {
                if (bitMatrix.get(x, y)) {
                    graphics.fillRect(x, y, 1, 1);
                }
            }
        }
        graphics.dispose();

        ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
        javax.imageio.ImageIO.write(qrImage, "PNG", outputStream);

        System.out.println("QR code generated successfully, size: " + outputStream.size() + " bytes");

        return outputStream.toByteArray();
    }

    // Extract only the UUID part from the verification URL
    public String extractQRId(String qrText) {
        if (qrText != null && qrText.startsWith(VERIFY_BASE_URL)) {
            return qrText.substring(VERIFY_BASE_URL.length());
        }
        return null;
    }

    public boolean isValidQRFormat(String qrText) {
        return qrText != null && qrText.startsWith(VERIFY_BASE_URL);
    }
}
