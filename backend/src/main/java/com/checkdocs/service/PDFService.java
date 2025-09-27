package com.checkdocs.service;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;

@Service
public class PDFService {
    
    @Autowired
    private QRCodeService qrCodeService;
    
    public byte[] embedQRCodeInPDF(byte[] originalPdfData, String qrId) throws Exception {
        System.out.println("PDFService.embedQRCodeInPDF called with QR ID: " + qrId);
        
        if (originalPdfData == null || originalPdfData.length == 0) {
            throw new Exception("Original PDF data is null or empty");
        }
        
        if (!isPDF(originalPdfData)) {
            throw new Exception("Invalid PDF file format");
        }
        
        // Generate QR code
        byte[] qrCodeData = qrCodeService.generateQRCode(qrId);
        System.out.println("QR code generated, size: " + qrCodeData.length);
        
        ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
        PdfReader reader = null;
        PdfStamper stamper = null;
        
        try {
            // Read original PDF
            reader = new PdfReader(originalPdfData);
            System.out.println("PDF loaded successfully, pages: " + reader.getNumberOfPages());
            
            stamper = new PdfStamper(reader, outputStream);
            
            // Create QR code image
            Image qrImage = Image.getInstance(qrCodeData);
            qrImage.scaleToFit(100, 100); // Standard QR code size
            System.out.println("QR image created and scaled");
            
            // Get page size for positioning
            Rectangle pageSize = reader.getPageSize(1);
            System.out.println("Page size: " + pageSize.getWidth() + "x" + pageSize.getHeight());
            
            // Position QR code at bottom-right corner
            float qrX = pageSize.getWidth() - 120; // 20px margin from right
            float qrY = 20; // 20px margin from bottom
            qrImage.setAbsolutePosition(qrX, qrY);
            
            // Add QR code to the first page
            PdfContentByte content = stamper.getOverContent(1);
            content.addImage(qrImage);
            System.out.println("QR code positioned at: " + qrX + ", " + qrY);
            
            // Add verification text below QR code
            content.beginText();
            BaseFont font = BaseFont.createFont(BaseFont.HELVETICA, BaseFont.WINANSI, BaseFont.NOT_EMBEDDED);
            content.setFontAndSize(font, 8);
            content.setTextMatrix(qrX, qrY - 12);
            content.showText("Scan to Verify");
            content.endText();
            
            // Add QR ID reference
            content.beginText();
            content.setFontAndSize(font, 6);
            content.setTextMatrix(qrX, qrY - 24);
            content.showText("ID: " + qrId.substring(0, 8));
            content.endText();
            
            System.out.println("QR code embedded successfully");
            
        } catch (Exception e) {
            System.err.println("Error embedding QR code: " + e.getMessage());
            e.printStackTrace();
            throw new Exception("Failed to embed QR code in PDF: " + e.getMessage());
        } finally {
            try {
                if (stamper != null) stamper.close();
                if (reader != null) reader.close();
            } catch (Exception e) {
                System.err.println("Error closing PDF resources: " + e.getMessage());
            }
        }
        
        return outputStream.toByteArray();
    }
    
    public boolean isPDF(byte[] fileData) {
        if (fileData == null || fileData.length < 4) {
            return false;
        }
        
        // Check PDF header
        return fileData[0] == 0x25 && // %
               fileData[1] == 0x50 && // P
               fileData[2] == 0x44 && // D
               fileData[3] == 0x46;   // F
    }
    
    public byte[] createCertificatePDF(String studentName, String regNo, String course, 
                                     String issueDate, String qrId) throws Exception {
        Document document = new Document(PageSize.A4);
        ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
        
        try {
            PdfWriter.getInstance(document, outputStream);
            document.open();
            
            // Title
            Font titleFont = new Font(Font.FontFamily.HELVETICA, 24, Font.BOLD, BaseColor.DARK_GRAY);
            Paragraph title = new Paragraph("CERTIFICATE OF COMPLETION", titleFont);
            title.setAlignment(Element.ALIGN_CENTER);
            title.setSpacingAfter(30);
            document.add(title);
            
            // Content
            Font contentFont = new Font(Font.FontFamily.HELVETICA, 14, Font.NORMAL);
            Font boldFont = new Font(Font.FontFamily.HELVETICA, 14, Font.BOLD);
            
            Paragraph content = new Paragraph();
            content.setAlignment(Element.ALIGN_CENTER);
            content.setSpacingAfter(20);
            
            content.add("This is to certify that\n\n");
            content.add(new Chunk(studentName.toUpperCase(), boldFont));
            content.add(new Chunk("\n\nRegistration Number: " + regNo + "\n\n", contentFont));
            content.add("has successfully completed the course\n\n");
            content.add(new Chunk(course, boldFont));
            content.add(new Chunk("\n\nIssue Date: " + issueDate, contentFont));
            
            document.add(content);
            
            // QR Code
            byte[] qrCodeData = qrCodeService.generateQRCode(qrId);
            Image qrImage = Image.getInstance(qrCodeData);
            qrImage.scaleToFit(100, 100);
            qrImage.setAlignment(Element.ALIGN_RIGHT);
            qrImage.setSpacingBefore(50);
            document.add(qrImage);
            
            // Verification text
            Paragraph verifyText = new Paragraph("Scan QR code to verify authenticity", 
                new Font(Font.FontFamily.HELVETICA, 8, Font.ITALIC));
            verifyText.setAlignment(Element.ALIGN_RIGHT);
            document.add(verifyText);
            
            document.close();
            
        } catch (Exception e) {
            throw new Exception("Failed to create certificate PDF: " + e.getMessage());
        }
        
        return outputStream.toByteArray();
    }
}